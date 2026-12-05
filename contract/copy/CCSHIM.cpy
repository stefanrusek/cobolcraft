*> C glue ABI constants and record layouts (specs/001-cobolcraft-complete/contracts/shim-abi.md).
*> Contract artifact (constitution 3.3): produced from the contract document, never edited by lanes.
*> C mirror: contract/include/ccshim.h. Calls: CALL STATIC "cc_..." USING BY VALUE BINARY-LONG ...
*> BY REFERENCE buffer RETURNING BINARY-LONG (research R2); 0 is success.

*> Defined outcomes (§1, §3 to §7).
 78 CC-AGAIN                VALUE 1.
 78 CC-ADDR-IN-USE          VALUE 2.
 78 CC-UNRESOLVED           VALUE 3.
 78 CC-CLOSED               VALUE 4.
 78 CC-SMALL                VALUE 5.
 78 CC-BADDATA              VALUE 6.
 78 CC-NOTFOUND             VALUE 7.
 78 CC-FAILED               VALUE 8.

*> Compression modes (§5).
 78 CC-ZLIB                 VALUE 0.
 78 CC-GZIP                 VALUE 1.
 78 CC-RAW                  VALUE 2.

*> Pipelines (§9).
 78 CC-PIPE-OPAQUE          VALUE 0.
 78 CC-PIPE-TRANSLUCENT     VALUE 1.
 78 CC-PIPE-UI              VALUE 2.
 78 CC-PIPE-CRUMBLING       VALUE 3.
 78 CC-PIPE-GLINT           VALUE 4.
 78 CC-PIPE-TRANSLUCENT-CULL VALUE 5.
 78 CC-PIPE-OPAQUE-CULL     VALUE 6.
*> CC-0070: the depth-only pipeline of the shadow pass; the passes of a frame (cc_vk_pass_begin), the targets cc_vk_fullscreen draws,
*> the diagnostic views (float 2 of the parameter block) and the side of the shadow target in pixels.
 78 CC-PIPE-DEPTH           VALUE 7.
 78 CC-PASS-SHADOW          VALUE 0.
 78 CC-PASS-MAIN            VALUE 1.
 78 CC-PASS-HDR             VALUE 2.
 78 CC-PASS-FINAL           VALUE 3.
 78 CC-SOURCE-COLOUR        VALUE 0.
 78 CC-SOURCE-DEPTH         VALUE 1.
 78 CC-SOURCE-SHADOW        VALUE 2.
 78 CC-SOURCE-HDR           VALUE 3.
 78 CC-VIEW-NONE            VALUE 0.
 78 CC-VIEW-NORMAL          VALUE 1.
 78 CC-VIEW-SHADOW          VALUE 2.
 78 CC-VK-SHADOW-SIZE       VALUE 2048.

*> Texture ids (§9).
 78 CC-TEX-BLOCKS           VALUE 0.   *> block and item atlas
 78 CC-TEX-ENTITIES         VALUE 1.   *> entity atlas
 78 CC-TEX-UI               VALUE 2.   *> font and UI atlas
 78 CC-TEX-ENVIRONMENT      VALUE 3.   *> environment atlas
 78 CC-TEX-PARTICLES        VALUE 4.   *> particle atlas
 78 CC-TEX-GLINT            VALUE 5.   *> enchantment glint texture (repeat wrap)
 78 CC-TEX-GLINT-ARMOR      VALUE 6.   *> armour glint texture (repeat wrap)
 78 CC-TEX-SCREEN           VALUE 7.   *> screen overlay texture (the water overlay, repeat wrap); the last texture id
*> Lighting modes (CC-0066): float 1 of the parameter block of cc_vk_params (CC-VK-PARAMS floats).
 78 CC-VK-PARAMS            VALUE 64.
 78 CC-LIGHT-BETA           VALUE 0.
 78 CC-LIGHT-VANILLA        VALUE 1.
 78 CC-LIGHT-VIBRANT        VALUE 2.

*> Texture wrap modes of cc_vk_texture_wrap (§9).
 78 CC-WRAP-CLAMP           VALUE 0.   *> clamp-to-edge (the default)
 78 CC-WRAP-REPEAT          VALUE 1.   *> repeat

