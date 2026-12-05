# Contract: C glue ABI (`shim` ↔ `proto`, `core`, `server`, `client`)

**Status**: frozen at plan time (constitution 3.3). Changing a signature or a semantic below is a plan-level
decision. **Materialized** in the Foundational phase as `contract/include/ccshim.h` (C prototypes and
constants) and `contract/copy/CCSHIM.cpy` (COBOL constants and record layouts). Both are produced from this
document and are the only artifacts lanes compile against.

**Scope** (constitution Principle I, v1.2.0; research R5): COBOL calls C libraries directly wherever the
call can be expressed cleanly. The `shim` package holds only glue for calls that cannot, and contains no game
or protocol logic. Each module and its reason:

| Module | Wraps | Why COBOL cannot call it cleanly |
|---|---|---|
| `cc_fatal` | `fputs`/`exit` from glue code | Glue modules need a fatal path in C; also callable from COBOL so every program has one fatal-exit format. |
| `cc_net` | BSD sockets, `getaddrinfo`, `fcntl`, `poll`, `errno`, `getifaddrs` | `struct sockaddr*`/`addrinfo`/`ifaddrs`/`pollfd` platform layouts, variadic `fcntl`, `errno` is a macro. |
| `cc_con` | `read` on standard input after `poll` | Non-blocking readiness needs `pollfd`; line assembly across partial reads stays byte-level (no logic). |
| `cc_zlib` | `deflateInit2`/`inflateInit2`/`deflate`/`inflate` | `z_stream` struct layout; `*Init2` are macros over versioned functions. |
| `cc_tls` | OpenSSL `SSL_*` | `SSL_set_tlsext_host_name` and friends are macros over `SSL_ctrl`; non-blocking handshake needs `errno`/`SSL_get_error` mapping. |
| `cc_fs` | `opendir`/`readdir`/`closedir` | `struct dirent` platform layout (GnuCOBOL 3.2 has no `C$LIST-DIRECTORY`, `spike_fileio.out.txt`). |
| `cc_win` | GLFW | Keyboard, character (layout-aware Unicode text, so non-US layouts work), mouse button, cursor and scroll input arrive only through C callbacks; `glfwInitVulkanLoader` takes a function pointer. |
| `cc_vk` | Vulkan | Every call takes nested platform structs (`Vk*CreateInfo`); the module only submits COBOL-built geometry. |

Called **directly from COBOL** (no glue): OpenSSL `EVP_sha1`, `EVP_md5`, `EVP_Digest` (one-shot digest:
`CALL STATIC "EVP_Digest" USING BY REFERENCE data BY VALUE length(BINARY-DOUBLE UNSIGNED) BY REFERENCE
digest BY REFERENCE digest-length BY VALUE algorithm-pointer BY VALUE NULL`; proved by
`spikes/spike_direct_openssl.out.txt`), GnuCOBOL `CBL_*` file routines, and `DISPLAY` for console output.
A new direct call needs no contract change; a new glue function does.

## 1. Conventions

- C11, all functions `extern`, prefixed `cc_`. Integer parameters are `int32_t` or `int64_t`; buffers are
  `uint8_t *` plus an explicit `int32_t` length or capacity. No function retains a caller's pointer after it
  returns, except where "retains" is stated.
- COBOL calls them as `CALL STATIC "cc_..." USING BY VALUE <BINARY-LONG|BINARY-DOUBLE|POINTER> ...
  BY REFERENCE <buffer> RETURNING <BINARY-LONG>` (research R2).
- Handles are positive `int32_t`. 0 is never a valid handle.
- Return codes: `0` success; positive values are defined outcomes listed per function (for example
  `CC_AGAIN = 1` "nothing available now"); there are no negative return codes.
- **Fatal errors** (FR-012, research R14): any failure not listed as a defined outcome calls
  `cc_fatal(const char *what)`, which writes `FATAL <what>: <detail>` to standard error and exits with status 1.
  `cc_fatal` is also callable from COBOL (`CALL STATIC "cc_fatal" USING BY REFERENCE <z-string>`), and is the
  single fatal-exit path of every program.
- Strings crossing the boundary are NUL-terminated byte strings (`z-string`), UTF-8.

## 2. `cc_fatal` — fatal exit

| Function | Behaviour |
|---|---|
| `void cc_fatal(const char *what)` | See §1. Does not return. |

Console output (server console lines US13-3, US15; logged failures FR-012) is COBOL `DISPLAY`, not glue.

## 3. `cc_net` — TCP sockets (non-blocking)

