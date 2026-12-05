*> The piston structure resolver and move plan (docs/protocol/30-redstone-3-pistons.md sections 4 to 6;
*> specs/003-vanilla-movement/contracts/moving-blocks.md section 3), moved from core/src/piston-live.cob and
*> core/src/redstone-30-3.cob. Cells are read through the world access (CTMWORLD.cpy); the push reaction, the block entity test
*> and the unbreakable test come from BSH-PUSH and BSH-FLAGS (CTBSHAPE.cpy), the piston, slime and honey blocks from the block key.
*>   PST-RESOLVE USING MW-WORLD, piston x, y, z, facing, extending, ok out   PistonStructureResolver.resolve (4.2); the lists are in PSTATE.cpy
*>   PST-PUSHABLE USING MW-WORLD, x, y, z, direction, allowDestroy, piston facing, result out    PistonBaseBlock.isPushable (5.1)
*>   PST-STICK USING state a, state b, result out; PST-IS-STICKY USING state, sticky out          stickiness (4.5)
*>   PST-BLOCK-KIND USING state, kind out   0 other, 1 slime_block, 2 honey_block, 3 piston, 4 sticky_piston
*>   PST-CELL USING MW-WORLD, x, y, z, state out      the state of a cell from the cell program (an unloaded cell is air)
*>   PST-DIRECTION USING direction, dx, dy, dz        the step of a direction (0 down, 1 up, 2 north, 3 south, 4 west, 5 east)
*>   RS1-PSR-PUSHABLE, RS1-PSR-STICK, RS1-PSR-CELL    the same rules on kind codes (RS1-PSR-CELL reads the kind through the world access)
*>   RS1-PISTON-MOVEPLAN, RS1-PISTON-CONTRACT-PLAN, RS1-BLOCKPOS-HASH   the move plan of section 6 on cell numbers (no cell is read)

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-DIRECTION.
 DATA DIVISION.
 LINKAGE SECTION.
 01 L-DIR                  BINARY-LONG.
 01 L-DX                   BINARY-LONG.
 01 L-DY                   BINARY-LONG.
 01 L-DZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-DIR L-DX L-DY L-DZ.
     MOVE 0 TO L-DX L-DY L-DZ
     EVALUATE L-DIR
         WHEN 0
             MOVE -1 TO L-DY
         WHEN 1
             MOVE 1 TO L-DY
         WHEN 2
             MOVE -1 TO L-DZ
         WHEN 3
             MOVE 1 TO L-DZ
         WHEN 4
             MOVE -1 TO L-DX
         WHEN OTHER
             MOVE 1 TO L-DX
     END-EVALUATE
     GOBACK.
 END PROGRAM PST-DIRECTION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-CELL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-LOADED              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-STATE.
     MOVE 0 TO L-STATE
     CALL MW-CELL-PROGRAM USING MW-HANDLE L-X L-Y L-Z L-STATE WS-LOADED
     GOBACK.
 END PROGRAM PST-CELL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-BLOCK-KIND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-ID                  BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-ROW                 PIC X(819).
 01 WS-KEY                 PIC X(48).
 01 WS-BARE                PIC X(48).
 LINKAGE SECTION.
 01 L-STATE                BINARY-LONG.
 01 L-KIND                 BINARY-LONG.
 PROCEDURE DIVISION USING L-STATE L-KIND.
     MOVE 0 TO L-KIND
     CALL "CONTENT-BLOCK-OF-STATE" USING L-STATE WS-ID WS-INDEX WS-ROW WS-STATUS
     IF WS-STATUS = CT-OK
         MOVE WS-ROW TO CT-BLOCK-ROW
         MOVE SPACES TO WS-KEY
         MOVE CT-BR-KEY TO WS-KEY
         CALL "KEY-BARE" USING WS-KEY WS-BARE
         EVALUATE WS-BARE
             WHEN "slime_block"
                 MOVE 1 TO L-KIND
             WHEN "honey_block"
                 MOVE 2 TO L-KIND
             WHEN "piston"
                 MOVE 3 TO L-KIND
             WHEN "sticky_piston"
                 MOVE 4 TO L-KIND
         END-EVALUATE
     END-IF
     GOBACK.
 END PROGRAM PST-BLOCK-KIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-PUSHABLE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY CTPROPS.
 01 WS-STATE               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ENTITY              BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-EXTENDED            BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-DIR                  BINARY-LONG.
 01 L-ALLOW                BINARY-LONG.
 01 L-PF                   BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-DIR L-ALLOW L-PF L-RESULT.
     MOVE 0 TO L-RESULT
