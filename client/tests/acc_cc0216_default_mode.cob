*> Acceptance test (CC-0216, the operator's decision of 2026-12-04): the vibrant lighting mode is the default. A client without an
*> options file, one whose options.txt has no lightingMode line and one whose line names no lighting mode come up in the vibrant mode
*> (CL-LIGHT-MODE 2, the option "vibrant"); a file that names "vanilla", "beta" or "vibrant" decides the mode. The options screen of a
*> new installation shows lightingMode: "vibrant" in the first button of page 1; a click goes on to "beta" (the name after the last is
*> the first), saved at once, and the next start keeps it. The file written by a new installation names "vibrant".
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0216-DEFAULT-MODE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0216-mode".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 29.
 01 WS-PATH                PIC X(256) VALUE "build/client-test-cc0216-mode/options.txt".
 01 WS-FILE-TEXT           PIC X(16384).
 01 WS-CAPACITY            BINARY-LONG VALUE 16384.
 01 WS-LENGTH              BINARY-LONG.
 01 WS-NAME                PIC X(40).
 01 WS-VALUE               PIC X(64).
 01 WS-VALUE-LENGTH        BINARY-LONG.
 01 WS-LINE-VALUE          PIC X(64).
 01 WS-FOUND               BINARY-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-ARG                 BINARY-LONG.
 01 WS-D1                  PIC 9.
 01 WS-D4                  PIC 9(4).
 PROCEDURE DIVISION.
     MOVE "T" TO TL-MODE

*>   No options file: before a start (CL-INIT alone) and after it.
     CALL "SYSTEM" USING "rm -rf build/client-test-cc0216-mode"
     CALL "CL-INIT" USING CLIENT-STATE
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given a client that read no file (CL-INIT) Then the lighting mode is vibrant (2)" TO TL-CASE
     MOVE '2 "vibrant"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given a game directory without an options file When the client starts Then the lighting mode is vibrant (2)"
         TO TL-CASE
     MOVE '2 "vibrant"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-READ-FILE" USING WS-PATH WS-FILE-TEXT WS-CAPACITY WS-LENGTH
     MOVE "acceptance CC-0216 Given a game directory without an options file When the client starts Then it writes no options.txt (length -1)"
         TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE -1 TO TL-EXPECTED-N
     MOVE WS-LENGTH TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "T" TO TL-MODE

*>   The options screen of that client: the first button of page 1.
     CALL "SCREEN-BUILD" USING CLIENT-STATE
     MOVE ACT-OPTIONS TO WS-ACTION
     MOVE 0 TO WS-ARG
     CALL "SCREEN-ACTION" USING CLIENT-STATE WS-ACTION WS-ARG
     CALL "SCREEN-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0216 Given a new installation When the options screen opens Then the first button of page 1 (y 34) reads "
         & "lightingMode: ""vibrant""" TO TL-CASE
     MOVE 'lightingMode: "vibrant" 034' TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE SM-W-Y(2) TO WS-D4
     STRING SM-W-TEXT(2)(1:SM-W-LENGTH(2)) " " WS-D4(2:3) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SM-W-ACTION(2) TO WS-ACTION
     MOVE SM-W-ARG(2) TO WS-ARG
     CALL "SCREEN-ACTION" USING CLIENT-STATE WS-ACTION WS-ARG
     CALL "SCREEN-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0216 When that button is clicked Then it reads lightingMode: ""beta"" and the mode is beta (0) at once" TO TL-CASE
     MOVE 'lightingMode: "beta" 0' TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE CL-LIGHT-MODE TO WS-D1
     STRING SM-W-TEXT(2)(1:SM-W-LENGTH(2)) " " WS-D1 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FILE-LINE
     MOVE "acceptance CC-0216 When that button is clicked Then options.txt holds lightingMode:""beta""" TO TL-CASE
     MOVE '"beta"' TO TL-EXPECTED
     MOVE WS-LINE-VALUE TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The next start reads that file: the mode the player chose stays.
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given the player chose beta When the client starts again Then the lighting mode is beta (0)" TO TL-CASE
     MOVE '0 "beta"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   An options file without the lightingMode line (renderDistance 7 shows that the file was read).
     CALL "SYSTEM" USING "rm -rf build/client-test-cc0216-mode && mkdir -p build/client-test-cc0216-mode"
     CALL "SYSTEM" USING 'printf "version:5023\nrenderDistance:7\n" > build/client-test-cc0216-mode/options.txt'
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "renderDistance" TO WS-NAME
     CALL "OPTIONS-GET" USING CLIENT-STATE WS-NAME WS-VALUE WS-VALUE-LENGTH WS-FOUND
     STRING " renderDistance " WS-VALUE(1:WS-VALUE-LENGTH) DELIMITED BY SIZE INTO TL-OBSERVED(12:)
     MOVE "acceptance CC-0216 Given an options.txt without a lightingMode line When the client starts Then the lighting mode is vibrant (2)"
         TO TL-CASE
     MOVE '2 "vibrant" renderDistance 7' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A line whose value names no lighting mode is skipped (13 section 7.1: the option keeps its value, the default).
     CALL "SYSTEM" USING 'printf "version:5023\nlightingMode:\"turbo\"\n" > build/client-test-cc0216-mode/options.txt'
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given an options.txt with lightingMode:""turbo"" When the client starts Then the lighting mode is vibrant (2)"
         TO TL-CASE
     MOVE '2 "vibrant"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A file that names a mode decides it.
     CALL "SYSTEM" USING 'printf "version:5023\nlightingMode:\"vanilla\"\n" > build/client-test-cc0216-mode/options.txt'
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given an options.txt with lightingMode:""vanilla"" When the client starts Then the lighting mode is vanilla (1)"
         TO TL-CASE
     MOVE '1 "vanilla"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "SYSTEM" USING 'printf "version:5023\nlightingMode:\"beta\"\n" > build/client-test-cc0216-mode/options.txt'
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given an options.txt with lightingMode:""beta"" When the client starts Then the lighting mode is beta (0)"
         TO TL-CASE
     MOVE '0 "beta"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "SYSTEM" USING 'printf "version:5023\nlightingMode:\"vibrant\"\n" > build/client-test-cc0216-mode/options.txt'
     PERFORM START-CLIENT
     PERFORM MODE-TEXT
     MOVE "acceptance CC-0216 Given an options.txt with lightingMode:""vibrant"" When the client starts Then the lighting mode is vibrant (2)"
         TO TL-CASE
     MOVE '2 "vibrant"' TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The file a new installation writes (OPTIONS-SAVE, as after any changed option) names the vibrant mode.
     CALL "SYSTEM" USING "rm -rf build/client-test-cc0216-mode"
     PERFORM START-CLIENT
     CALL "OPTIONS-SAVE" USING CLIENT-STATE
     PERFORM FILE-LINE
     MOVE "acceptance CC-0216 Given a new installation When its options are saved Then options.txt holds lightingMode:""vibrant""" TO TL-CASE
     MOVE '"vibrant"' TO TL-EXPECTED
     MOVE WS-LINE-VALUE TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO RETURN-CODE
     STOP RUN.

 START-CLIENT.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE "Alice" TO CL-NAME
     MOVE 5 TO CL-NAME-LENGTH
     MOVE WS-DIR TO CL-GAME-DIR
     MOVE WS-DIR-LENGTH TO CL-GAME-DIR-LENGTH
     CALL "CL-START" USING CLIENT-STATE.

*> "<CL-LIGHT-MODE> <the stored value of the option lightingMode>".
 MODE-TEXT.
     MOVE "lightingMode" TO WS-NAME
     CALL "OPTIONS-GET" USING CLIENT-STATE WS-NAME WS-VALUE WS-VALUE-LENGTH WS-FOUND
     MOVE CL-LIGHT-MODE TO WS-D1
     MOVE SPACES TO TL-OBSERVED
     STRING WS-D1 " " WS-VALUE(1:WS-VALUE-LENGTH) DELIMITED BY SIZE INTO TL-OBSERVED.

*> The value of the lightingMode line of the game directory's options.txt.
 FILE-LINE.
     MOVE "lightingMode" TO WS-NAME
     CALL "TEST-READ-FILE" USING WS-PATH WS-FILE-TEXT WS-CAPACITY WS-LENGTH
     CALL "TEST-OPT-LINE" USING WS-FILE-TEXT WS-LENGTH WS-NAME WS-LINE-VALUE WS-FOUND.
 END PROGRAM ACC-CC0216-DEFAULT-MODE.

 COPY CLTEST.
 COPY OPTTEST.
