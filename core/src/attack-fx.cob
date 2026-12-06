*> The visual effects of a player's melee attack that the server sends (docs/protocol/17-tools-weapons-and-combat.md section 4.2a; CC-0100, CC-0101):
*> the sweep_attack particle of a sweep attack (42-particles-7 section 1.4, Player.doSweepAttack) and the Animate packets (05a 0x02) of the critical
*> hit and the magic critical hit. The damage indicator of the same section is PARTICLE-DAMAGE-INDICATOR (particles-send.cob). COMBAT-ATTACK
*> (combat.cob) calls these after a hit that hurt. The attack sounds of section 4.2a are not sent.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ATTACK-SWEEP-PARTICLE.
*> USING player row (the attacker P): one sweep_attack (77) emission, count 0, speed 0, no flags, default randomisation, at (P.x + a, P.y + half P's
*> height, P.z + b) with spread (a, 0, b); r = yaw in degrees x 0.017453292 as a 32-bit float product, a = -sin(r), b = cos(r) with the table sine
*> and cosine (10 section 16.3). The height is the operator's (1.8), as PARTICLE-HIT-PLAYER takes it.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CITEMS.
 01 WS-TYPE                BINARY-LONG VALUE 77.
 01 WS-NO-OPTION           BINARY-LONG VALUE -1.
 01 WS-OVERRIDE            BINARY-LONG VALUE 0.
 01 WS-ALWAYS              BINARY-LONG VALUE 0.
 01 WS-RANDOM              BINARY-LONG VALUE 0.
 01 WS-COUNT               BINARY-LONG VALUE 0.
 01 WS-FACTOR              FLOAT-SHORT VALUE 0.017453292.
 01 WS-R32                 FLOAT-SHORT.
 01 WS-R                   FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-SPREAD-TABLE.
    05 WS-SPREAD           FLOAT-SHORT OCCURS 6 TIMES.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     COMPUTE WS-R32 = PL-YAW(L-ROW) * WS-FACTOR
     MOVE WS-R32 TO WS-R
     CALL STATIC "cc_f64_sin_tab" USING BY REFERENCE WS-R WS-SIN
     CALL STATIC "cc_f64_cos_tab" USING BY REFERENCE WS-R WS-COS
     COMPUTE WS-X = PL-X(L-ROW) - WS-SIN
     COMPUTE WS-Y = PL-Y(L-ROW) + ET-HEIGHT-MILLI(CR-OPERATOR + 1) / 2000
     COMPUTE WS-Z = PL-Z(L-ROW) + WS-COS
     INITIALIZE WS-SPREAD-TABLE
     COMPUTE WS-SPREAD(1) = 0 - WS-SIN
     MOVE WS-COS TO WS-SPREAD(3)
     CALL "PARTICLE-SEND" USING PL-DIM(L-ROW) WS-TYPE WS-NO-OPTION WS-OVERRIDE WS-ALWAYS WS-X WS-Y WS-Z
         WS-SPREAD-TABLE WS-COUNT WS-RANDOM
     GOBACK.
 END PROGRAM ATTACK-SWEEP-PARTICLE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ATTACK-ANIMATE.
*> USING player row (the attacker P), entity id of the target T, action (1 critical hit, 2 magic critical hit): Animate (0x02: VarInt entity id,
*> UByte action) with T's id to every player whose client has P and to P itself (sendToTrackingPlayersAndSelf of P).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 16.
 01 WS-PACKET-ID           BINARY-LONG VALUE 2.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-ENTITY              BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-TARGET-ID            BINARY-LONG.
 01 L-ACTION               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-TARGET-ID L-ACTION.
     MOVE PL-ENTITY-ROW(L-ROW) TO WS-ENTITY
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-TARGET-ID
     CALL "PB-PUT-UBYTE" USING PB-BUFFER L-ACTION
     PERFORM VARYING WS-PLAYER FROM 1 BY 1 UNTIL WS-PLAYER > CORE-MAX-PLAYERS
         IF PL-USED(WS-PLAYER) = 1 AND (WS-PLAYER = L-ROW OR VW-SEEN(WS-PLAYER)(WS-ENTITY:1) = "1")
             CALL "CORE-SEND" USING PL-CONN(WS-PLAYER) PB-BUFFER
         END-IF
     END-PERFORM
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM ATTACK-ANIMATE.