*>   Level.isInValidBounds: the build height, and the chunk coordinates within 2,097,061 (ChunkPos.isValid;
*>   docs/protocol/29-block-updates-and-placement.md constants table row 28).
     COMPUTE WS-TOP = MW-MIN-Y + MW-HEIGHT - 1
     COMPUTE WS-CX = FUNCTION ABS((L-X - FUNCTION MOD(L-X, 16)) / 16)
     COMPUTE WS-CZ = FUNCTION ABS((L-Z - FUNCTION MOD(L-Z, 16)) / 16)
     IF L-Y < MW-MIN-Y OR L-Y > WS-TOP OR WS-CX > 2097061 OR WS-CZ > 2097061
         GOBACK
     END-IF
     CALL "PST-CELL" USING MW-WORLD L-X L-Y L-Z WS-STATE
     IF WS-STATE = 0
         MOVE 1 TO L-RESULT
         GOBACK
     END-IF
     IF (L-DIR = 0 AND L-Y = MW-MIN-Y) OR (L-DIR = 1 AND L-Y = WS-TOP)
         GOBACK
     END-IF
     DIVIDE BSH-FLAGS(WS-STATE + 1) BY BSH-FLAG-ENTITY GIVING WS-Q
     COMPUTE WS-ENTITY = FUNCTION MOD(WS-Q, 2)
     CALL "PST-BLOCK-KIND" USING WS-STATE WS-KIND
     IF WS-KIND = 3 OR WS-KIND = 4
         MOVE 0 TO WS-EXTENDED
         CALL "CONTENT-STATE-PROPS" USING WS-STATE CT-PROPS WS-STATUS
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CTP-COUNT
             IF CTP-NAME(WS-I) = "extended" AND CTP-VALUE(WS-I) = "true"
                 MOVE 1 TO WS-EXTENDED
             END-IF
         END-PERFORM
         IF WS-EXTENDED = 0 AND WS-ENTITY = 0
             MOVE 1 TO L-RESULT
         END-IF
         GOBACK
     END-IF
     DIVIDE BSH-FLAGS(WS-STATE + 1) BY BSH-FLAG-UNBREAKABLE GIVING WS-Q
     IF FUNCTION MOD(WS-Q, 2) = 1
         GOBACK
     END-IF
     EVALUATE BSH-PUSH(WS-STATE + 1)
         WHEN 3
             GOBACK
         WHEN 2
             MOVE L-ALLOW TO L-RESULT
             GOBACK
         WHEN 1
             IF L-DIR NOT = L-PF
                 GOBACK
             END-IF
     END-EVALUATE
     IF WS-ENTITY = 0
         MOVE 1 TO L-RESULT
     END-IF
     GOBACK.
 END PROGRAM PST-PUSHABLE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-STICK.
*> USING state a, state b, canStickToEachOther out (4.5): honey never sticks to slime; otherwise one sticky block is enough.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-A                    BINARY-LONG.
 01 L-B                    BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-A L-B L-RESULT.
     CALL "PST-BLOCK-KIND" USING L-A WS-A
     CALL "PST-BLOCK-KIND" USING L-B WS-B
     MOVE 0 TO L-RESULT
     IF (WS-A = 1 OR WS-A = 2 OR WS-B = 1 OR WS-B = 2)
             AND NOT (WS-A = 2 AND WS-B = 1) AND NOT (WS-A = 1 AND WS-B = 2)
         MOVE 1 TO L-RESULT
     END-IF
     GOBACK.
 END PROGRAM PST-STICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-IS-STICKY.
*> USING state, sticky out (4.5): slime_block and honey_block.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KIND                BINARY-LONG.
 LINKAGE SECTION.
 01 L-STATE                BINARY-LONG.
 01 L-STICKY               BINARY-LONG.
 PROCEDURE DIVISION USING L-STATE L-STICKY.
     CALL "PST-BLOCK-KIND" USING L-STATE WS-KIND
     MOVE 0 TO L-STICKY
     IF WS-KIND = 1 OR WS-KIND = 2
         MOVE 1 TO L-STICKY
     END-IF
     GOBACK.
 END PROGRAM PST-IS-STICKY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-FIND.
