#version 450
// The world fragment shader of the HDR pass (CC-0071, the vibrant mode): world.frag (the main pass) with the vibrant shading added.
// World fragment shader (shim-abi §9): the atlas sampled with the nearest-with-edge-blend of 12 §2.4
// (sampleNearest) through the bound sampler: crisp texels when a texel covers several screen pixels,
// the box-filtered mip sample when it is smaller than a pixel;
// colour = texel colour x tint x brightness, alpha = texel alpha x alpha multiplier; then the fog (12 section 3.3 include/fog.glsl):
// value(d, s, e) = 0 up to s, 1 from e, (d - s) / (e - s) between; colour = lerp(colour, fog rgb, value x fog strength).
layout(push_constant) uniform Push { mat4 matrix; float daylight; float fog_r; float fog_g; float fog_b; float fog_a; float fog_start; float fog_end; float p00; float p11; float up_x; float up_y; float up_z; float rd_start; float rd_end; } push;
layout(set = 0, binding = 0) uniform sampler2D atlas;
// CC-0070: the parameter block and the shadow target of the frame (set 1). The second float of the parameter block chooses a diagnostic
// view: 0 none (the colour above); 1 the face normal in view space (x right, y down, z into the picture; the unit normal towards the viewer,
// from the screen-space derivatives of the view position) as rgb = normal / 2 + 0.5; 2 the depth of the shadow target at the vertex's
// texture coordinate as a grey. Both diagnostic views write alpha 1 and no fog.
// CC-0071, the vibrant mode: where the vertex hands on a sky part (in_sky.rgb, the shade in in_sky.a), the light becomes
// light + emission (in_emit) + sky part x (ambient - shade) + in_sun.x x direct x min(max(N . L, 0) x p[1].z, 1) x mix(visibility x clamp(in_sun.y / p[9].w, 0, 1), sky access of in_sun.y, edge fade) (the direct light is not scaled by the light map; in_sun.y the vertex's sky level): N the face normal on the eye's side, L the direction towards the sun or
// the moon in view space (p[2].xyz), ambient p[3].rgb, direct p[4].rgb. The visibility is the shadow test: the view position through the
// matrix p[5] to p[8] into the shadow map's clip space; depth - bias (p[2].w + p[4].w x min(tan of the angle between N and L, p[9].z))
// against the map over 4 x 4 texels, weighted (1 - f, 1, 1, f) along each axis (f the position between texels), a 3 x 3 texel box filter that
// moves smoothly; it fades to 1 between p[3].w and 1 of the map's half extent, and is 1 outside the map. The ambient is
// mix(p[10].rgb, p[3].rgb, (1 + N . up) / 2), up the world's up direction in view space (the fog's). In the HDR pass the colour is stored
// as computed (it may exceed 1).
layout(set = 1, binding = 1) uniform Params { vec4 p[16]; } params;
layout(set = 1, binding = 2) uniform sampler2D shadow_map;
layout(location = 0) in vec2 in_uv;
layout(location = 1) in vec3 in_light;
layout(location = 2) in float in_alpha;
layout(location = 3) in vec3 in_tint;
layout(location = 4) in vec3 in_view;
layout(location = 5) in vec4 in_sky;
layout(location = 6) in float in_emit;
layout(location = 7) in vec2 in_sun;
layout(location = 0) out vec4 out_colour;

vec2 shadow_visibility(vec3 view, float nl) {
    vec4 clip = mat4(params.p[5], params.p[6], params.p[7], params.p[8]) * vec4(view, 1.0);
    float edge = max(abs(clip.x), abs(clip.y));
    if (edge >= 1.0 || clip.z <= 0.0 || clip.z >= 1.0) return vec2(1.0, 1.0);
    float slope = min(sqrt(max(1.0 - nl * nl, 0.0)) / max(nl, 1e-4), params.p[9].z);
    float reference = clip.z - params.p[2].w - params.p[4].w * slope;
    ivec2 size = textureSize(shadow_map, 0);
    vec2 t = (clip.xy * 0.5 + 0.5) * vec2(size) - 0.5;
    vec2 base = floor(t);
    vec2 f = t - base;
    float wx[4] = float[4](1.0 - f.x, 1.0, 1.0, f.x);
    float wy[4] = float[4](1.0 - f.y, 1.0, 1.0, f.y);
    float lit = 0.0;
    for (int j = 0; j < 4; j++) {
        for (int i = 0; i < 4; i++) {
            ivec2 at = clamp(ivec2(base) + ivec2(i - 1, j - 1), ivec2(0), size - 1);
            lit += texelFetch(shadow_map, at, 0).r >= reference ? wx[i] * wy[j] : 0.0;
        }
    }
    float start = params.p[3].w;
    return vec2(lit / 9.0, clamp((edge - start) / (1.0 - start), 0.0, 1.0));
}

