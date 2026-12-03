/* cc_vk: Vulkan submission (contracts/shim-abi.md §9; research R3, R4). Glue only: every Vulkan call
 * takes nested platform structs. The module decides nothing about what is drawn: it uploads the
 * COBOL-built atlases and vertex buffers and submits draws of them in fixed pipelines.
 *
 * A frame is drawn in up to three render passes (CC-0070): the shadow pass (depth only), the main pass (an offscreen colour and depth
 * target) and the final pass (the swapchain image). Each has its own pipelines; each frame in flight has its own targets, and all of
 * them can be sampled once their pass has ended.
 *
 * Instance with VK_KHR_portability_enumeration (MoltenVK), surface on the cc_win window, device with
 * VK_KHR_swapchain (+ VK_KHR_portability_subset when reported), swapchain (FIFO unless CC_VK_PRESENT asks
 * for another mode the surface offers, at least 3 images) on the surface's first format at framebuffer
 * extent, D32_SFLOAT depth targets, two frames in flight (CC_VK_INFLIGHT=1: one). A frame is submitted and
 * presented without waiting for the GPU; the wait for a frame's fence comes when its slot is next used
 * (cc_vk_frame_begin), so the CPU records frame n + 1 while the GPU draws frame n. Resources replaced or
 * freed while the GPU may still use them are destroyed once the frame that could use them has completed.
 * Batched texture updates are submitted without waiting; their staging buffers are freed likewise.
 * CC_GPU_STATS=1 prints a line of counters to standard error once a second (see stats_report). */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "cc_internal.h"
#include "ccshim.h"
#include "spirv.h"

struct cc_vk_state cc_vk_state;

static void check(VkResult result, const char *what) {
    if (result != VK_SUCCESS) cc_fatal(what);
}

/* ---- CC_GPU_STATS ----------------------------------------------------------------------------- */

/* Counters of the current one-second window. CPU times are wall-clock milliseconds spent inside the shim call named, summed over
 * the window and printed per frame: `app` is the time between a frame's presentation and the next cc_vk_frame_begin (everything the
 * COBOL program does: simulation, meshing, building the render list, the uploads), `fence` the wait for the GPU to finish the frame
 * that used the slot before, `acquire` vkAcquireNextImageKHR, `record` the cc_vk_draw calls and the other commands recorded
 * between begin and end, `submit` vkQueueSubmit (MoltenVK encodes the Metal commands here, on the calling thread, and waits for a
 * drawable here), `present` vkQueuePresentKHR, `idle` the waits for an idle queue (one-shot uploads, screenshots), `upload` the
 * cc_vk_mesh and cc_vk_texture_update calls. `gpu` is the GPU time of the frame's render pass from two timestamp queries. */
typedef struct {
    uint64_t frames, draws, verts, tex_updates, tex_full, meshes, mesh_verts, idle_waits, gpu_n;
    double app, fence, acquire, record, submit, present, idle, upload, gpu, gpu_max;
    double phase_ms[CC_PHASES];
    uint64_t phase_n[CC_PHASES];
} stats_window_t;

/* The names of the phases the program reports with cc_stat_phase (ccshim.h CC_PHASE_*), in order; index 0 is unused. */
static const char *const phase_names[CC_PHASES] = {"", "input", "pump", "coretick", "clienttick", "controls", "net", "world", "ui", "rlist", "submit"};

static struct {
    int on;
    double report_t, last_end, record_from, phase_from;
    int phase; /* the phase running (0 none) */
    int queried[CC_VK_FRAMES]; /* the slot's last frame wrote its timestamps */
    stats_window_t w;
} stats;

static double monotonic_ms(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec * 1e3 + (double)t.tv_nsec / 1e6;
}

/* The clock while CC_GPU_STATS is set, else 0 (so that the hooks need no branch of their own). */
static double stat_now(void) {
    return stats.on ? monotonic_ms() : 0.0;
}

/* One line, once a second (cc_vk_frame_end) and at shutdown: frames per second and, per frame, the CPU time in each part of the frame
 * loop, the GPU time of the render pass, the draw calls and vertices, the uploads and one-shot waits, then the swapchain's image count,
 * present mode (VkPresentModeKHR: 0 immediate, 1 mailbox, 2 fifo) and the frames in flight. */
void cc_vk_stats_flush(void) {
    stats_window_t *w = &stats.w;
    double now = stat_now(), secs = (now - stats.report_t) / 1e3, n = w->frames ? (double)w->frames : 1.0;
    if (w->frames == 0 || secs <= 0) return;
    double gpu_n = w->gpu_n ? (double)w->gpu_n : 1.0;
    fprintf(stderr,
            "cc_gpu: fps=%.1f frames=%llu | cpu ms/frame: app=%.2f fence=%.2f acquire=%.2f record=%.2f submit=%.2f present=%.2f idle=%.2f upload=%.2f"
            " | gpu ms/frame=%.2f max=%.2f n=%llu | per frame: draws=%.0f verts=%.0f tex_updates=%.2f tex_full=%.2f meshes=%.2f mesh_verts=%.0f idle_waits=%.2f"
            " | images=%u present_mode=%d in_flight=%u\n",
            (double)w->frames / secs, (unsigned long long)w->frames, w->app / n, w->fence / n, w->acquire / n, w->record / n, w->submit / n,
            w->present / n, w->idle / n, w->upload / n, w->gpu / gpu_n, w->gpu_max, (unsigned long long)w->gpu_n, (double)w->draws / n,
            (double)w->verts / n, (double)w->tex_updates / n, (double)w->tex_full / n, (double)w->meshes / n, (double)w->mesh_verts / n,
            (double)w->idle_waits / n, cc_vk_state.image_count, (int)cc_vk_state.present_mode, cc_vk_state.in_flight);
    fflush(stderr);
    char phases[512] = "";
    size_t used = 0;
    for (int p = 1; p < CC_PHASES; p++)
        if (w->phase_n[p] > 0) used += (size_t)snprintf(phases + used, sizeof phases - used, " %s=%.2f(x%.1f)", phase_names[p], w->phase_ms[p] / n, (double)w->phase_n[p] / n);
    if (used > 0) fprintf(stderr, "cc_gpu: phases ms/frame (entries/frame):%s\n", phases);
    memset(w, 0, sizeof *w);
    stats.report_t = now;
}

/* The program enters phase `phase` (CC_PHASE_*, 0 none): the time since the last call is charged to the phase that was running. */
void cc_stat_phase(int32_t phase) {
    if (!stats.on || phase < 0 || phase >= CC_PHASES) return;
    double now = monotonic_ms();
    if (stats.phase > 0) {
        stats.w.phase_ms[stats.phase] += now - stats.phase_from;
        stats.w.phase_n[stats.phase]++;
    }
    stats.phase = phase;
    stats.phase_from = now;
}

/* The GPU time of the render pass of the frame that last used `slot`, once its fence has been seen signalled. */
static void stats_gpu_time(uint32_t slot) {
    uint64_t ticks[2];
    if (!stats.on || cc_vk_state.queries == VK_NULL_HANDLE || !stats.queried[slot]) return;
    stats.queried[slot] = 0;
    VkResult got = vkGetQueryPoolResults(cc_vk_state.device, cc_vk_state.queries, slot * 2, 2, sizeof ticks, ticks, sizeof ticks[0], VK_QUERY_RESULT_64_BIT);
    if (got != VK_SUCCESS || ticks[1] < ticks[0]) return;
    double ms = (double)(ticks[1] - ticks[0]) * (double)cc_vk_state.timestamp_period / 1e6;
    stats.w.gpu += ms;
    stats.w.gpu_n++;
    if (ms > stats.w.gpu_max) stats.w.gpu_max = ms;
}

/* ---- memory, buffers, images ------------------------------------------------------------------ */

static uint32_t memory_type(uint32_t bits, VkMemoryPropertyFlags want) {
    uint32_t i = 0;
    while (i < cc_vk_state.memory_properties.memoryTypeCount &&
           !((bits >> i & 1u) && (cc_vk_state.memory_properties.memoryTypes[i].propertyFlags & want) == want)) i++;
    if (i == cc_vk_state.memory_properties.memoryTypeCount) cc_fatal("cc_vk: no suitable memory type");
    return i;
}

static VkDeviceMemory allocate(VkMemoryRequirements need, VkMemoryPropertyFlags want) {
    VkMemoryAllocateInfo info = {
        .sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO,
        .allocationSize = need.size,
        .memoryTypeIndex = memory_type(need.memoryTypeBits, want),
    };
    VkDeviceMemory memory;
    check(vkAllocateMemory(cc_vk_state.device, &info, NULL, &memory), "cc_vk: vkAllocateMemory failed");
    return memory;
}

/* A host-visible, coherent buffer holding a copy of `data`. */
static VkBuffer host_buffer(VkBufferUsageFlags usage, const void *data, VkDeviceSize size, VkDeviceMemory *memory) {
    VkBufferCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO,
        .size = size,
        .usage = usage,
        .sharingMode = VK_SHARING_MODE_EXCLUSIVE,
    };
    VkBuffer buffer;
    check(vkCreateBuffer(cc_vk_state.device, &info, NULL, &buffer), "cc_vk: vkCreateBuffer failed");
    VkMemoryRequirements need;
    vkGetBufferMemoryRequirements(cc_vk_state.device, buffer, &need);
    *memory = allocate(need, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
    check(vkBindBufferMemory(cc_vk_state.device, buffer, *memory, 0), "cc_vk: vkBindBufferMemory failed");
    void *mapped;
    check(vkMapMemory(cc_vk_state.device, *memory, 0, size, 0, &mapped), "cc_vk: vkMapMemory failed");
    memcpy(mapped, data, (size_t)size);
    vkUnmapMemory(cc_vk_state.device, *memory);
    return buffer;
}

static VkImage device_image(VkFormat format, uint32_t w, uint32_t h, uint32_t mips, VkImageUsageFlags usage, VkDeviceMemory *memory) {
    VkImageCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO,
        .imageType = VK_IMAGE_TYPE_2D,
        .format = format,
        .extent = {w, h, 1},
        .mipLevels = mips,
        .arrayLayers = 1,
        .samples = VK_SAMPLE_COUNT_1_BIT,
        .tiling = VK_IMAGE_TILING_OPTIMAL,
        .usage = usage,
        .sharingMode = VK_SHARING_MODE_EXCLUSIVE,
        .initialLayout = VK_IMAGE_LAYOUT_UNDEFINED,
    };
    VkImage image;
    check(vkCreateImage(cc_vk_state.device, &info, NULL, &image), "cc_vk: vkCreateImage failed");
    VkMemoryRequirements need;
    vkGetImageMemoryRequirements(cc_vk_state.device, image, &need);
    *memory = allocate(need, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
    check(vkBindImageMemory(cc_vk_state.device, image, *memory, 0), "cc_vk: vkBindImageMemory failed");
    return image;
}

static VkImageView image_view(VkImage image, VkFormat format, VkImageAspectFlags aspect, uint32_t mips) {
    VkImageViewCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO,
        .image = image,
        .viewType = VK_IMAGE_VIEW_TYPE_2D,
        .format = format,
        .subresourceRange = {aspect, 0, mips, 0, 1},
    };
    VkImageView view;
    check(vkCreateImageView(cc_vk_state.device, &info, NULL, &view), "cc_vk: vkCreateImageView failed");
    return view;
}

static void discard(garbage_t item) {
    if (item.memory == VK_NULL_HANDLE) return; /* nothing was allocated */
    if (cc_vk_state.garbage_count == cc_vk_state.garbage_cap) {
        cc_vk_state.garbage_cap = cc_vk_state.garbage_cap * 2 + 16;
        cc_vk_state.garbage = realloc(cc_vk_state.garbage, cc_vk_state.garbage_cap * sizeof *cc_vk_state.garbage);
        if (cc_vk_state.garbage == NULL) cc_fatal("cc_vk: out of memory");
    }
    /* The frame being recorded (index frames_submitted) may draw with it, or the next one will, and a submission made after the last
     * frame (a texture update) may touch it: the frame with that index completing covers all of them (the queue runs in order). */
    item.stamp = cc_vk_state.frames_submitted + 1;
    cc_vk_state.garbage[cc_vk_state.garbage_count++] = item;
}

/* Destroys the discarded resources the GPU has finished with (every one with `all`: it has finished every submitted command). */
static void collect_garbage(int all) {
    size_t kept = 0;
    for (size_t i = 0; i < cc_vk_state.garbage_count; i++) {
        garbage_t *g = &cc_vk_state.garbage[i];
        if (!all && g->stamp > cc_vk_state.frames_completed) {
            cc_vk_state.garbage[kept++] = *g;
            continue;
        }
        vkDestroyBuffer(cc_vk_state.device, g->buffer, NULL);
        vkDestroyImageView(cc_vk_state.device, g->view, NULL);
        vkDestroyImage(cc_vk_state.device, g->image, NULL);
        vkFreeMemory(cc_vk_state.device, g->memory, NULL);
        if (g->set != VK_NULL_HANDLE) vkFreeDescriptorSets(cc_vk_state.device, cc_vk_state.pool, 1, &g->set);
    }
    cc_vk_state.garbage_count = kept;
}

/* ---- one-shot commands ------------------------------------------------------------------------ */

static VkCommandBuffer command_buffer(void) {
    VkCommandBufferAllocateInfo info = {
        .sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO,
        .commandPool = cc_vk_state.commands,
        .level = VK_COMMAND_BUFFER_LEVEL_PRIMARY,
        .commandBufferCount = 1,
    };
    VkCommandBuffer cmd;
    check(vkAllocateCommandBuffers(cc_vk_state.device, &info, &cmd), "cc_vk: vkAllocateCommandBuffers failed");
    return cmd;
}

static void begin(VkCommandBuffer cmd) {
    VkCommandBufferBeginInfo info = {
        .sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO,
        .flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT,
    };
    check(vkBeginCommandBuffer(cmd, &info), "cc_vk: vkBeginCommandBuffer failed");
}

/* A barrier over mip levels [base, base + count) of a colour image. */
static void barrier_levels(VkCommandBuffer cmd, VkImage image, VkImageLayout from, VkImageLayout to,
                           VkAccessFlags src_access, VkAccessFlags dst_access, VkPipelineStageFlags src_stage,
                           VkPipelineStageFlags dst_stage, uint32_t base, uint32_t count) {
    VkImageMemoryBarrier b = {
        .sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER,
        .srcAccessMask = src_access,
        .dstAccessMask = dst_access,
        .oldLayout = from,
        .newLayout = to,
        .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
        .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
        .image = image,
        .subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, base, count, 0, 1},
    };
    vkCmdPipelineBarrier(cmd, src_stage, dst_stage, 0, 0, NULL, 0, NULL, 1, &b);
}

/* ---- initialisation --------------------------------------------------------------------------- */

static void create_instance(void) {
    uint32_t glfw_count;
    const char **glfw_extensions = glfwGetRequiredInstanceExtensions(&glfw_count);
    if (glfw_extensions == NULL) cc_fatal("cc_vk_init: Vulkan is not supported by the window system");
    const char *extensions[16];
    if (glfw_count > 15) cc_fatal("cc_vk_init: too many instance extensions");
    memcpy(extensions, glfw_extensions, glfw_count * sizeof *extensions);
    extensions[glfw_count] = VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME;
    VkApplicationInfo app = {
        .sType = VK_STRUCTURE_TYPE_APPLICATION_INFO,
        .pApplicationName = "CobolCraft",
        .apiVersion = VK_API_VERSION_1_2,
    };
    VkInstanceCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO,
        .flags = VK_INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR,
        .pApplicationInfo = &app,
        .enabledExtensionCount = glfw_count + 1,
        .ppEnabledExtensionNames = extensions,
    };
    check(vkCreateInstance(&info, NULL, &cc_vk_state.instance), "cc_vk_init: vkCreateInstance failed");
    check(glfwCreateWindowSurface(cc_vk_state.instance, cc_win_window, NULL, &cc_vk_state.surface), "cc_vk_init: glfwCreateWindowSurface failed");
}