| Function | Behaviour |
|---|---|
| `int32_t cc_net_listen(int32_t port, int32_t *handle_out, int32_t *port_out)` | Binds `0.0.0.0:port` (port 0 = system-chosen, used by US17), listens. `port_out` = actual port. Returns 0, or `CC_ADDR_IN_USE = 2`. |
| `int32_t cc_net_listen_loopback(int32_t port, int32_t *handle_out, int32_t *port_out)` | As `cc_net_listen`, bound to `127.0.0.1` only (the single-player child process, docs/design/singleplayer-process.md: no other machine may reach it). |
| `int32_t cc_net_accept(int32_t listener, int32_t *handle_out)` | 0 with a new non-blocking connection handle, or `CC_AGAIN = 1`. |
| `int32_t cc_net_connect(const char *host, int32_t port, int32_t *handle_out)` | Resolves `host` (blocking DNS), starts a non-blocking connect. 0 = started; `CC_UNRESOLVED = 3`. Completion is observed through `cc_net_poll` (writable) then `cc_net_status`. |
| `int32_t cc_net_status(int32_t h)` | 0 connected, `CC_AGAIN = 1` still connecting, `CC_CLOSED = 4` refused/reset/closed. |
| `int32_t cc_net_send(int32_t h, const uint8_t *buf, int32_t len, int32_t *sent_out)` | Sends up to `len` bytes; `sent_out` may be less than `len`. 0, or `CC_CLOSED = 4`. |
| `int32_t cc_net_recv(int32_t h, uint8_t *buf, int32_t cap, int32_t *got_out)` | 0 with `got_out > 0`, `CC_AGAIN = 1` (no data), `CC_CLOSED = 4` (peer closed or reset). |
| `void cc_net_close(int32_t h)` | Closes a connection or listener. |
| `int32_t cc_net_poll(int32_t timeout_ms, const int32_t *handles, int32_t count, int32_t include_console, uint8_t *ready_out)` | Waits up to `timeout_ms` for any listed handle (and, if `include_console`, standard input) to become readable or, for connecting handles, writable. `ready_out[i]` = 1 for ready handles; `ready_out[count]` = 1 if the console has input. Returns 0. |
| `int32_t cc_net_local_addresses(uint8_t *out, int32_t cap)` | Writes the non-loopback IPv4 addresses as dotted strings, each ending in `\n` (US17-1). Only whole entries are written; one that does not fit in `cap` is left out. Returns the number of entries written (never `CC_SMALL`). |

TCP_NODELAY is set on every connection.

## 4. `cc_con` — console input

| Function | Behaviour |
|---|---|
| `int32_t cc_con_readline(uint8_t *buf, int32_t cap, int32_t *len_out)` | Non-blocking: 0 with one complete line (without newline), `CC_AGAIN = 1`, or `CC_CLOSED = 4` at end of input. A line longer than `cap` is cut to `cap` bytes and the rest of it is dropped. An unterminated last line is returned at end of input; every later call returns `CC_CLOSED`. |

## 5. `cc_zlib` — compression

`mode`: `CC_ZLIB = 0` (zlib wrapper: 01 §3, 07 §5.2), `CC_GZIP = 1` (07 §5.1), `CC_RAW = 2` (zip entries,
08 §1.1).

| Function | Behaviour |
|---|---|
| `int32_t cc_deflate(int32_t mode, const uint8_t *in, int32_t inlen, uint8_t *out, int32_t cap, int32_t *outlen)` | Level 6. 0, or `CC_SMALL = 5` if `cap` is too small (caller enlarges and retries). |
| `int32_t cc_inflate(int32_t mode, const uint8_t *in, int32_t inlen, uint8_t *out, int32_t cap, int32_t *outlen)` | 0, `CC_SMALL = 5`, or `CC_BADDATA = 6` (corrupt input: a defined outcome because 01 §3.3, 08 §2.3 and §9 define what the caller does). |

## 6. `cc_tls` — TLS

| Function | Behaviour |
|---|---|
| `int32_t cc_tls_connect(const char *host, int32_t port, int32_t *handle_out)` | Non-blocking TCP connect plus TLS 1.2+ client handshake with system trust and host-name verification (OpenSSL default verify paths; honours the standard `SSL_CERT_FILE`). 0 = started, `CC_UNRESOLVED = 3`. |
| `int32_t cc_tls_status(int32_t h)` | 0 ready, `CC_AGAIN = 1` handshaking, `CC_CLOSED = 4` failed (connect, handshake or verification). |
| `int32_t cc_tls_send(...)`, `cc_tls_recv(...)`, `void cc_tls_close(int32_t h)` | Same signatures and outcomes as `cc_net_send/recv/close`. TLS handles are accepted by `cc_net_poll`. |

## 7. `cc_fs` — directory enumeration

| Function | Behaviour |
|---|---|
| `int32_t cc_fs_list(const char *dir, uint8_t *out, int32_t cap, int32_t *count_out)` | Writes each entry as `<type><name>\n`, type `F` file or `D` directory, excluding `.` and `..`, sorted by byte order. 0, `CC_SMALL = 5`, or `CC_NOTFOUND = 7` (any directory that cannot be opened: absent, not a directory, or unreadable). Types follow symbolic links. On `CC_SMALL` nothing is written and the count is 0; the caller enlarges `out` and calls again. |

