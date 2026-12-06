*> The tracking emitters of the live client (CC-0101; docs/protocol/42-particles-1-shared-model-engine.md sections 5.5 and 5.7,
*> 17-tools-weapons-and-combat.md section 4.2a, 42-particles-7 row 6.45, 05a 0x02 Animate): the Animate packet's critical hit (action 1, crit)
*> and magic critical hit (action 2, enchanted_hit) make a tracking emitter on the packet's entity; an emitter makes up to 16 particles when it is
*> created and at each of its next two ticks, through the normal particle entry (PARTICLE-ADD). The emitter itself is the library's
*> (PENG-EMITTER-NEW, PENG-EMITTER-TICK); the emitters are the rows of PT-STORE (CLPSTORE.cpy).
*> Not done: action 0 (wake up); the velocity draws of the emitter's own base constructor (its velocity is not used).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TRACK-ENTITY-PLACE.
*> USING CLIENT-STATE, entity id, place (x, y, z, width, height: 5 FLOAT-LONG), found out (0/1): the position and the bounding box of the entity
*> of the replica, or of the client's own player (width 0.6, height 1.8); the place is left as it is when the id is unknown.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-ENT.
    05 L-EX                FLOAT-LONG.
    05 L-EY                FLOAT-LONG.
    05 L-EZ                FLOAT-LONG.
    05 L-EW                FLOAT-LONG.
    05 L-EH                FLOAT-LONG.
 01 L-FOUND                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-ENT L-FOUND.
     MOVE 0 TO L-FOUND
     IF L-ID = PL-ENTITY-ID
         MOVE 1 TO L-FOUND
         MOVE PL-X TO L-EX
         MOVE PL-Y TO L-EY
         MOVE PL-Z TO L-EZ
         MOVE 0.6 TO L-EW
         MOVE 1.8 TO L-EH
         GOBACK
     END-IF
     CALL "ENTITY-FIND" USING CLIENT-STATE L-ID WS-ROW
     IF WS-ROW > 0
         MOVE 1 TO L-FOUND
         MOVE EN-X(WS-ROW) TO L-EX
         MOVE EN-Y(WS-ROW) TO L-EY
         MOVE EN-Z(WS-ROW) TO L-EZ
         COMPUTE L-EW = EN-BOX-HALF(WS-ROW) * 2
         MOVE EN-BOX-HEIGHT(WS-ROW) TO L-EH
     END-IF
     GOBACK.
 END PROGRAM TRACK-ENTITY-PLACE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TRACK-EMITTER-SPAWN.
*> USING CLIENT-STATE, particle type, the spawns of one emitter tick (count, then per spawn x, y, z, vx, vy, vz): each through the normal entry.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 01 WS-ONE-SPAWN.
    05 WS-PX               FLOAT-LONG.
    05 WS-PY               FLOAT-LONG.
    05 WS-PZ               FLOAT-LONG.
    05 WS-VX               FLOAT-LONG.
    05 WS-VY               FLOAT-LONG.
    05 WS-VZ               FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-TYPE                 BINARY-LONG.
 01 L-SPAWNS.
    05 L-SP-COUNT          BINARY-LONG.
    05 L-SPAWN             OCCURS 16 TIMES.
       10 L-SP             FLOAT-LONG OCCURS 6 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-TYPE L-SPAWNS.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > L-SP-COUNT
         MOVE L-SPAWN(WS-I) TO WS-ONE-SPAWN
         CALL "PARTICLE-ADD" USING CLIENT-STATE L-TYPE WS-PX WS-PY WS-PZ WS-VX WS-VY WS-VZ
     END-PERFORM
     GOBACK.
 END PROGRAM TRACK-EMITTER-SPAWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TRACK-EMITTER-NEW.
