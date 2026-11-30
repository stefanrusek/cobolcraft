*> Acceptance test (CC-0071, the vibrant mode's first effect: the shadows of the sun; client/src/shadow.cob, the world shaders): a real hosted
*> world made from a seed, a turf platform high above the ground with a greystone pillar three blocks tall, seen straight down from 12 blocks
*> above through the real window and MoltenVK (no test double); the pictures are those of the comparison facility (light-shots.cob), read
*> back by tests/fixtures/png_region.py. With the camera's yaw 0 and pitch 90 the picture's right is the world's -X (west) and a block of
*> the platform is 28.56 pixels (854 x 480, 70 degrees): the ground two blocks west of the pillar is the rectangle (474, 230) 20 x 20, the
*> ground two blocks east of it (360, 230) 20 x 20. The sun rises in the east (+X): the pillar's shadow lies to the west in the morning and
*> to the east in the afternoon, and under the pillar at noon. A closed room lit by a glowtube alone (no sky light) is drawn as vanilla draws it.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0071-SHADOWS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"shadows".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-shadows".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 25.
 01 WS-FOLDER              PIC X(80) VALUE "Scene".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 5.
 01 WS-NAME                PIC X(64) VALUE "Scene".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-PX                  PIC -(6)9.9.
 01 WS-PZ                  PIC -(6)9.9.
 01 WS-LINE                PIC X(257).
 01 WS-RUN                 PIC X(12).
 01 WS-TIME                BINARY-LONG.
 01 WS-COMMAND             PIC X(400).
 01 WS-A                   PIC X(100).
 01 WS-B                   PIC X(100).
 01 WS-STATUS              BINARY-LONG.
*> One comparison: picture and rectangle A against picture and rectangle B, the permitted range of 1000 x mean A / mean B.
 01 WS-PIC-A               PIC X(24).
*> The kind of comparison: spaces the ratio of the means, "bands" the banding of A against B.
 01 WS-KIND                PIC X(8) VALUE SPACES.
 01 WS-PIC-B               PIC X(24).
 01 WS-RECT-A              PIC X(20).
 01 WS-RECT-B              PIC X(20).
 01 WS-RANGE               PIC X(12).
 78 RECT-WEST              VALUE "474 230 20 20".
 78 RECT-EAST              VALUE "360 230 20 20".
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     INITIALIZE CL-ARGS
     MOVE 2 TO AR-COUNT
     MOVE "--name" TO AR-TEXT(1)
     MOVE 6 TO AR-LENGTH(1)
     MOVE "Tester" TO AR-TEXT(2)
     MOVE 6 TO AR-LENGTH(2)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     CALL STATIC "cc_win_open" USING BY VALUE WS-W BY VALUE WS-H BY REFERENCE WS-TITLE
         BY VALUE WS-HIDDEN RETURNING WS-RC
     CALL STATIC "cc_vk_init" RETURNING WS-RC
     MOVE SCR-CREATE-WORLD TO SM-SCREEN
     MOVE "lightfound" TO SM-EDIT-SEED
     MOVE 10 TO SM-EDIT-SEED-LENGTH
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0071 shadows: Given a world made from the seed lightfound is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The scene, from the player's place B: the platform 39 above, the pillar in its middle, and a closed greystone room with a lit glowtube.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BY = FUNCTION INTEGER(PL-Y)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "-12 39 -12 12 39 12 cobolcraft:turf" TO WS-A
     PERFORM RUN-FILL
     MOVE "0 40 0 0 42 0 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE "6 40 6 10 44 10 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE "7 41 7 9 43 9 cobolcraft:void" TO WS-A
     PERFORM RUN-FILL
     MOVE "7 41 7 7 41 7 cobolcraft:glowtube[lit=true]" TO WS-A
     PERFORM RUN-FILL
     MOVE "20 40 20 30 46 30 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE "21 41 21 29 45 29 cobolcraft:void" TO WS-A
     PERFORM RUN-FILL
     MOVE "25 43 30 25 43 30 cobolcraft:glowtube[lit=true]" TO WS-A
     PERFORM RUN-FILL
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX + 0.5
     COMPUTE CL-CAM-Y = WS-BY + 52
     COMPUTE CL-CAM-Z = WS-BZ + 0.5
     MOVE 0 TO CL-CAM-YAW
     MOVE 90 TO CL-CAM-PITCH
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE

*>   Morning.
     MOVE "morning" TO WS-RUN
     MOVE 2000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 shadows: Given the morning (tick 2000) the sun stands in the east, 20 to 55 degrees up, and the frame has a shadow pass with draws" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1111 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-SH-DIR(1) > 0
         ADD 1000 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-DIR(2) > 0.342 AND RL-SH-DIR(2) < 0.819
         ADD 100 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-ON = 1
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-COUNT > 0
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0071 shadows: Given the morning Then the frame has draws for the second shadow map, at least as many as for the first" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-SH-FAR-COUNT >= RL-SH-COUNT AND RL-SH-FAR-COUNT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0071 shadows: Given vibrant in the morning Then the ground west of the pillar (its shadow) is at most 0.8 of the ground east of it" TO TL-CASE
     MOVE "morning/vibrant.png" TO WS-PIC-A WS-PIC-B
     MOVE RECT-WEST TO WS-RECT-A
     MOVE RECT-EAST TO WS-RECT-B
     MOVE "0 800" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given vanilla in the morning Then the ground west and east of the pillar is equally bright (within 3 %)" TO TL-CASE
     MOVE "morning/vanilla.png" TO WS-PIC-A WS-PIC-B
     MOVE "970 1030" TO WS-RANGE
     PERFORM RUN-COMPARE

*>   Afternoon: the other side.
     MOVE "afternoon" TO WS-RUN
     MOVE 10000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 shadows: Given the afternoon (tick 10000) the sun stands in the west, 20 to 55 degrees up" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 11 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-SH-DIR(1) < 0
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-DIR(2) > 0.342 AND RL-SH-DIR(2) < 0.819
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0071 shadows: Given vibrant in the afternoon Then the ground east of the pillar (its shadow) is at most 0.8 of the ground west of it" TO TL-CASE
     MOVE "afternoon/vibrant.png" TO WS-PIC-A WS-PIC-B
     MOVE RECT-EAST TO WS-RECT-A
     MOVE RECT-WEST TO WS-RECT-B
     MOVE "0 800" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given vanilla in the afternoon Then both sides are equally bright (within 3 %)" TO TL-CASE
     MOVE "afternoon/vanilla.png" TO WS-PIC-A WS-PIC-B
     MOVE "970 1030" TO WS-RANGE
     PERFORM RUN-COMPARE

*>   Dusk: the light map's daylight has fallen, the sun is still above the horizon: the direct light and its shadow stay.
     MOVE "dusk" TO WS-RUN
     MOVE 12000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 shadows: Given vibrant at dusk (tick 12000) Then the ground east of the pillar (its shadow) is at most 0.65 of the ground west of it" TO TL-CASE
     MOVE "dusk/vibrant.png" TO WS-PIC-A WS-PIC-B
     MOVE RECT-EAST TO WS-RECT-A
     MOVE RECT-WEST TO WS-RECT-B
     MOVE "0 650" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given dusk Then vibrant's sunlit ground is brighter than vanilla's, by 30 % or more" TO TL-CASE
     MOVE "dusk/vibrant.png" TO WS-PIC-A
     MOVE "dusk/vanilla.png" TO WS-PIC-B
     MOVE RECT-WEST TO WS-RECT-A WS-RECT-B
     MOVE "1300 9999" TO WS-RANGE
     PERFORM RUN-COMPARE

*>   A very low sun (tick 12500, 4.6 degrees up): the open ground west of the pillar is lit evenly (no bands across the light's
*>   direction: the shadow test must not find the ground in its own shadow), and the shadow's edge along the light is narrow: the row of
*>   pixels 0.02 to 0.06 block outside the pillar's shadow (the pillar's north face is 14.28 pixels north of the picture's middle) is lit.
     MOVE "low" TO WS-RUN
     MOVE 12500 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 shadows: Given vibrant at a very low sun (tick 12500) Then the open ground has no bands (column ratios to vanilla within 4 %)" TO TL-CASE
     MOVE "bands" TO WS-KIND
     MOVE "low/vibrant.png" TO WS-PIC-A
     MOVE "low/vanilla.png" TO WS-PIC-B
     MOVE "460 120 160 90" TO WS-RECT-A WS-RECT-B
     MOVE "0 40" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE SPACES TO WS-KIND
     MOVE "acceptance CC-0071 shadows: Given the very low sun Then the ground east of the pillar is in its shadow (at most 0.8 of the ground west)" TO TL-CASE
     MOVE "low/vibrant.png" TO WS-PIC-A WS-PIC-B
     MOVE "330 232 50 16" TO WS-RECT-A
     MOVE "474 232 50 16" TO WS-RECT-B
     MOVE "0 800" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given the very low sun Then the ground 0.02 to 0.06 block north of the shadow's edge is lit (0.95 or more of the ground a block north)" TO TL-CASE
     MOVE "330 224 50 1" TO WS-RECT-A
     MOVE "330 196 50 1" TO WS-RECT-B
     MOVE "950 9999" TO WS-RANGE
     PERFORM RUN-COMPARE

*>   Noon: the shadow is under the pillar; the lit ground is not darker than vanilla's, and not the same.
     MOVE "noon" TO WS-RUN
     MOVE 6000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 shadows: Given vibrant at noon Then the shadow is short: the ground two blocks west and east is equally bright (within 3 %)" TO TL-CASE
     MOVE "noon/vibrant.png" TO WS-PIC-A WS-PIC-B
     MOVE RECT-WEST TO WS-RECT-A
     MOVE RECT-EAST TO WS-RECT-B
     MOVE "970 1030" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given noon Then vibrant's sunlit ground is brighter than vanilla's, by 10 to 40 %" TO TL-CASE
     MOVE "noon/vibrant.png" TO WS-PIC-A
     MOVE "noon/vanilla.png" TO WS-PIC-B
     MOVE RECT-WEST TO WS-RECT-A WS-RECT-B
     MOVE "1100 1400" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given the morning Then vibrant's shadowed ground is darker than vanilla's ground there (0.5 to 0.8 of it)" TO TL-CASE
     MOVE "morning/vibrant.png" TO WS-PIC-A
     MOVE "morning/vanilla.png" TO WS-PIC-B
     MOVE "500 800" TO WS-RANGE
     PERFORM RUN-COMPARE

*>   An entity outside the camera's view casts its shadow into it: a sodgrazer floats 12 blocks above the camera (which looks down, so
*>   the figure is behind it and the frustum cull drops it from the view), 6 blocks west of the pillar; at noon its shadow lies right
*>   under it on the platform (a block is 28.5 pixels: 171 pixels right of the picture's centre).
     MOVE LOW-VALUES TO WS-LINE
     COMPUTE WS-PX = WS-BX - 5.5
     COMPUTE WS-E(2) = WS-BY + 64
     COMPUTE WS-PZ = WS-BZ + 0.5
     STRING "summon cobolcraft:sodgrazer " FUNCTION TRIM(WS-PX) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-PZ)
         " {NoAI:1b,NoGravity:1b}" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 1 TO CL-CMP-ENTITIES
     MOVE "entity" TO WS-RUN
     MOVE 6000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE 0 TO CL-CMP-ENTITIES
     MOVE "acceptance CC-0071 shadows: Given a sodgrazer floats behind the camera, 12 blocks above it Then the replica has it at that height" TO TL-CASE
     MOVE "N" TO TL-MODE
     COMPUTE TL-EXPECTED-N = WS-BY + 64
     MOVE 0 TO TL-OBSERVED-N
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > EN-COUNT
         IF EN-USED(WS-N) = 1 AND EN-Y(WS-N) > WS-BY + 60
             COMPUTE TL-OBSERVED-N = EN-Y(WS-N)
         END-IF
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0071 shadows: Given the sodgrazer behind the camera at noon Then in vibrant the ground under it (its shadow) is at most 0.8 of the ground beside it" TO TL-CASE
     MOVE "entity/vibrant.png" TO WS-PIC-A WS-PIC-B
     MOVE "590 232 16 16" TO WS-RECT-A
     MOVE "590 310 16 16" TO WS-RECT-B
     MOVE "0 800" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given the sodgrazer behind the camera Then in vanilla the ground under it is as bright as beside it (within 3 %)" TO TL-CASE
     MOVE "entity/vanilla.png" TO WS-PIC-A WS-PIC-B
     MOVE "970 1030" TO WS-RANGE
     PERFORM RUN-COMPARE

