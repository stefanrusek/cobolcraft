/* Implementation test of the HDR pass, the bloom chain and the final pass's glint pipeline (CC-0071; shim-abi section 9) against the
 * real GPU. CC_PASS_HDR is the main pass on a float colour target (values above 1 are kept); cc_vk_bloom spreads what exceeds the
 * threshold (float 46 of the parameter block) over the frame's bloom targets; cc_vk_fullscreen(CC_SOURCE_HDR) in the final pass
 * scales c = (hdr + strength x bloom) x exposure by curve(m) / m, m its largest channel, curve(x) = x up to the knee k and k + (1 - k)(1 - exp(-(x - k) / (1 - k)))
 * above it (floats 44 exposure, 45 knee, 47 strength). The final pass draws CC_PIPE_UI and CC_PIPE_GLINT over that. */
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#include "cc_internal.h"
#include "ccshim.h"
#include "testlib.h"

#define S cc_vk_state

/* Colour of the pixel at (fx, fy) (fractions of the extent) of the frame's window image as "RRGGBBAA". */
static void pixel_at(double fx, double fy, char out[9]) {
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
    const uint8_t *p = pixels + ((size_t)(e.height * fy) * e.width + (size_t)(e.width * fx)) * 4;
    snprintf(out, 9, "%02X%02X%02X%02X", p[bgra ? 2 : 0], p[1], p[bgra ? 0 : 2], p[3]);
    vkUnmapMemory(S.device, memory);
    vkFreeCommandBuffers(S.device, S.commands, 1, &cmd);
    vkDestroyBuffer(S.device, buffer, NULL);
    vkFreeMemory(S.device, memory, NULL);
}

/* 1 when each channel of "RRGGBBAA" is within 1 of the expected one. */
static int near(const char *hex, int r, int g, int b) {
    unsigned c[3];
    sscanf(hex, "%2x%2x%2x", &c[0], &c[1], &c[2]);
    int want[3] = {r, g, b}, ok = 1;
    for (int i = 0; i < 3; i++) ok &= (int)c[i] >= want[i] - 1 && (int)c[i] <= want[i] + 1;
    return ok;
}

