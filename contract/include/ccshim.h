/* C glue ABI of the shim package (specs/001-cobolcraft-complete/contracts/shim-abi.md §1 to §9).
 * Contract artifact (constitution 3.3): produced from the contract document, never edited by lanes.
 * COBOL mirror: contract/copy/CCSHIM.cpy.
 *
 * Conventions (§1): every function is extern and prefixed cc_; integers are int32_t; buffers are
 * uint8_t * plus an explicit int32_t length or capacity; handles are positive (0 is never a valid
 * handle); 0 is success, positive values are the defined outcomes below, there are no negative return
 * codes; any failure that is not a defined outcome calls cc_fatal. Strings are NUL-terminated UTF-8. */
#ifndef COBOLCRAFT_CCSHIM_H
#define COBOLCRAFT_CCSHIM_H

#include <stdint.h>

/* Defined outcomes (§1, §3 to §7). */
#define CC_AGAIN       1 /* nothing available now / still in progress */
#define CC_ADDR_IN_USE 2 /* cc_net_listen: port taken */
#define CC_UNRESOLVED  3 /* cc_net_connect, cc_tls_connect: host name does not resolve */
#define CC_CLOSED      4 /* refused, reset, closed, failed handshake, end of console input */
#define CC_SMALL       5 /* output capacity too small: caller enlarges and retries */
#define CC_BADDATA     6 /* cc_inflate: corrupt input */
#define CC_NOTFOUND    7 /* cc_fs_list: directory absent */
#define CC_FAILED      8 /* cc_png_write, cc_vk_screenshot_result: the file could not be written */

/* Compression modes (§5). */
#define CC_ZLIB 0 /* zlib wrapper (01 §3, 07 §5.2) */
#define CC_GZIP 1 /* gzip (07 §5.1) */
#define CC_RAW  2 /* raw deflate, zip entries (08 §1.1) */

/* Event kinds of the 24-byte event record (§8). */
#define CC_EV_KEY_DOWN      1 /* a = GLFW key code, b = modifiers, c = repeat flag */
#define CC_EV_KEY_UP        2 /* a = GLFW key code, b = modifiers */
#define CC_EV_TEXT          3 /* a = Unicode code point */
#define CC_EV_BUTTON_DOWN   4 /* a = button, b = modifiers, x, y = cursor position */
#define CC_EV_BUTTON_UP     5 /* a = button, b = modifiers, x, y = cursor position */
#define CC_EV_CURSOR        6 /* x, y = position (free cursor) or accumulated delta (captured) */
#define CC_EV_SCROLL        7 /* x, y = scroll offsets */
#define CC_EV_RESIZE        8 /* a = window width, b = window height */
#define CC_EV_CLOSE_REQUEST 9

/* Mouse buttons of event kinds 4 and 5 (§8). */
#define CC_BUTTON_LEFT   0
#define CC_BUTTON_RIGHT  1
#define CC_BUTTON_MIDDLE 2

/* Event record (§8): 24 bytes, little-endian. */
typedef struct cc_event {
    int32_t kind;
    int32_t a;
    int32_t b;
    int32_t c;
    float x;
    float y;
} cc_event;
_Static_assert(sizeof(cc_event) == 24, "cc_event is the 24-byte event record of shim-abi.md §8");

/* Pipelines (§9). */
#define CC_PIPE_OPAQUE      0 /* depth test and write, no blend */
#define CC_PIPE_TRANSLUCENT 1 /* depth test, no write, alpha blend */
#define CC_PIPE_UI          2 /* no depth, alpha blend */
#define CC_PIPE_TRANSLUCENT_CULL 5 /* as CC_PIPE_TRANSLUCENT with the back faces culled (front face: clockwise in the y-down framebuffer, the winding of the block meshes) */
#define CC_PIPE_CRUMBLING   3 /* depth test (less or equal, biased), no write, rgb = 2 x src x dst, alpha = src, texels under alpha 0.1 discarded */
#define CC_PIPE_GLINT       4 /* depth test (less or equal, biased), no write, additive: rgb = src x src + dst, alpha = dst (54 section 19) */
#define CC_PIPE_OPAQUE_CULL 6 /* as CC_PIPE_OPAQUE with the back faces culled (front face: clockwise in the y-down framebuffer, the winding of the block meshes): the terrain's opaque pass, where two leaf blocks draw the face between them as two coplanar quads facing opposite ways */

