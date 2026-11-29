*> Implementation test (CC-0067, pictures of FR-006; client/src/light-shots.cob, args.cob): --light-shots-entities sets CL-CMP-ENTITIES; while
*> the pictures per lighting mode are made, LIGHT-SHOTS-STILL then also keeps the draws of the entity mesh and of the ground item mesh (and
*> still drops the hand, the HUD and the rest); without the option the two are dropped as before.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-SHOTS-ENTITIES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY TESTLIB.
 01 WS-I                   BINARY-LONG.
 01 WS-E                   PIC 9(5) OCCURS 6 TIMES.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     INITIALIZE CL-ARGS
     MOVE 2 TO AR-COUNT
     MOVE "--name" TO AR-TEXT(1)
     MOVE 6 TO AR-LENGTH(1)
     MOVE "Tester" TO AR-TEXT(2)
     MOVE 6 TO AR-LENGTH(2)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     MOVE "N" TO TL-MODE
     MOVE "light-shots entities: without --light-shots-entities the pictures leave the entities out (CL-CMP-ENTITIES 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CL-CMP-ENTITIES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FILL-DRAWS
     MOVE 1 TO CL-CMP-STEP
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     MOVE "T" TO TL-MODE
     MOVE "light-shots entities: without the option the terrain section and the sun stay, entities and ground items go" TO TL-CASE
     MOVE "00002 00002 65011" TO TL-EXPECTED
     PERFORM SHOW-DRAWS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 3 TO AR-COUNT
     MOVE "--light-shots-entities" TO AR-TEXT(3)
     MOVE 22 TO AR-LENGTH(3)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     MOVE "N" TO TL-MODE
     MOVE "light-shots entities: --light-shots-entities is read (CL-CMP-ENTITIES 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CL-CMP-ENTITIES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FILL-DRAWS
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     MOVE "T" TO TL-MODE
     MOVE "light-shots entities: with the option the entity mesh and the ground item mesh stay too, the hand and the UI go" TO TL-CASE
     MOVE "00004 00002 65000 65004 65011" TO TL-EXPECTED
     PERFORM SHOW-DRAWS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> Six draws: a terrain section, the entity mesh, the ground item mesh, the hand, the sun, the UI.
 FILL-DRAWS.
     MOVE 6 TO RL-DRAW-COUNT
     MOVE MESH-SLOT-BASE TO RL-D-SLOT(1)
     MOVE MESH-SLOT-ENTITIES TO RL-D-SLOT(2)
     MOVE MESH-SLOT-GROUND-ITEMS TO RL-D-SLOT(3)
     MOVE MESH-SLOT-HAND TO RL-D-SLOT(4)
     MOVE MESH-SLOT-SUN TO RL-D-SLOT(5)
     MOVE MESH-SLOT-UI TO RL-D-SLOT(6).

*> TL-OBSERVED: the draw count, then the slot of each draw.
 SHOW-DRAWS.
     MOVE SPACES TO TL-OBSERVED
     MOVE RL-DRAW-COUNT TO WS-E(1)
     MOVE WS-E(1) TO TL-OBSERVED(1:5)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-DRAW-COUNT
         MOVE RL-D-SLOT(WS-I) TO WS-E(1)
         MOVE WS-E(1) TO TL-OBSERVED(WS-I * 6 + 1:5)
     END-PERFORM.
 END PROGRAM TEST-LIGHT-SHOTS-ENTITIES.

 COPY CLTEST.
