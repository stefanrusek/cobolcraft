*> Implementation test of the interpolation handlers of the replica (CC-0098; docs/protocol/44-residual-mob-questions-8 section 15; client/src/entities-lerp.cob and
*> the movement packets of entities-replica.cob): which type has which handler (15.1, 15.1.1), the stepped handler with the worked examples of 15.5, the linear
*> handler with those of 15.4, the head turn of 15.6.1, Move Entity Rot, Teleport Entity within and beyond 64 blocks (15.2), a type without a handler, the
*> vehicle the local player rides, a packet for an unknown id, and the 8 steps the queue holds. A tick here is ENTITIES-LERP-TICK.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTITIES-LERP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-KEYS.
    05 FILLER PIC X(16) VALUE "zombie".
    05 FILLER PIC X(16) VALUE "player".
    05 FILLER PIC X(16) VALUE "allay".
    05 FILLER PIC X(16) VALUE "mannequin".
    05 FILLER PIC X(16) VALUE "shulker".
    05 FILLER PIC X(16) VALUE "villager".
    05 FILLER PIC X(16) VALUE "iron_golem".
    05 FILLER PIC X(16) VALUE "snow_golem".
    05 FILLER PIC X(16) VALUE "copper_golem".
    05 FILLER PIC X(16) VALUE "armor_stand".
    05 FILLER PIC X(16) VALUE "oak_boat".
    05 FILLER PIC X(16) VALUE "bamboo_raft".
    05 FILLER PIC X(16) VALUE "minecart".
    05 FILLER PIC X(16) VALUE "experience_orb".
    05 FILLER PIC X(16) VALUE "fishing_bobber".
    05 FILLER PIC X(16) VALUE "item".
    05 FILLER PIC X(16) VALUE "arrow".
 01 FILLER REDEFINES WS-KEYS.
    05 WS-KEY-OF           PIC X(16) OCCURS 17 TIMES.
 01 WS-KEY                 PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG VALUE 64.
 01 WS-Z                   FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PACKET              BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-PTR                 BINARY-LONG.
 01 WS-WHAT                PIC X.
 01 WS-D1                  PIC 9.
 01 WS-D2                  PIC 9.
 01 WS-E                   PIC -(4)9.9(4).
 01 WS-E2                  PIC -(4)9.9(2).
 01 MOVE-PATH.
    05 MP-STEPS            BINARY-LONG.
    05 MP-E OCCURS 9 TIMES.
       10 MP-DX            BINARY-LONG.
       10 MP-DY            BINARY-LONG.
       10 MP-DZ            BINARY-LONG.
       10 MP-T             BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE -1 TO PL-VEHICLE
     MOVE "T" TO TL-MODE

