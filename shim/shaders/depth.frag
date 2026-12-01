#version 450
// Depth-only fragment shader (shim-abi §9, CC_PIPE_DEPTH; CC-0070): no colour output; a fragment whose texel alpha times the vertex
// alpha is under 0.1 is discarded, as the world shader discards it. The texel is that of the atlas's base level (CC-0071): in a
// smaller level the alpha is the mean of the texels under it, and a cut-out face (a sapling, bamboo leaves) would cast the shadow of
// its whole quad.
layout(set = 0, binding = 0) uniform sampler2D atlas;
layout(location = 0) in vec2 in_uv;
layout(location = 1) in float in_alpha;

void main() {
    if (textureLod(atlas, in_uv, 0.0).a * in_alpha < 0.1) discard;
}
