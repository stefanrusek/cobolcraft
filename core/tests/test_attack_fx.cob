*> Implementation test of the attack visual effects the core sends (CC-0100, CC-0101; docs/protocol/17 section 4.2a, 42-particles-7 section 1.4,
*> 05a 0x02 and 0x30) through the real play path (Attack 0x01 in): the sweep_attack particle of a sweep attack, the Animate packets of the critical
*> hit (action 1) and the magic critical hit (action 2) with the target's entity id, to the attacker and to the players who see the attacker.
*> The setup is that of acc_us14_attack_wire: the standard tables, the enchantment rows of core/tests/fixtures/wire-registry (sharpness 3).
*> Alice (entity 1) stands at (20.5, 101, 20.5) facing east (yaw -90), Bobby (entity 2) 2 blocks east, both survival; Alice holds an iron_sword.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ATTACK-FX.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY CMENU.
 COPY COREAPI.
 COPY CONTENT.
 01 WS-NAME                PIC X(16).
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-BOB                 BINARY-LONG.
 01 WS-BOB-ID              BINARY-LONG VALUE 2.
 01 WS-SLOT                BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 31.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG VALUE 101.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-BX                  FLOAT-LONG VALUE 22.5.
 01 WS-YAW                 FLOAT-SHORT VALUE -90.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG VALUE 1.
 01 WS-FLOOR-DIM           BINARY-LONG VALUE 1.
 01 WS-FLOOR-X             BINARY-LONG.
 01 WS-FLOOR-Y             BINARY-LONG VALUE 100.
 01 WS-FLOOR-Z             BINARY-LONG VALUE 20.
 01 WS-FLOOR-STATE         BINARY-LONG VALUE 2.
 01 WS-TICKS               BINARY-LONG VALUE 12.
 01 WS-TEXT                PIC X(4096).
 01 WS-DIR                 PIC X(1100) VALUE "core/tests/fixtures/wire-registry".
 01 WS-STATUS              BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW                 PIC X(270).
 01 WS-SWORD               BINARY-LONG.
 01 WS-HANDLE              BINARY-LONG.
 01 WS-ENCH                BINARY-LONG VALUE 3.
 01 WS-LEVEL               BINARY-LONG VALUE 3.
 01 WS-ROWNO-A             BINARY-LONG.
 01 WS-ROWNO-B             BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-HOSTILE-MOBS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE "Alice" TO WS-NAME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE "Bobby" TO WS-NAME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-BOB
     PERFORM VARYING WS-FLOOR-X FROM 20 BY 1 UNTIL WS-FLOOR-X > 25
         CALL "WORLD-SET-BLOCK" USING WS-FLOOR-DIM WS-FLOOR-X WS-FLOOR-Y WS-FLOOR-Z WS-FLOOR-STATE
     END-PERFORM
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS
     CALL "TEST-MOVE" USING WS-BOB WS-MOVE WS-BX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROWNO-A
     MOVE CN-PLAYER(WS-BOB) TO WS-ROWNO-B
     CALL "TEST-STANDARD-TABLES"
     CALL "REGISTRY-LOAD-ALL" USING WS-DIR WS-STATUS
     MOVE "iron_sword" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-SWORD WS-ROW WS-STATUS
     MOVE WS-SWORD TO PL-SLOT-ITEM(WS-ROWNO-A, 1)
     MOVE 1 TO PL-SLOT-COUNT(WS-ROWNO-A, 1)
     MOVE 0 TO PL-SLOT-VAR(WS-ROWNO-A, 1)
     MOVE 0 TO WS-SLOT
     CALL "TEST-HELD" USING WS-ALICE WS-SLOT
     MOVE "T" TO TL-MODE

*>   A charged sword hit on the ground sweeps: sweep_attack one block in front of Alice at half her height, spread the facing vector (1, 0, 0).
     PERFORM PREP-HIT
     CALL "TEST-ATTACK" USING WS-ALICE WS-BOB-ID
     MOVE "test attack fx: a charged iron_sword hit on the ground sends damage_indicator count 3 at Bobby and sweep_attack count 0 in front of Alice"
         TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-ALICE WS-TEXT
     MOVE "particle 14 pos 22.50 101.90 20.50 spread 0.10 0.00 0.10 count 3 | particle 77 pos 21.50 101.90 20.50 spread 1.00 0.00 0.00 count 0"
         TO TL-EXPECTED
     PERFORM CHECK-TEXT
     MOVE "test attack fx: Bobby, 2 blocks away, gets the same two particle packets and no Animate" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-BOB WS-TEXT
     PERFORM CHECK-TEXT

