*> Contract test, provider side, of specs/003-vanilla-movement/contracts/motion-engine.md (content to client and core): the entries
*> MOTION-MOVE (content/src/motion-move.cob) and MOTION-FLUIDS (content/src/motion-travel.cob) against a test world (MOWORLD.cpy)
*> of the standard set. Expected values: docs/protocol/51 sections 6 and 6.1 (collision, step-up with its worked example, axis order),
*> docs/protocol/29a section 8 with the examples E8 and E9 (fluid heights, eyes, current), and the landing bounce as
*> client/src/physics-bounce.cob gives it (unchanged in Foundational). The box is the standard set's player box 0.6 x 1.8, eye 1.62
*> (docs/protocol/53 section 2.1). The cases of the entries a slice builds are added at the head of that slice.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOTION-ENGINE-CONTENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONTENT.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 WS-KEY                  PIC X(40).
 01 WS-PROPS                PIC X(80).
 01 WS-STONE               BINARY-LONG.
 01 WS-SLAB                BINARY-LONG.
 01 WS-SLAB-TOP            BINARY-LONG.
 01 WS-SLIME               BINARY-LONG.
 01 WS-BED                 BINARY-LONG.
 01 WS-WATER0              BINARY-LONG.
 01 WS-WATER1              BINARY-LONG.
 01 WS-WATER2              BINARY-LONG.
 01 WS-LAVA0               BINARY-LONG.
 01 WS-LAVA1               BINARY-LONG.
 01 WS-LAVA2               BINARY-LONG.
 01 WS-X                    BINARY-LONG.
 01 WS-Y                    BINARY-LONG.
 01 WS-Z                    BINARY-LONG.
 01 WS-X0                   BINARY-LONG.
 01 WS-X1                   BINARY-LONG.
 01 WS-Z0                   BINARY-LONG.
 01 WS-Z1                   BINARY-LONG.
 01 WS-VECTOR.
    05 WS-V                 FLOAT-LONG OCCURS 3 TIMES.
 01 WS-KIND                 BINARY-LONG VALUE 0.
 01 WS-FALL-DY              FLOAT-LONG.
 01 WS-FALL-GROUND          BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     CALL "BSH-BUILD"
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STONE
     MOVE "stone_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLAB
     MOVE "stone_slab" TO WS-KEY
     MOVE "type=top,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLAB-TOP
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLIME
     MOVE "red_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-BED
     MOVE "water" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WATER0
     MOVE "water" TO WS-KEY
     MOVE "level=1" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WATER1
     MOVE "water" TO WS-KEY
     MOVE "level=2" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WATER2
     MOVE "lava" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA0
     MOVE "lava" TO WS-KEY
     MOVE "level=1" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA1
     MOVE "lava" TO WS-KEY
     MOVE "level=2" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA2
     SET MW-CELL-PROGRAM TO ENTRY "TEST-MOWORLD-CELL"
     SET MW-MOVING-PROGRAM TO NULL
     MOVE 0 TO MW-HANDLE MW-FAST-LAVA
     MOVE -64 TO MW-MIN-Y
     MOVE 384 TO MW-HEIGHT
     MOVE MO-KIND-OWN TO WS-KIND
*>   A wall (51 section 6: each axis moves as far as the collision shapes allow; a full block gives no candidate height within 0.6).
     CALL "TEST-MOWORLD-RESET"
     MOVE -2 TO WS-X0
     MOVE 3 TO WS-X1
     MOVE 63 TO WS-Y
     MOVE -2 TO WS-Z0
     MOVE 2 TO WS-Z1
     PERFORM LAY-FLOOR
     MOVE 2 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE
     MOVE 2 TO WS-X
     MOVE 65 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     MOVE 1.5 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: a box 0.6 wide at x 0.5 asked to move 1.5 east stops at the wall of x 2: x 1.7" TO TL-CASE
     MOVE 1700000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: the wall: the collided displacement is 1.2 east" TO TL-CASE
     MOVE 1200000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-MOVE-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: the wall: horizontal collision 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-HCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: the wall: the feet stay at y 64" TO TL-CASE
     MOVE 64000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 1000000
     PERFORM ASSERT-N