/* The lowest-numbered queue family of `gpu` with graphics and presentation to the surface, or UINT32_MAX. */
static uint32_t usable_family(VkPhysicalDevice gpu) {
    uint32_t count;
    VkQueueFamilyProperties families[16];
    vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, NULL);
    count = count < 16 ? count : 16;
    vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, families);
    uint32_t found = UINT32_MAX;
    for (uint32_t i = count; i-- > 0;) {
        VkBool32 present = VK_FALSE;
        check(vkGetPhysicalDeviceSurfaceSupportKHR(gpu, i, cc_vk_state.surface, &present), "cc_vk_init: surface support query failed");
        if (present && (families[i].queueFlags & VK_QUEUE_GRAPHICS_BIT)) found = i;
    }
    return found;
}

static int has_extension(VkPhysicalDevice gpu, const char *name) {
    uint32_t count;
    check(vkEnumerateDeviceExtensionProperties(gpu, NULL, &count, NULL), "cc_vk_init: extension query failed");
    VkExtensionProperties *properties = calloc(count, sizeof *properties);
    if (properties == NULL) cc_fatal("cc_vk_init: out of memory");
    check(vkEnumerateDeviceExtensionProperties(gpu, NULL, &count, properties), "cc_vk_init: extension query failed");
    int found = 0;
    for (uint32_t i = 0; i < count; i++) found |= strcmp(properties[i].extensionName, name) == 0;
    free(properties);
    return found;
}

static void create_device(void) {
    uint32_t count = 8;
    VkPhysicalDevice gpus[8];
    VkResult listed = vkEnumeratePhysicalDevices(cc_vk_state.instance, &count, gpus);
    if (listed != VK_SUCCESS && listed != VK_INCOMPLETE) cc_fatal("cc_vk_init: vkEnumeratePhysicalDevices failed");
    uint32_t i = 0;
    cc_vk_state.family = UINT32_MAX;
    while (i < count && (cc_vk_state.family = usable_family(gpus[i])) == UINT32_MAX) i++;
    if (i == count) cc_fatal("cc_vk_init: no GPU can present to the window");
    cc_vk_state.gpu = gpus[i];
    vkGetPhysicalDeviceMemoryProperties(cc_vk_state.gpu, &cc_vk_state.memory_properties);
    const char *extensions[] = {VK_KHR_SWAPCHAIN_EXTENSION_NAME, "VK_KHR_portability_subset"};
    float priority = 1.0f;
    VkDeviceQueueCreateInfo queue = {
        .sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO,
        .queueFamilyIndex = cc_vk_state.family,
        .queueCount = 1,
        .pQueuePriorities = &priority,
    };
    VkDeviceCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO,
        .queueCreateInfoCount = 1,
        .pQueueCreateInfos = &queue,
        .enabledExtensionCount = has_extension(cc_vk_state.gpu, extensions[1]) ? 2 : 1,
        .ppEnabledExtensionNames = extensions,
    };
    check(vkCreateDevice(cc_vk_state.gpu, &info, NULL, &cc_vk_state.device), "cc_vk_init: vkCreateDevice failed");
    vkGetDeviceQueue(cc_vk_state.device, cc_vk_state.family, 0, &cc_vk_state.queue);
}

/* The device must offer `format` with the features `want` for images of optimal tiling. */
static void need_format(VkFormat format, VkFormatFeatureFlags want, const char *what) {
    VkFormatProperties properties;
    vkGetPhysicalDeviceFormatProperties(cc_vk_state.gpu, format, &properties);
    if ((properties.optimalTilingFeatures & want) != want) cc_fatal(what);
}

/* The render pass of `pass`: a colour attachment (not the shadow pass) in the surface's format, left readable by shaders (the main
 * pass) or presentable (the final pass), and a D32 depth attachment (not the final pass), stored and left readable by shaders. */
static void create_render_pass(int pass) {
    VkAttachmentDescription attachments[2];
    uint32_t count = 0;
    int has_depth = pass == CC_PASS_SHADOW || pass == CC_PASS_MAIN || pass == CC_PASS_HDR || pass == CC_PASS_HDR_LOAD || pass == CC_PASS_HDR_KEEP || pass == CC_PASS_MIRROR;
    int keeps = pass == CC_PASS_BLOOM_ADD || pass == CC_PASS_HDR_LOAD || pass == CC_PASS_HDR_KEEP; /* the colour target's content is kept */
    if (pass != CC_PASS_SHADOW)
        attachments[count++] = (VkAttachmentDescription){
            .format = pass == CC_PASS_MAIN || pass == CC_PASS_FINAL ? cc_vk_state.format.format : CC_VK_HDR_FORMAT,
            .samples = VK_SAMPLE_COUNT_1_BIT,
            .loadOp = keeps ? VK_ATTACHMENT_LOAD_OP_LOAD : pass == CC_PASS_BLOOM ? VK_ATTACHMENT_LOAD_OP_DONT_CARE : VK_ATTACHMENT_LOAD_OP_CLEAR,
            .storeOp = VK_ATTACHMENT_STORE_OP_STORE,
            .stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE,
            .stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE,
            .initialLayout = keeps ? VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL : VK_IMAGE_LAYOUT_UNDEFINED,
            .finalLayout = pass == CC_PASS_FINAL ? VK_IMAGE_LAYOUT_PRESENT_SRC_KHR : VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL,
        };
    VkAttachmentReference colour = {0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
    VkAttachmentReference depth = {count, VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL};
    if (has_depth)
        attachments[count++] = (VkAttachmentDescription){
            .format = VK_FORMAT_D32_SFLOAT,
            .samples = VK_SAMPLE_COUNT_1_BIT,
            .loadOp = pass == CC_PASS_HDR_KEEP ? VK_ATTACHMENT_LOAD_OP_LOAD : VK_ATTACHMENT_LOAD_OP_CLEAR, /* cc_vk_scene keeps the depth */
            .storeOp = VK_ATTACHMENT_STORE_OP_STORE,
            .stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE,
            .stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE,
            .initialLayout = pass == CC_PASS_HDR_KEEP ? VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL : VK_IMAGE_LAYOUT_UNDEFINED,
            .finalLayout = VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL,
        };
    VkSubpassDescription subpass = {
        .pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS,
        .colorAttachmentCount = pass != CC_PASS_SHADOW,
        .pColorAttachments = &colour,
        .pDepthStencilAttachment = has_depth ? &depth : NULL,
    };
    /* The attachments wait for whatever used them before (the slot's earlier frame, shaders of a later pass that sampled them, the
     * previous use of the swapchain image), and the shaders of the passes that follow wait for this pass's writes. */
    VkPipelineStageFlags attach = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_EARLY_FRAGMENT_TESTS_BIT | VK_PIPELINE_STAGE_LATE_FRAGMENT_TESTS_BIT;
    VkAccessFlags write = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT | VK_ACCESS_DEPTH_STENCIL_ATTACHMENT_WRITE_BIT;
    VkSubpassDependency dependencies[2] = {
        {
            .srcSubpass = VK_SUBPASS_EXTERNAL,
            .dstSubpass = 0,
            .srcStageMask = attach | VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
            .dstStageMask = attach,
            .srcAccessMask = write | VK_ACCESS_SHADER_READ_BIT,
            .dstAccessMask = write,
        },
        {
            .srcSubpass = 0,
            .dstSubpass = VK_SUBPASS_EXTERNAL,
            .srcStageMask = attach,
            .dstStageMask = VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
            .srcAccessMask = write,
            .dstAccessMask = VK_ACCESS_SHADER_READ_BIT,
        },
    };
    VkRenderPassCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO,
        .attachmentCount = count,
        .pAttachments = attachments,
        .subpassCount = 1,
        .pSubpasses = &subpass,
        .dependencyCount = 2,
        .pDependencies = dependencies,
    };
    check(vkCreateRenderPass(cc_vk_state.device, &info, NULL, &cc_vk_state.render_pass[pass]), "cc_vk_init: vkCreateRenderPass failed");
}

/* The surface's first format, which is also the format of the main colour target (the copy to the window changes no value), and the
 * three render passes. */
static void create_render_passes(void) {
    uint32_t count = 1;
    VkResult listed = vkGetPhysicalDeviceSurfaceFormatsKHR(cc_vk_state.gpu, cc_vk_state.surface, &count, &cc_vk_state.format);
    if ((listed != VK_SUCCESS && listed != VK_INCOMPLETE) || count == 0) cc_fatal("cc_vk_init: no surface format");
    need_format(cc_vk_state.format.format, VK_FORMAT_FEATURE_COLOR_ATTACHMENT_BIT | VK_FORMAT_FEATURE_SAMPLED_IMAGE_BIT, "cc_vk_init: the device cannot sample a colour target of the surface's format");
    need_format(VK_FORMAT_D32_SFLOAT, VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT | VK_FORMAT_FEATURE_SAMPLED_IMAGE_BIT, "cc_vk_init: the device cannot sample a D32_SFLOAT depth target");
    need_format(CC_VK_HDR_FORMAT, VK_FORMAT_FEATURE_COLOR_ATTACHMENT_BIT | VK_FORMAT_FEATURE_COLOR_ATTACHMENT_BLEND_BIT | VK_FORMAT_FEATURE_SAMPLED_IMAGE_BIT | VK_FORMAT_FEATURE_SAMPLED_IMAGE_FILTER_LINEAR_BIT, "cc_vk_init: the device cannot draw into and sample an R16G16B16A16_SFLOAT colour target (the HDR pass)");
    for (int pass = CC_PASS_SHADOW; pass < CC_VK_PASSES; pass++) create_render_pass(pass);
}

/* A framebuffer of `pass` over `count` views. */
static VkFramebuffer framebuffer(int pass, uint32_t count, const VkImageView *views, uint32_t w, uint32_t h) {
    VkFramebufferCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO,
        .renderPass = cc_vk_state.render_pass[pass],
        .attachmentCount = count,
        .pAttachments = views,
        .width = w,
        .height = h,
        .layers = 1,
    };
    VkFramebuffer fb;
    check(vkCreateFramebuffer(cc_vk_state.device, &info, NULL, &fb), "cc_vk: vkCreateFramebuffer failed");
    return fb;
}

/* CC-0071: the float targets of every frame in flight (the HDR pass's colour, the light in the air, the bloom levels) at the
 * swapchain's extent. They exist only while cc_vk_hdr_targets has switched them on (cc_vk_state.hdr_on). */
static void create_hdr_targets(void) {
    VkExtent2D extent = cc_vk_state.extent;
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        VkImageView views[2] = {VK_NULL_HANDLE, t->depth_view};
        t->hdr = device_image(CC_VK_HDR_FORMAT, extent.width, extent.height, 1, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->hdr_memory);
        t->hdr_view = image_view(t->hdr, CC_VK_HDR_FORMAT, VK_IMAGE_ASPECT_COLOR_BIT, 1);
        views[0] = t->hdr_view;
        t->hdr_fb = framebuffer(CC_PASS_HDR, 2, views, extent.width, extent.height);
        t->volume_extent = (VkExtent2D){(extent.width + 1) / 2, (extent.height + 1) / 2};
        t->volume = device_image(CC_VK_HDR_FORMAT, t->volume_extent.width, t->volume_extent.height, 1, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->volume_memory);
        t->volume_view = image_view(t->volume, CC_VK_HDR_FORMAT, VK_IMAGE_ASPECT_COLOR_BIT, 1);
        t->volume_fb = framebuffer(CC_PASS_BLOOM, 1, &t->volume_view, t->volume_extent.width, t->volume_extent.height);
        t->scene = device_image(CC_VK_HDR_FORMAT, extent.width, extent.height, 1, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->scene_memory);
        t->scene_view = image_view(t->scene, CC_VK_HDR_FORMAT, VK_IMAGE_ASPECT_COLOR_BIT, 1);
        t->scene_fb = framebuffer(CC_PASS_BLOOM, 1, &t->scene_view, extent.width, extent.height);
        t->mirror_extent = (VkExtent2D){(extent.width + CC_VK_MIRROR_DIV - 1) / CC_VK_MIRROR_DIV, (extent.height + CC_VK_MIRROR_DIV - 1) / CC_VK_MIRROR_DIV};
        t->mirror = device_image(CC_VK_HDR_FORMAT, t->mirror_extent.width, t->mirror_extent.height, 1, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->mirror_memory);
        t->mirror_view = image_view(t->mirror, CC_VK_HDR_FORMAT, VK_IMAGE_ASPECT_COLOR_BIT, 1);
        t->mirror_depth = device_image(VK_FORMAT_D32_SFLOAT, t->mirror_extent.width, t->mirror_extent.height, 1, VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT, &t->mirror_depth_memory);
        t->mirror_depth_view = image_view(t->mirror_depth, VK_FORMAT_D32_SFLOAT, VK_IMAGE_ASPECT_DEPTH_BIT, 1);
        VkImageView mirror_views[2] = {t->mirror_view, t->mirror_depth_view};
        t->mirror_fb = framebuffer(CC_PASS_MIRROR, 2, mirror_views, t->mirror_extent.width, t->mirror_extent.height);
        for (int k = 0; k < CC_VK_BLOOM_LEVELS; k++) {
            VkExtent2D e = {extent.width >> (k + 1), extent.height >> (k + 1)};
            if (e.width == 0) e.width = 1;
            if (e.height == 0) e.height = 1;
            t->bloom_extent[k] = e;
            t->bloom[k] = device_image(CC_VK_HDR_FORMAT, e.width, e.height, 1, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->bloom_memory[k]);
            t->bloom_view[k] = image_view(t->bloom[k], CC_VK_HDR_FORMAT, VK_IMAGE_ASPECT_COLOR_BIT, 1);
            t->bloom_fb[k] = framebuffer(CC_PASS_BLOOM, 1, &t->bloom_view[k], e.width, e.height);
        }
    }
}

static void destroy_hdr_targets(void) {
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        vkDestroyFramebuffer(cc_vk_state.device, t->hdr_fb, NULL);
        vkDestroyImageView(cc_vk_state.device, t->hdr_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->hdr, NULL);
        vkFreeMemory(cc_vk_state.device, t->hdr_memory, NULL);
        vkDestroyFramebuffer(cc_vk_state.device, t->volume_fb, NULL);
        vkDestroyImageView(cc_vk_state.device, t->volume_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->volume, NULL);
        vkFreeMemory(cc_vk_state.device, t->volume_memory, NULL);
        vkDestroyFramebuffer(cc_vk_state.device, t->scene_fb, NULL);
        vkDestroyImageView(cc_vk_state.device, t->scene_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->scene, NULL);
        vkFreeMemory(cc_vk_state.device, t->scene_memory, NULL);
        vkDestroyFramebuffer(cc_vk_state.device, t->mirror_fb, NULL);
        vkDestroyImageView(cc_vk_state.device, t->mirror_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->mirror, NULL);
        vkFreeMemory(cc_vk_state.device, t->mirror_memory, NULL);
        vkDestroyImageView(cc_vk_state.device, t->mirror_depth_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->mirror_depth, NULL);
        vkFreeMemory(cc_vk_state.device, t->mirror_depth_memory, NULL);
        t->hdr = t->volume = t->scene = t->mirror = VK_NULL_HANDLE;
        for (int k = 0; k < CC_VK_BLOOM_LEVELS; k++) {
            vkDestroyFramebuffer(cc_vk_state.device, t->bloom_fb[k], NULL);
            vkDestroyImageView(cc_vk_state.device, t->bloom_view[k], NULL);
            vkDestroyImage(cc_vk_state.device, t->bloom[k], NULL);
            vkFreeMemory(cc_vk_state.device, t->bloom_memory[k], NULL);
            t->bloom[k] = VK_NULL_HANDLE;
        }
    }
}

