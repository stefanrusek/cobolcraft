/* Implementation test of the second shadow map (CC-0071, the vibrant mode's shadows beyond the first map; shim-abi section 9) through
 * the real window and MoltenVK: cc_vk_shadow_cascade inside the shadow pass makes the draws that follow go to the slot's second shadow
 * target; the world shader of the HDR pass reads the first map where the fragment is inside it, else the second (its clip coordinates
 * are the first map's x float 7 + floats 2 and 3), and no map while float 7 is 0.
 * The scene: a lit quad over the whole window, the light straight onto it (red, strength 1). The first map covers the window's clip
 * x -1 to -0.5 and y -0.25 to 0.25, the second the whole window. */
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

static unsigned red_of(const char *hex) {
    unsigned r;
    sscanf(hex, "%2x", &r);
    return r;
}

static const float IDENTITY[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float WHOLE[16] = {2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float SMALL[16] = {0.25f, 0, 0, 0, 0, 0.25f, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float BLACK[4] = {0, 0, 0, 1};
static float params[CC_VK_PARAMS];

/* Slot `slot`: a quad with the corners (-.5, -.5) to (.5, .5) at depth z; lit vertices (CC-0066) with the sky light 240 when `lit`. */
static void quad(int slot, float z, int lit) {
    static const float c[6][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    float mesh[6 * 11];
    for (int i = 0; i < 6; i++) {
        float v[11] = {c[i][0], c[i][1], z, c[i][0] + 0.5f, c[i][1] + 0.5f, lit ? 240 * 256 : 1, 1, lit ? -(1 + 255 + 256 * 255) : 0, 1, 1, 1};
        memcpy(mesh + i * 11, v, sizeof v);
    }
    cc_vk_mesh(slot, mesh, 6);
}

/* Three frames (every frame in flight): the shadow pass with slot 2 over the whole first map when `near`, the second map with slot 2
 * round its middle when `far`; then the lit quad in the HDR pass. The pixels at the window's clip x -0.75, 0 and 0.6 (y 0). */
static void frames(int near, int far, char *px_near, char *px_middle, char *px_open) {
    for (int f = 0; f < 3; f++) {
        cc_vk_frame_begin(BLACK);
        cc_vk_pass_begin(CC_PASS_SHADOW, BLACK);
        if (near) cc_vk_draw(2, CC_PIPE_DEPTH, CC_TEX_BLOCKS, WHOLE);
        cc_vk_shadow_cascade();
        if (far) cc_vk_draw(2, CC_PIPE_DEPTH, CC_TEX_BLOCKS, SMALL);
        cc_vk_pass_begin(CC_PASS_HDR, BLACK);
        cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, WHOLE);
        cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
        cc_vk_fullscreen(CC_SOURCE_HDR);
        cc_vk_submit();
        pixel_at(0.125, 0.5, px_near);
        pixel_at(0.5, 0.5, px_middle);
        pixel_at(0.8, 0.5, px_open);
        cc_vk_present();
    }
}

int main(void) {
    cc_win_open(320, 240, "test_cc_vk_cascade", 0);
    cc_vk_init();
    static uint8_t white[2 * 2 * 4], grey[16 * 16 * 4];
    memset(white, 255, sizeof white);
    memset(grey, 64, sizeof grey);
    cc_vk_texture(CC_TEX_BLOCKS, 2, 2, white);
    cc_vk_lightmap(grey);
    cc_vk_hdr_targets(1);
    quad(1, 0.5f, 1);
    quad(2, 0.25f, 0);
    int targets = 0;
    for (int i = 0; i < CC_VK_FRAMES; i++) targets += S.target[i].shadow_far != VK_NULL_HANDLE && S.target[i].shadow_far != S.target[i].shadow;
    tl_int("test cc_vk cascade every frame in flight has a second shadow target", CC_VK_FRAMES, targets);
    /* The vibrant shading: on, strength 1, gain 1, the light towards the eye's side of the quad, a red direct light, the first map's
     * matrix (x = 4 x + 3, y = 4 y, depth 0.5), the second map a quarter of its scale, moved by -0.75: x = x, y = y. */
    params[0] = 1; params[4] = 1; params[5] = 1; params[6] = 1;
    params[10] = 1; params[11] = 0.01f; params[15] = 0.85f; params[16] = 1; params[19] = 1;
    params[20] = 4; params[25] = 4; params[30] = 0.1f; params[32] = 3; params[34] = 0.4f; params[35] = 1;
    params[36] = 0; params[37] = 1; params[38] = 50; params[39] = 0.2f;
    params[44] = 1; params[45] = 1;
    params[7] = 0.25f; params[2] = -0.75f; params[3] = 0;
    cc_vk_params(params);
    char a[9], b[9], c[9], a0[9], b0[9], c0[9];
    frames(0, 0, a0, b0, c0);
    tl_int("test cc_vk cascade with no caster in either map the quad gets the direct light everywhere (red over 200 of 255)", 3, (red_of(a0) > 200) + (red_of(b0) > 200) + (red_of(c0) > 200));
    frames(0, 1, a, b, c);
    tl_int("test cc_vk cascade a caster in the second map shadows the quad outside the first map (red at least 100 under the lit one)", 1, red_of(b) + 100 <= red_of(b0));
    tl_str("test cc_vk cascade beside that caster the quad keeps the direct light", c0, c);
    tl_str("test cc_vk cascade inside the first map the second map's caster is not asked (and it is not over that place)", a0, a);
    frames(1, 0, a, b, c);
    tl_int("test cc_vk cascade a caster in the first map shadows the quad inside the first map", 1, red_of(a) + 100 <= red_of(a0));
    tl_str("test cc_vk cascade the first map's caster does not shadow the quad outside the first map", b0, b);
    params[7] = 0;
    cc_vk_params(params);
    frames(0, 1, a, b, c);
    tl_str("test cc_vk cascade with float 7 at 0 the second map is not read: its caster shadows nothing", b0, b);
    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
