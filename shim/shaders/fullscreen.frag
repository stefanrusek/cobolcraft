#version 450
// Fullscreen fragment shader (shim-abi §9, cc_vk_fullscreen; CC-0070). The first float of the push constant block is the kind of the
// source: 0 a colour target of the extent of the pass (each pixel is the source's texel at the same place, unfiltered and unchanged),
// 1 a depth target (its depth at the texture coordinate as a grey with alpha 1).
layout(push_constant) uniform Push { float kind; } push;
layout(set = 0, binding = 0) uniform sampler2D source;
layout(location = 0) in vec2 in_uv;
layout(location = 0) out vec4 out_colour;

void main() {
    if (push.kind < 0.5) {
        out_colour = texelFetch(source, ivec2(gl_FragCoord.xy), 0);
    } else {
        out_colour = vec4(vec3(texture(source, in_uv).r), 1.0);
    }
}
