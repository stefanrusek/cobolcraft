*> The motion state of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md sections 1 and 3;
*> docs/protocol/59-player-movement-simulation.md section 1). The record MO-STATE of level-10 items with the
*> prefix MO-. A caller that keeps the items inside a group of its own removes the 01 line:
*> COPY CTMOTION REPLACING ==01 MO-STATE.== BY ==== (and LEADING ==MO-== BY ... where it keeps its own names).
*> Position and velocity (caller and engine):
*>   MO-X, MO-Y, MO-Z           the feet position.
*>   MO-VX, MO-VY, MO-VZ        the velocity.
*>   MO-MOVE-X, -Y, -Z          the collided displacement of the last move.
*>   MO-TICK-X, -Y, -Z          the position at the start of the tick (59 section 9.2), set by the caller.
*> Input (caller; all zero on the server):
*>   MO-STRAFE, MO-FORWARD      the impulses; MO-JUMPING, MO-SHIFT 1 or 0; MO-YAW, MO-PITCH in degrees.
*> Modes (caller):
*>   MO-SPRINTING, MO-SWIMMING, MO-FLYING, MO-SPECTATOR, MO-MAY-FLY   1 or 0; MO-POSE the Pose enum id;
*>   MO-FLY-SPEED               the flying speed of the abilities; MO-SNOW-BOOTS 1 when leather boots are worn.
*> Attributes (caller): MO-ATTR-SPEED movement speed, MO-ATTR-SNEAK sneaking speed, MO-ATTR-WATER water movement
*>   efficiency, MO-ATTR-EFFICIENCY movement efficiency.
*> Effects (caller): MO-JUMP-BOOST, MO-LEVITATION the amplifier or -1; MO-SLOW-FALLING, MO-DOLPHIN, MO-WEAVING 1 or 0.
*> Collision results (engine): MO-ON-GROUND, MO-HCOLL (horizontal), MO-MINOR (minor horizontal), MO-VCOLL (vertical);
*>   MO-SUPPORT 1 with the supporting block's cell in MO-SUPPORT-X, -Y, -Z; MO-SUPPORT-NONE the no-block flag.
*> Fall: MO-FALL-DISTANCE (engine; the caller clears it for a new player); MO-FALL-MODE (caller): 0 the move accumulates
*>   the distance (the client), 1 the move only resets it (the server).
*> Block state (engine): MO-STUCK-X, -Y, -Z the stuck multiplier; MO-SNOW-NOW, MO-SNOW-LAST in powder snow now and last
*>   tick; MO-REC-COUNT movement records of the tick in MO-REC (start, end, requested movement, 1 when it has one).
*> Timers (engine): MO-JUMP-DELAY the ground jump delay in ticks.
*> Fluids (engine): MO-WATER-HEIGHT, MO-LAVA-HEIGHT; MO-EYES-WATER, MO-EYES-LAVA; MO-IN-WATER, MO-IN-LAVA.
*> Landing output (engine, section 3): MO-LANDED 1 when the call found a landing, MO-LAND-DISTANCE the fall distance at
*>   the landing, MO-LAND-STATE the landing cell's block state. The caller deals damage.
*> Piston accumulators (engine; 30 part 3 section 8.3): MO-PISTON-X, -Y, -Z of the game tick; the pass of the player's tick
*>   (MOTION-BLOCKS) starts a new game tick: it zeroes them and counts the ticks in MO-PISTON-TIME.
*> The mover kinds of MOTION-MOVE (contracts/motion-engine.md section 3): the entity's own move, a replayed move of the
*> server, a piston's push, a shulker lid's push.
 78 MO-MAX-RECORDS                VALUE 8.
 78 MO-KIND-OWN                   VALUE 0.
 78 MO-KIND-REPLAYED              VALUE 1.
 78 MO-KIND-PISTON                VALUE 2.
 78 MO-KIND-SHULKER               VALUE 3.
 01 MO-STATE.
       10 MO-X                    FLOAT-LONG.
       10 MO-Y                    FLOAT-LONG.
       10 MO-Z                    FLOAT-LONG.
       10 MO-VX                   FLOAT-LONG.
       10 MO-VY                   FLOAT-LONG.
       10 MO-VZ                   FLOAT-LONG.
       10 MO-MOVE-X               FLOAT-LONG.
       10 MO-MOVE-Y               FLOAT-LONG.
       10 MO-MOVE-Z               FLOAT-LONG.
       10 MO-TICK-X               FLOAT-LONG.
       10 MO-TICK-Y               FLOAT-LONG.
       10 MO-TICK-Z               FLOAT-LONG.
       10 MO-STRAFE               FLOAT-LONG.
       10 MO-FORWARD              FLOAT-LONG.
       10 MO-JUMPING              BINARY-LONG.
       10 MO-SHIFT                BINARY-LONG.
       10 MO-YAW                  FLOAT-LONG.
       10 MO-PITCH                FLOAT-LONG.
       10 MO-SPRINTING            BINARY-LONG.
       10 MO-SWIMMING             BINARY-LONG.
       10 MO-FLYING               BINARY-LONG.
       10 MO-SPECTATOR            BINARY-LONG.
       10 MO-MAY-FLY              BINARY-LONG.
       10 MO-POSE                 BINARY-LONG.
       10 MO-FLY-SPEED            FLOAT-LONG.
       10 MO-SNOW-BOOTS           BINARY-LONG.
       10 MO-ATTR-SPEED           FLOAT-LONG.
       10 MO-ATTR-SNEAK           FLOAT-LONG.
       10 MO-ATTR-WATER           FLOAT-LONG.
       10 MO-ATTR-EFFICIENCY      FLOAT-LONG.
       10 MO-JUMP-BOOST           BINARY-LONG.
       10 MO-LEVITATION           BINARY-LONG.
       10 MO-SLOW-FALLING         BINARY-LONG.
       10 MO-DOLPHIN              BINARY-LONG.
       10 MO-WEAVING              BINARY-LONG.
       10 MO-ON-GROUND            BINARY-LONG.
       10 MO-HCOLL                BINARY-LONG.
       10 MO-MINOR                BINARY-LONG.
       10 MO-VCOLL                BINARY-LONG.
       10 MO-SUPPORT              BINARY-LONG.
       10 MO-SUPPORT-X            BINARY-LONG.
       10 MO-SUPPORT-Y            BINARY-LONG.
       10 MO-SUPPORT-Z            BINARY-LONG.
       10 MO-SUPPORT-NONE         BINARY-LONG.
       10 MO-FALL-DISTANCE        FLOAT-LONG.
       10 MO-FALL-MODE            BINARY-LONG.
       10 MO-STUCK-X              FLOAT-LONG.
       10 MO-STUCK-Y              FLOAT-LONG.
       10 MO-STUCK-Z              FLOAT-LONG.
       10 MO-SNOW-NOW             BINARY-LONG.
       10 MO-SNOW-LAST            BINARY-LONG.
       10 MO-REC-COUNT            BINARY-LONG.
       10 MO-REC OCCURS 8 TIMES.
          15 MO-REC-FROM          FLOAT-LONG OCCURS 3 TIMES.
          15 MO-REC-TO            FLOAT-LONG OCCURS 3 TIMES.
          15 MO-REC-ASKED         FLOAT-LONG OCCURS 3 TIMES.
          15 MO-REC-HAS-ASKED     BINARY-LONG.
       10 MO-JUMP-DELAY           BINARY-LONG.
       10 MO-WATER-HEIGHT         FLOAT-LONG.
       10 MO-LAVA-HEIGHT          FLOAT-LONG.
       10 MO-EYES-WATER           BINARY-LONG.
       10 MO-EYES-LAVA            BINARY-LONG.
       10 MO-IN-WATER             BINARY-LONG.
       10 MO-IN-LAVA              BINARY-LONG.
       10 MO-LANDED               BINARY-LONG.
       10 MO-LAND-DISTANCE        FLOAT-LONG.
       10 MO-LAND-STATE           BINARY-LONG.
       10 MO-PISTON-X             FLOAT-LONG.
       10 MO-PISTON-Y             FLOAT-LONG.
       10 MO-PISTON-Z             FLOAT-LONG.
       10 MO-PISTON-TIME          BINARY-DOUBLE.