*>   CC-0071, bloom: a closed hall (no sky light) with a lit glowtube in the middle of its far wall, 7.5 blocks in front of the camera
*>   (a block is 45.7 pixels there: the glowtube's face is the pixels 404 to 450 about the picture's centre). In vibrant the wall just
*>   beside the glowtube is brighter than in vanilla (the glow), far from it the wall is as in vanilla.
     MOVE 0 TO CL-CAM-PITCH
     COMPUTE CL-CAM-X = WS-BX + 25.5
     COMPUTE CL-CAM-Y = WS-BY + 43.5
     COMPUTE CL-CAM-Z = WS-BZ + 22.5
     MOVE "hall" TO WS-RUN
     MOVE 18000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 bloom: Given a lit glowtube in a dark hall Then in vibrant the wall just beside it is brighter than in vanilla by 8 % or more at night" TO TL-CASE
     MOVE "hall/vibrant.png" TO WS-PIC-A
     MOVE "hall/vanilla.png" TO WS-PIC-B
     MOVE "455 230 8 20" TO WS-RECT-A WS-RECT-B
     MOVE "1080 100000" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 bloom: Given the hall Then four blocks from the glowtube the vibrant wall is as bright as vanilla's (within 6 %)" TO TL-CASE
     MOVE "640 230 20 20" TO WS-RECT-A WS-RECT-B
     MOVE "940 1060" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 bloom: Given the hall Then the glowtube's face is at least as bright in vibrant as in vanilla" TO TL-CASE
     MOVE "417 230 20 20" TO WS-RECT-A WS-RECT-B
     MOVE "1000 100000" TO WS-RANGE
     PERFORM RUN-COMPARE
