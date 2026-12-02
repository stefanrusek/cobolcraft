*> Implementation test (CC-0102; docs/protocol/42-particles-7 sections 3.1 and 3.3, 05a 0x24 Explode with WeightedExplosionParticle, 42-particles-1 section 2 for the
*> registry ids): the particle and the block particle list of the Explode packet EXPLODE-BUILD writes. An explosion is small (explosion, 30) when its radius is below
*> 2 or when it keeps the blocks, else large (explosion_emitter, 29); the block particle list is the default list: poof (69) scaling 0.5 speed 1.0 weight 1, smoke
*> (72) scaling 1.0 speed 1.0 weight 1. A wind charge burst carries gust_emitter_small (34) or gust_emitter_large (33) and an empty list.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-EXPLODE-PARTICLES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 512.
 01 WS-X                   FLOAT-LONG VALUE 1.5.
 01 WS-Y                   FLOAT-LONG VALUE 64.
 01 WS-Z                   FLOAT-LONG VALUE -3.5.
 01 WS-POWER               FLOAT-LONG.
 01 WS-BLOCKS              BINARY-LONG VALUE 200.
 01 WS-KNOCK               BINARY-LONG.
 01 WS-KX                  FLOAT-LONG VALUE 0.25.
 01 WS-KY                  FLOAT-LONG VALUE 0.5.
 01 WS-KZ                  FLOAT-LONG VALUE -0.75.
 01 WS-KIND                BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-N                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-LENGTH              BINARY-LONG.
 01 WS-DATA                PIC X(64).
 01 WS-SOUND               PIC X(64).
 01 WS-SOUND-CAP           BINARY-LONG VALUE 64.
 01 WS-SOUND-LENGTH        BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-TEXT                PIC X(120).
 01 WS-POS                 BINARY-LONG.
 01 WS-E3                  PIC 999.
 01 WS-E1                  PIC 9.
 01 WS-EF                  PIC 9.99.
 01 WS-RADIUS-BACK         FLOAT-SHORT.
 01 WS-KX-BACK             FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY

*>   A blast of power 4 that destroys blocks, no knockback.
     MOVE 4 TO WS-POWER
     MOVE 0 TO WS-KNOCK WS-KIND
     PERFORM BUILD-AND-READ
     MOVE "T" TO TL-MODE
     MOVE "test explode particles: power 4 destroying blocks carries explosion_emitter and the default list poof 0.5 1.0 1, smoke 1.0 1.0 1" TO TL-CASE
     MOVE "029 2 069 0.50 1.00 1 072 1.00 1.00 1 sound 1 rest 0" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "test explode particles: the radius of the packet is the power 4 and the sound is minecraft:entity.generic.explode" TO TL-CASE
     MOVE 4 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SOUND(1:WS-SOUND-LENGTH) = "minecraft:entity.generic.explode"
         MOVE WS-RADIUS-BACK TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The limit: radius 2 is large, a radius below 2 is small.
     MOVE 2 TO WS-POWER
     PERFORM BUILD-AND-READ
     MOVE "T" TO TL-MODE
     MOVE "test explode particles: power 2 destroying blocks carries explosion_emitter" TO TL-CASE
     MOVE "029 2 069 0.50 1.00 1 072 1.00 1.00 1 sound 1 rest 0" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1.5 TO WS-POWER
     PERFORM BUILD-AND-READ
     MOVE "test explode particles: power 1.5 destroying blocks carries explosion and the default list" TO TL-CASE
     MOVE "030 2 069 0.50 1.00 1 072 1.00 1.00 1 sound 1 rest 0" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A blast that keeps the blocks is small whatever its radius; the knockback stays in front of the particle.
     MOVE 3 TO WS-POWER
     MOVE 1 TO WS-KIND WS-KNOCK
     PERFORM BUILD-AND-READ
     MOVE "test explode particles: power 3 keeping the blocks carries explosion and the default list" TO TL-CASE
     MOVE "030 2 069 0.50 1.00 1 072 1.00 1.00 1 sound 1 rest 0" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "test explode particles: the knockback x 0.25 is read back in front of the particle" TO TL-CASE
     MOVE 250 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-KX-BACK * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A wind charge burst: the gust emitters and an empty list.
     MOVE 2 TO WS-KIND
     MOVE 0 TO WS-KNOCK
     PERFORM BUILD-AND-READ
     MOVE "T" TO TL-MODE
     MOVE "test explode particles: a wind burst of radius 3 carries gust_emitter_large and no block particles" TO TL-CASE
     MOVE "033 0 sound 1 rest 0" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1.2 TO WS-POWER
     PERFORM BUILD-AND-READ
     MOVE "test explode particles: a wind burst of radius 1.2 carries gust_emitter_small and no block particles" TO TL-CASE
     MOVE "034 0 sound 1 rest 0" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 BUILD-AND-READ.
*>   The text: particle id, list count, per entry id scaling speed weight, the play sound flag, the bytes left after it.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "EXPLODE-BUILD" USING WS-X WS-Y WS-Z WS-POWER WS-BLOCKS WS-KNOCK WS-KX WS-KY WS-KZ WS-KIND PB-BUFFER
     MOVE 0 TO PB-POS
     MOVE SPACES TO WS-TEXT
     MOVE 1 TO WS-POS
     MOVE 0 TO WS-KX-BACK
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-N
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-RADIUS-BACK
     CALL "PB-GET-INT" USING PB-BUFFER WS-N
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-B
     IF WS-B = 1
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KX-BACK
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     END-IF
     CALL "PB-GET-PARTICLE" USING PB-BUFFER WS-TYPE WS-LENGTH WS-DATA
     MOVE WS-TYPE TO WS-E3
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-N
     MOVE SPACES TO WS-SOUND
     CALL "PB-GET-IDENTIFIER" USING PB-BUFFER WS-SOUND WS-SOUND-CAP WS-SOUND-LENGTH
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-B
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
     MOVE WS-COUNT TO WS-E1
     STRING WS-E3 " " WS-E1 DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR WS-I > 4
         CALL "PB-GET-PARTICLE" USING PB-BUFFER WS-TYPE WS-LENGTH WS-DATA
         MOVE WS-TYPE TO WS-E3
         STRING " " WS-E3 DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-F
         COMPUTE WS-EF ROUNDED = WS-F
         STRING " " WS-EF DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-F
         COMPUTE WS-EF ROUNDED = WS-F
         STRING " " WS-EF DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-N
         MOVE WS-N TO WS-E1
         STRING " " WS-E1 DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS
     END-PERFORM
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-B
     MOVE WS-B TO WS-E1
     STRING " sound " WS-E1 DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS
     COMPUTE WS-N = PB-LENGTH - PB-POS
     MOVE WS-N TO WS-E1
     STRING " rest " WS-E1 DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-POS.
 END PROGRAM TEST-EXPLODE-PARTICLES.
 COPY CORETEST.
 COPY MOBSPTEST.
