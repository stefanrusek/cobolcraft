*> Implementation test (CC-0068; docs/protocol/32 section 8.1): BE-PARTNER-SET rewrites the state of a chest's partner cell without telling the light
*> engine. Section 8.1 touches the engine on a block change only when hasDifferentLightProperties(old, new), so that is correct as long as no two states
*> of a chest block differ in their light properties. For every block of the open set whose key holds "chest", every pair of its states with the same waterlogged value (the partner
*> write changes the type only; a waterlogged chest has dampening 1, 24 part 2 section 5.3) gives L32-DIFF-PROPS 0, in the standard set (needs the generated packs of CC_GENERATED_DIR; without them that part is skipped) and in the cobolcraft set.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-CHEST.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONTENT.
 COPY CBLOCKS.
 COPY L32.
 01 WS-GEN-DIR             PIC X(1100).
 01 WS-ENV                 PIC X(1100).
 01 WS-FILE                PIC X(1200).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-TYPE                BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-SKY                 BINARY-LONG VALUE 1.
 01 WS-B                   BINARY-LONG.
 01 WS-HITS                BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-LAST                BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-EA                  BINARY-LONG.
 01 WS-EB                  BINARY-LONG.
 01 WS-DIFF                BINARY-LONG.
 01 WS-BLOCKS              BINARY-LONG.
 01 WS-DIFFERENT           BINARY-LONG.
 01 WS-PAIRS               BINARY-LONG.
 01 WS-WET-A               BINARY-LONG.
 01 WS-WET-B               BINARY-LONG.
 01 WS-PROPS               PIC X(160).
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN-DIR
     ELSE
         MOVE WS-ENV TO WS-GEN-DIR
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-GEN-DIR TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE = 0
         MOVE CT-TYPE-STANDARD TO WS-TYPE
         CALL "CONTENT-OPEN" USING WS-TYPE WS-GEN-DIR WS-STATUS
         CALL "BLOCKS-OPEN"
         CALL "L32-INIT" USING WS-SKY
         CALL "L32-LOAD-REGISTRY"
         PERFORM COUNT-PAIRS
         MOVE "test light 32 chest 32§8.1 the standard set has chest blocks (at least chest and trapped_chest)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         IF WS-BLOCKS >= 2
             MOVE 1 TO TL-OBSERVED-N
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE "test light 32 chest 32§8.1 standard set: no two states of a chest block with the same waterlogged value differ in light properties" TO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-DIFFERENT TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         CALL "CONTENT-CLOSE"
     END-IF
     MOVE CT-TYPE-COBOLCRAFT TO WS-TYPE
     MOVE SPACES TO WS-GEN-DIR
     CALL "CONTENT-OPEN" USING WS-TYPE WS-GEN-DIR WS-STATUS
     CALL "BLOCKS-OPEN"
     CALL "L32-INIT" USING WS-SKY
     CALL "L32-LOAD-REGISTRY"
     PERFORM COUNT-PAIRS
     MOVE "test light 32 chest 32§8.1 cobolcraft set: no two states of a chest block with the same waterlogged value differ in light properties" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-DIFFERENT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> WS-BLOCKS: the blocks whose key holds "chest"; WS-DIFFERENT: the pairs of states of one such block with L32-DIFF-PROPS 1.
 COUNT-PAIRS.
     MOVE 0 TO WS-BLOCKS WS-DIFFERENT WS-PAIRS
     PERFORM VARYING WS-B FROM 1 BY 1 UNTIL WS-B > CB-BLOCK-COUNT
         MOVE 0 TO WS-HITS
         INSPECT CB-KEY(WS-B) TALLYING WS-HITS FOR ALL "chest"
         IF WS-HITS > 0
             ADD 1 TO WS-BLOCKS
             MOVE CB-FIRST-STATE(WS-B) TO WS-FIRST
             COMPUTE WS-LAST = WS-FIRST + CB-STATES(WS-B) - 1
             PERFORM VARYING WS-S FROM WS-FIRST BY 1 UNTIL WS-S > WS-LAST
                 PERFORM VARYING WS-T FROM WS-FIRST BY 1 UNTIL WS-T > WS-LAST
                     CALL "BLOCKS-STATE-PROPS" USING WS-S WS-PROPS
                     MOVE 0 TO WS-WET-A
                     INSPECT WS-PROPS TALLYING WS-WET-A FOR ALL "waterlogged=true"
                     CALL "BLOCKS-STATE-PROPS" USING WS-T WS-PROPS
                     MOVE 0 TO WS-WET-B
                     INSPECT WS-PROPS TALLYING WS-WET-B FOR ALL "waterlogged=true"
                     IF WS-WET-A = WS-WET-B
                         CALL "L32-ENGINE-STATE" USING WS-S WS-EA
                         CALL "L32-ENGINE-STATE" USING WS-T WS-EB
                         CALL "L32-DIFF-PROPS" USING WS-EA WS-EB WS-DIFF
                         ADD WS-DIFF TO WS-DIFFERENT
                         ADD 1 TO WS-PAIRS
                     END-IF
                 END-PERFORM
             END-PERFORM
         END-IF
     END-PERFORM.
 END PROGRAM TEST-LIGHT-32-CHEST.
