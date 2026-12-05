*> Frame measurement of CC-0104 and CC-0105 (docs/protocol/44-8 sections 15.5, 15.6.1, 15.11.2, 15.11.4, 15.11.5 and 15.11.7), in the style of
*> acc_cc0098_mob_motion: two cows of a standard world get the packets a server sends on the update interval of 3 ticks, the client draws 5 frames a tick
*> (10 ms a frame), and the step of the drawn head yaw and of the drawn body yaw from one frame to the next is measured over 200 frames. What a frame draws is
*> read the way the frame builds its meshes: SMOOTH-ENTITIES 1 puts the drawn state of the partial tick into the row (the models read EN-YAW as the body),
*> SMOOTH-ENTITIES 0 puts the tick's own back.
*> Cow A stands and turns its head 90 degrees to look (15.11.4: 10 degrees a tick, so the head yaw sent on the third, sixth and ninth tick is 30, 60 and 90,
*> floor-packed to 29.53125, 59.0625 and 90); no movement packet comes (15.11.5 "A standing mob that looks aside").
*> Cow B walks 1229/4096 block a send along +z at yaw 0, then turns to yaw 90 within one send and walks on along -x; its head, kept within 75 degrees of the
*> body and turned back to it 10 degrees a tick, is sent as 35, 65 and 90 on the three sends from the turn on (floor-packed 33.75, 64.6875, 90).
*> Expected: the head of A turns at most 30.9375 / 3 / 5 = 2.0625 degrees a frame. Its body (15.11.2 case 2 on the client's head yaws 9.84, 19.69, ...,
*> 79.69, 90): the head is "turned" on every second tick, so the body is dragged once, to 75 degrees from the head at 79.6875 (4.6875); the tick that
*> brings the head to 90 is a stable one and drags nothing; when the counter passes 10 the limit is 67.5 and the body goes to 22.5, 17.8125 degrees in
*> that tick (3.5625 a frame), then 7.5 a tick. The body of B turns 90 / 3 / 5 = 6 degrees a frame with its yaw and its head at most 33.75 / 3 / 5 = 2.25.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0105-TURN-FRAMES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY PROTO.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-KEY                 PIC X(112) VALUE "cow".
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROW-AREA            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-UUID                PIC X(16) VALUE LOW-VALUES.
 01 WS-ID                  BINARY-LONG.
 01 WS-ROW-A               BINARY-LONG.
 01 WS-ROW-B               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG VALUE 0.5.
 01 WS-Y                   FLOAT-LONG VALUE 10.
 01 WS-Z                   FLOAT-LONG.
 01 WS-V0                  FLOAT-LONG VALUE 0.
 01 WS-V1                  FLOAT-LONG VALUE 0.
 01 WS-V2                  FLOAT-LONG VALUE 0.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 01 WS-AYAW                FLOAT-SHORT.
 01 WS-AHEAD               FLOAT-SHORT.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-PACKET              BINARY-LONG.
 01 WS-MODE                BINARY-LONG.
 01 WS-MS                  BINARY-LONG VALUE 10.
 01 WS-EVENT               PIC X(24).
 01 WS-F                   BINARY-LONG.
 01 WS-SEND                BINARY-LONG.
 01 WS-DRAWN.
    05 WS-DR OCCURS 4 TIMES FLOAT-LONG.
 01 WS-PREVIOUS.
    05 WS-PR OCCURS 4 TIMES FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-MEASURE.
    05 WS-M OCCURS 4 TIMES.
       10 WS-MIN           FLOAT-LONG.
       10 WS-MAX           FLOAT-LONG.
       10 WS-STILL         BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-E1                  PIC -(6)9.
 01 WS-E2                  PIC -(6)9.
 01 WS-E3                  PIC -(6)9.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CL-INTERP
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     MOVE 300 TO WS-ID
     MOVE 5.5 TO WS-Z
     PERFORM ADD-ENTITY
     MOVE WS-ROW TO WS-ROW-A
     MOVE 301 TO WS-ID
     MOVE 8.5 TO WS-Z
     PERFORM ADD-ENTITY
     MOVE WS-ROW TO WS-ROW-B
*>   One 50 ms step puts the tick clock on the frame clock: from here every fifth frame runs a client tick.
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 4
         MOVE 1000000 TO WS-MIN(WS-K)
         MOVE -1000000 TO WS-MAX(WS-K)
         MOVE 0 TO WS-STILL(WS-K)
         MOVE 0 TO WS-PR(WS-K)
     END-PERFORM
     PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > 200
