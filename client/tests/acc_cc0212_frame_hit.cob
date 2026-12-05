*> Acceptance test of CC-0212 (docs/protocol/61-crosshair-entity-pick.md; 44 part 9 sections 5.1 and 5.3): a player aims at an item frame and acts on it, through the real client
*> and the real core. A hosted superflat world of the standard content set (the generated vanilla data, CC_GENERATED_DIR), joined over the memory connection, the player in survival.
*> A stone block stands three blocks in front of the player at eye level; an item frame holding an elytra is summoned on its north face, facing the player. The frame is the
*> crosshair's entity target; the client's own attack click takes the elytra out (it lies as an item entity, the frame stays, empty); a second click breaks the frame (the frame is
*> gone, an item_frame item lies there). A new empty frame in the same place: the use click with a stick in the hand puts the stick in, and a second use click turns it one step.
*> Every wait ends on the state it waits for (or after 200 client ticks).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0212-FRAME-HIT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY CCSHIM.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0212".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Frames".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 6.
 01 WS-NAME                PIC X(64) VALUE "Frames".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 6.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-KEY                 PIC X(112).
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-ELYTRA              BINARY-LONG.
 01 WS-STICK               BINARY-LONG.
 01 WS-FRAME-ITEM          BINARY-LONG.
 01 WS-WAITED              BINARY-LONG.
*> what the replica holds: the frame's row (0 none), the rows of the item entities by their stack
 01 WS-FRAME               BINARY-LONG.
 01 WS-FRAME-ID            BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-LOOSE-ELYTRA        BINARY-LONG.
 01 WS-LOOSE-FRAME         BINARY-LONG.
*> the condition a wait ends on: 1 a frame holding WS-WANT-ITEM, 2 an empty frame, 3 no frame, 4 a frame whose item is turned WS-WANT-ROT steps
 01 WS-WAIT-FOR            BINARY-LONG.
 01 WS-WANT-ITEM           BINARY-LONG.
 01 WS-WANT-ROT            BINARY-LONG.
 01 WS-MET                 BINARY-LONG.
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
     MOVE "acceptance CC-0212 frame hit: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-JOINED = 0
         STOP RUN
     END-IF
     MOVE "minecraft:elytra" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ELYTRA WS-ITEM-ROW WS-STATUS
     MOVE "minecraft:stick" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-STICK WS-ITEM-ROW WS-STATUS
     MOVE "minecraft:item_frame" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-FRAME-ITEM WS-ITEM-ROW WS-STATUS
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set noon" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode survival Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The player on the ground facing +Z, level; a stone block three blocks ahead in the row of the eye (the eye is 1.62 above the feet).
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 0"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-E(2) = WS-GY + 1
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " minecraft:stone"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 60 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 1 TO IN-CAPTURED

