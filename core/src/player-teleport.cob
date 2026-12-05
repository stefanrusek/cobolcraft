*> Teleports of a player and their confirmation (docs/protocol/59 section 13.2; 05c "Accept Teleportation", "Client Tick End";
*> specs/003-vanilla-movement/contracts/player-motion-wire.md; state in PLMOTION.cpy PA-KNOWN-*, PA-MOVED, PA-AWAIT-* and the
*> connection's CN-TELEPORT-ID and CN-TELEPORT-ACKED).
*>   PLAYER-POSITION-BUILD USING teleport id, x, y, z, vx, vy, vz (FLOAT-LONG), yaw, pitch (FLOAT-SHORT), flags, PB-BUFFER
*>     Player Position 0x49 (05b): the change and the relative flags as given.
*>   PLAYER-TELEPORT USING player row, x, y, z, vx, vy, vz, yaw, pitch, flags      the one teleport entry
*>   PLAYER-TELEPORT-HERE USING player row       an absolute teleport to the row's position and rotation, zero velocity
*>   PLAYER-TELEPORT-RESEND USING player row     the re-send of an unconfirmed teleport, on a movement packet
*>   PLAYER-TELEPORT-ANSWER USING connection id, PLAY-SERVERBOUND      Accept Teleportation
*>   PLAYER-TICK-END USING player row            Client Tick End: the known movement
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-POSITION-BUILD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKET-ID           BINARY-LONG VALUE 73.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-TELEPORT-ID          BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-VX                   FLOAT-LONG.
 01 L-VY                   FLOAT-LONG.
 01 L-VZ                   FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 01 L-PITCH                FLOAT-SHORT.
 01 L-FLAGS                BINARY-LONG.
 PROCEDURE DIVISION USING L-TELEPORT-ID L-X L-Y L-Z L-VX L-VY L-VZ L-YAW L-PITCH L-FLAGS PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-TELEPORT-ID
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Z
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-VX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-VY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-VZ
     CALL "PB-PUT-FLOAT" USING PB-BUFFER L-YAW
     CALL "PB-PUT-FLOAT" USING PB-BUFFER L-PITCH
     CALL "PB-PUT-INT" USING PB-BUFFER L-FLAGS
     GOBACK.
 END PROGRAM PLAYER-POSITION-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-TELEPORT.
*> USING player row (BINARY-LONG), x, y, z, vx, vy, vz (FLOAT-LONG), yaw, pitch (FLOAT-SHORT), relative flags (BINARY-LONG; 05b
*> TeleportFlags: 0x001 X, 0x002 Y, 0x004 Z, 0x008 Y_ROT, 0x010 X_ROT, 0x020 DELTA_X, 0x040 DELTA_Y, 0x080 DELTA_Z, 0x100
*> ROTATE_DELTA): the one teleport entry (59 section 13.2, "What the server does with its own record"). The row's position and
*> rotation are the old values and the known movement the old velocity: a flagged position axis or angle is the old value plus the
*> packet's, an unflagged one the packet's; the pitch is clamped to -90 to 90; with ROTATE_DELTA the known movement is first
*> rotated about x by old pitch - new pitch and about y by old yaw - new yaw (table sine and cosine); the server velocity becomes
*> the delta plus the known movement on a flagged DELTA axis and the delta alone elsewhere. The movement records of the tick are
*> cleared, the teleport id advances (2147483647 is followed by 0), the new position is awaited from this tick on, and Player
*> Position carries the change and the flags as given. The ground flag and the fall distance are not written.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 128.
 01 WS-CONN                BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PITCH               FLOAT-SHORT.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-BITS                BINARY-LONG.
 01 WS-BIT                 BINARY-LONG OCCURS 9 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-NX                  FLOAT-LONG.
 01 WS-NY                  FLOAT-LONG.
 01 WS-NZ                  FLOAT-LONG.
 01 WS-NYAW                FLOAT-SHORT.
 01 WS-NPITCH              FLOAT-SHORT.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OY                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-MOVED               BINARY-LONG.
 01 WS-ON-GROUND           BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-VX                   FLOAT-LONG.
 01 L-VY                   FLOAT-LONG.
 01 L-VZ                   FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 01 L-PITCH                FLOAT-SHORT.
 01 L-FLAGS                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-VX L-VY L-VZ L-YAW L-PITCH L-FLAGS.
     MOVE L-X TO WS-X
     MOVE L-Y TO WS-Y
     MOVE L-Z TO WS-Z
     MOVE L-VX TO WS-VX
     MOVE L-VY TO WS-VY
     MOVE L-VZ TO WS-VZ
     MOVE L-YAW TO WS-YAW
     MOVE L-PITCH TO WS-PITCH
     MOVE L-FLAGS TO WS-FLAGS
     MOVE WS-FLAGS TO WS-BITS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
         MOVE FUNCTION MOD(WS-BITS, 2) TO WS-BIT(WS-I)
         DIVIDE WS-BITS BY 2 GIVING WS-BITS
     END-PERFORM
     MOVE WS-X TO WS-NX
     MOVE WS-Y TO WS-NY
     MOVE WS-Z TO WS-NZ
     MOVE WS-YAW TO WS-NYAW
     MOVE WS-PITCH TO WS-NPITCH
     IF WS-BIT(1) = 1
         ADD PL-X(L-ROW) TO WS-NX
     END-IF
     IF WS-BIT(2) = 1
         ADD PL-Y(L-ROW) TO WS-NY
     END-IF
     IF WS-BIT(3) = 1
         ADD PL-Z(L-ROW) TO WS-NZ
     END-IF
     IF WS-BIT(4) = 1
         COMPUTE WS-NYAW = WS-YAW + PL-YAW(L-ROW)
     END-IF
     IF WS-BIT(5) = 1
         COMPUTE WS-NPITCH = WS-PITCH + PL-PITCH(L-ROW)
     END-IF
     COMPUTE WS-NPITCH = FUNCTION MAX(-90, FUNCTION MIN(90, WS-NPITCH))
*>   The old velocity is the known movement, rotated with ROTATE_DELTA.
     MOVE PA-KNOWN-X(L-ROW) TO WS-OX
     MOVE PA-KNOWN-Y(L-ROW) TO WS-OY
     MOVE PA-KNOWN-Z(L-ROW) TO WS-OZ
     IF WS-BIT(9) = 1
         COMPUTE WS-ANGLE = PL-PITCH(L-ROW) - WS-NPITCH
         CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
         COMPUTE WS-T = WS-OY * WS-COS + WS-OZ * WS-SIN
         COMPUTE WS-OZ = WS-OZ * WS-COS - WS-OY * WS-SIN
         MOVE WS-T TO WS-OY
         COMPUTE WS-ANGLE = PL-YAW(L-ROW) - WS-NYAW
         CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
         COMPUTE WS-T = WS-OX * WS-COS + WS-OZ * WS-SIN
         COMPUTE WS-OZ = WS-OZ * WS-COS - WS-OX * WS-SIN
         MOVE WS-T TO WS-OX
     END-IF
     MOVE WS-VX TO PM-VX(L-ROW)
     MOVE WS-VY TO PM-VY(L-ROW)
     MOVE WS-VZ TO PM-VZ(L-ROW)
     IF WS-BIT(6) = 1
         ADD WS-OX TO PM-VX(L-ROW)
     END-IF
     IF WS-BIT(7) = 1
         ADD WS-OY TO PM-VY(L-ROW)
     END-IF
     IF WS-BIT(8) = 1
         ADD WS-OZ TO PM-VZ(L-ROW)
     END-IF
     MOVE 0 TO WS-MOVED
     IF WS-NX NOT = PL-X(L-ROW) OR WS-NY NOT = PL-Y(L-ROW) OR WS-NZ NOT = PL-Z(L-ROW)
             OR WS-NYAW NOT = PL-YAW(L-ROW) OR WS-NPITCH NOT = PL-PITCH(L-ROW)
         MOVE 1 TO WS-MOVED
     END-IF
     MOVE WS-NX TO PL-X(L-ROW) PA-AWAIT-X(L-ROW)
     MOVE WS-NY TO PL-Y(L-ROW) PA-AWAIT-Y(L-ROW)
     MOVE WS-NZ TO PL-Z(L-ROW) PA-AWAIT-Z(L-ROW)
     MOVE WS-NYAW TO PL-YAW(L-ROW)
     MOVE WS-NPITCH TO PL-PITCH(L-ROW)
     MOVE 0 TO PM-REC-COUNT(L-ROW)
     MOVE CW-TICKS TO PA-AWAIT-TICK(L-ROW)
     MOVE PL-CONN(L-ROW) TO WS-CONN
     IF CN-TELEPORT-ID(WS-CONN) = 2147483647
         MOVE 0 TO CN-TELEPORT-ID(WS-CONN)
     ELSE
         ADD 1 TO CN-TELEPORT-ID(WS-CONN)
     END-IF
     MOVE 0 TO CN-TELEPORT-ACKED(WS-CONN)
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PLAYER-POSITION-BUILD" USING CN-TELEPORT-ID(WS-CONN) WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS PB-BUFFER
     CALL "CORE-SEND" USING WS-CONN PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
*>   A change of the row's place is shown to the players who see it.
     IF WS-MOVED = 1 AND PL-ENTITY-ROW(L-ROW) > 0
         MOVE PL-ON-GROUND(L-ROW) TO WS-ON-GROUND
         CALL "ENTITY-MOVE" USING PL-ENTITY-ROW(L-ROW) PL-X(L-ROW) PL-Y(L-ROW) PL-Z(L-ROW) PL-YAW(L-ROW) PL-PITCH(L-ROW) WS-ON-GROUND
     END-IF
     GOBACK.
 END PROGRAM PLAYER-TELEPORT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-TELEPORT-HERE.
*> USING player row: an absolute teleport (flags 0, zero velocity) to the position and rotation the row has: the form of a join, a
*> command, a portal and a correction, whose caller has written the row.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG VALUE 0.
 01 WS-VY                  FLOAT-LONG VALUE 0.
 01 WS-VZ                  FLOAT-LONG VALUE 0.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PITCH               FLOAT-SHORT.
 01 WS-FLAGS               BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE PL-X(L-ROW) TO WS-X
     MOVE PL-Y(L-ROW) TO WS-Y
     MOVE PL-Z(L-ROW) TO WS-Z
     MOVE PL-YAW(L-ROW) TO WS-YAW
     MOVE PL-PITCH(L-ROW) TO WS-PITCH
     CALL "PLAYER-TELEPORT" USING L-ROW WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS
     GOBACK.
 END PROGRAM PLAYER-TELEPORT-HERE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-TELEPORT-RESEND.
*> USING player row: called for a movement packet (Move Player, Move Vehicle) while the player's teleport is unconfirmed (59
*> section 13.2): strictly more than 20 server ticks after the teleport was sent or last re-sent, a new teleport with a new id is
*> sent: absolute, to the awaited position with the server's current yaw and pitch, zero velocity.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG VALUE 0.
 01 WS-VY                  FLOAT-LONG VALUE 0.
 01 WS-VZ                  FLOAT-LONG VALUE 0.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PITCH               FLOAT-SHORT.
 01 WS-FLAGS               BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF CW-TICKS - PA-AWAIT-TICK(L-ROW) > 20
         MOVE PA-AWAIT-X(L-ROW) TO WS-X
         MOVE PA-AWAIT-Y(L-ROW) TO WS-Y
         MOVE PA-AWAIT-Z(L-ROW) TO WS-Z
         MOVE PL-YAW(L-ROW) TO WS-YAW
         MOVE PL-PITCH(L-ROW) TO WS-PITCH
         CALL "PLAYER-TELEPORT" USING L-ROW WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS
     END-IF
     GOBACK.
 END PROGRAM PLAYER-TELEPORT-RESEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-TELEPORT-ANSWER.
