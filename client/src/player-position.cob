*> Player Position 0x49 for the local player (docs/protocol/59 section 13.2; 05b 0x49, TeleportFlags; specs/003-vanilla-movement
*> contracts/player-motion-wire.md section 1).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-POSITION-READ.
*> USING CLIENT-STATE, connection, packet (the PROTO-PACKET reader, after the packet id): the teleport id, the change (position,
*> velocity, yaw, pitch) and the relative flags (0x001 X, 0x002 Y, 0x004 Z, 0x008 Y_ROT, 0x010 X_ROT, 0x020 DELTA_X, 0x040
*> DELTA_Y, 0x080 DELTA_Z, 0x100 ROTATE_DELTA). In the packet phase, in this order:
*>   1. unless the player is a passenger: a flagged position axis or angle is the own value plus the packet's, an unflagged one
*>      the packet's; the pitch is clamped to -90 to 90; with ROTATE_DELTA the velocity is first rotated about x by old pitch -
*>      new pitch and about y by old yaw - new yaw (table sine and cosine); the velocity is the delta plus the (rotated) velocity
*>      on a flagged DELTA axis and the delta alone elsewhere. The position one tick ago (PL-OX, PL-OY, PL-OZ) goes through the
*>      same position rules from its own old values. onGround, the fall distance and sprint are not written.
*>   2. always: Accept Teleportation with the id and the position and rotation the player now has. The values last sent
*>      (PL-SENT-*) are not changed.
*>   3. always: a block break in progress is stopped (Player Action abort, the attack strength ticker reset).
*> The first position after a finished chunk batch also sends Player Loaded (05c 0x2C).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO REPLACING LEADING ==PB-== BY ==OUT-==.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-ID                  BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-YAW-F               FLOAT-SHORT.
 01 WS-PITCH-F             FLOAT-SHORT.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-BIT                 BINARY-LONG OCCURS 9 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-NYAW                FLOAT-SHORT.
 01 WS-NPITCH              FLOAT-SHORT.
 01 WS-OVX                 FLOAT-LONG.
 01 WS-OVY                 FLOAT-LONG.
 01 WS-OVZ                 FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-ABORT               BINARY-LONG VALUE 2.
 01 WS-LOADED-ID           BINARY-LONG VALUE 44.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 01 L-CONN                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CONN PB-BUFFER.
     IF WS-READY = 0
         CALL "PB-INIT" USING OUT-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-X
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Y
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Z
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-VX
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-VY
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-VZ
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-YAW-F
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-PITCH-F
     CALL "PB-GET-INT" USING PB-BUFFER WS-FLAGS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
         MOVE FUNCTION MOD(WS-FLAGS, 2) TO WS-BIT(WS-I)
         DIVIDE WS-FLAGS BY 2 GIVING WS-FLAGS
     END-PERFORM
     IF PL-VEHICLE < 0
         MOVE WS-YAW-F TO WS-NYAW
         MOVE WS-PITCH-F TO WS-NPITCH
         IF WS-BIT(4) = 1
             COMPUTE WS-NYAW = WS-YAW-F + PL-YAW
         END-IF
         IF WS-BIT(5) = 1
             COMPUTE WS-NPITCH = WS-PITCH-F + PL-PITCH
         END-IF
         COMPUTE WS-NPITCH = FUNCTION MAX(-90, FUNCTION MIN(90, WS-NPITCH))
         MOVE PL-VX TO WS-OVX
         MOVE PL-VY TO WS-OVY
         MOVE PL-VZ TO WS-OVZ
         IF WS-BIT(9) = 1
             COMPUTE WS-ANGLE = PL-PITCH - WS-NPITCH
             CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
             COMPUTE WS-T = WS-OVY * WS-COS + WS-OVZ * WS-SIN
             COMPUTE WS-OVZ = WS-OVZ * WS-COS - WS-OVY * WS-SIN
             MOVE WS-T TO WS-OVY
             COMPUTE WS-ANGLE = PL-YAW - WS-NYAW
             CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
             COMPUTE WS-T = WS-OVX * WS-COS + WS-OVZ * WS-SIN
             COMPUTE WS-OVZ = WS-OVZ * WS-COS - WS-OVX * WS-SIN
             MOVE WS-T TO WS-OVX
         END-IF
         MOVE WS-VX TO PL-VX
         MOVE WS-VY TO PL-VY
         MOVE WS-VZ TO PL-VZ
         IF WS-BIT(6) = 1
             ADD WS-OVX TO PL-VX
         END-IF
         IF WS-BIT(7) = 1
             ADD WS-OVY TO PL-VY
         END-IF
         IF WS-BIT(8) = 1
             ADD WS-OVZ TO PL-VZ
         END-IF
         IF WS-BIT(1) = 1
             COMPUTE PL-X = PL-X + WS-X
             COMPUTE PL-OX = PL-OX + WS-X
         ELSE
             MOVE WS-X TO PL-X PL-OX
         END-IF
         IF WS-BIT(2) = 1
             COMPUTE PL-Y = PL-Y + WS-Y
             COMPUTE PL-OY = PL-OY + WS-Y
         ELSE
             MOVE WS-Y TO PL-Y PL-OY
         END-IF
         IF WS-BIT(3) = 1
             COMPUTE PL-Z = PL-Z + WS-Z
             COMPUTE PL-OZ = PL-OZ + WS-Z
         ELSE
             MOVE WS-Z TO PL-Z PL-OZ
         END-IF
         MOVE WS-NYAW TO PL-YAW
         MOVE WS-NPITCH TO PL-PITCH
     END-IF
     MOVE 1 TO PL-POSITIONED
     MOVE PL-YAW TO WS-YAW-F
     MOVE PL-PITCH TO WS-PITCH-F
     CALL "PB-RESET" USING OUT-BUFFER
     CALL "CLP-ACCEPT-TELEPORT" USING OUT-BUFFER WS-ID PL-X PL-Y PL-Z WS-YAW-F WS-PITCH-F
     CALL "NET-SEND" USING CLIENT-STATE L-CONN OUT-BUFFER
     IF CT-BREAKING = 1
         CALL "CONTROLS-SEND-ACTION" USING CLIENT-STATE WS-ABORT
         MOVE 0 TO CT-BREAKING
         MOVE 0 TO CL-ATK-TICKER
     END-IF
*>   The first position after a finished chunk batch: the spawn area has arrived, so Player Loaded now (05c 0x2C; CobolCraft's
*>   join sends the position after the initial batch, which may be the only one).
     IF PL-LOADED = 0 AND PL-WAIT = 0 AND PL-BATCHES > 0
         MOVE 1 TO PL-LOADED
         CALL "CLP-SEND-SIMPLE" USING CLIENT-STATE L-CONN WS-LOADED-ID
     END-IF
     GOBACK.
 END PROGRAM PLAYER-POSITION-READ.