*> USING x, y, z, index out: the place of the position in the toPush list, 0 when it is not there.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PSTATE.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-INDEX.
     MOVE 0 TO L-INDEX
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PS-NPUSH OR L-INDEX > 0
         IF PS-P-X(WS-I) = L-X AND PS-P-Y(WS-I) = L-Y AND PS-P-Z(WS-I) = L-Z
             MOVE WS-I TO L-INDEX
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PST-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-BRANCH RECURSIVE.
*> USING x, y, z, ok out (4.5 addBranchingBlocks): every direction off the push axis whose neighbour sticks to this block is a line; a failed line fails the call.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PSTATE.
 LOCAL-STORAGE SECTION.
 01 LS-D                   BINARY-LONG.
 01 LS-STATE               BINARY-LONG.
 01 LS-NSTATE              BINARY-LONG.
 01 LS-DX                  BINARY-LONG.
 01 LS-DY                  BINARY-LONG.
 01 LS-DZ                  BINARY-LONG.
 01 LS-NX                  BINARY-LONG.
 01 LS-NY                  BINARY-LONG.
 01 LS-NZ                  BINARY-LONG.
 01 LS-AX                  BINARY-LONG.
 01 LS-AP                  BINARY-LONG.
 01 LS-STICK               BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-OK                   BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-OK.
     MOVE 1 TO L-OK
     CALL "PST-CELL" USING MW-WORLD L-X L-Y L-Z LS-STATE
     DIVIDE PS-PUSHDIR BY 2 GIVING LS-AP
     PERFORM VARYING LS-D FROM 0 BY 1 UNTIL LS-D > 5 OR L-OK = 0
         DIVIDE LS-D BY 2 GIVING LS-AX
         IF LS-AX NOT = LS-AP
             CALL "PST-DIRECTION" USING LS-D LS-DX LS-DY LS-DZ
             COMPUTE LS-NX = L-X + LS-DX
             COMPUTE LS-NY = L-Y + LS-DY
             COMPUTE LS-NZ = L-Z + LS-DZ
             CALL "PST-CELL" USING MW-WORLD LS-NX LS-NY LS-NZ LS-NSTATE
             CALL "PST-STICK" USING LS-NSTATE LS-STATE LS-STICK
             IF LS-STICK = 1
                 CALL "PST-LINE" USING MW-WORLD LS-NX LS-NY LS-NZ LS-D L-OK
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PST-BRANCH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-LINE RECURSIVE.
*> USING x, y, z, the direction the line was entered in, ok out (4.3 addBlockLine): false only when the structure is blocked or too long.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PSTATE.
 COPY CTBSHAPE.
 LOCAL-STORAGE SECTION.
 01 LS-STATE               BINARY-LONG.
 01 LS-NSTATE              BINARY-LONG.
 01 LS-PREV                BINARY-LONG.
 01 LS-OPP                 BINARY-LONG.
 01 LS-DX                  BINARY-LONG.
 01 LS-DY                  BINARY-LONG.
 01 LS-DZ                  BINARY-LONG.
 01 LS-ODX                 BINARY-LONG.
 01 LS-ODY                 BINARY-LONG.
 01 LS-ODZ                 BINARY-LONG.
 01 LS-CX                  BINARY-LONG.
 01 LS-CY                  BINARY-LONG.
 01 LS-CZ                  BINARY-LONG.
 01 LS-NX                  BINARY-LONG.
 01 LS-NY                  BINARY-LONG.
 01 LS-NZ                  BINARY-LONG.
 01 LS-LEN                 BINARY-LONG.
 01 LS-COUNT               BINARY-LONG.
 01 LS-FOUND               BINARY-LONG.
 01 LS-I                   BINARY-LONG.
 01 LS-J                   BINARY-LONG.
 01 LS-K                   BINARY-LONG.
 01 LS-OKA                 BINARY-LONG.
 01 LS-STICK               BINARY-LONG.
 01 LS-STICKY              BINARY-LONG.
 01 LS-GO                  BINARY-LONG.
 01 LS-PUSHABLE            BINARY-LONG.
 01 LS-DONE                BINARY-LONG.
 01 LS-A                   BINARY-LONG.
 01 LS-B                   BINARY-LONG.
 01 LS-SIZE                BINARY-LONG.
 01 LS-LIM                 BINARY-LONG.
 01 LS-ZERO                BINARY-LONG VALUE 0.
 01 LS-ONE                 BINARY-LONG VALUE 1.
 01 LS-PD                  BINARY-LONG.
 01 LS-TMP.
    05 LS-T OCCURS 64 TIMES.
       10 LS-T-X           BINARY-LONG.
       10 LS-T-Y           BINARY-LONG.
       10 LS-T-Z           BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-DIR                  BINARY-LONG.
 01 L-OK                   BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-DIR L-OK.
     MOVE 1 TO L-OK
     MOVE 0 TO LS-DONE
     MOVE PS-PUSHDIR TO LS-PD
     CALL "PST-DIRECTION" USING PS-PUSHDIR LS-DX LS-DY LS-DZ
     COMPUTE LS-OPP = PS-PUSHDIR + 1 - 2 * FUNCTION MOD(PS-PUSHDIR, 2)
     CALL "PST-DIRECTION" USING LS-OPP LS-ODX LS-ODY LS-ODZ
     CALL "PST-CELL" USING MW-WORLD L-X L-Y L-Z LS-STATE
     IF LS-STATE = 0
         MOVE 1 TO LS-DONE
     END-IF
     IF LS-DONE = 0
         CALL "PST-PUSHABLE" USING MW-WORLD L-X L-Y L-Z PS-PUSHDIR LS-ZERO L-DIR LS-PUSHABLE
         IF LS-PUSHABLE = 0
             MOVE 1 TO LS-DONE
         END-IF
     END-IF
     IF LS-DONE = 0
         IF L-X = PS-PX AND L-Y = PS-PY AND L-Z = PS-PZ
             MOVE 1 TO LS-DONE
         END-IF
         CALL "PST-FIND" USING L-X L-Y L-Z LS-FOUND
         IF LS-FOUND > 0
             MOVE 1 TO LS-DONE
         END-IF
     END-IF
     IF LS-DONE = 0
         MOVE 1 TO LS-LEN
         COMPUTE LS-LIM = LS-LEN + PS-NPUSH
         IF LS-LIM > 12
             MOVE 0 TO L-OK
             MOVE 1 TO LS-DONE
         END-IF
     END-IF
     CALL "PST-IS-STICKY" USING LS-STATE LS-STICKY
     IF LS-DONE = 0 AND LS-STICKY = 1
         MOVE LS-STATE TO LS-PREV
         MOVE L-X TO LS-CX
         MOVE L-Y TO LS-CY
         MOVE L-Z TO LS-CZ
         MOVE 1 TO LS-GO
         PERFORM UNTIL LS-GO = 0
             COMPUTE LS-NX = LS-CX + LS-ODX
             COMPUTE LS-NY = LS-CY + LS-ODY
             COMPUTE LS-NZ = LS-CZ + LS-ODZ
             CALL "PST-CELL" USING MW-WORLD LS-NX LS-NY LS-NZ LS-NSTATE
             CALL "PST-STICK" USING LS-PREV LS-NSTATE LS-STICK
             CALL "PST-PUSHABLE" USING MW-WORLD LS-NX LS-NY LS-NZ PS-PUSHDIR LS-ZERO LS-OPP LS-PUSHABLE
             IF LS-NSTATE = 0 OR LS-STICK = 0 OR LS-PUSHABLE = 0 OR (LS-NX = PS-PX AND LS-NY = PS-PY AND LS-NZ = PS-PZ)
                 MOVE 0 TO LS-GO
             ELSE
                 ADD 1 TO LS-LEN
                 COMPUTE LS-LIM = LS-LEN + PS-NPUSH
                 IF LS-LIM > 12
                     MOVE 0 TO L-OK
                     MOVE 1 TO LS-DONE
                     MOVE 0 TO LS-GO
                 END-IF
                 MOVE LS-NSTATE TO LS-PREV
                 MOVE LS-NX TO LS-CX
                 MOVE LS-NY TO LS-CY
                 MOVE LS-NZ TO LS-CZ
             END-IF
         END-PERFORM
     END-IF
     IF LS-DONE = 0
         PERFORM VARYING LS-I FROM LS-LEN BY -1 UNTIL LS-I < 1
             COMPUTE LS-J = LS-I - 1
             ADD 1 TO PS-NPUSH
             COMPUTE PS-P-X(PS-NPUSH) = L-X + LS-ODX * LS-J
             COMPUTE PS-P-Y(PS-NPUSH) = L-Y + LS-ODY * LS-J
             COMPUTE PS-P-Z(PS-NPUSH) = L-Z + LS-ODZ * LS-J
         END-PERFORM
         MOVE LS-LEN TO LS-COUNT
         MOVE L-X TO LS-CX
         MOVE L-Y TO LS-CY
         MOVE L-Z TO LS-CZ
         PERFORM UNTIL LS-DONE = 1
             COMPUTE LS-CX = LS-CX + LS-DX
             COMPUTE LS-CY = LS-CY + LS-DY
             COMPUTE LS-CZ = LS-CZ + LS-DZ
             CALL "PST-FIND" USING LS-CX LS-CY LS-CZ LS-FOUND
             CALL "PST-CELL" USING MW-WORLD LS-CX LS-CY LS-CZ LS-NSTATE
             IF LS-FOUND > 0