*> Vertex buffer slots of cc_vk_mesh (§9).
 78 CC-PHASE-INPUT          VALUE 1.   *> cc_stat_phase: events, screens, camera
 78 CC-PHASE-PUMP           VALUE 2.   *> hosted world pump outside the core tick
 78 CC-PHASE-CORE-TICK      VALUE 3.   *> one core tick
 78 CC-PHASE-CLIENT-TICK    VALUE 4.   *> sprint, sneak, the client tick
 78 CC-PHASE-CONTROLS       VALUE 5.   *> target ray, block controls, hand
 78 CC-PHASE-NET            VALUE 6.   *> connections, pack downloads
 78 CC-PHASE-WORLD          VALUE 7.   *> sky, environment, animation, meshing
 78 CC-PHASE-UI             VALUE 8.   *> screen model and UI quads
 78 CC-PHASE-RENDER-LIST    VALUE 9.   *> the render list
 78 CC-PHASE-SUBMIT         VALUE 10.  *> uploads before the frame
 78 CC-MESH-SLOT-MIN        VALUE 1.
 78 CC-MESH-SLOT-MAX        VALUE 65535.

*> Event kinds (§8).
 78 CC-EV-KEY-DOWN          VALUE 1.
 78 CC-EV-KEY-UP            VALUE 2.
 78 CC-EV-TEXT              VALUE 3.
 78 CC-EV-BUTTON-DOWN       VALUE 4.
 78 CC-EV-BUTTON-UP         VALUE 5.
 78 CC-EV-CURSOR            VALUE 6.
 78 CC-EV-SCROLL            VALUE 7.
 78 CC-EV-RESIZE            VALUE 8.
 78 CC-EV-CLOSE-REQUEST     VALUE 9.

*> Event record sizes (§8, §9).
 78 CC-EVENT-SIZE           VALUE 24.
 78 CC-VERTEX-SIZE          VALUE 44.

*> Mouse buttons (§8).
 78 CC-BUTTON-LEFT          VALUE 0.
 78 CC-BUTTON-RIGHT         VALUE 1.
 78 CC-BUTTON-MIDDLE        VALUE 2.

*> Modifier bits of event field b (GLFW_MOD_*; Ctrl+Q of client-surface.md §3).
 78 CC-MOD-SHIFT            VALUE 1.
 78 CC-MOD-CONTROL          VALUE 2.

*> GLFW key codes of every control of client-surface.md §3 (GLFW numeric values; COBOL never
*> includes GLFW headers).
 78 CC-KEY-SPACE            VALUE 32.
 78 CC-KEY-SLASH            VALUE 47.
 78 CC-KEY-1                VALUE 49.
 78 CC-KEY-2                VALUE 50.
 78 CC-KEY-3                VALUE 51.
 78 CC-KEY-4                VALUE 52.
 78 CC-KEY-5                VALUE 53.
 78 CC-KEY-6                VALUE 54.
 78 CC-KEY-7                VALUE 55.
 78 CC-KEY-8                VALUE 56.
 78 CC-KEY-9                VALUE 57.
 78 CC-KEY-A                VALUE 65.
 78 CC-KEY-C                VALUE 67.
 78 CC-KEY-D                VALUE 68.
 78 CC-KEY-E                VALUE 69.
 78 CC-KEY-Q                VALUE 81.
 78 CC-KEY-S                VALUE 83.
 78 CC-KEY-T                VALUE 84.
 78 CC-KEY-W                VALUE 87.
 78 CC-KEY-ESCAPE           VALUE 256.
 78 CC-KEY-LEFT-SHIFT       VALUE 340.
 78 CC-KEY-LEFT-CONTROL     VALUE 341.
*> Keys named by docs/protocol/13 section 5.1 (F3 combinations) and section 7.3 (default bindings). Doc 13
*> 7.5 tabulates SDL-style scancodes (A = 4 ...); the shim reports GLFW codes, so these are GLFW values.
 78 CC-KEY-B                VALUE 66.
 78 CC-KEY-F                VALUE 70.
 78 CC-KEY-G                VALUE 71.
 78 CC-KEY-H                VALUE 72.
 78 CC-KEY-I                VALUE 73.
 78 CC-KEY-L                VALUE 76.
 78 CC-KEY-N                VALUE 78.
 78 CC-KEY-O                VALUE 79.
 78 CC-KEY-P                VALUE 80.
 78 CC-KEY-V                VALUE 86.
 78 CC-KEY-X                VALUE 88.
 78 CC-KEY-TAB              VALUE 258.
 78 CC-KEY-F1               VALUE 290.
 78 CC-KEY-F2               VALUE 291.
 78 CC-KEY-F3               VALUE 292.
 78 CC-KEY-F4               VALUE 293.
 78 CC-KEY-F5               VALUE 294.
 78 CC-KEY-F6               VALUE 295.
 78 CC-KEY-F11              VALUE 300.
