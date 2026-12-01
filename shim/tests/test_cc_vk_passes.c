/* Implementation test of the renderer with several passes (CC-0070; shim-abi section 9) against the real GPU.
 * A frame has up to three passes, in this order: CC_PASS_SHADOW (a depth-only target of CC_VK_SHADOW_SIZE squared), CC_PASS_MAIN
 * (an offscreen colour and depth target of the window's extent) and CC_PASS_FINAL (the window). cc_vk_pass_begin begins one and
 * ends the pass that was open, cc_vk_pass_end ends the open one. A frame that names no pass draws into the main pass, and
 * cc_vk_frame_end copies the main colour target to the window with the fullscreen pipeline (cc_vk_fullscreen). Each frame in
 * flight has its own targets. The world shaders read the shadow target through set 1 binding 2; the diagnostic view (float 1 of
 * the parameter block) shows it (CC_VIEW_SHADOW) or the face normal in view space (CC_VIEW_NORMAL). */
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
static const float HALF[16] = {0.5f, 0, 0, 0, 0, 0.5f, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float WHOLE[16] = {2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
/* w = 1 + 0.5 x: the view position the world shaders recover is (x, y, 1 + 0.5 x), a plane tilted about the y axis. */
static const float TILT[16] = {1, 0, 0, 0.5f, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
static const float BLACK[4] = {0, 0, 0, 1};
static float params[CC_VK_PARAMS];

/* Slot `slot`: a quad with the corners (-.5, -.5) to (.5, .5) at depth z, texture coordinates 0 to 1 across it, tint (r, g, b). */
static void quad(int slot, float z, float r, float g, float b) {
    static const float c[6][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    float mesh[6 * 11];
    for (int i = 0; i < 6; i++) {
        float v[11] = {c[i][0], c[i][1], z, c[i][0] + 0.5f, c[i][1] + 0.5f, 1, 1, 0, r, g, b};
        memcpy(mesh + i * 11, v, sizeof v);
    }
    cc_vk_mesh(slot, mesh, 6);
}

static void view(int v) {
    params[1] = (float)v;
    cc_vk_params(params);
}

int main(void) {
    cc_win_open(320, 240, "test_cc_vk_passes", 0);
    cc_vk_init();
    static uint8_t white[2 * 2 * 4];
    memset(white, 255, sizeof white);
    cc_vk_texture(CC_TEX_BLOCKS, 2, 2, white);
    cc_vk_texture(CC_TEX_UI, 2, 2, white);
    char px[9], px2[9];

    /* FR-001: a set of targets per frame in flight. */
    int targets = 0, distinct = 1;
    for (int i = 0; i < CC_VK_FRAMES; i++) {
        targets += S.target[i].colour != VK_NULL_HANDLE && S.target[i].depth != VK_NULL_HANDLE && S.target[i].shadow != VK_NULL_HANDLE;
        distinct &= i == 0 || S.target[i].colour != S.target[0].colour;
    }
    tl_int("test cc_vk passes every frame in flight has a colour, a depth and a shadow target", CC_VK_FRAMES, targets);
    tl_int("test cc_vk passes the frames in flight do not share a target", 1, distinct);

    /* A frame that names no pass: the main pass, then the copy to the window. */
    quad(1, 0.25f, 1, 0, 0);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    pixel_at(0.05, 0.05, px2);
    cc_vk_present();
    tl_str("test cc_vk passes a frame without a pass call shows its draw in the window", "FF0000FF", px);
    tl_str("test cc_vk passes a frame without a pass call shows the clear colour beside the draw", "000000FF", px2);

    /* FR-002, FR-003, FR-004: the shadow pass draws slot 1 with one matrix into the depth-only target; the main pass draws the same
     * slot with another matrix, and the world shader shows the shadow target it samples (texture coordinate = position in the target). */
    quad(1, 0.25f, 1, 1, 1);
    view(CC_VIEW_SHADOW);
    for (int f = 0; f < 3; f++) { /* three frames: each slot of the frames in flight gets its own shadow target right */
        cc_vk_frame_begin(BLACK);
        cc_vk_pass_begin(CC_PASS_SHADOW, BLACK);
        cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_BLOCKS, HALF);
        cc_vk_pass_end();
        cc_vk_pass_begin(CC_PASS_MAIN, BLACK);
        cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, WHOLE);
        cc_vk_submit();
        pixel_at(0.5, 0.5, px);
        pixel_at(0.1, 0.1, px2);
        cc_vk_present();
    }
    tl_str("test cc_vk passes the world shader reads the depth the shadow pass drew (0.25) where its quad lies", "404040FF", px);
    tl_str("test cc_vk passes the world shader reads the cleared depth (1.0) of the shadow target beside the quad", "FFFFFFFF", px2);

    /* FR-005: the face normal in view space (x right, y down, z into the picture; towards the viewer), shown as normal / 2 + 0.5. */
    view(CC_VIEW_NORMAL);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_int("test cc_vk passes the normal of a quad that faces the viewer is (0, 0, -1)", 1, near(px, 128, 128, 0));
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, TILT);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_int("test cc_vk passes the normal of the plane z = 1 + x / 2 is (1, 0, -2) / sqrt 5", 1, near(px, 185, 128, 13));
    view(CC_VIEW_NONE);

    /* The final pass named by the caller: the fullscreen draw of a target, then user-interface draws over it. */
    quad(1, 0.5f, 1, 0, 0);
    quad(2, 0, 0, 1, 0);
    static const float CORNER[16] = {0.2f, 0, 0, 0, 0, 0.2f, 0, 0, 0, 0, 1, 0, -0.8f, -0.8f, 0, 1};
    char path[] = "/tmp/test_cc_vk_passes_XXXXXX";
    close(mkstemp(path));
    unlink(path);
    cc_vk_screenshot(path);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_COLOUR);
    cc_vk_draw(2, CC_PIPE_UI, CC_TEX_UI, CORNER);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    pixel_at(0.1, 0.1, px2);
    cc_vk_present();
    tl_str("test cc_vk passes the fullscreen draw of the final pass shows the main colour target", "FF0000FF", px);
    tl_str("test cc_vk passes a user-interface draw of the final pass lies over it", "00FF00FF", px2);
    /* FR-006: the screenshot is the final picture. */
    static uint8_t file[1 << 22], raw[1 << 22];
    FILE *f = fopen(path, "rb");
    size_t n = f == NULL ? 0 : fread(file, 1, sizeof file, f);
    if (f != NULL) fclose(f);
    unlink(path);
    int w = n < 45 ? 1 : file[16] << 24 | file[17] << 16 | file[18] << 8 | file[19], h = n < 45 ? 1 : file[20] << 24 | file[21] << 16 | file[22] << 8 | file[23];
    int32_t len = (int32_t)((uint32_t)file[33] << 24 | (uint32_t)file[34] << 16 | (uint32_t)file[35] << 8 | file[36]), out = 0;
    int read = n >= 45 && cc_inflate(CC_ZLIB, file + 41, len, raw, sizeof raw, &out) == 0;
    const uint8_t *q = raw + (size_t)(h / 10) * ((size_t)w * 4 + 1) + 1 + (size_t)(w / 10) * 4, *c = raw + (size_t)(h / 2) * ((size_t)w * 4 + 1) + 1 + (size_t)(w / 2) * 4;
    snprintf(px, sizeof px, "%02X%02X%02X%02X", q[0], q[1], q[2], q[3]);
    snprintf(px2, sizeof px2, "%02X%02X%02X%02X", c[0], c[1], c[2], c[3]);
    tl_int("test cc_vk passes the screenshot of that frame is a readable PNG", 1, read);
    tl_str("test cc_vk passes the screenshot holds the user-interface draw of the final pass", "00FF00FF", px);
    tl_str("test cc_vk passes the screenshot holds the main colour target under it", "FF0000FF", px2);

    /* The depth targets can be sampled: the fullscreen draw shows the main depth target, then the shadow target. */
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_DEPTH);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    pixel_at(0.1, 0.1, px2);
    cc_vk_present();
    tl_str("test cc_vk passes the fullscreen draw of the main depth target shows the quad's depth (0.5)", "808080FF", px);
    tl_str("test cc_vk passes the fullscreen draw of the main depth target shows the cleared depth beside it", "FFFFFFFF", px2);
    quad(1, 0.75f, 1, 1, 1);
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_SHADOW, BLACK);
    cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_BLOCKS, HALF);
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK); /* ends the shadow pass; the main pass was not asked for: it runs empty */
    cc_vk_fullscreen(CC_SOURCE_SHADOW);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    pixel_at(0.1, 0.1, px2);
    cc_vk_present();
    tl_str("test cc_vk passes the fullscreen draw of the shadow target shows the depth drawn (0.75)", "BFBFBFFF", px);
    tl_str("test cc_vk passes the fullscreen draw of the shadow target shows the cleared depth beside it", "FFFFFFFF", px2);

    /* A final pass without a fullscreen draw shows its clear colour; cc_vk_pass_end with no pass open does nothing. */
    static const float BLUE[4] = {0, 0, 1, 1};
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_end();
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_pass_begin(CC_PASS_FINAL, BLUE);
    cc_vk_pass_end();
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_str("test cc_vk passes a final pass without a fullscreen draw shows its clear colour", "0000FFFF", px);

    /* A depth-only draw drops the texels the world shader drops (alpha under 0.1). */
    static uint8_t clear_texel[2 * 2 * 4];
    cc_vk_texture(CC_TEX_ENTITIES, 2, 2, clear_texel);
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_SHADOW, BLACK);
    cc_vk_draw(1, CC_PIPE_DEPTH, CC_TEX_ENTITIES, HALF);
    cc_vk_pass_begin(CC_PASS_FINAL, BLACK);
    cc_vk_fullscreen(CC_SOURCE_SHADOW);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_str("test cc_vk passes a depth-only draw writes no depth for a texel with alpha 0", "FFFFFFFF", px);

    /* A draw after cc_vk_clear_depth with the pipeline and the texture of the draw before the clear. */
    quad(1, 0.25f, 1, 0, 0);
    quad(2, 0.75f, 0, 1, 0);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_clear_depth();
    cc_vk_draw(2, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_str("test cc_vk passes a draw after cc_vk_clear_depth with the texture of the draw before it is drawn", "00FF00FF", px);

    /* After the clear a lit vertex still reads the light map and the parameter block (set 1). */
    static uint8_t green_map[16 * 16 * 4];
    for (int i = 0; i < 256; i++) green_map[i * 4 + 1] = green_map[i * 4 + 3] = 255;
    cc_vk_lightmap(green_map);
    params[0] = CC_LIGHT_VANILLA;
    cc_vk_params(params);
    static const float lc[6][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    float lit[6 * 11];
    for (int i = 0; i < 6; i++) {
        float v[11] = {lc[i][0], lc[i][1], 0.75f, 0.5f, 0.5f, 240, 1, -65536, 1, 1, 1};
        memcpy(lit + i * 11, v, sizeof v);
    }
    cc_vk_mesh(2, lit, 6);
    cc_vk_frame_begin(BLACK);
    cc_vk_draw(1, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_clear_depth();
    cc_vk_draw(2, CC_PIPE_OPAQUE, CC_TEX_BLOCKS, IDENTITY);
    cc_vk_submit();
    pixel_at(0.5, 0.5, px);
    cc_vk_present();
    tl_str("test cc_vk passes a lit vertex drawn after cc_vk_clear_depth reads the light map", "00FF00FF", px);

    cc_vk_shutdown();
    cc_win_close();
    return 0;
}
