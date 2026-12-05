*> Acceptance test of CC-0098 (docs/protocol/44-8 section 15: the stepped interpolation handler of a living entity, 15.5; the head turn, 15.6.1; the walk
*> animation, 15.8; 18 section 9.2: a mob's movement is sent on its type's update interval, 3 ticks). A cow of a standard world gets Move Entity Pos Rot and
*> Rotate Head every third client tick, as the core sends them for a walking mob: 1229/4096 of a block along x and 22.5 degrees of yaw each. The client draws
*> 5 frames a tick (10 ms a frame). What a frame draws is read the way the frame builds its meshes: SMOOTH-ENTITIES 1 puts the drawn state of the partial tick
*> into the row, SMOOTH-ENTITIES 0 puts the tick's own back. Measured over the last 45 frames (9 ticks, 3 packets) of 150.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0098-MOB-MOTION.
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
 01 WS-ID                  BINARY-LONG VALUE 300.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG VALUE 0.5.
 01 WS-Y                   FLOAT-LONG VALUE 10.
 01 WS-Z                   FLOAT-LONG VALUE 5.5.
 01 WS-V0                  FLOAT-LONG VALUE 0.
 01 WS-V1                  FLOAT-LONG VALUE 0.
 01 WS-V2                  FLOAT-LONG VALUE 0.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-DX                  BINARY-LONG VALUE 1229.
 01 WS-PACKET              BINARY-LONG.
 01 WS-MODE                BINARY-LONG.
 01 WS-MS                  BINARY-LONG VALUE 10.
 01 WS-EVENT               PIC X(24).
 01 WS-F                   BINARY-LONG.
 01 WS-TICKS-SEEN          BINARY-LONG VALUE 0.
 01 WS-LAST-TICK           BINARY-DOUBLE.
 01 WS-DRAWN-X             FLOAT-LONG.
 01 WS-DRAWN-YAW           FLOAT-LONG.
 01 WS-DRAWN-HEAD          FLOAT-LONG.
 01 WS-PREV-X              FLOAT-LONG.
 01 WS-PREV-YAW            FLOAT-LONG.
 01 WS-PREV-HEAD           FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-MEASURE.
    05 WS-M OCCURS 4 TIMES.
       10 WS-MIN           FLOAT-LONG.
       10 WS-MAX           FLOAT-LONG.
       10 WS-STILL         BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-SCALE               BINARY-LONG.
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
     MOVE 0 TO PB-POS
     MOVE 1 TO WS-PACKET
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
*>   One 50 ms step puts the tick clock on the frame clock: from here every fifth frame runs a client tick.
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 4
         MOVE 1000000 TO WS-MIN(WS-K)
         MOVE -1000000 TO WS-MAX(WS-K)
         MOVE 0 TO WS-STILL(WS-K)
     END-PERFORM
     MOVE EN-X(WS-ROW) TO WS-PREV-X
     MOVE EN-YAW(WS-ROW) TO WS-PREV-YAW
     MOVE EN-HEAD-YAW(WS-ROW) TO WS-PREV-HEAD
     MOVE CL-NEXT-TICK TO WS-LAST-TICK
     PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > 150
*>       The packets of a send arrive in the middle of a tick (before its third frame), every 15 frames.
         IF FUNCTION MOD(WS-F, 15) = 3
             ADD 22.5 TO WS-YAW
             CALL "PB-RESET" USING PB-BUFFER
             CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
             CALL "PB-PUT-SHORT" USING PB-BUFFER WS-DX
             CALL "PB-PUT-SHORT" USING PB-BUFFER WS-ZERO
             CALL "PB-PUT-SHORT" USING PB-BUFFER WS-ZERO
             CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-YAW
             CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
             MOVE 0 TO PB-POS
             MOVE 55 TO WS-PACKET
             CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET
             CALL "PB-RESET" USING PB-BUFFER
             CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-YAW
             MOVE 0 TO PB-POS
             MOVE 85 TO WS-PACKET
             CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET
         END-IF
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ZERO WS-MS
         MOVE 1 TO WS-MODE
         CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-MODE
         MOVE EN-X(WS-ROW) TO WS-DRAWN-X
         MOVE EN-YAW(WS-ROW) TO WS-DRAWN-YAW
         MOVE EN-HEAD-YAW(WS-ROW) TO WS-DRAWN-HEAD
         MOVE 0 TO WS-MODE
         CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-MODE
         IF WS-F > 105
             COMPUTE WS-STEP = WS-DRAWN-X - WS-PREV-X
             MOVE 1 TO WS-K
             PERFORM NOTE-STEP
             COMPUTE WS-STEP = FUNCTION MOD(WS-DRAWN-YAW - WS-PREV-YAW + 180, 360) - 180
             MOVE 2 TO WS-K
             PERFORM NOTE-STEP
             COMPUTE WS-STEP = FUNCTION MOD(WS-DRAWN-HEAD - WS-PREV-HEAD + 180, 360) - 180
             MOVE 3 TO WS-K
             PERFORM NOTE-STEP
