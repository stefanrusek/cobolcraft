*> Guard of the light engine's results (CC-0068; docs/protocol/32-light-engine.md 5.1 to 5.3), cobolcraft world: the fingerprints of the light of twelve chunks after
*> generation lighting and after a fixed series of block changes (L32GUARD.cpy) are the values the engine gave before its propagation was made cheaper (head b1bd6e37).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-GUARD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY CELLS.
 COPY DIMENSIONS.
 COPY L32GUARDWS.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-HOSTILE-MOBS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE CR-GLOWTUBE-LIT TO GD-LAMP
     MOVE CR-GREYSTONE TO GD-SOLID
     MOVE "cobolcraft" TO GD-WORLD
     MOVE 10110101 TO GD-E-SUM(1)
     MOVE 937247649 TO GD-E-HASH(1)
     MOVE 10128028 TO GD-E-SUM(2)
     MOVE 132660141 TO GD-E-HASH(2)
     MOVE 10129448 TO GD-E-SUM(3)
     MOVE 471720334 TO GD-E-HASH(3)
     PERFORM GUARD-RUN
     STOP RUN.

 COPY L32GUARD.
 END PROGRAM TEST-LIGHT-32-GUARD.

 COPY CORETEST.
