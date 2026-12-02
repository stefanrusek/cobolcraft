*> Implementation test (CC-0102; docs/protocol/42-particles-7 sections 3.2 to 3.4, 42-particles-2 section 3.12, 05a 0x24 Explode with WeightedExplosionParticle,
*> 42-particles-1 sections 2 and 7.1): what the client makes of an Explode packet beyond the knockback. A started client in play over loopback on the flat floor
*> of TEST-PLAY (blocks at y 0 to 9, air above); the packets are built here with the proto encoders. Expected counts of random outcomes are the mean plus and
*> minus five standard deviations of the documented chance.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-EXPLOSION-TRACKER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLPCL.
 COPY CLPSTORE.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-SPEC.
    05 WS-S-X              FLOAT-LONG.
    05 WS-S-Y              FLOAT-LONG.
    05 WS-S-Z              FLOAT-LONG.
    05 WS-S-RADIUS         FLOAT-SHORT.
    05 WS-S-BLOCKS         BINARY-LONG.
    05 WS-S-PARTICLE       BINARY-LONG.
    05 WS-S-SOUND          BINARY-LONG.
    05 WS-S-CUT            BINARY-LONG.
    05 WS-S-ENTRIES        BINARY-LONG.
    05 WS-S-ENTRY          OCCURS 9 TIMES.
       10 WS-S-TYPE        BINARY-LONG.
       10 WS-S-SCALING     FLOAT-SHORT.
       10 WS-S-SPEED       FLOAT-SHORT.
       10 WS-S-WEIGHT      BINARY-LONG.
 01 WS-STEPS               BINARY-LONG.
 01 WS-T29                 BINARY-LONG VALUE 29.
 01 WS-T30                 BINARY-LONG VALUE 30.
 01 WS-T69                 BINARY-LONG VALUE 69.
 01 WS-T72                 BINARY-LONG VALUE 72.
 01 WS-N29                 BINARY-LONG.
 01 WS-N30                 BINARY-LONG.
 01 WS-N69                 BINARY-LONG.
 01 WS-N72                 BINARY-LONG.
 01 WS-FAR                 FLOAT-LONG.
 01 WS-SMALL               FLOAT-LONG.
 01 WS-BIG                 FLOAT-LONG.
 01 WS-LOW                 FLOAT-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-NEAR                BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-PITCH               FLOAT-LONG VALUE 0.
 01 WS-OPTION              PIC X(40) VALUE "particles".
 01 WS-VALUE               PIC X(4096).
 01 WS-VALUE-LENGTH        BINARY-LONG VALUE 1.
 01 WS-OK                  BINARY-LONG.
 01 WS-CLASS               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "PARTICLE-ATLAS-BUILD" USING CLIENT-STATE
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE "N" TO TL-MODE

     CALL "PARTICLE-CLASS" USING WS-T29 WS-CLASS WS-KIND
     MOVE "test explosion tracker: explosion_emitter (29) is class 9 and has no sprite in the atlas" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-CLASS * 10 + PRA-COUNT(30)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The small particle: one explosion at the centre with scale 1 (quad size 2 x (1 - 1 x 0.5) = 1.0); an empty list is not recorded.
     INITIALIZE WS-SPEC
     MOVE 0.5 TO WS-S-X WS-S-Z
     MOVE 14 TO WS-S-Y
     MOVE 1.5 TO WS-S-RADIUS
     MOVE 30 TO WS-S-PARTICLE
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: an Explode packet with explosion makes one explosion particle and no record for an empty list" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N30 * 100 + WS-N29 * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test explosion tracker: that explosion is at the centre with quad size 1.0 (velocity x 1 is its scale)" TO TL-CASE
     MOVE 1000 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-FAR < 0.001
         COMPUTE TL-OBSERVED-N ROUNDED = WS-SMALL * 1000
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The large particle: the seed, not drawn, six explosions a tick over ages 0 to 7 within 4 blocks per axis, scale age / 8.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 29 TO WS-S-PARTICLE
     MOVE 4 TO WS-S-RADIUS
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: an Explode packet with explosion_emitter makes one seed and no explosion yet" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N30 * 100 + WS-N29 * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE 0 TO WS-EYE(1) WS-EYE(2) WS-EYE(3)
     CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
     MOVE "test explosion tracker: the next tick puts the seed in the no-render group; nothing is drawn" TO TL-CASE
     MOVE 1000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EN-G-COUNT(4) * 1000 + EN-G-COUNT(1) * 100 + WS-N30 * 10 + RL-PT-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
     MOVE "test explosion tracker: the seed's first tick makes six explosions of quad size 2.0, drawn as 36 vertices" TO TL-CASE
     MOVE 6362000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-N30 * 1000000 + RL-PT-COUNT * 10000 + WS-SMALL * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test explosion tracker: the six explosions lie within 4 blocks of the centre on every axis and not all at the centre" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-FAR <= 4 AND WS-FAR > 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: the second tick makes six more, the smallest quad size 2 x (1 - 0.125 / 2) = 1.875" TO TL-CASE
     MOVE 121875 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-N30 * 10000 + WS-SMALL * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: after seven seed ticks 42 explosions are alive (lifetime 6 or more) and the seed lives" TO TL-CASE
     MOVE 421 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N30 * 10 + WS-N29
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: the eighth seed tick is its last: the seed is removed, the smallest quad size is 1.125" TO TL-CASE
     MOVE 1125 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-N29 * 100000 + EN-G-COUNT(4) * 10000 + WS-SMALL * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test explosion tracker: 48 explosions were made in all (42 to 48 alive after the eighth seed tick)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N30 >= 42 AND WS-N30 <= 48
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 12 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: twelve ticks later every explosion is gone (lifetime 9 at most)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N30 + WS-N29
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The block particles of the default list in open air: 200 blocks, 200 particles in the next tick, half poof within 0.5 x 4 of the centre, half smoke within 4.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 30 TO WS-S-PARTICLE
     MOVE 200 TO WS-S-BLOCKS
     MOVE 2 TO WS-S-ENTRIES
     MOVE 69 TO WS-S-TYPE(1)
     MOVE 0.5 TO WS-S-SCALING(1)
     MOVE 1 TO WS-S-SPEED(1) WS-S-WEIGHT(1)
     MOVE 72 TO WS-S-TYPE(2)
     MOVE 1 TO WS-S-SCALING(2) WS-S-SPEED(2) WS-S-WEIGHT(2)
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: a packet with the default list is recorded; no block particle before the tick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = (WS-N69 + WS-N72) * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: the next tick makes one particle per block in open air (200) and clears the record" TO TL-CASE
     MOVE 2000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = (WS-N69 + WS-N72) * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test explosion tracker: the two entries of weight 1 share them (poof 65 to 135 of 200)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N69 >= 65 AND WS-N69 <= 135
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test explosion tracker: poof (scaling 0.5) lies within 2 blocks of the centre, smoke (scaling 1.0) within 4 and beyond 2 for some" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-LOW <= 2.3 AND WS-BIG <= 4.3 AND WS-BIG > 2.3
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     MOVE WS-N69 TO WS-I
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: the tick after makes no more block particles" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N69 <= WS-I
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   At most 512 a tick.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 2000 TO WS-S-BLOCKS
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: 2000 blocks make 512 block particles in the tick" TO TL-CASE
     MOVE 512 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N69 + WS-N72
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A point in a block that is not air makes nothing: centred on the floor's surface half of the sphere is solid (400 blocks: 150 to 250).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 400 TO WS-S-BLOCKS
     MOVE 10 TO WS-S-Y
     MOVE 8.5 TO WS-S-X WS-S-Z
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: on the floor's surface about half of 400 points are in air (150 to 250 particles)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N69 + WS-N72 >= 150 AND WS-N69 + WS-N72 <= 250
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Two explosions in one tick share the particles by their block counts (300 and 100: 257 to 343 near the first).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 300 TO WS-S-BLOCKS
     MOVE 0.5 TO WS-S-X WS-S-Z
     MOVE 16 TO WS-S-Y
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     MOVE 100 TO WS-S-BLOCKS
     MOVE 20.5 TO WS-S-X
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     MOVE "test explosion tracker: two packets before the tick are two records" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE PX-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     MOVE 0.5 TO WS-S-X
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: 300 and 100 blocks make 400 particles, 257 to 343 of them at the first explosion" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N69 + WS-N72 = 400 AND WS-NEAR >= 257 AND WS-NEAR <= 343
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The weights: poof 3, smoke 1 (poof 119 to 181 of 200).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 200 TO WS-S-BLOCKS
     MOVE 3 TO WS-S-WEIGHT(1)
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: weights 3 and 1 give poof 119 to 181 of 200" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N69 + WS-N72 = 200 AND WS-N69 >= 119 AND WS-N69 <= 181
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-S-WEIGHT(1)