*>               two branches meet (4.4): the new line moves in front of the part it collided with
                 COMPUTE LS-A = LS-FOUND - 1
                 MOVE PS-NPUSH TO LS-SIZE
                 MOVE 0 TO LS-K
                 PERFORM VARYING LS-I FROM 1 BY 1 UNTIL LS-I > LS-A
                     ADD 1 TO LS-K
                     MOVE PS-P(LS-I) TO LS-T(LS-K)
                 END-PERFORM
                 COMPUTE LS-B = LS-SIZE - LS-COUNT
                 PERFORM VARYING LS-I FROM 1 BY 1 UNTIL LS-I > LS-COUNT
                     ADD 1 TO LS-K
                     COMPUTE LS-J = LS-B + LS-I
                     MOVE PS-P(LS-J) TO LS-T(LS-K)
                 END-PERFORM
                 PERFORM VARYING LS-I FROM LS-FOUND BY 1 UNTIL LS-I > LS-B
                     ADD 1 TO LS-K
                     MOVE PS-P(LS-I) TO LS-T(LS-K)
                 END-PERFORM
                 PERFORM VARYING LS-I FROM 1 BY 1 UNTIL LS-I > LS-SIZE
                     MOVE LS-T(LS-I) TO PS-P(LS-I)
                 END-PERFORM
                 COMPUTE LS-LIM = LS-A + LS-COUNT + 1
                 MOVE 1 TO LS-I
                 PERFORM UNTIL LS-I > LS-LIM OR L-OK = 0
                     CALL "PST-CELL" USING MW-WORLD PS-P-X(LS-I) PS-P-Y(LS-I) PS-P-Z(LS-I) LS-NSTATE
                     CALL "PST-IS-STICKY" USING LS-NSTATE LS-STICKY
                     IF LS-STICKY = 1
                         CALL "PST-BRANCH" USING MW-WORLD PS-P-X(LS-I) PS-P-Y(LS-I) PS-P-Z(LS-I) LS-OKA
                         IF LS-OKA = 0
                             MOVE 0 TO L-OK
                         END-IF
                     END-IF
                     ADD 1 TO LS-I
                 END-PERFORM
                 MOVE 1 TO LS-DONE
             ELSE
                 IF LS-NSTATE = 0
                     MOVE 1 TO LS-DONE
                 ELSE
                     CALL "PST-PUSHABLE" USING MW-WORLD LS-CX LS-CY LS-CZ PS-PUSHDIR LS-ONE LS-PD LS-PUSHABLE
                     IF LS-PUSHABLE = 0 OR (LS-CX = PS-PX AND LS-CY = PS-PY AND LS-CZ = PS-PZ)
                         MOVE 0 TO L-OK
                         MOVE 1 TO LS-DONE
                     ELSE
                         IF BSH-PUSH(LS-NSTATE + 1) = 2
                             ADD 1 TO PS-NDEST
                             MOVE LS-CX TO PS-D-X(PS-NDEST)
                             MOVE LS-CY TO PS-D-Y(PS-NDEST)
                             MOVE LS-CZ TO PS-D-Z(PS-NDEST)
                             MOVE 1 TO LS-DONE
                         ELSE
                             IF PS-NPUSH >= 12
                                 MOVE 0 TO L-OK
                                 MOVE 1 TO LS-DONE
                             ELSE
                                 ADD 1 TO PS-NPUSH
                                 MOVE LS-CX TO PS-P-X(PS-NPUSH)
                                 MOVE LS-CY TO PS-P-Y(PS-NPUSH)
                                 MOVE LS-CZ TO PS-P-Z(PS-NPUSH)
                                 ADD 1 TO LS-COUNT
                             END-IF
                         END-IF
                     END-IF
                 END-IF
             END-IF
         END-PERFORM
     END-IF
     GOBACK.
 END PROGRAM PST-LINE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-RESOLVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PSTATE.
 COPY CTBSHAPE.
 01 WS-STEPS               BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DY                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-SX                  BINARY-LONG.
 01 WS-SY                  BINARY-LONG.
 01 WS-SZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-PUSHABLE            BINARY-LONG.
 01 WS-STICKY              BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-I                   BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FACING               BINARY-LONG.
 01 L-EXT                  BINARY-LONG.
 01 L-OK                   BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-FACING L-EXT L-OK.
     MOVE MW-HANDLE TO PS-DIM
     MOVE L-X TO PS-PX
     MOVE L-Y TO PS-PY
     MOVE L-Z TO PS-PZ
     MOVE 0 TO PS-NPUSH PS-NDEST
     MOVE L-FACING TO PS-PUSHDIR
     MOVE 2 TO WS-STEPS
     IF L-EXT = 1
         MOVE 1 TO WS-STEPS
     ELSE
         COMPUTE PS-PUSHDIR = L-FACING + 1 - 2 * FUNCTION MOD(L-FACING, 2)
     END-IF
     CALL "PST-DIRECTION" USING L-FACING WS-DX WS-DY WS-DZ
     COMPUTE WS-SX = L-X + WS-DX * WS-STEPS
     COMPUTE WS-SY = L-Y + WS-DY * WS-STEPS
     COMPUTE WS-SZ = L-Z + WS-DZ * WS-STEPS
     MOVE 1 TO L-OK
     MOVE 0 TO WS-DONE
     CALL "PST-CELL" USING MW-WORLD WS-SX WS-SY WS-SZ WS-STATE
     CALL "PST-PUSHABLE" USING MW-WORLD WS-SX WS-SY WS-SZ PS-PUSHDIR WS-ZERO L-FACING WS-PUSHABLE
     IF WS-PUSHABLE = 0
         MOVE 1 TO WS-DONE
         MOVE 0 TO L-OK
         IF L-EXT = 1 AND BSH-PUSH(WS-STATE + 1) = 2
             MOVE 1 TO L-OK
             MOVE 1 TO PS-NDEST
             MOVE WS-SX TO PS-D-X(1)
             MOVE WS-SY TO PS-D-Y(1)
             MOVE WS-SZ TO PS-D-Z(1)
         END-IF
     END-IF
     IF WS-DONE = 0
         CALL "PST-LINE" USING MW-WORLD WS-SX WS-SY WS-SZ PS-PUSHDIR L-OK
     END-IF
     IF WS-DONE = 0 AND L-OK = 1
         MOVE 1 TO WS-I
         PERFORM UNTIL WS-I > PS-NPUSH OR L-OK = 0
             CALL "PST-CELL" USING MW-WORLD PS-P-X(WS-I) PS-P-Y(WS-I) PS-P-Z(WS-I) WS-STATE
             CALL "PST-IS-STICKY" USING WS-STATE WS-STICKY
             IF WS-STICKY = 1
                 CALL "PST-BRANCH" USING MW-WORLD PS-P-X(WS-I) PS-P-Y(WS-I) PS-P-Z(WS-I) L-OK
             END-IF
             ADD 1 TO WS-I
         END-PERFORM
     END-IF
     GOBACK.
 END PROGRAM PST-RESOLVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RS1-PSR-PUSHABLE.