/* Texture ids (§9). RGBA8, sampled NEAREST, clamp-to-edge unless cc_vk_texture_wrap set repeat. */
#define CC_TEX_BLOCKS      0 /* block and item atlas */
#define CC_TEX_ENTITIES    1 /* entity atlas */
#define CC_TEX_UI          2 /* font and UI atlas */
#define CC_TEX_ENVIRONMENT 3 /* environment atlas */
#define CC_TEX_PARTICLES   4 /* particle atlas */
#define CC_TEX_GLINT       5 /* the enchantment glint texture (128 x 128, repeat wrap, 54 section 19); drawn with CC_PIPE_GLINT */
#define CC_TEX_GLINT_ARMOR 6 /* the armour glint texture (textures/misc/enchanted_glint_armor.png, repeat wrap) */
#define CC_TEX_SCREEN      7 /* the screen overlay texture (textures/misc/underwater.png, repeat wrap; 57-1 section 1.6a); the last texture id */

/* Texture wrap modes of cc_vk_texture_wrap (§9). */
#define CC_WRAP_CLAMP  0 /* clamp-to-edge (the default) */
#define CC_WRAP_REPEAT 1 /* repeat */

/* Vertex buffer slots of cc_vk_mesh (§9). */
#define CC_MESH_SLOT_MIN 1
#define CC_MESH_SLOT_MAX 65535

/* Vertex (§9): 11 x float32 = 44 bytes. The colour drawn is texel rgb x (r, g, b) x
 * max(brightness, sky x daylight), the alpha texel alpha x alpha. Untinted vertices carry (1, 1, 1),
 * vertices that do not follow the daylight carry sky 0. */
typedef struct cc_vertex {
    float x;
    float y;
    float z;
    float u;
    float v;
    float brightness;
    float alpha;
    float sky;
    float r;
    float g;
    float b;
} cc_vertex;
_Static_assert(sizeof(cc_vertex) == 44, "cc_vertex is the 44-byte vertex of shim-abi.md §9");

/* §2 cc_fatal: writes "FATAL <what>: <detail>" to standard error and exits with status 1. */
_Noreturn void cc_fatal(const char *what);

/* §3 cc_net: TCP sockets (non-blocking, TCP_NODELAY on every connection). */
int32_t cc_net_listen(int32_t port, int32_t *handle_out, int32_t *port_out);
/* cc_net_listen_loopback: as cc_net_listen but binds 127.0.0.1 only (the single-player child process, which no other machine may reach). */
int32_t cc_net_listen_loopback(int32_t port, int32_t *handle_out, int32_t *port_out);
int32_t cc_net_accept(int32_t listener, int32_t *handle_out);
int32_t cc_net_connect(const char *host, int32_t port, int32_t *handle_out);
int32_t cc_net_status(int32_t h);
int32_t cc_net_send(int32_t h, const uint8_t *buf, int32_t len, int32_t *sent_out);
int32_t cc_net_recv(int32_t h, uint8_t *buf, int32_t cap, int32_t *got_out);
void cc_net_close(int32_t h);
int32_t cc_net_poll(int32_t timeout_ms, const int32_t *handles, int32_t count, int32_t include_console,
                    uint8_t *ready_out);
int32_t cc_net_local_addresses(uint8_t *out, int32_t cap);

/* §4 cc_con: console input. */
int32_t cc_con_readline(uint8_t *buf, int32_t cap, int32_t *len_out);

/* §5 cc_zlib: compression (level 6). */
int32_t cc_deflate(int32_t mode, const uint8_t *in, int32_t inlen, uint8_t *out, int32_t cap,
                   int32_t *outlen);
int32_t cc_inflate(int32_t mode, const uint8_t *in, int32_t inlen, uint8_t *out, int32_t cap,
                   int32_t *outlen);

/* §6 cc_tls: TLS 1.2+ client (system trust, honours SSL_CERT_FILE). TLS handles are accepted by
 * cc_net_poll; send, recv and close have the signatures and outcomes of their cc_net counterparts. */