*>   The worked example of 51 section 6.1: on the ground at y 0, box x 0.35 to 0.95, a bottom slab in the cell x 1, m = (0.2, 0, 0): the move is (0.2, 0.5, 0).
     CALL "TEST-MOWORLD-RESET"
     MOVE -1 TO WS-X0
     MOVE 3 TO WS-X1
     MOVE -1 TO WS-Y
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-FLOOR
     MOVE 1 TO WS-X
     MOVE 0 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-SLAB
     PERFORM NEW-PLAYER
     MOVE 0.65 TO MO-X
     MOVE 0 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0 TO MWC-FEET-Y
     MOVE 0.2 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: 51 6.1 example, bottom slab: x 0.85" TO TL-CASE
     MOVE 850000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 51 6.1 example, bottom slab: y 0.5 (the candidate height 0.5)" TO TL-CASE
     MOVE 500000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 51 6.1 example, bottom slab: horizontal collision 0 after the step" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-HCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The same place with a full block: the only candidate is 1.0, above 0.6: the result is the plain move (0.05, 0, 0).
     MOVE 1 TO WS-X
     MOVE 0 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE
     PERFORM NEW-PLAYER
     MOVE 0.65 TO MO-X
     MOVE 0 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0 TO MWC-FEET-Y
     MOVE 0.2 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: 51 6.1 example, full block: x 0.7" TO TL-CASE
     MOVE 700000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 51 6.1 example, full block: y 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 51 6.1 example, full block: horizontal collision 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-HCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   A top slab (boxes from 0.5 to 1.0): the candidate 0.5 is tried and gains nothing (the slab still blocks the raised box); the plain move stays.
     MOVE 1 TO WS-X
     MOVE 0 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-SLAB-TOP
     PERFORM NEW-PLAYER
     MOVE 0.65 TO MO-X
     MOVE 0 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0 TO MWC-FEET-Y
     MOVE 0.2 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: top slab: the candidate 0.5 does not win: x 0.7" TO TL-CASE
     MOVE 700000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: top slab: y 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 1000000
     PERFORM ASSERT-N
*>   Not on the ground no step is tried (51 6.1 step 4).
     MOVE 1 TO WS-X
     MOVE 0 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-SLAB
     PERFORM NEW-PLAYER
     MOVE 0.65 TO MO-X
     MOVE 0 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-ON-GROUND
     MOVE 0 TO MWC-FEET-Y
     MOVE 0.2 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: bottom slab, on ground 0: no step, x 0.7" TO TL-CASE
     MOVE 700000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: bottom slab, on ground 0: y 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 1000000
     PERFORM ASSERT-N
*>   The axis order of 51 section 6.1: Z then X when |dx| < |dz|, else X then Z. A block diagonally ahead at (1, 64, 1) stops the axis that moves second.
     CALL "TEST-MOWORLD-RESET"
     MOVE -1 TO WS-X0
     MOVE 3 TO WS-X1
     MOVE 63 TO WS-Y
     MOVE -1 TO WS-Z0
     MOVE 3 TO WS-Z1
     PERFORM LAY-FLOOR
     MOVE 1 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 1 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE
     MOVE 1 TO WS-X
     MOVE 65 TO WS-Y
     MOVE 1 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     MOVE 0.4 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0.5 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: m = (0.4, 0, 0.5): z moves first to 1.0" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Z * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: m = (0.4, 0, 0.5): x is stopped at 0.7" TO TL-CASE
     MOVE 700000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     MOVE 0.5 TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE 0.4 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: m = (0.5, 0, 0.4): x moves first to 1.0" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: m = (0.5, 0, 0.4): z is stopped at 0.7" TO TL-CASE
     MOVE 700000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Z * 1000000
     PERFORM ASSERT-N
