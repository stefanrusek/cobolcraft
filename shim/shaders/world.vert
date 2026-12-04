#version 450
// World vertex shader (shim-abi §9): vertex = position xyz, texture coordinate uv, brightness, alpha
// multiplier, sky term, tint rgb (44 bytes); the 4 x 4 matrix (column-major) and the daylight factor
// arrive as push constants. The brightness the fragment shader gets is max(brightness, sky x daylight).
// The fog (cc_vk_fog) shares the push constant block with the fragment stage: colour rgb and strength, the environment start and end,
// the focal terms of the projection (from which the camera-relative position is recovered out of the clip coordinates), the world up
// direction in view space and the render-distance start and end (12 section 3.3), then the texture coordinate offset (cc_vk_glint_offset:
// non-zero only in the glint draws, 54 section 19.4).
// A vertex whose sky term is negative is a lit vertex (CC-0066): its brightness float holds block light + 256 x sky light (0 to 240 each, the
// smooth units of 12 section 1.4) and its sky float -(1 + shade + 256 x occlusion) (0 to 255 each). The lighting mode (the first float of the
// parameter block) chooses how they are combined: mode 0 (beta) max(max(shade x block, 0.1), shade x sky x daylight); modes 1 (vanilla) and 2
// (vibrant) shade x occlusion x the light map at clamp((block, sky) / 256 + 0.5 / 16, 0.5 / 16, 15.5 / 16) (12 section 1.8).
// The vibrant mode (CC-0071; the fifth float of the parameter block is 1): the light above stays as it is, and the vertex also hands on
// the part of it that comes from the sky, occlusion x max(light map(block, sky) - light map(block, no sky), 0) x the sky access
// (clamp((sky / 240 - p[9].x) / (p[9].y - p[9].x), 0, 1)) x the direct light's strength (p[1].y), with the shade in the fourth component:
// the fragment shader replaces the shade of that part by the direct light and its shadow. Block light is not part of it.
// For the direct light the vertex hands on p[1].y (the weight; 0 on every other vertex) and its own sky level (of 1) (out_sun): the direct
// light is not scaled by the light map (the client sets its strength and colour by the height of the sun or the moon).
// Emission (CC-0071; p[12].y, the gain, above 0): a lit vertex also hands on gain x clamp((block / 240 - p[12].x) / (1 - p[12].x), 0, 1)
// to the power p[12].z, which the fragment shader adds to the light (a light source's faces carry its emission level as block light).
// The reflecting mark (CC-0071): the alpha multiplier 255 / 256 exactly (0.99609375) marks a face that mirrors (water); the alpha
// handed on is 1 and the mark goes to the fragment stage (out_mark 1, else 0). Only the world shader of the HDR pass reads the mark.
// Compiled with MIRROR (the mirror pass, cc_vk_mirror; CC-0071): the vertex is drawn where its mirror image at the level plane lies
// (p[8].w along the world's up direction from the eye; the up direction is the fog's with its z negated), upside down in the target, so
// that the winding stays; the depth follows from the projection's depth term (p[14].z, the negated scale of the view depth). The view
// position handed on is the vertex's own (not its mirror image's): the fragment shader lights the place in the world.
layout(push_constant) uniform Push { mat4 matrix; float daylight; float fog_r; float fog_g; float fog_b; float fog_a; float fog_start; float fog_end; float p00; float p11; float up_x; float up_y; float up_z; float rd_start; float rd_end; float uv_x; float uv_y; } push;
layout(set = 1, binding = 0) uniform sampler2D lightmap;
layout(set = 1, binding = 1) uniform Params { vec4 p[16]; } params;
layout(location = 0) in vec3 in_position;
layout(location = 1) in vec2 in_uv;
layout(location = 2) in float in_brightness;
layout(location = 3) in float in_alpha;
layout(location = 4) in float in_sky;
layout(location = 5) in vec3 in_tint;
layout(location = 0) out vec2 out_uv;
layout(location = 1) out vec3 out_light;
layout(location = 2) out float out_alpha;
layout(location = 3) out vec3 out_tint;
layout(location = 4) out vec3 out_view;
layout(location = 5) out vec4 out_sky;
layout(location = 6) out float out_emit;
layout(location = 7) out vec2 out_sun;
layout(location = 8) out float out_mark;

void main() {
    gl_Position = push.matrix * vec4(in_position, 1.0);
    // Perspective: clip.x = p00 x view.x, clip.y = p11 x view.y, clip.w = depth: the view position, linear in the vertex, so that its
    // interpolation is exact and the fragment shader takes its length (the distance to the camera).
    float vx = gl_Position.x / push.p00;
    float vy = gl_Position.y / push.p11;
    out_view = vec3(vx, vy, gl_Position.w);
#ifdef MIRROR
    vec3 up = vec3(push.up_x, push.up_y, -push.up_z);
    vec3 image = out_view - 2.0 * (dot(out_view, up) - params.p[8].w) * up;
    gl_Position = vec4(image.x * push.p00, -image.y * push.p11, gl_Position.z - params.p[14].z * (image.z - out_view.z), image.z);
#endif
    out_uv = in_uv + vec2(push.uv_x, push.uv_y);
    out_sky = vec4(0.0);
    out_emit = 0.0;
    out_sun = vec2(0.0);
    if (in_sky < 0.0) {
        float packed_shade = -in_sky - 1.0;
        float occlusion = floor(packed_shade / 256.0);
        float shade = (packed_shade - occlusion * 256.0) / 255.0;
        occlusion /= 255.0;
        float sky = floor(in_brightness / 256.0);
        float block = in_brightness - sky * 256.0;
        if (params.p[0].x < 0.5) {
            out_light = vec3(max(max(shade * block / 240.0, 0.1), shade * sky / 240.0 * push.daylight));
        } else {
            vec2 uv = clamp(vec2(block, sky) / 256.0 + 0.5 / 16.0, 0.5 / 16.0, 15.5 / 16.0);
            vec3 map_light = textureLod(lightmap, uv, 0.0).rgb;
            out_light = shade * occlusion * map_light;
            if (params.p[12].y > 0.0) {
                out_emit = params.p[12].y * pow(clamp((block / 240.0 - params.p[12].x) / (1.0 - params.p[12].x), 0.0, 1.0), params.p[12].z);
            }
            if (params.p[1].x > 0.5) {
                vec3 sky_part = max(map_light - textureLod(lightmap, vec2(uv.x, 0.5 / 16.0), 0.0).rgb, vec3(0.0));
                float access = clamp((sky / 240.0 - params.p[9].x) / (params.p[9].y - params.p[9].x), 0.0, 1.0);
                out_sky = vec4(occlusion * sky_part * access * params.p[1].y, shade);
                out_sun = vec2(params.p[1].y, sky / 240.0);
            }
        }
    } else {
        out_light = vec3(max(in_brightness, in_sky * push.daylight));
    }
    out_mark = in_alpha == 0.99609375 ? 1.0 : 0.0;
    out_alpha = in_alpha == 0.99609375 ? 1.0 : in_alpha;
    out_tint = in_tint;
}