*> USING CLIENT-STATE, entity id, particle type: createTrackingEmitter(entity, particle) with the default lifetime 3 (42-1 section 5.7): nothing
*> for an entity the client does not have; else the emitter is made at the entity, ticks once (its first batch of up to 16 particles) and is kept
*> for its next ticks (64 emitters at most, a bound of this implementation: a further one makes its first batch only).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLPSTORE.
 01 WS-ENT.
    05 WS-EX               FLOAT-LONG.
    05 WS-EY               FLOAT-LONG.
    05 WS-EZ               FLOAT-LONG.
    05 WS-EW               FLOAT-LONG.
    05 WS-EH               FLOAT-LONG.
 01 WS-EM.
    05 WS-EM-X             FLOAT-LONG.
    05 WS-EM-Y             FLOAT-LONG.
    05 WS-EM-Z             FLOAT-LONG.
    05 WS-EM-LIFE          BINARY-LONG.
    05 WS-EM-LIFETIME      BINARY-LONG.
    05 WS-EM-REMOVED       BINARY-LONG.
 01 WS-DRAWS.
    05 WS-DRAW             FLOAT-LONG OCCURS 48 TIMES.
 01 WS-SPAWNS.
    05 WS-SP-COUNT         BINARY-LONG.
    05 WS-SPAWN            OCCURS 16 TIMES.
       10 WS-SP            FLOAT-LONG OCCURS 6 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-TYPE.
     INITIALIZE WS-ENT
     CALL "TRACK-ENTITY-PLACE" USING CLIENT-STATE L-ID WS-ENT WS-FOUND
     IF WS-FOUND = 0
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 48
         CALL "PARTICLE-RANDOM" USING WS-DRAW(WS-I)
     END-PERFORM
     CALL "PENG-EMITTER-NEW" USING WS-ENT WS-EM WS-DRAWS WS-SPAWNS
     CALL "TRACK-EMITTER-SPAWN" USING CLIENT-STATE L-TYPE WS-SPAWNS
     IF PT-COUNT < PT-MAX
         ADD 1 TO PT-COUNT
         MOVE L-ID TO PT-ENTITY(PT-COUNT)
         MOVE L-TYPE TO PT-TYPE(PT-COUNT)
         MOVE WS-ENT TO PT-ENT(PT-COUNT)
         MOVE WS-EM TO PT-EM(PT-COUNT)
     END-IF
     GOBACK.
 END PROGRAM TRACK-EMITTER-NEW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TRACK-EMITTERS-TICK.
*> USING CLIENT-STATE: step 2 of the particle engine tick (42-1 section 5.5), called by PARTICLES-TICK after the groups and before the add queue
*> is drained: every emitter in queue order makes one batch at its entity's place now (the place last seen when the client no longer has the
*> entity), then the emitters whose life reached their lifetime leave the queue.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLPSTORE.
 01 WS-ENT.
    05 WS-EX               FLOAT-LONG.
    05 WS-EY               FLOAT-LONG.
    05 WS-EZ               FLOAT-LONG.
    05 WS-EW               FLOAT-LONG.
    05 WS-EH               FLOAT-LONG.
 01 WS-EM.
    05 WS-EM-X             FLOAT-LONG.
    05 WS-EM-Y             FLOAT-LONG.
    05 WS-EM-Z             FLOAT-LONG.
    05 WS-EM-LIFE          BINARY-LONG.
    05 WS-EM-LIFETIME      BINARY-LONG.
    05 WS-EM-REMOVED       BINARY-LONG.
 01 WS-DRAWS.
    05 WS-DRAW             FLOAT-LONG OCCURS 48 TIMES.
 01 WS-SPAWNS.
    05 WS-SP-COUNT         BINARY-LONG.
    05 WS-SPAWN            OCCURS 16 TIMES.
       10 WS-SP            FLOAT-LONG OCCURS 6 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-KEPT                BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO WS-KEPT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PT-COUNT
         MOVE PT-ENT(WS-I) TO WS-ENT
         MOVE PT-EM(WS-I) TO WS-EM
         MOVE PT-TYPE(WS-I) TO WS-TYPE
         CALL "TRACK-ENTITY-PLACE" USING CLIENT-STATE PT-ENTITY(WS-I) WS-ENT WS-FOUND
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 48
             CALL "PARTICLE-RANDOM" USING WS-DRAW(WS-J)
         END-PERFORM
         CALL "PENG-EMITTER-TICK" USING WS-ENT WS-EM WS-DRAWS WS-SPAWNS
         CALL "TRACK-EMITTER-SPAWN" USING CLIENT-STATE WS-TYPE WS-SPAWNS
         IF WS-EM-REMOVED = 0
             ADD 1 TO WS-KEPT
             MOVE PT-ENTITY(WS-I) TO PT-ENTITY(WS-KEPT)
             MOVE WS-TYPE TO PT-TYPE(WS-KEPT)
             MOVE WS-ENT TO PT-ENT(WS-KEPT)
             MOVE WS-EM TO PT-EM(WS-KEPT)
         END-IF
     END-PERFORM
     MOVE WS-KEPT TO PT-COUNT
     GOBACK.
 END PROGRAM TRACK-EMITTERS-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ANIMATE-READ.
*> USING CLIENT-STATE, packet (PROTO-PACKET reader): Animate 0x02 (05a): entity id (VarInt), action (UByte). Action 1 makes a tracking emitter of
*> crit (13) on the entity, action 2 one of enchanted_hit (25) (17 section 4.2a); any other action, a short packet and an entity the client does
*> not have do nothing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ID                  BINARY-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-GET-UBYTE" USING PB-BUFFER WS-ACTION
     IF PB-ERROR = 1
         GOBACK
     END-IF
     EVALUATE WS-ACTION
         WHEN 1
             MOVE 13 TO WS-TYPE
         WHEN 2
             MOVE 25 TO WS-TYPE
         WHEN OTHER
             GOBACK
     END-EVALUATE
     CALL "TRACK-EMITTER-NEW" USING CLIENT-STATE WS-ID WS-TYPE
     GOBACK.
 END PROGRAM ANIMATE-READ.