int32_t cc_tls_connect(const char *host, int32_t port, int32_t *handle_out);
int32_t cc_tls_status(int32_t h);
int32_t cc_tls_send(int32_t h, const uint8_t *buf, int32_t len, int32_t *sent_out);
int32_t cc_tls_recv(int32_t h, uint8_t *buf, int32_t cap, int32_t *got_out);
void cc_tls_close(int32_t h);

/* §7 cc_fs: directory enumeration ("<F|D><name>\n" per entry, byte order, no . and ..). */
int32_t cc_fs_list(const char *dir, uint8_t *out, int32_t cap, int32_t *count_out);

/* §8 cc_win: window and input (GLFW). cc_win_poll: cap is the buffer capacity in bytes (§1 buffer
 * convention), count_out the number of 24-byte event records written. */
int32_t cc_win_open(int32_t width, int32_t height, const char *title, int32_t visible);
int32_t cc_win_poll(uint8_t *events, int32_t cap, int32_t *count_out);
void cc_win_size(int32_t *win_w, int32_t *win_h, int32_t *fb_w, int32_t *fb_h);
void cc_win_capture_cursor(int32_t on);
void cc_win_close(void);

/* §9 cc_vk: Vulkan submission. Matrices are column-major. */
int32_t cc_vk_init(void);
int32_t cc_vk_texture(int32_t tex_id, int32_t w, int32_t h, const uint8_t *rgba);
int32_t cc_vk_texture_wrap(int32_t tex_id, int32_t wrap);
int32_t cc_vk_mesh(int32_t slot, const float *verts, int32_t vertex_count);
int32_t cc_vk_frame_begin(const float clear_rgba[4]);
void cc_vk_draw(int32_t slot, int32_t pipeline, int32_t tex_id, const float matrix[16]);
void cc_vk_frame_end(void);
void cc_vk_shutdown(void);

/* §10 cc_f64: IEEE double arithmetic by reference (specs/002-client-polish/contracts/shim-delta.md;
 * function set fixed by 10 §16). COBOL cannot receive a C double return value, so every operand and
 * result is passed by reference and every function returns nothing. Float (binary32) values travel as
 * doubles that are exactly representable in float; the _f32 forms round their result to float.
 * add and mul are fma(a,1,b) and fma(a,b,0) so results are exactly IEEE binary64; the library is built
 * without contraction and without fast-math. int results are int32_t or int64_t by reference. */
void cc_f64_add(const double *a, const double *b, double *r);
void cc_f64_sub(const double *a, const double *b, double *r);
void cc_f64_mul(const double *a, const double *b, double *r);
void cc_f64_div(const double *a, const double *b, double *r);
void cc_f64_floor(const double *a, double *r);
void cc_f64_ceil(const double *a, double *r);
void cc_f64_sqrt(const double *a, double *r);
void cc_f64_from_text(const char *text, double *r);          /* strtod of a decimal text */
void cc_f64_f32_round(const double *a, double *r);           /* nearest binary32, ties to even (10 §16.2) */
void cc_f64_to_i32(const double *a, int32_t *r);             /* d2i: truncate, saturate, NaN gives 0 */
void cc_f64_to_i64(const double *a, int64_t *r);             /* d2l */
void cc_f64_i32_to_f32(const int32_t *a, double *r);         /* i2f */
void cc_f64_round_f32(const double *a, int32_t *r);          /* Math.round(float): exact floor(x + 1/2) */
void cc_f64_round_f64(const double *a, int64_t *r);          /* Math.round(double) */
void cc_f64_fmod(const double *a, const double *b, double *r);
void cc_f64_min_j(const double *a, const double *b, double *r);   /* Math.min: NaN propagates, -0.0 < 0.0 */
void cc_f64_max_j(const double *a, const double *b, double *r);
void cc_f64_clamp_f32(const double *v, const double *lo, const double *hi, double *r);
void cc_f64_clamp_f64(const double *v, const double *lo, const double *hi, double *r);
void cc_f64_signum(const double *a, double *r);
void cc_f64_nextdown(const double *a, double *r);
void cc_f64_next_up(const double *a, double *r);
void cc_f64_abs_f32(const double *a, double *r);             /* sign bit cleared */
void cc_f64_abs_f64(const double *a, double *r);
void cc_f64_log1p(const double *a, double *r);
void cc_f64_to_radians(const double *a, double *r);          /* a * 0.017453292519943295 */
void cc_f64_copysign(const double *a, const double *b, double *r);
void cc_f64_pow(const double *a, const double *b, double *r);
void cc_f64_log(const double *a, double *r);
void cc_f64_sin(const double *a, double *r);
void cc_f64_cos(const double *a, double *r);
void cc_f64_asin(const double *a, double *r);
void cc_f64_acos(const double *a, double *r);
void cc_f64_atan2_lib(const double *y, const double *x, double *r);   /* libm atan2 */
void cc_f64_atan2_mth(const double *y, const double *x, double *r);   /* the table routine of 10 §16.4 */
void cc_f64_sin_tab(const double *a, double *r);             /* the 65536-entry table sine of 10 §16.3 */
void cc_f64_cos_tab(const double *a, double *r);
void cc_f64_f64_bits(const double *a, int64_t *r);           /* raw bits */
void cc_f64_f64_from_bits(const int64_t *a, double *r);
void cc_f64_fast_inv_sqrt(const double *a, double *r);       /* 10 §16.4 */
void cc_f64_inv_sqrt(const double *a, double *r);            /* 1/sqrt(a), 10 §16.2 (inferred replacement of org.joml.Math.invsqrt) */
void cc_f64_lerp_f32(const double *t, const double *a, const double *b, double *r);
void cc_f64_lerp_f64(const double *t, const double *a, const double *b, double *r);