*> USING connection id, PLAY-SERVERBOUND (the decoded Accept Teleportation): the answer counts only with the newest id and only
*> while a teleport is awaited (59 section 13.2; 05c); any other is ignored (Minecraft's disconnect for a repeated or non-finite
*> answer is not built: plan, CC-0060). On a match the player is put at the awaited position, the teleport is confirmed, and the
*> answer's position and rotation are handled as a Move Player Pos Rot with the on-ground and horizontal-collision flags false.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 01 WS-ROW                 BINARY-LONG.
 01 WS-POS-ROT             BINARY-LONG VALUE 31.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY PLAYPKT.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ID PLAY-SERVERBOUND.
     IF CN-TELEPORT-ACKED(L-ID) NOT = 0 OR PSB-TELEPORT-ID NOT = CN-TELEPORT-ID(L-ID)
         GOBACK
     END-IF
     MOVE CN-PLAYER(L-ID) TO WS-ROW
     MOVE 1 TO CN-TELEPORT-ACKED(L-ID)
     MOVE PA-AWAIT-X(WS-ROW) TO PL-X(WS-ROW)
     MOVE PA-AWAIT-Y(WS-ROW) TO PL-Y(WS-ROW)
     MOVE PA-AWAIT-Z(WS-ROW) TO PL-Z(WS-ROW)
     MOVE 0 TO PSB-FLAGS