*>   The light in the air: a greystone hall (inside 51 x 11 x 21) whose roof has a hole of 16 x 13 blocks (x -12 to 3). In the morning (tick 1000)
*>   the sun stands in the east (+X), low, so the light that falls through the hole crosses the hall westwards and downwards: at the
*>   eye's height (6 under the roof) with the sun 20 to 35 degrees up it covers the air from x -20.6 to -15.2 at least, under the
*>   hole's 13 blocks along Z. Two pictures along +Z from the hall's end, the eye in the dark 14 blocks west of the hole's middle (x -4)
*>   and 14 blocks east of it: the hall and its sky light are the same on both sides; only the western view looks through the lit air.
     MOVE "-26 40 -40 26 52 -18 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE "-25 41 -39 25 51 -19 cobolcraft:void" TO WS-A
     PERFORM RUN-FILL
     MOVE "-12 52 -36 3 52 -24 cobolcraft:void" TO WS-A
     PERFORM RUN-FILL
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO CL-CAM-PITCH
     COMPUTE CL-CAM-X = WS-BX - 18
     COMPUTE CL-CAM-Y = WS-BY + 46
     COMPUTE CL-CAM-Z = WS-BZ - 38.5
     MOVE "shaftw" TO WS-RUN
     MOVE 1000 TO WS-TIME
     PERFORM RUN-SHOTS
     COMPUTE CL-CAM-X = WS-BX + 10
     MOVE "shafte" TO WS-RUN
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 air: Given a roof with a hole at low sun Then in vibrant the view through the lit air is brighter than the view through air in shadow, by 10 % or more" TO TL-CASE
     MOVE "shaftw/vibrant.png" TO WS-PIC-A
     MOVE "shafte/vibrant.png" TO WS-PIC-B
     MOVE "417 230 20 20" TO WS-RECT-A WS-RECT-B
     MOVE "1100 9000" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 air: Given the hall Then in vanilla both views are equally bright (within 3 %)" TO TL-CASE
     MOVE "shaftw/vanilla.png" TO WS-PIC-A
     MOVE "shafte/vanilla.png" TO WS-PIC-B
     MOVE "970 1030" TO WS-RANGE
     PERFORM RUN-COMPARE