static void destroy_swapchain_images(void) {
    if (cc_vk_state.hdr_on) destroy_hdr_targets();
    for (uint32_t i = 0; i < cc_vk_state.image_count; i++) {
        vkDestroyFramebuffer(cc_vk_state.device, cc_vk_state.framebuffers[i], NULL);
        vkDestroyImageView(cc_vk_state.device, cc_vk_state.views[i], NULL);
        vkDestroySemaphore(cc_vk_state.device, cc_vk_state.rendered[i], NULL);
    }
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        vkDestroyFramebuffer(cc_vk_state.device, t->main_fb, NULL);
        vkDestroyImageView(cc_vk_state.device, t->colour_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->colour, NULL);
        vkFreeMemory(cc_vk_state.device, t->colour_memory, NULL);
        vkDestroyImageView(cc_vk_state.device, t->depth_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->depth, NULL);
        vkFreeMemory(cc_vk_state.device, t->depth_memory, NULL);
    }
}

/* The present mode: FIFO (vsync, always offered) unless CC_VK_PRESENT is "mailbox" or "immediate" and the surface offers it (MoltenVK
 * offers FIFO and IMMEDIATE: IMMEDIATE turns the layer's display sync off, so a frame is shown without waiting for the display and
 * the drawable of the next frame is rarely waited for, at the price of tearing). */
static VkPresentModeKHR choose_present_mode(void) {
    const char *want = getenv("CC_VK_PRESENT");
    VkPresentModeKHR mode = VK_PRESENT_MODE_FIFO_KHR;
    if (want != NULL && strcmp(want, "mailbox") == 0) mode = VK_PRESENT_MODE_MAILBOX_KHR;
    if (want != NULL && strcmp(want, "immediate") == 0) mode = VK_PRESENT_MODE_IMMEDIATE_KHR;
    uint32_t count = 16;
    VkPresentModeKHR modes[16];
    VkResult listed = vkGetPhysicalDeviceSurfacePresentModesKHR(cc_vk_state.gpu, cc_vk_state.surface, &count, modes);
    if (listed != VK_SUCCESS && listed != VK_INCOMPLETE) cc_fatal("cc_vk: present mode query failed");
    int offered = 0;
    for (uint32_t i = 0; i < count; i++) offered |= modes[i] == mode;
    return offered ? mode : VK_PRESENT_MODE_FIFO_KHR;
}

/* (Re)creates the swapchain at the framebuffer's current extent, its views and framebuffers (the final pass), and the main pass's
 * colour and depth targets of each frame in flight. Swapchain images allow transfer reads so a rendered frame can be copied out. */
static void create_swapchain(void) {
    VkSurfaceCapabilitiesKHR caps;
    check(vkGetPhysicalDeviceSurfaceCapabilitiesKHR(cc_vk_state.gpu, cc_vk_state.surface, &caps), "cc_vk: surface capabilities query failed");
    glfwGetFramebufferSize(cc_win_window, &cc_vk_state.fb_w, &cc_vk_state.fb_h);
    VkExtent2D extent = caps.currentExtent;
    if (extent.width == UINT32_MAX) extent = (VkExtent2D){(uint32_t)cc_vk_state.fb_w, (uint32_t)cc_vk_state.fb_h};
    uint32_t images = caps.minImageCount + 1;
    if (images < 3) images = 3; /* with two frames in flight and one image on the display, a third is free to acquire */
    if (caps.maxImageCount != 0 && images > caps.maxImageCount) images = caps.maxImageCount;
    VkSwapchainKHR old = cc_vk_state.swapchain;
    cc_vk_state.present_mode = choose_present_mode();
    VkSwapchainCreateInfoKHR info = {
        .sType = VK_STRUCTURE_TYPE_SWAPCHAIN_CREATE_INFO_KHR,
        .surface = cc_vk_state.surface,
        .minImageCount = images,
        .imageFormat = cc_vk_state.format.format,
        .imageColorSpace = cc_vk_state.format.colorSpace,
        .imageExtent = extent,
        .imageArrayLayers = 1,
        .imageUsage = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT,
        .imageSharingMode = VK_SHARING_MODE_EXCLUSIVE,
        .preTransform = caps.currentTransform,
        .compositeAlpha = VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR,
        .presentMode = cc_vk_state.present_mode,
        .clipped = VK_TRUE,
        .oldSwapchain = old,
    };
    check(vkCreateSwapchainKHR(cc_vk_state.device, &info, NULL, &cc_vk_state.swapchain), "cc_vk: vkCreateSwapchainKHR failed");
    vkDestroySwapchainKHR(cc_vk_state.device, old, NULL);
    cc_vk_state.extent = extent;
    cc_vk_state.image_count = CC_VK_MAX_IMAGES;
    check(vkGetSwapchainImagesKHR(cc_vk_state.device, cc_vk_state.swapchain, &cc_vk_state.image_count, cc_vk_state.images), "cc_vk: vkGetSwapchainImagesKHR failed");
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        t->colour = device_image(cc_vk_state.format.format, extent.width, extent.height, 1, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->colour_memory);
        t->colour_view = image_view(t->colour, cc_vk_state.format.format, VK_IMAGE_ASPECT_COLOR_BIT, 1);
        t->depth = device_image(VK_FORMAT_D32_SFLOAT, extent.width, extent.height, 1, VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->depth_memory);
        t->depth_view = image_view(t->depth, VK_FORMAT_D32_SFLOAT, VK_IMAGE_ASPECT_DEPTH_BIT, 1);
        VkImageView views[2] = {t->colour_view, t->depth_view};
        t->main_fb = framebuffer(CC_PASS_MAIN, 2, views, extent.width, extent.height);
    }
    if (cc_vk_state.hdr_on) create_hdr_targets();
    VkSemaphoreCreateInfo semaphore = {.sType = VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO};
    for (uint32_t i = 0; i < cc_vk_state.image_count; i++) {
        cc_vk_state.views[i] = image_view(cc_vk_state.images[i], cc_vk_state.format.format, VK_IMAGE_ASPECT_COLOR_BIT, 1);
        cc_vk_state.framebuffers[i] = framebuffer(CC_PASS_FINAL, 1, &cc_vk_state.views[i], extent.width, extent.height);
        check(vkCreateSemaphore(cc_vk_state.device, &semaphore, NULL, &cc_vk_state.rendered[i]), "cc_vk: vkCreateSemaphore failed");
    }
    cc_vk_state.stale = 0;
}

/* Points the sets that cc_vk_fullscreen samples at the targets as they are now (no frame is in flight). Without the float targets
 * (cc_vk_state.hdr_on 0) their sets point at the colour target: a set must name an image, and no draw samples them then. */
static void write_source_sets(void) {
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        VkDescriptorImageInfo images[5 + CC_VK_BLOOM_LEVELS] = {
            {cc_vk_state.sampler, t->colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL},
            {cc_vk_state.sampler, t->depth_view, VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL},
            {cc_vk_state.sampler, t->shadow_view, VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL},
            {cc_vk_state.linear_sampler, cc_vk_state.hdr_on ? t->hdr_view : t->colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL},
        };
        VkWriteDescriptorSet writes[5 + CC_VK_BLOOM_LEVELS];
        for (int k = 0; k < 4 + CC_VK_BLOOM_LEVELS; k++) {
            if (k >= 4) images[k] = (VkDescriptorImageInfo){cc_vk_state.linear_sampler, cc_vk_state.hdr_on ? t->bloom_view[k - 4] : t->colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL};
            writes[k] = (VkWriteDescriptorSet){.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = k < 4 ? t->source_set[k] : t->bloom_set[k - 4], .dstBinding = 0, .descriptorCount = 1,
                                               .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &images[k]};
        }
        images[4 + CC_VK_BLOOM_LEVELS] = (VkDescriptorImageInfo){cc_vk_state.linear_sampler, cc_vk_state.hdr_on ? t->volume_view : t->colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL};
        writes[4 + CC_VK_BLOOM_LEVELS] = (VkWriteDescriptorSet){.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = t->volume_set, .dstBinding = 0, .descriptorCount = 1,
                                                                .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &images[4 + CC_VK_BLOOM_LEVELS]};
        vkUpdateDescriptorSets(cc_vk_state.device, 5 + CC_VK_BLOOM_LEVELS, writes, 0, NULL);
    }
}

static void all_complete(void);
static void submit_wait(VkCommandBuffer cmd, const char *what);

static void recreate_swapchain(void) {
    check(vkDeviceWaitIdle(cc_vk_state.device), "cc_vk: vkDeviceWaitIdle failed");
    all_complete();
    destroy_swapchain_images();
    create_swapchain();
    write_source_sets();
}

/* Switches the float targets of the HDR pass on or off (shim-abi section 9; CC-0071): between frames; a negative `on` changes
 * nothing. Returns their bytes (8 a texel, every frame in flight), 0 while off. */
int32_t cc_vk_hdr_targets(int32_t on) {
    if (on >= 0 && (on != 0) != cc_vk_state.hdr_on) {
        check(vkDeviceWaitIdle(cc_vk_state.device), "cc_vk_hdr_targets: vkDeviceWaitIdle failed");
        all_complete();
        if (cc_vk_state.hdr_on) destroy_hdr_targets();
        cc_vk_state.hdr_on = on != 0;
        if (cc_vk_state.hdr_on) create_hdr_targets();
        write_source_sets();
    }
    if (!cc_vk_state.hdr_on) return 0;
    const target_t *t = &cc_vk_state.target[0];
    uint32_t texels = 2 * cc_vk_state.extent.width * cc_vk_state.extent.height + t->volume_extent.width * t->volume_extent.height;
    for (int k = 0; k < CC_VK_BLOOM_LEVELS; k++) texels += t->bloom_extent[k].width * t->bloom_extent[k].height;
    return (int32_t)(texels * 8 * CC_VK_FRAMES);
}

static VkShaderModule shader(const unsigned char *code, size_t size) {
    VkShaderModuleCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
        .codeSize = size,
        .pCode = (const uint32_t *)(const void *)code,
    };
    VkShaderModule module;
    check(vkCreateShaderModule(cc_vk_state.device, &info, NULL, &module), "cc_vk_init: vkCreateShaderModule failed");
    return module;
}

static void create_layouts(void) {
    VkDescriptorSetLayoutBinding binding = {
        .binding = 0,
        .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER,
        .descriptorCount = 1,
        .stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT,
    };
    VkDescriptorSetLayoutCreateInfo set_info = {
        .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO,
        .bindingCount = 1,
        .pBindings = &binding,
    };
    check(vkCreateDescriptorSetLayout(cc_vk_state.device, &set_info, NULL, &cc_vk_state.set_layout), "cc_vk_init: vkCreateDescriptorSetLayout failed");
    /* Set 1 (one per frame slot): the light map, read by the vertex stage, the parameter block and the slot's shadow target (CC-0070). */
    VkDescriptorSetLayoutBinding frame_bindings[7] = {
        {.binding = 6, .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT}, /* CC-0071: the slot's mirror target */
        {.binding = 5, .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT}, /* CC-0071: the slot's scene target */
        {.binding = 4, .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT}, /* CC-0071: the slot's second shadow target */
        {.binding = 3, .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT}, /* CC-0071: the slot's first bloom target */
        {.binding = 0, .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_VERTEX_BIT},
        {.binding = 1, .descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_VERTEX_BIT | VK_SHADER_STAGE_FRAGMENT_BIT},
        {.binding = 2, .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT},
    };
    VkDescriptorSetLayoutCreateInfo frame_info = {
        .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO,
        .bindingCount = 7,
        .pBindings = frame_bindings,
    };
    check(vkCreateDescriptorSetLayout(cc_vk_state.device, &frame_info, NULL, &cc_vk_state.frame_layout), "cc_vk_init: vkCreateDescriptorSetLayout failed");
    VkDescriptorSetLayout set_layouts[2] = {cc_vk_state.set_layout, cc_vk_state.frame_layout};
    VkPushConstantRange push = {VK_SHADER_STAGE_VERTEX_BIT | VK_SHADER_STAGE_FRAGMENT_BIT, 0, 32 * sizeof(float)}; /* matrix, daylight, the 13 floats of the fog, the glint offset */
    VkPipelineLayoutCreateInfo layout_info = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO,
        .setLayoutCount = 2,
        .pSetLayouts = set_layouts,
        .pushConstantRangeCount = 1,
        .pPushConstantRanges = &push,
    };
    check(vkCreatePipelineLayout(cc_vk_state.device, &layout_info, NULL, &cc_vk_state.layout), "cc_vk_init: vkCreatePipelineLayout failed");
    VkDescriptorPoolSize sizes[2] = {{VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, CC_VK_MAX_SETS + (11 + CC_VK_BLOOM_LEVELS) * CC_VK_FRAMES}, {VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER, CC_VK_FRAMES}}; /* per slot: light map, the two shadow targets, first bloom target, the scene and mirror targets, four source sets, the bloom sets, the set of the light in the air */
    VkDescriptorPoolCreateInfo pool_info = {
        .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO,
        .flags = VK_DESCRIPTOR_POOL_CREATE_FREE_DESCRIPTOR_SET_BIT,
        .maxSets = CC_VK_MAX_SETS + (6 + CC_VK_BLOOM_LEVELS) * CC_VK_FRAMES,
        .poolSizeCount = 2,
        .pPoolSizes = sizes,
    };
    check(vkCreateDescriptorPool(cc_vk_state.device, &pool_info, NULL, &cc_vk_state.pool), "cc_vk_init: vkCreateDescriptorPool failed");
    VkSamplerCreateInfo sampler = {
        .sType = VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO,
        .magFilter = VK_FILTER_NEAREST,
        .minFilter = VK_FILTER_NEAREST,
        .mipmapMode = VK_SAMPLER_MIPMAP_MODE_NEAREST,
        .addressModeU = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE,
        .addressModeV = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE,
        .addressModeW = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE,
    };
    check(vkCreateSampler(cc_vk_state.device, &sampler, NULL, &cc_vk_state.sampler), "cc_vk_init: vkCreateSampler failed");
    sampler.addressModeU = sampler.addressModeV = sampler.addressModeW = VK_SAMPLER_ADDRESS_MODE_REPEAT;
    check(vkCreateSampler(cc_vk_state.device, &sampler, NULL, &cc_vk_state.repeat_sampler), "cc_vk_init: vkCreateSampler failed");
    /* The sampler of textures with mip levels (12 §2.4): linear filtering through the whole chain. */
    sampler.minFilter = VK_FILTER_LINEAR;
    sampler.magFilter = VK_FILTER_NEAREST; /* a texel larger than a pixel stays crisp (12 section 2.4): the held item's extruded pixels */
    sampler.mipmapMode = VK_SAMPLER_MIPMAP_MODE_LINEAR;
    sampler.maxLod = VK_LOD_CLAMP_NONE;
    check(vkCreateSampler(cc_vk_state.device, &sampler, NULL, &cc_vk_state.mip_repeat_sampler), "cc_vk_init: vkCreateSampler failed");
    sampler.addressModeU = sampler.addressModeV = sampler.addressModeW = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
    check(vkCreateSampler(cc_vk_state.device, &sampler, NULL, &cc_vk_state.mip_sampler), "cc_vk_init: vkCreateSampler failed");
    /* The light map's sampler (12 section 1.8): linear both ways, one level. */
    sampler.magFilter = VK_FILTER_LINEAR;
    sampler.mipmapMode = VK_SAMPLER_MIPMAP_MODE_NEAREST;
    sampler.maxLod = 0;
    check(vkCreateSampler(cc_vk_state.device, &sampler, NULL, &cc_vk_state.linear_sampler), "cc_vk_init: vkCreateSampler failed");
    /* The frame slots' sets and parameter buffers (zeroes until cc_vk_params). */
    static const float zero[CC_VK_PARAMS];
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        VkDescriptorSetAllocateInfo alloc = {
            .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
            .descriptorPool = cc_vk_state.pool,
            .descriptorSetCount = 1,
            .pSetLayouts = &cc_vk_state.frame_layout,
        };
        check(vkAllocateDescriptorSets(cc_vk_state.device, &alloc, &cc_vk_state.frame_set[i]), "cc_vk_init: vkAllocateDescriptorSets failed");
        cc_vk_state.param_buffer[i] = host_buffer(VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT, zero, sizeof zero, &cc_vk_state.param_memory[i]);
    }
}

