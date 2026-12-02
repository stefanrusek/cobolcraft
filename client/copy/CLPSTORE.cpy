*> The live particle store (client/src/particles-live.cob). One EXTERNAL block per process, owned by the
*> particle programs and not part of CLIENT-STATE: the library's ENGINE record (CLENG.cpy, about 800 KB: four
*> groups of 16384 handles, the add queue, the emitter queue) is far too large to sit inside the client
*> state that every program receives by reference. A particle handle of the engine is its slot number in
*> PQ-SLOT. PQ-DATA holds the PCL record of CLPCL.cpy byte for byte (240 bytes; the field is 256 so a
*> larger record would be caught by the size test of test_particles_live). PQ-CLASS is the provider
*> class (1 heart, 2 crit, 3 poof and spit, 4 cloud and sneeze, 5 explosion, 6 sweep attack, 7 the smoke
*> family, 8 the falling leaves, 9 the explosion seed, which is in the engine's NO_RENDER group), PQ-TYPE the registry id of the particle type (42-1 section 2). PQ-EXTRA holds the PCLX record of CLPCLX.cpy (84 bytes) of a
*> class that keeps one (the falling leaves). PQ-LAST is the slot the last PARTICLE-SPAWN call filled, 0 when it made nothing. Two clients in one process share this store (the process owns one view of the world).
 78 PQ-MAX                  VALUE 2048.
 01 PQ-STORE EXTERNAL.
    05 PQ-LIVE              BINARY-LONG.
    05 PQ-LAST              BINARY-LONG.
    05 PQ-SLOT              OCCURS 2048 TIMES.
       10 PQ-USED           BINARY-LONG.
       10 PQ-CLASS          BINARY-LONG.
       10 PQ-TYPE           BINARY-LONG.
       10 PQ-DATA           PIC X(256).
       10 PQ-EXTRA          PIC X(96).
*> The client explosion tracker (42-particles-7 section 3.2; CC-0102; client/src/particles-explode.cob): the explosions of the Explode packets read since the
*> last client tick whose block particle list is not empty: centre, radius, block count and the weighted list (type, scaling, speed, weight; PX-WEIGHT their
*> sum). The bounds are this implementation's: 64 explosions between two ticks, the first 8 entries of a list; the options of an entry's particle are not kept.
 78 PX-MAX                  VALUE 64.
 78 PX-MAX-ENTRIES          VALUE 8.
 01 PX-STORE EXTERNAL.
    05 PX-COUNT             BINARY-LONG.
    05 PX-ROW               OCCURS 64 TIMES.
       10 PX-X              FLOAT-LONG.
       10 PX-Y              FLOAT-LONG.
       10 PX-Z              FLOAT-LONG.
       10 PX-RADIUS         FLOAT-LONG.
       10 PX-BLOCKS         BINARY-LONG.
       10 PX-ENTRIES        BINARY-LONG.
       10 PX-WEIGHT         BINARY-LONG.
       10 PX-ENTRY          OCCURS 8 TIMES.
          15 PX-E-TYPE      BINARY-LONG.
          15 PX-E-SCALING   FLOAT-LONG.
          15 PX-E-SPEED     FLOAT-LONG.
          15 PX-E-WEIGHT    BINARY-LONG.
*> The tracking emitters (42-particles-1 sections 5.5 and 5.7; CC-0101; client/src/particles-track.cob): the entity an emitter follows, its particle type, the
*> entity's place last seen (x, y, z, width, height) and the library's emitter record (PENG-EMITTER-NEW). The bound of 64 emitters is this implementation's.
 78 PT-MAX                  VALUE 64.
 01 PT-STORE EXTERNAL.
    05 PT-COUNT             BINARY-LONG.
    05 PT-ROW               OCCURS 64 TIMES.
       10 PT-ENTITY         BINARY-LONG.
       10 PT-TYPE           BINARY-LONG.
       10 PT-ENT.
          15 PT-ENT-V       FLOAT-LONG OCCURS 5 TIMES.
       10 PT-EM.
          15 PT-EM-V        FLOAT-LONG OCCURS 3 TIMES.
          15 PT-EM-N        BINARY-LONG OCCURS 3 TIMES.
 COPY CLENG REPLACING ==01 ENGINE.== BY ==01 ENGINE EXTERNAL.==.
