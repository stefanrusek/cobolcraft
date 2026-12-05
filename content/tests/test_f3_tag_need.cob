*> Test of the shared test helper TEST-TAG-NEED (tools/testlib/TESTSTATE.cpy; specs/003-vanilla-movement plan "Infrastructure setup" and
*> "Risks", the tag row): a test puts a block into a named block tag through TAG-PUT when the open set lacks it; the members the
*> tag already has stay. A tag that cannot be set (the block key is unknown) prints a FAIL line that names the tag: the program
*> runs itself again with the argument bad-tag and reads what that run printed.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-TAG-NEED.
 ENVIRONMENT DIVISION.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT OUT-FILE ASSIGN TO WS-OUT-PATH
         ORGANIZATION IS LINE SEQUENTIAL
         FILE STATUS IS WS-FS.
 DATA DIVISION.
 FILE SECTION.
 FD OUT-FILE.
 01 OUT-RECORD              PIC X(400).
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONTENT.
 01 WS-FS                   PIC XX.
 01 WS-OUT-PATH             PIC X(64).
 01 WS-ARG                  PIC X(40).
 01 WS-COMMAND              PIC X(600).
 01 WS-REGISTRY             PIC X(48) VALUE "block".
 01 WS-TAG                  PIC X(112).
 01 WS-KEY                  PIC X(40).
 01 WS-BLOCK-KEY            PIC X(112).
 01 WS-ROW                  PIC X(819).
 01 WS-LADDER               BINARY-LONG.
 01 WS-VINE                 BINARY-LONG.
 01 WS-HAS                  BINARY-LONG.
 01 WS-COUNT                BINARY-LONG.
 01 WS-CAPACITY             BINARY-LONG VALUE 8.
 01 WS-IDS-TABLE.
    05 WS-IDS               BINARY-LONG OCCURS 8 TIMES.
 01 WS-STATUS               BINARY-LONG.
 01 WS-I                    BINARY-LONG.
 01 WS-HITS                 BINARY-LONG.
 01 WS-LINE                 PIC X(400).
 PROCEDURE DIVISION.
     ACCEPT WS-ARG FROM COMMAND-LINE
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE "minecraft:climbable" TO WS-TAG
     IF WS-ARG = "bad-tag"
         MOVE "no_such_block" TO WS-KEY
         CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
         STOP RUN
     END-IF
     MOVE "ladder" TO WS-BLOCK-KEY
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-BLOCK-KEY WS-LADDER WS-ROW WS-STATUS
     MOVE "vine" TO WS-BLOCK-KEY
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-BLOCK-KEY WS-VINE WS-ROW WS-STATUS

     CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-LADDER WS-HAS
     MOVE "tag need: the standard set opened without packs has no ladder in climbable" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-HAS TO TL-OBSERVED-N
     PERFORM ASSERT-N

     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-LADDER WS-HAS
     MOVE "tag need: after the helper the ladder is in climbable" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-HAS TO TL-OBSERVED-N
     PERFORM ASSERT-N

     MOVE "vine" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-VINE WS-HAS
     MOVE "tag need: a second block is added to the tag" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-HAS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-LADDER WS-HAS
     MOVE "tag need: the member the tag had stays" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-HAS TO TL-OBSERVED-N
     PERFORM ASSERT-N

     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE 0 TO WS-COUNT
     CALL "CONTENT-TAG-MEMBERS" USING WS-REGISTRY WS-TAG WS-COUNT WS-IDS-TABLE WS-CAPACITY WS-STATUS
     MOVE "tag need: a block the tag holds is not added again (2 members)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N

     MOVE "bad-tag" TO WS-ARG
     MOVE "climbable" TO WS-KEY
     MOVE "tag need: a tag that cannot be set prints a FAIL line with the tag name" TO TL-CASE
     PERFORM CHECK-RERUN
     STOP RUN.

*> Runs this program again with WS-ARG and counts the output lines that hold " FAIL expected=" and WS-KEY.
 CHECK-RERUN.
     MOVE SPACES TO WS-OUT-PATH
     STRING "build/f3-tag-need-" FUNCTION TRIM(WS-ARG) ".txt" DELIMITED BY SIZE INTO WS-OUT-PATH
     MOVE SPACES TO WS-COMMAND
     STRING FUNCTION TRIM(FUNCTION MODULE-PATH) " " FUNCTION TRIM(WS-ARG) " > " FUNCTION TRIM(WS-OUT-PATH) " 2>&1"
         DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     MOVE 0 TO WS-HITS
     OPEN INPUT OUT-FILE
     PERFORM UNTIL WS-FS NOT = "00"
         MOVE SPACES TO OUT-RECORD
         READ OUT-FILE
             AT END
                 MOVE "10" TO WS-FS
             NOT AT END
                 MOVE OUT-RECORD TO WS-LINE
                 MOVE 0 TO WS-I
                 INSPECT WS-LINE TALLYING WS-I FOR ALL " FAIL expected="
                 IF WS-I > 0
                     MOVE 0 TO WS-I
                     INSPECT WS-LINE TALLYING WS-I FOR ALL FUNCTION TRIM(WS-KEY)
                     IF WS-I > 0
                         ADD 1 TO WS-HITS
                     END-IF
                 END-IF
         END-READ
     END-PERFORM
     CLOSE OUT-FILE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-HITS TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 ASSERT-T.
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-F3-TAG-NEED.
 COPY TESTSTATE.
