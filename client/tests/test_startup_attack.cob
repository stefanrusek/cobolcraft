*> Implementation test (CC-0102): CC_ATTACK_AT_FRAME (CL-ATK-AT) makes the client press its attack button once, in the first frame from the one given on
*> the world screen, so a screenshot run can hit what the player looks at (an end crystal) without a mouse. A real hosted superflat world of the
*> standard content set (CC_GENERATED_DIR): an end crystal summoned two blocks in front of the player is the attack target; before the frame it stays, from
*> the frame on the attack is sent once and the core removes the crystal.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-STARTUP-ATTACK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-startup-attack".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 32.
 01 WS-FOLDER              PIC X(80) VALUE "w".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 1.
 01 WS-NAME                PIC X(64) VALUE "w".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 1.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-GEN                 PIC X(1024).
 01 WS-N                   BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-E(1) = FUNCTION INTEGER(PL-X)
     COMPUTE WS-E(2) = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-E(3) = FUNCTION INTEGER(PL-Z)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 0"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-E(3) = FUNCTION INTEGER(PL-Z) + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:end_crystal " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 5000000 TO CL-ATK-AT
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "test startup attack: before the frame the end crystal in front of the player stays the attack target" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE TG-ENTITY-HIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO CL-ATK-AT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "test startup attack: from the frame the attack is sent: the crystal is gone" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE TG-ENTITY-HIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test startup attack: and only once" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CL-ATK-AT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.
 END PROGRAM TEST-STARTUP-ATTACK.
 COPY CLTEST.
