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
*>   PHYS-SPRINT USING CLIENT-STATE, mx, mz, jump, shift (the keys of the tick): the sprint of 59 section 5 in ticks. Step 9 of
*>     section 2.2: the sprint-trigger counter PL-SPRINT-TRIG counts down. Step 15: it is cleared when shift was held the tick
*>     before, an item is used or backward is held. Step 16: the start (5.2: may start of 5.1; a press of forward with the counter
*>     above 0 sprints, else sets it to the window of 7 ticks; the sprint key held sprints), then the stop (5.3: not swimming, when
*>     sprinting is not possible, without a forward impulse, or at a horizontal collision that is not minor, both flags of the
*>     last move; swimming, when not possible, out of water, or without a forward impulse off the ground with shift up). The keys
*>     become the old keys PL-OLD-FWD and PL-OLD-SHIFT; the movement speed attribute PL-ATTR-SPEED takes the sprint state. Player Command goes out with the position (CLP-MOVE-SEND).
*>   PHYS-FLY-TOGGLE USING CLIENT-STATE, jump (the key of the tick), the world access: the flight toggle of 59 section 7.8
*>     (step 17), only with mayfly. A spectator who is not flying flies at once. Otherwise, on a rising edge of jump (PL-OLD-JUMP 0):
*>     with the counter PL-FLY-TRIG 0 it becomes 7; else, not swimming, the flying flag is toggled, a Player now flying on the
*>     ground does a ground jump (MOTION-GROUND-JUMP), Player Abilities is sent and the counter becomes 0. Then the counter counts
*>     down (step 21) and the key becomes the old key.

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
 01 WS-WEAVING             BINARY-LONG VALUE 36.
 01 WS-I                   BINARY-LONG.
 01 WS-ROW                 PIC X(270).
 01 WS-VIEW REDEFINES WS-ROW.
    05 FILLER              PIC X(4).
    05 WS-R-KEY            PIC X(38).
    05 FILLER              PIC X(228).
 01 WS-STATUS              BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MX                   BINARY-LONG.
 01 L-MZ                   BINARY-LONG.
 01 L-JUMP                 BINARY-LONG.
 01 L-SHIFT                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-MX L-MZ L-JUMP L-SHIFT.
     CALL "PHYS-ATTRIBUTES" USING CLIENT-STATE
     MOVE 0 TO PL-FALL-MODE
*>   Data-model section 5: leather boots in the feet slot of the inventory replica (59 section 10.6); the Weaving effect of the
*>   effect list (mob effect 36; 44 part x1 section 2.4).
     MOVE 0 TO PL-SNOW-BOOTS PL-WEAVING
     IF IX-COUNT(4) > 0
         CALL "CONTENT-ITEM-BY-ID" USING IX-ITEM(4) WS-ROW WS-STATUS
         IF WS-STATUS = 0 AND WS-R-KEY = "leather_boots"
             MOVE 1 TO PL-SNOW-BOOTS
         END-IF
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EF-COUNT
         IF EF-ID(WS-I) = WS-WEAVING
             MOVE 1 TO PL-WEAVING
         END-IF
     END-PERFORM
     MOVE PL-SNEAK-FLAG TO WS-SLOW
     CALL "MOTION-KEY-VECTOR" USING L-MX L-MZ WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW PL-ATTR-SNEAK
     MOVE WS-X TO PL-STRAFE
     MOVE WS-Z TO PL-FORWARD
     MOVE L-JUMP TO PL-JUMPING
     MOVE L-SHIFT TO PL-SHIFT
     GOBACK.
 END PROGRAM PHYS-MOVE-INPUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-SPRINT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-K                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-FWD                 BINARY-LONG.
 01 WS-BACK                BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-MAY-FLY             BINARY-LONG.
 01 WS-BASE                BINARY-LONG.
 01 WS-CAN                 BINARY-LONG.
 01 WS-ITEM                BINARY-LONG.
 01 WS-SLOW                BINARY-LONG.
 01 WS-WINDOW              BINARY-LONG VALUE 7.
 01 WS-BLINDNESS           BINARY-LONG VALUE 14.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MX                   BINARY-LONG.
 01 L-MZ                   BINARY-LONG.
 01 L-JUMP                 BINARY-LONG.
 01 L-SHIFT                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-MX L-MZ L-JUMP L-SHIFT.
     IF PL-SPRINT-TRIG > 0
         SUBTRACT 1 FROM PL-SPRINT-TRIG
     END-IF
     MOVE 0 TO WS-FWD WS-BACK WS-KEY WS-ITEM WS-SLOW
     IF L-MZ > 0
         MOVE 1 TO WS-FWD
     END-IF
     IF SM-SCREEN = SCR-WORLD
         MOVE KB-CODE(KB-BACK) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO WS-BACK
         MOVE KB-CODE(KB-SPRINT) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO WS-KEY
     END-IF
     IF PL-EATING = 1 OR PL-USING = 1 OR PL-USE-KIND > 0
         MOVE 1 TO WS-ITEM
     END-IF
