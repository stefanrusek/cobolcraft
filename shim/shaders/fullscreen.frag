#version 450
// Fullscreen fragment shader (shim-abi §9, cc_vk_fullscreen and cc_vk_bloom; CC-0070, CC-0071). The first float of the push constant
// block is the kind of the draw:
// 0 a colour target of the extent of the pass (each pixel is the source's texel at the same place, unfiltered and unchanged);
// 1 a depth target (its depth at the texture coordinate as a grey with alpha 1);
// 2 the bloom chain's first step down: the average of the source over 4 x 4 texels (four linear taps one source texel from the centre,
//   texel size in floats 2 and 3), each channel min(max(c - threshold, 0), 16) (threshold = float 46 of the parameter block);
// 3 a step down: the same average, unchanged;
// 4 a step up: four linear taps one source texel from the centre, averaged (the pipeline adds it to the target);
// 5 the HDR target tone-mapped: c = (hdr + strength x bloom) x exposure, m its largest channel; the colour is c x curve(m) / m (the hue
//   is kept), curve(x) = x up to the knee k and k + (1 - k) x (1 - exp(-(x - k) / (1 - k))) above it; the bloom (set 1 binding 3, linear) only when float 4 is 1; floats 44 exposure,
//   45 knee, 47 strength of the parameter block; alpha 1.
layout(push_constant) uniform Push { float kind; float texel_x; float texel_y; float bloom; } push;
layout(set = 0, binding = 0) uniform sampler2D source;
layout(set = 1, binding = 1) uniform Params { vec4 p[16]; } params;
layout(set = 1, binding = 3) uniform sampler2D bloom_map;
layout(location = 0) in vec2 in_uv;
layout(location = 0) out vec4 out_colour;

vec3 four_taps() {
    vec2 d = vec2(push.texel_x, push.texel_y);
    return 0.25 * (texture(source, in_uv + d).rgb + texture(source, in_uv - d).rgb
        + texture(source, in_uv + vec2(d.x, -d.y)).rgb + texture(source, in_uv + vec2(-d.x, d.y)).rgb);
}

void main() {
    if (push.kind < 0.5) {
        out_colour = texelFetch(source, ivec2(gl_FragCoord.xy), 0);
    } else if (push.kind < 1.5) {
        out_colour = vec4(vec3(texture(source, in_uv).r), 1.0);
    } else if (push.kind < 2.5) {
        out_colour = vec4(min(max(four_taps() - params.p[11].z, 0.0), 16.0), 1.0);
    } else if (push.kind < 4.5) {
        out_colour = vec4(four_taps(), 1.0);
    } else {
        vec3 c = texelFetch(source, ivec2(gl_FragCoord.xy), 0).rgb;
        if (push.bloom > 0.5) c += params.p[11].w * texture(bloom_map, in_uv).rgb;
        c = max(c * params.p[11].x, 0.0);
        float k = params.p[11].y;
        float m = max(c.r, max(c.g, c.b));
        float over = k + (1.0 - k) * (1.0 - exp(-(m - k) / max(1.0 - k, 1e-4)));
        out_colour = vec4(m > k ? c * (over / m) : c, 1.0);
    }
}
