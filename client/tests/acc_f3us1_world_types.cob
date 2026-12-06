*> Acceptance test of feature 003, user story 1, scenario 12 and success criterion SC-002 (specs/003-vanilla-movement/spec.md;
*> research R11): one key sequence (forward, sprint, a jump, a strafe, sneaking, release) played through TEST-KEYS-RUN over the
*> same open ground ends at the same position under the cobolcraft set and under the standard set, tick by tick. Each run has
*> the body of its set, which PLAYER-POSE-BOX gives (contracts/block-movement.md section 3). The cobolcraft run uses the floor of TEST-PLAY (top
*> at y 10); the standard run lays stone at the same height in the chunk (0, 0).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-WORLD-TYPES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER               BINARY-LONG.
 01 WS-KEYS.
    05 WS-KEY-COUNT         BINARY-LONG.
    05 WS-KEY-ROW OCCURS 64 TIMES.
       10 WS-K-TICK         BINARY-LONG.
       10 WS-K-KEY          BINARY-LONG.
       10 WS-K-KIND         BINARY-LONG.
 01 WS-TICKS                BINARY-LONG VALUE 60.
 01 WS-TRACK.
    05 WS-TRACK-COUNT       BINARY-LONG.
    05 WS-TRACK-ROW OCCURS 400 TIMES.
       10 WS-T-X            FLOAT-LONG.
       10 WS-T-Y            FLOAT-LONG.
       10 WS-T-Z            FLOAT-LONG.
 01 WS-FIRST.
    05 WS-FIRST-COUNT       BINARY-LONG.
    05 WS-FIRST-ROW OCCURS 400 TIMES.
       10 WS-F-X            FLOAT-LONG.
       10 WS-F-Y            FLOAT-LONG.
       10 WS-F-Z            FLOAT-LONG.
 01 WS-I                    BINARY-LONG.
 01 WS-DIFFER               BINARY-LONG.
 01 WS-FIRST-TICK           BINARY-LONG.
 01 WS-PX                   FLOAT-LONG VALUE 8.5.
 01 WS-PY                   FLOAT-LONG VALUE 10.
 01 WS-PZ                   FLOAT-LONG VALUE 1.5.
 01 WS-KEY                  PIC X(40).
 01 WS-PROPS                PIC X(80).
 01 WS-X1                   BINARY-LONG VALUE 0.
 01 WS-X2                   BINARY-LONG VALUE 15.
 01 WS-Z1                   BINARY-LONG VALUE 0.
 01 WS-Z2                   BINARY-LONG VALUE 15.
 01 WS-Y                    BINARY-LONG VALUE 9.
 01 WS-CHX                  BINARY-LONG VALUE 0.
 01 WS-CHZ                  BINARY-LONG VALUE 0.
 01 WS-HEIGHT                FLOAT-LONG.
 01 WS-NEWROW               BINARY-LONG.
 01 WS-HALF-C               FLOAT-LONG.
 01 WS-HALF-S               FLOAT-LONG.
 PROCEDURE DIVISION.
*>   Forward from tick 3, sprint from tick 10, a jump at tick 20, sprint released at tick 30, a strafe from tick 32 to 38,
*>   sneaking from tick 40 to 48, forward released at tick 52; 60 ticks.
     MOVE 10 TO WS-KEY-COUNT
     MOVE 3 TO WS-K-TICK(1)
     MOVE CC-KEY-W TO WS-K-KEY(1)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(1)
     MOVE 10 TO WS-K-TICK(2)
     MOVE CC-KEY-LEFT-CONTROL TO WS-K-KEY(2)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(2)
     MOVE 20 TO WS-K-TICK(3)
     MOVE CC-KEY-SPACE TO WS-K-KEY(3)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(3)
     MOVE 22 TO WS-K-TICK(4)
     MOVE CC-KEY-SPACE TO WS-K-KEY(4)
     MOVE CC-EV-KEY-UP TO WS-K-KIND(4)
     MOVE 30 TO WS-K-TICK(5)
     MOVE CC-KEY-LEFT-CONTROL TO WS-K-KEY(5)
     MOVE CC-EV-KEY-UP TO WS-K-KIND(5)
     MOVE 32 TO WS-K-TICK(6)
     MOVE CC-KEY-D TO WS-K-KEY(6)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(6)
     MOVE 38 TO WS-K-TICK(7)
     MOVE CC-KEY-D TO WS-K-KEY(7)
     MOVE CC-EV-KEY-UP TO WS-K-KIND(7)
     MOVE 40 TO WS-K-TICK(8)
     MOVE CC-KEY-LEFT-SHIFT TO WS-K-KEY(8)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(8)
     MOVE 48 TO WS-K-TICK(9)
     MOVE CC-KEY-LEFT-SHIFT TO WS-K-KEY(9)
     MOVE CC-EV-KEY-UP TO WS-K-KIND(9)
     MOVE 52 TO WS-K-TICK(10)
     MOVE CC-KEY-W TO WS-K-KEY(10)
     MOVE CC-EV-KEY-UP TO WS-K-KIND(10)

