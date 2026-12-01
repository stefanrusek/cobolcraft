*> The design values of the vibrant lighting mode (CC-0071). They are choices of this project for the first version of the mode, made
*> from no document (FR-001): every constant of the mode is here and nowhere else. VIBRANT-FRAME (shadow.cob) puts them into the
*> parameter block of the world shaders (shim-abi section 9, cc_vk_params).
*> The shadow map: the half extent of the square around the eye that it covers, in blocks (with the shim's 2048-texel target one texel is
*> 1/16 block), and the depth range each way along the light's direction, in blocks.
 78 VB-SHADOW-HALF          VALUE 64.
 78 VB-SHADOW-SIZE          VALUE 2048.
 78 VB-SHADOW-DEPTH         VALUE 256.
*> The second shadow map (as many texels, the same depth range): the half extent of its square around the eye, in blocks. Inside the
*> first map the first decides (towards its edge it goes over to the second); beyond it the second does.
 78 VB-SHADOW-FAR-HALF      VALUE 128.
*> An entity outside the view keeps its place in the shadow pass while the view is within this many blocks of it along the light's way.
 78 VB-ENTITY-REACH         VALUE 64.
*> The shadow stands still (VIBRANT-FRAME): along the axis that turns with the sun the map's half extent is the half extent above x a
*> stretch x the light's height (the sine of its elevation); the stretch is a power of VB-SHADOW-STRETCH that stops growing at
*> VB-SHADOW-STRETCH-MAX, so a texel is a fixed part of a block of level ground between two changes of the stretch.
 78 VB-SHADOW-STRETCH       VALUE 1.41421356.
 78 VB-SHADOW-STRETCH-MAX   VALUE 64.
*> The depth bias of the shadow test: a constant part in texels of the map; a texel of the filter where the face's own plane is nearer
*> to the light than at the fragment is compared with the plane's depth there, times VB-BIAS-SLOPE; the plane's depth change from one
*> texel to the next counts as at most VB-BIAS-SLOPE-MAX texels.
 78 VB-BIAS-CONST           VALUE 0.75.
 78 VB-BIAS-SLOPE           VALUE 1.05.
 78 VB-BIAS-SLOPE-MAX       VALUE 50.
*> The shadow fades out between this fraction of the half extent and the map's edge.
 78 VB-EDGE-FADE            VALUE 0.85.
*> The direct light fades in between these sines of the elevation of the sun or the moon; the moon's strength against the sun's.
 78 VB-FADE-LOW             VALUE 0.02.
 78 VB-FADE-HIGH            VALUE 0.14.
 78 VB-MOON-STRENGTH        VALUE 0.12.
