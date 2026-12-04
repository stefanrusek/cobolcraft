#version 450
// Fullscreen fragment shader (shim-abi §9, cc_vk_fullscreen and cc_vk_bloom; CC-0070, CC-0071). The first float of the push constant
// block is the kind of the draw:
// 0 a colour target of the extent of the pass (each pixel is the source's texel at the same place, unfiltered and unchanged);
// 1 a depth target (its depth at the texture coordinate as a grey with alpha 1);
// 2 the bloom chain's first step down: the average of the source over 4 x 4 texels (four linear taps one source texel from the centre,
//   texel size in floats 2 and 3) scaled by min(max(m - threshold, 0), 16) / m, m its largest channel (threshold = float 46 of the
//   parameter block): what is spread keeps the colour's hue;
// 3 a step down: the same average, unchanged;
// 4 a step up: four linear taps one source texel from the centre, averaged (the pipeline adds it to the target);
// 5 the HDR target tone-mapped: c = (hdr + strength x bloom) x exposure, moved away from its grey (luma) by 1 + float 51, m its largest channel; the colour is c x curve(m) / m (the hue
//   is kept), curve(x) = x up to the knee k and k + (1 - k) x (1 - exp(-(x - k) / (1 - k))) above it; the bloom (set 1 binding 3, linear) only when float 4 is 1; floats 44 exposure,
//   45 knee, 47 strength of the parameter block; alpha 1;
// 6 the light in the air (CC-0071, cc_vk_volume; the source is the frame's depth target): the view position of the pixel from its depth
//   (w = float 59 / (depth + float 58), x = ndc x w / float 56, y = ndc y w / float 57), the ray from the eye to it cut at float 55
//   blocks, 24 steps along it (the first moved by a per-pixel fraction of a step), each lit when its place in the shadow map (the matrix
//   p[5] to p[8], constant bias p[2].w) is not behind the map's depth or outside the map; lit = the lit share. rgb = direct light
//   (p[4].rgb) x float 52 x (1 + float 53 x max(cos of the angle between the ray and the light, 0) to the power 8) x (1 - exp(-4 x lit
//   x ray length / float 55)) x (float 43 + (1 - float 43) x (1 - lit) cubed) + haze colour (floats 60 to 62) x (1 - t), alpha = t = exp(-float 54 x lit x min(distance, float 63)) (t = 1 where the
//   depth is 1: the sky);
// 7 the light in the air added to the HDR target: the average of four linear taps of the source one source texel from the centre,
//   alpha too (the pipeline writes source rgb + target x source alpha).
// 8 the scene copy's depth (CC-0071, cc_vk_scene; the source is the frame's depth target): rgb 0, alpha the view depth
//   float 59 / (depth + float 58);
// 9 the scene copy's colour (the source is the HDR target): its rgb, alpha 0 (the adding pipeline then keeps the target's alpha).
layout(push_constant) uniform Push { float kind; float texel_x; float texel_y; float bloom; } push;
layout(set = 0, binding = 0) uniform sampler2D source;
layout(set = 1, binding = 1) uniform Params { vec4 p[16]; } params;
layout(set = 1, binding = 2) uniform sampler2D shadow_map;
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
        vec3 c = four_taps();
        float m = max(c.r, max(c.g, c.b));
        out_colour = vec4(c * (min(max(m - params.p[11].z, 0.0), 16.0) / max(m, 1e-4)), 1.0);
    } else if (push.kind < 4.5) {
        out_colour = vec4(four_taps(), 1.0);
    } else if (push.kind > 8.5) {
        out_colour = vec4(texelFetch(source, ivec2(gl_FragCoord.xy), 0).rgb, 0.0);
    } else if (push.kind > 7.5) {
        out_colour = vec4(0.0, 0.0, 0.0, params.p[14].w / (texelFetch(source, ivec2(gl_FragCoord.xy), 0).r + params.p[14].z));
    } else if (push.kind > 6.5) {
        vec2 d = vec2(push.texel_x, push.texel_y);
        out_colour = 0.25 * (texture(source, in_uv + d) + texture(source, in_uv - d)
            + texture(source, in_uv + vec2(d.x, -d.y)) + texture(source, in_uv + vec2(-d.x, d.y)));
    } else if (push.kind > 5.5) {
        float depth = texture(source, in_uv).r;
        float w = params.p[14].w / (depth + params.p[14].z);
        vec2 ndc = in_uv * 2.0 - 1.0;
        vec3 view = vec3(ndc.x * w / params.p[14].x, ndc.y * w / params.p[14].y, w);
        float dist = length(view);
        vec3 ray = view / dist;
        float reach = min(dist, params.p[13].w);
        mat4 to_map = mat4(params.p[5], params.p[6], params.p[7], params.p[8]);
        vec4 from = to_map * vec4(0.0, 0.0, 0.0, 1.0);
        vec4 to = to_map * vec4(ray * reach, 1.0);
        float jitter = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
        float lit = 0.0;
        for (int i = 0; i < 24; i++) {
            vec4 c = mix(from, to, (float(i) + jitter) / 24.0);
            bool inside = max(abs(c.x), abs(c.y)) < 1.0 && c.z > 0.0 && c.z < 1.0;
            lit += !inside || texture(shadow_map, c.xy * 0.5 + 0.5).r >= c.z - params.p[2].w ? 1.0 / 24.0 : 0.0;
        }
        float forward = pow(max(dot(ray, params.p[2].xyz), 0.0), 8.0);
        float beam = params.p[10].w + (1.0 - params.p[10].w) * (1.0 - lit) * (1.0 - lit) * (1.0 - lit);
        float scatter = params.p[13].x * beam * (1.0 + params.p[13].y * forward) * (1.0 - exp(-4.0 * lit * reach / params.p[13].w));
        float t = depth >= 1.0 ? 1.0 : exp(-params.p[13].z * lit * min(dist, params.p[15].w));
        out_colour = vec4(params.p[4].rgb * scatter + params.p[15].rgb * (1.0 - t), t);
    } else {
        vec3 c = texelFetch(source, ivec2(gl_FragCoord.xy), 0).rgb;
        if (push.bloom > 0.5) c += params.p[11].w * texture(bloom_map, in_uv).rgb;
        c = max(c * params.p[11].x, 0.0);
        c = max(mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, 1.0 + params.p[12].w), 0.0);
        float k = params.p[11].y;
        float m = max(c.r, max(c.g, c.b));
        float over = k + (1.0 - k) * (1.0 - exp(-(m - k) / max(1.0 - k, 1e-4)));
        out_colour = vec4(m > k ? c * (over / m) : c, 1.0);
    }
}