void main() {
    vec2 pixel_size = 1.0 / vec2(textureSize(atlas, 0));
    vec2 dx = dFdx(in_uv);
    vec2 dy = dFdy(in_uv);
    vec2 texel_screen = max(sqrt(dx * dx + dy * dy), vec2(1e-9));
    vec2 t = in_uv / pixel_size;
    vec2 c = round(t) - 0.5;
    vec2 o = t - c;
    vec2 o2 = clamp((o - 0.5) * pixel_size / texel_screen + 0.5, 0.0, 1.0);
    vec4 texel = textureGrad(atlas, (c + o2) * pixel_size, dx, dy);
    // Cut-out: a texel with alpha under 0.1 is dropped on every pipeline, as the crumbling shader does (the transparent texels of an
    // entity skin or of its overlay layer, the empty corners of a block sprite).
    if (texel.a * in_alpha < 0.1) discard;
    float d = length(in_view);
    // The environment fog is spherical; the render-distance fog cylindrical: max(horizontal distance, |height|), the height being the
    // component of the view position along the world up direction.
    float h = dot(in_view, vec3(push.up_x, push.up_y, push.up_z));
    float cyl = max(sqrt(max(d * d - h * h, 0.0)), abs(h));
    float s1 = push.fog_start;
    float e1 = push.fog_end;
    float v1 = d <= s1 ? 0.0 : (d >= e1 ? 1.0 : (d - s1) / (e1 - s1));
    float s2 = push.rd_start;
    float e2 = push.rd_end;
    float v2 = cyl <= s2 ? 0.0 : (cyl >= e2 ? 1.0 : (cyl - s2) / (e2 - s2));
    vec3 normal = -normalize(cross(dFdx(in_view), dFdy(in_view)));
    vec3 light = in_light;
    if (in_emit > 0.0) light += in_emit; // only the vibrant mode hands on an emission: the other modes' light is in_light itself
    if (in_sun.x > 0.0) {
        // In the coordinates of the view position (z the depth into the picture) the face's side towards the eye is -normal.
        float nl = dot(-normal, params.p[2].xyz);
        float direct = 0.0;
        if (nl > 0.0) {
            vec2 seen = shadow_visibility(in_view, nl);
            float near = clamp(in_sun.y / params.p[9].w, 0.0, 1.0);
            float far = clamp((in_sun.y - params.p[9].x) / (params.p[9].y - params.p[9].x), 0.0, 1.0);
            direct = min(nl * params.p[1].z, 1.0) * mix(seen.x * near, far, seen.y);
        }
        // The ambient part by the face: the sky's (p[3]) on a face that looks up, the light from below (p[10]) on one that looks down.
        float up = dot(-normal, vec3(push.up_x, push.up_y, push.up_z));
        vec3 ambient = mix(params.p[10].rgb, params.p[3].rgb, clamp(up * 0.5 + 0.5, 0.0, 1.0));
        light += in_sky.rgb * (ambient - in_sky.a) + in_sun.x * params.p[4].rgb * direct;
    }
    vec3 colour = texel.rgb * in_tint * light;
    colour = mix(colour, vec3(push.fog_r, push.fog_g, push.fog_b), max(v1, v2) * push.fog_a);
    out_colour = vec4(colour, texel.a * in_alpha);
    if (params.p[0].y > 1.5) {
        out_colour = vec4(vec3(texture(shadow_map, in_uv).r), 1.0);
    } else if (params.p[0].y > 0.5) {
        out_colour = vec4(normal * 0.5 + 0.5, 1.0);
    }
}
