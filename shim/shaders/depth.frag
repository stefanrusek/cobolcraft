#version 450
// Depth-only fragment shader (shim-abi §9, CC_PIPE_DEPTH; CC-0070): no colour output; a fragment whose texel alpha times the vertex
// alpha is under 0.1 is discarded, as the world shader discards it.
layout(set = 0, binding = 0) uniform sampler2D atlas;
layout(location = 0) in vec2 in_uv;
layout(location = 1) in float in_alpha;

void main() {
    if (texture(atlas, in_uv).a * in_alpha < 0.1) discard;
}