*>   Beyond 32 blocks of the camera: the packet particle and poof have the override flag and are made, smoke is dropped (42-1 section 7.1).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 60.5 TO WS-S-Z
     MOVE 40 TO WS-S-Y
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: 60 blocks away the explosion and the poof are made, the smoke is not" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N30 = 1 AND WS-N69 >= 65 AND WS-N72 = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0.5 TO WS-S-Z
     MOVE 16 TO WS-S-Y

*>   Nine entries, the sound by registry id: the first eight entries are kept and the record is made.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 9 TO WS-S-ENTRIES
     MOVE 2 TO WS-S-SOUND
     PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > 9
         MOVE WS-S-ENTRY(1) TO WS-S-ENTRY(WS-I)
     END-PERFORM
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     MOVE "test explosion tracker: a list of nine entries after a sound by registry id is read; eight entries are kept" TO TL-CASE
     MOVE 18 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PX-COUNT * 10 + PX-ENTRIES(1)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: its 200 blocks make 200 poof" TO TL-CASE
     MOVE 200 TO TL-EXPECTED-N
     MOVE WS-N69 TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   An inline sound with a fixed range; an entry of a type that is not wired makes nothing.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 1 TO WS-S-ENTRIES
     MOVE 1 TO WS-S-SOUND
     MOVE 33 TO WS-S-PARTICLE WS-S-TYPE(1)
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     MOVE "test explosion tracker: a packet with an inline sound with a range and gust_emitter_large (not wired) is recorded" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PX-COUNT * 10 + PX-ENTRIES(1)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     MOVE "test explosion tracker: particle types that are not wired make no particle" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PQ-LIVE * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A record of no blocks makes nothing; the list of 64 records is the bound: the 65th packet of a tick is not recorded.
     MOVE 2 TO WS-S-ENTRIES
     MOVE 0 TO WS-S-SOUND WS-S-BLOCKS
     MOVE 30 TO WS-S-PARTICLE
     MOVE 69 TO WS-S-TYPE(1)
     PERFORM 65 TIMES
         CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     END-PERFORM
     MOVE "test explosion tracker: 65 packets in one tick leave 64 records" TO TL-CASE
     MOVE 64 TO TL-EXPECTED-N
     MOVE PX-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: records of 0 blocks make no block particle and are cleared" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = (WS-N69 + WS-N72) * 100 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The Particles option DECREASED: the record is cleared without particles; the explosion itself (override flag) is made.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE "1" TO WS-VALUE
     CALL "OPTIONS-SET" USING CLIENT-STATE WS-OPTION WS-VALUE WS-VALUE-LENGTH WS-OK
     MOVE 200 TO WS-S-BLOCKS
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-ALL
     MOVE "test explosion tracker: with the Particles option DECREASED no block particle is made, the record is cleared, the explosion is made" TO TL-CASE
     MOVE 1100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-OK * 1000 + WS-N30 * 100 + (WS-N69 + WS-N72) * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "0" TO WS-VALUE
     CALL "OPTIONS-SET" USING CLIENT-STATE WS-OPTION WS-VALUE WS-VALUE-LENGTH WS-OK

