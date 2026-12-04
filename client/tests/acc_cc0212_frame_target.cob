*> Acceptance test of CC-0212 (docs/protocol/61-crosshair-entity-pick.md sections 2.5 to 2.7, 3, 4.3, 5.2 and 5.3; 44 part 9 sections 5.3 and 5.4): the crosshair picks the entities
*> that are pickable by the rule of 61 section 4.3, and tests an item frame, a glow item frame and a painting against the box of its facing (61 sections 5.2 and 5.3), not against the
*> registry size. The player stands at y 10 (the eye in the row y 11) and looks along +Z, straight down or straight up; the frame is in a block on that ray.
*>   Frame, facing NORTH or SOUTH, block (0, 11, 3): the box spans x 0.125 to 0.875: a ray at x 0.8 enters it (the registry size 0.5 x 0.5 would end at 0.75), one at x 0.9 does not.
*>   Frame, facing WEST: the box spans x 0.9375 to 1: a ray at x 0.96 enters it, one at x 0.9 does not. Facing EAST: x 0 to 0.0625: 0.03 enters, 0.1 does not.
*>   Frame, facing UP in the player's own block (0, 10, 0), seen straight down, and facing DOWN in block (0, 13, 0), seen straight up: x 0.8 enters, x 0.9 does not.
*>   Painting 2 wide and 1 high facing SOUTH whose box centre is (1.0, 11.5, 3.03125) (the position the core sends): x 0 to 2: a ray at x 1.9 enters it, one at x 2.1 does not.
*>   A fireball (1 x 1, pick radius 1.0, 61 section 4.2) 2.5 ahead: a ray 1.2 beside its centre enters the box grown by 1.0.
*> Pickable by type (61 section 4.3), as the flag of the replica row. Then the clicks: with the frame aimed at, the left button sends Attack (05c 0x01) and the right button
*> Interact (05c 0x1A, main hand) with the frame's entity id.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0212-FRAME-TARGET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-TEXT                PIC X(1024).
 01 WS-KEY                 PIC X(112).
 01 WS-STATUS              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROW-AREA            PIC X(66).
 01 WS-ROW-VIEW REDEFINES WS-ROW-AREA.
    05 FILLER              PIC X(3).
    05 WS-ER-KEY           PIC X(22).
    05 WS-ER-SIZE          PIC X(15).
    05 WS-ER-CATEGORY      PIC X(26).
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
*> the aim cases: entity key, facing (3D id), entity position, variant size, player x, yaw-pitch kind (0 level +Z, 1 straight down, 2 straight up), expected target
 01 WS-CASES.
    05 FILLER PIC X(80) VALUE "item_frame       2 0.5     11.5    3.96875 1 1 0.8  0 1 facing NORTH x 0.8".
    05 FILLER PIC X(80) VALUE "item_frame       2 0.5     11.5    3.96875 1 1 0.9  0 0 facing NORTH x 0.9".
    05 FILLER PIC X(80) VALUE "item_frame       3 0.5     11.5    3.03125 1 1 0.8  0 1 facing SOUTH x 0.8".
    05 FILLER PIC X(80) VALUE "item_frame       3 0.5     11.5    3.03125 1 1 0.9  0 0 facing SOUTH x 0.9".
    05 FILLER PIC X(80) VALUE "item_frame       4 0.96875 11.5    3.5     1 1 0.96 0 1 facing WEST x 0.96".
    05 FILLER PIC X(80) VALUE "item_frame       4 0.96875 11.5    3.5     1 1 0.9  0 0 facing WEST x 0.9".
    05 FILLER PIC X(80) VALUE "item_frame       5 0.03125 11.5    3.5     1 1 0.03 0 1 facing EAST x 0.03".
    05 FILLER PIC X(80) VALUE "item_frame       5 0.03125 11.5    3.5     1 1 0.1  0 0 facing EAST x 0.1".
    05 FILLER PIC X(80) VALUE "item_frame       1 0.5     10.031250.5     1 1 0.8  1 1 facing UP x 0.8".
    05 FILLER PIC X(80) VALUE "item_frame       1 0.5     10.031250.5     1 1 0.9  1 0 facing UP x 0.9".
    05 FILLER PIC X(80) VALUE "item_frame       0 0.5     13.968750.5     1 1 0.8  2 1 facing DOWN x 0.8".
    05 FILLER PIC X(80) VALUE "item_frame       0 0.5     13.968750.5     1 1 0.9  2 0 facing DOWN x 0.9".
    05 FILLER PIC X(80) VALUE "glow_item_frame  2 0.5     11.5    3.96875 1 1 0.8  0 1 facing NORTH x 0.8".
    05 FILLER PIC X(80) VALUE "glow_item_frame  2 0.5     11.5    3.96875 1 1 0.9  0 0 facing NORTH x 0.9".
    05 FILLER PIC X(80) VALUE "painting         3 1.0     11.5    3.03125 2 1 1.9  0 1 2 x 1 facing SOUTH x 1.9".
    05 FILLER PIC X(80) VALUE "painting         3 1.0     11.5    3.03125 2 1 2.1  0 0 2 x 1 facing SOUTH x 2.1".
    05 FILLER PIC X(80) VALUE "painting         4 0.96875 11.5    4.0     2 1 0.96 0 1 2 x 1 facing WEST x 0.96".
    05 FILLER PIC X(80) VALUE "painting         4 0.96875 11.5    4.0     2 1 0.9  0 0 2 x 1 facing WEST x 0.9".
    05 FILLER PIC X(80) VALUE "fireball         0 0.5     11.1    3.0     1 1 1.7  0 1 radius 1.0, 1.2 beside".
    05 FILLER PIC X(80) VALUE "fireball         0 0.5     11.1    3.0     1 1 2.1  0 0 radius 1.0, 1.6 beside".
 01 WS-CASE-VIEW REDEFINES WS-CASES.
    05 WS-C OCCURS 20 TIMES.
       10 WS-C-KEY         PIC X(17).
       10 WS-C-DIR         PIC 9.
       10 FILLER           PIC X.
       10 WS-C-X           PIC X(8).
       10 WS-C-Y           PIC X(8).
       10 WS-C-Z           PIC X(8).
       10 WS-C-W           PIC 9.
       10 FILLER           PIC X.
       10 WS-C-H           PIC 9.
       10 FILLER           PIC X.
       10 WS-C-PX          PIC X(5).
       10 WS-C-LOOK        PIC 9.
       10 FILLER           PIC X.
       10 WS-C-WANT        PIC 9.
       10 FILLER           PIC X.
       10 WS-C-NAME        PIC X(24).