/* Pipeline `p` of `pass`: opaque (depth test + write, no blend), translucent (depth test, no write, alpha blend), UI (no depth, alpha
 * blend), depth only (depth test + write, no colour attachment) or fullscreen (no vertex input, no depth, no blend) (shim-abi §9). */
static void create_pipeline(int pass, int p, VkShaderModule vert, VkShaderModule frag) {
    VkPipelineShaderStageCreateInfo stages[2] = {
        {.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, .stage = VK_SHADER_STAGE_VERTEX_BIT, .module = vert, .pName = "main"},
        {.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, .stage = VK_SHADER_STAGE_FRAGMENT_BIT, .module = frag, .pName = "main"},
    };
    VkVertexInputBindingDescription binding = {0, sizeof(cc_vertex), VK_VERTEX_INPUT_RATE_VERTEX};
    VkVertexInputAttributeDescription attributes[6] = {
        {0, 0, VK_FORMAT_R32G32B32_SFLOAT, 0},
        {1, 0, VK_FORMAT_R32G32_SFLOAT, 12},
        {2, 0, VK_FORMAT_R32_SFLOAT, 20},
        {3, 0, VK_FORMAT_R32_SFLOAT, 24},
        {4, 0, VK_FORMAT_R32_SFLOAT, 28},
        {5, 0, VK_FORMAT_R32G32B32_SFLOAT, 32},
    };
    VkPipelineVertexInputStateCreateInfo input = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO,
        .vertexBindingDescriptionCount = p < CC_PIPE_FULLSCREEN,
        .pVertexBindingDescriptions = &binding,
        .vertexAttributeDescriptionCount = p < CC_PIPE_FULLSCREEN ? 6 : 0,
        .pVertexAttributeDescriptions = attributes,
    };
    VkPipelineInputAssemblyStateCreateInfo assembly = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO,
        .topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST,
    };
    VkPipelineViewportStateCreateInfo viewport = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO,
        .viewportCount = 1,
        .scissorCount = 1,
    };
    VkPipelineRasterizationStateCreateInfo raster = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO,
        .polygonMode = VK_POLYGON_MODE_FILL,
        .cullMode = p == CC_PIPE_TRANSLUCENT_CULL || p == CC_PIPE_OPAQUE_CULL ? VK_CULL_MODE_BACK_BIT : VK_CULL_MODE_NONE,
        .frontFace = VK_FRONT_FACE_CLOCKWISE,
        .depthBiasEnable = p == CC_PIPE_CRUMBLING || p == CC_PIPE_GLINT,
        .depthBiasConstantFactor = -10.0f,
        .depthBiasSlopeFactor = -1.0f,
        .lineWidth = 1.0f,
    };
    VkPipelineMultisampleStateCreateInfo multisample = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO,
        .rasterizationSamples = VK_SAMPLE_COUNT_1_BIT,
    };
    VkPipelineDepthStencilStateCreateInfo depth = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_DEPTH_STENCIL_STATE_CREATE_INFO,
        .depthTestEnable = p != CC_PIPE_UI && p < CC_PIPE_FULLSCREEN,
        .depthWriteEnable = p == CC_PIPE_OPAQUE || p == CC_PIPE_OPAQUE_CULL || p == CC_PIPE_DEPTH,
        .depthCompareOp = p == CC_PIPE_CRUMBLING || p == CC_PIPE_OPAQUE || p == CC_PIPE_OPAQUE_CULL || p == CC_PIPE_GLINT || p == CC_PIPE_DEPTH ? VK_COMPARE_OP_LESS_OR_EQUAL : VK_COMPARE_OP_LESS, /* the solid layers pass equal depth: a block's overlay element lies in the plane of its base */
    };
    VkPipelineColorBlendAttachmentState blend = {
        .blendEnable = p != CC_PIPE_OPAQUE && p != CC_PIPE_OPAQUE_CULL && p != CC_PIPE_FULLSCREEN,
        .srcColorBlendFactor = p == CC_PIPE_CRUMBLING ? VK_BLEND_FACTOR_DST_COLOR : p == CC_PIPE_GLINT ? VK_BLEND_FACTOR_SRC_COLOR : p == CC_PIPE_FULLSCREEN_ADD ? VK_BLEND_FACTOR_ONE : VK_BLEND_FACTOR_SRC_ALPHA,
        .dstColorBlendFactor = p == CC_PIPE_CRUMBLING ? VK_BLEND_FACTOR_SRC_COLOR : p == CC_PIPE_GLINT ? VK_BLEND_FACTOR_ONE : p == CC_PIPE_FULLSCREEN_ADD ? VK_BLEND_FACTOR_SRC_ALPHA : VK_BLEND_FACTOR_ONE_MINUS_SRC_ALPHA, /* the adding pipeline keeps target x source alpha: all of it for the bloom chain (alpha 1), what the air lets through for cc_vk_volume */
        .colorBlendOp = VK_BLEND_OP_ADD,
        .srcAlphaBlendFactor = p == CC_PIPE_GLINT ? VK_BLEND_FACTOR_ZERO : VK_BLEND_FACTOR_ONE,
        .dstAlphaBlendFactor = p == CC_PIPE_CRUMBLING ? VK_BLEND_FACTOR_ZERO : p == CC_PIPE_GLINT ? VK_BLEND_FACTOR_ONE : VK_BLEND_FACTOR_ONE_MINUS_SRC_ALPHA,
        .alphaBlendOp = VK_BLEND_OP_ADD,
        /* CC-0130: the depth-only pipeline of a pass with a colour target (the water mask) writes no colour. */
        .colorWriteMask = p == CC_PIPE_DEPTH ? 0 : VK_COLOR_COMPONENT_R_BIT | VK_COLOR_COMPONENT_G_BIT | VK_COLOR_COMPONENT_B_BIT | VK_COLOR_COMPONENT_A_BIT,
    };
    VkPipelineColorBlendStateCreateInfo colour = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO,
        .attachmentCount = pass != CC_PASS_SHADOW,
        .pAttachments = &blend,
    };
    VkDynamicState dynamic_states[2] = {VK_DYNAMIC_STATE_VIEWPORT, VK_DYNAMIC_STATE_SCISSOR};
    VkPipelineDynamicStateCreateInfo dynamic = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO,
        .dynamicStateCount = 2,
        .pDynamicStates = dynamic_states,
    };
    VkGraphicsPipelineCreateInfo info = {
        .sType = VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO,
        .stageCount = 2,
        .pStages = stages,
        .pVertexInputState = &input,
        .pInputAssemblyState = &assembly,
        .pViewportState = &viewport,
        .pRasterizationState = &raster,
        .pMultisampleState = &multisample,
        .pDepthStencilState = &depth,
        .pColorBlendState = &colour,
        .pDynamicState = &dynamic,
        .layout = cc_vk_state.layout,
        .renderPass = cc_vk_state.render_pass[pass],
    };
    check(vkCreateGraphicsPipelines(cc_vk_state.device, VK_NULL_HANDLE, 1, &info, NULL, &cc_vk_state.pipelines[pass][p]), "cc_vk_init: vkCreateGraphicsPipelines failed");
}

static void create_pipelines(void) {
    VkShaderModule world_vert = shader(spv_world_vert, sizeof spv_world_vert);
    VkShaderModule main_frag = shader(spv_world_frag, sizeof spv_world_frag);
    VkShaderModule hdr_frag = shader(spv_world_hdr_frag, sizeof spv_world_hdr_frag); /* CC-0071: the vibrant shading is the HDR pass's alone */
    VkShaderModule crumble_frag = shader(spv_crumble_frag, sizeof spv_crumble_frag);
    VkShaderModule ui_vert = shader(spv_ui_vert, sizeof spv_ui_vert);
    VkShaderModule ui_frag = shader(spv_ui_frag, sizeof spv_ui_frag);
    for (int pass = CC_PASS_MAIN; pass <= CC_PASS_HDR; pass++) { /* the main pass and its float twin (CC-0071) */
        VkShaderModule world_frag = pass == CC_PASS_HDR ? hdr_frag : main_frag;
        create_pipeline(pass, CC_PIPE_OPAQUE, world_vert, world_frag);
        create_pipeline(pass, CC_PIPE_TRANSLUCENT, world_vert, world_frag);
        create_pipeline(pass, CC_PIPE_UI, ui_vert, ui_frag);
        create_pipeline(pass, CC_PIPE_TRANSLUCENT_CULL, world_vert, world_frag);
        create_pipeline(pass, CC_PIPE_CRUMBLING, world_vert, crumble_frag);
        create_pipeline(pass, CC_PIPE_GLINT, world_vert, world_frag);
        create_pipeline(pass, CC_PIPE_OPAQUE_CULL, world_vert, world_frag);
    }
    VkShaderModule depth_vert = shader(spv_depth_vert, sizeof spv_depth_vert);
    VkShaderModule depth_frag = shader(spv_depth_frag, sizeof spv_depth_frag);
    VkShaderModule fullscreen_vert = shader(spv_fullscreen_vert, sizeof spv_fullscreen_vert);
    VkShaderModule fullscreen_frag = shader(spv_fullscreen_frag, sizeof spv_fullscreen_frag);
    create_pipeline(CC_PASS_SHADOW, CC_PIPE_DEPTH, depth_vert, depth_frag);
    create_pipeline(CC_PASS_MAIN, CC_PIPE_DEPTH, depth_vert, depth_frag); /* CC-0130: the water mask (34-8 section 7.4) */
    create_pipeline(CC_PASS_HDR, CC_PIPE_DEPTH, depth_vert, depth_frag);
    create_pipeline(CC_PASS_FINAL, CC_PIPE_UI, ui_vert, ui_frag);
    create_pipeline(CC_PASS_FINAL, CC_PIPE_FULLSCREEN, fullscreen_vert, fullscreen_frag);
    /* CC-0071: the glint of the UI's item icons in the final pass; the bloom chain's pipelines (one render pass serves both ways: the
     * two differ only in what they keep of the target). */
    create_pipeline(CC_PASS_FINAL, CC_PIPE_GLINT, world_vert, main_frag);
    create_pipeline(CC_PASS_BLOOM, CC_PIPE_FULLSCREEN, fullscreen_vert, fullscreen_frag);
    create_pipeline(CC_PASS_BLOOM, CC_PIPE_FULLSCREEN_ADD, fullscreen_vert, fullscreen_frag);
    create_pipeline(CC_PASS_HDR, CC_PIPE_FULLSCREEN_ADD, fullscreen_vert, fullscreen_frag); /* cc_vk_volume adds the light in the air */
    /* CC-0071: the mirror pass's pipelines: the world and UI vertex shaders and the HDR world shader compiled with MIRROR. */
    VkShaderModule mirror_vert = shader(spv_world_mirror_vert, sizeof spv_world_mirror_vert);
    VkShaderModule mirror_frag = shader(spv_world_hdr_mirror_frag, sizeof spv_world_hdr_mirror_frag);
    VkShaderModule mirror_ui_vert = shader(spv_ui_mirror_vert, sizeof spv_ui_mirror_vert);
    create_pipeline(CC_PASS_MIRROR, CC_PIPE_OPAQUE, mirror_vert, mirror_frag);
    create_pipeline(CC_PASS_MIRROR, CC_PIPE_TRANSLUCENT, mirror_vert, mirror_frag);
    create_pipeline(CC_PASS_MIRROR, CC_PIPE_UI, mirror_ui_vert, ui_frag);
    create_pipeline(CC_PASS_MIRROR, CC_PIPE_TRANSLUCENT_CULL, mirror_vert, mirror_frag);
    create_pipeline(CC_PASS_MIRROR, CC_PIPE_OPAQUE_CULL, mirror_vert, mirror_frag);
    vkDestroyShaderModule(cc_vk_state.device, mirror_vert, NULL);
    vkDestroyShaderModule(cc_vk_state.device, mirror_frag, NULL);
    vkDestroyShaderModule(cc_vk_state.device, mirror_ui_vert, NULL);
    vkDestroyShaderModule(cc_vk_state.device, depth_vert, NULL);
    vkDestroyShaderModule(cc_vk_state.device, depth_frag, NULL);
    vkDestroyShaderModule(cc_vk_state.device, fullscreen_vert, NULL);
    vkDestroyShaderModule(cc_vk_state.device, fullscreen_frag, NULL);
    vkDestroyShaderModule(cc_vk_state.device, crumble_frag, NULL);
    vkDestroyShaderModule(cc_vk_state.device, world_vert, NULL);
    vkDestroyShaderModule(cc_vk_state.device, main_frag, NULL);
    vkDestroyShaderModule(cc_vk_state.device, hdr_frag, NULL);
    vkDestroyShaderModule(cc_vk_state.device, ui_vert, NULL);
    vkDestroyShaderModule(cc_vk_state.device, ui_frag, NULL);
}

static void create_frame_objects(void) {
    VkCommandPoolCreateInfo pool = {
        .sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO,
        .flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT,
        .queueFamilyIndex = cc_vk_state.family,
    };
    check(vkCreateCommandPool(cc_vk_state.device, &pool, NULL, &cc_vk_state.commands), "cc_vk_init: vkCreateCommandPool failed");
    VkSemaphoreCreateInfo semaphore = {.sType = VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO};
    VkFenceCreateInfo fence = {.sType = VK_STRUCTURE_TYPE_FENCE_CREATE_INFO, .flags = VK_FENCE_CREATE_SIGNALED_BIT};
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        cc_vk_state.cmd[i] = command_buffer();
        check(vkCreateSemaphore(cc_vk_state.device, &semaphore, NULL, &cc_vk_state.acquired[i]), "cc_vk_init: vkCreateSemaphore failed");
        check(vkCreateFence(cc_vk_state.device, &fence, NULL, &cc_vk_state.done[i]), "cc_vk_init: vkCreateFence failed");
    }
    /* CC_GPU_STATS: two timestamps (render pass start and end) per slot, when the queue family can write them. */
    VkPhysicalDeviceProperties properties;
    VkQueueFamilyProperties families[16];
    uint32_t family_count = 16;
    vkGetPhysicalDeviceProperties(cc_vk_state.gpu, &properties);
    vkGetPhysicalDeviceQueueFamilyProperties(cc_vk_state.gpu, &family_count, families);
    cc_vk_state.timestamp_period = properties.limits.timestampPeriod;
    VkQueryPoolCreateInfo queries = {.sType = VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO, .queryType = VK_QUERY_TYPE_TIMESTAMP, .queryCount = 2 * CC_VK_FRAMES};
    int timestamps = stats.on && families[cc_vk_state.family].timestampValidBits > 0 && properties.limits.timestampPeriod > 0;
    if (timestamps && vkCreateQueryPool(cc_vk_state.device, &queries, NULL, &cc_vk_state.queries) != VK_SUCCESS) cc_vk_state.queries = VK_NULL_HANDLE;
}

/* The shadow pass's depth target of each frame in flight, left readable by shaders (a frame may sample it without having drawn the
 * shadow pass), and the sets cc_vk_fullscreen samples the targets through. */
