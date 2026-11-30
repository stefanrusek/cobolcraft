*> The design values of the vibrant lighting mode (CC-0071). They are choices of this project for the first version of the mode, made
*> from no document (FR-001): every constant of the mode is here and nowhere else. VIBRANT-FRAME (shadow.cob) puts them into the
*> parameter block of the world shaders (shim-abi section 9, cc_vk_params).
*> The shadow map: the half extent of the square around the eye that it covers, in blocks (with the shim's 2048-texel target one texel is
*> 1/16 block), and the depth range each way along the light's direction, in blocks.
 78 VB-SHADOW-HALF          VALUE 64.
 78 VB-SHADOW-SIZE          VALUE 2048.
 78 VB-SHADOW-DEPTH         VALUE 256.
*> The depth bias of the shadow test, in texels of the map: a constant part and a part times the slope (the tangent of the angle between
*> the face normal and the light, at most VB-BIAS-SLOPE-MAX).
 78 VB-BIAS-CONST           VALUE 0.75.
 78 VB-BIAS-SLOPE           VALUE 1.75.
 78 VB-BIAS-SLOPE-MAX       VALUE 6.
*> The shadow fades out between this fraction of the half extent and the map's edge.
 78 VB-EDGE-FADE            VALUE 0.85.
*> The direct light fades in between these sines of the elevation of the sun or the moon; the moon's strength against the sun's.
 78 VB-FADE-LOW             VALUE 0.05.
 78 VB-FADE-HIGH            VALUE 0.25.
 78 VB-MOON-STRENGTH        VALUE 0.3.
*> The sky light of a face is split: the ambient part (what a shadow keeps) and the direct part (times the cosine between the face normal
*> and the light, times the shadow test): each a level and a tint (red, green, blue).
 78 VB-AMBIENT-LEVEL        VALUE 0.70.
 78 VB-AMBIENT-R            VALUE 0.80.
 78 VB-AMBIENT-G            VALUE 0.90.
 78 VB-AMBIENT-B            VALUE 1.00.
 78 VB-DIRECT-LEVEL         VALUE 0.85.
 78 VB-SUN-R                VALUE 1.00.
 78 VB-SUN-G                VALUE 0.90.
 78 VB-SUN-B                VALUE 0.70.
*> The ambient part depends on the face: a face that looks up gets the ambient part above (the sky's light), a face that looks down gets
*> the light from below (the ground's bounce: a level and a tint), a face between them the mix by (1 + the normal's upward component) / 2.
 78 VB-BOUNCE-LEVEL         VALUE 0.55.
 78 VB-BOUNCE-R             VALUE 1.00.
 78 VB-BOUNCE-G             VALUE 0.92.
 78 VB-BOUNCE-B             VALUE 0.80.
 78 VB-MOON-R               VALUE 0.80.
 78 VB-MOON-G               VALUE 0.88.
 78 VB-MOON-B               VALUE 1.00.
*> The direct part is not the plain cosine: it is min(1, cosine x VB-DIRECT-GAIN), so a face the light meets at more than about 24 degrees
*> is fully lit and the ground keeps its brightness while the sun is low.
 78 VB-DIRECT-GAIN          VALUE 2.5.
*> The sky light levels (of 15) between which a face counts as open to the sky (0 below the first, fully from the second).
 78 VB-SKY-LOW              VALUE 0.
 78 VB-SKY-HIGH             VALUE 15.
*> The HDR picture (the world is drawn into a float target; ambient + direct may exceed 1) and its way to the window: the exposure
*> (a factor), and the knee of the tone curve (a colour whose largest channel is up to the knee is kept; above it the colour is scaled
*> so that the largest channel x becomes knee + (1 - knee) x (1 - exp(-(x - knee) / (1 - knee))), which approaches 1).
 78 VB-EXPOSURE             VALUE 1.
 78 VB-TONE-KNEE            VALUE 0.75.
*> Bloom: what a colour channel exceeds the threshold by is spread around it and added back times the strength; the strength at full
*> daylight and with no daylight (between them by the daylight factor).
 78 VB-BLOOM-THRESHOLD      VALUE 0.9.
 78 VB-BLOOM-DAY            VALUE 0.12.
 78 VB-BLOOM-NIGHT          VALUE 0.60.
*> Emission: a lit face whose own block light is above VB-EMIT-LOW (of 15; a light source's faces carry its emission level, 12 section
*> 1.4) is drawn brighter by its colour x VB-EMIT-GAIN x ((level - low) / (15 - low)) to the power VB-EMIT-POWER.
 78 VB-EMIT-LOW             VALUE 13.
 78 VB-EMIT-GAIN            VALUE 1.
 78 VB-EMIT-POWER           VALUE 1.
