*> The arm pose facts a standard mob sends to its viewers (CC-0117, CC-0118): the aggressive bit of the mob flags (Set Entity Data index 15, bit 4; docs/protocol/18 section 1.4,
*> 54 section 2.3), the "is using an item" bit of the living flags (index 8, bit 1; 58 section 2.1) and the swing of a melee attack (Swing Animation 0x7B; 54 section 2.1).
*> State: PN-RAISE, PN-AGGR and PN-USING of P49NSTATE.cpy.
*>
*>   MOB-ARMS-ZOMBIE USING table row, flag out: 1 for a mob whose melee goal is the zombie attack goal (zombie, husk, zombie villager: 20 section 4; zombified piglin: 21).
*>   MOB-ARMS-GET USING tracker row, aggressive out, using out: the two bits as last sent (0 for a row that never had one).
*>   MOB-ARMS-FLAGS-SEND USING tracker row: the mob flags byte (1 no AI, 2 left-handed, 4 aggressive) to the viewers of the row.
*>   MOB-ARMS-USE-SEND USING tracker row: the living flags byte (1 while the mob uses the item of its main hand, else 0) to the viewers of the row.
*>   MOB-ARMS-TICK USING tracker row, table row: one tick of the two goals that drive the bits, after the mob's attack of the tick.
*>     Bow goal (18 RangedBowAttackGoal, 20 section 5; a bow mob with a bow in its hand): aggressive while it has a target; using from the tick it starts to draw (EN-DRAW)
*>     to the tick it shoots or stops.
*>     Zombie attack goal (18 ZombieAttackGoal): raiseArmTicks counts the ticks with a target; aggressive while it is 5 or more and the attack timer (EN-COOLDOWN) is below
*>     half the interval (ZOMBIE-ARMS); no target clears both.
*>     A change is sent: aggressive before using when it rises, after it when it falls.
*>   MOB-ARMS-PAIR USING tracker row: what a new viewer needs: the mob flags of an aggressive mob and the living flags of a mob that uses its item (a client assumes 0).
*>   MOB-ARMS-SWING USING tracker row, table row: the swing of the main hand at a melee attack of a zombie attack goal mob (Mob.swingForAttack: the default animation,
*>     whack, 6 ticks); a mob that holds a spear (EN-HAND 2 or 15) sends none here.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-ZOMBIE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY STDMOBS.
 LINKAGE SECTION.
 01 L-M                    BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-M L-FLAG.
     MOVE 0 TO L-FLAG
     IF SM-KEY(L-M) = "zombie" OR "husk" OR "zombie_villager" OR "zombified_piglin"
         MOVE 1 TO L-FLAG
     END-IF
     GOBACK.
 END PROGRAM MOB-ARMS-ZOMBIE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-GET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY P49NSTATE.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-AGGR                 BINARY-LONG.
 01 L-USING                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-AGGR L-USING.
     MOVE 0 TO L-AGGR L-USING
     IF PN-ID(L-ROW) = EN-ID(L-ROW)
         MOVE PN-AGGR(L-ROW) TO L-AGGR
         MOVE PN-USING(L-ROW) TO L-USING
     END-IF
     GOBACK.
 END PROGRAM MOB-ARMS-GET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-FLAGS-SEND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-PACKET-ID           BINARY-LONG VALUE 101.
 01 WS-AGGR                BINARY-LONG.
 01 WS-USING               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "MOB-ARMS-GET" USING L-ROW WS-AGGR WS-USING
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER EN-ID(L-ROW)
     INITIALIZE PB-METADATA-ENTRY
     MOVE 15 TO PB-MD-INDEX
     MOVE PB-MDS-BYTE TO PB-MD-SERIALIZER
     COMPUTE PB-MD-INT = EN-NO-AI(L-ROW) + 2 * EN-LEFTY(L-ROW) + 4 * WS-AGGR
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     MOVE PB-MD-END TO PB-MD-INDEX
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     CALL "HEALTH-VIEWERS-SEND" USING L-ROW PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM MOB-ARMS-FLAGS-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-USE-SEND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-PACKET-ID           BINARY-LONG VALUE 101.
 01 WS-AGGR                BINARY-LONG.
 01 WS-USING               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "MOB-ARMS-GET" USING L-ROW WS-AGGR WS-USING
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER EN-ID(L-ROW)
     INITIALIZE PB-METADATA-ENTRY
     MOVE 8 TO PB-MD-INDEX
     MOVE PB-MDS-BYTE TO PB-MD-SERIALIZER
     MOVE WS-USING TO PB-MD-INT
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     MOVE PB-MD-END TO PB-MD-INDEX
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     CALL "HEALTH-VIEWERS-SEND" USING L-ROW PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM MOB-ARMS-USE-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-TICK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY STDMOBS.
 COPY P49NSTATE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-AGGR                BINARY-LONG.
 01 WS-USING               BINARY-LONG.
 01 WS-WAS-AGGR            BINARY-LONG.
 01 WS-ZOMBIE              BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-M                    BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-M.
     MOVE L-ROW TO WS-ROW
     MOVE 0 TO WS-AGGR WS-USING
     CALL "MOB-ARMS-ZOMBIE" USING L-M WS-ZOMBIE
     IF SM-RANGED(L-M) NOT = 1 AND WS-ZOMBIE = 0
         GOBACK
     END-IF
     CALL "PN-ROW-OPEN" USING WS-ROW
     IF SM-RANGED(L-M) = 1 AND EN-HAND(WS-ROW) = 4 AND EN-TARGET(WS-ROW) > 0
         MOVE 1 TO WS-AGGR
         IF EN-DRAW(WS-ROW) > 0
             MOVE 1 TO WS-USING
         END-IF
     END-IF
     IF WS-ZOMBIE = 1
         IF EN-TARGET(WS-ROW) > 0
             ADD 1 TO PN-RAISE(WS-ROW)
             CALL "ZOMBIE-ARMS" USING PN-RAISE(WS-ROW) EN-COOLDOWN(WS-ROW) WS-AGGR
         ELSE
             MOVE 0 TO PN-RAISE(WS-ROW)
         END-IF
     END-IF
     MOVE PN-AGGR(WS-ROW) TO WS-WAS-AGGR
     MOVE WS-AGGR TO PN-AGGR(WS-ROW)
     IF WS-AGGR = 1 AND WS-WAS-AGGR = 0
         CALL "MOB-ARMS-FLAGS-SEND" USING WS-ROW
     END-IF
     IF WS-USING NOT = PN-USING(WS-ROW)
         MOVE WS-USING TO PN-USING(WS-ROW)
         CALL "MOB-ARMS-USE-SEND" USING WS-ROW
     END-IF
     IF WS-AGGR = 0 AND WS-WAS-AGGR = 1
         CALL "MOB-ARMS-FLAGS-SEND" USING WS-ROW
     END-IF
     GOBACK.
 END PROGRAM MOB-ARMS-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-PAIR.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-AGGR                BINARY-LONG.
 01 WS-USING               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "MOB-ARMS-GET" USING L-ROW WS-AGGR WS-USING
     IF WS-AGGR = 1
         CALL "MOB-ARMS-FLAGS-SEND" USING L-ROW
     END-IF
     IF WS-USING = 1
         CALL "MOB-ARMS-USE-SEND" USING L-ROW
     END-IF
     GOBACK.
 END PROGRAM MOB-ARMS-PAIR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-ARMS-SWING.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-PACKET-ID           BINARY-LONG VALUE 123.
 01 WS-MAIN-HAND           BINARY-LONG VALUE 0.
 01 WS-WHACK               BINARY-LONG VALUE 1.
 01 WS-DURATION            BINARY-LONG VALUE 6.
 01 WS-ZOMBIE              BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-M                    BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-M.
     CALL "MOB-ARMS-ZOMBIE" USING L-M WS-ZOMBIE
     IF WS-ZOMBIE = 0 OR EN-HAND(L-ROW) = 2 OR EN-HAND(L-ROW) = 15
         GOBACK
     END-IF
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER EN-ID(L-ROW)
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-MAIN-HAND
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-WHACK
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-DURATION
     CALL "HEALTH-VIEWERS-SEND" USING L-ROW PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM MOB-ARMS-SWING.