Everything else on files (create, read, write, delete, rename, make directory) is COBOL `CBL_*` routines
(research R2).

## 8. `cc_win` — window and input

| Function | Behaviour |
|---|---|
| `int32_t cc_win_open(int32_t width, int32_t height, const char *title, int32_t visible)` | Calls `glfwInitVulkanLoader(vkGetInstanceProcAddr)` then `glfwInit`, creates the window (no client API). `visible` = 0 only in shim tests. 0. |
| `int32_t cc_win_poll(uint8_t *events, int32_t cap, int32_t *count_out)` | Pumps the OS event queue and copies queued events as fixed 24-byte records (layout below). |
| `void cc_win_size(int32_t *win_w, int32_t *win_h, int32_t *fb_w, int32_t *fb_h)` | Window size (input coordinates) and framebuffer size (pixels). They differ on Retina displays (research R3). |
| `void cc_win_capture_cursor(int32_t on)` | Hides and locks the cursor for mouse-look (1) or releases it (0). |
| `void cc_win_close(void)` | Destroys the window and terminates GLFW. |

Event record (24 bytes, little-endian): `int32 kind`, `int32 a`, `int32 b`, `int32 c`, `float32 x`,
`float32 y`.

| kind | Meaning | a | b | c | x, y |
|---|---|---|---|---|---|
| 1 | key down | key code (GLFW key code) | modifiers | repeat flag | — |
| 2 | key up | key code | modifiers | 0 | — |
| 3 | text character | Unicode code point after the OS keyboard layout and input method (any layout) | 0 | 0 | — |
| 4 | mouse button down | button (0 left, 1 right, 2 middle) | modifiers | 0 | cursor position |
| 5 | mouse button up | button | modifiers | 0 | cursor position |
| 6 | cursor moved | 0 | 0 | 0 | position (free cursor) or accumulated delta (captured) |
| 7 | scroll | 0 | 0 | 0 | x offset, y offset |
| 8 | window resized | window w | window h | 0 | — |
| 9 | close requested | 0 | 0 | 0 | — |

Key codes are GLFW's numeric values, re-declared as named constants in `CCSHIM.cpy`; COBOL never includes
GLFW headers.

## 9. `cc_vk` — Vulkan submission