*>   Moving slowly: the crouching flag, or the swimming pose outside water.
     IF PL-SNEAK-FLAG = 1 OR (PL-POSE = 5 AND PL-IN-WATER = 0)
         MOVE 1 TO WS-SLOW
     END-IF
*>   Sprint possible (5.1): WS-BASE with the flag true, WS-CAN with the flying flag.
     COMPUTE WS-MAY-FLY = PL-ABILITIES / 4
     COMPUTE WS-MAY-FLY = FUNCTION MOD(WS-MAY-FLY, 2)
     MOVE 1 TO WS-BASE
     IF PL-FOOD <= CL-SPRINT-FOOD AND WS-MAY-FLY = 0
         MOVE 0 TO WS-BASE
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EF-COUNT
         IF EF-ID(WS-I) = WS-BLINDNESS
             MOVE 0 TO WS-BASE
         END-IF
     END-PERFORM
     MOVE WS-BASE TO WS-CAN
     IF PL-FLYING = 0 AND PL-IN-WATER = 1 AND PL-UNDER-WATER = 0
         MOVE 0 TO WS-CAN
     END-IF
*>   Step 15.
     IF PL-OLD-SHIFT = 1 OR WS-ITEM = 1 OR WS-BACK = 1
         MOVE 0 TO PL-SPRINT-TRIG
     END-IF
*>   Step 16: the start.
     IF PL-SPRINTING = 0 AND WS-FWD = 1 AND WS-CAN = 1 AND WS-ITEM = 0
             AND (PL-GLIDING = 0 OR PL-UNDER-WATER = 1) AND (WS-SLOW = 0 OR PL-UNDER-WATER = 1)
         IF PL-OLD-FWD = 0
             IF PL-SPRINT-TRIG > 0
                 MOVE 1 TO PL-SPRINTING
             ELSE
                 MOVE WS-WINDOW TO PL-SPRINT-TRIG
             END-IF
         END-IF
         IF WS-KEY = 1
             MOVE 1 TO PL-SPRINTING
         END-IF
     END-IF
*>   Step 16: the stop.
     IF PL-SPRINTING = 1
         IF PL-SWIMMING = 0
             IF WS-CAN = 0 OR WS-FWD = 0 OR (PL-HCOLL = 1 AND PL-MINOR = 0)
                 MOVE 0 TO PL-SPRINTING
             END-IF
         ELSE
             IF WS-BASE = 0 OR PL-IN-WATER = 0 OR (WS-FWD = 0 AND PL-ON-GROUND = 0 AND L-SHIFT = 0)
                 MOVE 0 TO PL-SPRINTING
             END-IF
         END-IF
     END-IF
