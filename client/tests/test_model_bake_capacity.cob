*> The baked mesh of ENTITY-MODEL-EMIT holds every model of the table whole (CC-0157): no row of CL-MODELS builds a layer with more boxes than CL-BAKE-CUBOIDS,
*> and the vertex capacity is 36 a box. The ender dragon (34-7 8.3) has the most: 65.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MODEL-BAKE-CAPACITY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CLMODELS.
 COPY CLEMM.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-MOST                BINARY-LONG VALUE 0.
 01 WS-MOST-ROW            BINARY-LONG VALUE 1.
 01 WS-OVER                BINARY-LONG VALUE 0.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > CL-MODEL-COUNT
         CALL "ENTITY-MODEL-BUILD" USING EMM-MODEL WS-ROW WS-OK
         MOVE 0 TO WS-N
         IF WS-OK = 1
             PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > MM-COUNT
                 ADD MM-NCUBES(WS-P) TO WS-N
             END-PERFORM
         END-IF
         IF WS-N > WS-MOST
             MOVE WS-N TO WS-MOST
             MOVE WS-ROW TO WS-MOST-ROW
         END-IF
         IF WS-N > CL-BAKE-CUBOIDS
             ADD 1 TO WS-OVER
         END-IF
     END-PERFORM
     MOVE "T" TO TL-MODE
     MOVE "model bake capacity: the model with the most boxes is the ender dragon" TO TL-CASE
     MOVE "ender_dragon" TO TL-EXPECTED
     MOVE CL-MD-KEY(WS-MOST-ROW) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "model bake capacity: it has the 65 boxes of 34-7 8.3" TO TL-CASE
     MOVE 65 TO TL-EXPECTED-N
     MOVE WS-MOST TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "model bake capacity: no model of the table has more boxes than a baked mesh holds" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-OVER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "model bake capacity: a baked mesh holds 36 vertices a box" TO TL-CASE
     COMPUTE TL-EXPECTED-N = CL-BAKE-CUBOIDS * 36
     MOVE CL-BAKE-VERTICES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-MODEL-BAKE-CAPACITY.
