*> Live pistons, part 1: the helpers and the structure resolver over the world (docs/protocol/30-redstone-3-pistons.md sections 1, 4 and 5). The plain-number programs of redstone-30-3.cob (RS1-PSR-*)
*> work on a grid of kind codes; these read the blocks of the level: the push reaction and the block entity test of 5.1 come from the block table (CB-PUSH of BLOCKS-PUSH-OF, BE-BLOCK-TYPE).
*>   PST-IDS-ENSURE                                          resolves the slime and honey blocks from the open block table (once per CB-EPOCH)
*>   PST-FACING-OF USING state, facing out                   the facing property as a direction number (0 down, 1 up, 2 north, 3 south, 4 west, 5 east)
*>   PST-STATE-OF USING block (1 sticky_piston, 2 piston, 3 piston_head, 4 moving_piston), facing, extended or short, type (0 normal, 1 sticky), state out
*> The structure resolver (PST-RESOLVE, PST-PUSHABLE and their helpers) is content/src/piston-resolve.cob; the lists are in content/copy/PSTATE.cpy.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-IDS-ENSURE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CBLOCKS.
 COPY PSTATE.
 01 WS-I                   BINARY-LONG.
 01 WS-BARE                PIC X(48).
 PROCEDURE DIVISION.
     IF PS-EPOCH = CB-EPOCH
         GOBACK
     END-IF
     MOVE CB-EPOCH TO PS-EPOCH
     MOVE -1 TO PS-SLIME PS-HONEY
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CB-BLOCK-COUNT
         CALL "KEY-BARE" USING CB-KEY(WS-I) WS-BARE
         IF WS-BARE = "slime_block"
             COMPUTE PS-SLIME = WS-I - 1
         END-IF
         IF WS-BARE = "honey_block"
             COMPUTE PS-HONEY = WS-I - 1
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PST-IDS-ENSURE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-FACING-OF.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NAME                PIC X(16) VALUE "facing".
 01 WS-KEEP                PIC X(16) VALUE "keep".
 01 WS-NEW                 BINARY-LONG.
 01 WS-OLD                 PIC X(16).
 LINKAGE SECTION.
 01 L-STATE                BINARY-LONG.
 01 L-FACING               BINARY-LONG.
 PROCEDURE DIVISION USING L-STATE L-FACING.
     CALL "SW-SET-PROP" USING L-STATE WS-NAME WS-KEEP WS-NEW WS-OLD
     EVALUATE WS-OLD
         WHEN "down"
             MOVE 0 TO L-FACING
         WHEN "up"
             MOVE 1 TO L-FACING
         WHEN "north"
             MOVE 2 TO L-FACING
         WHEN "south"
             MOVE 3 TO L-FACING
         WHEN "west"
             MOVE 4 TO L-FACING
         WHEN OTHER
             MOVE 5 TO L-FACING
     END-EVALUATE
     GOBACK.
 END PROGRAM PST-FACING-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-STATE-OF.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160).
 01 WS-FACE                PIC X(5).
 01 WS-FLAG                PIC X(5).
 01 WS-TYPE                PIC X(6).
 LINKAGE SECTION.
 01 L-BLOCK                BINARY-LONG.
 01 L-FACING               BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-BLOCK L-FACING L-FLAG L-TYPE L-STATE.
     EVALUATE L-FACING
         WHEN 0
             MOVE "down" TO WS-FACE
         WHEN 1
             MOVE "up" TO WS-FACE
         WHEN 2
             MOVE "north" TO WS-FACE
         WHEN 3
             MOVE "south" TO WS-FACE
         WHEN 4
             MOVE "west" TO WS-FACE
         WHEN OTHER
             MOVE "east" TO WS-FACE
     END-EVALUATE
     MOVE "false" TO WS-FLAG
     IF L-FLAG = 1
         MOVE "true" TO WS-FLAG
     END-IF
     MOVE "normal" TO WS-TYPE
     IF L-TYPE = 1
         MOVE "sticky" TO WS-TYPE
     END-IF
     MOVE SPACES TO WS-KEY WS-PAIRS
     EVALUATE L-BLOCK
         WHEN 1
             MOVE "sticky_piston" TO WS-KEY
             STRING "extended=" FUNCTION TRIM(WS-FLAG) ",facing=" FUNCTION TRIM(WS-FACE) DELIMITED BY SIZE INTO WS-PAIRS
         WHEN 2
             MOVE "piston" TO WS-KEY
             STRING "extended=" FUNCTION TRIM(WS-FLAG) ",facing=" FUNCTION TRIM(WS-FACE) DELIMITED BY SIZE INTO WS-PAIRS
         WHEN 3
             MOVE "piston_head" TO WS-KEY
             STRING "facing=" FUNCTION TRIM(WS-FACE) ",short=" FUNCTION TRIM(WS-FLAG) ",type=" FUNCTION TRIM(WS-TYPE)
                 DELIMITED BY SIZE INTO WS-PAIRS
         WHEN OTHER
             MOVE "moving_piston" TO WS-KEY
             STRING "facing=" FUNCTION TRIM(WS-FACE) ",type=" FUNCTION TRIM(WS-TYPE) DELIMITED BY SIZE INTO WS-PAIRS
     END-EVALUATE
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS L-STATE
     GOBACK.
 END PROGRAM PST-STATE-OF.
