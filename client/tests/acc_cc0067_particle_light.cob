*> Acceptance test of CC-0067 FR-006 for particles (42-1 section 4.3: the default light of a particle is the block and sky light of the block that holds its
*> position, the block light raised to that block's light emission when that is higher; 42-2 sections 3.3 and 3.4: crit has the default light, sweep attack
*> is full bright 15728880; shim-abi section 9 lit vertex): in the vanilla mode the vertices of a crit particle are lit vertices of its cell's light and those
*> of a sweep attack stay full bright; in the beta mode likewise (CC-0069).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0067-PARTICLE-LIGHT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY CLPCL.
 COPY CLPSTORE.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-TYPE                BINARY-LONG.
 01 WS-CLASS               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-SPREAD-TABLE.
    05 WS-SPREAD           FLOAT-SHORT OCCURS 6 TIMES.
 01 WS-COUNT               BINARY-LONG.
 01 WS-RANDOM              BINARY-LONG.
 01 WS-OVERRIDE            BINARY-LONG.
 01 WS-ALWAYS              BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-SWEEP               BINARY-LONG VALUE 0.
 01 WS-B                   PIC Z(5)9.
 01 WS-S                   PIC -(6)9.
 01 WS-KEEP                BINARY-LONG.
 01 WS-TYPES-DATA          PIC X(56) VALUE "00000055001300250014006900750011007400300077007200650073".
 01 WS-TYPES REDEFINES WS-TYPES-DATA.
    05 WS-T                PIC 9(4) OCCURS 14 TIMES.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "PARTICLE-ATLAS-BUILD" USING CLIENT-STATE
     CALL "TEST-STEP" USING CLIENT-STATE
     INITIALIZE WS-SPREAD-TABLE
     MOVE 3.0 TO WS-X
     MOVE 10.0 TO WS-Y
     MOVE 4.0 TO WS-Z
     MOVE 0 TO WS-COUNT WS-RANDOM WS-OVERRIDE WS-ALWAYS
     MOVE 13 TO WS-TYPE
     CALL "TEST-LEVEL-PARTICLE" USING CLIENT-STATE WS-CONN WS-TYPE WS-X WS-Y WS-Z WS-SPREAD-TABLE
         WS-COUNT WS-RANDOM WS-OVERRIDE WS-ALWAYS
     CALL "TEST-TICKS" USING CLIENT-STATE 1
     MOVE PQ-DATA(1)(1:240) TO PCL
     COMPUTE WS-CX = FUNCTION INTEGER(PC-X)
     COMPUTE WS-CY = FUNCTION INTEGER(PC-Y)
     COMPUTE WS-CZ = FUNCTION INTEGER(PC-Z)
     CALL "WORLD-CELL" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-STATE WS-SKY WS-BLOCK

     MOVE 0 TO CL-LIGHT-MODE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
*>   CC-0069 (operator, 2026-11-29: beta differs from vanilla by the lack of smoothing): the beta mode lights a particle as the vanilla mode does.
     MOVE "acceptance CC-0069 given the beta mode and a crit particle when it is drawn then its vertices are lit with the light of its cell"
         TO TL-CASE
     COMPUTE WS-B = WS-BLOCK * 16 + 256 * WS-SKY * 16
     MOVE SPACES TO TL-EXPECTED
     STRING "6 " FUNCTION TRIM(WS-B) " -65536" DELIMITED BY SIZE INTO TL-EXPECTED
     PERFORM SHOW-FIRST

     MOVE 1 TO CL-LIGHT-MODE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0067 FR-006 given the vanilla mode and a crit particle when it is drawn then its vertices are lit with the light of its cell"
         TO TL-CASE
     COMPUTE WS-B = WS-BLOCK * 16 + 256 * WS-SKY * 16
     MOVE SPACES TO TL-EXPECTED
     STRING "6 " FUNCTION TRIM(WS-B) " -65536" DELIMITED BY SIZE INTO TL-EXPECTED
     PERFORM SHOW-FIRST

*>   The block of the cell gives off light 9, more than the block light of the cell: the block light of the particle is 9.
     MOVE ST-EMIT(WS-STATE + 1) TO WS-KEEP
     MOVE 9 TO ST-EMIT(WS-STATE + 1)
     MOVE 2 TO CL-LIGHT-MODE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE WS-KEEP TO ST-EMIT(WS-STATE + 1)
     MOVE "acceptance CC-0067 FR-006 given the vibrant mode and a crit particle in a block that gives off light 9 then its block light is 9"
         TO TL-CASE
     COMPUTE WS-B = FUNCTION MAX(WS-BLOCK, 9) * 16 + 256 * WS-SKY * 16
     MOVE SPACES TO TL-EXPECTED
     STRING "6 " FUNCTION TRIM(WS-B) " -65536" DELIMITED BY SIZE INTO TL-EXPECTED
     PERFORM SHOW-FIRST

*>   A sweep attack (the wired type of provider class 6) after the crit has gone: full bright in the vanilla mode.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 14
         MOVE WS-T(WS-I) TO WS-TYPE
         CALL "PARTICLE-CLASS" USING WS-TYPE WS-CLASS WS-KIND
         IF WS-CLASS = 6
             MOVE WS-TYPE TO WS-SWEEP
         END-IF
     END-PERFORM
     CALL "TEST-TICKS" USING CLIENT-STATE 40
     MOVE WS-SWEEP TO WS-TYPE
     CALL "TEST-LEVEL-PARTICLE" USING CLIENT-STATE WS-CONN WS-TYPE WS-X WS-Y WS-Z WS-SPREAD-TABLE
         WS-COUNT WS-RANDOM WS-OVERRIDE WS-ALWAYS
     CALL "TEST-TICKS" USING CLIENT-STATE 1
     MOVE 1 TO CL-LIGHT-MODE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0067 FR-006 given the vanilla mode and a sweep attack particle when it is drawn then its vertices are full bright"
         TO TL-CASE
     MOVE "6 1 0" TO TL-EXPECTED
     PERFORM SHOW-FIRST
     STOP RUN.

 SHOW-FIRST.
     MOVE 0 TO WS-B WS-S
     IF RL-PT-COUNT > 0
         COMPUTE WS-B ROUNDED = RL-PT-B(1)
         COMPUTE WS-S ROUNDED = RL-PT-SKY(1)
     END-IF
     MOVE SPACES TO TL-OBSERVED
     EVALUATE RL-PT-COUNT
         WHEN 6
             STRING "6 " FUNCTION TRIM(WS-B) " " FUNCTION TRIM(WS-S) DELIMITED BY SIZE INTO TL-OBSERVED
         WHEN OTHER
             STRING "count " FUNCTION TRIM(WS-B) " " FUNCTION TRIM(WS-S) DELIMITED BY SIZE INTO TL-OBSERVED
     END-EVALUATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM ACC-CC0067-PARTICLE-LIGHT.

 COPY CLTEST.