*>   The cobolcraft set over the floor of TEST-PLAY.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-COBOLCRAFT TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 0 TO ST-READY SB-READY BSH-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     CALL "TEST-COURSE-AT" USING CLIENT-STATE WS-PX WS-PY WS-PZ
     CALL "TEST-KEYS-RUN" USING CLIENT-STATE WS-KEYS WS-TICKS WS-TRACK
     MOVE WS-TRACK TO WS-FIRST
     CALL "PHYS-STAND-BOX" USING WS-HALF-C WS-HEIGHT
     MOVE "N" TO TL-MODE
     MOVE "acceptance US1-12: Given the cobolcraft set, When the key sequence is played, Then 60 ticks are tracked" TO TL-CASE
     MOVE 60 TO TL-EXPECTED-N
     MOVE WS-FIRST-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-12: Given the cobolcraft set, Then the Player has moved more than 8 blocks forward" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-F-Z(60) - WS-PZ > 8
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The standard set over stone at the same height.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 0 TO ST-READY SB-READY BSH-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CHX WS-CHZ WS-NEWROW
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-COURSE-STRIP" USING CLIENT-STATE WS-KEY WS-PROPS WS-X1 WS-X2 WS-Z1 WS-Z2 WS-Y
     CALL "TEST-COURSE-AT" USING CLIENT-STATE WS-PX WS-PY WS-PZ
     CALL "TEST-KEYS-RUN" USING CLIENT-STATE WS-KEYS WS-TICKS WS-TRACK
     CALL "PHYS-STAND-BOX" USING WS-HALF-S WS-HEIGHT
*>   The body of each set is the row of PLAYER-POSE-BOX of the open set (contracts/block-movement.md section 3;
*>   standin-content section 3: the cobolcraft operator uses the standard player box in gameplay).
     MOVE "acceptance US1-12: Given the two sets, Then each run had the body of its set (half widths 0.3 and 0.3)" TO TL-CASE
     MOVE 300300 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-HALF-C * 1000000 + WS-HALF-S * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-DIFFER WS-FIRST-TICK
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60
         IF FUNCTION ABS(WS-T-X(WS-I) - WS-F-X(WS-I)) > 0.000000001 OR FUNCTION ABS(WS-T-Y(WS-I) - WS-F-Y(WS-I)) > 0.000000001
                 OR FUNCTION ABS(WS-T-Z(WS-I) - WS-F-Z(WS-I)) > 0.000000001
             ADD 1 TO WS-DIFFER
             IF WS-FIRST-TICK = 0
                 MOVE WS-I TO WS-FIRST-TICK
             END-IF
         END-IF
     END-PERFORM
     MOVE "acceptance US1-12: Given the same key sequence under the standard set, Then no tick's position differs (observed: the first tick that differs)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FIRST-TICK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-12: Then the end position is the same: x" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-F-X(60) * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-T-X(60) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-12: Then the end position is the same: y" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-F-Y(60) * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-T-Y(60) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-12: Then the end position is the same: z" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-F-Z(60) * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-T-Z(60) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-F3US1-WORLD-TYPES.
 COPY CLTEST.
 COPY TESTSTATE.
 COPY CLMOVE.