/* §11 texture upload with mip levels and sub-rectangle update (US3/US5): cc_vk_texture is
 * cc_vk_texture_ex with mip_levels 1; cc_vk_texture_update replaces one rectangle of the base level and
 * regenerates the mip levels it touches. Both return 0 or call cc_fatal. */
int32_t cc_vk_texture_ex(int32_t tex_id, int32_t w, int32_t h, const uint8_t *rgba, int32_t mip_levels);
int32_t cc_vk_texture_update(int32_t tex_id, int32_t x, int32_t y, int32_t w, int32_t h, const uint8_t *rgba);
/* Between cc_vk_texture_update_begin and cc_vk_texture_update_end the updates are recorded and submitted together, not waited for
 * (each alone waits for the GPU to be idle, which costs a frame's work for every animated sprite; the queue runs the copies before the
 * next frame); the pixels read back the same after the end. The end with no begin, or with no update between, does nothing. */
void cc_vk_texture_update_begin(void);
void cc_vk_texture_update_end(void);

/* §9 addition: the daylight factor (0 to 1, default 1) that scales every vertex's sky term in the draws that
 * follow; read through a pointer (a COBOL FLOAT-SHORT is passed BY REFERENCE). */
void cc_vk_daylight(const float *daylight);

/* §9 addition: the fog of the draws that follow (12 section 3.3), read through a pointer to 13 floats: the fog colour r, g, b, its strength a
 * (0 to 1: 0 is no fog, the default and the state after cc_vk_init), the start and end distance in blocks and the two focal terms p00 and p11
 * of the projection (the matrix entries that scale x and y: the shader recovers the camera-relative position from the clip coordinates).
 * A fragment's colour becomes lerp(colour, rgb, value x a) with value 0 up to start, 1 from end and (d - start) / (end - start) between, d the
 * distance from the camera (spherical); the last five floats are the world up direction in view space (x, y, z) and the render-distance
 * start and end: the fog value is the larger of the spherical value and the cylindrical one (distance max(horizontal, |vertical|), 12 section 3.3)
 * between those (default start 1e9: none). Applies to the world and entity pipelines (not the UI). */
void cc_vk_fog(const float *fog);

/* §9 addition: the texture coordinate offset of the CC_PIPE_GLINT draws that follow, read through a pointer to 2 floats (u, v; default 0, 0). The
 * vertex shader adds it to every vertex's texture coordinate (the scrolling translation of the glint texture matrix, 54 section 19.4; the scale
 * and rotation are in the vertex coordinates). The draws of the other pipelines are not shifted. */
void cc_vk_glint_offset(const float *uv);

/* §9 addition: clears the depth attachment between the world pass and the hand pass (US20). */
void cc_vk_clear_depth(void);

