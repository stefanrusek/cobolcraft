*> Acceptance test, scenario US1-20, server (specs/003-vanilla-movement tasks T286; docs/protocol/29b part 2 sections 9.3 and
*> 9.5; 59 section 13.6 with its worked examples and "Lift by the player's own landing"; 05b 0x49): the lift entry BLOCK-LIFT
*> chooses its candidates by box overlap with the added shape, spectators excepted, computes the lift from the server's box
*> and sends a Player Position with the change (0, lift, 0), zero velocity and rotation and all nine relative flags, also when
*> the lift is 0, before the block is written; the server record follows 13.6. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-LIFT-SERVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY CBLOCKS.
 COPY CITEMS.
 01 WS-SKIP                BINARY-LONG.
 01 WS-WORLD-FOLDER        PIC X(64) VALUE "build/f3-lift-acc-world".
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-K                   PIC X(48).
 01 WS-PR                  PIC X(160).
 01 WS-ST                  BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-CASE                PIC X(240).
 01 WS-ITEM                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-CLOUD               BINARY-LONG.
 01 WS-BARE                PIC X(48).
 01 WS-CODE                BINARY-LONG.
 01 WS-FACE-N              BINARY-LONG.
 01 WS-FLAG-N              BINARY-LONG.
 01 WS-TYPE-N              BINARY-LONG.
 01 WS-IX                  FLOAT-LONG.
 01 WS-IY                  FLOAT-LONG.
 01 WS-IZ                  FLOAT-LONG.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-ZERO2               FLOAT-LONG VALUE 0.
 01 WS-ZERO3               FLOAT-LONG VALUE 0.
 01 WS-IROW                BINARY-LONG.
 01 WS-PUSH-ROW             BINARY-LONG.
 01 WS-DELAY               BINARY-LONG VALUE 32767.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-PX                  FLOAT-LONG.
 01 WS-OBS-N               BINARY-DOUBLE SIGNED.
 01 WS-EXP-N               BINARY-DOUBLE SIGNED.
 01 WS-KIND                BINARY-LONG.
 01 WS-PLACED              BINARY-LONG.
 01 WS-BE                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-E                   PIC -(9)9.
 01 WS-WHAT                PIC X(48).
 01 WS-EXP                 PIC X(160).
 COPY PLMOTION.
 01 WS-P-NOW               FLOAT-LONG.
 01 WS-MOVE-ID             BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-MFLAGS              BINARY-LONG VALUE 1.
 01 WS-TP                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG VALUE 0.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-BCOUNT              BINARY-LONG.
 01 WS-HEADS.
    05 WS-HEAD             BINARY-LONG OCCURS 320 TIMES.
 01 WS-DATA                PIC X(65536).
 01 WS-OFFSET              BINARY-LONG.
 01 WS-HITS                BINARY-LONG.
 01 WS-POWERED             BINARY-LONG.
 01 WS-OBSERVER            BINARY-LONG.
 01 WS-OBSERVER-ON         BINARY-LONG.
 01 WS-SEEN-ON             BINARY-LONG.
 COPY PROTO.
 01 WS-PCAP                BINARY-LONG VALUE 4096.
 01 WS-73                  BINARY-LONG VALUE 73.
 01 WS-GOT                 BINARY-LONG.
 01 WS-GID                 BINARY-LONG.
 01 WS-GX                  FLOAT-LONG.
 01 WS-GY                  FLOAT-LONG.
 01 WS-GZ                  FLOAT-LONG.
 01 WS-GVX                 FLOAT-LONG.
 01 WS-GVY                 FLOAT-LONG.
 01 WS-GVZ                 FLOAT-LONG.
 01 WS-GYAW                FLOAT-SHORT.
 01 WS-GPITCH              FLOAT-SHORT.
 01 WS-GFLAGS              BINARY-LONG.
 01 WS-TEXT                PIC X(4096).
 01 WS-POS-73              BINARY-LONG.
 01 WS-POS-OTHER           BINARY-LONG.
 01 WS-FARM                BINARY-LONG.
 01 WS-DIRT                BINARY-LONG.
 01 WS-FRAME               BINARY-LONG.
 01 WS-EYE-ITEM            BINARY-LONG.
 01 WS-FACE                BINARY-LONG VALUE 1.
 01 WS-SEQ                 BINARY-LONG VALUE 1.
 01 WS-COW-KEY             PIC X(112) VALUE "minecraft:cow".
 01 WS-COW-TYPE            BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-COW                 BINARY-LONG.
 01 WS-MX                  FLOAT-LONG.
 01 WS-MY                  FLOAT-LONG.
 01 WS-MZ                  FLOAT-LONG.
 01 WS-MYAW                FLOAT-SHORT VALUE 0.
 COPY BESTATE.
 COPY CTMOVING.
 COPY WORLDTPL.
 PROCEDURE DIVISION.
