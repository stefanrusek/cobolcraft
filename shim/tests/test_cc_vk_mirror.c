/* Implementation test of the planar water mirror (CC-0071, the vibrant mode; shim-abi section 9) through the real window and MoltenVK:
 * cc_vk_mirror before the HDR pass begins the mirror pass into the slot's mirror target; its pipelines draw every vertex mirrored at the
 * level plane that lies parameter float 35 along the world's up direction from the eye, upside down (the winding stays: the culling
 * pipeline draws a face that looks at the eye), and the UI pipeline mirrors directions only. In the HDR pass a marked face that looks
 * up and lies in that plane takes its colour from the mirror target at its own place in the window while float 35 is negative; a
 * marked face at another height, or any marked face while float 35 is not negative, follows the ray through the scene copy.
 * The scene (view space: x right, y down, z into the picture; the eye at the origin, up = (0, -1, 0)): a green level face at y = 0.5
 * from x -2 to 2 and z 1 to 4 (the water); a red wall at z = 4 from x -1 to 1 and y -2 to 0.5 that only the mirror pass draws; a
 * yellow body at z = 4 from x 2.8 to 3.6 and y -2 to 2 that only the mirror pass draws, with the UI pipeline. The mirror pass clears
 * to blue, the HDR pass to black, and the scene copy is taken of the empty HDR picture (black). Seen from the eye the face's point
 * (0, 0.5, 2) mirrors the wall's point (0, 0, 4); its point (1.6, 0.5, 2) mirrors the direction of (3.2, 0, 4): the body, or nothing. */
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

static unsigned channel(const char *hex, int k) {
    unsigned v;
    sscanf(hex + 2 * k, "%2x", &v);
    return v;
}

/* The projection: clip = (x, y, a z + b, z) with depth 0 at z = 0.5 and 1 at z = 10 (column-major). */
#define PA (20.0f / 19.0f)
#define PB (-10.0f / 19.0f)
static const float VIEW[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, PA, 1, 0, 0, PB, 0};
static const float BLUE[4] = {0, 0, 1, 1};
static const float BLACK[4] = {0, 0, 0, 1};
static float params[CC_VK_PARAMS];

/* Slot `slot`: a quad of four corners (x, y, z each) with the tint rgb and the alpha multiplier `alpha`; unlit vertices at brightness 1. */
static void quad(int slot, const float c[4][3], float r, float g, float b, float alpha) {
    static const int order[6] = {0, 1, 2, 0, 2, 3};
    float mesh[6 * 11];
    for (int i = 0; i < 6; i++) {
        const float *p = c[order[i]];
        float v[11] = {p[0], p[1], p[2], 0.5f, 0.5f, 1, alpha, 0, r, g, b};
        memcpy(mesh + i * 11, v, sizeof v);
    }
    cc_vk_mesh(slot, mesh, 6);
}

/* Three frames (every frame in flight): the mirror pass when `mirror` (the body when `body`, then the wall with the culling pipeline),
 * the HDR pass with the scene copy of its empty picture and the level face of slot `face`. The pixels of the face's points
 * (0, y, 2) and (1.6, y, 2) at the window places of y = 0.5. */
static void frames(int mirror, int body, int face, char *px_mirror, char *px_beside) {
    for (int f = 0; f < 3; f++) {
        cc_vk_frame_begin(BLACK);
        if (mirror) {
            cc_vk_mirror(BLUE);
            if (body) cc_vk_draw(5, CC_PIPE_UI, CC_TEX_BLOCKS, VIEW);
            cc_vk_draw(1, CC_PIPE_OPAQUE_CULL, CC_TEX_BLOCKS, VIEW);
        }
        cc_vk_pass_begin(CC_PASS_HDR, BLACK);
        cc_vk_scene();
        cc_vk_draw(face, CC_PIPE_TRANSLUCENT, CC_TEX_BLOCKS, VIEW);
        cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
        cc_vk_fullscreen(CC_SOURCE_HDR);
        cc_vk_submit();
        pixel_at(0.5, 0.625, px_mirror);
        pixel_at(0.9, 0.625, px_beside);
        cc_vk_present();
    }
}