*> The light of a face under the sky: the ambient part (what a shadow keeps; it replaces the shade of the light map's sky part) and the
*> direct part (times the cosine between the face normal and the light, times the shadow test; not scaled by the light map): each a
*> level and a tint (red, green, blue).
 78 VB-AMBIENT-LEVEL        VALUE 0.66.
 78 VB-AMBIENT-R            VALUE 0.72.
 78 VB-AMBIENT-G            VALUE 0.84.
 78 VB-AMBIENT-B            VALUE 1.00.
 78 VB-DIRECT-LEVEL         VALUE 0.80.
 78 VB-SUN-R                VALUE 1.00.
 78 VB-SUN-G                VALUE 0.94.
 78 VB-SUN-B                VALUE 0.82.
*> The ambient part depends on the face: a face that looks up gets the ambient part above (the sky's light), a face that looks down gets
*> the light from below (the ground's bounce: a level and a tint), a face between them the mix by (1 + the normal's upward component) / 2.
 78 VB-BOUNCE-LEVEL         VALUE 0.60.
 78 VB-BOUNCE-R             VALUE 1.00.
 78 VB-BOUNCE-G             VALUE 0.92.
 78 VB-BOUNCE-B             VALUE 0.80.
 78 VB-MOON-R               VALUE 0.60.
 78 VB-MOON-G               VALUE 0.75.
 78 VB-MOON-B               VALUE 1.00.
*> The direct part is not the plain cosine: it is min(1, cosine x VB-DIRECT-GAIN), so a face the light meets at more than about 24 degrees
*> is fully lit and the ground keeps its brightness while the sun is low.
 78 VB-DIRECT-GAIN          VALUE 2.5.
*> The sky light levels (of 15) between which a face counts as open to the sky (0 below the first, fully from the second).
 78 VB-SKY-LOW              VALUE 0.
 78 VB-SKY-HIGH             VALUE 15.
*> Inside the shadow map the direct light does not depend on the sky light level beyond this level (of 15): the map decides; towards
*> the map's edge it goes over to the range above.
 78 VB-SUN-SKY              VALUE 3.
*> The HDR picture (the world is drawn into a float target; ambient + direct may exceed 1) and its way to the window: the exposure
*> (a factor), and the knee of the tone curve (a colour whose largest channel is up to the knee is kept; above it the colour is scaled
*> so that the largest channel x becomes knee + (1 - knee) x (1 - exp(-(x - knee) / (1 - knee))), which approaches 1).
 78 VB-EXPOSURE             VALUE 1.00.
 78 VB-TONE-KNEE            VALUE 0.85.
*> Before the tone curve the colour is moved away from its grey (luma 0.2126, 0.7152, 0.0722) by 1 + this.
 78 VB-SATURATION           VALUE 0.15.
*> Bloom: what a colour's largest channel exceeds the threshold by (the colour scaled to that, its hue kept) is spread around it and added back times the strength; the strength at full
*> daylight and with no daylight (between them by the daylight factor).
 78 VB-BLOOM-THRESHOLD      VALUE 1.
 78 VB-BLOOM-DAY            VALUE 0.15.
 78 VB-BLOOM-NIGHT          VALUE 0.60.
*> Emission: a lit face whose own block light is above VB-EMIT-LOW (of 15; a light source's faces carry its emission level, 12 section
*> 1.4) is drawn brighter by its colour x VB-EMIT-GAIN x ((level - low) / (15 - low)) to the power VB-EMIT-POWER.
 78 VB-EMIT-LOW             VALUE 13.
 78 VB-EMIT-GAIN            VALUE 3.
 78 VB-EMIT-POWER           VALUE 3.
*> The sun's light by its height (CC-0071): the tint is VB-SUN-* from the elevation sine VB-WARM-HIGH up, VB-GOLD-* at VB-WARM-LOW and
*> VB-HORIZON-* at the horizon, linear between them.
 78 VB-WARM-LOW             VALUE 0.22.
 78 VB-WARM-HIGH            VALUE 0.60.
 78 VB-GOLD-R               VALUE 1.00.
 78 VB-GOLD-G               VALUE 0.78.
 78 VB-GOLD-B               VALUE 0.45.
 78 VB-HORIZON-R            VALUE 1.00.
 78 VB-HORIZON-G            VALUE 0.60.
 78 VB-HORIZON-B            VALUE 0.25.
*> The gain of the cosine is VB-DIRECT-GAIN / max(elevation sine, VB-GAIN-FLOOR): the ground keeps direct light while the light is low,
*> so long shadows stay visible.
 78 VB-GAIN-FLOOR           VALUE 0.30.
*> Twilight: while the elevation sine of the sun is within VB-TWILIGHT-SPAN of the horizon (above or below), the ambient part goes
*> towards the twilight level and tint (fully at the horizon, linear).
 78 VB-TWILIGHT-SPAN        VALUE 0.30.
 78 VB-TWILIGHT-LEVEL       VALUE 0.95.
 78 VB-TWILIGHT-R           VALUE 1.00.
 78 VB-TWILIGHT-G           VALUE 0.90.
 78 VB-TWILIGHT-B           VALUE 0.78.
*> With the sun below the horizon the ambient part is the night's (level and tint), towards the twilight in the same way.
 78 VB-NIGHT-LEVEL          VALUE 0.90.
 78 VB-NIGHT-R              VALUE 0.70.
 78 VB-NIGHT-G              VALUE 0.82.
 78 VB-NIGHT-B              VALUE 1.00.
*> The factor on the sun's and the moon's sprite (disc and halo) in the HDR picture (1 in the other modes); the sun's sprite is also
*> tinted by its height: VB-DISC-LOW-* at the horizon and below, white from the elevation sine VB-WARM-HIGH, linear between them.
 78 VB-DISC-SUN             VALUE 1.4.
 78 VB-DISC-MOON            VALUE 0.85.
 78 VB-DISC-LOW-R           VALUE 1.00.
 78 VB-DISC-LOW-G           VALUE 0.92.
 78 VB-DISC-LOW-B           VALUE 0.75.
*> The glow of the sky round a low sun (sky-render.cob SKY-GLOW-MESH): a fan on the sphere of radius 100 round the eye whose centre
*> is the horizon point under the sun; it reaches VB-GLOW-WIDE degrees to each side along the horizon and VB-GLOW-TALL degrees up and
*> down, in VB-GLOW-RINGS rings of VB-GLOW-SEGS segments (SKY-GLOW-MESH's tables are sized for 8 and 32); the colour VB-GLOW-*, the
*> alpha VB-GLOW-ALPHA at the centre while the sun's elevation sine is VB-GLOW-PEAK, falling to 0 over VB-GLOW-ABOVE above it and
*> VB-GLOW-BELOW under it; at the share t of the way to the last ring the alpha is the centre's x (1 - t squared) squared.
 78 VB-GLOW-ALPHA           VALUE 0.70.
 78 VB-GLOW-PEAK            VALUE 0.05.
 78 VB-GLOW-ABOVE           VALUE 0.40.
 78 VB-GLOW-BELOW           VALUE 0.25.
 78 VB-GLOW-R               VALUE 1.00.
 78 VB-GLOW-G               VALUE 0.55.
 78 VB-GLOW-B               VALUE 0.22.
 78 VB-GLOW-WIDE            VALUE 70.
 78 VB-GLOW-TALL            VALUE 50.
 78 VB-GLOW-RINGS           VALUE 8.
 78 VB-GLOW-SEGS            VALUE 32.
*> The water reflections (CC-0071): a water face that looks up shows what a ray from the eye mirrored at it meets in the picture drawn
*> before the translucent faces (the shim's scene copy), followed for VB-WATER-REACH blocks; the face goes towards the mirrored colour
*> by VB-WATER-STRENGTH x (VB-WATER-F0 + (1 - VB-WATER-F0) x (1 - cosine between the look and the face's normal) to the power 5):
*> VB-WATER-F0 is the share at a straight look down.
 78 VB-WATER-STRENGTH       VALUE 1.00.
 78 VB-WATER-F0             VALUE 0.40.
 78 VB-WATER-REACH          VALUE 48.
*> The planar water mirror (CC-0071, thirteenth stage; mirror.cob): the world is drawn a second time, mirrored at one level plane, into
*> the shim's mirror target (cc_vk_mirror), and the level reflecting faces in that plane take their mirrored colour from it. The plane
*> is the height of most level reflecting quads of the translucent section meshes in view of the vibrant frame before, when it lies
*> under the eye. The pass draws the sections whose centre lies within VB-MIRROR-REACH blocks of the eye (level distance), that reach
*> above the plane and whose mirror image is in view.
 78 VB-MIRROR-REACH         VALUE 160.
*> The light in the air (CC-0071): along the first VB-AIR-REACH blocks of the way from the eye to a surface, the lit air adds the
*> direct light x strength x (VB-AIR-OPEN + (1 - VB-AIR-OPEN) x (1 - the way's lit share) cubed) x (1 + VB-AIR-FORWARD x (cosine of
*> the angle to the light, to the power 8)) x (1 - exp(-4 x lit length / VB-AIR-REACH)): a wholly lit way (open ground) keeps the
*> share VB-AIR-OPEN, a way that crosses a beam in a dark place shows it. The strength is VB-AIR-LOW with the light at the horizon and
*> VB-AIR-NOON with it overhead, between them by (1 - elevation sine) squared, and times VB-AIR-MOON for the moon. Haze: a surface is
*> mixed towards the fog colour by 1 - exp(-VB-HAZE-DENSITY x the lit share x its distance (at most VB-HAZE-REACH blocks)); the
*> density is scaled by min(1, the direct light's strength x VB-HAZE-FADE).
 78 VB-AIR-REACH            VALUE 48.
 78 VB-AIR-LOW              VALUE 1.80.
 78 VB-AIR-NOON             VALUE 0.70.
 78 VB-AIR-OPEN             VALUE 0.05.
 78 VB-AIR-FORWARD          VALUE 1.5.
 78 VB-AIR-MOON             VALUE 0.25.
 78 VB-HAZE-DENSITY         VALUE 0.0016.
 78 VB-HAZE-REACH           VALUE 256.
 78 VB-HAZE-FADE            VALUE 5.
