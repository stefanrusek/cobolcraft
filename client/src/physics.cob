*> The local player's controls and physics (client-surface section 3; docs/protocol/59-player-movement-simulation.md;
*> specs/003-vanilla-movement/contracts/motion-engine.md). PHYS-INPUT runs every frame on the world screen:
*> the captured cursor's delta turns (yaw += 0.15 x dx) and looks (pitch += 0.15 x dy, from -90 up
*> to 90 down) in degrees per pixel; a Space press is kept for the next tick (the latch PL-JUMP).
*> PHYS-TICK runs every client tick once the player is
*> loaded, in the order of 59 section 2.2 for the steps the client has:
*>   - the position at the start of the tick is kept (step 1; PL-TICK-X, -Y, -Z);
*>   - the push out of suffocating blocks (step 14; MOTION-PUSH-OUT), the sprint (steps 9, 15, 16; PHYS-SPRINT), the flight toggle (step 17; PHYS-FLY-TOGGLE), the flight vertical input
*>     (steps 20, 21; MOTION-FLY-INPUT);
*>   - the fluid update (steps 5 and 7; MOTION-FLUIDS: the currents join the velocity) and the swimming flag (step 6; 53 section 4);
*>   - an elytra glide (17 section 3.13; physics-glide.cob): Space pressed in the air with an elytra worn starts it (PHYS-GLIDE-START,
*>     from PHYS-INPUT, survival-like players without mayfly only), and while PL-GLIDING PHYS-GLIDE replaces the rest of the tick;
*>   - the keys (step 12; PHYS-KEYS, physics-input.cob); the sink in water (step 19; MOTION-SINK);
*>   - the push of an Explode packet's knockback (PL-KB-X, PL-KB-Z) is added to the velocity and cleared;
*>   - the velocity clean-up (step 23; MOTION-CLEANUP), the input (step 24; PHYS-MOVE-INPUT), the jump decision (step 25;
*>     MOTION-JUMP) and the travel (step 27; MOTION-TRAVEL, content/src/motion-travel.cob, motion-move.cob): the air, water and
*>     lava branches, the climbing rules, the swimming steering and the ledge assist, with the move, the collision, the block
*>     speed factor, gravity and drag inside. The engine works on the motion state PL-MOTION (CLSTATE.cpy) and sets the
*>     on-ground and collision flags;
*>   - landing (step 29; 13 section 1.4): a flying Player that comes down onto the ground stops flying (a spectator keeps flying) and
*>     Player Abilities is sent;
*>   - the position is clamped to +-2.9999999E7 on x and z (step 31);
*>   - the pose (step 32; PHYS-POSE) and the field of view (PHYS-FOV).
*> The box is the player's collision box (PHYS-STAND-BOX: 0.6 wide and 1.8 high with a standard content set like the core's, the
*> cobolcraft stand-in set's operator 0.7 x 1.75), centred on the feet position.
*> A cell's collision shape is the one of its state (CTBSHAPE.cpy; a full cube when no content set is open); a cell of a chunk the
*> client does not have is a full cube, as for mobs (standin section 12.2); outside the dimension's height range nothing collides.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-INPUT.
*> USING CLIENT-STATE (world screen): look and the Space presses of this frame.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-CAN-FLY             BINARY-LONG.
 01 WS-KJ                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     COMPUTE PL-YAW = PL-YAW + IN-DELTA-X * CL-TURN
     COMPUTE PL-PITCH = FUNCTION MIN(90, FUNCTION MAX(-90, PL-PITCH + IN-DELTA-Y * CL-TURN))
     COMPUTE WS-CAN-FLY = PL-ABILITIES / 4
     COMPUTE WS-CAN-FLY = FUNCTION MOD(WS-CAN-FLY, 2)
     MOVE KB-CODE(KB-JUMP) TO WS-KJ
*>   A key repeat of the window system is not a press. The press is latched for the next tick (59 section 2.2 step 12); the
*>   flight toggle is a matter of the tick (PHYS-FLY-TOGGLE).
     IF IN-KEY-PRESSED(WS-KJ + 1) = 1 AND IN-KEY-REPEAT(WS-KJ + 1) = 0
         MOVE 1 TO PL-JUMP
         IF WS-CAN-FLY = 0
             CALL "PHYS-GLIDE-START" USING CLIENT-STATE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM PHYS-INPUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-TICK.
