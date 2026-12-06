*> Acceptance test of CC-0157, second story (the dragon's death is shown): docs/protocol/34-entity-models-7-nether-end-bosses.md sections 8.2 (deathTime =
*> dragonDeathTime + partial), 8.5 pass 3 and 8.6 (the death rays), 42-particles-7-emitters-entities-events-commands.md rows 6.29 (an explosion particle each tick
*> while dying, an explosion_emitter each tick of the death ticks 180 to 200) and 6.30 (an explosion_emitter every 10th client tick of the death phase), 21 section
*> 6.4 (metadata 16 = the phase id; the dying phase is 9). The expected ray vertices are in BUGDRAGON.cpy (client/tests/gen/bugdragon.py, from the document text).
*> The rays are in the mesh of the coloured beams (RL-EB: eye-relative, the white swatch of the UI atlas, a colour and an alpha on every vertex).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-BUGDRAGON-DEATH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CLMODELS.
 COPY CLPCL.
 COPY CLPSTORE.
 COPY PROTO.
 COPY TESTLIB.
 COPY BUGDRAGON.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW-AREA            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-X                   FLOAT-LONG VALUE 10.5.
 01 WS-Y                   FLOAT-LONG VALUE 64.
 01 WS-Z                   FLOAT-LONG VALUE 10.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-ID                  BINARY-LONG VALUE 5.
 01 WS-COW                 BINARY-LONG VALUE 6.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-INDEX               BINARY-LONG.
 01 WS-SERIAL              BINARY-LONG.
 01 WS-INT                 BINARY-LONG.
 01 WS-HP                  FLOAT-SHORT.
 01 WS-PX                  BINARY-LONG VALUE 0.
 01 WS-PY                  BINARY-LONG VALUE 0.
 01 WS-PZ                  BINARY-LONG VALUE 0.
 01 WS-PRESENT             PIC 9 VALUE 0.
 01 WS-S                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-TU                  FLOAT-SHORT.
 01 WS-TV                  FLOAT-SHORT.
 01 WS-N29                 BINARY-LONG.
 01 WS-N30                 BINARY-LONG.
 01 WS-OTHER               BINARY-LONG.
 01 WS-OUT                 BINARY-LONG.
 01 WS-MIN-X               FLOAT-LONG.
 01 WS-MAX-X               FLOAT-LONG.
 01 WS-NAME                PIC X(32).
 01 WS-T-EMITTER           BINARY-LONG.
 01 WS-T-EXPLOSION         BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 01 WS-DATA-ID             BINARY-LONG VALUE 101.
 01 WS-MILLI                PIC 999.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE 0 TO PK-COUNT OF PK-STATE
     CALL "ENTITY-ATLAS-BUILD" USING CLIENT-STATE
*>   The world screen of a game in play, for the whole frame at the end.
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     MOVE SCR-WORLD TO SM-SCREEN
     MOVE 1 TO PL-HAS-SKY
     MOVE 10.5 TO PL-X PL-Z
     MOVE 64 TO PL-Y
     MOVE 6000 TO PL-TIME
     CALL "SKY-UPDATE" USING CLIENT-STATE
     MOVE 256 TO PL-HEIGHT
     MOVE 0 TO SK-U
     MOVE 10 TO WS-EYE(1) WS-EYE(3)
     MOVE 64 TO WS-EYE(2)
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "ENTITIES-CLEAR" USING CLIENT-STATE
     MOVE "ender_dragon" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     CALL "MM-SPAWN" USING CLIENT-STATE WS-ID WS-TYPE WS-X WS-Y WS-Z WS-YAW
     MOVE "cow" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     CALL "MM-SPAWN" USING CLIENT-STATE WS-COW WS-TYPE WS-X WS-Y WS-Z WS-YAW
     MOVE "explosion_emitter" TO WS-NAME
     CALL "PART-TYPE-ID" USING WS-NAME WS-T-EMITTER
     MOVE "explosion" TO WS-NAME
     CALL "PART-TYPE-ID" USING WS-NAME WS-T-EXPLOSION
     COMPUTE WS-TU = 4 / UA-W
     COMPUTE WS-TV = (UA-H - 4) / UA-H
     MOVE "N" TO TL-MODE
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
*>   A living dragon: health 150. One tick fills the flight history (level, straight flight).
     MOVE 9 TO WS-INDEX
     MOVE 3 TO WS-SERIAL
     MOVE 150 TO WS-HP
     CALL "ENTITY-DRAGON-SET" USING CLIENT-STATE WS-ID WS-INDEX WS-SERIAL WS-HP WS-PX WS-PY WS-PZ WS-PRESENT
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     MOVE 0 TO CL-PARTIAL
     MOVE 0 TO RL-EB-COUNT
     CALL "ENTITY-DRAGON-RAYS" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 2: Given a living dragon, When the frame is built, Then it has no death rays" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE RL-EB-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: a living dragon in a flying phase makes no explosion particles" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 + WS-N30 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The death phase (21 section 6.4: metadata 16 = the phase id, 9 is dying; 42-7 row 6.30): the killing blow leaves the health at 1 and starts the phase; the
