/* Implementation test of the shared light pipeline of the world shaders (CC-0066; shim-abi section 9) against the real GPU.
 * A vertex whose eighth float is negative is a lit vertex: its sixth float holds block light + 256 x sky light (each 0 to 240, the
 * level times 16: the smooth units of 12 section 1.4) and its eighth -(1 + shade + 256 x occlusion), both 0 to 255. The lighting
 * mode is the first float of the parameter block (cc_vk_params, 64 floats, read at cc_vk_frame_begin): mode 0 (beta) computes
 * max(max(shade x block, 0.1), shade x sky x daylight) from the levels; modes 1 (vanilla) and 2 (vibrant) multiply shade x
 * occlusion by the light map (cc_vk_lightmap, 16 x 16 RGBA, texel (block, sky), sampled linearly at
 * clamp(light / 256 + 0.5 / 16, 0.5 / 16, 15.5 / 16): 12 section 1.8). The light map is white until one is given. Other vertices
 * are drawn as before in every mode. */
#include <stdio.h>
#include <string.h>

#include "cc_internal.h"
#include "ccshim.h"
#include "testlib.h"

#define S cc_vk_state

static const float IDENTITY[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};

/* Colour of the frame's centre pixel as "RRGGBBAA" (copy of the swapchain image after the pass). */
static void centre_pixel(char out[9]) {
    VkExtent2D e = S.extent;
    VkDeviceSize size = (VkDeviceSize)e.width * e.height * 4;
    VkBufferCreateInfo info = {.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO, .size = size, .usage = VK_BUFFER_USAGE_TRANSFER_DST_BIT};
    VkBuffer buffer;
    vkCreateBuffer(S.device, &info, NULL, &buffer);
    VkMemoryRequirements need;
    vkGetBufferMemoryRequirements(S.device, buffer, &need);
    VkMemoryPropertyFlags want = VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
    uint32_t type = 0;
    while (!((need.memoryTypeBits >> type & 1u) && (S.memory_properties.memoryTypes[type].propertyFlags & want) == want)) type++;
    VkMemoryAllocateInfo alloc = {.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, .allocationSize = need.size, .memoryTypeIndex = type};
    VkDeviceMemory memory;
    vkAllocateMemory(S.device, &alloc, NULL, &memory);
    vkBindBufferMemory(S.device, buffer, memory, 0);
    VkCommandBufferAllocateInfo cmd_info = {
        .sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, .commandPool = S.commands,
        .level = VK_COMMAND_BUFFER_LEVEL_PRIMARY, .commandBufferCount = 1,
    };
    VkCommandBuffer cmd;
    vkAllocateCommandBuffers(S.device, &cmd_info, &cmd);
    VkCommandBufferBeginInfo begin = {.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
    vkBeginCommandBuffer(cmd, &begin);
    VkImage image = S.images[S.image_index];
    VkImageMemoryBarrier b = {
        .sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER, .srcAccessMask = VK_ACCESS_MEMORY_WRITE_BIT,
        .dstAccessMask = VK_ACCESS_MEMORY_READ_BIT, .oldLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR,
        .newLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
        .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .image = image,
        .subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1},
    };
    vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, 0, 0, NULL, 0, NULL, 1, &b);
    VkBufferImageCopy region = {.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1}, .imageExtent = {e.width, e.height, 1}};
    vkCmdCopyImageToBuffer(cmd, image, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, buffer, 1, &region);
    b.oldLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
    b.newLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR;
    vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, 0, 0, NULL, 0, NULL, 1, &b);
    vkEndCommandBuffer(cmd);
    VkSubmitInfo submit = {.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO, .commandBufferCount = 1, .pCommandBuffers = &cmd};
    vkQueueSubmit(S.queue, 1, &submit, VK_NULL_HANDLE);
    vkQueueWaitIdle(S.queue);
    uint8_t *pixels;
    vkMapMemory(S.device, memory, 0, size, 0, (void **)&pixels);
    int bgra = S.format.format == VK_FORMAT_B8G8R8A8_UNORM || S.format.format == VK_FORMAT_B8G8R8A8_SRGB;
    const uint8_t *p = pixels + ((size_t)(e.height / 2) * e.width + e.width / 2) * 4;
    snprintf(out, 9, "%02X%02X%02X%02X", p[bgra ? 2 : 0], p[1], p[bgra ? 0 : 2], p[3]);
    vkUnmapMemory(S.device, memory);
    vkFreeCommandBuffers(S.device, S.commands, 1, &cmd);
    vkDestroyBuffer(S.device, buffer, NULL);
    vkFreeMemory(S.device, memory, NULL);
}



/* A quad (two triangles) with the corners 1 2 3 4 at (-.5,-.5) (.5,-.5) (.5,.5) (-.5,.5), or in the reverse order, at depth z. */

static float params[CC_VK_PARAMS];