/* §9 addition (CC-0066, the shared light pipeline). A vertex whose `sky` float is negative is a lit vertex: its `brightness` float holds
 * block light + 256 x sky light (each 0 to 240: the level times 16, the smooth units of 12 section 1.4) and its `sky` float
 * -(1 + shade + 256 x occlusion), the face shade and the occlusion value each 0 to 255 (255 = 1.0). The world shaders compute the colour of
 * a lit vertex by the lighting mode, the first float of the parameter block: CC_LIGHT_BETA draws max(max(shade x block / 240, 0.1),
 * shade x sky / 240 x daylight); CC_LIGHT_VANILLA and CC_LIGHT_VIBRANT draw shade x occlusion x the light map sampled linearly at
 * clamp((block, sky) / 256 + 0.5 / 16, 0.5 / 16, 15.5 / 16) (12 section 1.8). Other vertices are drawn as before in every mode.
 * cc_vk_lightmap gives the 16 x 16 RGBA light map (texel (x, y) is block level x, sky level y; row 0 first; white until one is given)
 * and returns 0. cc_vk_params gives the CC_VK_PARAMS floats of the parameter block (a uniform buffer of the world shaders; all 0 after
 * cc_vk_init; floats 2 to 63 are not read yet). The light map and the parameters a frame draws with are those at its cc_vk_frame_begin. */
#define CC_VK_PARAMS     64
#define CC_LIGHT_BETA    0
#define CC_LIGHT_VANILLA 1
#define CC_LIGHT_VIBRANT 2
int32_t cc_vk_lightmap(const uint8_t *rgba);
void cc_vk_params(const float *values);

/* §9 addition (CC-0070, the renderer with several passes). A frame has up to three passes, begun in this order, each at most once:
 * CC_PASS_SHADOW draws depth only into a square target of CC_VK_SHADOW_SIZE pixels a side (pipeline CC_PIPE_DEPTH only), CC_PASS_MAIN
 * draws into an offscreen colour and depth target of the window's extent (the pipelines 0 to 6), CC_PASS_FINAL draws into the window
 * (cc_vk_fullscreen, CC_PIPE_UI and, since CC-0071, CC_PIPE_GLINT; no depth). Every frame in flight has its own three targets. cc_vk_pass_begin ends the pass that
 * is open and begins `pass`, clearing its colour to clear_rgba and its depth to 1; a pass out of order or begun twice is fatal. The
 * final pass begun before the main pass runs an empty main pass first. cc_vk_pass_end ends the open pass (nothing when none is open).
 * A draw or cc_vk_clear_depth while no pass has been begun, or after only the shadow pass, begins the main pass with the clear colour of
 * cc_vk_frame_begin; cc_vk_frame_end ends the open pass and, when the final pass was not begun, runs it with
 * cc_vk_fullscreen(CC_SOURCE_COLOUR): a frame that names no pass is drawn into the main target and copied to the window.
 * cc_vk_fullscreen(source) draws one target of the frame over the whole final pass: CC_SOURCE_COLOUR copies the main colour target
 * texel for texel, CC_SOURCE_DEPTH and CC_SOURCE_SHADOW show the main depth target and the shadow target as a grey (alpha 1).
 * CC_PIPE_DEPTH: depth test (less or equal) and write, no colour, no culling; texels whose alpha times the vertex alpha is under 0.1 are
 * dropped. The world shaders get the frame's shadow target as a sampler (set 1 binding 2) beside the light map and the parameter block.
 * Float 1 of the parameter block is the diagnostic view of the world shader: CC_VIEW_NONE; CC_VIEW_NORMAL draws the face normal in view
 * space (x right, y down, z into the picture; the unit normal towards the viewer, from the screen-space derivatives of the view position
 * recovered with the p00 and p11 of cc_vk_fog) as rgb = normal / 2 + 0.5; CC_VIEW_SHADOW draws the shadow target's depth at the vertex's
 * texture coordinate as a grey. */
