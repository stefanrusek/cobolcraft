#version 450
// Fullscreen vertex shader (shim-abi §9, cc_vk_fullscreen; CC-0070): one triangle that covers the target, made from the vertex index;
// no vertex buffer. The texture coordinate runs 0 to 1 over the target.
layout(location = 0) out vec2 out_uv;

void main() {
    out_uv = vec2((gl_VertexIndex << 1) & 2, gl_VertexIndex & 2);
    gl_Position = vec4(out_uv * 2.0 - 1.0, 0.0, 1.0);
}
