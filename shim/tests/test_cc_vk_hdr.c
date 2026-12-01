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

/* Slot `slot`: the quad as lit vertices (CC-0066: block light 240, no sky light, shade and occlusion 255), white, at depth z. */
static void lit_quad(int slot, float z) {
    static const float c[6][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    float mesh[6 * 11];
    for (int i = 0; i < 6; i++) {
        float v[11] = {c[i][0], c[i][1], z, c[i][0] + 0.5f, c[i][1] + 0.5f, 240, 1, -(1 + 255 + 256 * 255), 1, 1, 1};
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

/* The bytes of the float targets of every frame in flight at a framebuffer of w x h (8 bytes a texel): the HDR target, the scene target of cc_vk_scene (as large), the target of
 * the light in the air (half the extent, rounded up) and the bloom targets (the extent halved 1 to CC_VK_BLOOM_LEVELS times, at least 1). */
static int float_bytes(int w, int h) {
    int texels = 2 * w * h + ((w + 1) / 2) * ((h + 1) / 2);
    for (int k = 1; k <= CC_VK_BLOOM_LEVELS; k++) texels += ((w >> k) > 0 ? w >> k : 1) * ((h >> k) > 0 ? h >> k : 1);
    return texels * 8 * CC_VK_FRAMES;
}

/* The frames in flight that have any float target. */
static int float_targets(void) {
    int n = 0;
    for (int i = 0; i < CC_VK_FRAMES; i++) n += S.target[i].hdr != VK_NULL_HANDLE || S.target[i].volume != VK_NULL_HANDLE || S.target[i].bloom[CC_VK_BLOOM_LEVELS - 1] != VK_NULL_HANDLE;
    return n;
}

/* 1 when each channel of "RRGGBBAA" is within 4 of the expected one. */
static int about(const char *hex, int r, int g, int b) {
    unsigned c[3];
    sscanf(hex, "%2x%2x%2x", &c[0], &c[1], &c[2]);
    int want[3] = {r, g, b}, ok = 1;
    for (int i = 0; i < 3; i++) ok &= (int)c[i] >= want[i] - 4 && (int)c[i] <= want[i] + 4;
    return ok;
}

/* One frame with the light in the air (cc_vk_volume): slot 3 in the shadow pass (the left half of the map, nearer to the light than
 * every place in the air), slot 1 in the HDR pass when `surface`, cc_vk_volume when `air`, then slot 2 (behind slot 1's depth, inside
 * its outline) when `hand`, the bloom chain when `bloom`, the tone-mapped copy and slot 2 as UI in the opposite corner. */
static const float LEFT[16] = {1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, -0.5f, 0, 0, 1};
static const float BEHIND[16] = {0.25f, 0, 0, 0, 0, 0.25f, 0, 0, 0, 0, 1, 0, 0.25f, 0.25f, 0, 1};
static void air_frame(int surface, int air, int hand, int bloom, double fx, double fy, char *px, char *px_ui) {
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_SHADOW, BLACK);
    cc_vk_draw(3, CC_PIPE_DEPTH, CC_TEX_BLOCKS, LEFT);
    cc_vk_pass_begin(CC_PASS_HDR, BLACK);
    if (surface) cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    if (air) cc_vk_volume();
    if (hand) cc_vk_draw(2, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, BEHIND);
    if (bloom) cc_vk_bloom();
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_HDR);
    cc_vk_draw(2, CC_PIPE_UI, CC_TEX_UI, CORNER);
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
    int fw, fh;
    glfwGetFramebufferSize(cc_win_window, &fw, &fh);

    /* The float targets exist only while cc_vk_hdr_targets has switched them on (the vibrant mode): none after cc_vk_init. The frame
     * below (the main pass by itself, the final pass) runs without them. */
    tl_int("test cc_vk hdr after cc_vk_init no frame in flight has a float target", 0, float_targets());
    tl_int("test cc_vk hdr cc_vk_hdr_targets(0) while they are off reports 0 bytes", 0, cc_vk_hdr_targets(0));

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
    tl_int("test cc_vk hdr cc_vk_hdr_targets(1) reports the bytes of the float targets (8 a texel: HDR, air, bloom levels, every frame in flight)", float_bytes(fw, fh), cc_vk_hdr_targets(1));
    tl_int("test cc_vk hdr switched on again it reports the same bytes", float_bytes(fw, fh), cc_vk_hdr_targets(1));
    tl_int("test cc_vk hdr every frame in flight has its float targets now", CC_VK_FRAMES, float_targets());
    tl_int("test cc_vk hdr cc_vk_hdr_targets(-1) while they are on changes nothing and reports their bytes", float_bytes(fw, fh), cc_vk_hdr_targets(-1));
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

    /* Saturation (float 51): the colour is moved away from its grey (luma 0.2126, 0.7152, 0.0722) by 1 + the value before the tone
     * curve. (0.5, 0.25, 0.25) has the luma 0.303: with 0.5 it becomes (0.598, 0.223, 0.223) = (153, 57, 57). */
    quad(1, 0.25f, 0.5f, 0.25f, 0.25f);
    tone(1, 100, 100, 0);
    params[51] = 0.5f;
    cc_vk_params(params);
    hdr_frame(SMALL, 0, 0, 0.5, 0.5, px, px2);
    tl_int("test cc_vk hdr the saturation 0.5 moves (0.5, 0.25, 0.25) away from its grey to (153, 57, 57)", 1, near(px, 153, 57, 57));
    params[51] = 0;
    cc_vk_params(params);
    hdr_frame(SMALL, 0, 0, 0.5, 0.5, px, px2);
    tl_int("test cc_vk hdr with the saturation 0 the colour is kept (128, 64, 64)", 1, near(px, 128, 64, 64));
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

    /* The light in the air (cc_vk_volume). The view position of a pixel is (ndc x w, ndc y w, w) with w = 1 / depth (floats 56 to 59:
     * 1, 1, 0, 1); the matrix to the shadow map (floats 20 to 35) keeps x and y and puts every place at depth 0.5; the shadow pass
     * draws a quad at depth 0.25 over the map's left half: the air left of the eye's axis is in shadow, the air right of it is lit.
     * Direct light (1, 0.5, 0.25) (floats 16 to 18), strength 0.5, no forward term, reach 1, the open air's share 1 (float 43): lit
     * air along the whole reach adds 0.5 x (1 - exp(-4)) = 0.491 of it: (0.491, 0.245, 0.123). */
    memset(params, 0, sizeof params);
    params[16] = 1; params[17] = 0.5f; params[18] = 0.25f;
    params[20] = 1; params[25] = 1; params[34] = 0.5f; params[35] = 1;
    params[43] = 1; params[52] = 0.5f; params[55] = 1;
    params[56] = 1; params[57] = 1; params[58] = 0; params[59] = 1;
    params[62] = 1; params[63] = 100;
    tone(1, 100, 100, 0);
    quad(1, 0.5f, 1, 0, 0);
    quad(2, 0.9f, 0, 0, 1);
    quad(3, 0.25f, 1, 1, 1);
    int air_targets = 0;
    for (int i = 0; i < CC_VK_FRAMES; i++) air_targets += S.target[i].volume != VK_NULL_HANDLE && S.target[i].volume_extent.width == (S.extent.width + 1) / 2 && S.target[i].volume_extent.height == (S.extent.height + 1) / 2;
    tl_int("test cc_vk volume every frame in flight has a float target of half the window's extent", CC_VK_FRAMES, air_targets);
    for (int f = 0; f < 3; f++) air_frame(0, 1, 0, 0, 0.75, 0.5, px, px3);
    tl_int("test cc_vk volume lit air in front of the empty sky gets the direct light x strength x (1 - exp(-4)) (7D3F1F)", 1, about(px, 125, 63, 31));
    air_frame(0, 1, 0, 0, 0.25, 0.5, px, px3);
    tl_str("test cc_vk volume air in the shadow of the map's left half stays black", "000000FF", px);
    air_frame(0, 0, 0, 0, 0.75, 0.5, px2, px3);
    tl_str("test cc_vk volume a frame without cc_vk_volume has no light in the air", "000000FF", px2);
    /* The beam's weight: the light is times share + (1 - share) x (1 - lit share) cubed. With the share 0.25 the wholly lit way
     * keeps a quarter (0.123 of the red: 31 of 255). With the map moved 0.2236 to the right (float 32) the way at ndc x 0.5 (x from 0
     * to 0.447) is half in the shadow: with the share 0 it gets 0.5 x 0.125 x (1 - exp(-2)) = 0.054 (14 of 255; the lit share is
     * 0.5 within a step of 24, so 8 to 20), with the share 1 eight times that. */
    params[43] = 0.25f;
    cc_vk_params(params);
    air_frame(0, 1, 0, 0, 0.75, 0.5, px, px3);
    tl_int("test cc_vk volume with the open air's share 0.25 the wholly lit way keeps a quarter of the light (1F1008)", 1, about(px, 31, 16, 8));
    params[43] = 0; params[32] = -0.2236f;
    cc_vk_params(params);
    air_frame(0, 1, 0, 0, 0.75, 0.5, px, px3);
    tl_int("test cc_vk volume with the share 0 a way half in the shadow gets the light x (1 - 0.5) cubed (red 8 to 20 of 255)", 1, red_of(px) >= 8 && red_of(px) <= 20);
    params[43] = 1;
    cc_vk_params(params);
    air_frame(0, 1, 0, 0, 0.75, 0.5, px2, px3);
    tl_int("test cc_vk volume with the share 1 the same way gets the light of its lit half (red 95 to 125 of 255)", 1, red_of(px2) >= 95 && red_of(px2) <= 125);
    params[32] = 0;
    cc_vk_params(params);
    /* Forward term: weight 1 doubles the light along the light's direction (0, 0, 1) at the centre's right neighbour (cosine near 1). */
    params[10] = 1; params[53] = 1;
    cc_vk_params(params);
    air_frame(0, 1, 0, 0, 0.52, 0.5, px, px3);
    tl_int("test cc_vk volume towards the light the forward term adds to it (red over 230 of 255 with weight 1)", 1, red_of(px) > 230);
    params[53] = 0;
    /* Haze: a red surface at depth 0.5 (w = 2), density 0.5, haze colour blue, no scattered light. At ndc x 0.25 the distance is
     * sqrt(0.5 x 0.5 + 4) = 2.06: the surface keeps exp(-1.03) = 0.357 and gets 0.643 of the haze colour. In the shadow nothing changes. */
    params[52] = 0; params[54] = 0.5f;
    cc_vk_params(params);
    for (int f = 0; f < 3; f++) air_frame(1, 1, 0, 0, 0.625, 0.5, px, px3);
    tl_int("test cc_vk volume a surface behind lit air is mixed towards the haze colour by 1 - exp(-density x distance) (5B00A4)", 1, about(px, 91, 0, 164));
    air_frame(1, 1, 0, 0, 0.375, 0.5, px, px3);
    tl_str("test cc_vk volume a surface behind air in shadow keeps its colour", "FF0000FF", px);
    /* After cc_vk_volume the HDR pass goes on with its depth cleared: a quad behind the surface's depth is drawn, without haze; the
     * bloom chain and the UI follow as before. */
    air_frame(1, 1, 1, 1, 0.625, 0.625, px, px3);
    tl_str("test cc_vk volume a draw after cc_vk_volume is drawn over the picture whatever the depth before (the hand)", "0000FFFF", px);
    tl_str("test cc_vk volume the UI of the final pass keeps its colour", "0000FFFF", px3);
    air_frame(1, 0, 1, 0, 0.625, 0.5, px, px2);
    tl_str("test cc_vk volume without cc_vk_volume the surface keeps its colour in the light too", "FF0000FF", px);
    tl_str("test cc_vk volume the UI pixel is the same with and without the light in the air", px3, px2);
    glfwSetWindowSize(cc_win_window, 320, 240);
    cc_win_poll(events, sizeof events, &count);
    for (int f = 0; f < 3; f++) air_frame(1, 1, 0, 0, 0.625, 0.5, px, px3);
    tl_int("test cc_vk volume after a resize the haze is as before (5B00A4)", 1, about(px, 91, 0, 164));

    /* Switched off, the float targets are gone and a frame of the main pass is drawn as before; a resize while they are off makes
     * none; switched on again they have the new extent and the HDR pass works. */
    tl_int("test cc_vk hdr cc_vk_hdr_targets(0) reports 0 bytes", 0, cc_vk_hdr_targets(0));
    tl_int("test cc_vk hdr cc_vk_hdr_targets(-1) while they are off changes nothing and reports 0 bytes", 0, cc_vk_hdr_targets(-1));
    tl_int("test cc_vk hdr switched off no frame in flight has a float target", 0, float_targets());
    params[0] = 0; params[10] = 0; params[52] = 0; params[54] = 0;
    cc_vk_params(params);
    quad(1, 0.25f, 1, 0, 0);
    for (int f = 0; f < 3; f++) {
        cc_vk_frame_begin(BLACK);
        cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
        cc_vk_submit();
        pixel_at(0.5, 0.5, px);
        cc_vk_present();
    }
    tl_str("test cc_vk hdr without float targets a frame of the main pass shows its quad (FF0000FF)", "FF0000FF", px);
    glfwSetWindowSize(cc_win_window, 400, 300);
    cc_win_poll(events, sizeof events, &count);
    for (int f = 0; f < 3; f++) {
        cc_vk_frame_begin(BLACK);
        cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
        cc_vk_submit();
        pixel_at(0.5, 0.5, px);
        cc_vk_present();
    }
    tl_str("test cc_vk hdr after a resize without float targets the main pass shows its quad (FF0000FF)", "FF0000FF", px);
    tl_int("test cc_vk hdr the resize made no float target", 0, float_targets());
    /* The main pass (the beta and vanilla modes) has the world shader of the lane before CC-0071: what the vibrant mode adds (here the
     * emission, gain float 49) is the HDR pass's alone. A lit quad on a light map of half grey: in the main pass the gain changes nothing. */
    static uint8_t grey[16 * 16 * 4];
    memset(grey, 128, sizeof grey);
    cc_vk_lightmap(grey);
    lit_quad(1, 0.25f);
    params[0] = 1; params[48] = 0; params[49] = 4; params[50] = 1;
    cc_vk_params(params);
    for (int f = 0; f < 3; f++) {
        cc_vk_frame_begin(BLACK);
        cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
        cc_vk_submit();
        pixel_at(0.5, 0.5, px);
        cc_vk_present();
    }
    params[49] = 0;
    cc_vk_params(params);
    for (int f = 0; f < 3; f++) {
        cc_vk_frame_begin(BLACK);
        cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
        cc_vk_submit();
        pixel_at(0.5, 0.5, px2);
        cc_vk_present();
    }
    tl_str("test cc_vk hdr in the main pass a lit quad is the same with the emission gain 4 and 0 (the main pass has no vibrant shading)", px2, px);
    tl_int("test cc_vk hdr that quad shows the light map's half grey (red under 200 of 255)", 1, red_of(px2) < 200);
    glfwGetFramebufferSize(cc_win_window, &fw, &fh);
    tl_int("test cc_vk hdr switched on after the resize the bytes are those of the new extent", float_bytes(fw, fh), cc_vk_hdr_targets(1));
    quad(1, 0.25f, 2, 0.5f, 0.25f);
    tone(1, 0.5f, 100, 0);
    for (int f = 0; f < 3; f++) hdr_frame(IDENTITY, 0, 0, 0.5, 0.5, px, px2);
    tl_int("test cc_vk hdr switched on again the HDR pass shows (2, 0.5, 0.25) as F93E1F", 1, near(px, 249, 62, 31));
    lit_quad(1, 0.25f);
    tone(1, 1, 100, 0);
    for (int f = 0; f < 3; f++) hdr_frame(IDENTITY, 0, 0, 0.5, 0.5, px2, px3);
    params[49] = 4;
    cc_vk_params(params);
    for (int f = 0; f < 3; f++) hdr_frame(IDENTITY, 0, 0, 0.5, 0.5, px, px3);
    tl_int("test cc_vk hdr in the HDR pass the emission gain 4 makes the lit quad brighter (red above the gain 0 picture's by more than 40)", 1, red_of(px) > red_of(px2) + 40);

    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
