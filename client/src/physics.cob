*> The local player's controls and physics (client-surface section 3; docs/protocol/59-player-movement-simulation.md;
*> specs/003-vanilla-movement/contracts/motion-engine.md). PHYS-INPUT runs every frame on the world screen:
*> the captured cursor's delta turns (yaw += 0.15 x dx) and looks (pitch += 0.15 x dy, from -90 up
*> to 90 down) in degrees per pixel; a Space press is kept for the next tick (the latch PL-JUMP).
*> PHYS-TICK runs every client tick once the player is
*> loaded, in the order of 59 section 2.2 for the steps the client has:
*>   - the position at the start of the tick is kept (step 1; PL-TICK-X, -Y, -Z);
*>   - the push out of suffocating blocks (step 14; MOTION-PUSH-OUT), the sprint (steps 9, 15, 16; PHYS-SPRINT), the flight toggle (step 17; PHYS-FLY-TOGGLE), the flight vertical input
*>     (steps 20, 21; MOTION-FLY-INPUT);
*>   - the fluid update (step 5; PHYS-FLUID) and the swimming flag (step 6; 53 section 4);
*>   - an elytra glide (17 section 3.13; physics-glide.cob): Space pressed in the air with an elytra worn starts it (PHYS-GLIDE-START,
*>     from PHYS-INPUT, survival-like players without mayfly only), and while PL-GLIDING PHYS-GLIDE replaces the rest of the tick;
*>   - the keys (step 12; PHYS-KEYS, physics-input.cob);
*>   - the push of an Explode packet's knockback (PL-KB-X, PL-KB-Z) is added to the velocity and cleared;
*>   - in a fluid and not flying, the fluid step PHYS-TICK-FLUID of this file (13 section 1.3, 18 section 3.2);
*>   - otherwise the velocity clean-up (step 23; MOTION-CLEANUP), the input (step 24; PHYS-MOVE-INPUT), the jump decision (step 25;
*>     MOTION-JUMP) and the travel with the move, the collision, the block speed factor, gravity and drag inside (step 27;
*>     MOTION-TRAVEL, content/src/motion-travel.cob, motion-move.cob). The engine works on the motion state PL-MOTION
*>     (CLSTATE.cpy) and sets the on-ground and collision flags;
*>   - on a climbable block (ladder, vines, scaffolding: 13 section 1.3) the velocity is clamped before the travel: 0.15 sideways, no
*>     faster than 0.15 down and not down at all while sneaking; blocked sideways or with Space held the vertical speed becomes 0.2
*>     before the tick's gravity;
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
 01 WS-FLUID               BINARY-LONG.
 01 WS-WAS-GROUND          BINARY-LONG.
 01 WS-CLIMB               BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-LIMIT               FLOAT-LONG VALUE 29999999.
 01 WS-CLIMB-SIDE          FLOAT-LONG VALUE 0.15.
 01 WS-CLIMB-UP            FLOAT-LONG VALUE 0.2.
 01 WS-GRAVITY             FLOAT-LONG VALUE 0.08.
 01 WS-DRAG-Y              FLOAT-LONG VALUE 0.98.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE PL-X TO PL-TICK-X
     MOVE PL-Y TO PL-TICK-Y
     MOVE PL-Z TO PL-TICK-Z
*>   "Under water" of this tick (59 section 2.2 step 3): the eyes of the fluid update before this one.
     MOVE PL-EYES-WATER TO PL-UNDER-WATER
     CALL "PHYS-FLUID" USING CLIENT-STATE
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
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     IF PL-MODE NOT = 3
         CALL "MOTION-PUSH-OUT" USING PL-MOTION MW-WORLD
     END-IF
*>   The sprint (59 section 5; steps 9, 15 and 16).
     CALL "PHYS-SPRINT" USING CLIENT-STATE WS-MX WS-MZ WS-JUMP WS-SNEAK
*>   Gliding (17 section 3.13): the flight step replaces the walking step; it hands the tick back to the walking step when the glide ended.
     IF PL-GLIDING = 1
         CALL "PHYS-GLIDE" USING CLIENT-STATE
         IF PL-GLIDING = 1
             MOVE 0 TO WS-SNEAK
             CALL "PHYS-POSE" USING CLIENT-STATE WS-SNEAK
             CALL "PHYS-FOV" USING CLIENT-STATE
             GOBACK
         END-IF
     END-IF
