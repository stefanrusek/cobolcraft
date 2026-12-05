*> Implementation test of CC-0105 (docs/protocol/44-8 sections 15.7, 15.11.1, 15.11.2 and 15.11.3; client/src/entities-lerp.cob): which body rule and head
*> limit ENTITY-LERP-KIND gives a type, the phantom's rule, the backwards walk of a living entity that is no mob, and "keep within". The rows are set
*> directly: ENTITY-BODY-TICK reads only the row (acc_cc0105_body_yaw drives the rules through packets and client ticks).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTITY-BODY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY TESTLIB.
 01 WS-KEYS.
    05 FILLER              PIC X(22) VALUE "zombie".
    05 FILLER              PIC X(22) VALUE "cow".
    05 FILLER              PIC X(22) VALUE "armor_stand".
    05 FILLER              PIC X(22) VALUE "squid".
    05 FILLER              PIC X(22) VALUE "glow_squid".
    05 FILLER              PIC X(22) VALUE "ender_dragon".
    05 FILLER              PIC X(22) VALUE "endermite".
    05 FILLER              PIC X(22) VALUE "silverfish".
    05 FILLER              PIC X(22) VALUE "player".
    05 FILLER              PIC X(22) VALUE "mannequin".
    05 FILLER              PIC X(22) VALUE "phantom".
    05 FILLER              PIC X(22) VALUE "armadillo".
    05 FILLER              PIC X(22) VALUE "axolotl".
    05 FILLER              PIC X(22) VALUE "dolphin".
    05 FILLER              PIC X(22) VALUE "breeze".
    05 FILLER              PIC X(22) VALUE "camel".
    05 FILLER              PIC X(22) VALUE "frog".
    05 FILLER              PIC X(22) VALUE "goat".
    05 FILLER              PIC X(22) VALUE "ravager".
    05 FILLER              PIC X(22) VALUE "sniffer".
    05 FILLER              PIC X(22) VALUE "shulker".
    05 FILLER              PIC X(22) VALUE "oak_boat".
    05 FILLER              PIC X(22) VALUE "item".
 01 FILLER REDEFINES WS-KEYS.
    05 WS-KEY-OF           PIC X(22) OCCURS 23 TIMES.
 01 WS-KEY                 PIC X(22).
 01 WS-CATEGORY            PIC X(26).
 01 WS-I                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG VALUE 1.
 01 WS-PTR                 BINARY-LONG.
 01 WS-D1                  PIC 9.
 01 WS-E                   PIC -(4)9.
 01 WS-E2                  PIC -(4)9.99.
 01 WS-A                   FLOAT-LONG.
 01 WS-CENTRE              FLOAT-LONG.
 01 WS-MAX                 FLOAT-LONG.
 PROCEDURE DIVISION.
     MOVE "T" TO TL-MODE
     MOVE 1 TO EN-COUNT
     MOVE 1 TO EN-USED(1)

*>   15.11.1 and 15.11.3. The category of 21 section 2 matters only as "MISC or not" (ENTITY-LERP-KIND): the living types of MISC are named.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 23
         MOVE WS-KEY-OF(WS-I) TO WS-KEY
         MOVE "CREATURE" TO WS-CATEGORY
         IF WS-I = 3 OR WS-I = 9 OR WS-I = 10 OR WS-I > 20
             MOVE "MISC" TO WS-CATEGORY
         END-IF
         CALL "ENTITY-LERP-KIND" USING CLIENT-STATE WS-ROW WS-KEY WS-CATEGORY
         MOVE EN-BODY-RULE(1) TO WS-D1
         COMPUTE WS-E ROUNDED = EN-BODY-M(1)
         STRING WS-D1 "/" FUNCTION TRIM(WS-E) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     END-PERFORM
     MOVE "body rule/head limit of zombie cow armor_stand squid glow_squid ender_dragon endermite silverfish player mannequin phantom armadillo axolotl dolphin breeze camel frog goat ravager sniffer shulker oak_boat item" TO TL-CASE
     MOVE "1/75 1/75 0/75 0/75 0/75 0/75 0/75 0/75 2/75 2/75 3/75 1/32 1/1 1/1 1/30 1/30 1/5 1/15 1/45 1/50 0/75 0/75 0/75" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.11.1, the phantom: the head yaw is the body yaw of before, then the body yaw is the entity yaw.
     MOVE 3 TO EN-BODY-RULE(1)
     MOVE 10 TO EN-BODY-YAW(1)
     MOVE 50 TO EN-YAW(1)
     MOVE 70 TO EN-HEAD-YAW(1)
     CALL "ENTITY-BODY-TICK" USING CLIENT-STATE WS-ROW
     MOVE "body phantom: body 10, yaw 50, head 70 gives head 10 and body 50 (head/body)" TO TL-CASE
     MOVE "10.00/50.00" TO TL-EXPECTED
     PERFORM SHOW-HEAD-BODY
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.7 step 2: yaw 0, the tick's displacement 0.5 block towards -z: h = atan2(-0.5, 0) x 57.295776 - 90 = -180, g = 180, walking backwards, B = h - 180;
*>   the body at 30 turns 0.3 of the 30 degrees to it: 21. (Forwards B would be -180 and the body would end at the 50 degree limit.)
     MOVE 2 TO EN-BODY-RULE(1)
     MOVE 30 TO EN-BODY-YAW(1)
     MOVE 0 TO EN-YAW(1) EN-HEAD-YAW(1) EN-SW-ANIM(1)
     MOVE 0 TO EN-X(1) EN-OX(1) EN-Z(1)
     MOVE 0.5 TO EN-OZ(1)
     CALL "ENTITY-BODY-TICK" USING CLIENT-STATE WS-ROW
     MOVE "body player: walking backwards (yaw 0, moving towards -z) the body turns towards the yaw side, 30 to 21 (head/body)" TO TL-CASE
     MOVE "0.00/21.00" TO TL-EXPECTED
     PERFORM SHOW-HEAD-BODY
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.11 "keep within".
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     MOVE 350 TO WS-A
     MOVE 0 TO WS-CENTRE
     MOVE 75 TO WS-MAX
     PERFORM SHOW-WITHIN
     MOVE 100 TO WS-A
     PERFORM SHOW-WITHIN
     MOVE -100 TO WS-A
     PERFORM SHOW-WITHIN
     MOVE 40 TO WS-A
     MOVE 0 TO WS-MAX
     PERFORM SHOW-WITHIN
     MOVE "within: 350 about 0 by 75 is -10 (the same angle), 100 is 75, -100 is -75; with max 0 the centre" TO TL-CASE
     MOVE "-10.00 75.00 -75.00 0.00" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-HEAD-BODY.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     COMPUTE WS-E2 ROUNDED = EN-HEAD-YAW(1)
     STRING FUNCTION TRIM(WS-E2) "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     COMPUTE WS-E2 ROUNDED = EN-BODY-YAW(1)
     STRING FUNCTION TRIM(WS-E2) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR.

 SHOW-WITHIN.
     CALL "ENTITY-YAW-WITHIN" USING WS-A WS-CENTRE WS-MAX
     IF WS-PTR > 1
         ADD 1 TO WS-PTR
     END-IF
     COMPUTE WS-E2 ROUNDED = WS-A
     STRING FUNCTION TRIM(WS-E2) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR.
 END PROGRAM TEST-ENTITY-BODY.
