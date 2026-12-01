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
// matrix p[5] to p[8] into the shadow map's clip space; the map is read over 3 x 3 texels, weighted (1 - f, 1, f) along each axis (f
// the position between texels), a 2 x 2 texel box filter that moves smoothly. A texel is lit when its depth is not less than
// depth - bias (p[2].w) + min(0, what the face's own plane is nearer to the light at that texel than at the fragment) x p[4].w: the
// plane's depth change a texel comes from N and the matrix and is at most p[9].z texels of depth (CC-0071, seventh stage: a face the
// light meets at a grazing angle is not in its own shadow, and the bias does not grow with the angle). The visibility
// fades to 1 between p[3].w and 1 of the map's half extent, and is 1 outside the map. The ambient is
// mix(p[10].rgb, p[3].rgb, (1 + N . up) / 2), up the world's up direction in the view position's coordinates (the fog's with its z
// negated: see main). In the HDR pass the colour is stored
// as computed (it may exceed 1).
// The second shadow map (CC-0071; set 1 binding 4, cc_vk_shadow_cascade) while p[1].w is above 0: inside the first map the first
// decides, going over to the second between p[3].w of the first map's half extent and its edge; outside it the second decides, and the
// fade to 1 is at the second map's edge.
// The water reflections (CC-0071; set 1 binding 5, cc_vk_scene) while p[5].w (the strength) is above 0: on a marked face (in_mark;
// world.vert) whose side towards the eye looks up by more than 0.5, the ray from the eye mirrored at the face is followed through the
// scene copy (rgb the HDR colour before the translucent draws, alpha the view depth): 32 steps to p[7].w blocks, step k at
// (k / 32) squared of it; a step counts as a hit where the copy's depth is in front of the ray's point by no more than the step's
// depth + 0.5; five halvings between the last two points place it. The mirrored colour is the copy's colour at the hit; with no hit
// the copy's colour at the ray's last point (what lies behind the ray's end: the sky); the fog colour where the ray leaves the
// picture, and the mix towards it over the last eighth of the picture's half extent. The face's colour and alpha go towards the
// mirrored colour and 1 by p[5].w x (p[6].w + (1 - p[6].w) x (1 - cosine between the look and the face's normal) to the power 5).
// p[5].w, p[6].w and p[7].w are not part of the shadow matrix: its fourth row is (0, 0, 0, 1) and no reader uses it.
// The planar mirror (CC-0071; set 1 binding 6, cc_vk_mirror) while p[8].w (the height of the mirror's plane from the eye along the
// world's up direction) is negative: a marked face that looks up and lies within 0.02 of that plane takes its mirrored colour from
// the mirror target at the fragment's own place in the window, upside down (the target holds the world mirrored at the plane, drawn
// upside down); every other marked face follows the ray through the scene copy as above. p[8].w is not part of the shadow matrix
// either (1 while the frame has no plane).
// Compiled with MIRROR (the mirror pass's world shader): in_view is the fragment's own place in the world (world.vert); a fragment
// less than 0.01 above the plane is dropped; the fog is taken over the mirrored way (the view position of the mirror image); marked
// faces are drawn as unmarked ones.
layout(set = 1, binding = 1) uniform Params { vec4 p[16]; } params;
layout(set = 1, binding = 6) uniform sampler2D mirror;
layout(set = 1, binding = 2) uniform sampler2D shadow_map;
layout(set = 1, binding = 4) uniform sampler2D shadow_far;
layout(set = 1, binding = 5) uniform sampler2D scene;
layout(location = 0) in vec2 in_uv;
layout(location = 1) in vec3 in_light;
layout(location = 2) in float in_alpha;
layout(location = 3) in vec3 in_tint;
layout(location = 4) in vec3 in_view;
layout(location = 5) in vec4 in_sky;
layout(location = 6) in float in_emit;
layout(location = 7) in vec2 in_sun;
layout(location = 8) in float in_mark;
layout(location = 0) out vec4 out_colour;

