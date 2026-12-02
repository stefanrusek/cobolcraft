*> The explosion particles of the live client (CC-0102; docs/protocol/42-particles-7-emitters-entities-events-commands.md sections 3.2 to 3.4,
*> 42-particles-2-effects-fire-smoke-magic.md section 3.12, 05a 0x24 Explode): the part of the Explode packet after the knockback (the particle, the
*> sound, the weighted block particle list), the packet's particle added through the normal particle entry, and the client explosion tracker that
*> makes the block particles of the recorded explosions once per client tick. The particles themselves are the library's (P2-EXPLOSION-*, P2-SEED-*,
*> P2-POOF-*, the smoke family), made and ticked by particles-live.cob; the record of the tracker is PX-STORE (CLPSTORE.cpy).
*> Not done: the explosion sound of the packet is read and not played; the options of a list entry's particle are read and not kept.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PARTICLE-ADD.
*> USING CLIENT-STATE, registry id, x, y, z, vx, vy, vz (FLOAT-LONG): the normal particle entry (42-1 section 7.1, addParticle without flags): the
*> particle is forced when its type has the override limiter; else the Particles option (ALL, DECREASED with the nextInt(3) draw, MINIMAL) and the
*> 32-block distance from the camera decide (PENTRY-FLAGS, PENTRY-STATUS, PENTRY-DECIDE); a particle that is created is made by PARTICLE-SPAWN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NAME                PIC X(32).
 01 WS-OPTIONS             PIC X(16).
 01 WS-TYPE-OVERRIDE       BINARY-LONG.
 01 WS-PROVIDER            PIC X(56).
 01 WS-SPRITES             BINARY-LONG.
 01 WS-PART                BINARY-LONG.
 01 WS-OPTION-NAME         PIC X(40) VALUE "particles".
 01 WS-OPTION-VALUE        PIC X(64).
 01 WS-OPTION-LENGTH       BINARY-LONG.
 01 WS-OPTION-FOUND        BINARY-LONG.
 01 WS-STATUS-IN           BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-USED                BINARY-LONG.
 01 WS-ENTRY               BINARY-LONG VALUE 1.
 01 WS-NO-1                BINARY-LONG VALUE 0.
 01 WS-NO-2                BINARY-LONG VALUE 0.
 01 WS-FORCE               BINARY-LONG.
 01 WS-VISIBLE             BINARY-LONG.
 01 WS-D10                 BINARY-LONG.
 01 WS-D3                  BINARY-LONG.
 01 WS-R                   FLOAT-LONG.
 01 WS-CREATE              BINARY-LONG.
 01 WS-DIST2               FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG.
 01 WS-PITCH               FLOAT-LONG.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-TYPE                 BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-VX                   FLOAT-LONG.
 01 L-VY                   FLOAT-LONG.
 01 L-VZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-TYPE L-X L-Y L-Z L-VX L-VY L-VZ.
     CALL "PART-TYPE" USING L-TYPE WS-NAME WS-OPTIONS WS-TYPE-OVERRIDE WS-PROVIDER WS-SPRITES WS-PART
     MOVE 0 TO WS-STATUS-IN
     CALL "OPTIONS-GET" USING CLIENT-STATE WS-OPTION-NAME WS-OPTION-VALUE WS-OPTION-LENGTH WS-OPTION-FOUND
     IF WS-OPTION-FOUND = 1
         COMPUTE WS-STATUS-IN = FUNCTION NUMVAL(WS-OPTION-VALUE(1:WS-OPTION-LENGTH))
     END-IF
     CALL "PENTRY-FLAGS" USING WS-ENTRY WS-TYPE-OVERRIDE WS-NO-1 WS-NO-2 WS-FORCE WS-VISIBLE
     CALL "PARTICLE-RANDOM" USING WS-R
     COMPUTE WS-D10 = FUNCTION INTEGER-PART(WS-R * 10)
     CALL "PARTICLE-RANDOM" USING WS-R
     COMPUTE WS-D3 = FUNCTION INTEGER-PART(WS-R * 3)
     CALL "PENTRY-STATUS" USING WS-VISIBLE WS-STATUS-IN WS-D10 WS-D3 WS-STATUS WS-USED
     CALL "CAMERA-PLACE" USING CLIENT-STATE WS-YAW WS-PITCH WS-EYE-TABLE
     COMPUTE WS-DIST2 = (L-X - WS-EYE(1)) ** 2 + (L-Y - WS-EYE(2)) ** 2 + (L-Z - WS-EYE(3)) ** 2
     CALL "PENTRY-DECIDE" USING WS-FORCE WS-STATUS WS-DIST2 WS-CREATE
     IF WS-CREATE = 1
         CALL "PARTICLE-SPAWN" USING CLIENT-STATE L-TYPE L-X L-Y L-Z L-VX L-VY L-VZ
     END-IF
     GOBACK.
 END PROGRAM PARTICLE-ADD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EXPLODE-PARTICLES-READ.