*>   The flight toggle (step 17), then the flight vertical input and the fall distance of a flying Player (steps 20 and 21).
     CALL "PHYS-FLY-TOGGLE" USING CLIENT-STATE WS-JUMP MW-WORLD
     MOVE WS-JUMP TO PL-JUMPING
     MOVE WS-SNEAK TO PL-SHIFT
     CALL "MOTION-FLY-INPUT" USING PL-MOTION
     MOVE 0 TO WS-FLUID
     IF PL-FLYING = 0
         IF PL-IN-WATER = 1
             MOVE 1 TO WS-FLUID
         END-IF
         IF PL-IN-LAVA = 1
             MOVE 2 TO WS-FLUID
         END-IF
     END-IF
*>   The push of an Explode packet's knockback joins the velocity.
     COMPUTE PL-VX = PL-VX + PL-KB-X
     COMPUTE PL-VZ = PL-VZ + PL-KB-Z
     MOVE 0 TO PL-KB-X PL-KB-Z
     MOVE PL-ON-GROUND TO WS-WAS-GROUND
*>   The collision context of the tick (51 section 1.8.2): the entity bottom and the descending flag as they are when the move starts.
     MOVE PL-Y TO PL-CTX-Y
     MOVE WS-SNEAK TO PL-CTX-DESC
     IF WS-FLUID > 0
         CALL "PHYS-TICK-FLUID" USING CLIENT-STATE WS-MX WS-MZ WS-JUMP WS-SNEAK WS-FLUID
     ELSE
         CALL "MOTION-CLEANUP" USING PL-MOTION MW-WORLD
         CALL "PHYS-MOVE-INPUT" USING CLIENT-STATE WS-MX WS-MZ WS-JUMP WS-SNEAK
         CALL "MOTION-JUMP" USING PL-MOTION MW-WORLD
*>       On a climbable block (13 section 1.3) the velocity is clamped.
         MOVE 0 TO WS-CLIMB
         IF PL-FLYING = 0
             CALL "PHYS-CLIMBING" USING CLIENT-STATE WS-CLIMB
         END-IF
         IF WS-CLIMB > 0
             COMPUTE PL-VX = FUNCTION MIN(WS-CLIMB-SIDE, FUNCTION MAX(0 - WS-CLIMB-SIDE, PL-VX))
             COMPUTE PL-VZ = FUNCTION MIN(WS-CLIMB-SIDE, FUNCTION MAX(0 - WS-CLIMB-SIDE, PL-VZ))
             COMPUTE PL-VY = FUNCTION MAX(0 - WS-CLIMB-SIDE, PL-VY)
             IF WS-SNEAK = 1 AND WS-CLIMB = 1
                 COMPUTE PL-VY = FUNCTION MAX(0, PL-VY)
             END-IF
         END-IF
         CALL "MOTION-TRAVEL" USING PL-MOTION MW-WORLD
*>       Climbing: blocked sideways against the ladder, or Space held, the vertical speed becomes 0.2 before this tick's gravity (13 section 1.3).
         IF WS-CLIMB > 0 AND (PL-HCOLL = 1 OR WS-JUMP = 1)
             COMPUTE PL-VY = (WS-CLIMB-UP - WS-GRAVITY) * WS-DRAG-Y
         END-IF
     END-IF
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
 PROGRAM-ID. PHYS-TICK-FLUID.
*> USING CLIENT-STATE, mx, mz, jump, shift (the keys of the tick, PHYS-KEYS), fluid (1 water, 2 lava): the tick's movement of a
*> player in a fluid who is not flying (13 section 1.3; 18 section 3.2). The input accelerates by 0.02 a tick (0.3 of it with the
*> crouching flag) along the facing, with the current's push (PL-PUSH-X, PL-PUSH-Z); the speed is kept in PL-VX, PL-VY and PL-VZ.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DRAG                FLOAT-LONG.
 01 WS-DEPTH               FLOAT-LONG.
 01 WS-RAISED              FLOAT-LONG.
 01 WS-RX                  FLOAT-LONG.
 01 WS-RZ                  FLOAT-LONG.
 01 WS-SPEED               FLOAT-LONG.
 01 WS-LENGTH              FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG.
 01 WS-HX                  FLOAT-LONG.
 01 WS-HZ                  FLOAT-LONG.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-BELOW               FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-LOOK-Y              FLOAT-LONG.
 01 WS-K                   FLOAT-LONG.
 01 WS-ABOVE               BINARY-LONG.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-ZERO2               FLOAT-LONG VALUE 0.
 01 WS-REACH               FLOAT-LONG VALUE 0.6.
 01 WS-FALL                BINARY-LONG.
 01 WS-LANDED              BINARY-LONG.
 01 WS-VECTOR.
    05 WS-V                FLOAT-LONG OCCURS 3 TIMES.
 COPY CTMOTION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MX                   BINARY-LONG.
 01 L-MZ                   BINARY-LONG.
 01 L-JUMP                 BINARY-LONG.
 01 L-SNEAK                BINARY-LONG.
 01 L-FLUID                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-MX L-MZ L-JUMP L-SNEAK L-FLUID.
     MOVE 0.02 TO WS-SPEED