Pipelines: `CC_PIPE_OPAQUE = 0` (depth test+write, no blend), `CC_PIPE_TRANSLUCENT = 1` (depth test, no
write, alpha blend), `CC_PIPE_UI = 2` (no depth, alpha blend), `CC_PIPE_CRUMBLING = 3` (the crack overlay of 12 section 4.3: depth test less-or-equal with a bias toward the camera, no depth write; colour = 2 x source x destination (blend factors DST_COLOR and SRC_COLOR), alpha = source alpha; a fragment whose texel alpha times vertex alpha is under 0.1 is discarded), `CC_PIPE_GLINT = 4` (the enchantment glint of 54 section 19.3: depth test less-or-equal with the same bias, no depth write; additive, colour = source x source + destination (factors SRC_COLOR and ONE), alpha unchanged; the world fragment shader), `CC_PIPE_TRANSLUCENT_CULL = 5` (as `CC_PIPE_TRANSLUCENT` with the back faces culled: the front face is clockwise in the y-down framebuffer, the winding of the quads the translucent section meshes emit), `CC_PIPE_OPAQUE_CULL = 6` (as `CC_PIPE_OPAQUE`, depth test less-or-equal and write, no blend, with the back faces culled, front face clockwise as for `CC_PIPE_TRANSLUCENT_CULL`: the terrain's opaque pass, where the face between two leaf blocks is two coplanar quads that face opposite ways and only the one seen from outside may be rasterised; CC-0013). Vertex: 11 x `float32` = 44 bytes
(x, y, z, u, v, brightness, alpha, sky, r, g, b), field offsets 0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40. The drawn colour is
`texel.rgb x (r, g, b) x max(brightness, sky x daylight)` and the drawn alpha `texel.a x alpha` (the UI pipeline ignores brightness,
sky and daylight: colour `texel.rgb x (r, g, b)`). An untinted vertex carries `r = g = b = 1`; a vertex that does not follow the
daylight carries `sky = 0`. A mesh baked once (a terrain section) puts the light the daylight does not scale in `brightness` and the
sky-light term in `sky`, so a change of daylight needs no new mesh (research R4). Textures are RGBA8, sampled NEAREST, clamp-to-edge
unless `cc_vk_texture_wrap` sets repeat for the texture id (`CC_WRAP_CLAMP = 0`, `CC_WRAP_REPEAT = 1`).

| Function | Behaviour |
|---|---|
| `int32_t cc_vk_init(void)` | Instance (portability enumeration), surface on the `cc_win` window, device (swapchain + portability subset), swapchain, depth buffer, pipelines from the build's SPIR-V. 0. |
| `int32_t cc_vk_texture(int32_t tex_id, int32_t w, int32_t h, const uint8_t *rgba)` | Creates or replaces texture `tex_id` (0 = block/item atlas, 1 = entity atlas, 2 = font and UI atlas, 3 = environment atlas, 4 = particle atlas, 5 = item glint, 6 = armour glint, 7 = `CC_TEX_SCREEN`, the screen overlay texture of the water overlay, the last id). 0. |
| `int32_t cc_vk_texture_wrap(int32_t tex_id, int32_t wrap)` | Sets the wrap mode (`CC_WRAP_CLAMP` or `CC_WRAP_REPEAT`, both axes) used by the next `cc_vk_texture` of `tex_id`; a texture already uploaded keeps its mode until replaced. Default clamp-to-edge, and `cc_vk_shutdown` resets every id to it. 0; an invalid id or mode is fatal. |
| `int32_t cc_vk_mesh(int32_t slot, const float *verts, int32_t vertex_count)` | Creates, replaces or (with `vertex_count` = 0) frees vertex buffer `slot` (1 to 65535). 0. |
| `int32_t cc_vk_frame_begin(const float clear_rgba[4])` | Acquires the next image (recreating the swapchain after a resize) and begins recording. 0, or `CC_AGAIN = 1` when the window is minimised (frame skipped). |
| `void cc_vk_daylight(const float *daylight)` | Sets the daylight factor (0 to 1; 1 until set, and again after `cc_vk_init`) that the draws recorded afterwards use (push constant, with the matrix, read by the vertex shader). |
| `void cc_vk_fog(const float *fog)` | Sets the fog of the draws recorded afterwards (12 §3.3; 8 floats: colour r, g, b, strength a, start, end, p00, p11). A fragment's colour becomes `lerp(colour, rgb, value x a)`, `value` 0 up to `start`, 1 from `end`, `(d - start) / (end - start)` between, `d` the spherical distance from the camera, recovered by the vertex shader from the clip coordinates with the projection's focal terms `p00` and `p11` (the matrix entries scaling x and y). Strength 0 is no fog (the default, and again after `cc_vk_init`). World and entity pipelines only. The push constant block holds the matrix, the daylight factor and these 8 floats (112 bytes, both stages). |
| `void cc_vk_glint_offset(const float *uv)` | Sets the texture coordinate offset (2 floats u, v; default 0, 0, and again after `cc_vk_init`) that the world vertex shader adds to every vertex's texture coordinate of the `CC_PIPE_GLINT` draws recorded afterwards (the scrolling translation of the glint texture matrix, 54 section 19.4; scale and rotation are baked into the vertex coordinates). The draws of the other pipelines get offset 0. Texture ids `CC_TEX_GLINT = 5` (items, entity models) and `CC_TEX_GLINT_ARMOR = 6` (armour) are the 128 x 128 glint textures (upload with `cc_vk_texture_wrap(5, CC_WRAP_REPEAT)` first; with mip levels the sampler is linear: the `blur` flag). The push constant block is now 32 floats (matrix, daylight, 13 fog floats, the 2 offset floats: 128 bytes, both stages). |
| `int32_t cc_vk_lightmap(const uint8_t *rgba)` | CC-0066. Gives the 16 x 16 RGBA light map of the world shaders (texel (x, y): block level x, sky level y, row 0 first; 12 section 1.8), sampled linearly and clamped. White until one is given, and again after `cc_vk_init`. A frame draws with the light map present at its `cc_vk_frame_begin`. Returns 0. |
| `void cc_vk_params(const float *values)` | CC-0066. Gives the parameter block of the world shaders: `CC_VK_PARAMS` (64) floats in a uniform buffer, all 0 after `cc_vk_init`. Float 0 is the lighting mode (`CC_LIGHT_BETA` 0, `CC_LIGHT_VANILLA` 1, `CC_LIGHT_VIBRANT` 2); float 1 is the diagnostic view (CC-0070, below); floats 4 to 39 are the vibrant mode's shading (CC-0071, below); the others are not read yet. A frame draws with the values present at its `cc_vk_frame_begin`. |
| lit vertex | CC-0066. A vertex whose `sky` float is negative is a lit vertex: `brightness` holds block light + 256 x sky light (each 0 to 240, the level times 16: the smooth units of 12 section 1.4) and `sky` holds -(1 + shade + 256 x occlusion), the face shade and the occlusion value each 0 to 255 (255 = 1.0). Mode 0 draws max(max(shade x block / 240, 0.1), shade x sky / 240 x daylight); modes 1 and 2 draw shade x occlusion x the light map at clamp((block, sky) / 256 + 0.5 / 16, 0.5 / 16, 15.5 / 16). The UI pipeline does not read it. Other vertices are drawn as before in every mode. |
| `void cc_vk_pass_begin(int32_t pass, const float clear_rgba[4])` | CC-0070. Ends the pass that is open and begins `pass`, clearing its colour to `clear_rgba` and its depth to 1. A frame has up to three passes, in this order, each at most once: `CC_PASS_SHADOW = 0` (depth only, a square target of `CC_VK_SHADOW_SIZE` = 2048 pixels a side; pipeline `CC_PIPE_DEPTH = 7` only), `CC_PASS_MAIN = 1` (an offscreen colour target in the surface's format and a depth target, both of the window's extent; pipelines 0 to 6, and `CC_PIPE_DEPTH` as the water mask, CC-0130) and `CC_PASS_FINAL = 2` (the window; `cc_vk_fullscreen` and `CC_PIPE_UI` only, no depth). A pass out of order or begun twice, and a pipeline its pass does not have, are fatal. Each frame in flight has its own colour, depth and shadow target; all depth targets are `D32_SFLOAT`, stored, and readable by shaders once their pass has ended. `CC_PASS_FINAL` begun before the main pass runs an empty main pass first. `cc_vk_init` is fatal when the device cannot sample a colour target of the surface's format or a `D32_SFLOAT` depth target. |
| `void cc_vk_pass_end(void)` | CC-0070. Ends the open pass; nothing when none is open. |
| `void cc_vk_fullscreen(int32_t source)` | CC-0070. In the final pass, draws one target of the frame over the whole window: `CC_SOURCE_COLOUR = 0` copies the main colour target texel for texel (no filter, no change of value), `CC_SOURCE_DEPTH = 1` and `CC_SOURCE_SHADOW = 2` show the main depth target and the shadow target as a grey with alpha 1. Outside the final pass, or with another source, fatal. |
| passes of a frame that names none | CC-0070. A draw or `cc_vk_clear_depth` while no pass was begun (or only the shadow pass, ended) begins the main pass with the clear colour of `cc_vk_frame_begin`. `cc_vk_frame_end` ends the open pass and, when the final pass was not begun, runs it with `cc_vk_fullscreen(CC_SOURCE_COLOUR)`. The window, and a screenshot, show the final pass. |
| `CC_PIPE_DEPTH` | CC-0070. Depth test less-or-equal with depth write, no colour attachment, no culling; the 44-byte vertex and the matrix of `cc_vk_draw` (the same mesh slots drawn with the matrix of the pass's view); a fragment whose texel alpha times the vertex alpha is under 0.1 is dropped; the texel is read from the texture's base level (CC-0071: the shadow of a cut-out face has the shape of its opaque texels). CC-0130: `CC_PASS_MAIN` and `CC_PASS_HDR` have it too, as the water mask of docs/protocol 34-8 section 7.4: there it writes depth and no colour (colour write mask 0), so a draw that follows and lies behind it fails the depth test. |
| world shader bindings | Set 0 binding 0: the texture of the draw. Set 1 (one per frame in flight, written at `cc_vk_frame_begin`): binding 0 the light map (vertex stage), binding 1 the parameter block (a uniform buffer, both stages), binding 2 (CC-0070) the frame's shadow target as a sampler (fragment stage; unfiltered, clamp-to-edge; the depth in the red channel). |
| diagnostic view | CC-0070. Float 1 of the parameter block: `CC_VIEW_NONE = 0`; `CC_VIEW_NORMAL = 1` makes the world shader draw the face normal in view space (x right, y down, z into the picture; the unit normal towards the viewer, computed per fragment from the screen-space derivatives of the view position that the vertex shader recovers with the `p00` and `p11` of `cc_vk_fog`) as rgb = normal / 2 + 0.5, alpha 1, no fog; `CC_VIEW_SHADOW = 2` makes it draw the shadow target's depth at the vertex's texture coordinate as a grey. The vertex record holds no normal: it stays 44 bytes. |
| vibrant shading | CC-0071. Read by the world shaders while float 4 of the parameter block is 1 (the caller sets it; the lighting mode of float 0 is not consulted), for lit vertices only. Floats (0 the first): 4 on; 5 the direct light's strength (0 to 1); 6 the gain of the cosine; 8 to 10 the unit direction towards the light in the coordinates of the fragment's view position (x and y the clip coordinates divided by `p00` and `p11`, z the clip w); 11 the constant depth bias; 12 to 14 the ambient part (rgb); 15 the fraction of the shadow map's half extent from which the shadow fades out; 16 to 18 the direct part (rgb); 19 the depth bias per unit of slope; 20 to 35 the matrix (column-major) from the view position to the shadow target's clip space (x, y in -1 to 1, depth 0 to 1); 36 and 37 the sky light range (fractions of the full level) over which a vertex counts as open to the sky; 38 the largest slope. The vertex stage hands on the sky part of the light, occlusion x max(light map(block, sky) - light map(block, no sky), 0) x sky access x strength; the fragment stage adds sky part x (ambient + direct x min(max(N . L, 0) x gain, 1) x visibility - shade) to the light, N being the face normal on the eye's side (from the screen-space derivatives). The visibility compares the fragment's depth in the shadow target, less the bias (constant + per slope x min(tan of the angle between N and L, largest slope)), with the target's depth over 4 x 4 texels weighted (1 - f, 1, 1, f) along each axis; it is 1 outside the target and fades to 1 towards its edge. With float 4 at 0, or a sky part of 0 (no sky light, strength 0), the colour is that of the lighting mode alone. The shim holds no value of the mode: the caller computes every float (client `shadow.cob`, `CLVIBRANT.cpy`). CC-0071, second stage: floats 40 to 42 the ambient light from below (the ambient part of a fragment is mix(floats 40 to 42, floats 12 to 14, (1 + N . up) / 2), up the world up direction of `cc_vk_fog`); floats 48 to 50 the emission: while float 49 (the gain) is above 0 a lit vertex adds gain x clamp((block / 240 - float 48) / (1 - float 48), 0, 1) to the power float 50 to its light. CC-0071, third stage (this replaces the direct term above): the direct light is not scaled by the light map. The vertex stage also hands on the strength (float 5) and its own sky light level (of 1); the fragment stage adds sky part x (ambient - shade) + strength x floats 16 to 18 x min(max(N . L, 0) x gain, 1) x mix(visibility x clamp(sky level / float 39, 0, 1), sky access, f), f being 0 inside the shadow map, rising to 1 between float 15 of its half extent and its edge, and 1 outside it: inside the map the map decides from the sky light level float 39 up, outside it the sky access of floats 36 and 37 does. CC-0071, seventh stage (this replaces the visibility above): the target is read over 3 x 3 texels weighted (1 - f, 1, f) along each axis; a texel is lit when its depth is not less than the fragment's depth - float 11 + float 19 x min(0, d), d being the depth of the face's own plane at that texel less its depth at the fragment (from N and the matrix; the plane's depth change from one texel to the next is taken as at most float 38 texels, a texel of depth being the depth of one texel's length). |
| HDR pass | CC-0071. `CC_PASS_HDR = 2` (`CC_PASS_FINAL` is now 3): the main pass on a float colour target (`R16G16B16A16_SFLOAT`, window extent, one per frame in flight; the depth target and the pipelines 0 to 6 of the main pass, with the fragment shader `world_hdr.frag` in place of `world.frag`: the vibrant shading is in the HDR pass only, and the main pass keeps the fragment shader from before CC-0071, so the beta and vanilla pictures are the same bit for bit). Colours are stored as the shaders compute them, values above 1 included. A frame has the main pass or the HDR pass; beginning the HDR pass after the main pass is fatal (`cc_vk_pass_begin: invalid pass or order`). `cc_vk_init` is fatal when the device cannot draw into, blend into and linearly sample that format. The beta and vanilla modes do not use it. |
| `int32_t cc_vk_hdr_targets(int32_t on)` | CC-0071. The float targets (the HDR target, the target of `cc_vk_volume` and the bloom targets of every frame in flight) exist only while they are switched on. Called between frames (before `cc_vk_frame_begin`): when `on` (above 0 = on, 0 = off) differs from the present state it waits for the device to be idle and makes or frees them; a negative `on` changes nothing. Returns their bytes (8 a texel, every frame in flight), 0 while off. After `cc_vk_init` they are off; a resize makes them again only while they are on. `cc_vk_pass_begin(CC_PASS_HDR)` without them is fatal (`cc_vk_pass_begin: the HDR pass without its float targets (cc_vk_hdr_targets)`). |
| `void cc_vk_bloom(void)` | CC-0071. After the frame's HDR pass (which it ends), at most once; anywhere else fatal (`cc_vk_bloom: not after the frame's HDR pass, or twice`). Runs the bloom chain on the frame's `CC_VK_BLOOM_LEVELS = 4` float targets (target i has the window extent halved i times, i from 1): target 1 = the HDR colour averaged over 4 x 4 texels (four linear taps one source texel from the centre), each channel min(max(c - float 46 of the parameter block, 0), 16); targets 2 to 4 = the target before averaged the same way; then from target 3 down to 1 each gets the next smaller target added (four linear taps one texel of the smaller target apart, averaged). No caller draw is possible between it and the final pass. |
| `void cc_vk_shadow_cascade(void)` | CC-0071, the second shadow map. Inside the frame's shadow pass, at most once; anywhere else fatal (`cc_vk_shadow_cascade: not in the frame's shadow pass, or twice`). Ends the pass on the slot's shadow target and begins it again on the slot's second shadow target (as large as the first, cleared to depth 1; one per frame in flight, readable by shaders like the first: set 1 binding 4): the draws up to the next pass go there. Only the world shader of the HDR pass reads it, while float 7 of the parameter block is above 0: a fragment's clip coordinates in the second map are those of the first map with x and y times float 7 plus floats 2 and 3 (the depth is the same). Inside the first map the first map decides, going over to the second between float 15 of the first map's half extent and its edge; outside it the second decides, and the shadow fades out between float 15 of the second map's half extent and its edge (with float 7 at 0, at the first map's edge as before). A frame that does not call it leaves the second target as the frame before of that slot drew it. `cc_vk_volume` and the diagnostic views read the first map only. |
| `void cc_vk_volume(void)` | CC-0071, the light in the air. Inside the frame's HDR pass, at most once; anywhere else fatal (`cc_vk_volume: not in the frame's HDR pass, or twice`). Ends the pass; draws into the slot's float target of half the window's extent (rounded up; one per frame in flight, made again with the swapchain), per pixel: the view position from the frame's depth target (w = float 59 / (depth + float 58), x = ndc x w / float 56, y = ndc y w / float 57; floats of the parameter block, 0 the first), the ray from the eye to it cut at float 55 blocks, 24 steps along it (the first moved by a per-pixel fraction of a step), each lit when its place in the shadow map (the matrix of floats 20 to 35, constant bias float 11) is not behind the map's depth, or is outside the map; lit = the lit share; rgb = floats 16 to 18 (the direct light) x float 52 x (1 + float 53 x max(cosine between the ray and the light direction of floats 8 to 10, 0) to the power 8) x (1 - exp(-4 x lit x ray length / float 55)) x (float 43 + (1 - float 43) x (1 - lit) cubed) (float 43 the share a wholly lit way keeps: a way that is partly in shadow shows the light more) + floats 60 to 62 (the haze colour) x (1 - t), alpha = t = exp(-float 54 x lit x min(distance, float 63)), t = 1 where the depth is 1. Then the HDR pass is taken up again with its colour kept and its depth cleared, and the half-size picture (four linear taps one of its texels from the centre) is written as target x alpha + rgb. Draws that follow belong to the HDR pass (the first-person hand); `cc_vk_bloom` and the final pass follow as before. The shim computes none of the parameters. |
| `void cc_vk_scene(void)` | CC-0071, the water reflections. Inside the frame's HDR pass, at most once; anywhere else fatal (`cc_vk_scene: not in the frame's HDR pass, or twice`). Ends the pass; writes into the slot's scene target (`R16G16B16A16_SFLOAT`, window extent, one per frame in flight, one of the float targets of `cc_vk_hdr_targets`; set 1 binding 5, read without a filter) the HDR colour drawn so far (rgb, texel for texel) and the view depth of the frame's depth target (alpha: float 59 / (depth + float 58) of the parameter block, 0 the first); then the HDR pass is taken up again with its colour and its depth kept. A vertex whose alpha multiplier is 255 / 256 exactly (0.99609375) is a marked (reflecting) vertex: every pass draws it with the alpha multiplier 1. In the HDR pass, while float 23 (the strength) is above 0, a marked face whose side towards the eye looks up (its normal x the up direction of `cc_vk_fog` above 0.5) is mixed towards a mirrored colour, and its alpha towards 1, by float 23 x (float 27 + (1 - float 27) x (1 - cosine between the look and the normal) to the power 5). The mirrored colour: the ray from the eye mirrored at the face is followed through the scene target in 32 steps to float 31 blocks (step k at (k / 32) squared of it); a step is a hit where the target's depth is in front of the ray's point by no more than the step's depth + 0.5, placed by five halvings; the colour is the target's at the hit, without a hit the target's at the ray's last point, the fog colour where the ray leaves the picture, and the mix towards the fog colour over the last eighth of the picture's half extent. Floats 23, 27 and 31 lie in the fourth row of the shadow matrix of floats 20 to 35, which no shader reads (it counts as 0, 0, 0, 1). A frame with float 23 above 0 and a marked face in the HDR pass calls `cc_vk_scene` before that face's draw. The shim computes none of the parameters. |
| `void cc_vk_mirror(const float clear_rgba[4])` | CC-0071, the planar water mirror. Before the frame's main or HDR pass, at most once and only with the float targets; anywhere else fatal (`cc_vk_mirror: without the float targets, after the frame's main or HDR pass began, or twice`). Ends the open pass and begins the mirror pass into the slot's mirror target (float colour cleared to `clear_rgba`, its own depth; the window's extent halved; set 1 binding 6, sampled linearly). The pass has the pipelines `CC_PIPE_OPAQUE`, `CC_PIPE_TRANSLUCENT`, `CC_PIPE_UI`, `CC_PIPE_TRANSLUCENT_CULL` and `CC_PIPE_OPAQUE_CULL`. Their vertex shaders draw a vertex mirrored at the level plane that lies parameter float 35 (0 the first; negative: under the eye) along the world's up direction from the eye, upside down in the target (the winding stays); the UI pipeline mirrors the direction only (the sky's bodies). The world shader lights a fragment at its place in the world, takes the fog over the mirrored way and drops what lies less than 0.01 above the plane. In the HDR pass a marked face that looks up and lies within 0.02 of the plane takes its mirrored colour from the target at its own place in the window (upside down) while float 35 is negative; every other marked face follows the ray through the scene copy. |
| tone mapping | CC-0071. `cc_vk_fullscreen(CC_SOURCE_HDR)` (`CC_SOURCE_HDR = 3`) in the final pass writes c x curve(m) / m with c = (hdr + float 47 x bloom target 1 sampled linearly) x float 44, moved away from its grey (luma 0.2126, 0.7152, 0.0722) by the factor 1 + float 51, and m its largest channel (the hue is kept), curve(x) = x up to the knee k = float 45 and k + (1 - k) x (1 - exp(-(x - k) / (1 - k))) above it, alpha 1; the bloom term only in a frame that ran `cc_vk_bloom`. `cc_vk_frame_end` of a frame whose last pass is the HDR pass runs the final pass with it. Frame set binding 3 is the slot's bloom target 1. |
| final pass pipelines | CC-0071. The final pass has `CC_PIPE_UI`, `CC_PIPE_GLINT` (no depth target there: every fragment passes the depth test) and the fullscreen pipeline, so a UI with glint draws is drawn after `cc_vk_fullscreen`, over the tone-mapped picture and unchanged by it. |
| `void cc_vk_draw(int32_t slot, int32_t pipeline, int32_t tex_id, const float matrix[16])` | Records a draw of the slot's triangles with the matrix as push constant (column-major). |
| `void cc_vk_frame_end(void)` | Submits and presents (FIFO unless `CC_VK_PRESENT` asks for another mode the surface offers), without waiting for the GPU: two frames are in flight (shim-delta, "Frame loop"). |
| `void cc_vk_shutdown(void)` | Waits idle and destroys everything. |

## 15. `cc_wk` — worker processes (002 generation worker)

Added by the 002 operator decision (docs/design/generation-worker.md): chunk generation runs outside the game loop. A
thread cannot share the COBOL runtime, so the glue forks. `cc_wk_spawn` returns a slot id (1 to 8) in the parent, 0 in the
child, -1 when no slot is free or the fork fails. The parent: `cc_wk_send` (write n bytes: n or -1), `cc_wk_recv` (read
without blocking: bytes, 0 when nothing yet, -1 at end of file or unknown slot), `cc_wk_stop(slot, force)` (reap; force 1
kills first; -1 unknown slot). The child: `cc_wk_child_read` (exactly n bytes; 0 at end of input; -1 error),
`cc_wk_child_write` (all n bytes or -1), `cc_wk_child_exit` (`_exit` after dumping coverage counters when instrumented). A
`cc_wk_cpus` returns the processors online (at least 1). A child closes the pipe ends of every other slot, so end of input reaches it when the parent ends. SIGPIPE is ignored.

Child programs (docs/design/singleplayer-process.md: the single-player host starts the server program): `cc_wk_proc_spawn(exe,
args, *slot)` starts the program at path `exe` with the space-separated arguments `args` (a z-string, at most 16 words), a pipe
on its standard input and one on its standard output; none of the caller's other descriptors is inherited, standard error is.
It returns 0 with a slot (1 to 4), or `CC_NOTFOUND` (no slot, no pipe, or the program cannot be started). `cc_wk_proc_write`
writes all n bytes to the child's input (n, or -1); `cc_wk_proc_read` reads its output without blocking (0 with `got_out` > 0,
`CC_AGAIN` when nothing is there, `CC_CLOSED` at end of output or for an unknown slot); `cc_wk_proc_close_input` ends its
input; `cc_wk_proc_wait(slot, timeout_ms, *status)` waits up to that long for it to end (0 with its exit status, a signal as
128 + signal; `CC_AGAIN` while it runs; -1 for an unknown slot); `cc_wk_proc_stop` kills it when it still runs, reaps it,
closes its pipes and frees the slot (-1 for an unknown slot). `cc_wk_self_dir(buf, cap)` writes the directory of the running
executable (no trailing slash) and returns its length, or -1.

## 10. Contract tests

- `shim/tests/contract_shim_provider.c`: every function above, against the real libraries (loopback
  sockets, a hidden window, MoltenVK, a local TLS test server with `SSL_CERT_FILE`), asserting the return
  codes and outputs stated here.
- `core/tests/contract_shim_consumer.cob` and `client/tests/contract_shim_consumer.cob`: every `CCSHIM.cpy`
  constant and record layout used by that package has the size and value stated here (record lengths with
  `FUNCTION LENGTH`, constant values), and each `CALL STATIC` the package makes links and returns a defined
  outcome on a minimal valid call.