*>   An answer at the awaited position itself is a movement without displacement: its rotation is taken, the ground flags are
*>   false and the known movement is zero; the world is not read for it (the answer to the join's teleport arrives before the
*>   player's chunks are built).
     IF PSB-X = PL-X(WS-ROW) AND PSB-Y = PL-Y(WS-ROW) AND PSB-Z = PL-Z(WS-ROW)
         MOVE PSB-YAW TO PL-YAW(WS-ROW)
         MOVE PSB-PITCH TO PL-PITCH(WS-ROW)
         MOVE 0 TO PL-ON-GROUND(WS-ROW) PM-ON-GROUND(WS-ROW)
         MOVE 0 TO PA-KNOWN-X(WS-ROW) PA-KNOWN-Y(WS-ROW) PA-KNOWN-Z(WS-ROW)
         MOVE 1 TO PA-MOVED(WS-ROW)
         IF PL-ENTITY-ROW(WS-ROW) > 0
             CALL "ENTITY-MOVE" USING PL-ENTITY-ROW(WS-ROW) PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW) PL-YAW(WS-ROW) PL-PITCH(WS-ROW) WS-ZERO
         END-IF
         GOBACK
     END-IF
     CALL "MOVE-PLAYER" USING L-ID WS-POS-ROT PLAY-SERVERBOUND
     GOBACK.
 END PROGRAM PLAYER-TELEPORT-ANSWER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-TICK-END.
*> USING player row: Client Tick End (05c 0x0D; 59 section 13.2): the known movement is zeroed when no movement packet was
*> accepted since the previous Client Tick End.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PLMOTION.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF PA-MOVED(L-ROW) = 0
         MOVE 0 TO PA-KNOWN-X(L-ROW) PA-KNOWN-Y(L-ROW) PA-KNOWN-Z(L-ROW)
     END-IF
     MOVE 0 TO PA-MOVED(L-ROW)
     GOBACK.
 END PROGRAM PLAYER-TICK-END.