*> USING CLIENT-STATE, PB-BUFFER (an Explode packet, 05a 0x24, at the explosion particle), centre x, y, z (FLOAT-LONG), radius (FLOAT-SHORT), block
*> count: reads the particle (type and options), the sound holder (VarInt 0 and the inline SoundEventInline: identifier, optional Float range; else a
*> registry id plus 1), the weighted block particles (particle, Float scaling, Float speed, VarInt weight) and the play sound flag. A packet that reads
*> whole (42-7 section 3.2 steps 2 and 3): the particle is added once at the centre with velocity (1, 0, 0) through the normal entry, and the explosion
*> is recorded for the tracker unless its list is empty (or 64 are recorded already). A short or malformed packet does neither.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLPART.
 COPY CLPSTORE.
 01 WS-TYPE                BINARY-LONG.
 01 WS-HOLDER              BINARY-LONG.
 01 WS-SOUND               PIC X(256).
 01 WS-SOUND-CAP           BINARY-LONG VALUE 256.
 01 WS-SOUND-LENGTH        BINARY-LONG.
 01 WS-PRESENT             BINARY-LONG.
 01 WS-FLOAT               FLOAT-SHORT.
 01 WS-COUNT               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-ROW.
    05 WS-R-X              FLOAT-LONG.
    05 WS-R-Y              FLOAT-LONG.
    05 WS-R-Z              FLOAT-LONG.
    05 WS-R-RADIUS         FLOAT-LONG.
    05 WS-R-BLOCKS         BINARY-LONG.
    05 WS-R-ENTRIES        BINARY-LONG.
    05 WS-R-WEIGHT         BINARY-LONG.
    05 WS-R-ENTRY          OCCURS 8 TIMES.
       10 WS-E-TYPE        BINARY-LONG.
       10 WS-E-SCALING     FLOAT-LONG.
       10 WS-E-SPEED       FLOAT-LONG.
       10 WS-E-WEIGHT      BINARY-LONG.
 01 WS-E-ID                BINARY-LONG.
 01 WS-E-W                 BINARY-LONG.
 01 WS-ONE                 FLOAT-LONG VALUE 1.
 01 WS-ZERO-1              FLOAT-LONG VALUE 0.
 01 WS-ZERO-2              FLOAT-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-RADIUS               FLOAT-SHORT.
 01 L-BLOCKS               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER L-X L-Y L-Z L-RADIUS L-BLOCKS.
     MOVE 0 TO WS-BAD
     INITIALIZE WS-ROW
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-TYPE
     MOVE 0 TO PO-BLOCK-STATE-COUNT
     CALL "PART-OPT-DECODE" USING PB-BUFFER WS-TYPE PART-OPTIONS
     ADD PO-ERROR TO WS-BAD
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-HOLDER
     IF WS-HOLDER = 0
         CALL "PB-GET-IDENTIFIER" USING PB-BUFFER WS-SOUND WS-SOUND-CAP WS-SOUND-LENGTH
         CALL "PB-GET-BOOL" USING PB-BUFFER WS-PRESENT
         IF WS-PRESENT = 1
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-FLOAT
         END-IF
     END-IF
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR PB-ERROR = 1
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-E-ID
         CALL "PART-OPT-DECODE" USING PB-BUFFER WS-E-ID PART-OPTIONS
         ADD PO-ERROR TO WS-BAD
         IF WS-I <= PX-MAX-ENTRIES
             MOVE WS-I TO WS-R-ENTRIES
             MOVE WS-E-ID TO WS-E-TYPE(WS-I)
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-FLOAT
             MOVE WS-FLOAT TO WS-E-SCALING(WS-I)
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-FLOAT
             MOVE WS-FLOAT TO WS-E-SPEED(WS-I)
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-E-WEIGHT(WS-I)
             ADD WS-E-WEIGHT(WS-I) TO WS-R-WEIGHT
         ELSE
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-FLOAT
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-FLOAT
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-E-W
         END-IF
     END-PERFORM
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-PRESENT
     IF PB-ERROR = 1 OR WS-BAD > 0
         GOBACK
     END-IF
     CALL "PARTICLE-ADD" USING CLIENT-STATE WS-TYPE L-X L-Y L-Z WS-ONE WS-ZERO-1 WS-ZERO-2
     IF WS-R-ENTRIES > 0 AND PX-COUNT < PX-MAX
         MOVE L-X TO WS-R-X
         MOVE L-Y TO WS-R-Y
         MOVE L-Z TO WS-R-Z
         MOVE L-RADIUS TO WS-R-RADIUS
         MOVE L-BLOCKS TO WS-R-BLOCKS
         ADD 1 TO PX-COUNT
         MOVE WS-ROW TO PX-ROW(PX-COUNT)
     END-IF
     GOBACK.
 END PROGRAM EXPLODE-PARTICLES-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EXPLOSION-TICK.