*> Text-entry keys (chat, screens): characters arrive as CC-EV-TEXT; these keys do not.
 78 CC-KEY-ENTER            VALUE 257.
 78 CC-KEY-BACKSPACE        VALUE 259.

*> Event record (§8): 24 bytes, little-endian (native byte order of BINARY-LONG and FLOAT-SHORT
*> on arm64). cc_win_poll fills a buffer of these.
 01 CC-EVENT.
    05 CC-EV-KIND           BINARY-LONG.
    05 CC-EV-A              BINARY-LONG.
    05 CC-EV-B              BINARY-LONG.
    05 CC-EV-C              BINARY-LONG.
    05 CC-EV-X              FLOAT-SHORT.
    05 CC-EV-Y              FLOAT-SHORT.

*> Vertex (§9): 11 x float32 = 44 bytes. Colour drawn = texel x (CC-VX-R, G, B) x max(CC-VX-BRIGHTNESS,
*> CC-VX-SKY x daylight); an untinted vertex has tint 1 1 1, one that ignores the daylight has sky 0.
*> A lit vertex (CC-0066) has a negative CC-VX-SKY: CC-VX-BRIGHTNESS = block light + 256 x sky light (0 to 240 each) and
*> CC-VX-SKY = -(1 + shade + 256 x occlusion) (0 to 255 each); the world shaders combine them by the lighting mode.
 01 CC-VERTEX.
    05 CC-VX-X              FLOAT-SHORT.
    05 CC-VX-Y              FLOAT-SHORT.
    05 CC-VX-Z              FLOAT-SHORT.
    05 CC-VX-U              FLOAT-SHORT.
    05 CC-VX-V              FLOAT-SHORT.
    05 CC-VX-BRIGHTNESS     FLOAT-SHORT.
    05 CC-VX-ALPHA          FLOAT-SHORT.
    05 CC-VX-SKY            FLOAT-SHORT.
    05 CC-VX-R              FLOAT-SHORT.
    05 CC-VX-G              FLOAT-SHORT.
    05 CC-VX-B              FLOAT-SHORT.