*> USING CLIENT-STATE: one client tick of the local player's movement.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-MX                  BINARY-LONG.
 01 WS-MZ                  BINARY-LONG.
 01 WS-JUMP                BINARY-LONG.
 01 WS-SNEAK               BINARY-LONG.
 01 WS-WAS-GROUND          BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-LIMIT               FLOAT-LONG VALUE 29999999.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE PL-X TO PL-TICK-X
     MOVE PL-Y TO PL-TICK-Y
     MOVE PL-Z TO PL-TICK-Z
*>   "Under water" of this tick (59 section 2.2 step 3): the eyes of the fluid update before this one.
     MOVE PL-EYES-WATER TO PL-UNDER-WATER
*>   The fluid update (steps 5 and 7): heights, eyes, the fall distance, the currents into the velocity.
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     CALL "MOTION-FLUIDS" USING PL-MOTION MW-WORLD
     CALL "PHYS-KEYS" USING CLIENT-STATE WS-MX WS-MZ WS-JUMP WS-SNEAK
*>   The swimming flag (53 section 4): kept while sprinting in water, set when sprinting with the eyes under water; never while flying.
     IF PL-SWIMMING = 1
         IF PL-SPRINTING = 0 OR PL-IN-WATER = 0 OR PL-FLYING = 1
             MOVE 0 TO PL-SWIMMING
         END-IF
     ELSE
         IF PL-SPRINTING = 1 AND PL-IN-WATER = 1 AND PL-EYES-WATER = 1 AND PL-FLYING = 0
             MOVE 1 TO PL-SWIMMING
         END-IF
     END-IF
*>   The push out of suffocating blocks (step 14; 59 section 4.4), not for a spectator.
     IF PL-MODE NOT = 3
         CALL "MOTION-PUSH-OUT" USING PL-MOTION MW-WORLD
     END-IF
*>   The sprint (59 section 5; steps 9, 15 and 16).
     CALL "PHYS-SPRINT" USING CLIENT-STATE WS-MX WS-MZ WS-JUMP WS-SNEAK
*>   Gliding (17 section 3.13): the flight step replaces the walking step; it hands the tick back to the walking step when the glide ended.
     IF PL-GLIDING = 1
         CALL "PHYS-GLIDE" USING CLIENT-STATE
         IF PL-GLIDING = 1
             CALL "MOTION-BLOCKS" USING PL-MOTION MW-WORLD
             MOVE 0 TO WS-SNEAK
             CALL "PHYS-POSE" USING CLIENT-STATE WS-SNEAK
             CALL "PHYS-FOV" USING CLIENT-STATE
             GOBACK
         END-IF
     END-IF
*>   The flight toggle (step 17), the sink in water (step 19), then the flight vertical input and the fall distance of a flying Player (steps 20 and 21).
     CALL "PHYS-FLY-TOGGLE" USING CLIENT-STATE WS-JUMP MW-WORLD
     MOVE WS-JUMP TO PL-JUMPING
     MOVE WS-SNEAK TO PL-SHIFT
     CALL "MOTION-SINK" USING PL-MOTION
     CALL "MOTION-FLY-INPUT" USING PL-MOTION
*>   The push of an Explode packet's knockback joins the velocity.
     COMPUTE PL-VX = PL-VX + PL-KB-X
     COMPUTE PL-VZ = PL-VZ + PL-KB-Z
     MOVE 0 TO PL-KB-X PL-KB-Z
     MOVE PL-ON-GROUND TO WS-WAS-GROUND
*>   The collision context of the tick (51 section 1.8.2): the entity bottom and the descending flag as they are when the move starts.
     MOVE PL-Y TO PL-CTX-Y
     MOVE WS-SNEAK TO PL-CTX-DESC
*>   Steps 23 to 27: the clean-up, the input, the jump decision and the travel (air, water, lava, climbing and flight inside).
     CALL "MOTION-CLEANUP" USING PL-MOTION MW-WORLD
     CALL "PHYS-MOVE-INPUT" USING CLIENT-STATE WS-MX WS-MZ WS-JUMP WS-SNEAK
     CALL "MOTION-JUMP" USING PL-MOTION MW-WORLD
     CALL "MOTION-TRAVEL" USING PL-MOTION MW-WORLD
*>   Step 28: the block effect pass (59 section 9): the step-on rule and the inside hooks over the tick's movement records.
     CALL "MOTION-BLOCKS" USING PL-MOTION MW-WORLD
*>   Landing (13 section 1.4): a flying Player that comes down onto the ground stops flying (a spectator
*>   keeps flying) and Player Abilities is sent.
     IF PL-FLYING = 1 AND WS-WAS-GROUND = 0 AND PL-ON-GROUND = 1 AND PL-MODE NOT = 3
         MOVE 0 TO PL-FLYING
         CALL "CLP-SEND-ABILITIES" USING CLIENT-STATE WS-CONN
     END-IF