*>   Moving slowly (53 section 6.1: the crouching flag of the keys of the tick before) takes 0.3 of the speed.
     IF PL-SNEAK-FLAG = 1
         COMPUTE WS-SPEED = WS-SPEED * 0.3
     END-IF
     MOVE 0 TO WS-HX WS-HZ
     COMPUTE WS-LENGTH = FUNCTION SQRT(L-MZ ** 2 + L-MX ** 2)
     IF WS-LENGTH > 0
         COMPUTE WS-YAW = PL-YAW * FUNCTION PI / 180
         COMPUTE WS-HX = (0 - L-MZ * FUNCTION SIN(WS-YAW) + L-MX * FUNCTION COS(WS-YAW))
             * WS-SPEED / WS-LENGTH
         COMPUTE WS-HZ = (L-MZ * FUNCTION COS(WS-YAW) + L-MX * FUNCTION SIN(WS-YAW))
             * WS-SPEED / WS-LENGTH
     END-IF
*>   Space adds 0.04 of vertical speed in a fluid deeper than 0.4 or off the ground (a jump from the ground in a shallower
*>   one); sneaking in water takes 0.04 off (13 section 1.3).
     COMPUTE PL-VX = PL-VX + PL-PUSH-X + WS-HX
     COMPUTE PL-VZ = PL-VZ + PL-PUSH-Z + WS-HZ
     MOVE PL-WATER-HEIGHT TO WS-DEPTH
     IF L-FLUID = 2
         MOVE PL-LAVA-HEIGHT TO WS-DEPTH
     END-IF
     IF L-JUMP = 1
         IF WS-DEPTH > 0.4 OR PL-ON-GROUND = 0
             COMPUTE PL-VY = PL-VY + 0.04
         ELSE
             MOVE 0.42 TO PL-VY
         END-IF
     END-IF
     IF L-SNEAK = 1 AND L-FLUID = 1
         COMPUTE PL-VY = PL-VY - 0.04
     END-IF
     MOVE PL-VX TO WS-HX
     MOVE PL-VZ TO WS-HZ
*>   Swimming steers the vertical speed toward the look direction (53 section 9.1): k 0.085 looking down past -0.2, else 0.06; skipped looking
*>   up without Space when the point 0.9 above the feet is out of the water.
     IF PL-SWIMMING = 1
         COMPUTE WS-LOOK-Y = 0 - FUNCTION SIN(PL-PITCH * FUNCTION PI / 180)
         MOVE 0.06 TO WS-K
         IF WS-LOOK-Y < -0.2
             MOVE 0.085 TO WS-K
         END-IF
         IF NOT (WS-LOOK-Y > 0 AND L-JUMP = 0 AND PL-WATER-HEIGHT < 0.9)
             COMPUTE PL-VY = PL-VY + (WS-LOOK-Y - PL-VY) * WS-K
         END-IF
     END-IF
     MOVE PL-VY TO WS-DY
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE PL-VY TO WS-V(2)
     CALL "PHYS-WORLD-MOVE" USING CLIENT-STATE WS-VECTOR L-SNEAK MO-STATE
*>   A downward move stopped by a floor: the speed becomes the bounce of the block (MOTION-BOUNCE, content/src/motion-move.cob) or 0.
*>   That is a landing (docs/protocol/18 section 3): the tick reports the ground even when the horizontal move that follows takes
*>   the box off the step it landed on.
     MOVE 0 TO WS-LANDED
     IF MO-VCOLL = 1
         MOVE MO-LANDED TO WS-LANDED
         MOVE MO-VY TO PL-VY
     END-IF