int main(void) {
    cc_win_open(320, 240, "test_cc_vk_mirror", 0);
    cc_vk_init();
    static uint8_t white[2 * 2 * 4];
    memset(white, 255, sizeof white);
    cc_vk_texture(CC_TEX_BLOCKS, 2, 2, white);
    cc_vk_hdr_targets(1);
    static const float wall[4][3] = {{-1, -2, 4}, {1, -2, 4}, {1, 0.5f, 4}, {-1, 0.5f, 4}};
    static const float level[4][3] = {{-2, 0.5f, 4}, {2, 0.5f, 4}, {2, 0.5f, 1}, {-2, 0.5f, 1}};
    static const float lower[4][3] = {{-2, 0.8f, 6.4f}, {2, 0.8f, 6.4f}, {2, 0.8f, 1.6f}, {-2, 0.8f, 1.6f}};
    static const float sky_body[4][3] = {{2.8f, -2, 4}, {3.6f, -2, 4}, {3.6f, 2, 4}, {2.8f, 2, 4}};
    quad(1, wall, 1, 0, 0, 1);
    quad(2, level, 0, 1, 0, 0.99609375f);
    quad(3, level, 0, 1, 0, 1);
    quad(4, lower, 0, 1, 0, 0.99609375f);
    quad(5, sky_body, 1, 1, 0, 1);
    int targets = 0;
    for (int i = 0; i < CC_VK_FRAMES; i++) targets += S.target[i].mirror != VK_NULL_HANDLE && S.target[i].mirror_extent.width == (S.extent.width + 1) / 2 && S.target[i].mirror_extent.height == (S.extent.height + 1) / 2;
    tl_int("test cc_vk mirror every frame in flight has a mirror target of half the window's extent while the float targets are on", CC_VK_FRAMES, targets);
    /* No fog, the focal terms 1, up = (0, -1, 0); the tone curve the identity; the projection's depth terms in floats 58 and 59; the
     * reflection: strength 1 (float 23), the share at a straight look 1 (float 27), reach 8 (float 31); the plane 0.5 under the eye
     * (float 35). */
    float fog[13] = {0, 0, 0, 0, 1e9f, 2e9f, 1, 1, 0, -1, 0, 1e9f, 2e9f};
    cc_vk_fog(fog);
    params[0] = 2; params[44] = 1; params[45] = 1;
    params[56] = 1; params[57] = 1; params[58] = -PA; params[59] = PB;
    params[23] = 1; params[27] = 1; params[31] = 8; params[35] = -0.5f;
    cc_vk_params(params);
    char a[9], b[9];
    frames(1, 0, 3, a, b);
    tl_str("test cc_vk mirror an unmarked level face keeps its own colour", "00FF00FF", a);
    frames(1, 0, 2, a, b);
    tl_int("test cc_vk mirror a marked face in the plane shows the wall that only the mirror pass drew (red over 200, green and blue under 60 of 255)", 1, channel(a, 0) > 200 && channel(a, 1) < 60 && channel(a, 2) < 60);
    tl_int("test cc_vk mirror beside the wall's image it shows the mirror pass's clear colour (blue over 200, red and green under 60)", 1, channel(b, 2) > 200 && channel(b, 0) < 60 && channel(b, 1) < 60);
    frames(1, 1, 2, a, b);
    tl_int("test cc_vk mirror a body drawn with the UI pipeline is mirrored by its direction (yellow beside the wall: red and green over 200, blue under 60)", 1, channel(b, 0) > 200 && channel(b, 1) > 200 && channel(b, 2) < 60);
    tl_int("test cc_vk mirror the wall drawn after the body still shows at its place (red over 200, green under 60)", 1, channel(a, 0) > 200 && channel(a, 1) < 60);
    /* The lower face's points (0, 0.8, 3.2) and (2.56, 0.8, 3.2) lie at the same window places. */
    frames(1, 0, 4, a, b);
    tl_str("test cc_vk mirror a marked face 0.3 under the plane follows the ray through the scene copy (the empty HDR picture: black)", "000000FF", a);
    params[35] = 1;
    cc_vk_params(params);
    frames(1, 0, 2, a, b);
    tl_str("test cc_vk mirror with float 35 at 1 (no plane) a marked face in the plane follows the ray through the scene copy (black)", "000000FF", a);
    frames(0, 0, 2, a, b);
    tl_str("test cc_vk mirror a frame needs no mirror pass", "000000FF", a);
    tl_int("test cc_vk mirror switched off the float targets free the mirror target", 0, cc_vk_hdr_targets(0) + (S.target[0].mirror != VK_NULL_HANDLE));
    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