*> USING the kind of the state, its x y z, the direction, allowDestroy, the piston facing, the minimum and maximum y, isPushable out (section 5.1, rules in order).
*> *> Kinds: 0 air, 1 stone, 2 slime, 3 honey, 4 obsidian (IMMOVEABLE), 5 torch (POPPED), 6 glazed terracotta (PUSH), 7 piston, 8 extended piston, 9 chest (block entity), 10 bedrock (destroy speed -1);
*> *> the world border is x and z from 1 to 16.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-K                   BINARY-LONG.
 01 PR-T.
 05 FILLER PIC X(7) VALUE "1000000".
 05 FILLER PIC X(7) VALUE "0000000".
 05 FILLER PIC X(7) VALUE "0000001".
 05 FILLER PIC X(7) VALUE "0000002".
 05 FILLER PIC X(7) VALUE "0000300".
 05 FILLER PIC X(7) VALUE "0000200".
 05 FILLER PIC X(7) VALUE "0000100".
 05 FILLER PIC X(7) VALUE "0100300".
 05 FILLER PIC X(7) VALUE "0110300".
 05 FILLER PIC X(7) VALUE "0000010".
 05 FILLER PIC X(7) VALUE "0001000".
 01 PR-R REDEFINES PR-T.
    05 PR-ROW              OCCURS 11 TIMES.
       10 PR-AIR           PIC 9.
       10 PR-PISTON        PIC 9.
       10 PR-EXT           PIC 9.
       10 PR-UNBR          PIC 9.
       10 PR-REACT         PIC 9.
       10 PR-BE            PIC 9.
       10 PR-STICKY        PIC 9.
 LINKAGE SECTION.
 01 L-KIND                 BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-DIR                  BINARY-LONG.
 01 L-ALLOW                BINARY-LONG.
 01 L-PF                   BINARY-LONG.
 01 L-MINY                 BINARY-LONG.
 01 L-MAXY                 BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-KIND L-X L-Y L-Z L-DIR L-ALLOW L-PF L-MINY L-MAXY L-RESULT.
     MOVE 0 TO L-RESULT
     COMPUTE WS-K = L-KIND + 1
     EVALUATE TRUE
         WHEN L-Y < L-MINY OR L-Y > L-MAXY OR L-X < 1 OR L-X > 16 OR L-Z < 1 OR L-Z > 16
             MOVE 0 TO L-RESULT
         WHEN PR-AIR(WS-K) = 1
             MOVE 1 TO L-RESULT
         WHEN L-DIR = 0 AND L-Y = L-MINY
             MOVE 0 TO L-RESULT
         WHEN L-DIR = 1 AND L-Y = L-MAXY
             MOVE 0 TO L-RESULT
         WHEN PR-PISTON(WS-K) = 1 AND PR-EXT(WS-K) = 1
             MOVE 0 TO L-RESULT
         WHEN PR-PISTON(WS-K) = 1
             COMPUTE L-RESULT = 1 - PR-BE(WS-K)
         WHEN PR-UNBR(WS-K) = 1
             MOVE 0 TO L-RESULT
         WHEN PR-REACT(WS-K) = 3
             MOVE 0 TO L-RESULT
         WHEN PR-REACT(WS-K) = 2
             MOVE L-ALLOW TO L-RESULT
         WHEN PR-REACT(WS-K) = 1 AND L-DIR = L-PF
             MOVE 1 TO L-RESULT
         WHEN PR-REACT(WS-K) = 1
             MOVE 0 TO L-RESULT
         WHEN OTHER
             COMPUTE L-RESULT = 1 - PR-BE(WS-K)
     END-EVALUATE
     GOBACK.
 END PROGRAM RS1-PSR-PUSHABLE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RS1-PSR-STICK.