static const float IDENTITY[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float SMALL[16] = {0.25f, 0, 0, 0, 0, 0.25f, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float CORNER[16] = {0.25f, 0, 0, 0, 0, 0.25f, 0, 0, 0, 0, 1, 0, -0.75f, -0.75f, 0, 1};
static const float BLACK[4] = {0, 0, 0, 1};
static float params[CC_VK_PARAMS];

/* Slot `slot`: a quad with the corners (-.5, -.5) to (.5, .5) at depth z, tint (r, g, b). */
static void quad(int slot, float z, float r, float g, float b) {
    static const float c[6][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    float mesh[6 * 11];
    for (int i = 0; i < 6; i++) {
        float v[11] = {c[i][0], c[i][1], z, c[i][0] + 0.5f, c[i][1] + 0.5f, 1, 1, 0, r, g, b};
        memcpy(mesh + i * 11, v, sizeof v);
    }
    cc_vk_mesh(slot, mesh, 6);
}

static void tone(float exposure, float knee, float threshold, float strength) {
    params[44] = exposure;
    params[45] = knee;
    params[46] = threshold;
    params[47] = strength;
    cc_vk_params(params);
}

static unsigned red_of(const char *hex) {
    unsigned r;
    sscanf(hex, "%2x", &r);
    return r;
}

/* One frame: slot 1 in the HDR pass (matrix m), the bloom chain when `bloom`, the tone-mapped copy and, when `ui`, slot 2 as UI in a corner. */
static void hdr_frame(const float *m, int bloom, int ui, double fx, double fy, char *px, char *px_ui) {
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_HDR, BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, m);
    if (bloom) cc_vk_bloom();
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_HDR);
    if (ui) cc_vk_draw(2, CC_PIPE_UI, CC_TEX_UI, CORNER);
    cc_vk_submit();
    pixel_at(fx, fy, px);
    pixel_at(0.125, 0.125, px_ui);
    cc_vk_present();
}

int main(void) {
    cc_win_open(320, 240, "test_cc_vk_hdr", 0);
    cc_vk_init();
    static uint8_t white[2 * 2 * 4];
    memset(white, 255, sizeof white);
    cc_vk_texture(CC_TEX_BLOCKS, 2, 2, white);
    cc_vk_texture(CC_TEX_UI, 2, 2, white);
    cc_vk_texture(CC_TEX_GLINT, 2, 2, white);
    char px[9], px2[9], px3[9];

    /* The final pass has the glint pipeline: rgb = src x src + dst over the UI quad under it. */
    quad(1, 0.25f, 1, 0, 0);
    quad(2, 0.25f, 0, 0.5f, 0);
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_COLOUR);
    cc_vk_draw(1, CC_PIPE_UI, CC_TEX_UI, IDENTITY);
    cc_vk_draw(2, CC_PIPE_GLINT, CC_TEX_GLINT, IDENTITY);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_int("test cc_vk hdr a glint draw in the final pass adds its squared colour to the UI under it (FF4000)", 1, near(px, 255, 64, 0));

    /* The HDR target keeps values above 1; the final pass tone-maps them. Tint (2, 0.5, 0.25), knee 0.5: 2 -> 0.5 + 0.5 (1 - exp(-3)). */
    int float_targets = 0;
    for (int i = 0; i < CC_VK_FRAMES; i++) float_targets += S.target[i].hdr != VK_NULL_HANDLE && S.target[i].bloom[CC_VK_BLOOM_LEVELS - 1] != VK_NULL_HANDLE;
    tl_int("test cc_vk hdr every frame in flight has an HDR target and its bloom targets", CC_VK_FRAMES, float_targets);
    quad(1, 0.25f, 2, 0.5f, 0.25f);
    tone(1, 0.5f, 100, 0);
    for (int f = 0; f < 3; f++) hdr_frame(IDENTITY, 0, 0, 0.5, 0.5, px, px2);
    tl_int("test cc_vk hdr the colour (2, 0.5, 0.25) of the HDR target is scaled so that 2 becomes 0.975 (F93E1F)", 1, near(px, 249, 62, 31));
    tone(0.5f, 0.5f, 100, 0);
    hdr_frame(IDENTITY, 0, 0, 0.5, 0.5, px, px2);
    tl_int("test cc_vk hdr with exposure 0.5 it is scaled as (1, 0.25, 0.125): 1 becomes 0.816 (D0341A)", 1, near(px, 208, 52, 26));

    /* A frame that ends after the HDR pass: cc_vk_frame_end runs the final pass with the tone-mapped copy. */
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_HDR, BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_int("test cc_vk hdr a frame that ends after the HDR pass is tone-mapped into the window (D0341A)", 1, near(px, 208, 52, 26));

    /* Bloom: a small quad of value 8 on black. Just outside it the picture is brighter than far away with the chain, black without. */
    quad(1, 0.25f, 8, 8, 8);
    quad(2, 0.25f, 0, 0, 1);
    tone(1, 0.5f, 1, 0.25f);
    for (int f = 0; f < 3; f++) hdr_frame(SMALL, 1, 1, 0.5 + 0.08, 0.5, px, px3);
    hdr_frame(SMALL, 1, 1, 0.95, 0.95, px2, px3);
    tl_int("test cc_vk hdr with the bloom chain a pixel just outside a bright quad glows (red over 24 of 255)", 1, red_of(px) > 24);
    tl_int("test cc_vk hdr the glow is gone far from the bright quad (red under 4 of 255)", 1, red_of(px2) < 4);
    tl_str("test cc_vk hdr the UI drawn in the final pass over a bloomed frame keeps its colour", "0000FFFF", px3);
    hdr_frame(SMALL, 0, 1, 0.5 + 0.08, 0.5, px, px2);
    tl_str("test cc_vk hdr without the bloom chain the pixel just outside the bright quad is black", "000000FF", px);
    tl_str("test cc_vk hdr the UI pixel is the same with and without the bloom chain", px3, px2);
    /* Nothing above the threshold: no glow. */
    quad(1, 0.25f, 0.9f, 0.9f, 0.9f);
    hdr_frame(SMALL, 1, 0, 0.5 + 0.08, 0.5, px, px2);
    tl_str("test cc_vk hdr a quad under the bloom threshold has no glow", "000000FF", px);

    /* The window's size changes: the HDR and bloom targets follow. */
    glfwSetWindowSize(cc_win_window, 400, 300);
    uint8_t events[24 * 16];
    int32_t count;
    cc_win_poll(events, sizeof events, &count);
    quad(1, 0.25f, 8, 8, 8);
    for (int f = 0; f < 3; f++) hdr_frame(SMALL, 1, 0, 0.5 + 0.08, 0.5, px, px2);
    tl_int("test cc_vk hdr after a resize the bloom chain still glows beside the bright quad", 1, red_of(px) > 24);

    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