*>   A downward move stopped by a floor is a landing.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64.3 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-ON-GROUND
     MOVE 64.3 TO MWC-FEET-Y
     MOVE -0.5 TO MO-VY
     MOVE 0 TO WS-V(1)
     MOVE -0.5 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: falling 0.5 from 0.3 above stone: y 64" TO TL-CASE
     MOVE 64000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: falling onto stone: vertical collision 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-VCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: falling onto stone: landed 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: falling onto stone: the vertical velocity is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VY * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: falling onto stone: the landing cell holds stone" TO TL-CASE
     MOVE WS-STONE TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   MOTION-FALL, the server's fall bookkeeping for one position packet (59 section 12.1): a packet 1.5 down without the ground
*>   flag accumulates, the next one 2 down with the flag lands with 3.5 on the stone, an upward packet resets.
     PERFORM NEW-PLAYER
     MOVE 1 TO MO-FALL-MODE
     MOVE 0.5 TO MO-X
     MOVE 66 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE -1.5 TO WS-FALL-DY
     MOVE 0 TO WS-FALL-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-FALL-DY WS-FALL-GROUND
     MOVE "contract motion engine: MOTION-FALL: a packet 1.5 down in the air: fall distance 1.5" TO TL-CASE
     MOVE 1500000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-FALL-DISTANCE * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: MOTION-FALL: a packet in the air: landed 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 64 TO MO-Y
     MOVE -2 TO WS-FALL-DY
     MOVE 1 TO WS-FALL-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-FALL-DY WS-FALL-GROUND
     MOVE "contract motion engine: MOTION-FALL: a packet 2 down with the ground flag: landed 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: MOTION-FALL: the landing distance is 3.5" TO TL-CASE
     MOVE 3500000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-LAND-DISTANCE * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: MOTION-FALL: the landing cell holds stone" TO TL-CASE
     MOVE WS-STONE TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: MOTION-FALL: after the landing the fall distance is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-FALL-DISTANCE * 1000000
     PERFORM ASSERT-N
     MOVE 2 TO MO-FALL-DISTANCE
     MOVE 0.5 TO WS-FALL-DY
     MOVE 0 TO WS-FALL-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-FALL-DY WS-FALL-GROUND
     MOVE "contract motion engine: MOTION-FALL: an upward packet resets the fall distance" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-FALL-DISTANCE * 1000000
     PERFORM ASSERT-N
*>   The bounce of client/src/physics-bounce.cob: v -0.5, moved -0.3, restitution 1.0 (slime_block, BSH-BOUNCE 1000): ratio 0.6, (0.6 x 0.08 + 0.5) x (1 - 0.6 x 0.02) x 1.0 = 0.541424.
     MOVE 0 TO WS-X
     MOVE 63 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-SLIME
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64.3 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-ON-GROUND
     MOVE 64.3 TO MWC-FEET-Y
     MOVE -0.5 TO MO-VY
     MOVE 0 TO WS-V(1)
     MOVE -0.5 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: landing on a slime block at -0.5 after 0.3: vertical velocity 0.541424" TO TL-CASE
     MOVE 541424 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VY * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: landing on a slime block: landed 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64.3 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-ON-GROUND
     MOVE 64.3 TO MWC-FEET-Y
     MOVE -0.5 TO MO-VY
     MOVE 1 TO MO-SHIFT
     MOVE 0 TO WS-V(1)
     MOVE -0.5 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: landing on a slime block with shift held: vertical velocity 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VY * 1000000
     PERFORM ASSERT-N
     MOVE 0 TO WS-X
     MOVE 63 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-BED
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 63.8625 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-ON-GROUND
     MOVE 63.8625 TO MWC-FEET-Y
*>   A bed (restitution 0.75, top at 9/16): from 0.3 above it: 0.541424 x 0.75 = 0.406068.
     MOVE -0.5 TO MO-VY
     MOVE 0 TO WS-V(1)
     MOVE -0.5 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: landing on a bed at -0.5 after 0.3: vertical velocity 0.406068" TO TL-CASE
     MOVE 406068 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VY * 1000000
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 63.6025 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-ON-GROUND
     MOVE 63.6025 TO MWC-FEET-Y
     MOVE -0.05 TO MO-VY
     MOVE 0 TO WS-X
     MOVE 63 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-SLIME
     MOVE 64.04 TO MO-Y
     MOVE 0 TO WS-V(1)
     MOVE -0.05 TO WS-V(2)
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE "contract motion engine: landing on a slime block at -0.05 (not above the gravity 0.08): vertical velocity 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VY * 1000000
     PERFORM ASSERT-N