/* Draws a quad over the centre whose six vertices have brightness field `f6` and sky field `f8`, and reads the centre pixel. */
static void frame(float f6, float f8, int late_mode, char out[9]) {
    static const float c[6][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    float mesh[6 * 11];
    for (int i = 0; i < 6; i++) {
        float v[11] = {c[i][0], c[i][1], 0.5f, 0.5f, 0.5f, f6, 1, f8, 1, 1, 1};
        memcpy(mesh + i * 11, v, sizeof v);
    }
    cc_vk_mesh(1, mesh, 6);
    const float clear[4] = {0, 0, 0, 1};
    cc_vk_frame_begin(clear);
    if (late_mode >= 0) {
        params[0] = (float)late_mode;
        cc_vk_params(params);
    }
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_submit();
    centre_pixel(out);
    cc_vk_present();
}

static float light(int block, int sky) {
    return (float)(block + 256 * sky);
}

static float shade(int s, int ao) {
    return -(float)(1 + s + 256 * ao);
}

static void mode(int m) {
    params[0] = (float)m;
    cc_vk_params(params);
}

int main(void) {
    cc_win_open(320, 240, "test_cc_vk_light", 0);
    cc_vk_init();
    static const uint8_t texel[2 * 2 * 4] = {255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255};
    cc_vk_texture(CC_TEX_BLOCKS, 2, 2, texel);
    char px[9];
    mode(1);
    frame(light(240, 0), shade(204, 255), -1, px);
    tl_str("test cc_vk light before a light map is given it is white: a lit vertex in mode 1 shows its shade", "CCCCCCFF", px);
    /* A light map: red where block light is 15 and sky light 0, blue where block 0 and sky 15, green in column 7 row 8, black else. */
    static uint8_t map[16 * 16 * 4];
    for (int i = 0; i < 256; i++) map[i * 4 + 3] = 255;
    map[(0 * 16 + 15) * 4] = 255;
    map[(15 * 16 + 0) * 4 + 2] = 255;
    map[(8 * 16 + 7) * 4 + 1] = 255;
    tl_int("test cc_vk light cc_vk_lightmap returns 0", 0, cc_vk_lightmap(map));
    frame(0.6f, 0, -1, px);
    tl_str("test cc_vk light a vertex that is not lit is drawn as before in mode 1", "999999FF", px);
    frame(light(240, 0), shade(204, 255), -1, px);
    tl_str("test cc_vk light mode 1 block 15 sky 0: the light map texel (15, 0) times the shade", "CC0000FF", px);
    frame(light(0, 240), shade(255, 153), -1, px);
    tl_str("test cc_vk light mode 1 block 0 sky 15: the light map texel (0, 15) times the occlusion", "000099FF", px);
    frame(light(112, 128), shade(255, 255), -1, px);
    tl_str("test cc_vk light mode 1 block 7 sky 8: the texel centre (7, 8)", "00FF00FF", px);
    frame(light(120, 128), shade(255, 255), -1, px);
    int g = 0;
    sscanf(px + 2, "%2x", (unsigned *)&g);
    tl_int("test cc_vk light mode 1 block 7.5: the light map is sampled linearly (half of texel 7 and half of texel 8)", 1, g >= 126 && g <= 129);
    mode(2);
    frame(light(240, 0), shade(204, 255), -1, px);
    tl_str("test cc_vk light mode 2 reads the light map as mode 1 does", "CC0000FF", px);
    mode(0);
    frame(light(240, 0), shade(204, 255), -1, px);
    tl_str("test cc_vk light mode 0 block 15: shade x block light, no light map", "CCCCCCFF", px);
    float daylight = 0.6f;
    cc_vk_daylight(&daylight);
    frame(light(0, 240), shade(255, 0), -1, px);
    tl_str("test cc_vk light mode 0 sky 15 at daylight 0.6: shade x sky light x daylight, the occlusion not used", "999999FF", px);
    frame(light(240, 240), shade(204, 255), -1, px);
    tl_str("test cc_vk light mode 0 block 15 and sky 15: the larger of the two", "CCCCCCFF", px);
    frame(light(0, 0), shade(255, 255), -1, px);
    sscanf(px, "%2x", (unsigned *)&g);
    tl_int("test cc_vk light mode 0 without light: the floor 0.1", 1, g >= 25 && g <= 26);
    frame(0.6f, 0, -1, px);
    tl_str("test cc_vk light a vertex that is not lit is drawn as before in mode 0", "999999FF", px);
    frame(light(240, 0), shade(204, 255), 1, px);
    tl_str("test cc_vk light parameters given after cc_vk_frame_begin do not change that frame", "CCCCCCFF", px);
    frame(light(240, 0), shade(204, 255), -1, px);
    tl_str("test cc_vk light they apply from the next frame", "CC0000FF", px);
    /* A second light map replaces the first while frames are in flight. */
    map[(0 * 16 + 15) * 4] = 0;
    map[(0 * 16 + 15) * 4 + 1] = 255;
    cc_vk_lightmap(map);
    frame(light(240, 0), shade(255, 255), -1, px);
    tl_str("test cc_vk light a new light map replaces the old one", "00FF00FF", px);
    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