*>   client makes an explosion_emitter on the phase's ticks 0, 10, 20, ... The entry arrives in a Set Entity Data packet.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     INITIALIZE PB-METADATA-ENTRY
     MOVE 16 TO PB-MD-INDEX
     MOVE PB-MDS-INT TO PB-MD-SERIALIZER
     MOVE 9 TO PB-MD-INT
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     MOVE PB-MD-END TO PB-MD-INDEX
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-DATA-ID
     MOVE "acceptance CC-0157 story 2: Given Set Entity Data with entry 16 = 9 for the dragon, Then the replica holds the dying phase" TO TL-CASE
     MOVE 9 TO TL-EXPECTED-N
     MOVE EN-DPH(1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: Given the death phase, When its first client tick runs, Then one explosion_emitter is made (42-7 row 6.30) and nothing else" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: the emitter is within (x +- 4, y + 2 +- 2, z +- 4) of the dragon (42-7 row 6.29 offsets)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-OUT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 9 TIMES
         CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     END-PERFORM
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: the phase's ticks 1 to 9 make no more" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: the phase's tick 10 makes the second explosion_emitter" TO TL-CASE
     MOVE 200 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: the death phase with health above 0 has no death time" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EN-DD(1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Entries that are not the dragon's phase: index 16 with another serializer, index 16 of another entity.
     MOVE 16 TO WS-INDEX
     MOVE 3 TO WS-SERIAL
     MOVE 4 TO WS-INT
     CALL "ENTITY-DRAGON-PHASE-SET" USING CLIENT-STATE WS-ID WS-INDEX WS-SERIAL WS-INT
     MOVE "acceptance CC-0157 story 2: entry 16 with a serializer that is not INT leaves the phase" TO TL-CASE
     MOVE 9 TO TL-EXPECTED-N
     MOVE EN-DPH(1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-SERIAL
     CALL "ENTITY-DRAGON-PHASE-SET" USING CLIENT-STATE WS-COW WS-INDEX WS-SERIAL WS-INT
     MOVE "acceptance CC-0157 story 2: entry 16 of a cow is not a dragon phase" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EN-DPH(2) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Another phase (4, takeoff): no emitters; back to dying: the phase's ticks count from 0 again.
     CALL "ENTITY-DRAGON-PHASE-SET" USING CLIENT-STATE WS-ID WS-INDEX WS-SERIAL WS-INT
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     PERFORM 12 TIMES
         CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     END-PERFORM
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: another phase makes no explosion_emitter" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 9 TO WS-INT
     CALL "ENTITY-DRAGON-PHASE-SET" USING CLIENT-STATE WS-ID WS-INDEX WS-SERIAL WS-INT
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: the death phase entered again starts with an explosion_emitter" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The dragon dies: health 0 (entry 9). Each client tick makes one explosion particle (42-7 row 6.29) and the death time counts up.
     MOVE 9 TO WS-INDEX
     MOVE 3 TO WS-SERIAL
     MOVE 0 TO WS-HP
     CALL "ENTITY-DRAGON-SET" USING CLIENT-STATE WS-ID WS-INDEX WS-SERIAL WS-HP WS-PX WS-PY WS-PZ WS-PRESENT
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: Given a dying dragon, When a client tick runs, Then one explosion particle is made (42-7 row 6.29) and no emitter" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 49 TIMES
         CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     END-PERFORM
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: 50 ticks of dying make 50 explosion particles" TO TL-CASE
     MOVE 500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: every one within (x +- 4, y + 2 +- 2, z +- 4) of the dragon" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-OUT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: at random places (they span more than 2 blocks in x)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MAX-X - WS-MIN-X > 2
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: the death time counted the 50 ticks" TO TL-CASE
     MOVE 50 TO TL-EXPECTED-N
     MOVE EN-DD(1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Death ticks 180 to 200 (42-7 row 6.29, 21 section 6.4.4): an explosion_emitter each tick as well.
     MOVE 178 TO EN-DD(1)
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: death tick 179 makes the explosion only" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: death tick 180 makes an explosion and an explosion_emitter" TO TL-CASE
     MOVE 120 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: both within (x +- 4, y + 2 +- 2, z +- 4) of the dragon" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-OUT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 199 TO EN-DD(1)
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     PERFORM COUNT-PARTICLES
     MOVE "acceptance CC-0157 story 2: death tick 200 makes an explosion and an explosion_emitter" TO TL-CASE
     MOVE 110 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 * 100 + WS-N30 * 10 + WS-OTHER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The death rays (34-7 8.5 pass 3, 8.6) at the death times 100, 180 and 200, partial tick 0.
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 3
         MOVE RY-TIME(WS-S) TO EN-DD(1)
         MOVE 0 TO CL-PARTIAL
         MOVE 0 TO RL-EB-COUNT
         CALL "ENTITY-DRAGON-RAYS" USING CLIENT-STATE WS-EYE-TABLE
         MOVE SPACES TO TL-CASE
         MOVE RY-TIME(WS-S) TO WS-MILLI
         STRING "acceptance CC-0157 story 2: Given a dying dragon, When the frame is built at death time " DELIMITED BY SIZE WS-MILLI DELIMITED BY SIZE
             ", Then the rays of 34-7 8.6 have 9 vertices each (22, 51 and 60 rays)" DELIMITED BY SIZE INTO TL-CASE
         MOVE RY-VERTICES(WS-S) TO TL-EXPECTED-N
         MOVE RL-EB-COUNT TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE 0 TO WS-BAD
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RY-VERTICES(WS-S)
             IF FUNCTION ABS(RL-EB-X(WS-I) + WS-EYE(1) - EN-X(1) - RY-V(WS-S, WS-I, 1)) > 0.02
                     OR FUNCTION ABS(RL-EB-Y(WS-I) + WS-EYE(2) - EN-Y(1) - RY-V(WS-S, WS-I, 2)) > 0.02
                     OR FUNCTION ABS(RL-EB-Z(WS-I) + WS-EYE(3) - EN-Z(1) - RY-V(WS-S, WS-I, 3)) > 0.02
                     OR FUNCTION ABS(RL-EB-A(WS-I) - RY-V(WS-S, WS-I, 4)) > 0.001
                     OR FUNCTION ABS(RL-EB-R(WS-I) - RY-V(WS-S, WS-I, 5)) > 0.001
                     OR FUNCTION ABS(RL-EB-G(WS-I) - RY-V(WS-S, WS-I, 6)) > 0.001
                     OR FUNCTION ABS(RL-EB-BLUE(WS-I) - RY-V(WS-S, WS-I, 7)) > 0.001
                     OR RL-EB-U(WS-I) NOT = WS-TU OR RL-EB-V(WS-I) NOT = WS-TV OR RL-EB-B(WS-I) NOT = 1 OR RL-EB-SKY(WS-I) NOT = 0
                     OR WS-I > RL-EB-COUNT
                 ADD 1 TO WS-BAD
             END-IF
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0157 story 2: at death time " DELIMITED BY SIZE WS-MILLI DELIMITED BY SIZE
             " every vertex is where 8.5 pass 3 and 8.6 put it, with its colour (white centre of alpha 1 - g, magenta ends of alpha 0), full bright, on the white swatch (vertices that are not: 0)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-BAD TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
*>   deathTime = dragonDeathTime + partial (8.2): 199 + 0.5 gives p = 0.9975: 59 rays, g = 0.9875, centre alpha 0.0125.
     MOVE 199 TO EN-DD(1)
     MOVE 0.5 TO CL-PARTIAL
     MOVE 0 TO RL-EB-COUNT
     CALL "ENTITY-DRAGON-RAYS" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 2: at death time 199 and partial tick 0.5 there are 59 rays (p = 0.9975)" TO TL-CASE
     MOVE 531 TO TL-EXPECTED-N
     MOVE RL-EB-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and the centre alpha is 0.0125 (in ten thousandths)" TO TL-CASE
     MOVE 125 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-EB-A(1) * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CL-PARTIAL
*>   The rays are added to the beam mesh after what it holds, and only whole rays that fit.
     MOVE 100 TO EN-DD(1)
     MOVE 24 TO RL-EB-COUNT
     CALL "ENTITY-DRAGON-RAYS" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 2: the rays follow the 24 vertices the beam mesh already holds" TO TL-CASE
     MOVE 222 TO TL-EXPECTED-N
     MOVE RL-EB-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE RL-EB-COUNT = CL-MAX-BEAM-VERTICES - 20
     CALL "ENTITY-DRAGON-RAYS" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 2: a beam mesh with room for 20 vertices takes two rays (18 vertices)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = CL-MAX-BEAM-VERTICES - 2
     MOVE RL-EB-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A dragon that is not shown at its distance (34-1 7.5.2.1) has no rays either.
     MOVE 0 TO RL-EB-COUNT
     MOVE 5000 TO EN-X(1)
     CALL "ENTITY-DRAGON-RAYS" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 2: a dying dragon 4990 blocks away has no rays" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE RL-EB-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A whole frame (RENDER-LIST-BUILD) of the world with the dying dragon 20 blocks in front of the player: the figure and the rays are both in the frame's meshes.
     MOVE 10.5 TO EN-X(1) EN-OX(1)
     MOVE 30.5 TO EN-Z(1) EN-OZ(1)
     MOVE 100 TO EN-DD(1)
     MOVE 1 TO RL-CULL-DISABLE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0157 story 2: Given a dying dragon in the world, When a frame is built, Then the beam mesh holds its rays (22 rays at death time 100 + partial)" TO TL-CASE
     MOVE 198 TO TL-EXPECTED-N
     MOVE RL-EB-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and the figure mesh holds the dragon's 65 boxes twice (the model and the eyes)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-EN-COUNT >= 4680
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
*> The particles of the store: WS-N29 explosion_emitter, WS-N30 explosion, WS-OTHER the rest; WS-OUT those outside (x +- 4, y + 2 +- 2, z +- 4) of the
*> dragon; the span of their x.
 COUNT-PARTICLES.
     MOVE 0 TO WS-N29 WS-N30 WS-OTHER WS-OUT
     MOVE 99999 TO WS-MIN-X
     MOVE -99999 TO WS-MAX-X
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PQ-MAX
         IF PQ-USED(WS-I) = 1
             MOVE PQ-DATA(WS-I)(1:240) TO PCL
             EVALUATE TRUE
                 WHEN PQ-TYPE(WS-I) = WS-T-EMITTER
                     ADD 1 TO WS-N29
                 WHEN PQ-TYPE(WS-I) = WS-T-EXPLOSION
                     ADD 1 TO WS-N30
                 WHEN OTHER
                     ADD 1 TO WS-OTHER
             END-EVALUATE
             IF FUNCTION ABS(PC-X - EN-X(1)) > 4 OR FUNCTION ABS(PC-Y - EN-Y(1) - 2) > 2 OR FUNCTION ABS(PC-Z - EN-Z(1)) > 4
                 ADD 1 TO WS-OUT
             END-IF
             COMPUTE WS-MIN-X = FUNCTION MIN(WS-MIN-X, PC-X)
             COMPUTE WS-MAX-X = FUNCTION MAX(WS-MAX-X, PC-X)
         END-IF
     END-PERFORM.
 END PROGRAM ACC-BUGDRAGON-DEATH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MM-SPAWN.
*> USING CLIENT-STATE, entity id, type (registry id), x y z (FLOAT-LONG), yaw (FLOAT-SHORT, also the head yaw): Add Entity.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-ADD                 BINARY-LONG VALUE 1.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-UUID                PIC X(16) VALUE LOW-VALUES.
 01 WS-V0                  FLOAT-LONG VALUE 0.
 01 WS-V1                  FLOAT-LONG VALUE 0.
 01 WS-V2                  FLOAT-LONG VALUE 0.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-TYPE L-X L-Y L-Z L-YAW.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     CALL "PB-PUT-UUID" USING PB-BUFFER WS-UUID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-TYPE
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Z
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-V0 WS-V1 WS-V2
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-ADD
     GOBACK.
 END PROGRAM MM-SPAWN.
