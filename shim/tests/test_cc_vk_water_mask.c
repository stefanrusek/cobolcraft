/* Implementation test of the water mask (CC-0130; shim-abi section 9, docs/protocol/34-8 section 7.4: the boat's water patch) against the real GPU.
 * CC_PIPE_DEPTH in the main pass and in the HDR pass writes depth and no colour: a mask quad drawn first leaves the clear colour where it
 * lies, and a quad behind it that is drawn afterwards (the water) shows only beside it; a quad in front of the mask is drawn over it. */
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

/* The left half of the window: x scaled by 1 and moved 0.5 to the left, y doubled. */
static const float LEFT[16] = {1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, -0.5f, 0, 0, 1};
static const float WHOLE[16] = {2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float BLACK[4] = {0, 0, 0, 1};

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

static int is_black(const char *hex) {
    return near(hex, 0, 0, 0);
}

int main(void) {
    cc_win_open(320, 240, "test_cc_vk_water_mask", 0);
    cc_vk_init();
    static uint8_t white[2 * 2 * 4];
    memset(white, 255, sizeof white);
    cc_vk_texture(CC_TEX_BLOCKS, 2, 2, white);
    cc_vk_texture(CC_TEX_UI, 2, 2, white);
    char left[9], right[9];
    quad(1, 0.25f, 1, 1, 1); /* the mask */
    quad(2, 0.5f, 0, 0, 1);  /* behind it: the water */
    quad(3, 0.125f, 1, 0, 0); /* in front of it */

    /* The main pass. */
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_UI, LEFT);
    cc_vk_draw(2, CC_PIPE_TRANSLUCENT_CULL, CC_TEX_BLOCKS, WHOLE);
    cc_vk_submit();
    pixel_at(0.25, 0.5, left);
    pixel_at(0.75, 0.5, right);
    cc_vk_present();
    tl_str("test cc_vk water mask main pass: the mask draws no colour and hides the quad behind it that is drawn later", "000000FF", left);
    tl_str("test cc_vk water mask main pass: beside the mask the later quad is drawn", "0000FFFF", right);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(2, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, WHOLE);
    cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_UI, LEFT);
    cc_vk_submit();
    pixel_at(0.25, 0.5, left);
    cc_vk_present();
    tl_str("test cc_vk water mask main pass: the mask draws no colour over a quad drawn before it", "0000FFFF", left);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_UI, LEFT);
    cc_vk_draw(3, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, WHOLE);
    cc_vk_submit();
    pixel_at(0.25, 0.5, left);
    cc_vk_present();
    tl_str("test cc_vk water mask main pass: a quad in front of the mask is drawn over it", "FF0000FF", left);

    /* The HDR pass (the vibrant mode): the same, through the tone-mapped copy. */
    cc_vk_hdr_targets(1);
    static float params[CC_VK_PARAMS];
    params[44] = 1;
    params[45] = 0.5f;
    params[46] = 100;
    cc_vk_params(params);
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_HDR, BLACK);
    cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_UI, LEFT);
    cc_vk_draw(2, CC_PIPE_TRANSLUCENT_CULL, CC_TEX_BLOCKS, WHOLE);
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_HDR);
    cc_vk_submit();
    pixel_at(0.25, 0.5, left);
    pixel_at(0.75, 0.5, right);
    cc_vk_present();
    tl_int("test cc_vk water mask HDR pass: the mask draws no colour and hides the quad behind it that is drawn later", 1, is_black(left));
    tl_int("test cc_vk water mask HDR pass: beside the mask the later quad is drawn", 0, is_black(right));

    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