static void create_shadow_targets(void) {
    VkCommandBuffer cmd = command_buffer();
    begin(cmd);
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        t->shadow = device_image(VK_FORMAT_D32_SFLOAT, CC_VK_SHADOW_SIZE, CC_VK_SHADOW_SIZE, 1, VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->shadow_memory);
        t->shadow_view = image_view(t->shadow, VK_FORMAT_D32_SFLOAT, VK_IMAGE_ASPECT_DEPTH_BIT, 1);
        t->shadow_fb = framebuffer(CC_PASS_SHADOW, 1, &t->shadow_view, CC_VK_SHADOW_SIZE, CC_VK_SHADOW_SIZE);
        t->shadow_far = device_image(VK_FORMAT_D32_SFLOAT, CC_VK_SHADOW_SIZE, CC_VK_SHADOW_SIZE, 1, VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t->shadow_far_memory);
        t->shadow_far_view = image_view(t->shadow_far, VK_FORMAT_D32_SFLOAT, VK_IMAGE_ASPECT_DEPTH_BIT, 1);
        t->shadow_far_fb = framebuffer(CC_PASS_SHADOW, 1, &t->shadow_far_view, CC_VK_SHADOW_SIZE, CC_VK_SHADOW_SIZE);
        VkImageMemoryBarrier b = {
            .sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER,
            .dstAccessMask = VK_ACCESS_SHADER_READ_BIT,
            .oldLayout = VK_IMAGE_LAYOUT_UNDEFINED,
            .newLayout = VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL,
            .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
            .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
            .image = t->shadow,
            .subresourceRange = {VK_IMAGE_ASPECT_DEPTH_BIT, 0, 1, 0, 1},
        };
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, 0, 0, NULL, 0, NULL, 1, &b);
        b.image = t->shadow_far;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, 0, 0, NULL, 0, NULL, 1, &b);
        VkDescriptorSetLayout layouts[4] = {cc_vk_state.set_layout, cc_vk_state.set_layout, cc_vk_state.set_layout, cc_vk_state.set_layout};
        _Static_assert(CC_VK_BLOOM_LEVELS == 4, "the bloom sets are allocated four at a time");
        VkDescriptorSetAllocateInfo alloc = {
            .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
            .descriptorPool = cc_vk_state.pool,
            .descriptorSetCount = 4,
            .pSetLayouts = layouts,
        };
        check(vkAllocateDescriptorSets(cc_vk_state.device, &alloc, t->source_set), "cc_vk_init: vkAllocateDescriptorSets failed");
        check(vkAllocateDescriptorSets(cc_vk_state.device, &alloc, t->bloom_set), "cc_vk_init: vkAllocateDescriptorSets failed");
        alloc.descriptorSetCount = 1;
        check(vkAllocateDescriptorSets(cc_vk_state.device, &alloc, &t->volume_set), "cc_vk_init: vkAllocateDescriptorSets failed");
    }
    submit_wait(cmd, "cc_vk_init");
    write_source_sets();
}

int32_t cc_vk_init(void) {
    cc_vk_state.daylight = 1.0f;
    memset(cc_vk_state.fog, 0, sizeof cc_vk_state.fog);
    cc_vk_state.fog[6] = cc_vk_state.fog[7] = 1.0f;
    cc_vk_state.fog[9] = 1.0f;
    cc_vk_state.fog[11] = 1e9f;
    cc_vk_state.fog[12] = 2e9f;
    cc_vk_state.fog[4] = 1e9f;
    cc_vk_state.fog[5] = 2e9f;
    cc_vk_state.glint_uv[0] = cc_vk_state.glint_uv[1] = 0.0f;
    const char *stats_env = getenv("CC_GPU_STATS"), *inflight_env = getenv("CC_VK_INFLIGHT");
    memset(&stats, 0, sizeof stats);
    stats.on = stats_env != NULL && strcmp(stats_env, "1") == 0;
    stats.report_t = stat_now();
    cc_vk_state.in_flight = inflight_env != NULL && strcmp(inflight_env, "1") == 0 ? 1 : CC_VK_FRAMES;
    create_instance();
    create_device();
    create_render_passes();
    cc_vk_state.swapchain = VK_NULL_HANDLE;
    create_swapchain();
    create_layouts();
    create_pipelines();
    create_frame_objects();
    create_shadow_targets();
    memset(cc_vk_state.params, 0, sizeof cc_vk_state.params);
    static uint8_t white[16 * 16 * 4];
    memset(white, 255, sizeof white);
    return cc_vk_lightmap(white);
}

/* ---- textures and meshes ---------------------------------------------------------------------- */

/* Batched texture updates are submitted without waiting for the queue (cc_vk_texture_update_end): each submission keeps its command
 * buffer and staging buffers here, with a fence, until the frame after it has completed (the stamp, as for garbage) or the ring slot
 * is needed again. */
#define CC_UPDATE_BATCH_MAX 256
typedef struct {
    VkFence fence;
    VkCommandBuffer cmd;
    int pending;
    uint64_t stamp;
    int count;
    VkBuffer buffer[CC_UPDATE_BATCH_MAX];
    VkDeviceMemory memory[CC_UPDATE_BATCH_MAX];
} upload_t;
#define CC_VK_UPLOADS 8
static upload_t uploads[CC_VK_UPLOADS];
static uint32_t upload_next;

/* Waits for the upload's fence, then frees what it held. */
static void upload_retire(upload_t *u) {
    if (!u->pending) return;
    check(vkWaitForFences(cc_vk_state.device, 1, &u->fence, VK_TRUE, UINT64_MAX), "cc_vk_texture_update_end: vkWaitForFences failed");
    check(vkResetFences(cc_vk_state.device, 1, &u->fence), "cc_vk_texture_update_end: vkResetFences failed");
    for (int i = 0; i < u->count; i++) {
        vkDestroyBuffer(cc_vk_state.device, u->buffer[i], NULL);
        vkFreeMemory(cc_vk_state.device, u->memory[i], NULL);
    }
    vkFreeCommandBuffers(cc_vk_state.device, cc_vk_state.commands, 1, &u->cmd);
    u->pending = 0;
}

/* Every submitted command has finished (the queue or the device was waited for idle): the frames and the uploads are complete. */
static void all_complete(void) {
    cc_vk_state.frames_completed = cc_vk_state.frames_submitted;
    for (int i = 0; i < CC_VK_UPLOADS; i++) upload_retire(&uploads[i]);
}

int cc_vk_uploads_pending(void) {
    int pending = 0;
    for (int i = 0; i < CC_VK_UPLOADS; i++) pending += uploads[i].pending;
    return pending;
}

/* Submits and waits for a one-shot command buffer, then frees it. */
static void submit_wait(VkCommandBuffer cmd, const char *what) {
    double t = stat_now();
    char message[64];
    snprintf(message, sizeof message, "%s: vkEndCommandBuffer failed", what);
    check(vkEndCommandBuffer(cmd), message);
    VkSubmitInfo submit = {.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO, .commandBufferCount = 1, .pCommandBuffers = &cmd};
    snprintf(message, sizeof message, "%s: vkQueueSubmit failed", what);
    check(vkQueueSubmit(cc_vk_state.queue, 1, &submit, VK_NULL_HANDLE), message);
    snprintf(message, sizeof message, "%s: vkQueueWaitIdle failed", what);
    check(vkQueueWaitIdle(cc_vk_state.queue), message);
    vkFreeCommandBuffers(cc_vk_state.device, cc_vk_state.commands, 1, &cmd);
    all_complete();
    stats.w.idle += stat_now() - t;
    stats.w.idle_waits++;
}

/* sRGB transfer function of 12 §2.3 (ARGB.meanLinear): 8-bit sRGB channel to linear light and back. */
static double srgb_to_linear(int c) {
    double v = c / 255.0;
    return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4);
}

static uint8_t linear_to_srgb(double x) {
    double v = x <= 0.0031308 ? 12.92 * x : 1.055 * pow(x, 1.0 / 2.4) - 0.055;
    int c = (int)(v * 255.0 + 0.5);
    return (uint8_t)(c < 0 ? 0 : c > 255 ? 255 : c);
}

static double srgb_lut[256];
static int srgb_lut_ready;

static void init_lut(void) {
    if (srgb_lut_ready) return;
    for (int i = 0; i < 256; i++) srgb_lut[i] = srgb_to_linear(i);
    srgb_lut_ready = 1;
}

/* One pixel (x, y) of the next level (nw wide) from the lw x lh level `src` (12 §2.3). */
static void mip_pixel(const uint8_t *src, int32_t lw, int32_t lh, int32_t nw, int32_t x, int32_t y, uint8_t *dst) {
    int32_t x1 = 2 * x + 1 < lw ? 2 * x + 1 : lw - 1, y1 = 2 * y + 1 < lh ? 2 * y + 1 : lh - 1;
    const uint8_t *p[4] = {src + (2 * y * lw + 2 * x) * 4, src + (2 * y * lw + x1) * 4, src + (y1 * lw + 2 * x) * 4, src + (y1 * lw + x1) * 4};
    uint8_t *o = dst + (y * nw + x) * 4;
    for (int c = 0; c < 3; c++) o[c] = linear_to_srgb((srgb_lut[p[0][c]] + srgb_lut[p[1][c]] + srgb_lut[p[2][c]] + srgb_lut[p[3][c]]) / 4.0);
    o[3] = (uint8_t)((p[0][3] + p[1][3] + p[2][3] + p[3][3]) / 4);
}

/* Builds every mip level of a w x h RGBA image on the host, level after level, into one allocation (levels
 * follow each other, level 0 first). Each pixel is the mean of a 2 x 2 block of the previous level (12 §2.3):
 * colour channels averaged in linear light, alpha the integer mean (sum / 4). */
static uint8_t *build_chain(const uint8_t *base, int32_t w, int32_t h, uint32_t mips, VkDeviceSize *total) {
    init_lut();
    VkDeviceSize size = 0;
    for (int32_t lw = w, lh = h, i = 0; i < (int32_t)mips; i++, lw = lw > 1 ? lw / 2 : 1, lh = lh > 1 ? lh / 2 : 1)
        size += (VkDeviceSize)lw * (VkDeviceSize)lh * 4;
    uint8_t *chain = malloc((size_t)size);
    if (chain == NULL) cc_fatal("cc_vk_texture: out of memory");
    memcpy(chain, base, (size_t)w * (size_t)h * 4);
    const uint8_t *src = chain;
    uint8_t *dst = chain + (size_t)w * (size_t)h * 4;
    int32_t lw = w, lh = h;
    for (uint32_t i = 1; i < mips; i++) {
        int32_t nw = lw > 1 ? lw / 2 : 1, nh = lh > 1 ? lh / 2 : 1;
        for (int32_t y = 0; y < nh; y++)
            for (int32_t x = 0; x < nw; x++) mip_pixel(src, lw, lh, nw, x, y, dst);
        src = dst;
        dst += (size_t)nw * (size_t)nh * 4;
        lw = nw;
        lh = nh;
    }
    *total = size;
    return chain;
}

/* Uploads every level of the chain (from build_chain) of a w x h image whose levels are all in
 * TRANSFER_DST_OPTIMAL, then leaves every level readable by shaders. */
static void upload_chain(VkCommandBuffer cmd, VkBuffer staging, VkImage image, int32_t w, int32_t h, uint32_t mips) {
    VkBufferImageCopy regions[32];
    VkDeviceSize offset = 0;
    int32_t lw = w, lh = h;
    for (uint32_t i = 0; i < mips; i++) {
        regions[i] = (VkBufferImageCopy){
            .bufferOffset = offset,
            .imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, i, 0, 1},
            .imageExtent = {(uint32_t)lw, (uint32_t)lh, 1},
        };
        offset += (VkDeviceSize)lw * (VkDeviceSize)lh * 4;
        lw = lw > 1 ? lw / 2 : 1;
        lh = lh > 1 ? lh / 2 : 1;
    }
    vkCmdCopyBufferToImage(cmd, staging, image, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, mips, regions);
    barrier_levels(cmd, image, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, VK_ACCESS_TRANSFER_WRITE_BIT,
                   VK_ACCESS_SHADER_READ_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, 0, mips);
}

int32_t cc_vk_texture(int32_t tex_id, int32_t w, int32_t h, const uint8_t *rgba) {
    return cc_vk_texture_ex(tex_id, w, h, rgba, 1);
}

int32_t cc_vk_texture_ex(int32_t tex_id, int32_t w, int32_t h, const uint8_t *rgba, int32_t mip_levels) {
    if (tex_id < CC_TEX_BLOCKS || tex_id > CC_TEX_GLINT_ARMOR || w <= 0 || h <= 0) cc_fatal("cc_vk_texture: invalid texture");
    int32_t longest = w > h ? w : h, most = 1;
    while ((longest >> most) > 0) most++;
    if (mip_levels < 1 || mip_levels > most) cc_fatal("cc_vk_texture_ex: invalid mip level count");
    stats.w.tex_full++;
    uint32_t mips = (uint32_t)mip_levels;
    VkDeviceSize size;
    uint8_t *chain = build_chain(rgba, w, h, mips, &size);
    VkDeviceMemory staging_memory;
    VkBuffer staging = host_buffer(VK_BUFFER_USAGE_TRANSFER_SRC_BIT, chain, size, &staging_memory);
    texture_t t;
    t.pixels = chain; /* kept: every level on the host, so an update recomputes only the changed rectangle */
    t.mips = mips;
    t.width = w;
    t.height = h;
    t.image = device_image(VK_FORMAT_R8G8B8A8_UNORM, (uint32_t)w, (uint32_t)h, mips,
                           VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t.memory);
    t.view = image_view(t.image, VK_FORMAT_R8G8B8A8_UNORM, VK_IMAGE_ASPECT_COLOR_BIT, mips);

    VkCommandBuffer cmd = command_buffer();
    begin(cmd);
    barrier_levels(cmd, t.image, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 0, VK_ACCESS_TRANSFER_WRITE_BIT,
                   VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, 0, mips);
    upload_chain(cmd, staging, t.image, w, h, mips);
    submit_wait(cmd, "cc_vk_texture");
    vkDestroyBuffer(cc_vk_state.device, staging, NULL);
    vkFreeMemory(cc_vk_state.device, staging_memory, NULL);

    VkDescriptorSetAllocateInfo alloc = {
        .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
        .descriptorPool = cc_vk_state.pool,
        .descriptorSetCount = 1,
        .pSetLayouts = &cc_vk_state.set_layout,
    };
    check(vkAllocateDescriptorSets(cc_vk_state.device, &alloc, &t.set), "cc_vk_texture: vkAllocateDescriptorSets failed");
    int repeat = cc_vk_state.wrap[tex_id] == CC_WRAP_REPEAT;
    VkSampler s = mips > 1 ? (repeat ? cc_vk_state.mip_repeat_sampler : cc_vk_state.mip_sampler)
                           : (repeat ? cc_vk_state.repeat_sampler : cc_vk_state.sampler);
    VkDescriptorImageInfo image = {s, t.view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL};
    VkWriteDescriptorSet write = {
        .sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET,
        .dstSet = t.set,
        .descriptorCount = 1,
        .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER,
        .pImageInfo = &image,
    };
    vkUpdateDescriptorSets(cc_vk_state.device, 1, &write, 0, NULL);

    texture_t *old = &cc_vk_state.textures[tex_id];
    free(old->pixels);
    discard((garbage_t){VK_NULL_HANDLE, old->image, old->view, old->memory, old->set, 0});
    *old = t;
    return 0;
}

/* Replaces the rectangle (x, y, w, h) of the base level and regenerates the mip levels (12 §2.3): only the pixels of
 * each level that depend on the rectangle are recomputed (a pixel of level n + 1 reads a 2 x 2 block of level n) and
 * only those rectangles are uploaded; the result equals a rebuild of the whole chain. */