#define CC_PIPE_DEPTH     7
#define CC_PASS_SHADOW    0
#define CC_PASS_MAIN      1
#define CC_PASS_HDR       2
#define CC_PASS_FINAL     3
#define CC_SOURCE_COLOUR  0
#define CC_SOURCE_DEPTH   1
#define CC_SOURCE_SHADOW  2
#define CC_SOURCE_HDR     3
#define CC_VIEW_NONE      0
#define CC_VIEW_NORMAL    1
#define CC_VIEW_SHADOW    2
#define CC_VK_SHADOW_SIZE 2048
void cc_vk_pass_begin(int32_t pass, const float clear_rgba[4]);
void cc_vk_pass_end(void);
void cc_vk_fullscreen(int32_t source);

/* §9 addition (CC-0071, the HDR pass, the bloom chain and the UI in the final pass). CC_PASS_HDR is the main pass on a float colour
 * target (R16G16B16A16_SFLOAT, window extent; the same depth target and the same pipelines 0 to 6 as CC_PASS_MAIN, with the fragment
 * shader world_hdr.frag in place of world.frag: the vibrant shading is in the HDR pass only, and the main pass's shader is the one
 * from before CC-0071): colours are stored
 * as the shaders compute them, values above 1 included. A frame has the main pass or the HDR pass: beginning one after the other is
 * fatal. Every frame in flight has its own HDR target and CC_VK_BLOOM_LEVELS bloom targets (float, each half the extent of the one
 * before, the first half the window's), and the target of cc_vk_volume. These float targets exist only while they are switched on:
 * cc_vk_hdr_targets(on), called between frames (before cc_vk_frame_begin), makes them (on above 0) or frees them (on 0) when that is a
 * change (a negative on changes nothing), after waiting for the device to be idle, and returns their bytes (8 a texel, every frame in flight; 0 while off). After
 * cc_vk_init they are off. cc_vk_pass_begin(CC_PASS_HDR) without them is fatal ("cc_vk_pass_begin: the HDR pass without its float
 * targets (cc_vk_hdr_targets)"). A resize makes them again only while they are on. cc_vk_init is fatal when the device cannot draw into, blend into and sample that format linearly.
 * cc_vk_bloom, after the frame's HDR pass (it ends it) and at most once, runs the bloom chain: target 1 = the HDR colour averaged over
 * 4 x 4 texels, each channel reduced by the threshold (min(max(c - threshold, 0), 16)); targets 2 to CC_VK_BLOOM_LEVELS = the target
 * before averaged the same way; then from the smallest upwards each target has the next smaller one added to it, filtered over four
 * linear taps one texel of the smaller target apart. Anywhere else cc_vk_bloom is fatal; a draw after it and before the final pass is
 * fatal like any draw after the main pass ended.
 * cc_vk_fullscreen(CC_SOURCE_HDR) in the final pass writes the tone-mapped picture: c = (hdr + strength x bloom target 1, sampled
 * linearly) x exposure, m its largest channel, colour = c x curve(m) / m (the hue is kept) with curve(x) = x up to the knee k and
 * k + (1 - k) x (1 - exp(-(x - k) / (1 - k))) above it, alpha 1; the bloom term is left out in a frame without cc_vk_bloom. The values
 * come from the parameter block of the frame: float 44 exposure, 45 knee, 46 threshold, 47 strength, 51 saturation (added to 1). cc_vk_frame_end of a frame whose
 * last pass is the HDR pass runs the final pass with cc_vk_fullscreen(CC_SOURCE_HDR).
 * The final pass also has CC_PIPE_GLINT (no depth target: every fragment passes), so a UI with glint draws can be drawn there, over
 * the tone-mapped picture and untouched by it. */
#define CC_VK_BLOOM_LEVELS 4
int32_t cc_vk_hdr_targets(int32_t on);
void cc_vk_bloom(void);
/* §9 addition (CC-0071, the light in the air). cc_vk_volume, inside the frame's HDR pass and at most once (anywhere else fatal): ends
 * the pass, draws the light the air scatters and its haze from the frame's depth target and shadow target into a float target of half
 * the window's extent (parameter floats 43 and 52 to 63, 0 the first; fullscreen.frag kind 6), takes the HDR pass up again with its colour kept
 * and its depth cleared, and writes target x alpha + rgb of the half-size picture (four linear taps) into the HDR target. The draws
 * that follow in the pass (the hand) are drawn over it. */
