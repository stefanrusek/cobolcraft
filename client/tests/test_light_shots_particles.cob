*> Implementation test (CC-0080, the pictures; client/src/light-shots.cob, args.cob): --light-shots-particles sets CL-CMP-PARTICLES; while the
*> pictures per lighting mode are made, LIGHT-SHOTS-STILL then also keeps the draw of the particle mesh (and still drops the entities, the
*> hand, the HUD and the rest); without the option it is dropped as before.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-SHOTS-PARTICLES.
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
     MOVE "light-shots particles: without --light-shots-particles the pictures leave the particles out (CL-CMP-PARTICLES 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CL-CMP-PARTICLES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FILL-DRAWS
     MOVE 1 TO CL-CMP-STEP
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     MOVE "T" TO TL-MODE
     MOVE "light-shots particles: without the option the terrain section and the sun stay, the particles and the entities go" TO TL-CASE
     MOVE "00002 00002 65011" TO TL-EXPECTED
     PERFORM SHOW-DRAWS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 3 TO AR-COUNT
     MOVE "--light-shots-particles" TO AR-TEXT(3)
     MOVE 23 TO AR-LENGTH(3)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     MOVE "N" TO TL-MODE
     MOVE "light-shots particles: --light-shots-particles is read (CL-CMP-PARTICLES 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CL-CMP-PARTICLES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FILL-DRAWS
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     MOVE "T" TO TL-MODE
     MOVE "light-shots particles: with the option the particle mesh stays too, the entities, the hand and the UI go" TO TL-CASE
     MOVE "00003 00002 65008 65011" TO TL-EXPECTED
     PERFORM SHOW-DRAWS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> Six draws: a terrain section, the entity mesh, the particle mesh, the hand, the sun, the UI.
 FILL-DRAWS.
     MOVE 6 TO RL-DRAW-COUNT
     MOVE MESH-SLOT-BASE TO RL-D-SLOT(1)
     MOVE MESH-SLOT-ENTITIES TO RL-D-SLOT(2)
     MOVE MESH-SLOT-PARTICLES TO RL-D-SLOT(3)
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
 END PROGRAM TEST-LIGHT-SHOTS-PARTICLES.

 COPY CLTEST.