*> USING the kinds a and b, canStickToEachOther out (section 4.5): honey and slime never stick; otherwise one sticky block is enough (kinds 2 slime, 3 honey).
 DATA DIVISION.
 LINKAGE SECTION.
 01 L-A                    BINARY-LONG.
 01 L-B                    BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-A L-B L-RESULT.
     MOVE 0 TO L-RESULT
     IF (L-A = 2 OR L-A = 3 OR L-B = 2 OR L-B = 3) AND NOT (L-A = 3 AND L-B = 2) AND NOT (L-A = 2 AND L-B = 3)
         MOVE 1 TO L-RESULT
     END-IF
     GOBACK.
 END PROGRAM RS1-PSR-STICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RS1-PSR-CELL.
*> USING MW-WORLD, x y z, the kind at that cell out (section 4): what the cell program answers as the state (air for an unloaded cell).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-LOADED              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-KIND                 BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-KIND.
     MOVE 0 TO L-KIND
     CALL MW-CELL-PROGRAM USING MW-HANDLE L-X L-Y L-Z L-KIND WS-LOADED
     GOBACK.
 END PROGRAM RS1-PSR-CELL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RS1-PISTON-CONTRACT-PLAN.
*> USING sticky, an extending movement was found two ahead, type, the cell is air, isPushable, its reaction is PUSH_PULL, it is a piston, the plan out (section 3.2 types 1 and 2): 0 nothing more
*> *> (non-sticky, or the head was already removed), 1 moveBlocks retract, 2 remove the head.
 DATA DIVISION.
 LINKAGE SECTION.
 01 L-STICKY               BINARY-LONG.
 01 L-FOUND                BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 01 L-AIR                  BINARY-LONG.
 01 L-PUSHABLE             BINARY-LONG.
 01 L-PUSHPULL             BINARY-LONG.
 01 L-PISTON               BINARY-LONG.
 01 L-PLAN                 BINARY-LONG.
 PROCEDURE DIVISION USING L-STICKY L-FOUND L-TYPE L-AIR L-PUSHABLE L-PUSHPULL L-PISTON L-PLAN.
     MOVE 0 TO L-PLAN
     IF L-STICKY = 1 AND L-FOUND = 0
         MOVE 2 TO L-PLAN
         IF L-TYPE = 1 AND L-AIR = 0 AND L-PUSHABLE = 1 AND (L-PUSHPULL = 1 OR L-PISTON = 1)
             MOVE 1 TO L-PLAN
         END-IF
     END-IF
     GOBACK.
 END PROGRAM RS1-PISTON-CONTRACT-PLAN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RS1-BLOCKPOS-HASH.