*> USING CLIENT-STATE: ClientExplosionTracker.tick (42-7 section 3.2), called by CL-STEP once per client tick before the particle engine tick. The
*> number of block particles is min(W, 512) with W the sum of the block counts of the recorded explosions, 0 unless the Particles option is ALL
*> (P7-EXPLOSION-N). Each particle: one explosion picked by nextInt(W) walking the records; a direction of three draws 2 f - 1, normalised; the distance
*> d = cbrt(draw) x radius; the point P = centre + direction x d; nothing more when the block at P is not air (air, cave air, void air; a place the
*> replica does not hold reads as air); the speed factor s = (0.5 / (d / radius + 0.1)) x draw x draw + 0.3; one entry of the list by
*> nextInt(total weight); the particle at centre + (P - centre) x scaling with velocity direction x s x speed through the normal entry
*> (PARTICLE-ADD). Then the records are cleared. The draws are PARTICLE-RANDOM's.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLPSTORE.
 01 WS-OPTION-NAME         PIC X(40) VALUE "particles".
 01 WS-OPTION-VALUE        PIC X(64).
 01 WS-OPTION-LENGTH       BINARY-LONG.
 01 WS-OPTION-FOUND        BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-IN.
    05 WS-IN-V             FLOAT-LONG OCCURS 16 TIMES.
 01 WS-OUT.
    05 WS-OUT-V            FLOAT-LONG OCCURS 64 TIMES.
 01 WS-W                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-R                   FLOAT-LONG.
 01 WS-R2                  FLOAT-LONG.
 01 WS-A                   FLOAT-LONG OCCURS 3 TIMES.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-RATIO               FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-S                   FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PY                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-BLOCK-NAME          PIC X(32).
 01 WS-TYPE                BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF PX-COUNT = 0
         GOBACK
     END-IF
     MOVE 0 TO WS-STATUS
     CALL "OPTIONS-GET" USING CLIENT-STATE WS-OPTION-NAME WS-OPTION-VALUE WS-OPTION-LENGTH WS-OPTION-FOUND
     IF WS-OPTION-FOUND = 1
         COMPUTE WS-STATUS = FUNCTION NUMVAL(WS-OPTION-VALUE(1:WS-OPTION-LENGTH))
     END-IF
     MOVE 0 TO WS-W
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PX-COUNT
         ADD PX-BLOCKS(WS-I) TO WS-W
     END-PERFORM
     INITIALIZE WS-IN WS-OUT
     IF WS-STATUS = 0
         MOVE 1 TO WS-IN-V(1)
     END-IF
     MOVE WS-W TO WS-IN-V(2)
     CALL "P7-EXPLOSION-N" USING WS-IN WS-OUT
     MOVE WS-OUT-V(1) TO WS-N
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     PERFORM WS-N TIMES
*>       The explosion: nextInt(W), then the walk through the records.
         CALL "PARTICLE-RANDOM" USING WS-R
         COMPUTE WS-V = FUNCTION INTEGER-PART(WS-R * WS-W)
         MOVE 0 TO WS-E
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PX-COUNT OR WS-E > 0
             SUBTRACT PX-BLOCKS(WS-I) FROM WS-V
             IF WS-V < 0
                 MOVE WS-I TO WS-E
             END-IF
         END-PERFORM
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
             CALL "PARTICLE-RANDOM" USING WS-R
             COMPUTE WS-A(WS-K) = 2 * WS-R - 1
         END-PERFORM
         COMPUTE WS-LEN = FUNCTION MAX(FUNCTION SQRT(WS-A(1) * WS-A(1) + WS-A(2) * WS-A(2) + WS-A(3) * WS-A(3)), 0.000000001)
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
             COMPUTE WS-A(WS-K) = WS-A(WS-K) / WS-LEN
         END-PERFORM
         CALL "PARTICLE-RANDOM" USING WS-R
         COMPUTE WS-RATIO = WS-R ** (1 / 3)
         COMPUTE WS-D = WS-RATIO * PX-RADIUS(WS-E)
         COMPUTE WS-PX = PX-X(WS-E) + WS-A(1) * WS-D
         COMPUTE WS-PY = PX-Y(WS-E) + WS-A(2) * WS-D
         COMPUTE WS-PZ = PX-Z(WS-E) + WS-A(3) * WS-D
         COMPUTE WS-BX = FUNCTION INTEGER(WS-PX)
         COMPUTE WS-BY = FUNCTION INTEGER(WS-PY)
         COMPUTE WS-BZ = FUNCTION INTEGER(WS-PZ)
         CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
         COMPUTE WS-BLOCK = ST-BLOCK(WS-STATE + 1) + 1
         MOVE ST-BLOCK-NAME(WS-BLOCK) TO WS-BLOCK-NAME
         IF WS-STATE = 0 OR WS-BLOCK-NAME = "air" OR WS-BLOCK-NAME = "cave_air" OR WS-BLOCK-NAME = "void_air"
             CALL "PARTICLE-RANDOM" USING WS-R
             CALL "PARTICLE-RANDOM" USING WS-R2
             COMPUTE WS-S = (0.5 / (WS-RATIO + 0.1)) * WS-R * WS-R2 + 0.3