void cc_vk_volume(void);
/* §9 addition (CC-0071, the water reflections). cc_vk_scene, inside the frame's HDR pass and at most once (anywhere else fatal): ends
 * the pass, copies the HDR colour and the view depth of the picture drawn so far into the slot's scene target (set 1 binding 5) and
 * takes the HDR pass up again with its colour and depth kept. The world shader of the HDR pass reads the copy on marked faces (a vertex
 * with the alpha multiplier 255 / 256 exactly is a marked vertex and is drawn with the alpha multiplier 1). */
void cc_vk_scene(void);
/* §9 addition (CC-0071, the planar water mirror). cc_vk_mirror, before the frame's main or HDR pass, at most once and only with the
 * float targets (anywhere else fatal): ends the open pass and begins the mirror pass into the slot's mirror target (float colour
 * cleared to clear_rgba and its own depth, the window's extent halved; set 1 binding 6). The pass has the pipelines CC_PIPE_OPAQUE,
 * CC_PIPE_TRANSLUCENT, CC_PIPE_UI, CC_PIPE_TRANSLUCENT_CULL and CC_PIPE_OPAQUE_CULL; their vertex shaders draw every vertex mirrored at
 * the level plane that lies parameter float 35 (0 the first; negative: under the eye) along the world's up direction from the eye, and
 * upside down in the target (the winding stays); the UI pipeline mirrors directions only (the sky's bodies). The world shader drops
 * what lies under the plane. In the HDR pass a marked level face within 0.02 of that plane takes its mirrored colour from the target at
 * its own place in the window (upside down) while float 35 is negative. */
void cc_vk_mirror(const float clear_rgba[4]);
/* CC-0071: inside the frame's shadow pass, at most once: the draws that follow go to the slot's second shadow target (the vibrant
 * mode's shadows beyond the first map; world_hdr.frag reads it through set 1 binding 4). Anywhere else fatal. */
void cc_vk_shadow_cascade(void);

/* §9 addition (diagnostics): with CC_GPU_STATS=1 in the environment of cc_vk_init, the program tells the shim which part of its frame it
 * enters, and the shim's once-a-second statistics line is followed by one line with the milliseconds per frame (and entries per frame) spent in
 * each phase. cc_stat_phase(p) ends the phase that was running (charging it the time since its own call) and starts phase p (CC_PHASE_*);
 * 0 ends it without starting another (cc_vk_frame_begin does that). Without CC_GPU_STATS it returns at once. */
#define CC_PHASE_INPUT       1 /* events, screens, camera, physics input */
#define CC_PHASE_PUMP        2 /* the hosted world's pump outside the core tick (guests, console, status) */
#define CC_PHASE_CORE_TICK   3 /* one core tick (entries per frame = ticks run) */
#define CC_PHASE_CLIENT_TICK 4 /* sprint, sneak and the 50 ms client tick */
#define CC_PHASE_CONTROLS    5 /* target ray, block controls, hand, hotbar */
#define CC_PHASE_NET         6 /* connections and pack downloads */
#define CC_PHASE_WORLD       7 /* sky, environment, animation, section meshing */
#define CC_PHASE_UI          8 /* screen model and UI quads (the HUD) */
#define CC_PHASE_RENDER_LIST 9 /* the render list (entities, particles, weather, clouds) */
#define CC_PHASE_SUBMIT     10 /* uploads of atlases and meshes, before cc_vk_frame_begin */
void cc_stat_phase(int32_t phase);

/* §12 cc_open_path: starts opener with path as its only argument (posix_spawn) and returns 0 at once, or
 * CC_NOTFOUND when the opener cannot be started. Does not wait (US4). */
int32_t cc_open_path(const char *opener, const char *path);

/* §14 screenshot: cc_png_write writes an 8-bit RGBA image (w * h * 4 bytes, row 0 at the top) as a PNG file (filter 0, one
 * IDAT, zlib level 6) and returns 0 or CC_FAILED. cc_vk_screenshot(path) asks for the frame that the
 * next cc_vk_frame_end presents to be saved as a PNG at path (exactly the pixels presented, in RGBA order whatever the swapchain
 * format) and returns 0, or CC_AGAIN when an earlier request has not been served yet. cc_vk_screenshot_result returns CC_AGAIN
 * while the request waits for its frame, then 0 (file written) or CC_FAILED (not written, or the swapchain image could not be
 * read), and 0 when there never was a request. */