// The share of the 3 x 3 texels round `clip` of `map` that are lit (see the head of the file); `slope` the face's plane in texels of
// depth a texel along each axis, `texel_depth` the depth of a texel's length along each axis (the map's two axes may have different
// half extents: CC-0071, eighth stage).
float map_lit(sampler2D map, vec3 clip, vec2 slope, vec2 texel_depth) {
    ivec2 size = textureSize(map, 0);
    vec2 plane = slope * texel_depth * params.p[4].w;
    float reference = clip.z - params.p[2].w;
    vec2 s = (clip.xy * 0.5 + 0.5) * vec2(size);
    vec2 base = floor(s - 1.0);
    vec2 f = s - 1.0 - base;
    float wx[3] = float[3](1.0 - f.x, 1.0, f.x);
    float wy[3] = float[3](1.0 - f.y, 1.0, f.y);
    float lit = 0.0;
    for (int j = 0; j < 3; j++) {
        for (int i = 0; i < 3; i++) {
            vec2 at = base + vec2(i, j);
            float nearer = min(dot(plane, at + 0.5 - s), 0.0);
            lit += texelFetch(map, clamp(ivec2(at), ivec2(0), size - 1), 0).r >= reference + nearer ? wx[i] * wy[j] : 0.0;
        }
    }
    return lit / 4.0;
}

vec2 shadow_visibility(vec3 view, vec3 n, float nl) {
    mat4 to_map = mat4(params.p[5], params.p[6], params.p[7], params.p[8]);
    vec3 clip = (to_map * vec4(view, 1.0)).xyz;
    if (clip.z <= 0.0 || clip.z >= 1.0) return vec2(1.0, 1.0);
    // The face's plane in the map: its depth changes by `slope` texels of depth from one texel to the next (the map's axes are at
    // right angles: rows 1 to 3 of the matrix are the gradients of the map's x, y and depth; each axis has its own length).
    vec3 r1 = vec3(to_map[0][0], to_map[1][0], to_map[2][0]);
    vec3 r2 = vec3(to_map[0][1], to_map[1][1], to_map[2][1]);
    vec2 l = vec2(length(r1), length(r2));
    vec2 texel_depth = 2.0 / float(textureSize(shadow_map, 0).x) * length(vec3(to_map[0][2], to_map[1][2], to_map[2][2])) / l;
    vec2 slope = vec2(dot(n, r1), dot(n, r2)) / (l * max(nl, 1e-4));
    slope *= min(1.0, params.p[9].z / max(length(slope), 1e-6));
    float start = params.p[3].w;
    float edge = max(abs(clip.x), abs(clip.y));
    float scale = params.p[1].w;
    if (scale <= 0.0) {
        if (edge >= 1.0) return vec2(1.0, 1.0);
        return vec2(map_lit(shadow_map, clip, slope, texel_depth), clamp((edge - start) / (1.0 - start), 0.0, 1.0));
    }
    // The second map (CC-0071): the first map's clip coordinates x p[1].w + p[0].zw; a texel of it is 1 / p[1].w of the first's.
    vec3 far_clip = vec3(clip.xy * scale + params.p[0].zw, clip.z);
    float far_edge = max(abs(far_clip.x), abs(far_clip.y));
    float far_lit = far_edge < 1.0 ? map_lit(shadow_far, far_clip, slope, texel_depth / scale) : 1.0;
    float far_fade = clamp((far_edge - start) / (1.0 - start), 0.0, 1.0);
    if (edge >= 1.0) return vec2(far_lit, far_fade);
    return vec2(mix(map_lit(shadow_map, clip, slope, texel_depth), far_lit, clamp((edge - start) / (1.0 - start), 0.0, 1.0)), far_fade);
}

// Where the ray's point `at` (view space) lies in the scene copy, and whether it is inside the picture.
bool scene_uv(vec3 at, out vec2 uv) {
    if (at.z <= 0.05) return false;
    vec2 ndc = vec2(at.x * push.p00, at.y * push.p11) / at.z;
    uv = ndc * 0.5 + 0.5;
    return max(abs(ndc.x), abs(ndc.y)) < 1.0;
}