*>           The entry: nextInt(total weight), then the walk through the list.
             CALL "PARTICLE-RANDOM" USING WS-R
             COMPUTE WS-V = FUNCTION INTEGER-PART(WS-R * PX-WEIGHT(WS-E))
             MOVE 0 TO WS-T
             PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > PX-ENTRIES(WS-E) OR WS-T > 0
                 SUBTRACT PX-E-WEIGHT(WS-E, WS-K) FROM WS-V
                 IF WS-V < 0
                     MOVE WS-K TO WS-T
                 END-IF
             END-PERFORM
             IF WS-T > 0
                 MOVE PX-E-TYPE(WS-E, WS-T) TO WS-TYPE
                 COMPUTE WS-X = PX-X(WS-E) + (WS-PX - PX-X(WS-E)) * PX-E-SCALING(WS-E, WS-T)
                 COMPUTE WS-Y = PX-Y(WS-E) + (WS-PY - PX-Y(WS-E)) * PX-E-SCALING(WS-E, WS-T)
                 COMPUTE WS-Z = PX-Z(WS-E) + (WS-PZ - PX-Z(WS-E)) * PX-E-SCALING(WS-E, WS-T)
                 COMPUTE WS-VX = WS-A(1) * WS-S * PX-E-SPEED(WS-E, WS-T)
                 COMPUTE WS-VY = WS-A(2) * WS-S * PX-E-SPEED(WS-E, WS-T)
                 COMPUTE WS-VZ = WS-A(3) * WS-S * PX-E-SPEED(WS-E, WS-T)
                 CALL "PARTICLE-ADD" USING CLIENT-STATE WS-TYPE WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ
             END-IF
         END-IF
     END-PERFORM
     MOVE 0 TO PX-COUNT
     GOBACK.
 END PROGRAM EXPLOSION-TICK.