/* A batch of texture updates (cc_vk_texture_update_begin / _end): the updates between them are recorded into one command buffer and
 * submitted, and waited for, once at the end instead of once each. */
static VkCommandBuffer update_batch_cmd = VK_NULL_HANDLE;
static int update_batching = 0;
static int update_batch_count = 0;
static VkBuffer update_batch_buffer[CC_UPDATE_BATCH_MAX];
static VkDeviceMemory update_batch_memory[CC_UPDATE_BATCH_MAX];

/* Submits the batch's command buffer without waiting: the queue runs it in order, before the next frame, and the staging buffers go
 * to an upload ring slot (waiting for the slot's older submission only when all CC_VK_UPLOADS slots are busy). */
static void update_batch_flush(void) {
    if (update_batch_cmd == VK_NULL_HANDLE) return;
    upload_t *u = &uploads[upload_next++ % CC_VK_UPLOADS];
    upload_retire(u);
    if (u->fence == VK_NULL_HANDLE) {
        VkFenceCreateInfo fence = {.sType = VK_STRUCTURE_TYPE_FENCE_CREATE_INFO};
        check(vkCreateFence(cc_vk_state.device, &fence, NULL, &u->fence), "cc_vk_texture_update_end: vkCreateFence failed");
    }
    check(vkEndCommandBuffer(update_batch_cmd), "cc_vk_texture_update_end: vkEndCommandBuffer failed");
    VkSubmitInfo submit = {.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO, .commandBufferCount = 1, .pCommandBuffers = &update_batch_cmd};
    check(vkQueueSubmit(cc_vk_state.queue, 1, &submit, u->fence), "cc_vk_texture_update_end: vkQueueSubmit failed");
    u->cmd = update_batch_cmd;
    u->pending = 1;
    u->stamp = cc_vk_state.frames_submitted + 1;
    u->count = update_batch_count;
    memcpy(u->buffer, update_batch_buffer, (size_t)update_batch_count * sizeof *u->buffer);
    memcpy(u->memory, update_batch_memory, (size_t)update_batch_count * sizeof *u->memory);
    update_batch_cmd = VK_NULL_HANDLE;
    update_batch_count = 0;
}

void cc_vk_texture_update_begin(void) {
    update_batching = 1;
}

void cc_vk_texture_update_end(void) {
    double started = stat_now();
    update_batching = 0;
    update_batch_flush();
    stats.w.upload += stat_now() - started;
}

int32_t cc_vk_texture_update(int32_t tex_id, int32_t x, int32_t y, int32_t w, int32_t h, const uint8_t *rgba) {
    if (tex_id < CC_TEX_BLOCKS || tex_id > CC_TEX_GLINT_ARMOR || cc_vk_state.textures[tex_id].set == VK_NULL_HANDLE) cc_fatal("cc_vk_texture_update: invalid texture");
    texture_t *t = &cc_vk_state.textures[tex_id];
    if (x < 0 || y < 0 || w <= 0 || h <= 0 || x + w > t->width || y + h > t->height) cc_fatal("cc_vk_texture_update: invalid rectangle");
    double started = stat_now();
    stats.w.tex_updates++;
    init_lut();
    for (int32_t row = 0; row < h; row++) memcpy(t->pixels + ((size_t)(y + row) * (size_t)t->width + (size_t)x) * 4, rgba + (size_t)row * (size_t)w * 4, (size_t)w * 4);
    int32_t lw[32], lh[32], x0[32], y0[32], x1[32], y1[32]; /* level size and the inclusive changed rectangle */
    size_t base[32], stage[32], staged = 0, off = 0;
    lw[0] = t->width; lh[0] = t->height;
    x0[0] = x; y0[0] = y; x1[0] = x + w - 1; y1[0] = y + h - 1;
    for (uint32_t i = 0; i < t->mips; i++) {
        base[i] = off;
        off += (size_t)lw[i] * (size_t)lh[i] * 4;
        if (i + 1 < t->mips) {
            lw[i + 1] = lw[i] > 1 ? lw[i] / 2 : 1;
            lh[i + 1] = lh[i] > 1 ? lh[i] / 2 : 1;
            x0[i + 1] = x0[i] / 2; y0[i + 1] = y0[i] / 2;
            x1[i + 1] = x1[i] / 2 < lw[i + 1] ? x1[i] / 2 : lw[i + 1] - 1;
            y1[i + 1] = y1[i] / 2 < lh[i + 1] ? y1[i] / 2 : lh[i + 1] - 1;
        }
        stage[i] = staged;
        staged += (size_t)(x1[i] - x0[i] + 1) * (size_t)(y1[i] - y0[i] + 1) * 4;
    }
    uint8_t *packed = malloc(staged);
    if (packed == NULL) cc_fatal("cc_vk_texture_update: out of memory");
    for (uint32_t i = 0; i < t->mips; i++) {
        if (i > 0)
            for (int32_t py = y0[i]; py <= y1[i]; py++)
                for (int32_t px = x0[i]; px <= x1[i]; px++) mip_pixel(t->pixels + base[i - 1], lw[i - 1], lh[i - 1], lw[i], px, py, t->pixels + base[i]);
        size_t rowbytes = (size_t)(x1[i] - x0[i] + 1) * 4;
        for (int32_t py = y0[i]; py <= y1[i]; py++)
            memcpy(packed + stage[i] + (size_t)(py - y0[i]) * rowbytes, t->pixels + base[i] + ((size_t)py * (size_t)lw[i] + (size_t)x0[i]) * 4, rowbytes);
    }
    VkDeviceMemory staging_memory;
    VkBuffer staging = host_buffer(VK_BUFFER_USAGE_TRANSFER_SRC_BIT, packed, staged, &staging_memory);
    free(packed);
    VkBufferImageCopy regions[32];
    for (uint32_t i = 0; i < t->mips; i++)
        regions[i] = (VkBufferImageCopy){
            .bufferOffset = stage[i],
            .imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, i, 0, 1},
            .imageOffset = {x0[i], y0[i], 0},
            .imageExtent = {(uint32_t)(x1[i] - x0[i] + 1), (uint32_t)(y1[i] - y0[i] + 1), 1},
        };
    if (update_batching && update_batch_count == CC_UPDATE_BATCH_MAX) update_batch_flush();
    VkCommandBuffer cmd;
    if (update_batching && update_batch_cmd != VK_NULL_HANDLE) {
        cmd = update_batch_cmd;
    } else {
        cmd = command_buffer();
        begin(cmd);
        if (update_batching) update_batch_cmd = cmd;
    }
    barrier_levels(cmd, t->image, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, VK_ACCESS_SHADER_READ_BIT,
                   VK_ACCESS_TRANSFER_WRITE_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, 0, t->mips);
    vkCmdCopyBufferToImage(cmd, staging, t->image, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, t->mips, regions);
    barrier_levels(cmd, t->image, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, VK_ACCESS_TRANSFER_WRITE_BIT,
                   VK_ACCESS_SHADER_READ_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, 0, t->mips);
    if (update_batching) {
        update_batch_buffer[update_batch_count] = staging;
        update_batch_memory[update_batch_count] = staging_memory;
        update_batch_count++;
        stats.w.upload += stat_now() - started;
        return 0;
    }
    submit_wait(cmd, "cc_vk_texture_update");
    vkDestroyBuffer(cc_vk_state.device, staging, NULL);
    vkFreeMemory(cc_vk_state.device, staging_memory, NULL);
    return 0;
}

/* The wrap mode of texture `tex_id` for its next cc_vk_texture upload (§9). */
int32_t cc_vk_texture_wrap(int32_t tex_id, int32_t wrap) {
    if (tex_id < CC_TEX_BLOCKS || tex_id > CC_TEX_GLINT_ARMOR || wrap < CC_WRAP_CLAMP || wrap > CC_WRAP_REPEAT) cc_fatal("cc_vk_texture_wrap: invalid texture or mode");
    cc_vk_state.wrap[tex_id] = wrap;
    return 0;
}

/* The light map (shim-abi section 9): a new 16 x 16 image each time; the old one goes once the frames that read it have finished. */
int32_t cc_vk_lightmap(const uint8_t *rgba) {
    VkDeviceMemory staging_memory;
    VkBuffer staging = host_buffer(VK_BUFFER_USAGE_TRANSFER_SRC_BIT, rgba, 16 * 16 * 4, &staging_memory);
    texture_t t = {.mips = 1, .width = 16, .height = 16};
    t.image = device_image(VK_FORMAT_R8G8B8A8_UNORM, 16, 16, 1, VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT | VK_IMAGE_USAGE_SAMPLED_BIT, &t.memory);
    t.view = image_view(t.image, VK_FORMAT_R8G8B8A8_UNORM, VK_IMAGE_ASPECT_COLOR_BIT, 1);
    VkCommandBuffer cmd = command_buffer();
    begin(cmd);
    barrier_levels(cmd, t.image, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 0, VK_ACCESS_TRANSFER_WRITE_BIT,
                   VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, 0, 1);
    upload_chain(cmd, staging, t.image, 16, 16, 1);
    submit_wait(cmd, "cc_vk_lightmap");
    vkDestroyBuffer(cc_vk_state.device, staging, NULL);
    vkFreeMemory(cc_vk_state.device, staging_memory, NULL);
    texture_t *old = &cc_vk_state.lightmap;
    discard((garbage_t){VK_NULL_HANDLE, old->image, old->view, old->memory, VK_NULL_HANDLE, 0});
    *old = t;
    return 0;
}

/* The parameter block of the frames that begin after this call (shim-abi section 9). */
void cc_vk_params(const float *values) {
    memcpy(cc_vk_state.params, values, sizeof cc_vk_state.params);
}

int32_t cc_vk_mesh(int32_t slot, const float *verts, int32_t vertex_count) {
    if (slot < CC_MESH_SLOT_MIN || slot > CC_MESH_SLOT_MAX || vertex_count < 0) cc_fatal("cc_vk_mesh: invalid slot or count");
    double started = stat_now();
    mesh_t *m = &cc_vk_state.meshes[slot];
    discard((garbage_t){m->buffer, VK_NULL_HANDLE, VK_NULL_HANDLE, m->memory, VK_NULL_HANDLE, 0});
    *m = (mesh_t){VK_NULL_HANDLE, VK_NULL_HANDLE, (uint32_t)vertex_count};
    if (vertex_count > 0) m->buffer = host_buffer(VK_BUFFER_USAGE_VERTEX_BUFFER_BIT, verts, (VkDeviceSize)vertex_count * sizeof(cc_vertex), &m->memory);
    stats.w.meshes++;
    stats.w.mesh_verts += (uint64_t)vertex_count;
    stats.w.upload += stat_now() - started;
    return 0;
}

/* ---- frames ----------------------------------------------------------------------------------- */

/* The command buffer of the frame being recorded: slot (frames_submitted mod frames in flight). */
#define FRAME_SLOT (cc_vk_state.frames_submitted % cc_vk_state.in_flight)
#define FRAME_CMD (cc_vk_state.cmd[FRAME_SLOT])

/* What is bound in the frame being recorded (reset by cc_vk_frame_begin): a draw rebinds only what changed. */
static int bound_pipeline;
static VkDescriptorSet bound_set;
/* The passes of the frame being recorded (CC-0070): the pass that is open and the last one begun (-1 none), the extent of the open
 * pass's target and the clear colour of cc_vk_frame_begin (that of a main pass nobody named). */
static int pass_open, pass_last;
static int bloom_done; /* CC-0071: the frame ran cc_vk_bloom */
static int volume_done; /* CC-0071: the frame ran cc_vk_volume */
static int scene_done; /* CC-0071: the frame ran cc_vk_scene */
static int mirror_done; /* CC-0071: the frame ran cc_vk_mirror */
static int shadow_far; /* CC-0071: the frame's shadow pass draws into the second shadow target (cc_vk_shadow_cascade) */
static VkExtent2D pass_extent;
static float frame_clear[4];

/* Begins `pass` on the targets of the frame's slot. */
static void pass_start(int pass, const float *clear_rgba) {
    target_t *t = &cc_vk_state.target[FRAME_SLOT];
    VkCommandBuffer cmd = FRAME_CMD;
    VkClearValue clear[2];
    memcpy(clear[0].color.float32, clear_rgba, 4 * sizeof(float));
    clear[1].depthStencil = (VkClearDepthStencilValue){1.0f, 0};
    if (pass == CC_PASS_SHADOW) clear[0] = clear[1]; /* its only attachment is the depth */
    pass_extent = pass == CC_PASS_SHADOW ? (VkExtent2D){CC_VK_SHADOW_SIZE, CC_VK_SHADOW_SIZE} : cc_vk_state.extent;
    VkRenderPassBeginInfo info = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
        .renderPass = cc_vk_state.render_pass[pass],
        .framebuffer = pass == CC_PASS_SHADOW ? (shadow_far ? t->shadow_far_fb : t->shadow_fb) : pass == CC_PASS_MAIN ? t->main_fb : pass == CC_PASS_HDR ? t->hdr_fb : cc_vk_state.framebuffers[cc_vk_state.image_index],
        .renderArea = {{0, 0}, pass_extent},
        .clearValueCount = 2,
        .pClearValues = clear,
    };
    vkCmdBeginRenderPass(cmd, &info, VK_SUBPASS_CONTENTS_INLINE);
    VkViewport viewport = {0, 0, (float)pass_extent.width, (float)pass_extent.height, 0, 1};
    VkRect2D scissor = {{0, 0}, pass_extent};
    vkCmdSetViewport(cmd, 0, 1, &viewport);
    vkCmdSetScissor(cmd, 0, 1, &scissor);
    bound_pipeline = -1; /* the pipelines are per pass */
    pass_open = pass_last = pass;
}

/* Ends the open pass, if any (shim-abi section 9). */
void cc_vk_pass_end(void) {
    if (pass_open < 0) return;
    vkCmdEndRenderPass(FRAME_CMD);
    pass_open = -1;
}

/* Begins `pass` after the passes before it (shim-abi section 9). The final pass samples the main targets: a main pass nobody asked for
 * runs empty first. */
void cc_vk_pass_begin(int32_t pass, const float clear_rgba[4]) {
    if (pass < CC_PASS_SHADOW || pass > CC_PASS_FINAL || pass <= pass_last || (pass == CC_PASS_HDR && pass_last == CC_PASS_MAIN)) cc_fatal("cc_vk_pass_begin: invalid pass or order");
    if (pass == CC_PASS_HDR && !cc_vk_state.hdr_on) cc_fatal("cc_vk_pass_begin: the HDR pass without its float targets (cc_vk_hdr_targets)");
    cc_vk_pass_end();
    if (pass == CC_PASS_FINAL && pass_last < CC_PASS_MAIN) {
        pass_start(CC_PASS_MAIN, frame_clear);
        cc_vk_pass_end();
    }
    pass_start(pass, clear_rgba);
}

/* A draw needs an open pass: the main pass when none was begun, or only the shadow pass, and it has ended. */
static void need_pass(void) {
    if (pass_open >= 0) return;
    if (pass_last >= CC_PASS_MAIN) cc_fatal("cc_vk: a draw after the frame's main pass ended and outside the final pass");
    pass_start(CC_PASS_MAIN, frame_clear);
}

/* One fullscreen triangle with pipeline `pipe` of `pass` that samples `set`; `kind` and three more floats go to the shader. */
static void fullscreen_draw(int pass, int pipe, VkDescriptorSet set, float kind, float a, float b, float c) {
    VkCommandBuffer cmd = FRAME_CMD;
    vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, cc_vk_state.pipelines[pass][pipe]);
    vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, cc_vk_state.layout, 0, 1, &set, 0, NULL);
    float push[32] = {kind, a, b, c};
    vkCmdPushConstants(cmd, cc_vk_state.layout, VK_SHADER_STAGE_VERTEX_BIT | VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof push, push);
    vkCmdDraw(cmd, 3, 1, 0, 0);
    bound_pipeline = -1;
    bound_set = VK_NULL_HANDLE;
}