*> USING x y z, the 32-bit signed BlockPos hash (y + z * 31) * 31 + x, its HashMap bucket out (sections 6.1, 11.7): 16 buckets, spread h ^ (h >>> 16), no resize below 13 entries.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-H                   BINARY-DOUBLE.
 01 WS-U                   BINARY-DOUBLE.
 01 WS-HI                  BINARY-DOUBLE.
 01 WS-LO4                 BINARY-LONG.
 01 WS-HI4                 BINARY-LONG.
 01 WS-PW                  BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-HASH                 BINARY-LONG.
 01 L-BUCKET               BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-HASH L-BUCKET.
     COMPUTE WS-H = (L-Y + L-Z * 31) * 31 + L-X
     COMPUTE WS-U = FUNCTION MOD(WS-H, 4294967296)
     IF WS-U >= 2147483648
         COMPUTE L-HASH = WS-U - 4294967296
     ELSE
         MOVE WS-U TO L-HASH
     END-IF
     DIVIDE WS-U BY 65536 GIVING WS-HI
     COMPUTE WS-LO4 = FUNCTION MOD(WS-U, 16)
     COMPUTE WS-HI4 = FUNCTION MOD(WS-HI, 16)
     MOVE 0 TO L-BUCKET
     MOVE 1 TO WS-PW
     PERFORM 4 TIMES
         COMPUTE WS-A = FUNCTION MOD(WS-LO4, 2)
         COMPUTE WS-B = FUNCTION MOD(WS-HI4, 2)
         IF WS-A NOT = WS-B
             ADD WS-PW TO L-BUCKET
         END-IF
         DIVIDE WS-LO4 BY 2 GIVING WS-LO4
         DIVIDE WS-HI4 BY 2 GIVING WS-HI4
         MULTIPLY 2 BY WS-PW
     END-PERFORM
     GOBACK.
 END PROGRAM RS1-BLOCKPOS-HASH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RS1-PISTON-MOVEPLAN.