int32_t cc_png_write(const char *path, int32_t w, int32_t h, const uint8_t *rgba);
int32_t cc_vk_screenshot(const char *path);
int32_t cc_vk_screenshot_result(void);

/* §13 cc_u64: unsigned 64-bit wrap-around arithmetic by reference (GnuCOBOL has none; BINARY-DOUBLE UNSIGNED items).
 * r = a + b, a * b modulo 2^64, a << n, a >> n (logical), rotate left by n (n is int32_t, 1 to 63; shl and shr give 0 for
 * 64 or more). The result may alias an operand. */
void cc_u64_add(const uint64_t *a, const uint64_t *b, uint64_t *r);
void cc_u64_mul(const uint64_t *a, const uint64_t *b, uint64_t *r);
void cc_u64_shl(const uint64_t *a, const int32_t *n, uint64_t *r);
void cc_u64_shr(const uint64_t *a, const int32_t *n, uint64_t *r);
void cc_u64_rotl(const uint64_t *a, const int32_t *n, uint64_t *r);

/* §15 cc_wk: worker processes (core generation worker). cc_wk_spawn forks the caller: the parent gets a slot id (1 to 8, or -1
 * when none is free or fork fails), the child gets 0 and talks to the parent only through cc_wk_child_read / cc_wk_child_write
 * and ends with cc_wk_child_exit (_exit). cc_wk_send writes n bytes to the worker (n, or -1); cc_wk_recv reads without blocking
 * (bytes read, 0 when nothing is there yet, -1 at end of file or for an unknown slot); cc_wk_stop frees the slot and reaps the
 * process (force 1 kills it first, 0 waits for it to end after end of input; -1 for an unknown slot). cc_wk_child_read reads
 * exactly n bytes (n, 0 at end of input, -1 on error); cc_wk_child_write writes all n (n, or -1). */
int32_t cc_wk_spawn(void);
int32_t cc_wk_send(int32_t slot, const uint8_t *buf, int32_t n);
int32_t cc_wk_recv(int32_t slot, uint8_t *buf, int32_t n);
int32_t cc_wk_stop(int32_t slot, int32_t force);
int32_t cc_wk_child_read(uint8_t *buf, int32_t n);
int32_t cc_wk_child_write(const uint8_t *buf, int32_t n);
void cc_wk_child_exit(void);
/* cc_wk_cpus: the number of processors online (at least 1), for sizing the worker pool. */
int32_t cc_wk_cpus(void);
/* §15 child programs. cc_wk_proc_spawn starts exe (a path) with the space-separated arguments `args` (a z-string, at most 16 words),
 * a pipe on its standard input and one on its standard output (nothing else of the caller's descriptors is inherited, standard
 * error is), and returns 0 with a slot (1 to 4), or CC_NOTFOUND (no slot, no pipe, or the program cannot be started).
 * cc_wk_proc_write writes all n bytes to its input (n, or -1); cc_wk_proc_read reads its output without blocking (0 with
 * got_out > 0, CC_AGAIN when nothing is there, CC_CLOSED at end of output or for an unknown slot); cc_wk_proc_close_input ends its
 * input; cc_wk_proc_wait waits up to timeout_ms for it to end (0 with its exit status, a signal as 128 + signal, CC_AGAIN while it
 * runs, -1 for an unknown slot); cc_wk_proc_stop kills it when it still runs, reaps it, closes its pipes and frees the slot (-1 for
 * an unknown slot). cc_wk_self_dir writes the directory of the running executable (no trailing slash) and returns its length, or -1. */
int32_t cc_wk_proc_spawn(const char *exe, const char *args, int32_t *slot_out);
int32_t cc_wk_proc_write(int32_t slot, const uint8_t *buf, int32_t n);
int32_t cc_wk_proc_read(int32_t slot, uint8_t *buf, int32_t cap, int32_t *got_out);
void cc_wk_proc_close_input(int32_t slot);
int32_t cc_wk_proc_wait(int32_t slot, int32_t timeout_ms, int32_t *status_out);
int32_t cc_wk_proc_stop(int32_t slot);
int32_t cc_wk_self_dir(uint8_t *buf, int32_t cap);

#endif