*>   15.1 and 15.1.1: rows 1 to 17.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 17
         MOVE WS-I TO WS-ID
         MOVE WS-KEY-OF(WS-I) TO WS-KEY
         MOVE 0 TO WS-X WS-Z
         CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
         MOVE EN-IP-KIND(WS-I) TO WS-D1
         MOVE EN-IP-S(WS-I) TO WS-D2
         STRING WS-D1 WS-D2 " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-PERFORM
     MOVE "lerp kind and steps of zombie player allay mannequin shulker villager iron/snow/copper golem armor_stand oak_boat bamboo_raft minecart experience_orb fishing_bobber item arrow" TO TL-CASE
     MOVE "23 22 22 22 03 23 23 23 23 23 13 13 13 13 13 03 03" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.5 example 1 (with 0.375 for 0.3, a multiple of 1/4096): one linear packet with yaw 90, the zombie of row 1.
     MOVE 1 TO WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 1536 TO MP-DX(1)
     MOVE 90 TO WS-YAW
     MOVE 55 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp stepped: the packet itself moves nothing (x/yaw)" TO TL-CASE
     MOVE "0.0000/0.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE "R" TO WS-WHAT
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "lerp stepped: one linear packet to x 0.375 yaw 90 plays three equal thirds (x/yaw after ticks 1 to 4)" TO TL-CASE
     MOVE "0.1250/30.00 0.2500/60.00 0.3750/90.00 0.3750/90.00" TO TL-EXPECTED
     MOVE 4 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.5 example 3: x 3, then x 6 at the start of tick 2 (a fresh zombie, id 21, at the origin).
     MOVE 21 TO WS-ID
     MOVE "zombie" TO WS-KEY
     MOVE 0 TO WS-X WS-Z
     CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 12288 TO MP-DX(1)
     MOVE 54 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE "X" TO WS-WHAT
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     PERFORM ADD-STATE
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     PERFORM 5 TIMES
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
         PERFORM ADD-STATE
     END-PERFORM
     MOVE "lerp stepped: a second packet while the first plays is queued and the playback runs ahead (x after ticks 1 to 6)" TO TL-CASE
     MOVE "1.0000 2.0000 3.2222 4.4568 5.6132 6.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A Move Entity Pos has no rotation: the yaw of the zombie stays where it is.
     MOVE "lerp stepped: Move Entity Pos leaves the rotation (yaw of that zombie)" TO TL-CASE
     MOVE "0.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     COMPUTE WS-E2 ROUNDED = EN-YAW(WS-ROW)
     MOVE FUNCTION TRIM(WS-E2) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.5 example 2: a stepped path A ((1, 64, 0), 1 tick), B ((1, 64, 2), 2 ticks) with yaw 90, a fresh zombie (id 22).
     MOVE 22 TO WS-ID
     CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 2 TO MP-STEPS
     MOVE 4096 TO MP-DX(1)
     MOVE 1 TO MP-T(1)
     MOVE 8192 TO MP-DZ(2)
     MOVE 2 TO MP-T(2)
     MOVE 55 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp stepped: a stepped path plays its entries by their tick offsets, the turn spread by them (x/z/yaw after ticks 1 to 3)" TO TL-CASE
     MOVE "1.0000/0.0000/30.00 1.0000/1.0000/60.00 1.0000/2.0000/90.00" TO TL-EXPECTED
     MOVE "Z" TO WS-WHAT
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The same path back without a rotation (Move Entity Pos, stepped): the rotation of the base stays in every entry.
     INITIALIZE MOVE-PATH
     MOVE 2 TO MP-STEPS
     MOVE -4096 TO MP-DX(1)
     MOVE 1 TO MP-T(1)
     MOVE -8192 TO MP-DZ(2)
     MOVE 2 TO MP-T(2)
     MOVE 54 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp stepped: a stepped path without a rotation keeps the yaw (x/z/yaw after ticks 1 to 3)" TO TL-CASE
     MOVE "0.0000/2.0000/90.00 0.0000/1.0000/90.00 0.0000/0.0000/90.00" TO TL-EXPECTED
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Move Entity Rot (15.2): the zombie of id 22 turns from 90 to 135 over 3 ticks where it stands; a request equal to the active target starts nothing.
     MOVE 135 TO WS-YAW
     CALL "LRP-ROT" USING CLIENT-STATE WS-ID WS-YAW
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     CALL "LRP-ROT" USING CLIENT-STATE WS-ID WS-YAW
     MOVE "lerp stepped: the same rotation again while it plays queues nothing (queued steps)" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE EN-IP-QN(WS-ROW) TO WS-D1
     MOVE WS-D1 TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "lerp stepped: Move Entity Rot turns over 3 ticks where the entity stands (x/z/yaw after ticks 2 and 3; on ground 1)" TO TL-CASE
     MOVE "0.0000/0.0000/120.00 0.0000/0.0000/135.00 1" TO TL-EXPECTED
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE EN-ON-GROUND(WS-ROW) TO WS-D1
     STRING " " WS-D1 DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.6.1 the head: 0 to 90 in thirds; then to 67.5 from 90 after one tick restarts with 3 steps; the short way round from 0 to 337.5.
     MOVE 23 TO WS-ID
     CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
     MOVE 90 TO WS-YAW
     CALL "LRP-HEAD" USING CLIENT-STATE WS-ID WS-YAW
     MOVE "lerp head: Rotate Head 90 turns a living entity's head in three thirds (head yaw after ticks 1 to 4)" TO TL-CASE
     MOVE "30.00 60.00 90.00 90.00" TO TL-EXPECTED
     MOVE "H" TO WS-WHAT
     MOVE 4 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 24 TO WS-ID
     CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
     MOVE 337.5 TO WS-YAW
     CALL "LRP-HEAD" USING CLIENT-STATE WS-ID WS-YAW
     MOVE "lerp head: from 0 to 337.5 the head goes the short way (head yaw after ticks 1 to 3)" TO TL-CASE
     MOVE "-7.50 -15.00 -22.50" TO TL-EXPECTED
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 16 TO WS-ID WS-ROW
     MOVE 90 TO WS-YAW
     CALL "LRP-HEAD" USING CLIENT-STATE WS-ID WS-YAW
     MOVE "lerp head: Rotate Head of a type without a handler (an item) applies at once (head yaw, steps left)" TO TL-CASE
     MOVE "90.00 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM ADD-STATE
     MOVE EN-IP-HEAD-N(WS-ROW) TO WS-D1
     STRING " " WS-D1 DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.4 the linear handler: the boat of row 11 to x 3 with yaw 90, then (a second boat) x 3 and x 6 arriving after tick 1.
     MOVE 11 TO WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 12288 TO MP-DX(1)
     MOVE 90 TO WS-YAW
     MOVE 55 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp linear: a boat covers a third, half of the rest, all of it (x/yaw after ticks 1 to 4)" TO TL-CASE
     MOVE "1.0000/30.00 2.0000/60.00 3.0000/90.00 3.0000/90.00" TO TL-EXPECTED
     MOVE "R" TO WS-WHAT
     MOVE 4 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 12 TO WS-ID WS-ROW
     MOVE 54 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE "X" TO WS-WHAT
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     PERFORM ADD-STATE
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     PERFORM 3 TIMES
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
         PERFORM ADD-STATE
     END-PERFORM
     MOVE "lerp linear: a new request restarts the three steps from where the raft is (x after ticks 1 to 4)" TO TL-CASE
     MOVE "1.0000 2.6667 4.3333 6.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A player (2 steps) half a block.
     MOVE 2 TO WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 2048 TO MP-DX(1)
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp stepped: a player's packet plays in 2 ticks (x after ticks 1 to 3)" TO TL-CASE
     MOVE "0.2500 0.5000 0.5000" TO TL-EXPECTED
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   No handler: an item's packet applies at once, as does a shulker's.
     MOVE 16 TO WS-ID WS-ROW
     MOVE 45 TO WS-YAW
     MOVE 55 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp none: Move Entity Pos Rot of an item applies at once (x/yaw)" TO TL-CASE
     MOVE "0.5000/45.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE "R" TO WS-WHAT
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-ID WS-ROW
     CALL "LRP-ROT" USING CLIENT-STATE WS-ID WS-YAW
     MOVE "lerp none: Move Entity Rot of a shulker applies at once (x/yaw)" TO TL-CASE
     MOVE "0.0000/45.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Teleport Entity (15.2): 9 blocks away a villager walks there in 3 ticks; 100 blocks away it is there at once and stays (no interpolation left).
     MOVE 6 TO WS-ID WS-ROW
     MOVE 9 TO WS-X
     MOVE 0 TO WS-Z
     MOVE 90 TO WS-YAW
     CALL "LRP-TELEPORT" USING CLIENT-STATE WS-ID WS-X WS-Y WS-Z WS-YAW
     MOVE "lerp teleport: within 64 blocks a living entity is interpolated there (x/yaw after ticks 1 to 3)" TO TL-CASE
     MOVE "3.0000/30.00 6.0000/60.00 9.0000/90.00" TO TL-EXPECTED
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 12 TO WS-X
     CALL "LRP-TELEPORT" USING CLIENT-STATE WS-ID WS-X WS-Y WS-Z WS-YAW
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     MOVE 112 TO WS-X
     MOVE 0 TO WS-YAW
     CALL "LRP-TELEPORT" USING CLIENT-STATE WS-ID WS-X WS-Y WS-Z WS-YAW
     MOVE "lerp teleport: beyond 64 blocks it is there at once and the interpolation under way is dropped (x/yaw at once and after 2 ticks; x one tick ago)" TO TL-CASE
     MOVE "112.0000/0.00 112.0000/0.00 112.0000/0.00 112.0000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM ADD-STATE
     PERFORM 2 TIMES
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
         PERFORM ADD-STATE
     END-PERFORM
     COMPUTE WS-E ROUNDED = EN-OX(WS-ROW)
     STRING " " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The next delta is relative to the teleport's position.
     INITIALIZE MOVE-PATH
     MOVE 4096 TO MP-DX(1)
     MOVE 54 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp teleport: the next Move Entity Pos is relative to the teleport's position (x after ticks 1 to 3)" TO TL-CASE
     MOVE "112.3333 112.6667 113.0000" TO TL-EXPECTED
     MOVE "X" TO WS-WHAT
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The vehicle the local player rides (the minecart of row 13): its packets apply at once, an interpolation under way is dropped.
     MOVE 13 TO WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 12288 TO MP-DX(1)
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     MOVE 13 TO PL-VEHICLE
     MOVE 4096 TO MP-DX(1)
     MOVE 90 TO WS-YAW
     MOVE 55 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp vehicle: Move Entity Pos Rot of the ridden minecart applies at once from the last packet's end (x/yaw at once and a tick later)" TO TL-CASE
     MOVE "4.0000/90.00 4.0000/90.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE "R" TO WS-WHAT
     PERFORM ADD-STATE
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 135 TO WS-YAW
     CALL "LRP-ROT" USING CLIENT-STATE WS-ID WS-YAW
     MOVE 20 TO WS-X
     CALL "LRP-TELEPORT" USING CLIENT-STATE WS-ID WS-X WS-Y WS-Z WS-YAW
     MOVE "lerp vehicle: Move Entity Rot and Teleport Entity of the ridden minecart apply at once (x/yaw)" TO TL-CASE
     MOVE "20.0000/135.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE -1 TO PL-VEHICLE