*>   The position clamp (59 section 2.2 step 31).
     COMPUTE PL-X = FUNCTION MAX(0 - WS-LIMIT, FUNCTION MIN(WS-LIMIT, PL-X))
     COMPUTE PL-Z = FUNCTION MAX(0 - WS-LIMIT, FUNCTION MIN(WS-LIMIT, PL-Z))
     CALL "PHYS-POSE" USING CLIENT-STATE WS-SNEAK
     CALL "PHYS-FOV" USING CLIENT-STATE
     GOBACK.
 END PROGRAM PHYS-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-GEYSERS.
*> USING CLIENT-STATE: the launch entity ticker of the block entity phase for the local Player (31 part 8 section 9.6; 59 sections
*> 2.1 and 10.5). The replica keeps no list of potent_sulfur blocks, and a launch box is one column wide and at most 24 cells high
*> above its block, so the columns the Player's box overlaps are searched from 25 cells under the feet up to the top of the box:
*> MOTION-GEYSER is called for every erupting or continuous potent_sulfur found (BSH-FLAG-GEYSER).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 COPY CTMWORLD.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF BSH-READY = 0
         GOBACK
     END-IF
     CALL "PHYS-BOX" USING CLIENT-STATE WS-HALF WS-HEIGHT
     COMPUTE WS-X0 = FUNCTION INTEGER(PL-X - WS-HALF)
     COMPUTE WS-X1 = FUNCTION INTEGER(PL-X + WS-HALF)
     COMPUTE WS-Z0 = FUNCTION INTEGER(PL-Z - WS-HALF)
     COMPUTE WS-Z1 = FUNCTION INTEGER(PL-Z + WS-HALF)
     COMPUTE WS-Y0 = FUNCTION INTEGER(PL-Y) - 25
     COMPUTE WS-Y1 = FUNCTION INTEGER(PL-Y + WS-HEIGHT)
     PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
             PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1
                 CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLOCK
                 IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
                     IF FUNCTION MOD(FUNCTION INTEGER(BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-GEYSER), 2) = 1
                         CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
                         CALL "MOTION-GEYSER" USING PL-MOTION MW-WORLD WS-X WS-Y WS-Z
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM PHYS-GEYSERS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-FOV.
*> USING CLIENT-STATE: the field of view modifier of a client tick (docs/protocol/53 section 8): the speed ratio is the movement speed
*> attribute of the motion state (PL-ATTR-SPEED: 0.1, 0.13 while sprinting) over the walking speed 0.1, the factor (ratio + 1) / 2,
*> times 1.1 while flying, mixed with 1 by the fovEffectScale (CL-FOV-EFFECT), then half the gap a tick, clamped to 0.1 .. 1.5.
*> The first tick takes the target.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-F                   FLOAT-LONG.
 01 WS-RATIO               FLOAT-LONG.
 01 WS-WALK                FLOAT-LONG VALUE 0.1.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     COMPUTE WS-RATIO = PL-ATTR-SPEED / WS-WALK
     COMPUTE WS-F = (WS-RATIO + 1) / 2
     IF PL-FLYING = 1
         COMPUTE WS-F = WS-F * 1.1
     END-IF
     COMPUTE WS-F = 1 + CL-FOV-EFFECT * (WS-F - 1)
     IF PL-FOV-MOD = 0
         MOVE WS-F TO PL-FOV-MOD
     ELSE
         COMPUTE PL-FOV-MOD = PL-FOV-MOD + (WS-F - PL-FOV-MOD) * 0.5
     END-IF
     COMPUTE PL-FOV-MOD = FUNCTION MIN(1.5, FUNCTION MAX(0.1, PL-FOV-MOD))
     GOBACK.
 END PROGRAM PHYS-FOV.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-CLIMBING.
*> USING CLIENT-STATE, climbing out (1 when the cell of the feet holds a climbable state by its kind in CTBSHAPE.cpy BSH-CLIMB, 59 section 7.3; 2 for scaffolding,
*> which does not hold a sneaking Player, 53 section 5.6).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BELOW               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CLIMBING             BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CLIMBING.
     MOVE 0 TO L-CLIMBING
     COMPUTE WS-X = FUNCTION INTEGER(PL-X)
     COMPUTE WS-Y = FUNCTION INTEGER(PL-Y)
     COMPUTE WS-Z = FUNCTION INTEGER(PL-Z)
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLOCK
     IF BSH-READY = 1 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