*>           The walk animation speed of the tick this frame ran (a frame with a client tick moves the tick clock on).
             IF CL-NEXT-TICK NOT = WS-LAST-TICK
                 ADD 1 TO WS-TICKS-SEEN
                 MOVE EN-WALK-SPEED(WS-ROW) TO WS-STEP
                 MOVE 4 TO WS-K
                 PERFORM NOTE-STEP
             END-IF
         END-IF
         MOVE CL-NEXT-TICK TO WS-LAST-TICK
         MOVE WS-DRAWN-X TO WS-PREV-X
         MOVE WS-DRAWN-YAW TO WS-PREV-YAW
         MOVE WS-DRAWN-HEAD TO WS-PREV-HEAD
     END-PERFORM

     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0098-1 Given a walking cow sent every third tick, When 45 frames are drawn at 5 a tick, Then each frame moves it 0.0200 blocks (smallest/largest step in 1/10000 block/frames with no step)" TO TL-CASE
     MOVE "200/200/0" TO TL-EXPECTED
     MOVE 1 TO WS-K
     MOVE 10000 TO WS-SCALE
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0098-2 Given the cow turns 22.5 degrees a send, When the frames are drawn, Then each frame turns its body 1.50 degrees (smallest/largest step in 1/100 degree/frames with no step)" TO TL-CASE
     MOVE "150/150/0" TO TL-EXPECTED
     MOVE 2 TO WS-K
     MOVE 100 TO WS-SCALE
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0098-2 Given Rotate Head with the same yaw, When the frames are drawn, Then each frame turns its head 1.50 degrees (smallest/largest step in 1/100 degree/frames with no step)" TO TL-CASE
     MOVE "150/150/0" TO TL-EXPECTED
     MOVE 3 TO WS-K
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0098-3 Given the cow walks 1229/12288 block a tick, When 9 client ticks pass, Then its walk animation speed is 0.4001 (4 times that) in every one of them (smallest/largest in 1/10000/ticks seen)" TO TL-CASE
     MOVE "4001/4001/9" TO TL-EXPECTED
     MOVE 4 TO WS-K
     MOVE 10000 TO WS-SCALE
     MOVE WS-TICKS-SEEN TO WS-STILL(4)
     PERFORM SHOW-MEASURE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> One value of measure WS-K: the smallest, the largest, and how many were no step at all.
 NOTE-STEP.
     IF WS-STEP < WS-MIN(WS-K)
         MOVE WS-STEP TO WS-MIN(WS-K)
     END-IF
     IF WS-STEP > WS-MAX(WS-K)
         MOVE WS-STEP TO WS-MAX(WS-K)
     END-IF
     IF FUNCTION ABS(WS-STEP) < 0.000001
         ADD 1 TO WS-STILL(WS-K)
     END-IF.

*> Measure WS-K as "smallest/largest/count" with the two values multiplied by WS-SCALE and rounded.
 SHOW-MEASURE.
     COMPUTE WS-E1 ROUNDED = WS-MIN(WS-K) * WS-SCALE
     COMPUTE WS-E2 ROUNDED = WS-MAX(WS-K) * WS-SCALE
     MOVE WS-STILL(WS-K) TO WS-E3
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-E1) "/" FUNCTION TRIM(WS-E2) "/" FUNCTION TRIM(WS-E3) DELIMITED BY SIZE INTO TL-OBSERVED.
 END PROGRAM ACC-CC0098-MOB-MOTION.
 COPY CLTEST.