*>       The packets of a send arrive in the middle of a tick (before its third frame), every 15 frames.
         IF FUNCTION MOD(WS-F, 15) = 3
             COMPUTE WS-SEND = (WS-F + 12) / 15
             PERFORM SEND-A
             PERFORM SEND-B
         END-IF
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ZERO WS-MS
         MOVE 1 TO WS-MODE
         CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-MODE
         MOVE EN-HEAD-YAW(WS-ROW-A) TO WS-DR(1)
         MOVE EN-YAW(WS-ROW-A) TO WS-DR(2)
         MOVE EN-HEAD-YAW(WS-ROW-B) TO WS-DR(3)
         MOVE EN-YAW(WS-ROW-B) TO WS-DR(4)
         MOVE 0 TO WS-MODE
         CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-MODE
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 4
             COMPUTE WS-STEP = FUNCTION MOD(WS-DR(WS-K) - WS-PR(WS-K) + 180, 360) - 180
             IF WS-STEP < WS-MIN(WS-K)
                 MOVE WS-STEP TO WS-MIN(WS-K)
             END-IF
             IF WS-STEP > WS-MAX(WS-K)
                 MOVE WS-STEP TO WS-MAX(WS-K)
             END-IF
             IF FUNCTION ABS(WS-STEP) < 0.000001
                 ADD 1 TO WS-STILL(WS-K)
             END-IF
         END-PERFORM
         MOVE WS-DRAWN TO WS-PREVIOUS
     END-PERFORM

     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0105-1 Given a standing cow whose head turns 90 degrees in 3 sends, When 200 frames are drawn at 5 a tick, Then its head turns at most 2.06 degrees a frame (smallest/largest step in 1/100 degree/frames with no step)" TO TL-CASE
     MOVE "0/206/155" TO TL-EXPECTED
     MOVE 1 TO WS-K
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0105-1 Given that cow, When the frames are drawn, Then its body follows the head by at most 3.56 degrees a frame (smallest/largest step in 1/100 degree/frames with no step)" TO TL-CASE
     MOVE "0/356/145" TO TL-EXPECTED
     MOVE 2 TO WS-K
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0105-2 Given a walking cow that turns 90 degrees in one send, When the frames are drawn, Then its head turns at most 2.25 degrees a frame (smallest/largest step in 1/100 degree/frames with no step)" TO TL-CASE
     MOVE "0/225/155" TO TL-EXPECTED
     MOVE 3 TO WS-K
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0105-2 Given that cow, When the frames are drawn, Then its body turns 6 degrees a frame with its yaw (smallest/largest step in 1/100 degree/frames with no step)" TO TL-CASE
     MOVE "0/600/185" TO TL-EXPECTED
     MOVE 4 TO WS-K
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 ADD-ENTITY.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-UUID" USING PB-BUFFER WS-UUID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TYPE
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-Z
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-V0 WS-V1 WS-V2
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     MOVE 1 TO WS-PACKET
     PERFORM FEED-PACKET
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW.

*> Cow A: Rotate Head on the first three sends.
 SEND-A.
     MOVE 300 TO WS-ID
     IF WS-SEND <= 3
         COMPUTE WS-AHEAD = 30 * WS-SEND
         PERFORM ROTATE-HEAD
     END-IF.

*> Cow B: Move Entity Pos Rot on every send (the turn is in send 5), Rotate Head on sends 5, 6 and 7.
 SEND-B.
     MOVE 301 TO WS-ID
     MOVE 0 TO WS-DX WS-AYAW
     MOVE 1229 TO WS-DZ
     IF WS-SEND >= 5
         MOVE -1229 TO WS-DX
         MOVE 0 TO WS-DZ
         MOVE 90 TO WS-AYAW
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-SHORT" USING PB-BUFFER WS-DX
     CALL "PB-PUT-SHORT" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-SHORT" USING PB-BUFFER WS-DZ
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AYAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     MOVE 55 TO WS-PACKET
     PERFORM FEED-PACKET
     EVALUATE WS-SEND
         WHEN 5
             MOVE 35 TO WS-AHEAD
             PERFORM ROTATE-HEAD
         WHEN 6
             MOVE 65 TO WS-AHEAD
             PERFORM ROTATE-HEAD
         WHEN 7
             MOVE 90 TO WS-AHEAD
             PERFORM ROTATE-HEAD
     END-EVALUATE.

 ROTATE-HEAD.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AHEAD
     MOVE 85 TO WS-PACKET
     PERFORM FEED-PACKET.

 FEED-PACKET.
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET.

*> Measure WS-K as "smallest/largest/count" with the two values in 1/100 degree, rounded.
 SHOW-MEASURE.
     COMPUTE WS-E1 ROUNDED = WS-MIN(WS-K) * 100
     COMPUTE WS-E2 ROUNDED = WS-MAX(WS-K) * 100
     MOVE WS-STILL(WS-K) TO WS-E3
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-E1) "/" FUNCTION TRIM(WS-E2) "/" FUNCTION TRIM(WS-E3) DELIMITED BY SIZE INTO TL-OBSERVED.
 END PROGRAM ACC-CC0105-TURN-FRAMES.
 COPY CLTEST.