*>   The frame with the elytra, on the north face of the stone block (the cell before it), facing north: toward the player.
     COMPUTE WS-E(3) = WS-BZ + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:item_frame " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3))
         ' {Facing:2b,Item:{id:"minecraft:elytra",count:1}}' DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 1 TO WS-WAIT-FOR
     MOVE WS-ELYTRA TO WS-WANT-ITEM
     PERFORM WAIT-FRAME
     MOVE "acceptance CC-0212 frame hit: Given an item frame holding an elytra hangs two blocks in front of me at eye level (the client knows one frame with the elytra)" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FRAMES * 10 + WS-MET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The look ray of the client's step after the frame's data arrived.
     MOVE 0 TO WS-WAITED
     PERFORM UNTIL TG-ENTITY-HIT = 1 OR WS-WAITED >= 200
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         ADD 1 TO WS-WAITED
     END-PERFORM
     MOVE "acceptance CC-0212 frame hit: When I look at it Then the frame is the crosshair's entity target" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF TG-ENTITY-HIT = 1 AND TG-ENTITY = WS-FRAME-ID AND WS-FRAME > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-LEFT" USING CLIENT-STATE
     MOVE 2 TO WS-WAIT-FOR
     PERFORM WAIT-FRAME
     MOVE "acceptance CC-0212 frame hit: When I hit the frame Then the elytra lies as an item (1) and the frame stays (1), empty (1)" TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-LOOSE-ELYTRA * 100 + WS-FRAMES * 10 + WS-MET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0212 frame hit: Then no frame item was dropped by that first hit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-LOOSE-FRAME TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-LEFT" USING CLIENT-STATE
     MOVE 3 TO WS-WAIT-FOR
     PERFORM WAIT-FRAME
     MOVE "acceptance CC-0212 frame hit: When I hit the empty frame Then the frame is gone (0 frames) and an item_frame item lies there (1)" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FRAMES * 100 + WS-LOOSE-FRAME * 10 + WS-MET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A new empty frame in the same place, and a stick in the hand.
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:item_frame " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3))
         " {Facing:2b}" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "give Alice minecraft:stick" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 2 TO WS-WAIT-FOR
     PERFORM WAIT-FRAME
     MOVE 0 TO WS-N
     IF PL-SLOT-COUNT(PL-HELD + 1) > 0 AND PL-SLOT-ITEM(PL-HELD + 1) = WS-STICK
         MOVE 1 TO WS-N
     END-IF
     MOVE "acceptance CC-0212 frame hit: Given a new empty frame in the same place (1 frame, empty) and a stick in my hand (1)" TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FRAMES * 100 + WS-MET * 10 + WS-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 1 TO WS-WAIT-FOR
     MOVE WS-STICK TO WS-WANT-ITEM
     PERFORM WAIT-FRAME
     MOVE "acceptance CC-0212 frame hit: When I use the stick on the empty frame Then the stick is in the frame" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-MET TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 4 TO WS-WAIT-FOR
     MOVE 1 TO WS-WANT-ROT
     PERFORM WAIT-FRAME
     MOVE "acceptance CC-0212 frame hit: When I use the filled frame Then its item is turned one step" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-MET TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 LOOK.
*>   What the replica holds now.
     MOVE 0 TO WS-FRAME WS-FRAME-ID WS-FRAMES WS-LOOSE-ELYTRA WS-LOOSE-FRAME
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-VANILLA(WS-I) = 1
             IF EN-KEY(WS-I) = "item_frame"
                 ADD 1 TO WS-FRAMES
                 MOVE WS-I TO WS-FRAME
                 MOVE EN-ID(WS-I) TO WS-FRAME-ID
             END-IF
             IF EN-KEY(WS-I) = "item" AND EN-STACK-COUNT(WS-I) > 0
                 IF EN-STACK-ITEM(WS-I) = WS-ELYTRA
                     ADD 1 TO WS-LOOSE-ELYTRA
                 END-IF
                 IF EN-STACK-ITEM(WS-I) = WS-FRAME-ITEM
                     ADD 1 TO WS-LOOSE-FRAME
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     MOVE 0 TO WS-MET
     EVALUATE WS-WAIT-FOR
         WHEN 1
             IF WS-FRAME > 0
                 IF EN-STACK-COUNT(WS-FRAME) > 0 AND EN-STACK-ITEM(WS-FRAME) = WS-WANT-ITEM
                     MOVE 1 TO WS-MET
                 END-IF
             END-IF
         WHEN 2
             IF WS-FRAME > 0
                 IF EN-STACK-COUNT(WS-FRAME) = 0
                     MOVE 1 TO WS-MET
                 END-IF
             END-IF
         WHEN 3
             IF WS-FRAMES = 0 AND WS-LOOSE-FRAME > 0
                 MOVE 1 TO WS-MET
             END-IF
         WHEN OTHER
             IF WS-FRAME > 0
                 IF EN-FROT(WS-FRAME) = WS-WANT-ROT
                     MOVE 1 TO WS-MET
                 END-IF
             END-IF
     END-EVALUATE.

 WAIT-FRAME.
*>   Client ticks until the condition WS-WAIT-FOR is met, 200 at most.
     MOVE 0 TO WS-WAITED
     PERFORM LOOK
     PERFORM UNTIL WS-MET = 1 OR WS-WAITED >= 200
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         ADD 1 TO WS-WAITED
         PERFORM LOOK
     END-PERFORM.
 END PROGRAM ACC-CC0212-FRAME-HIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LEFT.
*> USING CLIENT-STATE: a press and a release of the left mouse button, one frame of 1 ms each.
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