*>   The closed room: no sky light, so vibrant draws the wall about as vanilla draws it (the tone curve and the emission aside).
     COMPUTE CL-CAM-X = WS-BX + 8.5
     COMPUTE CL-CAM-Y = WS-BY + 42.5
     COMPUTE CL-CAM-Z = WS-BZ + 8.5
     MOVE 0 TO CL-CAM-PITCH
     MOVE "room" TO WS-RUN
     MOVE 6000 TO WS-TIME
     MOVE 1 TO CL-SHOT-EXIT
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 shadows: Given a closed room without sky light Then the vibrant wall keeps vanilla's brightness (within 12 %)" TO TL-CASE
     MOVE "room/vibrant.png" TO WS-PIC-A
     MOVE "room/vanilla.png" TO WS-PIC-B
     MOVE "360 230 20 20" TO WS-RECT-A WS-RECT-B
     MOVE "880 1120" TO WS-RANGE
     PERFORM RUN-COMPARE
     MOVE "acceptance CC-0071 shadows: Given the room Then it is lit (the glowtube): the wall is brighter than 1/10 of the sunlit ground at noon" TO TL-CASE
     MOVE "room/vibrant.png" TO WS-PIC-A
     MOVE "noon/vanilla.png" TO WS-PIC-B
     MOVE "360 230 20 20" TO WS-RECT-A
     MOVE RECT-WEST TO WS-RECT-B
     MOVE "100 5000" TO WS-RANGE
     PERFORM RUN-COMPARE