*> USING extending, facing, the piston x y z, the head cell is piston_head, the pushed count and cells, the destroyed count and cells, the origin ox oy oz added to the cell coordinates for the position hash,
*> *> the operation count and the operations out (section 6): op * 10000 + cell, op 1 head removed, 2 destroyed block written, 3 moving block at the destination, 4 head moving block, 5 vacated cell written, 6 shape updates of a vacated cell,
*> *> 7 destroyed cell notified, 8 pushed cell notified at its old position, 9 head notified. Cells are numbered (y - 1) * 256 + (z - 1) * 16 + x.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MD                   BINARY-LONG.
 01 WS-HX                  BINARY-LONG.
 01 WS-HY                  BINARY-LONG.
 01 WS-HZ                  BINARY-LONG.
 01 WS-MX                  BINARY-LONG.
 01 WS-MY                  BINARY-LONG.
 01 WS-MZ                  BINARY-LONG.
 01 WS-HIDX                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DY                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-AX                  BINARY-LONG.
 01 WS-AY                  BINARY-LONG.
 01 WS-AZ                  BINARY-LONG.
 01 WS-NV                  BINARY-LONG.
 01 WS-IDX                 BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-HASH                BINARY-LONG.
 01 WS-BUCKET              BINARY-LONG.
 01 WS-OLD.
    05 WS-OLDX             BINARY-LONG OCCURS 64 TIMES.
    05 WS-OLDY             BINARY-LONG OCCURS 64 TIMES.
    05 WS-OLDZ             BINARY-LONG OCCURS 64 TIMES.
    05 WS-ALIVE            BINARY-LONG OCCURS 64 TIMES.
    05 WS-KEY              BINARY-LONG OCCURS 64 TIMES.
 LINKAGE SECTION.
 01 L-EXT                  BINARY-LONG.
 01 L-F                    BINARY-LONG.
 01 L-PX                   BINARY-LONG.
 01 L-PY                   BINARY-LONG.
 01 L-PZ                   BINARY-LONG.
 01 L-HEAD                 BINARY-LONG.
 01 L-NPUSH                BINARY-LONG.
 01 L-PUSH.
    05 L-PUSH-E BINARY-LONG OCCURS 64 TIMES.
 01 L-NDEST                BINARY-LONG.
 01 L-DEST.
    05 L-DEST-E BINARY-LONG OCCURS 64 TIMES.
 01 L-OX                   BINARY-LONG.
 01 L-OY                   BINARY-LONG.
 01 L-OZ                   BINARY-LONG.
 01 L-N                    BINARY-LONG.
 01 L-OPS.
    05 L-OPS-E BINARY-LONG OCCURS 64 TIMES.
 PROCEDURE DIVISION USING L-EXT L-F L-PX L-PY L-PZ L-HEAD L-NPUSH L-PUSH L-NDEST L-DEST L-OX L-OY L-OZ L-N L-OPS.
     MOVE 0 TO L-N
     MOVE L-F TO WS-MD
     IF L-EXT = 0
         COMPUTE WS-MD = L-F + 1 - 2 * FUNCTION MOD(L-F, 2)
     END-IF
     CALL "PST-DIRECTION" USING L-F WS-HX WS-HY WS-HZ
     COMPUTE WS-HX = L-PX + WS-HX
     COMPUTE WS-HY = L-PY + WS-HY
     COMPUTE WS-HZ = L-PZ + WS-HZ
     COMPUTE WS-HIDX = (WS-HY - 1) * 256 + (WS-HZ - 1) * 16 + WS-HX
     CALL "PST-DIRECTION" USING WS-MD WS-MX WS-MY WS-MZ
     IF L-EXT = 0 AND L-HEAD = 1
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 10000 + WS-HIDX
     END-IF
     PERFORM VARYING WS-I FROM L-NDEST BY -1 UNTIL WS-I < 1
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 20000 + L-DEST-E(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > L-NPUSH
         COMPUTE WS-C = L-PUSH-E(WS-I) - 1
         DIVIDE WS-C BY 256 GIVING WS-Y REMAINDER WS-R
         DIVIDE WS-R BY 16 GIVING WS-Z REMAINDER WS-X
         COMPUTE WS-OLDX(WS-I) = WS-X + 1
         COMPUTE WS-OLDY(WS-I) = WS-Y + 1
         COMPUTE WS-OLDZ(WS-I) = WS-Z + 1
         MOVE 1 TO WS-ALIVE(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM L-NPUSH BY -1 UNTIL WS-I < 1
         COMPUTE WS-DX = WS-OLDX(WS-I) + WS-MX
         COMPUTE WS-DY = WS-OLDY(WS-I) + WS-MY
         COMPUTE WS-DZ = WS-OLDZ(WS-I) + WS-MZ
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 30000 + (WS-DY - 1) * 256 + (WS-DZ - 1) * 16 + WS-DX
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > L-NPUSH
             IF WS-ALIVE(WS-J) = 1 AND WS-OLDX(WS-J) = WS-DX AND WS-OLDY(WS-J) = WS-DY AND WS-OLDZ(WS-J) = WS-DZ
                 MOVE 0 TO WS-ALIVE(WS-J)
             END-IF
         END-PERFORM
     END-PERFORM
     IF L-EXT = 1
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 40000 + WS-HIDX
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > L-NPUSH
             IF WS-ALIVE(WS-J) = 1 AND WS-OLDX(WS-J) = WS-HX AND WS-OLDY(WS-J) = WS-HY AND WS-OLDZ(WS-J) = WS-HZ
                 MOVE 0 TO WS-ALIVE(WS-J)
             END-IF
         END-PERFORM
     END-IF
     MOVE 0 TO WS-NV
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > L-NPUSH
         IF WS-ALIVE(WS-J) = 1
             ADD 1 TO WS-NV
             COMPUTE WS-AX = WS-OLDX(WS-J) + L-OX
             COMPUTE WS-AY = WS-OLDY(WS-J) + L-OY
             COMPUTE WS-AZ = WS-OLDZ(WS-J) + L-OZ
             CALL "RS1-BLOCKPOS-HASH" USING WS-AX WS-AY WS-AZ WS-HASH WS-BUCKET
             COMPUTE WS-KEY(WS-NV) = WS-BUCKET * 64 + WS-J
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I >= WS-NV
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NV - WS-I
             IF WS-KEY(WS-J) > WS-KEY(WS-J + 1)
                 MOVE WS-KEY(WS-J) TO WS-T
                 MOVE WS-KEY(WS-J + 1) TO WS-KEY(WS-J)
                 MOVE WS-T TO WS-KEY(WS-J + 1)
             END-IF
         END-PERFORM
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NV
         COMPUTE WS-IDX = FUNCTION MOD(WS-KEY(WS-I), 64)
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 50000 + (WS-OLDY(WS-IDX) - 1) * 256 + (WS-OLDZ(WS-IDX) - 1) * 16 + WS-OLDX(WS-IDX)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NV
         COMPUTE WS-IDX = FUNCTION MOD(WS-KEY(WS-I), 64)
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 60000 + (WS-OLDY(WS-IDX) - 1) * 256 + (WS-OLDZ(WS-IDX) - 1) * 16 + WS-OLDX(WS-IDX)
     END-PERFORM
     PERFORM VARYING WS-I FROM L-NDEST BY -1 UNTIL WS-I < 1
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 70000 + L-DEST-E(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM L-NPUSH BY -1 UNTIL WS-I < 1
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 80000 + L-PUSH-E(WS-I)
     END-PERFORM
     IF L-EXT = 1
         ADD 1 TO L-N
         COMPUTE L-OPS-E(L-N) = 90000 + WS-HIDX
     END-IF
     GOBACK.
 END PROGRAM RS1-PISTON-MOVEPLAN.