/* The bloom chain of the frame (shim-abi section 9; CC-0071): down from the HDR colour through the bloom targets (the first step takes
 * off the threshold), then up again, each target getting the next smaller one added. */
void cc_vk_bloom(void) {
    if (pass_last != CC_PASS_HDR || bloom_done) cc_fatal("cc_vk_bloom: not after the frame's HDR pass, or twice");
    cc_vk_pass_end();
    target_t *t = &cc_vk_state.target[FRAME_SLOT];
    VkCommandBuffer cmd = FRAME_CMD;
    for (int step = 0; step < 2 * CC_VK_BLOOM_LEVELS - 1; step++) {
        int up = step >= CC_VK_BLOOM_LEVELS;
        int level = up ? 2 * CC_VK_BLOOM_LEVELS - 2 - step : step; /* the target written */
        VkExtent2D from = up ? t->bloom_extent[level + 1] : level == 0 ? cc_vk_state.extent : t->bloom_extent[level - 1];
        VkDescriptorSet set = up ? t->bloom_set[level + 1] : level == 0 ? t->source_set[CC_SOURCE_HDR] : t->bloom_set[level - 1];
        VkRenderPassBeginInfo info = {
            .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
            .renderPass = cc_vk_state.render_pass[up ? CC_PASS_BLOOM_ADD : CC_PASS_BLOOM],
            .framebuffer = t->bloom_fb[level],
            .renderArea = {{0, 0}, t->bloom_extent[level]},
        };
        vkCmdBeginRenderPass(cmd, &info, VK_SUBPASS_CONTENTS_INLINE);
        VkViewport viewport = {0, 0, (float)t->bloom_extent[level].width, (float)t->bloom_extent[level].height, 0, 1};
        VkRect2D scissor = {{0, 0}, t->bloom_extent[level]};
        vkCmdSetViewport(cmd, 0, 1, &viewport);
        vkCmdSetScissor(cmd, 0, 1, &scissor);
        fullscreen_draw(CC_PASS_BLOOM, up ? CC_PIPE_FULLSCREEN_ADD : CC_PIPE_FULLSCREEN, set, up ? 4.0f : level == 0 ? 2.0f : 3.0f, 1.0f / (float)from.width, 1.0f / (float)from.height, 0);
        vkCmdEndRenderPass(cmd);
    }
    bloom_done = 1;
}

/* The second shadow map of the frame (shim-abi section 9; CC-0071): ends the shadow pass on the slot's first shadow target and begins
 * it again on the second (cleared): the draws up to the next pass go there. */
void cc_vk_shadow_cascade(void) {
    if (pass_open != CC_PASS_SHADOW || shadow_far) cc_fatal("cc_vk_shadow_cascade: not in the frame's shadow pass, or twice");
    vkCmdEndRenderPass(FRAME_CMD);
    shadow_far = 1;
    pass_start(CC_PASS_SHADOW, frame_clear);
}

/* The light in the air of the frame (shim-abi section 9; CC-0071): ends the open HDR pass, draws the air's light and haze from the
 * frame's depth and shadow targets into the slot's half-size target, then takes the HDR pass up again with its colour kept and its depth
 * cleared, and adds the half-size target to it. */
void cc_vk_volume(void) {
    if (pass_open != CC_PASS_HDR || volume_done) cc_fatal("cc_vk_volume: not in the frame's HDR pass, or twice");
    cc_vk_pass_end();
    target_t *t = &cc_vk_state.target[FRAME_SLOT];
    VkCommandBuffer cmd = FRAME_CMD;
    VkRenderPassBeginInfo air = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
        .renderPass = cc_vk_state.render_pass[CC_PASS_BLOOM],
        .framebuffer = t->volume_fb,
        .renderArea = {{0, 0}, t->volume_extent},
    };
    vkCmdBeginRenderPass(cmd, &air, VK_SUBPASS_CONTENTS_INLINE);
    VkViewport viewport = {0, 0, (float)t->volume_extent.width, (float)t->volume_extent.height, 0, 1};
    VkRect2D scissor = {{0, 0}, t->volume_extent};
    vkCmdSetViewport(cmd, 0, 1, &viewport);
    vkCmdSetScissor(cmd, 0, 1, &scissor);
    fullscreen_draw(CC_PASS_BLOOM, CC_PIPE_FULLSCREEN, t->source_set[CC_SOURCE_DEPTH], 6.0f, 0, 0, 0);
    vkCmdEndRenderPass(cmd);
    VkClearValue clear[2] = {{.color = {{0, 0, 0, 0}}}, {.depthStencil = {1.0f, 0}}};
    VkRenderPassBeginInfo again = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
        .renderPass = cc_vk_state.render_pass[CC_PASS_HDR_LOAD],
        .framebuffer = t->hdr_fb,
        .renderArea = {{0, 0}, cc_vk_state.extent},
        .clearValueCount = 2,
        .pClearValues = clear,
    };
    vkCmdBeginRenderPass(cmd, &again, VK_SUBPASS_CONTENTS_INLINE);
    viewport = (VkViewport){0, 0, (float)cc_vk_state.extent.width, (float)cc_vk_state.extent.height, 0, 1};
    scissor = (VkRect2D){{0, 0}, cc_vk_state.extent};
    vkCmdSetViewport(cmd, 0, 1, &viewport);
    vkCmdSetScissor(cmd, 0, 1, &scissor);
    pass_open = CC_PASS_HDR;
    fullscreen_draw(CC_PASS_HDR, CC_PIPE_FULLSCREEN_ADD, t->volume_set, 7.0f, 1.0f / (float)t->volume_extent.width, 1.0f / (float)t->volume_extent.height, 0);
    volume_done = 1;
}

/* The scene copy of the frame (shim-abi section 9; CC-0071, the water reflections): ends the open HDR pass, writes the view depth of
 * the frame's depth target into the alpha of the slot's scene target and the HDR colour into its rgb (the adding pipeline keeps the
 * target's alpha where the source's alpha is 0), then takes the HDR pass up again with its colour and its depth kept. */
void cc_vk_scene(void) {
    if (pass_open != CC_PASS_HDR || scene_done) cc_fatal("cc_vk_scene: not in the frame's HDR pass, or twice");
    cc_vk_pass_end();
    target_t *t = &cc_vk_state.target[FRAME_SLOT];
    VkCommandBuffer cmd = FRAME_CMD;
    VkRenderPassBeginInfo copy = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
        .renderPass = cc_vk_state.render_pass[CC_PASS_BLOOM],
        .framebuffer = t->scene_fb,
        .renderArea = {{0, 0}, cc_vk_state.extent},
    };
    vkCmdBeginRenderPass(cmd, &copy, VK_SUBPASS_CONTENTS_INLINE);
    VkViewport viewport = {0, 0, (float)cc_vk_state.extent.width, (float)cc_vk_state.extent.height, 0, 1};
    VkRect2D scissor = {{0, 0}, cc_vk_state.extent};
    vkCmdSetViewport(cmd, 0, 1, &viewport);
    vkCmdSetScissor(cmd, 0, 1, &scissor);
    fullscreen_draw(CC_PASS_BLOOM, CC_PIPE_FULLSCREEN, t->source_set[CC_SOURCE_DEPTH], 8.0f, 0, 0, 0);
    fullscreen_draw(CC_PASS_BLOOM, CC_PIPE_FULLSCREEN_ADD, t->source_set[CC_SOURCE_HDR], 9.0f, 0, 0, 0);
    vkCmdEndRenderPass(cmd);
    VkRenderPassBeginInfo again = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
        .renderPass = cc_vk_state.render_pass[CC_PASS_HDR_KEEP],
        .framebuffer = t->hdr_fb,
        .renderArea = {{0, 0}, cc_vk_state.extent},
    };
    vkCmdBeginRenderPass(cmd, &again, VK_SUBPASS_CONTENTS_INLINE);
    vkCmdSetViewport(cmd, 0, 1, &viewport);
    vkCmdSetScissor(cmd, 0, 1, &scissor);
    pass_open = CC_PASS_HDR;
    scene_done = 1;
}

/* The mirror pass of the frame (shim-abi section 9; CC-0071, the planar water mirror): before the frame's main or HDR pass, at most
 * once and only with the float targets: ends the open pass and begins the pass into the slot's mirror target (colour cleared to
 * `clear_rgba`, its own depth cleared). The draws that follow use the mirror pass's pipelines until the next pass begins. */
void cc_vk_mirror(const float clear_rgba[4]) {
    if (!cc_vk_state.hdr_on || pass_last >= CC_PASS_MAIN || mirror_done) cc_fatal("cc_vk_mirror: without the float targets, after the frame's main or HDR pass began, or twice");
    cc_vk_pass_end();
    target_t *t = &cc_vk_state.target[FRAME_SLOT];
    VkCommandBuffer cmd = FRAME_CMD;
    VkClearValue clear[2];
    memcpy(clear[0].color.float32, clear_rgba, 4 * sizeof(float));
    clear[1].depthStencil = (VkClearDepthStencilValue){1.0f, 0};
    pass_extent = t->mirror_extent;
    VkRenderPassBeginInfo info = {
        .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO,
        .renderPass = cc_vk_state.render_pass[CC_PASS_MIRROR],
        .framebuffer = t->mirror_fb,
        .renderArea = {{0, 0}, pass_extent},
        .clearValueCount = 2,
        .pClearValues = clear,
    };
    vkCmdBeginRenderPass(cmd, &info, VK_SUBPASS_CONTENTS_INLINE);
    VkViewport viewport = {0, 0, (float)pass_extent.width, (float)pass_extent.height, 0, 1};
    VkRect2D scissor = {{0, 0}, pass_extent};
    vkCmdSetViewport(cmd, 0, 1, &viewport);
    vkCmdSetScissor(cmd, 0, 1, &scissor);
    bound_pipeline = -1;
    bound_set = VK_NULL_HANDLE;
    pass_open = CC_PASS_MIRROR;
    mirror_done = 1;
}

/* Draws target `source` of the frame over the whole final pass (shim-abi section 9). */
void cc_vk_fullscreen(int32_t source) {
    if (pass_open != CC_PASS_FINAL || source < CC_SOURCE_COLOUR || source > CC_SOURCE_HDR) cc_fatal("cc_vk_fullscreen: not in the final pass, or an invalid source");
    /* The kind of the source: 0 a colour target, copied; 1 a depth target; 5 the HDR target, tone-mapped (with the bloom when the frame ran it). */
    fullscreen_draw(CC_PASS_FINAL, CC_PIPE_FULLSCREEN, cc_vk_state.target[FRAME_SLOT].source_set[source], source == CC_SOURCE_COLOUR ? 0.0f : source == CC_SOURCE_HDR ? 5.0f : 1.0f, 0, 0, (float)bloom_done);
}

int32_t cc_vk_frame_begin(const float clear_rgba[4]) {
    cc_stat_phase(0);
    double t0 = stat_now();
    int w, h;
    glfwGetFramebufferSize(cc_win_window, &w, &h);
    if (w == 0 || h == 0 || glfwGetWindowAttrib(cc_win_window, GLFW_ICONIFIED)) return CC_AGAIN;
    if (stats.last_end > 0) stats.w.app += t0 - stats.last_end;
    if (cc_vk_state.stale || w != cc_vk_state.fb_w || h != cc_vk_state.fb_h) recreate_swapchain();
    uint32_t slot = (uint32_t)FRAME_SLOT;
    /* The frame that used this slot before (frames_submitted - in_flight) must have finished: its command buffer is reused, and its
     * semaphore and fence. This is the one place the CPU waits for the GPU, and only when the GPU is that far behind. */
    check(vkWaitForFences(cc_vk_state.device, 1, &cc_vk_state.done[slot], VK_TRUE, UINT64_MAX), "cc_vk_frame_begin: vkWaitForFences failed");
    double t1 = stat_now();
    stats.w.fence += t1 - t0;
    uint64_t finished = cc_vk_state.frames_submitted + 1 > cc_vk_state.in_flight ? cc_vk_state.frames_submitted + 1 - cc_vk_state.in_flight : 0;
    if (cc_vk_state.frames_completed < finished) cc_vk_state.frames_completed = finished;
    stats_gpu_time(slot);
    collect_garbage(0);
    for (int i = 0; i < CC_VK_UPLOADS; i++)
        if (uploads[i].pending && uploads[i].stamp <= cc_vk_state.frames_completed) upload_retire(&uploads[i]);
    double t2 = stat_now();
    VkResult acquired = vkAcquireNextImageKHR(cc_vk_state.device, cc_vk_state.swapchain, UINT64_MAX, cc_vk_state.acquired[slot], VK_NULL_HANDLE, &cc_vk_state.image_index);
    stats.w.acquire += stat_now() - t2;
    if (acquired == VK_ERROR_OUT_OF_DATE_KHR) return cc_vk_state.stale = 1, CC_AGAIN;
    if (acquired != VK_SUBOPTIMAL_KHR) check(acquired, "cc_vk_frame_begin: vkAcquireNextImageKHR failed");
    VkCommandBuffer cmd = cc_vk_state.cmd[slot];
    check(vkResetCommandBuffer(cmd, 0), "cc_vk_frame_begin: vkResetCommandBuffer failed");
    begin(cmd);
    if (stats.on && cc_vk_state.queries != VK_NULL_HANDLE) {
        vkCmdResetQueryPool(cmd, cc_vk_state.queries, slot * 2, 2);
        vkCmdWriteTimestamp(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, cc_vk_state.queries, slot * 2);
    }
    /* No pass yet: the caller begins them (cc_vk_pass_begin), or the first draw begins the main pass with this clear colour. */
    memcpy(frame_clear, clear_rgba, sizeof frame_clear);
    pass_open = pass_last = -1;
    shadow_far = 0;
    bloom_done = 0;
    volume_done = 0;
    scene_done = 0;
    mirror_done = 0;
    /* The slot's set 1: the parameters and the light map as they are now (the slot's earlier frame has finished, so both may be rewritten). */
    void *mapped;
    check(vkMapMemory(cc_vk_state.device, cc_vk_state.param_memory[slot], 0, sizeof cc_vk_state.params, 0, &mapped), "cc_vk_frame_begin: vkMapMemory failed");
    memcpy(mapped, cc_vk_state.params, sizeof cc_vk_state.params);
    vkUnmapMemory(cc_vk_state.device, cc_vk_state.param_memory[slot]);
    VkDescriptorImageInfo light_image = {cc_vk_state.linear_sampler, cc_vk_state.lightmap.view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL};
    VkDescriptorBufferInfo param_info = {cc_vk_state.param_buffer[slot], 0, sizeof cc_vk_state.params};
    VkDescriptorImageInfo shadow_image = {cc_vk_state.sampler, cc_vk_state.target[slot].shadow_view, VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL};
    VkDescriptorImageInfo bloom_image = {cc_vk_state.linear_sampler, cc_vk_state.hdr_on ? cc_vk_state.target[slot].bloom_view[0] : cc_vk_state.target[slot].colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL}; /* without the float targets the binding names the colour target (fullscreen.frag declares it; nothing samples it then) */
    VkDescriptorImageInfo shadow_far_image = {cc_vk_state.sampler, cc_vk_state.target[slot].shadow_far_view, VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL};
    VkDescriptorImageInfo scene_image = {cc_vk_state.sampler, cc_vk_state.hdr_on ? cc_vk_state.target[slot].scene_view : cc_vk_state.target[slot].colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL}; /* as the bloom binding: without the float targets it names the colour target */
    VkDescriptorImageInfo mirror_image = {cc_vk_state.linear_sampler, cc_vk_state.hdr_on ? cc_vk_state.target[slot].mirror_view : cc_vk_state.target[slot].colour_view, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL}; /* as the scene binding */
    VkWriteDescriptorSet writes[7] = {
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 6, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &mirror_image},
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 5, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &scene_image},
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 4, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &shadow_far_image},
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 3, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &bloom_image},
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 2, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &shadow_image},
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 0, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, .pImageInfo = &light_image},
        {.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, .dstSet = cc_vk_state.frame_set[slot], .dstBinding = 1, .descriptorCount = 1,
         .descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER, .pBufferInfo = &param_info},
    };
    vkUpdateDescriptorSets(cc_vk_state.device, 7, writes, 0, NULL);
    vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, cc_vk_state.layout, 1, 1, &cc_vk_state.frame_set[slot], 0, NULL);
    bound_pipeline = -1;
    bound_set = VK_NULL_HANDLE;
    stats.record_from = stat_now();
    return 0;
}

