*> Acceptance test of CC-0132 (the boat I steer turns in every frame), client side, through the real core (a hosted superflat world of the standard
*> content set). I ride an oak boat on a pool and hold right; the frames are 10 ms apart, five to a client tick, with the frame interpolation on.
*> docs/protocol/44-8 sections 3.5, 3.6, 15.3 and 16.2: the boat's yaw and the rider's yaw both grow by deltaRotation in a tick, and a frame is drawn
*> between the state one tick ago and the state now (the previous-tick yaw of both); a turn of the rider is clamped to 105 degrees either side of
*> the boat when it happens (onPassengerTurned), not at the next tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0132-BOAT-TURN-FRAMES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0132".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Boat".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Boat".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-T                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-REASON              PIC X(64) VALUE Z"multiplayer.disconnect.server_shutdown".
 01 WS-REST                FLOAT-LONG.
 01 WS-KEY-W               BINARY-LONG VALUE CC-KEY-W.
 01 WS-KEY-SHIFT           BINARY-LONG VALUE CC-KEY-LEFT-SHIFT.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-BOAT-ID             BINARY-LONG.
 01 WS-X0                  FLOAT-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-LEFT-X              FLOAT-LONG.
 01 WS-LEFT-Y              FLOAT-LONG.
 01 WS-LEFT-Z              FLOAT-LONG.
 01 WS-QUERY               PIC X(257).
 01 WS-AREA                PIC X(4096).
 01 WS-ANSWER              FLOAT-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-LEN                 BINARY-LONG.
 01 WS-NUMBER              PIC X(40).
 01 WS-CORE-X              FLOAT-LONG.
 01 WS-CORE-Z              FLOAT-LONG.
 01 WS-YAW0                FLOAT-LONG.
 01 WS-PYAW0               FLOAT-LONG.
 01 WS-KEY-D               BINARY-LONG VALUE CC-KEY-D.
 01 WS-F                   BINARY-LONG.
 01 WS-MS                  BINARY-LONG VALUE 10.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-NO-EVENTS           PIC X(24).
 01 WS-SMODE               BINARY-LONG.
 01 WS-VYAW                FLOAT-LONG.
 01 WS-VPITCH              FLOAT-LONG.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-BYAW                FLOAT-LONG.
 01 WS-PREV-V              FLOAT-LONG.
 01 WS-PREV-B              FLOAT-LONG.
 01 WS-STILL-V             BINARY-LONG.
 01 WS-STILL-B             BINARY-LONG.
 01 WS-GAP0                FLOAT-LONG.
 01 WS-GAP-OFF             FLOAT-LONG.
 01 WS-TURNED              FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0132 Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE Z"time set noon" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The pool: the top layer of the ground, x - 4 to x + 4, z + 2 to z + 10.
     COMPUTE WS-E(1) = WS-BX - 4
     COMPUTE WS-E(2) = WS-GY - 1
     COMPUTE WS-E(3) = WS-BZ + 2
     COMPUTE WS-E(4) = WS-BX + 4
     COMPUTE WS-E(5) = WS-BZ + 10
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(5)) " minecraft:water"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The player at the pool's edge facing +Z, looking 31 degrees down (at the boat).
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 31"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:oak_boat " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "oak_boat"
             MOVE WS-R TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0132 Given an oak boat is summoned over a pool of water Then the client has it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF
     MOVE EN-ID(WS-ROW) TO WS-BOAT-ID
     MOVE "acceptance CC-0132 Given I stand at the water's edge and look at the boat Then the boat is my target" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF TG-ENTITY-HIT = 1 AND TG-ENTITY = WS-BOAT-ID
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0132 When I use the boat Then I ride it (Set Passengers names me)" TO TL-CASE
     MOVE WS-BOAT-ID TO TL-EXPECTED-N
     MOVE PL-VEHICLE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
*>   The frame interpolation on; right held for 10 ticks (deltaRotation is then 6.5 degrees a tick and growing towards 10).
     MOVE 1 TO CL-INTERP
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-D WS-DOWN
     MOVE 9 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM MEASURE-FRAME
     MOVE WS-VYAW TO WS-PREV-V
     MOVE WS-BYAW TO WS-PREV-B
     COMPUTE WS-GAP0 = WS-VYAW - WS-BYAW
     MOVE 0 TO WS-STILL-V WS-STILL-B WS-GAP-OFF WS-TURNED
*>   40 frames, 8 ticks: in each the view and the boat must have turned, and by the same angle. deltaRotation goes from 6.9 to 8.3 degrees a tick in
*>   these ticks (10 x (1 - 0.9 ^ n), 44-8 section 12.1): 58 degrees in all.
     PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > 40
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-MS
         PERFORM MEASURE-FRAME
         IF WS-VYAW - WS-PREV-V < 0.5
             ADD 1 TO WS-STILL-V
         END-IF
         IF WS-BYAW - WS-PREV-B < 0.5
             ADD 1 TO WS-STILL-B
         END-IF
         COMPUTE WS-GAP-OFF = FUNCTION MAX(WS-GAP-OFF, FUNCTION ABS(WS-VYAW - WS-BYAW - WS-GAP0))
         COMPUTE WS-TURNED = WS-TURNED + WS-VYAW - WS-PREV-V
         MOVE WS-VYAW TO WS-PREV-V
         MOVE WS-BYAW TO WS-PREV-B
     END-PERFORM
     MOVE "acceptance CC-0132 Given I hold right in a boat When 40 frames are drawn at 5 a tick Then the boat's model has turned at least 0.5 degrees in every frame (frames without)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STILL-B TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0132 Then my view has turned at least 0.5 degrees in every frame (frames without)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STILL-V TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0132 Then my view and the boat turn together: the angle between them stays within 0.01 degrees, over a turn of more than 50 degrees" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-GAP-OFF < 0.01 AND WS-TURNED > 50
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-D WS-UP
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
*>   A turn of the head past the limit, in a frame without a tick: held at 105 degrees from the boat in that frame.
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-MS
     COMPUTE PL-YAW = EN-YAW(WS-ROW) + 150
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-MS
     MOVE "acceptance CC-0132 Given I turn my head 150 degrees from the boat's bow When the next frame is drawn (no tick) Then my view is held 105 degrees from it (thousandths)" TO TL-CASE
     MOVE 105000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-YAW - EN-YAW(WS-ROW)) * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 MEASURE-FRAME.
*>   The view's yaw of the frame (CAMERA-PLACE) and the boat's yaw as the frame's meshes see it (SMOOTH-ENTITIES).
     CALL "CAMERA-PLACE" USING CLIENT-STATE WS-VYAW WS-VPITCH WS-EYE-TABLE
     MOVE 1 TO WS-SMODE
     CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-SMODE
     MOVE EN-YAW(WS-ROW) TO WS-BYAW
     MOVE 0 TO WS-SMODE
     CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-SMODE.
 END PROGRAM ACC-CC0132-BOAT-TURN-FRAMES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-RIGHT.
*> USING CLIENT-STATE: a press and a release of the right mouse button, one frame of 1 ms each.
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
