*> The arrival-first rule in the End (CC-0205; core/src/chunk-feed.cob CHUNK-FEED-ON): the End's chunks come from the generation queue through the chunk feed, as the
*> overworld's and the Nether's do, so a change of dimension into the End and a teleport inside it generate and send no chunk in the switch itself (the whole view was made
*> and sent there before anything reached the client), the first chunk sent afterwards is the arrival chunk and the view follows over the ticks. View distance 2 (the
*> arrival chunk is cell 13 of the feed square). Needs the generated packs (a pass without them).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ARRIVAL-END.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY CHUNKFEED.
 COPY GENQUEUE.
 01 WS-SKIP                BINARY-LONG.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-END                 BINARY-LONG VALUE DIM-STANDARD-END.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG VALUE 80.
 01 WS-Z                   FLOAT-LONG VALUE 0.5.
 01 WS-IDS                 PIC X(1024).
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-SUM                 BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-CHUNK-ROW           BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-GENERATED           BINARY-DOUBLE.
 01 WS-LOADED              BINARY-LONG.
 01 WS-SQUARE-0            BINARY-LONG.
 01 WS-SQUARE              BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "PT-OPEN" USING WS-SKIP
     IF WS-SKIP = 1
         MOVE "arrival end: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE 0 TO ND-PLACEHOLDER
     MOVE 12345 TO CW-SEED
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS

*>   the change of dimension into the End, at chunk (20, 0): the view and its ring (chunks 17 to 23) lie clear of the chunks round the origin, which the dragon fight
*>   loads itself in its first tick
     MOVE 328.5 TO WS-X
     CALL "DIM-SWITCH" USING WS-ROW WS-END WS-X WS-Y WS-Z
     MOVE GQ-GENERATED TO WS-GENERATED
     PERFORM COUNT-LOADED
     MOVE WS-SQUARE TO WS-SQUARE-0
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE "arrival end: the change of dimension into the End sends no chunk (id 46) in the switch itself" TO TL-CASE
     PERFORM COUNT-CHUNK-PACKETS
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival end: the feed serves the player in the End (active 1, dimension row 5, chunk x 20)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = CF-ACTIVE(WS-ROW) * 100 + CF-DIM(WS-ROW) * 10 + CF-CX(WS-ROW)
     MOVE 170 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 20 TO WS-CX
     PERFORM FEED-UNTIL-FULL
     MOVE "arrival end: the first tick that sends a chunk of the End sends the arrival chunk" TO TL-CASE
     MOVE WS-FIRST TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival end: the 25 chunks of the view in the End follow over the ticks" TO TL-CASE
     MOVE WS-SUM TO TL-OBSERVED-N
     MOVE 25 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     PERFORM COUNT-LOADED
     MOVE "arrival end: every chunk of the view and its ring loaded since the switch was made by the queue (none inside the sending of a chunk)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = (WS-SQUARE - WS-SQUARE-0) - (GQ-GENERATED - WS-GENERATED)
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival end: the view and the ring of chunks round it are loaded (the light of a sent chunk had its eight neighbours: 49 chunks)" TO TL-CASE
     MOVE WS-SQUARE TO TL-OBSERVED-N
     MOVE 49 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   a teleport inside the End, to chunk (60, 0) (the outer islands)
     MOVE 968.5 TO WS-X
     CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-X WS-Y WS-Z
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE "arrival end: a teleport inside the End sends no chunk (id 46) in the teleport itself" TO TL-CASE
     PERFORM COUNT-CHUNK-PACKETS
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 60 TO WS-CX
     CALL "WORLD-FIND" USING WS-END WS-CX WS-CZ WS-CHUNK-ROW
     MOVE "arrival end: the teleport itself makes the arrival chunk (the queue's first chunk of the new view)" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-CHUNK-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FEED-UNTIL-FULL
     MOVE "arrival end: after the teleport the first tick that sends a chunk sends the arrival chunk" TO TL-CASE
     MOVE WS-FIRST TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival end: the 25 chunks of the view round the teleport target follow" TO TL-CASE
     MOVE WS-SUM TO TL-OBSERVED-N
     MOVE 25 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     GOBACK.

 COUNT-LOADED.
     MOVE 0 TO WS-LOADED WS-SQUARE
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CK-COUNT
         IF CK-USED(WS-I) = 1 AND CK-DIM(WS-I) = DIM-STANDARD-END
             ADD 1 TO WS-LOADED
             IF CK-X(WS-I) >= 17 AND CK-X(WS-I) <= 23 AND FUNCTION ABS(CK-Z(WS-I)) <= 3
                 ADD 1 TO WS-SQUARE
             END-IF
         END-IF
     END-PERFORM.

 COUNT-CHUNK-PACKETS.
     MOVE 0 TO TL-OBSERVED-N
     INSPECT WS-IDS TALLYING TL-OBSERVED-N FOR ALL " 46"
     IF WS-IDS(1:2) = "46"
         ADD 1 TO TL-OBSERVED-N
     END-IF.

 FEED-UNTIL-FULL.
     MOVE 0 TO WS-TICKS WS-SUM WS-FIRST
     PERFORM UNTIL WS-SUM >= 25 OR WS-TICKS > 2000
         CALL "TEST-TICKS-ANSWERED" USING WS-ONE
         ADD 1 TO WS-TICKS
         MOVE 0 TO WS-SUM
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 25
             IF CF-ACTIVE(WS-ROW) = 1 AND CF-DIM(WS-ROW) = DIM-STANDARD-END
                 ADD CF-SENT(WS-ROW, WS-I) TO WS-SUM
             END-IF
         END-PERFORM
         IF WS-FIRST = 0 AND WS-SUM > 0
             MOVE 2 TO WS-FIRST
             IF CF-SENT(WS-ROW, 13) = 1
                 MOVE 1 TO WS-FIRST
             END-IF
         END-IF
     END-PERFORM
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS.
 END PROGRAM TEST-ARRIVAL-END.
 COPY CORETEST.
 COPY PORTALTEST.