*>       BSH-CLIMB (CTBSHAPE.cpy): 1 the climbable tag, 2 scaffolding, 3 ladder, 4 open trapdoor. 59 section 7.3: an open
*>       trapdoor climbs when the block directly below is a ladder whose facing equals the trapdoor's.
         EVALUATE BSH-CLIMB(WS-STATE + 1)
             WHEN 1 WHEN 3
                 MOVE 1 TO L-CLIMBING
             WHEN 2
                 MOVE 2 TO L-CLIMBING
             WHEN 4
                 SUBTRACT 1 FROM WS-Y
                 CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-BELOW WS-SKY WS-BLOCK
                 IF WS-BELOW > 0 AND WS-BELOW < BSH-MAX-STATES
                     IF BSH-CLIMB(WS-BELOW + 1) = 3 AND BSH-FACING(WS-BELOW + 1) = BSH-FACING(WS-STATE + 1)
                         MOVE 1 TO L-CLIMBING
                     END-IF
                 END-IF
         END-EVALUATE
     END-IF
     GOBACK.
 END PROGRAM PHYS-CLIMBING.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-BOX.
*> USING CLIENT-STATE, half width out, height out (FLOAT-LONG): the box of the Player's pose: the row of PLAYER-POSE-BOX
*> (content/src/block-movement.cob; docs/protocol/53 section 2.1, standin-content section 3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EYE                 FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-HALF L-HEIGHT.
     CALL "PLAYER-POSE-BOX" USING PL-POSE L-HALF L-HEIGHT WS-EYE
     GOBACK.
 END PROGRAM PHYS-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-STAND-BOX.
*> USING half width out, height out (FLOAT-LONG): the standing box of the Player: the standing row of PLAYER-POSE-BOX, the one
*> the core's movement check uses (core/src/movement.cob MOVE-POSE-BOX).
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
 END PROGRAM PHYS-STAND-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-EYE.
*> USING pose (BINARY-LONG, Pose enum id), eye height out (FLOAT-LONG, above the feet): the Player's eye height of the pose: the
*> row of PLAYER-POSE-BOX (docs/protocol/53 section 2.1, standin-content section 3).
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
 END PROGRAM PHYS-EYE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-POSE.
*> USING CLIENT-STATE, shift (1 when the sneak key is down): the end of the tick's pose choice (docs/protocol/53 section 3.2) and the
*> crouching flag of the next tick (53 section 3.3), the camera eye height (53 section 7). The swimming box must fit or nothing changes;
*> desired pose crouching with shift (not flying) else standing; a pose whose box does not fit becomes crouching, then swimming (3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DESIRED             BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-STAND-FITS          BINARY-LONG.
 01 WS-CROUCH-FITS         BINARY-LONG.
 01 WS-SWIM-FITS           BINARY-LONG.
 01 WS-TARGET              FLOAT-LONG.
 01 WS-HALF-S              FLOAT-LONG.
 01 WS-HEIGHT-STAND        FLOAT-LONG.
 01 WS-HEIGHT-CROUCH       FLOAT-LONG VALUE 1.5.
 01 WS-HALF-SWIM           FLOAT-LONG VALUE 0.3.
 01 WS-HEIGHT-SWIM         FLOAT-LONG VALUE 0.6.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SHIFT                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SHIFT.
     CALL "PHYS-STAND-BOX" USING WS-HALF-S WS-HEIGHT-STAND
     CALL "PHYS-COLLIDES-BOX" USING CLIENT-STATE PL-X PL-Y PL-Z WS-HALF-SWIM WS-HEIGHT-SWIM WS-HIT
     MOVE 1 TO WS-SWIM-FITS
     IF WS-HIT = 1
         MOVE 0 TO WS-SWIM-FITS
     END-IF
     CALL "PHYS-COLLIDES-BOX" USING CLIENT-STATE PL-X PL-Y PL-Z WS-HALF-S WS-HEIGHT-CROUCH WS-HIT
     MOVE 1 TO WS-CROUCH-FITS
     IF WS-HIT = 1
         MOVE 0 TO WS-CROUCH-FITS
     END-IF
     CALL "PHYS-COLLIDES-BOX" USING CLIENT-STATE PL-X PL-Y PL-Z WS-HALF-S WS-HEIGHT-STAND WS-HIT
     MOVE 1 TO WS-STAND-FITS
     IF WS-HIT = 1
         MOVE 0 TO WS-STAND-FITS
     END-IF
     IF WS-SWIM-FITS = 1
         MOVE 0 TO WS-DESIRED
         IF L-SHIFT = 1 AND PL-FLYING = 0
             MOVE 5 TO WS-DESIRED
         END-IF
         IF PL-GLIDING = 1
             MOVE 1 TO WS-DESIRED
         END-IF
         IF PL-SWIMMING = 1
             MOVE 3 TO WS-DESIRED
         END-IF
         EVALUATE TRUE
             WHEN PL-MODE = 3
                 CONTINUE
             WHEN WS-DESIRED = 0 AND WS-STAND-FITS = 0
                 MOVE 5 TO WS-DESIRED
                 IF WS-CROUCH-FITS = 0
                     MOVE 3 TO WS-DESIRED
                 END-IF
             WHEN WS-DESIRED = 5 AND WS-CROUCH-FITS = 0
                 MOVE 3 TO WS-DESIRED
         END-EVALUATE
         MOVE WS-DESIRED TO PL-POSE
     END-IF
*>   The crouching flag of the next tick (59 section 2.2 step 11, with this tick's shift as its old shift): not flying, not swimming,
*>   the crouching box fits and (shift, or the standing box does not fit). PHYS-MOVE-INPUT (physics-input.cob) slows the input by it.
     MOVE 0 TO PL-SNEAK-FLAG
     IF PL-FLYING = 0 AND PL-SWIMMING = 0 AND WS-CROUCH-FITS = 1 AND (L-SHIFT = 1 OR WS-STAND-FITS = 0)
         MOVE 1 TO PL-SNEAK-FLAG
     END-IF
*>   Moving slowly is also visual crawling: the swimming pose out of the water (53 section 3.3).
     IF PL-POSE = 3 AND PL-IN-WATER = 0
         MOVE 1 TO PL-SNEAK-FLAG
     END-IF
*>   The own model's swim amount (53 section 12.2).
     IF PL-POSE = 3
         COMPUTE PL-SWIM-AMOUNT = FUNCTION MIN(1, PL-SWIM-AMOUNT + 0.09)
     ELSE
         COMPUTE PL-SWIM-AMOUNT = FUNCTION MAX(0, PL-SWIM-AMOUNT - 0.09)
     END-IF
*>   The camera eye: half the gap to the pose's eye height (PHYS-EYE) each tick; the first tick takes it.
     CALL "PHYS-EYE" USING PL-POSE WS-TARGET
     IF PL-EYE = 0
         MOVE WS-TARGET TO PL-EYE
     ELSE
         COMPUTE PL-EYE = PL-EYE + (WS-TARGET - PL-EYE) * 0.5
     END-IF
     GOBACK.
 END PROGRAM PHYS-POSE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-SOLID.
*> USING CLIENT-STATE, block x, y, z, solid out (1 or 0): 1 when the cell has a collision shape (PHYS-CELL-SHAPE).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SHAPE               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-SOLID                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-SOLID.
     CALL "PHYS-CELL-SHAPE" USING CLIENT-STATE L-X L-Y L-Z WS-SHAPE
     MOVE 0 TO L-SOLID
     IF WS-SHAPE NOT = 0
         MOVE 1 TO L-SOLID
     END-IF
     GOBACK.
 END PROGRAM PHYS-SOLID.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EXPLODE-READ.
*> USING CLIENT-STATE, packet (PROTO-PACKET reader): Explode 0x24 (05a): centre (3 doubles), radius (float), block count (Int), the optional knockback
*> (Boolean, then 3 doubles); the particle, sound and block particles after it are not read. A knockback adds its x and z to the horizontal push (PL-KB-X,
*> PL-KB-Z, spent by PHYS-TICK) and its y to the vertical speed (PL-VY).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-RADIUS              FLOAT-SHORT.
 01 WS-BLOCKS              BINARY-LONG.
 01 WS-PRESENT             BINARY-LONG.
 01 WS-KX                  FLOAT-LONG.
 01 WS-KY                  FLOAT-LONG.
 01 WS-KZ                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-X
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Y
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Z
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-RADIUS
     CALL "PB-GET-INT" USING PB-BUFFER WS-BLOCKS
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-PRESENT
     IF WS-PRESENT = 1
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KZ
         COMPUTE PL-KB-X = PL-KB-X + WS-KX
         COMPUTE PL-KB-Z = PL-KB-Z + WS-KZ
         COMPUTE PL-VY = PL-VY + WS-KY
         MOVE 0 TO PL-ON-GROUND
     END-IF
     GOBACK.
 END PROGRAM EXPLODE-READ.
