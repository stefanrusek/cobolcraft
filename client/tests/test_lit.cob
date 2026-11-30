*> Implementation test of LIGHT-MARK, LIT-FLUSH and LIT-FLUSH-HAND (CC-0067, FR-006; lit.cob): in the vanilla and vibrant modes the scalar light of an
*> entity, an item or the hand is the mark 1024 + (block + 16 x sky) / 256, and the vertices made with it become lit vertices (shim-abi section 9:
*> brightness block x 16 + 256 x sky x 16, sky -(1 + shade + 256 x 255)) of the light of their mark, in the beta mode too (CC-0069).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY TESTLIB.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-LIGHT               FLOAT-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-B                   PIC -(6)9.9(4).
 01 WS-S                   PIC -(6)9.
 PROCEDURE DIVISION.
     MOVE 0 TO CL-LIGHT-MODE
     MOVE 12 TO WS-SKY
     MOVE 7 TO WS-BLOCK
     MOVE 0.4 TO WS-LIGHT
     MOVE 0 TO RL-EN-COUNT RL-GI-COUNT RL-HAND-COUNT RL-HA-COUNT
     CALL "LIGHT-MARK" USING CLIENT-STATE WS-SKY WS-BLOCK WS-LIGHT
     MOVE 1 TO RL-EN-COUNT
     MOVE 600 TO RL-EN-B(1)
     MOVE 0 TO RL-EN-SKY(1)
     CALL "LIT-FLUSH" USING CLIENT-STATE
     CALL "LIT-FLUSH-HAND" USING CLIENT-STATE
*>   CC-0069 (operator, 2026-11-29: beta differs from vanilla by the lack of smoothing): the beta mode marks as the vanilla mode does.
     MOVE "lit beta CC-0069: the light is the mark 1024 + 199 / 256; a vertex of brightness 600 becomes lit: 49264, shade 149" TO TL-CASE
     MOVE "1024.7773 49264.0000 -65430" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     COMPUTE WS-B ROUNDED = WS-LIGHT
     STRING FUNCTION TRIM(WS-B) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE 1 TO WS-I
     PERFORM SHOW-EN
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 1 TO CL-LIGHT-MODE
     MOVE 0 TO RL-EN-COUNT
     CALL "LIGHT-MARK" USING CLIENT-STATE WS-SKY WS-BLOCK WS-LIGHT
     MOVE "lit vanilla: the mark of sky 12, block 7 is 1024 + 199 / 256" TO TL-CASE
     MOVE "1024.7773" TO TL-EXPECTED
     COMPUTE WS-B ROUNDED = WS-LIGHT
     MOVE FUNCTION TRIM(WS-B) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Vertex 1: shade 0.8 of the mark; vertex 2: full bright (brightness 1), not made with the mark; vertex 3: the mark itself (shade 1); vertex 4 after a
*>   second mark (sky 0, block 15), shade 0.5.
     MOVE 3 TO RL-EN-COUNT
     COMPUTE RL-EN-B(1) = 0.8 * WS-LIGHT
     MOVE 1 TO RL-EN-B(2)
     MOVE WS-LIGHT TO RL-EN-B(3)
     MOVE 0 TO RL-EN-SKY(1) RL-EN-SKY(2) RL-EN-SKY(3)
     MOVE 0 TO WS-SKY
     MOVE 15 TO WS-BLOCK
     CALL "LIGHT-MARK" USING CLIENT-STATE WS-SKY WS-BLOCK WS-LIGHT
     MOVE 4 TO RL-EN-COUNT
     COMPUTE RL-EN-B(4) = 0.5 * WS-LIGHT
     MOVE 0 TO RL-EN-SKY(4)
     MOVE 1 TO RL-GI-COUNT
     MOVE WS-LIGHT TO RL-GI-B(1)
     MOVE 0 TO RL-GI-SKY(1)
     CALL "LIT-FLUSH" USING CLIENT-STATE
     MOVE "lit vanilla: entity vertices take the light of their own mark and their shade; a full bright vertex stays" TO TL-CASE
     MOVE "49264.0000 -65485 1.0000 0 49264.0000 -65536 240.0000 -65409" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         PERFORM SHOW-EN
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "lit vanilla: a ground item vertex is lit the same way (sky 0, block 15, shade 1)" TO TL-CASE
     MOVE "240.0000 -65536" TO TL-EXPECTED
     COMPUTE WS-B ROUNDED = RL-GI-B(1)
     COMPUTE WS-S ROUNDED = RL-GI-SKY(1)
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-B) " " FUNCTION TRIM(WS-S) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The hand meshes: every vertex made with the last mark (sky 15, block 3), wherever it is in the mesh; a vertex that is lit already stays.
     MOVE 2 TO CL-LIGHT-MODE
     MOVE 15 TO WS-SKY
     MOVE 3 TO WS-BLOCK
     CALL "LIGHT-MARK" USING CLIENT-STATE WS-SKY WS-BLOCK WS-LIGHT
     MOVE 2 TO RL-HAND-COUNT
     MOVE 240 TO RL-HAND-B(1)
     MOVE -65536 TO RL-HAND-SKY(1)
     COMPUTE RL-HAND-B(2) = 0.4 * WS-LIGHT
     MOVE 0 TO RL-HAND-SKY(2)
     MOVE 1 TO RL-HA-COUNT
     MOVE WS-LIGHT TO RL-HA-B(1)
     MOVE 0 TO RL-HA-SKY(1)
     CALL "LIT-FLUSH-HAND" USING CLIENT-STATE
     MOVE "lit vibrant: hand and arm vertices take the light of the last mark; a lit vertex stays" TO TL-CASE
     MOVE "240.0000 -65536 61488.0000 -65383 61488.0000 -65536" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         COMPUTE WS-B ROUNDED = RL-HAND-B(WS-I)
         COMPUTE WS-S ROUNDED = RL-HAND-SKY(WS-I)
         STRING FUNCTION TRIM(WS-B) " " FUNCTION TRIM(WS-S) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     END-PERFORM
     COMPUTE WS-B ROUNDED = RL-HA-B(1)
     COMPUTE WS-S ROUNDED = RL-HA-SKY(1)
     STRING FUNCTION TRIM(WS-B) " " FUNCTION TRIM(WS-S) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-EN.
     COMPUTE WS-B ROUNDED = RL-EN-B(WS-I)
     COMPUTE WS-S ROUNDED = RL-EN-SKY(WS-I)
     STRING FUNCTION TRIM(WS-B) " " FUNCTION TRIM(WS-S) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P.

 END PROGRAM TEST-LIT.
