*> The water mask of the boats (docs/protocol/34-entity-models-8 sections 7.1 and 7.4 step 7; CC-0130): the water patch of every boat and chest boat of the
*> replica that is not under water (a raft has none; EF8-BOAT-PATCH-DRAWN), in the boat's pose (ENTITY-BOAT-SEQUENCE). The patch is one cuboid: the part
*> water_patch, off(0, -3, 1) rot(pi / 2, 0, 0), box origin(-14, -9, -3) size(28, 16, 3), which in the model's space is x -14 to 14, y -3 to 0, z -8 to 8
*> pixels (the hull's bottom box, 6 pixels higher). The render list draws the mesh with CC-PIPE-DEPTH after the entity figures and before the translucent
*> sections: it writes depth and no colour, so the water inside the hull is not drawn.
*>   WATER-MASK-MESH USING CLIENT-STATE, eye (3 FLOAT-LONG), first vertex (44 bytes each: position, texture coordinate, brightness, alpha, sky, tint),
*>   capacity, count out: 36 vertices a boat, eye-relative, on the white swatch of the UI atlas (an opaque texel: the depth pipeline drops a clear one).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WATER-MASK-MESH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-TAIL5               PIC X(5).
 01 WS-IN.
    05 WS-I                FLOAT-LONG OCCURS 32 TIMES.
 01 WS-OUT.
    05 WS-O                FLOAT-LONG OCCURS 64 TIMES.
 01 WS-OPS.
    05 WS-OP               FLOAT-LONG OCCURS 64 TIMES.
 01 WS-NOPS                BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-OB                  BINARY-LONG.
 01 WS-CODE                BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-BIT                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DOT                 FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-CORNERS.
    05 WS-CORNER OCCURS 8 TIMES.
       10 WS-CX            FLOAT-LONG.
       10 WS-CY            FLOAT-LONG.
       10 WS-CZ            FLOAT-LONG.
*> The six faces (-x, +x, -y, +y, -z, +z) as two triangles each, by corner (1 to 8: +1 for the high x, +2 for the high y, +4 for the high z).
 01 WS-ORDER-TEXT          PIC X(36) VALUE "137175248286126165348387124143568587".
 01 WS-ORDER-TABLE REDEFINES WS-ORDER-TEXT.
    05 WS-ORDER            PIC 9 OCCURS 36 TIMES.
 01 WS-V                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-TU                  FLOAT-LONG.
 01 WS-TV                  FLOAT-LONG.
 01 WS-VERTEX.
    05 WS-VX               FLOAT-SHORT.
    05 WS-VY               FLOAT-SHORT.
    05 WS-VZ               FLOAT-SHORT.
    05 WS-VU               FLOAT-SHORT.
    05 WS-VV               FLOAT-SHORT.
    05 WS-VB               FLOAT-SHORT VALUE 1.
    05 WS-VA               FLOAT-SHORT VALUE 1.
    05 WS-VSKY             FLOAT-SHORT VALUE 0.
    05 WS-VR               FLOAT-SHORT VALUE 1.
    05 WS-VG               FLOAT-SHORT VALUE 1.
    05 WS-VBLUE            FLOAT-SHORT VALUE 1.
 01 B-AREA                 BASED.
    05 B-VERTEX            PIC X(44) OCCURS 32768 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-EYE-TABLE.
    05 L-EYE               FLOAT-LONG OCCURS 3 TIMES.
 01 L-VERTICES             PIC X.
 01 L-CAPACITY             BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-EYE-TABLE L-VERTICES L-CAPACITY L-COUNT.
     MOVE 0 TO L-COUNT
     SET ADDRESS OF B-AREA TO ADDRESS OF L-VERTICES
     COMPUTE WS-TU = 4 / UA-W
     COMPUTE WS-TV = (UA-H - 4) / UA-H
     MOVE WS-TU TO WS-VU
     MOVE WS-TV TO WS-VV
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > EN-COUNT
         MOVE SPACES TO WS-TAIL5
         IF EN-USED(WS-ROW) = 1 AND EN-VANILLA(WS-ROW) = 1
             COMPUTE WS-N = FUNCTION LENGTH(FUNCTION TRIM(EN-KEY(WS-ROW)))
             IF WS-N >= 5
                 MOVE EN-KEY(WS-ROW)(WS-N - 4:5) TO WS-TAIL5
             END-IF
         END-IF
         MOVE 0 TO WS-O(1)
         IF WS-TAIL5 = "_boat"
             MOVE 0 TO WS-I(1)
             MOVE EN-BUW(WS-ROW) TO WS-I(2)
             CALL "EF8-BOAT-PATCH-DRAWN" USING WS-IN WS-OUT
         END-IF
         IF WS-O(1) = 1 AND L-COUNT + 36 <= L-CAPACITY
             CALL "ENTITY-BOAT-SEQUENCE" USING CLIENT-STATE WS-ROW WS-OPS
             MOVE WS-OP(1) TO WS-NOPS
             PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 8
                 MOVE -14 TO WS-X
                 MOVE -3 TO WS-Y
                 MOVE -8 TO WS-Z
                 COMPUTE WS-BIT = FUNCTION MOD(WS-K - 1, 2)
                 IF WS-BIT = 1
                     MOVE 14 TO WS-X
                 END-IF
                 COMPUTE WS-BIT = (WS-K - 1) / 2
                 COMPUTE WS-BIT = FUNCTION MOD(WS-BIT, 2)
                 IF WS-BIT = 1
                     MOVE 0 TO WS-Y
                 END-IF
                 IF WS-K > 4
                     MOVE 8 TO WS-Z
                 END-IF
                 COMPUTE WS-X = WS-X / 16
                 COMPUTE WS-Y = WS-Y / 16
                 COMPUTE WS-Z = WS-Z / 16
*>               The operations of the sequence, the last listed first (as ENTITY-MODEL-EMIT applies them).
                 PERFORM VARYING WS-J FROM WS-NOPS BY -1 UNTIL WS-J < 1
                     COMPUTE WS-OB = WS-J * 4 - 2
                     MOVE WS-OP(WS-OB) TO WS-CODE
                     COMPUTE WS-T = WS-OP(WS-OB + 1) * FUNCTION PI / 180
                     COMPUTE WS-SIN = FUNCTION SIN(WS-T)
                     COMPUTE WS-COS = FUNCTION COS(WS-T)
                     EVALUATE WS-CODE
                         WHEN 1
                             COMPUTE WS-X = WS-X + WS-OP(WS-OB + 1)
                             COMPUTE WS-Y = WS-Y + WS-OP(WS-OB + 2)
                             COMPUTE WS-Z = WS-Z + WS-OP(WS-OB + 3)
                         WHEN 2
                             COMPUTE WS-X = WS-X * WS-OP(WS-OB + 1)
                             COMPUTE WS-Y = WS-Y * WS-OP(WS-OB + 2)
                             COMPUTE WS-Z = WS-Z * WS-OP(WS-OB + 3)
                         WHEN 5
*>                           rotation about X (the hurt wobble)
                             COMPUTE WS-T = WS-Y * WS-COS - WS-Z * WS-SIN
                             COMPUTE WS-Z = WS-Y * WS-SIN + WS-Z * WS-COS
                             MOVE WS-T TO WS-Y
                         WHEN 8
*>                           rotation about the axis (1, 0, 1) / sqrt 2 (the bubble column)
                             COMPUTE WS-DOT = 0.70710678 * (WS-X + WS-Z)
                             COMPUTE WS-T = WS-X * WS-COS - 0.70710678 * WS-Y * WS-SIN + 0.70710678 * WS-DOT * (1 - WS-COS)
                             COMPUTE WS-DY = WS-Y * WS-COS + 0.70710678 * (WS-X - WS-Z) * WS-SIN
                             COMPUTE WS-Z = WS-Z * WS-COS + 0.70710678 * WS-Y * WS-SIN + 0.70710678 * WS-DOT * (1 - WS-COS)
                             MOVE WS-T TO WS-X
                             MOVE WS-DY TO WS-Y
                         WHEN OTHER
*>                           rotation about Y
                             COMPUTE WS-T = WS-X * WS-COS + WS-Z * WS-SIN
                             COMPUTE WS-Z = WS-Z * WS-COS - WS-X * WS-SIN
                             MOVE WS-T TO WS-X
                     END-EVALUATE
                 END-PERFORM
                 COMPUTE WS-CX(WS-K) = WS-X + EN-X(WS-ROW) - L-EYE(1)
                 COMPUTE WS-CY(WS-K) = WS-Y + EN-Y(WS-ROW) - L-EYE(2)
                 COMPUTE WS-CZ(WS-K) = WS-Z + EN-Z(WS-ROW) - L-EYE(3)
             END-PERFORM
             PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > 36
                 MOVE WS-ORDER(WS-V) TO WS-C
                 MOVE WS-CX(WS-C) TO WS-VX
                 MOVE WS-CY(WS-C) TO WS-VY
                 MOVE WS-CZ(WS-C) TO WS-VZ
                 ADD 1 TO L-COUNT
                 MOVE WS-VERTEX TO B-VERTEX(L-COUNT)
             END-PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM WATER-MASK-MESH.