*>   A test of the world creation itself (or on a stand-in for it): it always generates its world, never a template (WORLDTPL.cpy).
     MOVE 1 TO WT-FRESH
     MOVE "T" TO TL-MODE
     CALL "PT-OPEN-IN" USING WS-SKIP WS-WORLD-FOLDER
     IF WS-SKIP = 1
         MOVE "N" TO TL-MODE
         MOVE "acceptance US1-20 server: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE DIM-STANDARD-OVERWORLD TO WS-DIM
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 0 TO PL-MODE(WS-ROW)
     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 14
         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
             MOVE 100 TO WS-Y
             MOVE "stone" TO WS-K
             PERFORM PUT-DEF
             PERFORM VARYING WS-Y FROM 101 BY 1 UNTIL WS-Y > 108
                 MOVE "air" TO WS-K
                 PERFORM PUT-DEF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 8.5 TO WS-PX
     MOVE WS-PX TO PL-X(WS-ROW)
     MOVE 101.0 TO PL-Y(WS-ROW)
     MOVE 5.5 TO PL-Z(WS-ROW)
     MOVE 10 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "stone" TO WS-K PERFORM FIND-ITEM MOVE WS-ITEM TO WS-STONE
     MOVE 0 TO WS-CLOUD
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > ET-COUNT
         CALL "KEY-BARE" USING ET-KEY(WS-I) WS-BARE
         IF WS-BARE = "area_effect_cloud"
             COMPUTE WS-CLOUD = WS-I - 1
         END-IF
     END-PERFORM

     CALL "PB-INIT" USING PB-BUFFER WS-PCAP
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE
     MOVE "farmland" TO WS-K
     MOVE "moisture=0" TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-FARM
     MOVE "dirt" TO WS-K
     PERFORM MAKE-DEF
     MOVE WS-ST TO WS-DIRT