*>   Fluids: 29a section 8, examples E8 and E9: a flowing cell of amount 7 (level 1) at (1, 64, 0), a source to the west, amount 6 (level 2) to the east, air north and south over a solid floor; a player at rest in the cell.
     CALL "TEST-MOWORLD-RESET"
     MOVE -1 TO WS-X0
     MOVE 3 TO WS-X1
     MOVE 63 TO WS-Y
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-FLOOR
     MOVE 0 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-WATER0
     MOVE 1 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-WATER1
     MOVE 2 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-WATER2
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     MOVE 5 TO MO-FALL-DISTANCE
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "contract motion engine: 29a E9: water height 7/9 = 0.777778" TO TL-CASE
     MOVE 777778 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-WATER-HEIGHT * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9: in water 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-IN-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9: in lava 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-IN-LAVA TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9: eyes in water 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-EYES-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9: the current adds 0.014 east to the velocity" TO TL-CASE
     MOVE 14000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9: no current along z" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VZ * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a 8.3 step 2: in water the fall distance is reset" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-FALL-DISTANCE * 1000000
     PERFORM ASSERT-N
*>   The same in lava (E9): 0.0023333 is below 0.0045 and the player is at rest: the current is 0.0045; in a dimension with fast lava 0.007.
     MOVE 0 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-LAVA0
     MOVE 1 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-LAVA1
     MOVE 2 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-LAVA2
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "contract motion engine: 29a E9 in lava: lava height 0.777778" TO TL-CASE
     MOVE 777778 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-LAVA-HEIGHT * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9 in lava: in lava 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-IN-LAVA TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9 in lava: in water 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-IN-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: 29a E9 in lava: the current is lifted to 0.0045" TO TL-CASE
     MOVE 4500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 1000000
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     MOVE 1 TO MW-FAST-LAVA
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE 0 TO MW-FAST-LAVA
     MOVE "contract motion engine: 29a 8.3 fast lava: the current is 0.007" TO TL-CASE
     MOVE 7000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 1000000
     PERFORM ASSERT-N
*>   Two water sources above each other: the lower cell is full (the same fluid above), the upper 8/9: height 1.888889; the eye at 1.62 is in the upper cell.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-X0
     MOVE 2 TO WS-X1
     MOVE 63 TO WS-Y
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-FLOOR
     MOVE 1 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-WATER0
     MOVE 1 TO WS-X
     MOVE 65 TO WS-Y
     MOVE 0 TO WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-WATER0
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "contract motion engine: two sources: water height 1.888889" TO TL-CASE
     MOVE 1888889 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-WATER-HEIGHT * 1000000
     PERFORM ASSERT-N
     MOVE "contract motion engine: two sources: eyes in water 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-EYES-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: two sources: a lone column has no current" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 1000000
     PERFORM ASSERT-N
*>   No fluid at the box: everything is 0.
     CALL "TEST-MOWORLD-RESET"
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 64 TO MWC-FEET-Y
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "contract motion engine: no fluid: in water 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-IN-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine: no fluid: water height 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-WATER-HEIGHT * 1000000
     PERFORM ASSERT-N
     STOP RUN.

 NEW-PLAYER.
     INITIALIZE MO-STATE
     MOVE -1 TO MO-JUMP-BOOST MO-LEVITATION
     MOVE 0 TO MWC-FEET-Y MWC-FALL-DISTANCE MWC-DESCENDING MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP.

 LAY-FLOOR.
     PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
         PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
             CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE
         END-PERFORM
     END-PERFORM.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOTION-ENGINE-CONTENT.
 COPY TESTSTATE.
 COPY MOWORLD.
