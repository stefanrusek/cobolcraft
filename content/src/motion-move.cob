*> The collision step of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 3; docs/protocol/51
*> sections 6 and 6.1, 53 section 5, 59 section 8). The collision programs were moved from client/src/physics.cob with unchanged behaviour
*> (plan "Execution mode", Foundational); MOTION-MOVE has the order of 59 section 8.1. Every cell is read through the cell program of the world access (CTMWORLD.cpy) and
*> BSH-COLL-AT (block-movement.cob) with the collision context MW-CONTEXT, which MOTION-MOVE fills from the motion state before it queries (the feet y, the fall distance, shift as descending, the leather boots; 59 section 10.6); the no-clip direction stays the caller's.
*>   MOTION-MOVE USING motion state (CTMOTION.cpy), world access, requested vector (3 FLOAT-LONG: x, y, z), mover kind (BINARY-LONG,
*>     MO-KIND-*): the move step in the order of 59 section 8.1. Step 1: a spectator adds the movement to its position, all collision
*>     flags clear. Step 3: a stuck multiplier of squared length above 1.0E-7 multiplies the request (not a piston's), is cleared and
*>     sets the velocity to 0. Step 5: the collision of 51 section 6.1: the vertical component, then the horizontal ones in its axis
*>     order and, when stopped on the ground, not flying and in no fluid, the step-up (MOTION-STEP-UP); MO-MOVE-X, -Y, -Z the collided
*>     movement. Step 8: MO-HCOLL when requested and collided x or z differ by 9.999999747378752E-6 or more, MO-VCOLL when
*>     requested and collided y differ, MO-ON-GROUND that with a requested y under 0 (also for a requested y of 0; not for a
*>     replayed move), then the supporting block (MOTION-SUPPORT). Step 10: the landing output (MO-LANDED, MO-LAND-DISTANCE,
*>     MO-LAND-STATE the state of the legacy cell) for a move stopped from below while not flying. Step 11: restitution (8.2) when
*>     (requested y not 0 and MO-VCOLL) or MO-HCOLL: a collided horizontal axis gets speed 0, a vertical collision MOTION-BOUNCE.
*>     Step 13: MO-VX and MO-VZ times the block speed factor (MOTION-SPEED-FACTOR) while not flying. Step 4, the edge rule
*>     (53 section 5.1): for the mover kinds "own" and "replayed" (the server's replay of Move Player is clamped too), with MO-SHIFT, not flying, a requested y of at most 0 and the Player above
*>     ground (on the ground, or a fall distance below 0.6 and no fall of 0.6 less that distance straight down), MOTION-BACKOFF
*>     reduces the requested x and z. Step 9: MO-MINOR, the minor horizontal collision of 59 section 5.4 from the collided
*>     movement and the impulses MO-STRAFE and MO-FORWARD, 0 without a horizontal collision.
*>   MOTION-SUPPORT, MOTION-SUPPORT-FIND: the main supporting block (30 part 8 section 14.1.3). MOTION-ON-POS: the legacy cell and
*>     the below-affecting cell. MOTION-CELL-STATE: the state of a cell. MOTION-SPEED-FACTOR: 59 section 8.3. MOTION-GRAVITY: the
*>     effective gravity.
*>   MOTION-AXIS, MOTION-HORIZONTAL, MOTION-STEP-UP, MOTION-COLLIDES, MOTION-COLLIDES-BOX, MOTION-CAN-FALL, MOTION-BACKOFF: the
*>     programs PHYS-MOVE, PHYS-HORIZONTAL, PHYS-STEP-UP, PHYS-COLLIDES, PHYS-COLLIDES-BOX and PHYS-BACKOFF of the client.
*>   MOTION-CELL-SHAPE: the collision shape and the model offset of a cell (PHYS-CELL-SHAPE and PHYS-CELL-OFFSET of the client).
*>   MOTION-POSE-BOX, MOTION-STAND-BOX, MOTION-EYE: the box and the eye height of a pose (docs/protocol/53 sections 1 and 2.1).
*>   MOTION-BOUNCE: the vertical restitution of 59 section 8.2. LV-RESTITUTE: moved unchanged from core/src/fall-rules.cob.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-MOVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-AXIS                BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-HC                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-BELOW               BINARY-LONG.
 01 WS-WHICH               BINARY-LONG.
 01 WS-LX                  BINARY-LONG.
 01 WS-LY                  BINARY-LONG.
 01 WS-LZ                  BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-MOVED               FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-SY                  FLOAT-LONG.
 01 WS-SZ                  FLOAT-LONG.
 01 WS-STEPPED             BINARY-LONG.
 01 WS-STUCK               FLOAT-LONG.
 01 WS-CLIP-VECTOR.
    05 WS-CLIP-M           FLOAT-LONG OCCURS 3 TIMES.
 01 WS-CLIP-HIT            BINARY-LONG.
 01 WS-FALL-F              FLOAT-SHORT.
 01 WS-DIFF                FLOAT-LONG.
 01 WS-FACTOR              FLOAT-LONG.
*> Requested and collided x or z that differ by less count as equal (59 section 8.1 step 8).
 01 WS-TOLERANCE           FLOAT-LONG VALUE 0.000009999999747378752.
*> The edge rule (53 section 5): the step height H.
 01 WS-H                   FLOAT-LONG VALUE 0.6.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-ZERO2               FLOAT-LONG VALUE 0.
 01 WS-REACH               FLOAT-LONG.
 01 WS-ABOVE               BINARY-LONG.
 01 WS-FALL                BINARY-LONG.
 01 WS-FROMS.
    05 WS-FROM             FLOAT-LONG OCCURS 3 TIMES.
*> The minor horizontal collision (59 section 5.4): 8 degrees in radians.
 01 WS-MINOR-ANGLE         FLOAT-LONG VALUE 0.13962633907794952.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-IX                  FLOAT-LONG.
 01 WS-IZ                  FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 01 WS-M2                  FLOAT-LONG.
 01 WS-QUOT                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-VECTOR.
    05 L-V                 FLOAT-LONG OCCURS 3 TIMES.
 01 L-KIND                 BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-VECTOR L-KIND.
     MOVE MO-Y TO MWC-FEET-Y
     MOVE MO-FALL-DISTANCE TO MWC-FALL-DISTANCE
     MOVE MO-SHIFT TO MWC-DESCENDING
     MOVE MO-SNOW-BOOTS TO MWC-SNOW-WALKER
     MOVE L-V(1) TO WS-DX
     MOVE L-V(2) TO WS-DY
     MOVE L-V(3) TO WS-DZ
*>   A piston's move is limited first (30 part 3 section 8.3): a movement of squared length above 1.0E-7 keeps its first non-zero
*>   axis of x, y, z only, by as much as that axis's accumulator can still change within -0.51 to 0.51 in this game tick; a
*>   change of at most 9.999999747378752E-6 is no movement and the move returns without moving.
     IF L-KIND = MO-KIND-PISTON AND MO-SPECTATOR = 0
         COMPUTE WS-M2 = WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ
         IF WS-M2 > 0.0000001
             EVALUATE TRUE
                 WHEN WS-DX NOT = 0
                     COMPUTE WS-D2 = FUNCTION MAX(-0.51, FUNCTION MIN(0.51, MO-PISTON-X + WS-DX))
                     COMPUTE WS-DX = WS-D2 - MO-PISTON-X
                     MOVE WS-D2 TO MO-PISTON-X
                     MOVE WS-DX TO WS-QUOT
                     MOVE 0 TO WS-DY WS-DZ
                 WHEN WS-DY NOT = 0
                     COMPUTE WS-D2 = FUNCTION MAX(-0.51, FUNCTION MIN(0.51, MO-PISTON-Y + WS-DY))
                     COMPUTE WS-DY = WS-D2 - MO-PISTON-Y
                     MOVE WS-D2 TO MO-PISTON-Y
                     MOVE WS-DY TO WS-QUOT
                     MOVE 0 TO WS-DZ
                 WHEN OTHER
                     COMPUTE WS-D2 = FUNCTION MAX(-0.51, FUNCTION MIN(0.51, MO-PISTON-Z + WS-DZ))
                     COMPUTE WS-DZ = WS-D2 - MO-PISTON-Z
                     MOVE WS-D2 TO MO-PISTON-Z
                     MOVE WS-DZ TO WS-QUOT
             END-EVALUATE
             COMPUTE WS-DIFF = FUNCTION ABS(WS-QUOT) - WS-TOLERANCE
             IF WS-DIFF <= 0
                 MOVE 0 TO MO-MOVE-X MO-MOVE-Y MO-MOVE-Z
                 GOBACK
             END-IF
         END-IF
     END-IF
     MOVE 0 TO MO-MOVE-X MO-MOVE-Y MO-MOVE-Z MO-HCOLL MO-VCOLL MO-MINOR MO-LANDED MO-LAND-DISTANCE MO-LAND-STATE
*>   Step 1: no-physics.
     IF MO-SPECTATOR = 1
         COMPUTE MO-X = MO-X + WS-DX
         COMPUTE MO-Y = MO-Y + WS-DY
         COMPUTE MO-Z = MO-Z + WS-DZ
         MOVE WS-DX TO MO-MOVE-X
         MOVE WS-DY TO MO-MOVE-Y
         MOVE WS-DZ TO MO-MOVE-Z
         GOBACK
     END-IF
*>   Step 3: the stuck multiplier.
     COMPUTE WS-STUCK = MO-STUCK-X * MO-STUCK-X + MO-STUCK-Y * MO-STUCK-Y + MO-STUCK-Z * MO-STUCK-Z
     IF WS-STUCK > 0.0000001
*>       A piston move is not scaled; it consumes the multiplier and zeroes the velocity like any other (59 section 10.5).
         IF L-KIND NOT = MO-KIND-PISTON
             COMPUTE WS-DX = WS-DX * MO-STUCK-X
             COMPUTE WS-DY = WS-DY * MO-STUCK-Y
             COMPUTE WS-DZ = WS-DZ * MO-STUCK-Z
         END-IF
         MOVE 0 TO MO-STUCK-X MO-STUCK-Y MO-STUCK-Z MO-VX MO-VY MO-VZ
     END-IF
*>   Step 4: the edge rule changes the requested movement only.
     IF (L-KIND = MO-KIND-OWN OR L-KIND = MO-KIND-REPLAYED) AND MO-SHIFT = 1 AND MO-FLYING = 0 AND WS-DY <= 0
         MOVE MO-ON-GROUND TO WS-ABOVE
         COMPUTE WS-REACH = WS-H - MO-FALL-DISTANCE
         IF WS-ABOVE = 0 AND WS-REACH > 0
             CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD WS-ZERO WS-ZERO2 WS-REACH WS-FALL
             COMPUTE WS-ABOVE = 1 - WS-FALL
         END-IF
         IF WS-ABOVE = 1
             CALL "MOTION-BACKOFF" USING MO-STATE MW-WORLD WS-DX WS-DZ
         END-IF
     END-IF
*>   Step 5: the collision with the step-up. A component of exactly 0 is not moved; an axis that was not stopped reports the requested
*>   distance itself, a stopped axis and a stepped move the distance covered.
     MOVE MO-X TO WS-SX
     MOVE MO-Y TO WS-SY
     MOVE MO-Z TO WS-SZ
     MOVE 0 TO WS-BY WS-BX WS-BZ WS-STEPPED
     MOVE MO-X TO WS-FROM(1)
     MOVE MO-Y TO WS-FROM(2)
     MOVE MO-Z TO WS-FROM(3)
     IF WS-DY NOT = 0
         MOVE 2 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS WS-DY WS-BY
         MOVE WS-DY TO MO-MOVE-Y
         IF WS-BY = 1
             COMPUTE MO-MOVE-Y = MO-Y - WS-SY
         END-IF
     END-IF
     IF WS-DX NOT = 0 OR WS-DZ NOT = 0
         MOVE MO-Y TO WS-SY
         CALL "MOTION-HORIZONTAL" USING MO-STATE MW-WORLD WS-DX WS-DZ WS-BX WS-BZ
         COMPUTE WS-HC = FUNCTION MAX(WS-BX, WS-BZ)
         IF WS-HC = 1 AND MO-ON-GROUND = 1 AND MO-FLYING = 0 AND MO-IN-WATER = 0 AND MO-IN-LAVA = 0
             CALL "MOTION-STEP-UP" USING MO-STATE MW-WORLD WS-SX WS-SY WS-SZ WS-DX WS-DZ WS-STEPPED
             IF WS-STEPPED = 1
                 COMPUTE MO-MOVE-Y = MO-MOVE-Y + MO-Y - WS-SY
             END-IF
         END-IF
         MOVE WS-DX TO MO-MOVE-X
         IF WS-BX = 1 OR WS-STEPPED = 1
             COMPUTE MO-MOVE-X = MO-X - WS-SX
         END-IF
         MOVE WS-DZ TO MO-MOVE-Z
         IF WS-BZ = 1 OR WS-STEPPED = 1
             COMPUTE MO-MOVE-Z = MO-Z - WS-SZ
         END-IF
     END-IF
*>   Step 6: the clip reset (59 section 12.3), in every fall mode.
     IF MO-FALL-DISTANCE NOT = 0
         COMPUTE WS-CLIP-M(1) = MO-X - WS-FROM(1)
         COMPUTE WS-CLIP-M(2) = MO-Y - WS-FROM(2)
         COMPUTE WS-CLIP-M(3) = MO-Z - WS-FROM(3)
         CALL "MOTION-CLIP-RESET" USING MW-WORLD WS-FROMS WS-CLIP-VECTOR WS-CLIP-HIT
         IF WS-CLIP-HIT = 1
             MOVE 0 TO MO-FALL-DISTANCE
         END-IF
     END-IF
*>   Step 7: a move that changed the position stores a movement record of the tick (59 section 9.2).
     IF (MO-X NOT = WS-FROM(1) OR MO-Y NOT = WS-FROM(2) OR MO-Z NOT = WS-FROM(3)) AND MO-REC-COUNT < MO-MAX-RECORDS
         ADD 1 TO MO-REC-COUNT
         MOVE WS-FROM(1) TO MO-REC-FROM(MO-REC-COUNT, 1)
         MOVE WS-FROM(2) TO MO-REC-FROM(MO-REC-COUNT, 2)
         MOVE WS-FROM(3) TO MO-REC-FROM(MO-REC-COUNT, 3)
         MOVE MO-X TO MO-REC-TO(MO-REC-COUNT, 1)
         MOVE MO-Y TO MO-REC-TO(MO-REC-COUNT, 2)
         MOVE MO-Z TO MO-REC-TO(MO-REC-COUNT, 3)
         MOVE WS-DX TO MO-REC-ASKED(MO-REC-COUNT, 1)
         MOVE WS-DY TO MO-REC-ASKED(MO-REC-COUNT, 2)
         MOVE WS-DZ TO MO-REC-ASKED(MO-REC-COUNT, 3)
         MOVE 1 TO MO-REC-HAS-ASKED(MO-REC-COUNT)
     END-IF
*>   Step 8: the flags, on-ground and the supporting block.
     MOVE 0 TO WS-CX WS-CZ
     COMPUTE WS-DIFF = FUNCTION ABS(WS-DX - MO-MOVE-X) - WS-TOLERANCE
     IF WS-DIFF >= 0
         MOVE 1 TO WS-CX MO-HCOLL
     END-IF
     COMPUTE WS-DIFF = FUNCTION ABS(WS-DZ - MO-MOVE-Z) - WS-TOLERANCE
     IF WS-DIFF >= 0
         MOVE 1 TO WS-CZ MO-HCOLL
     END-IF
     COMPUTE WS-DIFF = WS-DY - MO-MOVE-Y
     IF WS-DIFF NOT = 0
         MOVE 1 TO MO-VCOLL
     END-IF
     MOVE 0 TO WS-BELOW
     IF MO-VCOLL = 1 AND WS-DY < 0
         MOVE 1 TO WS-BELOW
     END-IF
*>   A replayed move of the server keeps the ground flag of its packet.
     IF L-KIND NOT = MO-KIND-REPLAYED
         MOVE WS-BELOW TO MO-ON-GROUND
         CALL "MOTION-SUPPORT" USING MO-STATE MW-WORLD
     END-IF
*>   Step 9: the minor horizontal collision (59 section 5.4).
     IF MO-HCOLL = 1
         CALL "MOTION-SINCOS" USING MO-YAW WS-SIN WS-COS
         COMPUTE WS-IX = MO-STRAFE * WS-COS - MO-FORWARD * WS-SIN
         COMPUTE WS-IZ = MO-FORWARD * WS-COS + MO-STRAFE * WS-SIN
         COMPUTE WS-D2 = WS-IX * WS-IX + WS-IZ * WS-IZ
         COMPUTE WS-M2 = MO-MOVE-X * MO-MOVE-X + MO-MOVE-Z * MO-MOVE-Z
         IF WS-D2 - WS-TOLERANCE >= 0 AND WS-M2 - WS-TOLERANCE >= 0
             COMPUTE WS-QUOT = (WS-IX * MO-MOVE-X + WS-IZ * MO-MOVE-Z) / FUNCTION SQRT(WS-D2 * WS-M2)
             IF WS-QUOT - 1 <= 0
                 IF FUNCTION ACOS(FUNCTION MAX(-1, WS-QUOT)) - WS-MINOR-ANGLE < 0
                     MOVE 1 TO MO-MINOR
                 END-IF
             END-IF
         END-IF
     END-IF
*>   Step 10, the fall handling (59 section 12.1 step 1; 29a section 8.3): a Player not in water gets the fluid update again (a
*>   second current in lava, the fall reset when the move ended in water). The server's replayed move has it in its own fall step.
     IF MO-IN-WATER = 0 AND L-KIND NOT = MO-KIND-REPLAYED
         CALL "MOTION-FLUID-UPDATE" USING MO-STATE MW-WORLD
     END-IF
*>   Step 10, 59 section 12.1 step 2 (fall mode 0, the client; the server's replayed move has MOTION-FALL): not in water, a
*>   downward collided movement adds its size as a single-precision value.
     IF MO-FALL-MODE = 0 AND L-KIND NOT = MO-KIND-REPLAYED AND MO-IN-WATER = 0 AND MO-MOVE-Y < 0
         MOVE MO-MOVE-Y TO WS-FALL-F
         COMPUTE MO-FALL-DISTANCE = MO-FALL-DISTANCE - WS-FALL-F
     END-IF
*>   The landing output of the contract (the caller deals the damage and runs the fall-on rules of 59 section 12.4).
     IF WS-BELOW = 1 AND MO-FLYING = 0
         MOVE 1 TO MO-LANDED
         MOVE MO-FALL-DISTANCE TO MO-LAND-DISTANCE
         MOVE 1 TO WS-WHICH
         CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-LX WS-LY WS-LZ
         CALL "MOTION-CELL-STATE" USING MW-WORLD WS-LX WS-LY WS-LZ MO-LAND-STATE WS-LOADED
     END-IF
*>   59 section 12.1 step 3: on ground the distance returns to 0 (fall mode 0).
     IF MO-FALL-MODE = 0 AND L-KIND NOT = MO-KIND-REPLAYED AND MO-ON-GROUND = 1
         MOVE 0 TO MO-FALL-DISTANCE
     END-IF
*>   Step 11: restitution (8.2); a player has no bounciness of its own, so a collided horizontal axis loses its speed.
     IF (WS-DY NOT = 0 AND MO-VCOLL = 1) OR MO-HCOLL = 1
         IF WS-CX = 1
             MOVE 0 TO MO-VX
         END-IF
         IF WS-CZ = 1
             MOVE 0 TO MO-VZ
         END-IF
         IF MO-VCOLL = 1
             MOVE MO-MOVE-Y TO WS-MOVED
             CALL "MOTION-BOUNCE" USING MO-STATE MW-WORLD WS-MOVED WS-BELOW
         END-IF
     END-IF
*>   Step 13: the block speed factor (8.3).
     IF MO-FLYING = 0
         CALL "MOTION-SPEED-FACTOR" USING MO-STATE MW-WORLD WS-FACTOR
         COMPUTE MO-VX = MO-VX * WS-FACTOR
         COMPUTE MO-VZ = MO-VZ * WS-FACTOR
     END-IF
     GOBACK.
 END PROGRAM MOTION-MOVE.

*> MOTION-FALL USING the motion state, the world access, the vertical displacement of the accepted packet, the packet's ground
*> flag (1 or 0): the server's fall bookkeeping for one position packet (59 section 12.1, after the replayed move). Step 1: not in
*> water, the fluid update again (the reset in water). Step 2: not in water, a downward displacement adds its size as a
*> single-precision value. Step 3: with the ground flag a distance above 0 fills the landing output (MO-LANDED, MO-LAND-DISTANCE,
*> MO-LAND-STATE the state of the legacy cell; the caller runs the fall-on rule and deals the damage), then the distance is 0.
*> Then an upward packet resets the distance (server only).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-FALL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-FALL-F              FLOAT-SHORT.
 01 WS-WHICH               BINARY-LONG.
 01 WS-LX                  BINARY-LONG.
 01 WS-LY                  BINARY-LONG.
 01 WS-LZ                  BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DY                   FLOAT-LONG.
 01 L-GROUND               BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DY L-GROUND.
     MOVE 0 TO MO-LANDED MO-LAND-DISTANCE MO-LAND-STATE
     IF MO-IN-WATER = 0
         CALL "MOTION-FLUID-UPDATE" USING MO-STATE MW-WORLD
     END-IF
     IF MO-IN-WATER = 0 AND L-DY < 0
         MOVE L-DY TO WS-FALL-F
         COMPUTE MO-FALL-DISTANCE = MO-FALL-DISTANCE - WS-FALL-F
     END-IF
     IF L-GROUND = 1
         IF MO-FALL-DISTANCE > 0
             MOVE 1 TO MO-LANDED
             MOVE MO-FALL-DISTANCE TO MO-LAND-DISTANCE
             MOVE 1 TO WS-WHICH
             CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-LX WS-LY WS-LZ
             CALL "MOTION-CELL-STATE" USING MW-WORLD WS-LX WS-LY WS-LZ MO-LAND-STATE WS-LOADED
         END-IF
         MOVE 0 TO MO-FALL-DISTANCE
     END-IF
     IF L-DY > 0
         MOVE 0 TO MO-FALL-DISTANCE
     END-IF
     GOBACK.
 END PROGRAM MOTION-FALL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CLIP-RESET.
*> USING the world access, a position (3 FLOAT-LONG), a collided movement m (3 FLOAT-LONG), hit out (BINARY-LONG): the clip of 59
*> section 12.3. With |m|^2 at least 1 a ray runs from the position along m with the length min(|m|, 8.0); it hits a block with
*> BSH-FLAG-CLIP-RESET as a full cube and water by its fluid shape (the cell up to y + 1 under water, else amount / 9). Every
*> cell of the ray's bounding box that could be hit is tested against the segment (the slab test).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-LEN2                FLOAT-LONG.
 01 WS-SCALE               FLOAT-LONG.
 01 WS-D-GROUP.
    05 WS-D                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-CELLS.
    05 WS-C0               BINARY-LONG OCCURS 3 TIMES.
    05 WS-C1               BINARY-LONG OCCURS 3 TIMES.
 01 WS-END                 FLOAT-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-UP                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-FLUID               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-FLUID-UP            BINARY-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-BOX.
    05 WS-B-LO             FLOAT-LONG OCCURS 3 TIMES.
    05 WS-B-HI             FLOAT-LONG OCCURS 3 TIMES.
 01 WS-T0                  FLOAT-LONG.
 01 WS-T1                  FLOAT-LONG.
 01 WS-TA                  FLOAT-LONG.
 01 WS-TB                  FLOAT-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-MISS                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-POS.
    05 L-P                 FLOAT-LONG OCCURS 3 TIMES.
 01 L-MOVE.
    05 L-M                 FLOAT-LONG OCCURS 3 TIMES.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-POS L-MOVE L-HIT.
     MOVE 0 TO L-HIT
     COMPUTE WS-LEN2 = L-M(1) * L-M(1) + L-M(2) * L-M(2) + L-M(3) * L-M(3)
     IF WS-LEN2 - 1 < 0
         GOBACK
     END-IF
     MOVE 1 TO WS-SCALE
     IF WS-LEN2 - 64 > 0
         COMPUTE WS-SCALE = 8 / FUNCTION SQRT(WS-LEN2)
     END-IF
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         COMPUTE WS-D(WS-A) = L-M(WS-A) * WS-SCALE
         COMPUTE WS-END = L-P(WS-A) + WS-D(WS-A)
         COMPUTE WS-C0(WS-A) = FUNCTION INTEGER(FUNCTION MIN(L-P(WS-A), WS-END))
         COMPUTE WS-C1(WS-A) = FUNCTION INTEGER(FUNCTION MAX(L-P(WS-A), WS-END))
     END-PERFORM
     PERFORM VARYING WS-Y FROM WS-C0(2) BY 1 UNTIL WS-Y > WS-C1(2) OR L-HIT = 1
         PERFORM VARYING WS-X FROM WS-C0(1) BY 1 UNTIL WS-X > WS-C1(1) OR L-HIT = 1
             PERFORM VARYING WS-Z FROM WS-C0(3) BY 1 UNTIL WS-Z > WS-C1(3) OR L-HIT = 1
                 CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
                 MOVE -1 TO WS-TOP
                 IF FUNCTION MOD(FUNCTION INTEGER(BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-CLIP-RESET), 2) = 1
                     MOVE 1 TO WS-TOP
                 ELSE
                     IF BSH-FLUID(WS-STATE + 1) = 1
                         COMPUTE WS-UP = WS-Y + 1
                         CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-X WS-UP WS-Z WS-FLUID-UP WS-LEVEL WS-SOLID
                         MOVE BSH-LEVEL(WS-STATE + 1) TO WS-LEVEL
                         IF WS-LEVEL = 0 OR WS-LEVEL >= 8
                             MOVE 8 TO WS-LEVEL
                         ELSE
                             COMPUTE WS-LEVEL = 8 - WS-LEVEL
                         END-IF
                         COMPUTE WS-TOP = WS-LEVEL / 9
                         IF WS-FLUID-UP = 1
                             MOVE 1 TO WS-TOP
                         END-IF
                     END-IF
                 END-IF
                 IF WS-TOP > 0
                     MOVE WS-X TO WS-B-LO(1)
                     MOVE WS-Y TO WS-B-LO(2)
                     MOVE WS-Z TO WS-B-LO(3)
                     COMPUTE WS-B-HI(1) = WS-X + 1
                     COMPUTE WS-B-HI(2) = WS-Y + WS-TOP
                     COMPUTE WS-B-HI(3) = WS-Z + 1
                     MOVE 0 TO WS-T0 WS-MISS
                     MOVE 1 TO WS-T1
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         IF WS-D(WS-A) = 0
                             IF L-P(WS-A) < WS-B-LO(WS-A) OR L-P(WS-A) > WS-B-HI(WS-A)
                                 MOVE 1 TO WS-MISS
                             END-IF
                         ELSE
                             COMPUTE WS-TA = (WS-B-LO(WS-A) - L-P(WS-A)) / WS-D(WS-A)
                             COMPUTE WS-TB = (WS-B-HI(WS-A) - L-P(WS-A)) / WS-D(WS-A)
                             COMPUTE WS-T0 = FUNCTION MAX(WS-T0, FUNCTION MIN(WS-TA, WS-TB))
                             COMPUTE WS-T1 = FUNCTION MIN(WS-T1, FUNCTION MAX(WS-TA, WS-TB))
                         END-IF
                     END-PERFORM
                     IF WS-MISS = 0 AND WS-T0 <= WS-T1
                         MOVE 1 TO L-HIT
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-CLIP-RESET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-AXIS.
*> USING MO-STATE MW-WORLD, axis (1 x, 2 y, 3 z), distance (FLOAT-LONG), blocked out (1 = stopped short of the distance by a collision
*> box). The player moves along the axis as far as the collision shapes of the cells its box sweeps allow (BSH-CLIP of each).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DIST                FLOAT-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-LOW                 FLOAT-LONG.
 01 WS-HIGH                FLOAT-LONG.
 01 WS-LO-CELL             BINARY-LONG OCCURS 3 TIMES.
 01 WS-HI-CELL             BINARY-LONG OCCURS 3 TIMES.
 01 WS-A                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-AXIS                 BINARY-LONG.
 01 L-DISTANCE             FLOAT-LONG.
 01 L-BLOCKED              BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-AXIS L-DISTANCE L-BLOCKED.
     MOVE 0 TO L-BLOCKED
     MOVE L-DISTANCE TO WS-DIST
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-B(1) = MO-X - WS-HALF
     MOVE MO-Y TO WS-B(2)
     COMPUTE WS-B(3) = MO-Z - WS-HALF
     COMPUTE WS-B(4) = MO-X + WS-HALF
     COMPUTE WS-B(5) = MO-Y + WS-HEIGHT
     COMPUTE WS-B(6) = MO-Z + WS-HALF
*>   The cells the box covers, widened along the axis by the move (a superset: a cell it only touches clips nothing).
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         MOVE WS-B(WS-A) TO WS-LOW
         MOVE WS-B(WS-A + 3) TO WS-HIGH
         IF WS-A = L-AXIS
             COMPUTE WS-LOW = FUNCTION MIN(WS-LOW, WS-LOW + L-DISTANCE)
             COMPUTE WS-HIGH = FUNCTION MAX(WS-HIGH, WS-HIGH + L-DISTANCE)
         END-IF
*>       One cell more all round: a shape may reach out of its cell (a fence 1.5 high, a shulker lid, 51 section 6), and its cell is a collider too.
         COMPUTE WS-LO-CELL(WS-A) = FUNCTION INTEGER(WS-LOW) - 1
         COMPUTE WS-HI-CELL(WS-A) = FUNCTION INTEGER(WS-HIGH) + 1
     END-PERFORM
     PERFORM VARYING WS-Y FROM WS-LO-CELL(2) BY 1 UNTIL WS-Y > WS-HI-CELL(2)
         PERFORM VARYING WS-Z FROM WS-LO-CELL(3) BY 1 UNTIL WS-Z > WS-HI-CELL(3)
             PERFORM VARYING WS-X FROM WS-LO-CELL(1) BY 1 UNTIL WS-X > WS-HI-CELL(1)
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         COMPUTE WS-SB(WS-A) = WS-B(WS-A) - WS-OFF(WS-A)
                         COMPUTE WS-SB(WS-A + 3) = WS-B(WS-A + 3) - WS-OFF(WS-A)
                     END-PERFORM
                     CALL "BSH-CLIP" USING WS-SHAPE WS-X WS-Y WS-Z WS-SBOX L-AXIS WS-DIST
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   The entity colliders of this world access (59 section 8.5; motion-entities.cob).
     CALL "MOTION-ENTITY-CLIP" USING MW-WORLD WS-BOX L-AXIS WS-DIST
     IF FUNCTION ABS(WS-DIST - L-DISTANCE) > 0.000000001
         MOVE 1 TO L-BLOCKED
     END-IF
     EVALUATE L-AXIS
         WHEN 1
             COMPUTE MO-X = MO-X + WS-DIST
         WHEN 2
             COMPUTE MO-Y = MO-Y + WS-DIST
         WHEN OTHER
             COMPUTE MO-Z = MO-Z + WS-DIST
     END-EVALUATE
     GOBACK.
 END PROGRAM MOTION-AXIS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-HORIZONTAL.
*> USING MO-STATE MW-WORLD, wanted dx, dz (FLOAT-LONG), blocked x, blocked z out (1 = that move was stopped short by a collision box): the horizontal axes of a move in the order of
*> Direction.axisStepOrder (51 section 6.1): Z then X when |dx| < |dz|, else X then Z, each against the position the other left.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-AXIS                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-BX                   BINARY-LONG.
 01 L-BZ                   BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DX L-DZ L-BX L-BZ.
     IF FUNCTION ABS(L-DX) < FUNCTION ABS(L-DZ)
         MOVE 3 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DZ L-BZ
         MOVE 1 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DX L-BX
     ELSE
         MOVE 1 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DX L-BX
         MOVE 3 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DZ L-BZ
     END-IF
     GOBACK.
 END PROGRAM MOTION-HORIZONTAL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-STEP-UP.
*> USING MO-STATE MW-WORLD, start x, y, z (FLOAT-LONG: where the horizontal move began), wanted dx, dz (FLOAT-LONG), stepped out (1 when the step-up was taken): the player was stopped by a
*> horizontal collision on the ground (51 section 6.1). The heights h (0 < h <= 0.6, the step height) at which a box of a collider near the move starts or ends, measured from the feet, are
*> tried in ascending order: the player rises by h (as far as nothing above stops it), makes the wanted move in the axis order of PHYS-HORIZONTAL and keeps that position when it
*> carried further along the ground than the plain move did (the first such height ends the search); no height does: the plain move is restored. The cells of the move itself are
*> searched for the colliders (those only reaching into them from a neighbour are not).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-CAND-TABLE.
    05 WS-CAND             FLOAT-LONG OCCURS 64 TIMES.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-HOLD                FLOAT-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-LIMIT               FLOAT-LONG VALUE 0.6000000238.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-BOX                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-AXIS                BINARY-LONG.
 01 WS-RISE                FLOAT-LONG.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-P1                  FLOAT-LONG OCCURS 3 TIMES.
 01 WS-PLAIN               FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-REGION-TABLE.
    05 WS-REGION           FLOAT-LONG OCCURS 4 TIMES.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-SX                   FLOAT-LONG.
 01 L-SY                   FLOAT-LONG.
 01 L-SZ                   FLOAT-LONG.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-STEPPED              BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-SX L-SY L-SZ L-DX L-DZ L-STEPPED.
     MOVE 0 TO L-STEPPED
     MOVE MO-X TO WS-P1(1)
     MOVE MO-Y TO WS-P1(2)
     MOVE MO-Z TO WS-P1(3)
     COMPUTE WS-PLAIN = (MO-X - L-SX) ** 2 + (MO-Z - L-SZ) ** 2
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
*>   The heights of the colliders' boxes in the cells of the move.
     COMPUTE WS-X0 = FUNCTION INTEGER(L-SX - WS-HALF + FUNCTION MIN(0, L-DX))
     COMPUTE WS-X1 = FUNCTION INTEGER(L-SX + WS-HALF + FUNCTION MAX(0, L-DX))
     COMPUTE WS-Z0 = FUNCTION INTEGER(L-SZ - WS-HALF + FUNCTION MIN(0, L-DZ))
     COMPUTE WS-Z1 = FUNCTION INTEGER(L-SZ + WS-HALF + FUNCTION MAX(0, L-DZ))
     COMPUTE WS-Y0 = FUNCTION INTEGER(L-SY) - 1
     COMPUTE WS-Y1 = FUNCTION INTEGER(L-SY + WS-LIMIT) + 1
     MOVE 0 TO WS-N
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-BOX FROM 1 BY 1 UNTIL WS-BOX > BSH-N(WS-SHAPE + 1)
                         PERFORM VARYING WS-K FROM 2 BY 3 UNTIL WS-K > 5
                             COMPUTE WS-H = WS-Y + BSH-V(WS-SHAPE + 1, WS-BOX, WS-K) / 16000 + WS-OFF(2) - L-SY
                             IF WS-H > 0.000001 AND WS-H <= WS-LIMIT AND WS-N < 64
                                 ADD 1 TO WS-N
                                 MOVE WS-H TO WS-CAND(WS-N)
                             END-IF
                         END-PERFORM
                     END-PERFORM
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   The bottom and the top of the entity colliders in the region of the move are heights too (59 section 8.5.6).
     COMPUTE WS-REGION(1) = L-SX - WS-HALF + FUNCTION MIN(0, L-DX)
     COMPUTE WS-REGION(2) = L-SX + WS-HALF + FUNCTION MAX(0, L-DX)
     COMPUTE WS-REGION(3) = L-SZ - WS-HALF + FUNCTION MIN(0, L-DZ)
     COMPUTE WS-REGION(4) = L-SZ + WS-HALF + FUNCTION MAX(0, L-DZ)
     CALL "MOTION-ENTITY-HEIGHTS" USING MW-WORLD WS-REGION-TABLE L-SY WS-LIMIT WS-CAND-TABLE WS-N
*>   Ascending order.
     PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > WS-N
         MOVE WS-CAND(WS-I) TO WS-HOLD
         MOVE WS-I TO WS-J
         PERFORM UNTIL WS-J < 2
             IF WS-CAND(WS-J - 1) <= WS-HOLD
                 EXIT PERFORM
             END-IF
             MOVE WS-CAND(WS-J - 1) TO WS-CAND(WS-J)
             SUBTRACT 1 FROM WS-J
         END-PERFORM
         MOVE WS-HOLD TO WS-CAND(WS-J)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR L-STEPPED = 1
         MOVE L-SX TO MO-X
         MOVE L-SY TO MO-Y
         MOVE L-SZ TO MO-Z
         MOVE 2 TO WS-AXIS
         MOVE WS-CAND(WS-I) TO WS-RISE
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS WS-RISE WS-BLOCKED
         CALL "MOTION-HORIZONTAL" USING MO-STATE MW-WORLD L-DX L-DZ WS-BX WS-BZ
         COMPUTE WS-STEP = (MO-X - L-SX) ** 2 + (MO-Z - L-SZ) ** 2
         IF WS-STEP > WS-PLAIN + 0.000000001
             MOVE 1 TO L-STEPPED
         END-IF
     END-PERFORM
     IF L-STEPPED = 0
         MOVE WS-P1(1) TO MO-X
         MOVE WS-P1(2) TO MO-Y
         MOVE WS-P1(3) TO MO-Z
     END-IF
     GOBACK.
 END PROGRAM MOTION-STEP-UP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-COLLIDES.
*> USING MO-STATE MW-WORLD, feet x, y, z (FLOAT-LONG), hit out (1 = the box of the Player's pose overlaps a collision box of a cell).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-X L-Y L-Z L-HIT.
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD L-X L-Y L-Z WS-HALF WS-HEIGHT L-HIT
     GOBACK.
 END PROGRAM MOTION-COLLIDES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-COLLIDES-BOX.
*> USING MW-WORLD, feet x, y, z, half width, height (FLOAT-LONG), hit out (1 = a box of that size at that position overlaps a
*> collision box of a cell). The cells of the box and one more all round are tested: a shape may reach out of its cell (a fence 1.5 high, a shulker lid, 51 section 6).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-HALF L-HEIGHT L-HIT.
     COMPUTE WS-X0 = FUNCTION INTEGER(L-X - L-HALF + WS-EPSILON) - 1
     COMPUTE WS-X1 = FUNCTION INTEGER(L-X + L-HALF - WS-EPSILON) + 1
     COMPUTE WS-Y0 = FUNCTION INTEGER(L-Y + WS-EPSILON) - 1
     COMPUTE WS-Y1 = FUNCTION INTEGER(L-Y + L-HEIGHT - WS-EPSILON) + 1
     COMPUTE WS-Z0 = FUNCTION INTEGER(L-Z - L-HALF + WS-EPSILON) - 1
     COMPUTE WS-Z1 = FUNCTION INTEGER(L-Z + L-HALF - WS-EPSILON) + 1
     COMPUTE WS-B(1) = L-X - L-HALF
     MOVE L-Y TO WS-B(2)
     COMPUTE WS-B(3) = L-Z - L-HALF
     COMPUTE WS-B(4) = L-X + L-HALF
     COMPUTE WS-B(5) = L-Y + L-HEIGHT
     COMPUTE WS-B(6) = L-Z + L-HALF
     MOVE 0 TO L-HIT
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1 OR L-HIT = 1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1 OR L-HIT = 1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1 OR L-HIT = 1
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         COMPUTE WS-SB(WS-A) = WS-B(WS-A) - WS-OFF(WS-A)
                         COMPUTE WS-SB(WS-A + 3) = WS-B(WS-A + 3) - WS-OFF(WS-A)
                     END-PERFORM
                     CALL "BSH-OVERLAPS" USING WS-SHAPE WS-X WS-Y WS-Z WS-SBOX L-HIT
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   The entity colliders of this world access (59 section 8.5.3: a box is not free when a solid entity overlaps it).
     CALL "MOTION-ENTITY-OVERLAPS" USING MW-WORLD WS-BOX L-HIT
     GOBACK.
 END PROGRAM MOTION-COLLIDES-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CAN-FALL.
*> USING MO-STATE MW-WORLD, dx, dz (FLOAT-LONG: the offset of the Player's footprint), h (the depth), fall out (1 when the offset footprint could
*> fall at least h: docs/protocol/53 section 5.2): the slab under the feet, h + 1e-7 thick, is free of collision boxes. The probe is the
*> footprint of the pose shrunk by 1e-7 horizontally, from feet y - h - 1e-7 up to the feet.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-PROBE-HALF          FLOAT-LONG.
 01 WS-PROBE-HEIGHT        FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PY                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-H                    FLOAT-LONG.
 01 L-FALL                 BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DX L-DZ L-H L-FALL.
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-PROBE-HALF = WS-HALF - 0.0000001
     COMPUTE WS-PROBE-HEIGHT = L-H + 0.0000001
     COMPUTE WS-PX = MO-X + L-DX
     COMPUTE WS-PY = MO-Y - WS-PROBE-HEIGHT
     COMPUTE WS-PZ = MO-Z + L-DZ
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-PX WS-PY WS-PZ WS-PROBE-HALF WS-PROBE-HEIGHT WS-HIT
     MOVE 1 TO L-FALL
     IF WS-HIT = 1
         MOVE 0 TO L-FALL
     END-IF
     GOBACK.
 END PROGRAM MOTION-CAN-FALL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BACKOFF.
*> USING MO-STATE MW-WORLD, dx, dz (FLOAT-LONG, in and out): the sneak edge clamp (docs/protocol/53 section 5.3), H = 0.6, steps of 0.05:
*> x alone while the footprint shifted by x could fall at least H, then z alone, then both together.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-H                   FLOAT-LONG VALUE 0.6.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-FALL                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DX L-DZ.
     MOVE 1 TO WS-FALL
     PERFORM UNTIL L-DX = 0 OR WS-FALL = 0
         CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD L-DX WS-ZERO WS-H WS-FALL
         IF WS-FALL = 1
             IF FUNCTION ABS(L-DX) <= 0.05
                 MOVE 0 TO L-DX
             ELSE
                 COMPUTE L-DX = L-DX - FUNCTION SIGN(L-DX) * 0.05
             END-IF
         END-IF
     END-PERFORM
     MOVE 1 TO WS-FALL
     PERFORM UNTIL L-DZ = 0 OR WS-FALL = 0
         CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD WS-ZERO L-DZ WS-H WS-FALL
         IF WS-FALL = 1
             IF FUNCTION ABS(L-DZ) <= 0.05
                 MOVE 0 TO L-DZ
             ELSE
                 COMPUTE L-DZ = L-DZ - FUNCTION SIGN(L-DZ) * 0.05
             END-IF
         END-IF
     END-PERFORM
     MOVE 1 TO WS-FALL
     PERFORM UNTIL L-DX = 0 OR L-DZ = 0 OR WS-FALL = 0
         CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD L-DX L-DZ WS-H WS-FALL
         IF WS-FALL = 1
             IF FUNCTION ABS(L-DX) <= 0.05
                 MOVE 0 TO L-DX
             ELSE
                 COMPUTE L-DX = L-DX - FUNCTION SIGN(L-DX) * 0.05
             END-IF
             IF FUNCTION ABS(L-DZ) <= 0.05
                 MOVE 0 TO L-DZ
             ELSE
                 COMPUTE L-DZ = L-DZ - FUNCTION SIGN(L-DZ) * 0.05
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-BACKOFF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CELL-SHAPE.
*> USING the world access, block x, y, z, collision shape id out (CTBSHAPE.cpy: 0 none, 1 the full cube), offset out (3 FLOAT-LONG, blocks):
*> a cell outside the height range has no shape, a cell that is not loaded is a full cube, any other the shape BSH-COLL-AT gives its
*> state with the context of the world access, or the lid of a shulker box the caller's moving-block program answers (51 section 3.8.8). The offset is the model offset of the block (BSH-OFFSET, 51 section 1.4) that moves its
*> collision shape, set when the shape is not 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 COPY CTMOVING.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-TENTHS              BINARY-LONG.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OY                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-SHAPE                BINARY-LONG.
 01 L-OFFS.
    05 L-OFF               FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-SHAPE L-OFFS.
     MOVE 0 TO L-SHAPE
     IF L-Y >= MW-MIN-Y AND L-Y < MW-MIN-Y + MW-HEIGHT
         MOVE 0 TO WS-STATE
         MOVE 1 TO WS-LOADED
         CALL MW-CELL-PROGRAM USING MW-HANDLE L-X L-Y L-Z WS-STATE WS-LOADED
         IF WS-LOADED = 0
             MOVE 1 TO L-SHAPE
             MOVE 0 TO WS-STATE
         END-IF
         IF WS-STATE NOT = 0
             CALL "BSH-COLL-AT" USING WS-STATE L-Y MW-CONTEXT L-SHAPE
*>           A shulker box the caller keeps is the box of its lid (51 section 3.8.8): asked of the moving-block program for a state with a block entity.
             IF MW-MOVING-PROGRAM NOT = NULL AND BSH-READY = 1 AND WS-STATE < BSH-MAX-STATES
                 COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-ENTITY
                 IF FUNCTION MOD(WS-Q, 2) = 1 OR BSH-CTX(WS-STATE + 1) = 6 OR BSH-CTX(WS-STATE + 1) = 7
                     MOVE 0 TO WS-FOUND
                     CALL MW-MOVING-PROGRAM USING MW-HANDLE L-X L-Y L-Z MV-RECORD WS-FOUND
                     IF WS-FOUND = 1 AND MV-KIND = MV-KIND-SHULKER
                         COMPUTE WS-TENTHS ROUNDED = MV-PROGRESS * 10
                         CALL "BSH-SHULKER" USING MV-FACING WS-TENTHS L-SHAPE
                     END-IF
*>                   A moving piston is the shape of its record, with the no-clip direction of the context (30 part 3 section 7.5).
                     IF WS-FOUND = 1 AND MV-KIND = MV-KIND-PISTON
                         CALL "MOVING-SHAPE" USING MV-RECORD MWC-NOCLIP L-SHAPE
                     END-IF
                 END-IF
             END-IF
         END-IF
*>       Without built tables (BSH-READY 0) every state is a full cube, but one its caller tabled as a fluid without a shape (29a section 1.2) has none.
         IF L-SHAPE NOT = 0 AND BSH-READY = 0 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             IF BSH-FLUID(WS-STATE + 1) NOT = 0 AND BSH-COLL(WS-STATE + 1) = 0
                 MOVE 0 TO L-SHAPE
             END-IF
         END-IF
         IF L-SHAPE NOT = 0
             CALL "BSH-OFFSET" USING WS-STATE L-X L-Y L-Z WS-OX WS-OY WS-OZ
             MOVE WS-OX TO L-OFF(1)
             MOVE WS-OY TO L-OFF(2)
             MOVE WS-OZ TO L-OFF(3)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOTION-CELL-SHAPE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-POSE-BOX.
*> USING pose (BINARY-LONG), half width out, height out (FLOAT-LONG): the box of the Player's pose: the row of PLAYER-POSE-BOX
*> (content/src/block-movement.cob; docs/protocol/53 section 2.1, standin-content section 3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EYE                 FLOAT-LONG.
 LINKAGE SECTION.
 01 L-POSE                 BINARY-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-POSE L-HALF L-HEIGHT.
     CALL "PLAYER-POSE-BOX" USING L-POSE L-HALF L-HEIGHT WS-EYE
     GOBACK.
 END PROGRAM MOTION-POSE-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-STAND-BOX.
*> USING half width out, height out (FLOAT-LONG): the standing box of the Player: the standing row of PLAYER-POSE-BOX.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-POSE                BINARY-LONG.
 01 WS-EYE                 FLOAT-LONG.
 LINKAGE SECTION.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-HALF L-HEIGHT.
     MOVE 0 TO WS-POSE
     CALL "PLAYER-POSE-BOX" USING WS-POSE L-HALF L-HEIGHT WS-EYE
     GOBACK.
 END PROGRAM MOTION-STAND-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-EYE.
*> USING pose (BINARY-LONG, Pose enum id), eye height out (FLOAT-LONG, above the feet): the Player's eye height of the pose: the
*> row of PLAYER-POSE-BOX.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 01 L-POSE                 BINARY-LONG.
 01 L-EYE                  FLOAT-LONG.
 PROCEDURE DIVISION USING L-POSE L-EYE.
     CALL "PLAYER-POSE-BOX" USING L-POSE WS-HALF WS-HEIGHT L-EYE
     GOBACK.
 END PROGRAM MOTION-EYE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CELL-STATE.
*> USING the world access, block x, y, z, state out, loaded out (BINARY-LONG): the cell program's answer; state 0 and loaded 1 for a
*> cell it does not set.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-LOADED               BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-STATE L-LOADED.
     MOVE 0 TO L-STATE
     MOVE 1 TO L-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE L-X L-Y L-Z L-STATE L-LOADED
     GOBACK.
 END PROGRAM MOTION-CELL-STATE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SUPPORT-FIND.
*> USING the motion state, the world access, x and z of a box centre (FLOAT-LONG), found out (1 or 0), cell x, y, z out (BINARY-LONG):
*> the cell whose collision shape touches the strip under the pose box at that centre (its bottom face thickened downward by one
*> millionth) and whose centre is nearest the entity's position; equal distances: the smaller position (y, then z, then x). The
*> cells of the strip and the cells under them are looked at (a shape may be 1.5 high).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-BEST                FLOAT-LONG.
 01 WS-DIFF                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-PX                   FLOAT-LONG.
 01 L-PZ                   FLOAT-LONG.
 01 L-FOUND                BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-PX L-PZ L-FOUND L-X L-Y L-Z.
     MOVE 0 TO L-FOUND
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-B(1) = L-PX - WS-HALF
     COMPUTE WS-B(2) = MO-Y - 0.000001
     COMPUTE WS-B(3) = L-PZ - WS-HALF
     COMPUTE WS-B(4) = L-PX + WS-HALF
     MOVE MO-Y TO WS-B(5)
     COMPUTE WS-B(6) = L-PZ + WS-HALF
     COMPUTE WS-X0 = FUNCTION INTEGER(WS-B(1))
     COMPUTE WS-X1 = FUNCTION INTEGER(WS-B(4))
     COMPUTE WS-Y1 = FUNCTION INTEGER(WS-B(2))
     COMPUTE WS-Y0 = WS-Y1 - 1
     COMPUTE WS-Z0 = FUNCTION INTEGER(WS-B(3))
     COMPUTE WS-Z1 = FUNCTION INTEGER(WS-B(6))
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
                 MOVE 0 TO WS-HIT
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         COMPUTE WS-SB(WS-A) = WS-B(WS-A) - WS-OFF(WS-A)
                         COMPUTE WS-SB(WS-A + 3) = WS-B(WS-A + 3) - WS-OFF(WS-A)
                     END-PERFORM
                     CALL "BSH-OVERLAPS" USING WS-SHAPE WS-X WS-Y WS-Z WS-SBOX WS-HIT
                 END-IF
                 IF WS-HIT = 1
                     COMPUTE WS-DIST = (WS-X + 0.5 - MO-X) ** 2 + (WS-Y + 0.5 - MO-Y) ** 2 + (WS-Z + 0.5 - MO-Z) ** 2
                     COMPUTE WS-DIFF = WS-DIST - WS-BEST
                     IF L-FOUND = 0 OR WS-DIFF < 0
                         MOVE 1 TO L-FOUND
                         MOVE WS-DIST TO WS-BEST
                         MOVE WS-X TO L-X
                         MOVE WS-Y TO L-Y
                         MOVE WS-Z TO L-Z
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-SUPPORT-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SUPPORT.
*> USING the motion state, the world access: the main supporting block after a move (30 part 8 section 14.1.3). On the ground: the
*> cell MOTION-SUPPORT-FIND gives for the position; when it gives none and the no-block flag MO-SUPPORT-NONE was 0, the cell it gives
*> for where the entity stood before the move (the position less MO-MOVE-X and MO-MOVE-Z); MO-SUPPORT-NONE is then 1 when the result
*> is empty. Not on the ground: no supporting block and the flag 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-FOUND               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     IF MO-ON-GROUND = 0
         MOVE 0 TO MO-SUPPORT MO-SUPPORT-NONE
         GOBACK
     END-IF
     MOVE MO-X TO WS-PX
     MOVE MO-Z TO WS-PZ
     CALL "MOTION-SUPPORT-FIND" USING MO-STATE MW-WORLD WS-PX WS-PZ WS-FOUND WS-X WS-Y WS-Z
     IF WS-FOUND = 0 AND MO-SUPPORT-NONE = 0
         COMPUTE WS-PX = MO-X - MO-MOVE-X
         COMPUTE WS-PZ = MO-Z - MO-MOVE-Z
         CALL "MOTION-SUPPORT-FIND" USING MO-STATE MW-WORLD WS-PX WS-PZ WS-FOUND WS-X WS-Y WS-Z
     END-IF
     MOVE WS-FOUND TO MO-SUPPORT
     COMPUTE MO-SUPPORT-NONE = 1 - WS-FOUND
     IF WS-FOUND = 1
         MOVE WS-X TO MO-SUPPORT-X
         MOVE WS-Y TO MO-SUPPORT-Y
         MOVE WS-Z TO MO-SUPPORT-Z
     END-IF
     GOBACK.
 END PROGRAM MOTION-SUPPORT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-ON-POS.
*> USING the motion state, the world access, which (BINARY-LONG: 0 the below-affecting cell, offset 0.500001, 44 part 1 section 4.4;
*> 1 the legacy cell, offset 0.2, 30 part 8 section 14.1.3), cell x, y, z out (BINARY-LONG). With a supporting block: its column
*> with y = floor(feet y - offset); for the legacy cell the supporting cell itself when its state is a fence, a wall or a fence
*> gate (BSH-FLAG-FENCE). For the below-affecting cell that rule changes nothing: under a box resting on such a block (1.5 high) the
*> floor is the block's own cell. Without a supporting block: the cell that holds (x, y - offset, z).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-OFFSET              FLOAT-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-WHICH                BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-WHICH L-X L-Y L-Z.
     MOVE 0.500001 TO WS-OFFSET
     IF L-WHICH = 1
         MOVE 0.2 TO WS-OFFSET
     END-IF
     COMPUTE L-Y = FUNCTION INTEGER(MO-Y - WS-OFFSET)
     IF MO-SUPPORT = 0
         COMPUTE L-X = FUNCTION INTEGER(MO-X)
         COMPUTE L-Z = FUNCTION INTEGER(MO-Z)
         GOBACK
     END-IF
     MOVE MO-SUPPORT-X TO L-X
     MOVE MO-SUPPORT-Z TO L-Z
     IF L-WHICH = 1
         CALL "MOTION-CELL-STATE" USING MW-WORLD MO-SUPPORT-X MO-SUPPORT-Y MO-SUPPORT-Z WS-STATE WS-LOADED
         IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-FENCE
             IF FUNCTION MOD(WS-Q, 2) = 1
                 MOVE MO-SUPPORT-Y TO L-Y
             END-IF
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOTION-ON-POS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SPEED-FACTOR.
*> USING the motion state, the world access, factor out (FLOAT-LONG): the block speed factor of 59 section 8.3: the factor of the
*> block that holds the feet position (BSH-SPEED, thousandths, 0 for 1); when that block is not water or bubble_column
*> (BSH-FLAG-WATER-BLOCK) and its factor is exactly 1, the factor of the below-affecting cell; then base + e x (1 - base) in single
*> precision, e the movement efficiency attribute.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-WHICH               BINARY-LONG VALUE 0.
 01 WS-Q                   BINARY-LONG.
 01 WS-THOUSANDTHS         BINARY-LONG.
 01 WS-WATER               BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-BASE                FLOAT-LONG.
 01 WS-E                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-FACTOR               FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-FACTOR.
     COMPUTE WS-X = FUNCTION INTEGER(MO-X)
     COMPUTE WS-Y = FUNCTION INTEGER(MO-Y)
     COMPUTE WS-Z = FUNCTION INTEGER(MO-Z)
     CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE 0 TO WS-THOUSANDTHS WS-WATER
     IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
         MOVE BSH-SPEED(WS-STATE + 1) TO WS-THOUSANDTHS
         COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-WATER-BLOCK
         COMPUTE WS-WATER = FUNCTION MOD(WS-Q, 2)
     END-IF
     IF WS-THOUSANDTHS = 0 AND WS-WATER = 0
         CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-X WS-Y WS-Z
         CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
         IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             MOVE BSH-SPEED(WS-STATE + 1) TO WS-THOUSANDTHS
         END-IF
     END-IF
     MOVE 1 TO L-FACTOR
     IF WS-THOUSANDTHS = 0
         GOBACK
     END-IF
     COMPUTE WS-D = WS-THOUSANDTHS / 1000
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-BASE
     MOVE MO-ATTR-EFFICIENCY TO WS-F
     MOVE WS-F TO WS-E
     COMPUTE WS-D = 1 - WS-BASE
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-D
     COMPUTE WS-D = WS-E * WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-D
     COMPUTE WS-D = WS-BASE + WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO L-FACTOR
     GOBACK.
 END PROGRAM MOTION-SPEED-FACTOR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-GRAVITY.
*> USING the motion state, gravity out (FLOAT-LONG): the effective gravity (59 section 7.2 step 6): the gravity attribute 0.08, or
*> the smaller of it and 0.01 with Slow Falling while the stored MO-VY is not above 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-GRAVITY             FLOAT-LONG VALUE 0.08.
 01 WS-SLOW                FLOAT-LONG VALUE 0.01.
 LINKAGE SECTION.
 COPY CTMOTION.
 01 L-GRAVITY              FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE L-GRAVITY.
     MOVE WS-GRAVITY TO L-GRAVITY
     IF MO-SLOW-FALLING = 1 AND MO-VY <= 0
         MOVE WS-SLOW TO L-GRAVITY
     END-IF
     GOBACK.
 END PROGRAM MOTION-GRAVITY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BOUNCE.
*> USING the motion state, the world access, the collided y movement (FLOAT-LONG), from below (BINARY-LONG, 1 when the requested y
*> was under 0): the vertical restitution of 59 section 8.2 on the stored MO-VY. A player's own bounciness is 0, so a collision
*> from above gives 0. From below e is 0 when shift is held, when -vy is not above the effective gravity or when the state of the
*> legacy cell has BSH-FLAG-NO-BOUNCE, else that state's restitution (BSH-BOUNCE, thousandths). With e above 0: q = moved / vy,
*> G = q x g, L = 1 + q x (the vertical drag 0.98f - 1), and vy = (G - vy) x L x e; else vy = 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-E                   FLOAT-LONG.
 01 WS-G                   FLOAT-LONG.
 01 WS-Q                   FLOAT-LONG.
 01 WS-GG                  FLOAT-LONG.
 01 WS-L                   FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-DRAG                FLOAT-LONG.
 01 WS-WHICH               BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-MOVED                FLOAT-LONG.
 01 L-BELOW                BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-MOVED L-BELOW.
     MOVE 0 TO WS-E
     IF L-BELOW = 1 AND MO-SHIFT = 0
         CALL "MOTION-GRAVITY" USING MO-STATE WS-G
         COMPUTE WS-D = 0 - MO-VY - WS-G
         IF WS-D > 0
             CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-X WS-Y WS-Z
             CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
             IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
                 IF FUNCTION MOD(BSH-FLAGS(WS-STATE + 1), 2) = 0
                     COMPUTE WS-E = BSH-BOUNCE(WS-STATE + 1) / 1000
                 END-IF
             END-IF
         END-IF
     END-IF
     IF WS-E > 0
         MOVE 0.98 TO WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-DRAG
         COMPUTE WS-Q = L-MOVED / MO-VY
         COMPUTE WS-GG = WS-Q * WS-G
         COMPUTE WS-L = 1 + WS-Q * (WS-DRAG - 1)
         COMPUTE MO-VY = (WS-GG - MO-VY) * WS-L * WS-E
     ELSE
         MOVE 0 TO MO-VY
     END-IF
     GOBACK.
 END PROGRAM MOTION-BOUNCE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LV-RESTITUTE.
*> USING vy (the velocity of the move, before the collision), moved y (the collided distance), restitution (block value), suppress
*> (BINARY-LONG, 1 for a sneaking player), vy out (FLOAT-LONG): the vertical velocity of a living entity after a downward collision
*> (docs/protocol/44-residual-mob-questions-5 section 4.3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-RATIO               FLOAT-LONG.
 LINKAGE SECTION.
 01 L-VY                   FLOAT-LONG.
 01 L-MOVED                FLOAT-LONG.
 01 L-BLOCK                FLOAT-LONG.
 01 L-SUPPRESS             BINARY-LONG.
 01 L-RESULT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-VY L-MOVED L-BLOCK L-SUPPRESS L-RESULT.
     MOVE 0 TO L-RESULT
*>   No bounce for a slow landing (the downward speed not above the gravity 0.08), a sneaking player or a block without restitution.
     IF L-SUPPRESS = 0 AND L-BLOCK > 0 AND 0 - L-VY > 0.08
         COMPUTE WS-RATIO = L-MOVED / L-VY
         COMPUTE L-RESULT = (WS-RATIO * 0.08 - L-VY) * (1 + WS-RATIO * (0.98 - 1)) * L-BLOCK
     END-IF
     GOBACK.
 END PROGRAM LV-RESTITUTE.