*>   A packet cut short inside the list makes no particle and no record.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 5 TO WS-S-CUT
     CALL "TEST-EXPLODE-PKT" USING CLIENT-STATE WS-CONN WS-SPEC
     MOVE "test explosion tracker: a packet cut short in the block particle list makes no particle and no record" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PQ-LIVE * 10 + PX-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 COUNT-ALL.
*>   The particles of the store by type; of the explosions (30) the largest distance on one axis from the packet's centre (WS-FAR) and the smallest quad
*>   size (WS-SMALL); of the poof the largest distance from the centre (WS-LOW), of the smoke the largest (WS-BIG); the poof and smoke within 6 blocks (WS-NEAR).
     MOVE 0 TO WS-N29 WS-N30 WS-N69 WS-N72 WS-FAR WS-LOW WS-BIG WS-NEAR
     MOVE 99 TO WS-SMALL
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PQ-MAX
         IF PQ-USED(WS-I) = 1
             MOVE PQ-DATA(WS-I)(1:240) TO PCL
             COMPUTE WS-D = FUNCTION SQRT((PC-X - WS-S-X) ** 2 + (PC-Y - WS-S-Y) ** 2 + (PC-Z - WS-S-Z) ** 2)
             EVALUATE PQ-TYPE(WS-I)
                 WHEN 29
                     ADD 1 TO WS-N29
                 WHEN 30
                     ADD 1 TO WS-N30
                     COMPUTE WS-FAR = FUNCTION MAX(WS-FAR, FUNCTION ABS(PC-X - WS-S-X), FUNCTION ABS(PC-Y - WS-S-Y), FUNCTION ABS(PC-Z - WS-S-Z))
                     COMPUTE WS-SMALL = FUNCTION MIN(WS-SMALL, PC-QUAD-SIZE)
                 WHEN 69
                     ADD 1 TO WS-N69
                     COMPUTE WS-LOW = FUNCTION MAX(WS-LOW, WS-D)
                     IF WS-D < 6
                         ADD 1 TO WS-NEAR
                     END-IF
                 WHEN 72
                     ADD 1 TO WS-N72
                     COMPUTE WS-BIG = FUNCTION MAX(WS-BIG, WS-D)
                     IF WS-D < 6
                         ADD 1 TO WS-NEAR
                     END-IF
             END-EVALUATE
         END-IF
     END-PERFORM.
 END PROGRAM TEST-EXPLOSION-TRACKER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-EXPLODE-PKT.
