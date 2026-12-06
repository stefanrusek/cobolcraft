*> Implementation test of KEY-BARE, KEY-NAMESPACED and KEY-SAME (content/src/keys.cob): a key with and without the
*> "minecraft:" namespace is one key, other namespaces stay, an empty key is no key.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-KEYS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 01 WS-A                   PIC X(48).
 01 WS-B                   PIC X(48).
 01 WS-FLAG                BINARY-LONG.
 01 WS-E1                  PIC 9.
 01 WS-E2                  PIC 9.
 01 WS-E3                  PIC 9.
 01 WS-E4                  PIC 9.
 PROCEDURE DIVISION.
     MOVE "T" TO TL-MODE

     MOVE "keys KEY-BARE: minecraft:dirt to dirt, dirt stays, cobolcraft:loam stays, spaces stay" TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     MOVE "minecraft:dirt" TO WS-A
     CALL "KEY-BARE" USING WS-A WS-B
     STRING "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "dirt" TO WS-A
     CALL "KEY-BARE" USING WS-A WS-B
     STRING FUNCTION TRIM(TL-OBSERVED) "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "cobolcraft:loam" TO WS-A
     CALL "KEY-BARE" USING WS-A WS-B
     STRING FUNCTION TRIM(TL-OBSERVED) "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE SPACES TO WS-A
     CALL "KEY-BARE" USING WS-A WS-B
     STRING FUNCTION TRIM(TL-OBSERVED) "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "[dirt][dirt][cobolcraft:loam][]" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "keys KEY-NAMESPACED: dirt to minecraft:dirt, minecraft:dirt stays, cobolcraft:loam stays, spaces stay" TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     MOVE "dirt" TO WS-A
     CALL "KEY-NAMESPACED" USING WS-A WS-B
     STRING "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "minecraft:dirt" TO WS-A
     CALL "KEY-NAMESPACED" USING WS-A WS-B
     STRING FUNCTION TRIM(TL-OBSERVED) "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "cobolcraft:loam" TO WS-A
     CALL "KEY-NAMESPACED" USING WS-A WS-B
     STRING FUNCTION TRIM(TL-OBSERVED) "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE SPACES TO WS-A
     CALL "KEY-NAMESPACED" USING WS-A WS-B
     STRING FUNCTION TRIM(TL-OBSERVED) "[" FUNCTION TRIM(WS-B) "]" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "[minecraft:dirt][minecraft:dirt][cobolcraft:loam][]" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "keys KEY-SAME: minecraft:water and water 1, stone and minecraft:stone_bricks 0, two empty keys 0, water and cobolcraft:water 0"
         TO TL-CASE
     MOVE "minecraft:water" TO WS-A
     MOVE "water" TO WS-B
     CALL "KEY-SAME" USING WS-A WS-B WS-FLAG
     MOVE WS-FLAG TO WS-E1
     MOVE "stone" TO WS-A
     MOVE "minecraft:stone_bricks" TO WS-B
     CALL "KEY-SAME" USING WS-A WS-B WS-FLAG
     MOVE WS-FLAG TO WS-E2
     MOVE SPACES TO WS-A WS-B
     CALL "KEY-SAME" USING WS-A WS-B WS-FLAG
     MOVE WS-FLAG TO WS-E3
     MOVE "water" TO WS-A
     MOVE "cobolcraft:water" TO WS-B
     CALL "KEY-SAME" USING WS-A WS-B WS-FLAG
     MOVE WS-FLAG TO WS-E4
     MOVE SPACES TO TL-OBSERVED
     STRING WS-E1 " " WS-E2 " " WS-E3 " " WS-E4 DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "1 0 0 0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     STOP RUN.
 END PROGRAM TEST-KEYS.