*>   Sneaking at an edge (53 section 5): not rising, above the ground (on it, or ground within 0.6 below).
     IF L-SNEAK = 1 AND WS-DY <= 0
         MOVE PL-ON-GROUND TO WS-ABOVE
         IF WS-ABOVE = 0
             CALL "PHYS-CAN-FALL" USING CLIENT-STATE WS-ZERO WS-ZERO2 WS-REACH WS-FALL
             COMPUTE WS-ABOVE = 1 - WS-FALL
         END-IF
         IF WS-ABOVE = 1
             CALL "PHYS-BACKOFF" USING CLIENT-STATE WS-HX WS-HZ
         END-IF
     END-IF
*>   The horizontal move with the step-up (MOTION-MOVE). An axis was blocked when the collided displacement differs from the wanted one.
     MOVE WS-HX TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE WS-HZ TO WS-V(3)
     CALL "PHYS-WORLD-MOVE" USING CLIENT-STATE WS-VECTOR L-SNEAK MO-STATE
     MOVE MO-HCOLL TO PL-HCOLL
     MOVE 0 TO WS-BX WS-BLOCKED
     IF MO-HCOLL = 1
         IF FUNCTION ABS(MO-MOVE-X - WS-HX) > 0.000000001
             MOVE 1 TO WS-BX
         END-IF
         IF FUNCTION ABS(MO-MOVE-Z - WS-HZ) > 0.000000001
             MOVE 1 TO WS-BLOCKED
         END-IF
     END-IF
     MOVE WS-HX TO PL-MOVE-X
     MOVE WS-HZ TO PL-MOVE-Z
*>   The fluid's drag (18 section 3.2): water 0.8 on every axis (0.9 horizontally while sprinting) then, falling, 0.005 off the
*>   vertical speed; lava 0.5 (0.5, 0.8, 0.5 in lava not deeper than 0.4, then the falling adjustment) and 0.02 off the vertical
*>   speed. A blocked horizontal axis stops; a horizontal collision with the box 0.6 higher free sets the vertical speed to 0.3.
     IF WS-BX = 1
         MOVE 0 TO PL-VX
     END-IF
     IF WS-BLOCKED = 1
         MOVE 0 TO PL-VZ
     END-IF
     EVALUATE TRUE
         WHEN L-FLUID = 1
             MOVE 0.8 TO WS-DRAG
             IF PL-SPRINTING = 1
                 MOVE 0.9 TO WS-DRAG
             END-IF
             COMPUTE PL-VX = PL-VX * WS-DRAG
             COMPUTE PL-VZ = PL-VZ * WS-DRAG
             COMPUTE PL-VY = PL-VY * 0.8
             IF PL-VY <= 0 AND PL-SPRINTING = 0
                 COMPUTE PL-VY = PL-VY - 0.005
             END-IF
         WHEN PL-LAVA-HEIGHT > 0.4
             COMPUTE PL-VX = PL-VX * 0.5
             COMPUTE PL-VZ = PL-VZ * 0.5
             COMPUTE PL-VY = PL-VY * 0.5 - 0.02
         WHEN OTHER
             COMPUTE PL-VX = PL-VX * 0.5
             COMPUTE PL-VZ = PL-VZ * 0.5
             COMPUTE PL-VY = PL-VY * 0.8
             IF PL-VY <= 0
                 COMPUTE PL-VY = PL-VY - 0.005
             END-IF
             COMPUTE PL-VY = PL-VY - 0.02
     END-EVALUATE
     IF PL-HCOLL = 1
         COMPUTE WS-RAISED = PL-Y + 0.6
         COMPUTE WS-RX = PL-X + PL-VX
         COMPUTE WS-RZ = PL-Z + PL-VZ
         CALL "PHYS-COLLIDES" USING CLIENT-STATE WS-RX WS-RAISED WS-RZ WS-HIT
         IF WS-HIT = 0
             MOVE 0.3 TO PL-VY
         END-IF
     END-IF
     COMPUTE WS-BELOW = PL-Y - 0.001
     CALL "PHYS-COLLIDES" USING CLIENT-STATE PL-X WS-BELOW PL-Z WS-HIT
     MOVE WS-HIT TO PL-ON-GROUND
     IF WS-LANDED = 1
         MOVE 1 TO PL-ON-GROUND
     END-IF
     GOBACK.
 END PROGRAM PHYS-TICK-FLUID.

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