*>   A second hit inside the hurt window does not hurt: no effect.
     CALL "TEST-ATTACK" USING WS-ALICE WS-BOB-ID
     MOVE "test attack fx: a hit inside the hurt window sends no particle and no Animate" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-ALICE WS-TEXT
     MOVE SPACES TO TL-EXPECTED
     PERFORM CHECK-TEXT

*>   A critical hit (falling, charged): Animate with Bobby's id 2 and action 1; a critical hit does not sweep. 6 x 1.5 = 9 lost: count 4.
     PERFORM PREP-HIT
     MOVE 0 TO PL-ON-GROUND(WS-ROWNO-A)
     COMPUTE PL-FALL-START(WS-ROWNO-A) = PL-Y(WS-ROWNO-A) + 1
     CALL "TEST-ATTACK" USING WS-ALICE WS-BOB-ID
     MOVE "test attack fx: a critical hit sends Animate entity 2 action 1 to Alice, damage_indicator count 4 and no sweep_attack" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-ALICE WS-TEXT
     MOVE "particle 14 pos 22.50 101.90 20.50 spread 0.10 0.00 0.10 count 4 | animate 2 1" TO TL-EXPECTED
     PERFORM CHECK-TEXT
     MOVE "test attack fx: Bobby, who sees Alice, gets the Animate of the critical hit too" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-BOB WS-TEXT
     PERFORM CHECK-TEXT
     MOVE 1 TO PL-ON-GROUND(WS-ROWNO-A)

*>   Sharpness 3 (E = 2 > 0): the magic critical hit, action 2, on a ground hit that sweeps; 8 lost: count 4.
     MOVE PL-SLOT-VAR(WS-ROWNO-A, 1) TO WS-HANDLE
     CALL "SP-ADD-ENCHANT" USING WS-HANDLE WS-ENCH WS-LEVEL
     MOVE WS-HANDLE TO PL-SLOT-VAR(WS-ROWNO-A, 1)
     PERFORM PREP-HIT
     CALL "TEST-ATTACK" USING WS-ALICE WS-BOB-ID
     MOVE "test attack fx: a Sharpness 3 hit sends sweep_attack and Animate entity 2 action 2" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-ALICE WS-TEXT
     MOVE "particle 14 pos 22.50 101.90 20.50 spread 0.10 0.00 0.10 count 4 | particle 77 pos 21.50 101.90 20.50 spread 1.00 0.00 0.00 count 0 | animate 2 2"
         TO TL-EXPECTED
     PERFORM CHECK-TEXT

*>   A critical Sharpness hit: both, the critical hit first. 9 + 2 = 11 lost: count 5.
     PERFORM PREP-HIT
     MOVE 0 TO PL-ON-GROUND(WS-ROWNO-A)
     COMPUTE PL-FALL-START(WS-ROWNO-A) = PL-Y(WS-ROWNO-A) + 1
     CALL "TEST-ATTACK" USING WS-ALICE WS-BOB-ID
     MOVE "test attack fx: a critical Sharpness 3 hit sends Animate action 1 then action 2" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-BOB WS-TEXT
     MOVE "particle 14 pos 22.50 101.90 20.50 spread 0.10 0.00 0.10 count 5 | animate 2 1 | animate 2 2" TO TL-EXPECTED
     PERFORM CHECK-TEXT
     MOVE 1 TO PL-ON-GROUND(WS-ROWNO-A)