*>   An id that is not there: every movement packet is read and changes nothing.
     MOVE 999 TO WS-ID
     MOVE 1 TO WS-ROW
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     CALL "LRP-ROT" USING CLIENT-STATE WS-ID WS-YAW
     CALL "LRP-HEAD" USING CLIENT-STATE WS-ID WS-YAW
     CALL "LRP-TELEPORT" USING CLIENT-STATE WS-ID WS-X WS-Y WS-Z WS-YAW
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     MOVE "lerp unknown id: movement packets of an entity that is not there change no row (x/yaw of row 1)" TO TL-CASE
     MOVE "0.3750/90.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The queue: a stepped path of 9 one-tick steps of a block each (the ninth takes the eighth's place), then a linear packet 3 blocks on.
     MOVE 25 TO WS-ID
     MOVE 0 TO WS-X
     CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 9 TO MP-STEPS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
         MOVE 4096 TO MP-DX(WS-I)
         MOVE 1 TO MP-T(WS-I)
     END-PERFORM
     MOVE 54 TO WS-PACKET
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     INITIALIZE MOVE-PATH
     MOVE 12288 TO MP-DX(1)
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     MOVE "lerp queue: 8 steps are kept, a later one takes the last one's place with the ticks added (steps, x and ticks of the last, ticks left)" TO TL-CASE
     MOVE "8 12.0000 5 12.00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE EN-IP-QN(WS-ROW) TO WS-D1
     COMPUTE WS-E ROUNDED = EN-IP-QX(WS-ROW, 8)
     MOVE EN-IP-QOFF(WS-ROW, 8) TO WS-D2
     COMPUTE WS-E2 ROUNDED = EN-IP-LEFT(WS-ROW)
     STRING WS-D1 " " FUNCTION TRIM(WS-E) " " WS-D2 " " FUNCTION TRIM(WS-E2) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 12 TIMES
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE "lerp queue: the entity arrives at the end position and nothing is left queued (x, steps)" TO TL-CASE
     MOVE "12.0000 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     COMPUTE WS-E ROUNDED = EN-X(WS-ROW)
     MOVE EN-IP-QN(WS-ROW) TO WS-D1
     STRING FUNCTION TRIM(WS-E) " " WS-D1 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   An entity added again on its id while it is on its way stands at the new place.
     MOVE 1 TO WS-ID WS-ROW
     INITIALIZE MOVE-PATH
     MOVE 12288 TO MP-DX(1)
     CALL "LRP-MOVE" USING CLIENT-STATE WS-ID WS-PACKET MOVE-PATH WS-YAW
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     MOVE "zombie" TO WS-KEY
     MOVE 40 TO WS-X
     CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
     CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     MOVE "lerp add: Add Entity on the id of an entity on its way drops the interpolation (x a tick later)" TO TL-CASE
     MOVE "40.0000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE "X" TO WS-WHAT
     PERFORM ADD-STATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.1: the hostile mobs are living entities like the others: the stepped handler with 3 steps (ids 31 to 34).
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         COMPUTE WS-ID = 30 + WS-I
         EVALUATE WS-I
             WHEN 1 MOVE "skeleton" TO WS-KEY
             WHEN 2 MOVE "spider" TO WS-KEY
             WHEN 3 MOVE "creeper" TO WS-KEY
             WHEN OTHER MOVE "enderman" TO WS-KEY
         END-EVALUATE
         CALL "LRP-SPAWN" USING CLIENT-STATE WS-ID WS-KEY WS-X WS-Y WS-Z
         CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
         MOVE EN-IP-KIND(WS-ROW) TO WS-D1
         MOVE EN-IP-S(WS-ROW) TO WS-D2
         STRING WS-D1 WS-D2 " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-PERFORM
     MOVE "lerp kind and steps of skeleton spider creeper enderman" TO TL-CASE
     MOVE "23 23 23 23" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> WS-N ticks, the state of row WS-ROW after each into TL-OBSERVED (from its start).
 RUN-TICKS.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM WS-N TIMES
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
         PERFORM ADD-STATE
     END-PERFORM.