void cc_vk_draw(int32_t slot, int32_t pipeline, int32_t tex_id, const float matrix[16]) {
    if (slot < CC_MESH_SLOT_MIN || slot > CC_MESH_SLOT_MAX || pipeline < CC_PIPE_OPAQUE || pipeline > CC_PIPE_DEPTH ||
        tex_id < CC_TEX_BLOCKS || tex_id > CC_TEX_GLINT_ARMOR || cc_vk_state.textures[tex_id].set == VK_NULL_HANDLE) cc_fatal("cc_vk_draw: invalid slot, pipeline or texture");
    need_pass();
    if (cc_vk_state.pipelines[pass_open][pipeline] == VK_NULL_HANDLE) cc_fatal("cc_vk_draw: the pass does not have the pipeline");
    mesh_t *m = &cc_vk_state.meshes[slot];
    if (m->count == 0) return;
    stats.w.draws++;
    stats.w.verts += m->count;
    VkCommandBuffer cmd = FRAME_CMD;
    VkDeviceSize offset = 0;
    if (bound_pipeline != pipeline) vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, cc_vk_state.pipelines[pass_open][pipeline]);
    bound_pipeline = pipeline;
    if (bound_set != cc_vk_state.textures[tex_id].set) vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, cc_vk_state.layout, 0, 1, &cc_vk_state.textures[tex_id].set, 0, NULL);
    bound_set = cc_vk_state.textures[tex_id].set;
    vkCmdBindVertexBuffers(cmd, 0, 1, &m->buffer, &offset);
    /* The whole push constant block in one command: matrix (16 floats), daylight, the 13 fog floats, the glint offset (0 for the other pipelines). */
    float push[32];
    memcpy(push, matrix, 16 * sizeof(float));
    push[16] = cc_vk_state.daylight;
    memcpy(push + 17, cc_vk_state.fog, 13 * sizeof(float));
    push[30] = pipeline == CC_PIPE_GLINT ? cc_vk_state.glint_uv[0] : 0.0f;
    push[31] = pipeline == CC_PIPE_GLINT ? cc_vk_state.glint_uv[1] : 0.0f;
    vkCmdPushConstants(cmd, cc_vk_state.layout, VK_SHADER_STAGE_VERTEX_BIT | VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof push, push);
    vkCmdDraw(cmd, m->count, 1, 0, 0);
}

/* The daylight factor of the draws that follow (shim-abi §9). */
void cc_vk_daylight(const float *daylight) {
    cc_vk_state.daylight = *daylight;
}

/* The fog of the draws that follow (shim-abi §9). */
void cc_vk_fog(const float *fog) {
    memcpy(cc_vk_state.fog, fog, sizeof cc_vk_state.fog);
}

/* The texture coordinate offset of the glint draws that follow (shim-abi §9). */
void cc_vk_glint_offset(const float *uv) {
    memcpy(cc_vk_state.glint_uv, uv, sizeof cc_vk_state.glint_uv);
}

/* Clears the depth attachment inside the open render pass (the hand pass of 12 §6 draws over the world). */
void cc_vk_clear_depth(void) {
    need_pass();
    VkClearAttachment depth = {
        .aspectMask = VK_IMAGE_ASPECT_DEPTH_BIT,
        .colorAttachment = 0,
        .clearValue.depthStencil = {1.0f, 0},
    };
    VkClearRect area = {.rect = {{0, 0}, pass_extent}, .baseArrayLayer = 0, .layerCount = 1};
    vkCmdClearAttachments(FRAME_CMD, 1, &depth, 1, &area);
    /* The next draw binds its pipeline and its texture set again: on MoltenVK a draw after the clear that binds the same texture set as
     * the draw before it, without binding it anew, was not drawn (test_cc_vk_passes). */
    bound_pipeline = -1;
    bound_set = VK_NULL_HANDLE;
}

/* Ends the frame's recording and hands it to the queue (signalling the slot's fence); the next frame goes to the other slot. */
static void record_submit(void) {
    double t0 = stat_now();
    uint32_t slot = (uint32_t)FRAME_SLOT;
    VkCommandBuffer cmd = cc_vk_state.cmd[slot];
    stats.w.record += t0 - stats.record_from;
    /* A frame that did not begin the final pass: the main colour target is copied to the window. */
    if (pass_last < CC_PASS_FINAL) {
        int hdr = pass_last == CC_PASS_HDR;
        cc_vk_pass_begin(CC_PASS_FINAL, frame_clear);
        cc_vk_fullscreen(hdr ? CC_SOURCE_HDR : CC_SOURCE_COLOUR);
    }
    cc_vk_pass_end();
    if (stats.on && cc_vk_state.queries != VK_NULL_HANDLE) {
        vkCmdWriteTimestamp(cmd, VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT, cc_vk_state.queries, slot * 2 + 1);
        stats.queried[slot] = 1;
    }
    check(vkEndCommandBuffer(cmd), "cc_vk_frame_end: vkEndCommandBuffer failed");
    VkPipelineStageFlags wait_stage = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    VkSubmitInfo submit = {
        .sType = VK_STRUCTURE_TYPE_SUBMIT_INFO,
        .waitSemaphoreCount = 1,
        .pWaitSemaphores = &cc_vk_state.acquired[slot],
        .pWaitDstStageMask = &wait_stage,
        .commandBufferCount = 1,
        .pCommandBuffers = &cmd,
        .signalSemaphoreCount = 1,
        .pSignalSemaphores = &cc_vk_state.rendered[cc_vk_state.image_index],
    };
    check(vkResetFences(cc_vk_state.device, 1, &cc_vk_state.done[slot]), "cc_vk_frame_end: vkResetFences failed");
    check(vkQueueSubmit(cc_vk_state.queue, 1, &submit, cc_vk_state.done[slot]), "cc_vk_frame_end: vkQueueSubmit failed");
    cc_vk_state.frames_submitted++;
    stats.w.submit += stat_now() - t0;
}

/* The shim's tests read the rendered image between the two halves: this one also waits for the GPU to finish the frame. */
void cc_vk_submit(void) {
    record_submit();
    check(vkWaitForFences(cc_vk_state.device, 1, &cc_vk_state.done[(cc_vk_state.frames_submitted - 1) % cc_vk_state.in_flight], VK_TRUE, UINT64_MAX), "cc_vk_frame_end: vkWaitForFences failed");
    cc_vk_state.frames_completed = cc_vk_state.frames_submitted;
}

/* ---- screenshot (shim-delta §14) ---------------------------------------------------------------- */

static char shot_path[1024];
static int shot_state; /* 0 none, or served and written; 1 waiting for a frame; 2 served and failed */

int32_t cc_vk_screenshot(const char *path) {
    if (shot_state == 1) return CC_AGAIN;
    if (strlen(path) >= sizeof shot_path) cc_fatal("cc_vk_screenshot: path too long");
    strcpy(shot_path, path);
    shot_state = 1;
    return 0;
}

int32_t cc_vk_screenshot_result(void) {
    return shot_state == 1 ? CC_AGAIN : shot_state == 2 ? CC_FAILED : 0;
}

/* Copies the image of the frame just submitted (in PRESENT_SRC layout, still owned by the application) to the host and
 * writes it as a PNG in RGBA order. */
static void capture_frame(void) {
    VkExtent2D e = cc_vk_state.extent;
    size_t size = (size_t)e.width * e.height * 4;
    uint8_t *zero = calloc(1, size);
    if (zero == NULL) cc_fatal("cc_vk_screenshot: out of memory");
    VkDeviceMemory memory;
    VkBuffer buffer = host_buffer(VK_BUFFER_USAGE_TRANSFER_DST_BIT, zero, size, &memory);
    free(zero);
    VkImage image = cc_vk_state.images[cc_vk_state.image_index];
    VkCommandBuffer cmd = command_buffer();
    begin(cmd);
    barrier_levels(cmd, image, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_ACCESS_MEMORY_WRITE_BIT,
                   VK_ACCESS_TRANSFER_READ_BIT, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, 0, 1);
    VkBufferImageCopy region = {.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1}, .imageExtent = {e.width, e.height, 1}};
    vkCmdCopyImageToBuffer(cmd, image, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, buffer, 1, &region);
    barrier_levels(cmd, image, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR, VK_ACCESS_TRANSFER_READ_BIT,
                   VK_ACCESS_MEMORY_READ_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, 0, 1);
    submit_wait(cmd, "cc_vk_screenshot");
    uint8_t *pixels;
    check(vkMapMemory(cc_vk_state.device, memory, 0, size, 0, (void **)&pixels), "cc_vk_screenshot: vkMapMemory failed");
    VkFormat f = cc_vk_state.format.format;
    int bgra = f == VK_FORMAT_B8G8R8A8_UNORM || f == VK_FORMAT_B8G8R8A8_SRGB;
    if (bgra) {
        for (size_t i = 0; i < size; i += 4) {
            uint8_t t = pixels[i];
            pixels[i] = pixels[i + 2];
            pixels[i + 2] = t;
        }
    }
    for (size_t i = 3; i < size; i += 4) pixels[i] = 255; /* a screenshot is opaque, as the window shows it */
    shot_state = cc_png_write(shot_path, (int32_t)e.width, (int32_t)e.height, pixels) == 0 ? 0 : 2;
    vkUnmapMemory(cc_vk_state.device, memory);
    vkDestroyBuffer(cc_vk_state.device, buffer, NULL);
    vkFreeMemory(cc_vk_state.device, memory, NULL);
}

void cc_vk_present(void) {
    if (shot_state == 1) capture_frame();
    double t0 = stat_now();
    VkPresentInfoKHR present = {
        .sType = VK_STRUCTURE_TYPE_PRESENT_INFO_KHR,
        .waitSemaphoreCount = 1,
        .pWaitSemaphores = &cc_vk_state.rendered[cc_vk_state.image_index],
        .swapchainCount = 1,
        .pSwapchains = &cc_vk_state.swapchain,
        .pImageIndices = &cc_vk_state.image_index,
    };
    VkResult presented = vkQueuePresentKHR(cc_vk_state.queue, &present);
    if (presented == VK_ERROR_OUT_OF_DATE_KHR || presented == VK_SUBOPTIMAL_KHR) cc_vk_state.stale = 1;
    else check(presented, "cc_vk_frame_end: vkQueuePresentKHR failed");
    stats.w.present += stat_now() - t0;
}

/* Submits and presents without waiting for the GPU (the frame's fence is waited for when its slot is used again). */
void cc_vk_frame_end(void) {
    record_submit();
    cc_vk_present();
    double t = stat_now();
    stats.w.frames++;
    stats.last_end = t;
    if (t - stats.report_t >= 1000.0) cc_vk_stats_flush();
}

void cc_vk_shutdown(void) {
    check(vkDeviceWaitIdle(cc_vk_state.device), "cc_vk_shutdown: vkDeviceWaitIdle failed");
    cc_vk_stats_flush();
    all_complete();
    for (int i = 0; i < CC_VK_UPLOADS; i++) {
        vkDestroyFence(cc_vk_state.device, uploads[i].fence, NULL);
        uploads[i].fence = VK_NULL_HANDLE;
    }
    upload_next = 0;
    for (int32_t slot = CC_MESH_SLOT_MIN; slot <= CC_MESH_SLOT_MAX; slot++) cc_vk_mesh(slot, NULL, 0);
    for (int i = CC_TEX_BLOCKS; i <= CC_TEX_GLINT_ARMOR; i++) {
        texture_t *t = &cc_vk_state.textures[i];
        discard((garbage_t){VK_NULL_HANDLE, t->image, t->view, t->memory, t->set, 0});
        free(t->pixels);
        t->pixels = NULL;
    }
    discard((garbage_t){VK_NULL_HANDLE, cc_vk_state.lightmap.image, cc_vk_state.lightmap.view, cc_vk_state.lightmap.memory, VK_NULL_HANDLE, 0});
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) discard((garbage_t){cc_vk_state.param_buffer[i], VK_NULL_HANDLE, VK_NULL_HANDLE, cc_vk_state.param_memory[i], VK_NULL_HANDLE, 0});
    collect_garbage(1);
    free(cc_vk_state.garbage);
    destroy_swapchain_images();
    vkDestroySwapchainKHR(cc_vk_state.device, cc_vk_state.swapchain, NULL);
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        target_t *t = &cc_vk_state.target[i];
        vkDestroyFramebuffer(cc_vk_state.device, t->shadow_fb, NULL);
        vkDestroyFramebuffer(cc_vk_state.device, t->shadow_far_fb, NULL);
        vkDestroyImageView(cc_vk_state.device, t->shadow_far_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->shadow_far, NULL);
        vkFreeMemory(cc_vk_state.device, t->shadow_far_memory, NULL);
        vkDestroyImageView(cc_vk_state.device, t->shadow_view, NULL);
        vkDestroyImage(cc_vk_state.device, t->shadow, NULL);
        vkFreeMemory(cc_vk_state.device, t->shadow_memory, NULL);
    }
    for (int pass = CC_PASS_SHADOW; pass < CC_VK_PASSES; pass++) {
        for (int p = 0; p < CC_VK_PIPES; p++) vkDestroyPipeline(cc_vk_state.device, cc_vk_state.pipelines[pass][p], NULL);
        vkDestroyRenderPass(cc_vk_state.device, cc_vk_state.render_pass[pass], NULL);
    }
    vkDestroyPipelineLayout(cc_vk_state.device, cc_vk_state.layout, NULL);
    vkDestroyDescriptorPool(cc_vk_state.device, cc_vk_state.pool, NULL);
    vkDestroyDescriptorSetLayout(cc_vk_state.device, cc_vk_state.set_layout, NULL);
    vkDestroyDescriptorSetLayout(cc_vk_state.device, cc_vk_state.frame_layout, NULL);
    vkDestroySampler(cc_vk_state.device, cc_vk_state.linear_sampler, NULL);
    vkDestroySampler(cc_vk_state.device, cc_vk_state.sampler, NULL);
    vkDestroySampler(cc_vk_state.device, cc_vk_state.repeat_sampler, NULL);
    vkDestroySampler(cc_vk_state.device, cc_vk_state.mip_sampler, NULL);
    vkDestroySampler(cc_vk_state.device, cc_vk_state.mip_repeat_sampler, NULL);
    for (uint32_t i = 0; i < CC_VK_FRAMES; i++) {
        vkDestroySemaphore(cc_vk_state.device, cc_vk_state.acquired[i], NULL);
        vkDestroyFence(cc_vk_state.device, cc_vk_state.done[i], NULL);
    }
    vkDestroyQueryPool(cc_vk_state.device, cc_vk_state.queries, NULL);
    vkDestroyCommandPool(cc_vk_state.device, cc_vk_state.commands, NULL);
    vkDestroyDevice(cc_vk_state.device, NULL);
    vkDestroySurfaceKHR(cc_vk_state.instance, cc_vk_state.surface, NULL);
    vkDestroyInstance(cc_vk_state.instance, NULL);
    memset(&cc_vk_state, 0, sizeof cc_vk_state);
}
