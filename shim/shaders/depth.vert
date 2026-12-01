#version 450
// Depth-only vertex shader (shim-abi §9, CC_PIPE_DEPTH; CC-0070): the 44-byte vertex of the world shaders and the same push constant
// block; only the position, the texture coordinate and the alpha multiplier are read. The matrix is that of the pass's view.
layout(push_constant) uniform Push { mat4 matrix; } push;
layout(location = 0) in vec3 in_position;
layout(location = 1) in vec2 in_uv;
layout(location = 3) in float in_alpha;
layout(location = 0) out vec2 out_uv;
layout(location = 1) out float out_alpha;

void main() {
    gl_Position = push.matrix * vec4(in_position, 1.0);
    out_uv = in_uv;
    out_alpha = in_alpha;
}