*>   A. The worked example "farmland turns to dirt under a standing player": farmland at (5, 101, 5), the player on it; the
*>   known movement (0.2, 0, 0.1) of the packet that brought it there, the server velocity (9, 9, 9), a fall distance of 1.5.
     MOVE 5 TO WS-X MOVE 101 TO WS-Y MOVE 5 TO WS-Z
     MOVE WS-FARM TO WS-ST PERFORM PUT-ST
     MOVE 5.3 TO PL-X(WS-ROW)
     MOVE 101.9375 TO PL-Y(WS-ROW)
     MOVE 5.4 TO PL-Z(WS-ROW)
     MOVE 5.5 TO WS-FX
     MOVE 101.9375 TO WS-FY
     MOVE 5.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "acceptance US1-20 server: setup: the packet onto the farmland is accepted and is the known movement (x 0.2)" TO WS-CASE
     MOVE 2000000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PA-KNOWN-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 9 TO PM-VX(WS-ROW) PM-VY(WS-ROW) PM-VZ(WS-ROW)
     MOVE 1.5 TO PM-FALL-DISTANCE(WS-ROW)
     MOVE 1 TO PM-REC-COUNT(WS-ROW)
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-TP
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "BLOCK-LIFT" USING WS-DIM WS-X WS-Y WS-Z WS-FARM WS-DIRT
     MOVE "acceptance US1-20 server: given a player standing on farmland that turns to dirt then it is lifted 0.0625 (y 102.0)" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then x and z are unchanged (x 5.5)" TO WS-CASE
     MOVE 55000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then the server velocity is replaced by the known movement (x 0.2)" TO WS-CASE
     MOVE 2000000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then the server velocity y is the known movement's (0)" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then the server velocity z is the known movement's (0.1)" TO WS-CASE
     MOVE 1000000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then the fall distance is kept (1.5)" TO WS-CASE
     MOVE 15000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-FALL-DISTANCE(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then this tick's movement records are cleared" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     MOVE PM-REC-COUNT(WS-ROW) TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then a new teleport id is awaited" TO WS-CASE
     COMPUTE WS-EXP-N = (WS-TP + 1) * 10
     COMPUTE WS-OBS-N = CN-TELEPORT-ID(WS-ALICE) * 10 + CN-TELEPORT-ACKED(WS-ALICE)
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then the awaited position is the lifted one (y 102.0)" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PA-AWAIT-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     PERFORM READ-POSITION
     MOVE "acceptance US1-20 server: given the lift then Player Position carries the change (0, 0.0625, 0)" TO WS-CASE
     MOVE 625 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = (FUNCTION ABS(WS-GX) + FUNCTION ABS(WS-GZ)) * 100000000 + WS-GY * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then Player Position carries zero velocity and rotation" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = (FUNCTION ABS(WS-GVX) + FUNCTION ABS(WS-GVY) + FUNCTION ABS(WS-GVZ) + FUNCTION ABS(WS-GYAW) + FUNCTION ABS(WS-GPITCH)) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift then Player Position has all nine relative flags (0x1FF)" TO WS-CASE
     MOVE 511 TO WS-EXP-N
     MOVE WS-GFLAGS TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given the lift entry then it does not write the block (the caller does)" TO WS-CASE
     MOVE WS-FARM TO WS-EXP-N
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST
     MOVE WS-ST TO WS-OBS-N
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   B. The candidates of 29b part 2 section 9.5.1 (the same farmland): a box that overlaps without standing on the block is
*>   lifted onto the new top; feet more than 1 block below the top get a lift of 0 and the packet still; a box that only
*>   touches, one whose feet are at the top, one outside and a spectator are no candidates.
     MOVE 6.2 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     MOVE 5.5 TO PL-Z(WS-ROW)
     PERFORM LIFT-ONCE
     MOVE "acceptance US1-20 server: given a player beside the block whose box overlaps the added shape then it is lifted onto the new top (lift 1.0)" TO WS-CASE
     MOVE 11020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-FOUND * 10000000 + PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 6.2 TO PL-X(WS-ROW)
     MOVE 100.9 TO PL-Y(WS-ROW)
     PERFORM LIFT-ONCE
     MOVE "acceptance US1-20 server: given feet more than 1 block below the new top then the lift is 0 and the packet is still sent" TO WS-CASE
     MOVE 11009000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-FOUND * 10000000 + PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given a lift of 0 then Player Position carries the change (0, 0, 0) with the flags 0x1FF" TO WS-CASE
     MOVE 511 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-GFLAGS + WS-GY * 10000000
     PERFORM ASSERT-N
     MOVE 6.3 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     PERFORM LIFT-ONCE
     MOVE "acceptance US1-20 server: given a box that only touches the added shape then nothing is sent" TO WS-CASE
     MOVE 1010000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-FOUND * 10000000 + PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 5.5 TO PL-X(WS-ROW)
     MOVE 102 TO PL-Y(WS-ROW)
     PERFORM LIFT-ONCE
     MOVE "acceptance US1-20 server: given feet at the new top then the player is no candidate" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-FOUND * 10000000 + PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 8.5 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     PERFORM LIFT-ONCE
     MOVE "acceptance US1-20 server: given a player outside the cell then nothing is sent" TO WS-CASE
     MOVE 1010000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-FOUND * 10000000 + PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 5.5 TO PL-X(WS-ROW)
     MOVE 101.9375 TO PL-Y(WS-ROW)
     MOVE 3 TO PL-MODE(WS-ROW)
     PERFORM LIFT-ONCE
     MOVE "acceptance US1-20 server: given a spectator on the block then it is not lifted" TO WS-CASE
     MOVE 1019375 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = WS-FOUND * 10000000 + PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 0 TO PL-MODE(WS-ROW)

*>   C. A mob on the farmland is lifted as today (FARM-PUSH-UP: onto the dirt).
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-COW-KEY WS-COW-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE 5.5 TO WS-MX WS-MZ
     MOVE 101.9375 TO WS-MY
     CALL "MOB-SPAWN" USING WS-DIM WS-COW-TYPE WS-MX WS-MY WS-MZ WS-MYAW WS-COW
     MOVE 8.5 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     CALL "FARM-PUSH-UP" USING WS-DIM WS-X WS-Y WS-Z
     MOVE "acceptance US1-20 server: given a mob on the farmland then it is lifted onto the dirt as today (y 102.0)" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = EN-Y(WS-COW) * 10000
     PERFORM ASSERT-N
     MOVE 0 TO EN-USED(WS-COW)

*>   D. Trampling by the player's own landing (59 13.6): three packets fall onto the farmland (a fall of 4: the trample is
*>   certain, 29b part 2 section 9.3); the lift comes before the landing's fall damage, its velocity is the known movement of
*>   the previous packet, and the landing packet's displacement (without the lift) is the known movement afterwards.
     MOVE 5.5 TO PL-X(WS-ROW) PL-Z(WS-ROW)
     MOVE 105.9375 TO PL-Y(WS-ROW)
     MOVE 0 TO PM-FALL-DISTANCE(WS-ROW) PL-ON-GROUND(WS-ROW) PM-ON-GROUND(WS-ROW)
     MOVE 20 TO PL-HEALTH(WS-ROW)
     MOVE 0 TO PL-HURT-COOLDOWN(WS-ROW)
     MOVE 0 TO WS-MFLAGS
     MOVE 5.5 TO WS-FX WS-FZ
     MOVE 104.4375 TO WS-FY
     PERFORM SEND-MOVE
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-TP
     MOVE 101.9375 TO WS-FY
     MOVE 1 TO WS-MFLAGS
     PERFORM SEND-MOVE
     MOVE "acceptance US1-20 server: given a landing that tramples the farmland then the cell is dirt" TO WS-CASE
     MOVE WS-DIRT TO WS-EXP-N
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST
     MOVE WS-ST TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given that landing then the player is lifted to the dirt's top (y 102.0)" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given that landing then the lift's velocity is the previous packet's known movement (y -1.5)" TO WS-CASE
     MOVE -15000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VY(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given that landing then the known movement is the landing packet's displacement without the lift (y -2.5)" TO WS-CASE
     MOVE -25000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PA-KNOWN-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-20 server: given that landing then the fall of 4 hurts 1 point (health 19)" TO WS-CASE
     MOVE 19 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 0 TO WS-POS-73 WS-POS-OTHER
     INSPECT WS-TEXT TALLYING WS-POS-73 FOR CHARACTERS BEFORE INITIAL "73"
     INSPECT WS-TEXT TALLYING WS-POS-OTHER FOR CHARACTERS BEFORE INITIAL "25"
     MOVE "acceptance US1-20 server: given that landing then Player Position is sent before the landing's Damage Event" TO WS-CASE
     MOVE 1 TO WS-EXP-N
     MOVE 0 TO WS-OBS-N
     IF WS-POS-73 < WS-POS-OTHER AND WS-POS-OTHER < 4096
         MOVE 1 TO WS-OBS-N
     END-IF
     PERFORM ASSERT-N
     MOVE 0 TO WS-POS-OTHER
     INSPECT WS-TEXT TALLYING WS-POS-OTHER FOR CHARACTERS BEFORE INITIAL " 8 "
     MOVE "acceptance US1-20 server: given that landing then Player Position is sent before the block's update" TO WS-CASE
     MOVE 1 TO WS-EXP-N
     MOVE 0 TO WS-OBS-N
     IF WS-POS-73 < WS-POS-OTHER AND WS-POS-OTHER < 4096
         MOVE 1 TO WS-OBS-N
     END-IF
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   E. An eye of ender into the frame underfoot (29b part 2 section 9.5.3 row 4): the added shape is x and z 4 to 12, y 13
*>   to 16 pixels; a player standing on the frame (its top 13 pixels) is lifted 0.1875, before the block is written.
     MOVE 10 TO WS-X MOVE 101 TO WS-Y MOVE 10 TO WS-Z
     MOVE "end_portal_frame" TO WS-K
     MOVE "eye=false,facing=north" TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-FRAME
     MOVE WS-FRAME TO WS-ST PERFORM PUT-ST
     MOVE 10.5 TO PL-X(WS-ROW) PL-Z(WS-ROW)
     MOVE 101.8125 TO PL-Y(WS-ROW)
     MOVE 90 TO PL-PITCH(WS-ROW)
     MOVE "ender_eye" TO WS-K PERFORM FIND-ITEM MOVE WS-ITEM TO WS-EYE-ITEM
     MOVE 0 TO PL-HELD(WS-ROW)
     MOVE WS-EYE-ITEM TO PL-SLOT-ITEM(WS-ROW, 1)
     MOVE 1 TO PL-SLOT-COUNT(WS-ROW, 1)
     MOVE 0 TO PL-SLOT-VAR(WS-ROW, 1)
     MOVE 2 TO WS-TICKS PERFORM RUN-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "TEST-USE-ON" USING WS-ALICE WS-X WS-Y WS-Z WS-FACE WS-SEQ
     MOVE "acceptance US1-20 server: given an eye of ender put into the frame underfoot then the player is lifted 0.1875 (y 102.0)" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 0 TO WS-POS-73 WS-POS-OTHER
     INSPECT WS-TEXT TALLYING WS-POS-73 FOR CHARACTERS BEFORE INITIAL "73"
     INSPECT WS-TEXT TALLYING WS-POS-OTHER FOR CHARACTERS BEFORE INITIAL " 8 "
     MOVE "acceptance US1-20 server: given that eye of ender then Player Position is sent before the frame's block update" TO WS-CASE
     MOVE 1 TO WS-EXP-N
     MOVE 0 TO WS-OBS-N
     IF WS-POS-73 < WS-POS-OTHER AND WS-POS-OTHER < 4096
         MOVE 1 TO WS-OBS-N
     END-IF
     PERFORM ASSERT-N
     STOP RUN.

*> The lift entry for the farmland of case A with the player where the caller put it: WS-FOUND 1 when a Player Position was
*> sent (decoded into WS-GX to WS-GFLAGS); the teleport is then answered.
 LIFT-ONCE.
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "BLOCK-LIFT" USING WS-DIM WS-X WS-Y WS-Z WS-FARM WS-DIRT
     PERFORM READ-POSITION
     IF WS-FOUND = 1
         CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE
     END-IF.

 READ-POSITION.
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-73 PB-BUFFER WS-FOUND
     MOVE 0 TO WS-GID WS-GX WS-GY WS-GZ WS-GVX WS-GVY WS-GVZ WS-GYAW WS-GPITCH
     MOVE -1 TO WS-GFLAGS
     IF WS-FOUND = 1
         MOVE 0 TO PB-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GID
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GZ
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GVX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GVY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GVZ
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-GYAW
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-GPITCH
         CALL "PB-GET-INT" USING PB-BUFFER WS-GFLAGS
     END-IF.

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE-ID WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-MFLAGS.

 RUN-12.
     MOVE 12 TO WS-TICKS
     PERFORM RUN-TICKS.

 SPAWN-ITEM.
*>   a stone item (pickup delay 32767) at (WS-IX, WS-IY, WS-IZ) with no motion; its row in WS-IROW
     CALL "GI-SPAWN" USING WS-DIM WS-IX WS-IY WS-IZ WS-ZERO WS-ZERO2 WS-ZERO3 WS-STONE WS-ONE WS-DELAY WS-IROW.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-EXP-N TO TL-EXPECTED-N
     MOVE WS-OBS-N TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 MAKE-DEF.
     MOVE SPACES TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-ST.

 PUT-DEF.
     PERFORM MAKE-DEF
     PERFORM PUT-ST.

 PUT-ST.
     CALL "LEVEL-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST WS-FLAGS WS-BUDGET WS-RESULT.

 RUN-TICKS.
     CALL "TEST-TICKS" USING WS-TICKS.

 FIND-ITEM.
     MOVE 0 TO WS-ITEM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > IT-COUNT
         IF IT-KEY(WS-I) = WS-K
             COMPUTE WS-ITEM = WS-I - 1
         END-IF
     END-PERFORM.

 END PROGRAM ACC-F3US1-LIFT-SERVER.

 COPY NOSPAWN.
 COPY CORETEST.
 COPY PORTALTEST.

 COPY COREMOVE.