*> USING CLIENT-STATE, connection, the packet's description: hands PROTO-PACKET an Explode (0x24) without knockback: centre, radius, block count, the particle
*> (a type without options), the sound (0 inline without range, 1 inline with a range, 2 by registry id), the weighted entries, play sound; cut bytes are left
*> off its end.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 512.
 01 WS-PACKET              BINARY-LONG VALUE 36.
 01 WS-FALSE               BINARY-LONG VALUE 0.
 01 WS-TRUE                BINARY-LONG VALUE 1.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-REGISTRY            BINARY-LONG VALUE 7.
 01 WS-RANGE               FLOAT-SHORT VALUE 16.
 01 WS-DATA                PIC X(64).
 01 WS-SOUND               PIC X(32) VALUE "minecraft:entity.generic.explode".
 01 WS-SOUND-LENGTH        BINARY-LONG VALUE 32.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CONN                 BINARY-LONG.
 01 L-SPEC.
    05 L-S-X               FLOAT-LONG.
    05 L-S-Y               FLOAT-LONG.
    05 L-S-Z               FLOAT-LONG.
    05 L-S-RADIUS          FLOAT-SHORT.
    05 L-S-BLOCKS          BINARY-LONG.
    05 L-S-PARTICLE        BINARY-LONG.
    05 L-S-SOUND           BINARY-LONG.
    05 L-S-CUT             BINARY-LONG.
    05 L-S-ENTRIES         BINARY-LONG.
    05 L-S-ENTRY           OCCURS 9 TIMES.
       10 L-S-TYPE         BINARY-LONG.
       10 L-S-SCALING      FLOAT-SHORT.
       10 L-S-SPEED        FLOAT-SHORT.
       10 L-S-WEIGHT       BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CONN L-SPEC.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-S-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-S-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-S-Z
     CALL "PB-PUT-FLOAT" USING PB-BUFFER L-S-RADIUS
     CALL "PB-PUT-INT" USING PB-BUFFER L-S-BLOCKS
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-FALSE
     CALL "PB-PUT-PARTICLE" USING PB-BUFFER L-S-PARTICLE WS-NONE WS-DATA
     IF L-S-SOUND = 2
         CALL "PB-PUT-VARINT" USING PB-BUFFER WS-REGISTRY
     ELSE
         CALL "PB-PUT-VARINT" USING PB-BUFFER WS-NONE
         CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-SOUND WS-SOUND-LENGTH
         IF L-S-SOUND = 1
             CALL "PB-PUT-BOOL" USING PB-BUFFER WS-TRUE
             CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-RANGE
         ELSE
             CALL "PB-PUT-BOOL" USING PB-BUFFER WS-FALSE
         END-IF
     END-IF
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-S-ENTRIES
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > L-S-ENTRIES
         CALL "PB-PUT-PARTICLE" USING PB-BUFFER L-S-TYPE(WS-I) WS-NONE WS-DATA
         CALL "PB-PUT-FLOAT" USING PB-BUFFER L-S-SCALING(WS-I)
         CALL "PB-PUT-FLOAT" USING PB-BUFFER L-S-SPEED(WS-I)
         CALL "PB-PUT-VARINT" USING PB-BUFFER L-S-WEIGHT(WS-I)
     END-PERFORM
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-TRUE
     SUBTRACT L-S-CUT FROM PB-LENGTH
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE L-CONN PB-BUFFER WS-PACKET
     GOBACK.
 END PROGRAM TEST-EXPLODE-PKT.
 COPY CLTEST.