*>   Facing south (yaw 0): the sweep particle is at z + 1 with spread (0, 0, 1).
     MOVE 0 TO PL-YAW(WS-ROWNO-A)
     PERFORM PREP-HIT
     CALL "ATTACK-SWEEP-PARTICLE" USING WS-ROWNO-A
     MOVE "test attack fx: with yaw 0 the sweep_attack is at (x, y + 0.9, z + 1) with spread (0, 0, 1)" TO TL-CASE
     CALL "TEST-DRAIN-FX" USING WS-ALICE WS-TEXT
     MOVE "particle 77 pos 20.50 101.90 21.50 spread 0.00 0.00 1.00 count 0" TO TL-EXPECTED
     PERFORM CHECK-TEXT
     STOP RUN.

 PREP-HIT.
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE 20 TO PL-HEALTH(WS-ROWNO-B)
     MOVE 17 TO PL-FOOD(WS-ROWNO-B)
     MOVE 0 TO PL-SATURATION(WS-ROWNO-B)
     MOVE 22.5 TO PL-X(WS-ROWNO-B)
     MOVE 101 TO PL-Y(WS-ROWNO-B)
     MOVE 20.5 TO PL-Z(WS-ROWNO-B)
     CALL "TEST-DRAIN-FX" USING WS-BOB WS-TEXT
     CALL "TEST-DRAIN-FX" USING WS-ALICE WS-TEXT.

 CHECK-TEXT.
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-ATTACK-FX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-DRAIN-FX.
*> USING connection id, text out (PIC X(4096)): the Level Particles (0x30) and Animate (0x02) packets the connection was sent, `|`-separated:
*> `particle <type> pos <x> <y> <z> spread <dx> <dy> <dz> count <n>` (types without options; reals to two places) and
*> `animate <entity id> <action>`; every other packet is skipped.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-PTR                 BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-FLOAT               FLOAT-SHORT.
 01 WS-D                   FLOAT-LONG.
 01 WS-R                   PIC -(5)9.99.
 01 WS-E1                  PIC -(9)9.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ID                   BINARY-LONG.
 01 L-TEXT                 PIC X(4096).
 PROCEDURE DIVISION USING L-ID L-TEXT.
     MOVE SPACES TO L-TEXT
     MOVE 1 TO WS-PTR
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-INIT" USING PK-BUFFER WS-CAPACITY
     CALL "TEST-DRAIN" USING L-ID PB-BUFFER WS-CLOSE
     MOVE 0 TO WS-OUTCOME
     PERFORM UNTIL WS-OUTCOME NOT = 0
         CALL "TEST-NEXT-PACKET" USING PB-BUFFER PK-BUFFER WS-THRESHOLD WS-PACKET-ID WS-OUTCOME
         IF WS-OUTCOME = 0 AND (WS-PACKET-ID = 48 OR WS-PACKET-ID = 2)
             IF WS-PTR > 1
                 STRING " | " DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
             END-IF
         END-IF
         IF WS-OUTCOME = 0 AND WS-PACKET-ID = 2
             CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
             CALL "PB-GET-UBYTE" USING PK-BUFFER WS-B
             MOVE WS-A TO WS-E1
             STRING "animate " FUNCTION TRIM(WS-E1) DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
             MOVE WS-B TO WS-E1
             STRING " " FUNCTION TRIM(WS-E1) DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
         END-IF
         IF WS-OUTCOME = 0 AND WS-PACKET-ID = 48
             CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
             MOVE WS-A TO WS-E1
             STRING "particle " FUNCTION TRIM(WS-E1) " pos" DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
             CALL "PB-GET-BOOL" USING PK-BUFFER WS-A
             CALL "PB-GET-BOOL" USING PK-BUFFER WS-B
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
                 CALL "PB-GET-DOUBLE" USING PK-BUFFER WS-D
                 COMPUTE WS-R ROUNDED = WS-D
                 STRING " " FUNCTION TRIM(WS-R) DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
             END-PERFORM
             STRING " spread" DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
                 CALL "PB-GET-FLOAT" USING PK-BUFFER WS-FLOAT
                 COMPUTE WS-R ROUNDED = WS-FLOAT
                 STRING " " FUNCTION TRIM(WS-R) DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
             END-PERFORM
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
                 CALL "PB-GET-FLOAT" USING PK-BUFFER WS-FLOAT
             END-PERFORM
             CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
             MOVE WS-A TO WS-E1
             STRING " count " FUNCTION TRIM(WS-E1) DELIMITED BY SIZE INTO L-TEXT POINTER WS-PTR
         END-IF
     END-PERFORM
     CALL "PB-FREE" USING PB-BUFFER
     CALL "PB-FREE" USING PK-BUFFER
     GOBACK.
 END PROGRAM TEST-DRAIN-FX.

 COPY CORETEST.