*> CALL shapes of the additions of contract/include/ccshim.h sections 9 to 12 (CALL STATIC; a COBOL
*> program cannot receive a C double, so every f64 operand is BY REFERENCE and the calls return nothing).
*> f64 items are COMP-2 (FLOAT-LONG); 32-bit integer results BINARY-LONG; 64-bit BINARY-DOUBLE.
*>   01 A USAGE FLOAT-LONG.  01 B USAGE FLOAT-LONG.  01 R USAGE FLOAT-LONG.
*>   01 I32 BINARY-LONG.  01 I64 BINARY-DOUBLE.  01 TXT PIC X(32) (z-string: ends with a NUL byte).
*>   Two operands:   CALL STATIC "cc_f64_add" USING BY REFERENCE A B R
*>                   (also sub, mul, div, fmod, min_j, max_j, copysign, pow, atan2_lib, atan2_mth)
*>   One operand:    CALL STATIC "cc_f64_floor" USING BY REFERENCE A R
*>                   (also ceil, sqrt, f32_round, signum, nextdown, next_up, abs_f32, abs_f64, log1p,
*>                   to_radians, log, sin, cos, asin, acos, sin_tab, cos_tab, fast_inv_sqrt)
*>   Text to double: CALL STATIC "cc_f64_from_text" USING BY REFERENCE TXT R
*>   Double to int:  CALL STATIC "cc_f64_to_i32" USING BY REFERENCE A I32   (also round_f32)
*>                   CALL STATIC "cc_f64_to_i64" USING BY REFERENCE A I64   (also round_f64, f64_bits)
*>   Int to double:  CALL STATIC "cc_f64_i32_to_f32" USING BY REFERENCE I32 R
*>                   CALL STATIC "cc_f64_f64_from_bits" USING BY REFERENCE I64 R
*>   Three operands: CALL STATIC "cc_f64_clamp_f32" USING BY REFERENCE V LO HI R   (also clamp_f64)
*>                   CALL STATIC "cc_f64_lerp_f32" USING BY REFERENCE T A B R      (also lerp_f64)
*>   Unsigned 64-bit wrap (section 13; items BINARY-DOUBLE UNSIGNED, count BINARY-LONG 1 to 63):
*>                   CALL STATIC "cc_u64_add" USING BY REFERENCE A B R   (also mul)
*>                   CALL STATIC "cc_u64_shl" USING BY REFERENCE A N R   (also shr, rotl)
*>   Texture (BINARY-LONG arguments BY VALUE, pixel buffer BY REFERENCE, RETURNING BINARY-LONG):
*>     CALL STATIC "cc_vk_texture_ex" USING BY VALUE TEX-ID W H BY REFERENCE RGBA BY VALUE MIP-LEVELS
*>         RETURNING RC
*>     CALL STATIC "cc_vk_texture_update" USING BY VALUE TEX-ID X Y W H BY REFERENCE RGBA RETURNING RC
*>     CALL STATIC "cc_vk_texture_update_begin"  and  CALL STATIC "cc_vk_texture_update_end"   (updates between them are submitted once, without waiting for the GPU)
*>   Daylight:       CALL STATIC "cc_vk_daylight" USING BY REFERENCE factor (FLOAT-SHORT, 0 to 1)
*>   Fog:            CALL STATIC "cc_vk_fog" USING BY REFERENCE fog (13 FLOAT-SHORT: r g b strength start end p00 p11 up-x up-y up-z render-distance-start render-distance-end; strength 0 = none)
*>   Glint offset:   CALL STATIC "cc_vk_glint_offset" USING BY REFERENCE uv (2 FLOAT-SHORT: u v added to the texture coordinates of CC-PIPE-GLINT draws)
*>   Depth clear:    CALL STATIC "cc_vk_clear_depth"
*>   Passes (CC-0070): CALL STATIC "cc_vk_pass_begin" USING BY VALUE CC-PASS-xxx BY REFERENCE clear (4 FLOAT-SHORT)   (order shadow, main, final; each at most once)
*>                   CALL STATIC "cc_vk_pass_end"
*>                   CALL STATIC "cc_vk_fullscreen" USING BY VALUE CC-SOURCE-xxx   (in the final pass: the frame's target over the whole window)
*>   HDR (CC-0071):  CALL STATIC "cc_vk_hdr_targets" USING BY VALUE on (BINARY-LONG) RETURNING bytes   (between frames: the float targets of the HDR
*>                   pass exist only while on is above 0; a negative on changes nothing; the HDR pass without them is fatal; bytes 0 while off)
*>                   CC-PASS-HDR is the main pass on a float target (a frame has one of the two); CALL STATIC "cc_vk_bloom" after it runs the
*>                   bloom chain; cc_vk_fullscreen with CC-SOURCE-HDR tone-maps into the window (parameter floats 45 to 48, 1 the first)
*>                   CALL STATIC "cc_vk_scene" inside the HDR pass, at most once: the scene copy of the water reflections (CC-0071; parameter
*>                   floats 24, 28, 32, 59 and 60, 1 the first); a vertex with the alpha multiplier 255 / 256 exactly is a reflecting vertex.
*>                   CALL STATIC "cc_vk_mirror" USING BY REFERENCE clear-rgba before the HDR pass, at most once: the mirror pass of the planar
*>                   water mirror (CC-0071; parameter float 36, 1 the first: the plane's height from the eye, negative while the frame has one);
*>                   the draws that follow (pipelines OPAQUE, TRANSLUCENT, UI and the two CULL ones) are drawn mirrored at that plane.
*>                   CALL STATIC "cc_vk_volume" inside the HDR pass, at most once: the light in the air (parameter floats 44 and 53 to 64, 1 the
*>                   first) is added to the HDR picture and the pass goes on with its depth cleared (the hand follows it)
*>                   CALL STATIC "cc_vk_shadow_cascade" inside the shadow pass, at most once: the draws that follow go to the second
*>                   shadow map (parameter floats 3, 4 and 8, 1 the first: its place against the first map)
*>                   A frame that calls none of them is drawn into the main pass and copied to the window by cc_vk_frame_end.
*>   Diagnostics:    CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-xxx   (CC_GPU_STATS=1: the frame phase being entered; 0 ends the phase)
*>   Screenshot:     CALL STATIC "cc_vk_screenshot" USING BY REFERENCE PATH-Z RETURNING RC   (CC-AGAIN: one still waiting)
*>                   CALL STATIC "cc_vk_screenshot_result" RETURNING RC   (CC-AGAIN waiting, 0 written, CC-FAILED)
*>                   CALL STATIC "cc_png_write" USING BY REFERENCE PATH-Z BY VALUE W H BY REFERENCE RGBA RETURNING RC
*>   Open a path:    CALL STATIC "cc_open_path" USING BY REFERENCE OPENER-Z PATH-Z RETURNING RC
*>                   (both z-strings; 0 at once, CC-NOTFOUND when the opener cannot start)