*> The state of row WS-ROW joins TL-OBSERVED: WS-WHAT "X" x, "R" x/yaw, "Z" x/z/yaw, "H" head yaw.
 ADD-STATE.
     IF WS-PTR > 1
         ADD 1 TO WS-PTR
     END-IF
     IF WS-WHAT NOT = "H"
         COMPUTE WS-E ROUNDED = EN-X(WS-ROW)
         STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-IF
     IF WS-WHAT = "Z"
         COMPUTE WS-E ROUNDED = EN-Z(WS-ROW)
         STRING "/" FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-IF
     IF WS-WHAT = "R" OR WS-WHAT = "Z"
         COMPUTE WS-E2 ROUNDED = EN-YAW(WS-ROW)
         STRING "/" FUNCTION TRIM(WS-E2) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-IF
     IF WS-WHAT = "H"
         COMPUTE WS-E2 ROUNDED = EN-HEAD-YAW(WS-ROW)
         STRING FUNCTION TRIM(WS-E2) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-IF.
 END PROGRAM TEST-ENTITIES-LERP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LRP-SPAWN.
*> USING CLIENT-STATE, entity id, type key (PIC X(112) as CONTENT-ENTITY-BY-KEY takes it), x y z: Add Entity at rest, every angle 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-ADD                 BINARY-LONG VALUE 1.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROW-AREA            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-UUID                PIC X(16) VALUE LOW-VALUES.
 01 WS-V0                  FLOAT-LONG VALUE 0.
 01 WS-V1                  FLOAT-LONG VALUE 0.
 01 WS-V2                  FLOAT-LONG VALUE 0.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-KEY                  PIC X(112).
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-KEY L-X L-Y L-Z.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "CONTENT-ENTITY-BY-KEY" USING L-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     CALL "PB-PUT-UUID" USING PB-BUFFER WS-UUID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TYPE
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Z
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-V0 WS-V1 WS-V2
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-ADD
     GOBACK.
 END PROGRAM LRP-SPAWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LRP-MOVE.