*>   Back in vanilla the frame has no shadow pass and the mode's parameters are zero.
     MOVE CC-LIGHT-VANILLA TO CL-LIGHT-MODE
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "acceptance CC-0071 shadows: Given the mode is switched back to vanilla Then the frame has no shadow pass and is presented" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = RL-SH-ON * 100 + RL-SH-COUNT * 1000 + RL-VB-PARAM(5) * 10 + WS-PRESENTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

 RUN-FILL.
     MOVE SPACES TO WS-B
     UNSTRING WS-A DELIMITED BY SPACE INTO WS-E(1) WS-E(2) WS-E(3) WS-E(4) WS-E(5) WS-E(6) WS-B
     COMPUTE WS-E(1) = FUNCTION NUMVAL(WS-E(1)) + WS-BX
     COMPUTE WS-E(2) = FUNCTION NUMVAL(WS-E(2)) + WS-BY
     COMPUTE WS-E(3) = FUNCTION NUMVAL(WS-E(3)) + WS-BZ
     COMPUTE WS-E(4) = FUNCTION NUMVAL(WS-E(4)) + WS-BX
     COMPUTE WS-E(5) = FUNCTION NUMVAL(WS-E(5)) + WS-BY
     COMPUTE WS-E(6) = FUNCTION NUMVAL(WS-E(6)) + WS-BZ
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(5)) " " FUNCTION TRIM(WS-E(6)) " " FUNCTION TRIM(WS-B)
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

 RUN-SHOTS.
     MOVE SPACES TO CL-CMP-DIR
     STRING WS-DIR(1:WS-DIR-LENGTH) "/" FUNCTION TRIM(WS-RUN) DELIMITED BY SIZE INTO CL-CMP-DIR
     COMPUTE CL-CMP-DIR-LENGTH = WS-DIR-LENGTH + 1 + FUNCTION LENGTH(FUNCTION TRIM(WS-RUN))
     MOVE WS-TIME TO CL-CMP-TIME
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 6000 OR CL-CMP-DIR-LENGTH = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF CL-CMP-PENDING = 1
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM.

*> The comparison of the pictures WS-PIC-A and WS-PIC-B (under the game directory) succeeds (the case TL-CASE).
 RUN-COMPARE.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "python3 client/tests/fixtures/png_region.py " FUNCTION TRIM(WS-KIND) " " WS-DIR(1:WS-DIR-LENGTH) "/" FUNCTION TRIM(WS-PIC-A) " " FUNCTION TRIM(WS-RECT-A) " "
         WS-DIR(1:WS-DIR-LENGTH) "/" FUNCTION TRIM(WS-PIC-B) " " FUNCTION TRIM(WS-RECT-B) " " FUNCTION TRIM(WS-RANGE)
         " >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     PERFORM RUN-COMMAND.

 RUN-COMMAND.
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0071-SHADOWS.

 COPY CLTEST.