*>   The sprint modifier is on the movement speed attribute at once (5.3): every tick has the attribute of its sprint state.
     CALL "PHYS-ATTRIBUTES" USING CLIENT-STATE
     MOVE WS-FWD TO PL-OLD-FWD
     MOVE L-SHIFT TO PL-OLD-SHIFT
     GOBACK.
 END PROGRAM PHYS-SPRINT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-FLY-TOGGLE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MAY-FLY             BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-WINDOW              BINARY-LONG VALUE 7.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-JUMP                 BINARY-LONG.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING CLIENT-STATE L-JUMP MW-WORLD.
     COMPUTE WS-MAY-FLY = PL-ABILITIES / 4
     COMPUTE WS-MAY-FLY = FUNCTION MOD(WS-MAY-FLY, 2)
     IF WS-MAY-FLY = 1
         EVALUATE TRUE
             WHEN PL-MODE = 3
                 IF PL-FLYING = 0
                     MOVE 1 TO PL-FLYING
                     CALL "CLP-SEND-ABILITIES" USING CLIENT-STATE WS-CONN
                 END-IF
             WHEN L-JUMP = 1 AND PL-OLD-JUMP = 0 AND PL-FLY-TRIG = 0
                 MOVE WS-WINDOW TO PL-FLY-TRIG
             WHEN L-JUMP = 1 AND PL-OLD-JUMP = 0 AND PL-SWIMMING = 0
                 COMPUTE PL-FLYING = 1 - PL-FLYING
                 IF PL-FLYING = 1 AND PL-ON-GROUND = 1
                     CALL "MOTION-GROUND-JUMP" USING PL-MOTION MW-WORLD
                 END-IF
                 CALL "CLP-SEND-ABILITIES" USING CLIENT-STATE WS-CONN
                 MOVE 0 TO PL-FLY-TRIG
         END-EVALUATE
     END-IF
     IF PL-FLY-TRIG > 0
         SUBTRACT 1 FROM PL-FLY-TRIG
     END-IF
     MOVE L-JUMP TO PL-OLD-JUMP
     GOBACK.
 END PROGRAM PHYS-FLY-TOGGLE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-ATTRIBUTES.
*> USING CLIENT-STATE: the attributes and effects of the motion state for this tick (59 sections 11.1 and 11.5). A change of the
*> sprint flag since the last call adds or removes minecraft:sprinting (+0.30000001192092896, multiply total) on the movement
*> speed (5.3); a modifier taken away by Update Attributes is not added again while the flag stays. The attribute values are copied
*> from the attribute map, the movement speed as the float movement uses (11.3); the effects come from the effect list.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ID                  PIC X(64) VALUE "minecraft:sprinting".
 01 WS-AMOUNT              FLOAT-LONG VALUE 0.30000001192092896.
 01 WS-OP                  BINARY-LONG VALUE 2.
 01 WS-VALUE               FLOAT-LONG.
 01 WS-SINGLE              FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 2 TO WS-ROW
     IF PL-SPRINTING NOT = PL-SPRINT-SEEN
         CALL "ATTR-MAP-MODIFIER" USING CLIENT-STATE WS-ROW WS-ID WS-AMOUNT WS-OP PL-SPRINTING
         MOVE PL-SPRINTING TO PL-SPRINT-SEEN
     END-IF
     CALL "ATTR-MAP-VALUE" USING CLIENT-STATE WS-ROW WS-VALUE
     MOVE WS-VALUE TO WS-SINGLE
     MOVE WS-SINGLE TO PL-ATTR-SPEED
     MOVE 4 TO WS-ROW
     CALL "ATTR-MAP-VALUE" USING CLIENT-STATE WS-ROW PL-ATTR-SNEAK
     MOVE 5 TO WS-ROW
     CALL "ATTR-MAP-VALUE" USING CLIENT-STATE WS-ROW PL-ATTR-WATER
     MOVE 1 TO WS-ROW
     CALL "ATTR-MAP-VALUE" USING CLIENT-STATE WS-ROW PL-ATTR-EFFICIENCY
     CALL "EFFECTS-MOTION" USING CLIENT-STATE
     GOBACK.
 END PROGRAM PHYS-ATTRIBUTES.
