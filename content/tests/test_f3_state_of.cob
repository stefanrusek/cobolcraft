*> Test of the shared test helper TEST-STATE-OF (tools/testlib/TESTSTATE.cpy; specs/003-vanilla-movement plan "Infrastructure setup"):
*> the state id of a block key with a property text under each content set. The cobolcraft ids are those of
*> docs/design/standin-content.md section 2.2 (glowtube lit=false is state 14, goto_pad state 16); under the standard set the state
*> found is read back through CONTENT-STATE-PROPS. An unknown key or property prints a FAIL line that names the key: the program runs
*> itself again with an argument (bad-key, bad-prop) and reads what that run printed.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-STATE-OF.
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
 01 CT-PROPS.
    05 CTP-COUNT            BINARY-LONG.
    05 CTP-ENTRY OCCURS 16 TIMES.
       10 CTP-NAME          PIC X(24).
       10 CTP-VALUE         PIC X(32).
 01 WS-FS                   PIC XX.
 01 WS-OUT-PATH             PIC X(64).
 01 WS-ARG                  PIC X(40).
 01 WS-COMMAND              PIC X(600).
 01 WS-KEY                  PIC X(40).
 01 WS-PROPS                PIC X(80).
 01 WS-STATE                BINARY-LONG.
 01 WS-STATUS               BINARY-LONG.
 01 WS-I                    BINARY-LONG.
 01 WS-HITS                 BINARY-LONG.
 01 WS-LINE                 PIC X(400).
 01 WS-SEEN                 PIC X(120).
 PROCEDURE DIVISION.
     ACCEPT WS-ARG FROM COMMAND-LINE
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     IF WS-ARG = "bad-key"
         MOVE "no_such_block" TO WS-KEY
         MOVE SPACES TO WS-PROPS
         CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
         DISPLAY "state " WS-STATE
         STOP RUN
     END-IF
     IF WS-ARG = "bad-prop"
         MOVE "oak_slab" TO WS-KEY
         MOVE "type=sideways" TO WS-PROPS
         CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
         DISPLAY "state " WS-STATE
         STOP RUN
     END-IF

*>   Standard set: a block without properties, and one with properties read back from the state found.
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE -5 TO WS-STATE
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     MOVE "state of: standard set, stone without properties is state 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     MOVE -5 TO WS-STATE
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     MOVE SPACES TO WS-SEEN
     MOVE 0 TO CTP-COUNT
     IF WS-STATE > 0
         CALL "CONTENT-STATE-PROPS" USING WS-STATE CT-PROPS WS-STATUS
     END-IF
     MOVE 1 TO WS-HITS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CTP-COUNT
         STRING FUNCTION TRIM(CTP-NAME(WS-I)) "=" FUNCTION TRIM(CTP-VALUE(WS-I)) "," DELIMITED BY SIZE
             INTO WS-SEEN WITH POINTER WS-HITS
     END-PERFORM
     MOVE "state of: standard set, oak_slab type=bottom,waterlogged=false is a state with those properties" TO TL-CASE
     MOVE "type=bottom,waterlogged=false," TO TL-EXPECTED
     MOVE WS-SEEN TO TL-OBSERVED
     PERFORM ASSERT-T

*>   Cobolcraft set (standin-content 2.2).
     MOVE CT-TYPE-COBOLCRAFT TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE "cobolcraft:glowtube" TO WS-KEY
     MOVE "lit=false" TO WS-PROPS
     MOVE -5 TO WS-STATE
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     MOVE "state of: cobolcraft set, glowtube lit=false is state 14" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "cobolcraft:goto_pad" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE -5 TO WS-STATE
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     MOVE "state of: cobolcraft set, goto_pad without properties is state 16" TO TL-CASE
     MOVE 16 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   Loud failures: the run with an unknown key or property prints a FAIL line that names the key.
     MOVE "bad-key" TO WS-ARG
     MOVE "no_such_block" TO WS-KEY
     MOVE "state of: an unknown key prints a FAIL line with the key" TO TL-CASE
     PERFORM CHECK-RERUN
     MOVE "bad-prop" TO WS-ARG
     MOVE "oak_slab" TO WS-KEY
     MOVE "state of: an unknown property prints a FAIL line with the key" TO TL-CASE
     PERFORM CHECK-RERUN
     STOP RUN.

*> Runs this program again with WS-ARG and counts the output lines that hold " FAIL expected=" and WS-KEY.
 CHECK-RERUN.
     MOVE SPACES TO WS-OUT-PATH
     STRING "build/f3-state-of-" FUNCTION TRIM(WS-ARG) ".txt" DELIMITED BY SIZE INTO WS-OUT-PATH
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
 END PROGRAM TEST-F3-STATE-OF.
 COPY TESTSTATE.