*> pickable by type (61 section 4.3)
 01 WS-LIST.
    05 FILLER PIC X(24) VALUE "item_frame          1   ".
    05 FILLER PIC X(24) VALUE "glow_item_frame     1   ".
    05 FILLER PIC X(24) VALUE "painting            1   ".
    05 FILLER PIC X(24) VALUE "leash_knot          1   ".
    05 FILLER PIC X(24) VALUE "cushion             1   ".
    05 FILLER PIC X(24) VALUE "interaction         1   ".
    05 FILLER PIC X(24) VALUE "end_crystal         1   ".
    05 FILLER PIC X(24) VALUE "tnt                 1   ".
    05 FILLER PIC X(24) VALUE "falling_block       1   ".
    05 FILLER PIC X(24) VALUE "shulker_bullet      1   ".
    05 FILLER PIC X(24) VALUE "fireball            1   ".
    05 FILLER PIC X(24) VALUE "wind_charge         1   ".
    05 FILLER PIC X(24) VALUE "breeze_wind_charge  1   ".
    05 FILLER PIC X(24) VALUE "oak_boat            1   ".
    05 FILLER PIC X(24) VALUE "bamboo_chest_raft   1   ".
    05 FILLER PIC X(24) VALUE "tnt_minecart        1   ".
    05 FILLER PIC X(24) VALUE "minecart            1   ".
    05 FILLER PIC X(24) VALUE "armor_stand         1   ".
    05 FILLER PIC X(24) VALUE "player              1   ".
    05 FILLER PIC X(24) VALUE "villager            1   ".
    05 FILLER PIC X(24) VALUE "iron_golem          1   ".
    05 FILLER PIC X(24) VALUE "mannequin           1   ".
    05 FILLER PIC X(24) VALUE "cow                 1   ".
    05 FILLER PIC X(24) VALUE "shulker             1   ".
    05 FILLER PIC X(24) VALUE "small_fireball      0   ".
    05 FILLER PIC X(24) VALUE "dragon_fireball     0   ".
    05 FILLER PIC X(24) VALUE "wither_skull        0   ".
    05 FILLER PIC X(24) VALUE "arrow               0   ".
    05 FILLER PIC X(24) VALUE "spectral_arrow      0   ".
    05 FILLER PIC X(24) VALUE "trident             0   ".
    05 FILLER PIC X(24) VALUE "snowball            0   ".
    05 FILLER PIC X(24) VALUE "egg                 0   ".
    05 FILLER PIC X(24) VALUE "ender_pearl         0   ".
    05 FILLER PIC X(24) VALUE "fishing_bobber      0   ".
    05 FILLER PIC X(24) VALUE "llama_spit          0   ".
    05 FILLER PIC X(24) VALUE "item                0   ".
    05 FILLER PIC X(24) VALUE "experience_orb      0   ".
    05 FILLER PIC X(24) VALUE "area_effect_cloud   0   ".
    05 FILLER PIC X(24) VALUE "eye_of_ender        0   ".
    05 FILLER PIC X(24) VALUE "lightning_bolt      0   ".
    05 FILLER PIC X(24) VALUE "marker              0   ".
    05 FILLER PIC X(24) VALUE "item_display        0   ".
    05 FILLER PIC X(24) VALUE "block_display       0   ".
    05 FILLER PIC X(24) VALUE "text_display        0   ".
    05 FILLER PIC X(24) VALUE "evoker_fangs        0   ".
    05 FILLER PIC X(24) VALUE "ominous_item_spawner0   ".
 01 WS-LIST-VIEW REDEFINES WS-LIST.
    05 WS-L OCCURS 46 TIMES.
       10 WS-L-KEY         PIC X(20).
       10 WS-L-WANT        PIC 9.
       10 FILLER           PIC X(3).
 01 WS-TALLY               BINARY-LONG.
 01 WS-STATUS-D            PIC 9(4).
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE "N" TO TL-MODE
*>   the painting variant of the cases: registry id 4, 2 wide and 1 high
     MOVE 5 TO RG-PAINT-COUNT
     MOVE 2 TO RG-PAINT-W(5)
     MOVE 1 TO RG-PAINT-H(5)

     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 46
         MOVE SPACES TO WS-KEY
         MOVE WS-L-KEY(WS-I) TO WS-KEY
         CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
         MOVE 1 TO EN-COUNT
         MOVE 1 TO EN-USED(1) EN-VANILLA(1)
         MOVE WS-ER-KEY TO EN-KEY(1)
         MOVE 9 TO EN-BOX-ATTACK(1)
         CALL "ENTITY-ATTACK-BOX" USING CLIENT-STATE 1 WS-ER-KEY WS-ER-SIZE WS-ER-CATEGORY
         MOVE WS-STATUS TO WS-STATUS-D
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0212 frame target: 61 4.3 the type " FUNCTION TRIM(WS-L-KEY(WS-I)) " (found: status " WS-STATUS-D
             ") is pickable by the crosshair 1 or not 0 as listed" DELIMITED BY SIZE INTO TL-CASE
         MOVE WS-L-WANT(WS-I) TO TL-EXPECTED-N
         MOVE EN-BOX-ATTACK(1) TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM

     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 20
         PERFORM SET-CASE
         CALL "RAYCAST" USING CLIENT-STATE
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0212 frame target: 61 5 given a " FUNCTION TRIM(WS-C-KEY(WS-I)) " " FUNCTION TRIM(WS-C-NAME(WS-I))
             " when the look ray is cast then it is the entity target 1 or not 0 as listed" DELIMITED BY SIZE INTO TL-CASE
         MOVE WS-C-WANT(WS-I) TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         IF TG-ENTITY-HIT = 1 AND TG-ENTITY = 77
             MOVE 1 TO TL-OBSERVED-N
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM

*>   The clicks on the frame facing NORTH (case 1), through the client's own step.
     MOVE 1 TO WS-I
     PERFORM SET-CASE
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     CALL "TEST-LEFT" USING CLIENT-STATE
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO WS-TALLY
     INSPECT WS-TEXT TALLYING WS-TALLY FOR ALL "014d"
     MOVE "acceptance CC-0212 frame target: 61 6.1 when the left button is pressed with the frame aimed at then Attack (0x01) with its entity id 77 is sent once" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-TALLY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-RIGHT" USING CLIENT-STATE
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO WS-TALLY
     INSPECT WS-TEXT TALLYING WS-TALLY FOR ALL "1a4d00"
     MOVE "acceptance CC-0212 frame target: 61 6.2 when the right button is pressed with the frame aimed at then Interact (0x1A) with its entity id 77 and the main hand is sent once" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-TALLY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SET-CASE.
*>   The one entity of the replica is that of case WS-I; the player stands at the case's x and looks as the case says.
     MOVE SPACES TO WS-KEY
     MOVE WS-C-KEY(WS-I) TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     MOVE 1 TO EN-COUNT
     MOVE 1 TO EN-USED(1) EN-VANILLA(1)
     MOVE 77 TO EN-ID(1)
     MOVE WS-TYPE TO EN-TYPE(1)
     MOVE WS-ER-KEY TO EN-KEY(1)
     COMPUTE EN-X(1) = FUNCTION NUMVAL(WS-C-X(WS-I))
     COMPUTE EN-Y(1) = FUNCTION NUMVAL(WS-C-Y(WS-I))
     COMPUTE EN-Z(1) = FUNCTION NUMVAL(WS-C-Z(WS-I))
     MOVE WS-C-DIR(WS-I) TO EN-FDIR(1)
     MOVE 0 TO EN-X1(1) EN-STACK-COUNT(1)
     IF WS-C-W(WS-I) = 2
         MOVE 4 TO EN-X1(1)
     END-IF
     CALL "ENTITY-ATTACK-BOX" USING CLIENT-STATE 1 WS-ER-KEY WS-ER-SIZE WS-ER-CATEGORY
     COMPUTE PL-X = FUNCTION NUMVAL(WS-C-PX(WS-I))
     MOVE PL-X TO PL-SENT-X
     MOVE 0 TO PL-YAW PL-PITCH
     EVALUATE WS-C-LOOK(WS-I)
         WHEN 1
             MOVE 90 TO PL-PITCH
         WHEN 2
             MOVE -90 TO PL-PITCH
     END-EVALUATE
     MOVE PL-PITCH TO PL-SENT-PITCH.
 END PROGRAM ACC-CC0212-FRAME-TARGET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LEFT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 01 WS-EVENT.
    05 WS-KIND             BINARY-LONG.
    05 WS-A                BINARY-LONG.
    05 WS-B                BINARY-LONG.
    05 WS-C                BINARY-LONG.
    05 WS-X                FLOAT-SHORT.
    05 WS-Y                FLOAT-SHORT.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-MS                  BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE WS-EVENT
     MOVE CC-EV-BUTTON-DOWN TO WS-KIND
     MOVE CC-BUTTON-LEFT TO WS-A
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     MOVE CC-EV-BUTTON-UP TO WS-KIND
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     GOBACK.
 END PROGRAM TEST-LEFT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-RIGHT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 01 WS-EVENT.
    05 WS-KIND             BINARY-LONG.
    05 WS-A                BINARY-LONG.
    05 WS-B                BINARY-LONG.
    05 WS-C                BINARY-LONG.
    05 WS-X                FLOAT-SHORT.
    05 WS-Y                FLOAT-SHORT.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-MS                  BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE WS-EVENT
     MOVE CC-EV-BUTTON-DOWN TO WS-KIND
     MOVE CC-BUTTON-RIGHT TO WS-A
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     MOVE CC-EV-BUTTON-UP TO WS-KIND
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     GOBACK.
 END PROGRAM TEST-RIGHT.
 COPY CLTEST.
