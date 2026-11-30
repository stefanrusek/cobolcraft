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
 78 VB-AMBIENT-LEVEL        VALUE 0.64.
 78 VB-AMBIENT-R            VALUE 0.86.
 78 VB-AMBIENT-G            VALUE 0.93.
 78 VB-AMBIENT-B            VALUE 1.00.
 78 VB-DIRECT-LEVEL         VALUE 0.52.
 78 VB-SUN-R                VALUE 1.00.
 78 VB-SUN-G                VALUE 0.86.
 78 VB-SUN-B                VALUE 0.63.
 78 VB-MOON-R               VALUE 0.80.
 78 VB-MOON-G               VALUE 0.88.
 78 VB-MOON-B               VALUE 1.00.
*> The direct part is not the plain cosine: it is min(1, cosine x VB-DIRECT-GAIN), so a face the light meets at more than about 24 degrees
*> is fully lit and the ground keeps its brightness while the sun is low.
 78 VB-DIRECT-GAIN          VALUE 2.5.
*> The sky light levels (of 15) between which a face counts as open to the sky (0 below the first, fully from the second).
 78 VB-SKY-LOW              VALUE 0.
 78 VB-SKY-HIGH             VALUE 15.
