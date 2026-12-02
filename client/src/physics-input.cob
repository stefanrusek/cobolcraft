*> The local player's input of one client tick (docs/protocol/59-player-movement-simulation.md sections 2.2, 3.1 and 3.2;
*> specs/003-vanilla-movement/data-model.md section 1).
*>   PHYS-KEYS USING CLIENT-STATE, mx, mz, jump, shift (BINARY-LONG out): the keys of the tick (59 section 2.2 step 12). On the
*>     world screen mx is +1 with left only, -1 with right only, mz +1 with forward only, -1 with backward only (59 section 3.1);
*>     jump is 1 while Space is held or when a Space press came since the last tick (the latch PL-JUMP, set by PHYS-INPUT in
*>     the frames between two ticks and cleared here); shift is the sneak key. On any other screen all four are 0 and the
*>     latch is cleared.
*>   PHYS-MOVE-INPUT USING CLIENT-STATE, mx, mz, jump, shift: the input applied (step 24): the move vector of 59 section 3.1
*>     (MOTION-KEY-VECTOR) with the modifiers of 59 section 3.2 (MOTION-MODIFY-INPUT: 0.98, moving slowly with the crouching flag
*>     PL-SNEAK-FLAG, the square correction) becomes the strafe and forward impulses PL-STRAFE and PL-FORWARD; PL-JUMPING
*>     and PL-SHIFT take the keys. The attributes and effects the engine reads are set: movement speed 0.1 as a single
*>     (0.13000001 sprinting; 59 section 4.1), sneaking speed 0.3, no Jump Boost and no Levitation (-1), the fall mode of
*>     the client (0).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-KEYS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-KJ                  BINARY-LONG.
 01 WS-KF                  BINARY-LONG.
 01 WS-KB                  BINARY-LONG.
 01 WS-KL                  BINARY-LONG.
 01 WS-KR                  BINARY-LONG.
 01 WS-KS                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MX                   BINARY-LONG.
 01 L-MZ                   BINARY-LONG.
 01 L-JUMP                 BINARY-LONG.
 01 L-SHIFT                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-MX L-MZ L-JUMP L-SHIFT.
     MOVE 0 TO L-MX L-MZ L-JUMP L-SHIFT
     IF SM-SCREEN = SCR-WORLD
         MOVE KB-CODE(KB-JUMP) TO WS-KJ
         MOVE KB-CODE(KB-FORWARD) TO WS-KF
         MOVE KB-CODE(KB-BACK) TO WS-KB
         MOVE KB-CODE(KB-LEFT) TO WS-KL
         MOVE KB-CODE(KB-RIGHT) TO WS-KR
         MOVE KB-CODE(KB-SNEAK) TO WS-KS
         COMPUTE L-MZ = IN-KEY-DOWN(WS-KF + 1) - IN-KEY-DOWN(WS-KB + 1)
         COMPUTE L-MX = IN-KEY-DOWN(WS-KL + 1) - IN-KEY-DOWN(WS-KR + 1)
         MOVE IN-KEY-DOWN(WS-KS + 1) TO L-SHIFT
         MOVE PL-JUMP TO L-JUMP
         IF IN-KEY-DOWN(WS-KJ + 1) = 1
             MOVE 1 TO L-JUMP
         END-IF
     END-IF
     MOVE 0 TO PL-JUMP
     GOBACK.
 END PROGRAM PHYS-KEYS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-MOVE-INPUT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-ITEM                FLOAT-LONG VALUE 1.
 01 WS-SLOW                BINARY-LONG.
 01 WS-F                   FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MX                   BINARY-LONG.
 01 L-MZ                   BINARY-LONG.
 01 L-JUMP                 BINARY-LONG.
 01 L-SHIFT                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-MX L-MZ L-JUMP L-SHIFT.
     MOVE 0.1 TO WS-F
     IF PL-SPRINTING = 1
         MOVE 0.13000001 TO WS-F
     END-IF
     MOVE WS-F TO PL-ATTR-SPEED
     MOVE 0.3 TO PL-ATTR-SNEAK
     MOVE -1 TO PL-JUMP-BOOST PL-LEVITATION
     MOVE 0 TO PL-FALL-MODE
     MOVE PL-SNEAK-FLAG TO WS-SLOW
     CALL "MOTION-KEY-VECTOR" USING L-MX L-MZ WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW PL-ATTR-SNEAK
     MOVE WS-X TO PL-STRAFE
     MOVE WS-Z TO PL-FORWARD
     MOVE L-JUMP TO PL-JUMPING
     MOVE L-SHIFT TO PL-SHIFT
     GOBACK.
 END PROGRAM PHYS-MOVE-INPUT.