*> USING CLIENT-STATE, entity id, packet (54 Move Entity Pos, 55 Pos Rot), the path (MP-STEPS 0 = the linear form with the delta of entry 1, else that many
*> steps of delta and ticks), yaw (for 55; pitch 0): on ground.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-PROPS               BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-PACKET               BINARY-LONG.
 01 L-PATH.
    05 L-STEPS             BINARY-LONG.
    05 L-E OCCURS 9 TIMES.
       10 L-DX             BINARY-LONG.
       10 L-DY             BINARY-LONG.
       10 L-DZ             BINARY-LONG.
       10 L-T              BINARY-LONG.
 01 L-YAW                  FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-PACKET L-PATH L-YAW.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     COMPUTE WS-PROPS = L-STEPS * 2 + 1
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PROPS
     COMPUTE WS-N = FUNCTION MAX(L-STEPS, 1)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         IF L-STEPS > 0
             CALL "PB-PUT-VARINT" USING PB-BUFFER L-T(WS-I)
         END-IF
         CALL "PB-PUT-SHORT" USING PB-BUFFER L-DX(WS-I)
         CALL "PB-PUT-SHORT" USING PB-BUFFER L-DY(WS-I)
         CALL "PB-PUT-SHORT" USING PB-BUFFER L-DZ(WS-I)
     END-PERFORM
     IF L-PACKET = 55
         CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
         CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     END-IF
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER L-PACKET
     GOBACK.
 END PROGRAM LRP-MOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LRP-ROT.
*> USING CLIENT-STATE, entity id, yaw: Move Entity Rot, on ground, pitch 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-PACKET              BINARY-LONG VALUE 57.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-YAW                  FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-YAW.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET
     GOBACK.
 END PROGRAM LRP-ROT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LRP-HEAD.
*> USING CLIENT-STATE, entity id, yaw: Rotate Head.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-PACKET              BINARY-LONG VALUE 85.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-YAW                  FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-YAW.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET
     GOBACK.
 END PROGRAM LRP-HEAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LRP-TELEPORT.
*> USING CLIENT-STATE, entity id, x y z, yaw: Teleport Entity with no motion, pitch 0, no relative flags, on ground.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-PACKET              BINARY-LONG VALUE 128.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-DZERO               FLOAT-LONG VALUE 0.
 01 WS-FZERO               FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-X L-Y L-Z L-YAW.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Z
     PERFORM 3 TIMES
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-DZERO
     END-PERFORM
     CALL "PB-PUT-FLOAT" USING PB-BUFFER L-YAW
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-FZERO
     CALL "PB-PUT-INT" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ONE
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET
     GOBACK.
 END PROGRAM LRP-TELEPORT.