// The mirrored colour of the face at `view` with the unit normal `n` towards the eye (see the head of the file).
vec3 mirrored(vec3 view, vec3 n) {
    vec3 fog = vec3(push.fog_r, push.fog_g, push.fog_b);
    vec3 r = reflect(normalize(view), n);
    vec3 before = view;
    vec2 uv = vec2(0.0);
    for (int k = 1; k <= 32; k++) {
        vec3 at = view + r * (params.p[7].w * float(k * k) / 1024.0);
        if (!scene_uv(at, uv)) return fog;
        float behind = at.z - textureLod(scene, uv, 0.0).a;
        if (behind > 0.0 && behind <= abs(at.z - before.z) + 0.5) {
            vec3 lo = before;
            vec3 hi = at;
            for (int h = 0; h < 5; h++) {
                vec3 mid = (lo + hi) * 0.5;
                vec2 mid_uv;
                scene_uv(mid, mid_uv);
                if (mid.z > textureLod(scene, mid_uv, 0.0).a) hi = mid; else lo = mid;
            }
            scene_uv(hi, uv);
            break;
        }
        before = at;
    }
    vec2 edge = abs(uv * 2.0 - 1.0);
    return mix(fog, textureLod(scene, uv, 0.0).rgb, clamp((1.0 - max(edge.x, edge.y)) * 8.0, 0.0, 1.0));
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
    vec3 fog_view = in_view;
#ifdef MIRROR
    float above = dot(in_view, vec3(push.up_x, push.up_y, -push.up_z)) - params.p[8].w;
    if (above < 0.01) discard;
    fog_view = in_view - 2.0 * above * vec3(push.up_x, push.up_y, -push.up_z);
#endif
    float d = length(fog_view);
    // The environment fog is spherical; the render-distance fog cylindrical: max(horizontal distance, |height|), the height being the
    // component of the view position along the world up direction.
    float h = dot(fog_view, vec3(push.up_x, push.up_y, push.up_z));
    float cyl = max(sqrt(max(d * d - h * h, 0.0)), abs(h));
    float s1 = push.fog_start;
    float e1 = push.fog_end;
    float v1 = d <= s1 ? 0.0 : (d >= e1 ? 1.0 : (d - s1) / (e1 - s1));
    float s2 = push.rd_start;
    float e2 = push.rd_end;
    float v2 = cyl <= s2 ? 0.0 : (cyl >= e2 ? 1.0 : (cyl - s2) / (e2 - s2));
    vec3 normal = -normalize(cross(dFdx(in_view), dFdy(in_view)));
    // The world's up direction in the coordinates of the view position (x right, y up, z the depth into the picture). The fog's up
    // direction (push.up_x, up_y, up_z) is the view matrix's second column, whose third row is that of -forward: its z has the other
    // sign (CC-0071, twelfth stage: with the fog's vector as it is, a face that looks up gave cosine(2 x pitch) here, and the water
    // stopped mirroring at a pitch of 30 degrees).
    vec3 world_up = vec3(push.up_x, push.up_y, -push.up_z);
    vec3 light = in_light;
    if (in_emit > 0.0) light += in_emit; // only the vibrant mode hands on an emission: the other modes' light is in_light itself
    if (in_sun.x > 0.0) {
        // In the coordinates of the view position (z the depth into the picture) the face's side towards the eye is -normal.
        float nl = dot(-normal, params.p[2].xyz);
        float direct = 0.0;
        if (nl > 0.0) {
            vec2 seen = shadow_visibility(in_view, -normal, nl);
            float near = clamp(in_sun.y / params.p[9].w, 0.0, 1.0);
            float far = clamp((in_sun.y - params.p[9].x) / (params.p[9].y - params.p[9].x), 0.0, 1.0);
            direct = min(nl * params.p[1].z, 1.0) * mix(seen.x * near, far, seen.y);
        }
        // The ambient part by the face: the sky's (p[3]) on a face that looks up, the light from below (p[10]) on one that looks down.
        float up = dot(-normal, world_up);
        vec3 ambient = mix(params.p[10].rgb, params.p[3].rgb, clamp(up * 0.5 + 0.5, 0.0, 1.0));
        light += in_sky.rgb * (ambient - in_sky.a) + in_sun.x * params.p[4].rgb * direct;
    }
    vec3 colour = texel.rgb * in_tint * light;
    float alpha = texel.a * in_alpha;
#ifndef MIRROR
    if (in_mark > 0.5 && params.p[5].w > 0.0) {
        vec3 n = dot(normal, in_view) > 0.0 ? -normal : normal; // towards the eye
        if (dot(n, world_up) > 0.5) {
            float share = params.p[5].w * (params.p[6].w + (1.0 - params.p[6].w) * pow(1.0 - max(dot(-normalize(in_view), n), 0.0), 5.0));
            vec3 image;
            if (params.p[8].w < 0.0 && abs(dot(in_view, world_up) - params.p[8].w) < 0.02) {
                vec2 at = gl_FragCoord.xy / vec2(textureSize(scene, 0));
                image = textureLod(mirror, vec2(at.x, 1.0 - at.y), 0.0).rgb;
            } else {
                image = mirrored(in_view, n);
            }
            colour = mix(colour, image, share);
            alpha = mix(alpha, 1.0, share);
        }
    }
#endif
    colour = mix(colour, vec3(push.fog_r, push.fog_g, push.fog_b), max(v1, v2) * push.fog_a);
    out_colour = vec4(colour, alpha);
    if (params.p[0].y > 1.5) {
        out_colour = vec4(vec3(texture(shadow_map, in_uv).r), 1.0);
    } else if (params.p[0].y > 0.5) {
        out_colour = vec4(normal * 0.5 + 0.5, 1.0);
    }
}
