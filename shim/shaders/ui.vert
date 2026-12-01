#version 450
// User-interface vertex shader (shim-abi §9): the same 44-byte vertex layout as the world shader and
// the same push constants; the matrix is the orthographic screen projection built by the client. The
// UI pipeline ignores brightness, sky and daylight; the tint multiplies the texel.
// Compiled with MIRROR (the mirror pass, cc_vk_mirror; CC-0071): the direction of the vertex from the eye (recovered from the clip
// coordinates as in world.vert) is mirrored at a level plane (the sky's bodies have no distance) and drawn upside down.
#ifdef MIRROR
layout(push_constant) uniform Push { mat4 matrix; float daylight; float fog_r; float fog_g; float fog_b; float fog_a; float fog_start; float fog_end; float p00; float p11; float up_x; float up_y; float up_z; } push;
layout(set = 1, binding = 1) uniform Params { vec4 p[16]; } params;
#else
layout(push_constant) uniform Push { mat4 matrix; float daylight; } push;
#endif
layout(location = 0) in vec3 in_position;
layout(location = 1) in vec2 in_uv;
layout(location = 2) in float in_brightness;
layout(location = 3) in float in_alpha;
layout(location = 4) in float in_sky;
layout(location = 5) in vec3 in_tint;
layout(location = 0) out vec2 out_uv;
layout(location = 1) out float out_alpha;
layout(location = 2) out vec3 out_tint;

void main() {
    gl_Position = push.matrix * vec4(in_position, 1.0);
#ifdef MIRROR
    vec3 view = vec3(gl_Position.x / push.p00, gl_Position.y / push.p11, gl_Position.w);
    vec3 up = vec3(push.up_x, push.up_y, -push.up_z);
    vec3 turned = view - 2.0 * dot(view, up) * up;
    gl_Position = vec4(turned.x * push.p00, -turned.y * push.p11, gl_Position.z - params.p[14].z * (turned.z - view.z), turned.z);
#endif
    out_uv = in_uv;
    out_alpha = in_alpha;
    out_tint = in_tint;
}
