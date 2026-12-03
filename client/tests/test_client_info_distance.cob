*> Implementation test of the view distance byte of the client's Client Information (CC-0170; docs/protocol/09 section 3.1 row "Client Information": "view distance =
*> the client's view distance setting"; 03 Client Information: Byte, the requested render distance in chunks): CLP-CONFIG-START and the play packet of
*> CLIENT-INFO-BROADCAST carry the option renderDistance (13 section 7.2: 2 to 32, default 12), not a fixed 8.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-CLIENT-INFO-DISTANCE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-INDEX               BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-HEX                 PIC X(1024).
 01 WS-NAME                PIC X(40).
 01 WS-VALUE               PIC X(4096).
 01 WS-VALUE-LENGTH        BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-DISTANCE            BINARY-LONG.
 01 B-PACKET               PIC X(512) BASED.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     MOVE "T" TO TL-MODE

*>   No option set: the default 12 (0x0c).
     MOVE 2 TO WS-INDEX
     PERFORM SEND-CONFIG
     MOVE "client info distance no renderDistance option: configuration sends the default 12" TO TL-CASE
     MOVE "0005656e5f75730c00017f01000100" TO TL-EXPECTED
     PERFORM CHECK-INFO

     MOVE "renderDistance" TO WS-NAME
     MOVE "32" TO WS-VALUE
     MOVE 2 TO WS-VALUE-LENGTH
     CALL "OPTIONS-SET" USING CLIENT-STATE WS-NAME WS-VALUE WS-VALUE-LENGTH WS-OK
     MOVE 2 TO WS-INDEX
     PERFORM SEND-CONFIG
     MOVE "client info distance renderDistance 32: configuration sends 32" TO TL-CASE
     MOVE "0005656e5f75732000017f01000100" TO TL-EXPECTED
     PERFORM CHECK-INFO

     MOVE "renderDistance" TO WS-NAME
     MOVE "5" TO WS-VALUE
     MOVE 1 TO WS-VALUE-LENGTH
     CALL "OPTIONS-SET" USING CLIENT-STATE WS-NAME WS-VALUE WS-VALUE-LENGTH WS-OK
     MOVE 2 TO WS-INDEX
     PERFORM SEND-CONFIG
     MOVE "client info distance renderDistance 5: configuration sends 5" TO TL-CASE
     MOVE "0005656e5f75730500017f01000100" TO TL-EXPECTED
     PERFORM CHECK-INFO

*>   In play a changed skin part sends the packet again (47 section 5.2): the hat (0x40) off is 63 (0x3f); the distance is the option's.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     MOVE "modelPart_hat" TO WS-NAME
     MOVE "false" TO WS-VALUE
     MOVE 5 TO WS-VALUE-LENGTH
     CALL "OPTIONS-SET" USING CLIENT-STATE WS-NAME WS-VALUE WS-VALUE-LENGTH WS-OK
     CALL "CLIENT-INFO-BROADCAST" USING CLIENT-STATE
     MOVE 1 TO WS-INDEX
     PERFORM READ-SENT
     MOVE "client info distance renderDistance 5: the play packet sends 5" TO TL-CASE
     MOVE "0e05656e5f75730500013f01000100" TO TL-EXPECTED
     PERFORM CHECK-INFO

*>   The option as a number.
     MOVE "N" TO TL-MODE
     MOVE 0 TO WS-DISTANCE
     CALL "OPTIONS-RENDER-DISTANCE" USING CLIENT-STATE WS-DISTANCE
     MOVE "client info distance OPTIONS-RENDER-DISTANCE gives the option renderDistance 5 as the number 5" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE WS-DISTANCE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The configuration opening on a fresh game connection: the second packet queued (after the brand) is Client Information.
 SEND-CONFIG.
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     MOVE PH-CONFIG TO CN-PHASE(WS-CONN)
     CALL "CLP-CONFIG-START" USING CLIENT-STATE WS-CONN
     PERFORM READ-SENT
     .

 READ-SENT.
     MOVE SPACES TO WS-HEX
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND
     IF WS-FOUND = 1
         SET ADDRESS OF B-PACKET TO PB-ADDR
         CALL "TEST-HEX-OF" USING B-PACKET PB-LENGTH WS-HEX
     END-IF
     .

 CHECK-INFO.
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-HEX(1:30) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .
 END PROGRAM TEST-CLIENT-INFO-DISTANCE.

 COPY CLTEST.
