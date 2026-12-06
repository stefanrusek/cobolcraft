*> Implementation test of the first-person water overlay (client/src/water-overlay.cob; docs/protocol/57-client-closures-1-rendering-and-animation.md
*> sections 1.5, 1.6a and the worked examples 5 to 7 of 1.7). WATER-OVERLAY-TEXTURE-BUILD loads assets/minecraft/textures/misc/underwater.png of the
*> pack stack into UW (texture 7, marked for upload); WATER-OVERLAY-MESH builds the one quad of the frame (RL-HW): x, y from -1 to 1 at z = -0.5, texture
*> coordinates (uO + 4, vO + 4), (uO, vO + 4), (uO, vO), (uO + 4, vO) with uO = -yaw / 64 and vO = pitch / 64, alpha floor(0.1 x 255) / 255 = 25 / 255,
*> red = green = blue = floor(b0 x 255) / 255 with b0 = c + a x (1 - c), c = l / (4 - 3 l), l = L / 15, L the raw brightness of the cell of the eye and a the
*> dimension type's ambient_light. No replica chunk is loaded here: every cell has sky light 15 and no block light, so L is 15 less the sky darkness of
*> the time (0 by day, 11 at night), or 0 in a dimension without a sky.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-WATER-OVERLAY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-water-overlay".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 31.
 01 WS-NAMES               PIC X(256) VALUE "underwater".
 01 WS-IDS                 PIC X(256) VALUE "file/underwater".
 01 WS-WORLD               BINARY-LONG VALUE 1.
 01 WS-P1                  PIC 9(4).
 01 WS-P2                  PIC 9(4).
 01 WS-P3                  PIC 9(4).
 01 WS-P4                  PIC 9(4).
 01 WS-N                   PIC 9.
 01 WS-I                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-E1                  PIC -9.9(5).
 01 WS-E2                  PIC -9.9(5).
 01 WS-E3                  PIC -9.9(5).
 01 WS-E4                  PIC -9.9(5).
 01 WS-CORNERS             PIC X(4) VALUE "1236".
 01 B-IMG                  PIC X(1024) BASED.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE 0 TO PK-COUNT
     CALL "WATER-OVERLAY-TEXTURE-BUILD" USING CLIENT-STATE
     MOVE "T" TO TL-MODE
     MOVE "water overlay texture: no pack gives it, nothing is loaded" TO TL-CASE
     MOVE UW-W TO WS-P1
     MOVE SPACES TO TL-OBSERVED
     STRING WS-P1 " " AT-UPLOAD(8) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "0000 0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The view of worked example 5: yaw 90, pitch 30, first person, survival, the eyes in water, by day.
     MOVE 1 TO PL-EYES-WATER PL-HAS-SKY
     MOVE 0 TO CL-CAMERA PL-MODE PL-SLEEP PL-AMBIENT
     MOVE 6000 TO PL-TIME
     MOVE 0.5 TO PL-X PL-Z
     MOVE 10 TO PL-Y
     MOVE 90 TO PL-YAW
     MOVE 30 TO PL-PITCH
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: without the texture nothing is drawn, though the eyes are in water" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-PACK-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH WS-NAMES
     CALL "TEST-PACK-ENABLE" USING CLIENT-STATE WS-IDS
     CALL "WATER-OVERLAY-TEXTURE-BUILD" USING CLIENT-STATE
     MOVE "water overlay texture: the pack's underwater.png is 16 x 16 and marked for upload" TO TL-CASE
     MOVE UW-W TO WS-P1
     MOVE UW-H TO WS-P2
     MOVE SPACES TO TL-OBSERVED
     STRING WS-P1 "x" WS-P2 " " AT-UPLOAD(8) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "0016x0016 1" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     SET ADDRESS OF B-IMG TO UW-ADDR
     MOVE "water overlay texture: its pixel (3, 2) is 30, 20, 200, 105" TO TL-CASE
     COMPUTE WS-P1 = FUNCTION ORD(B-IMG((2 * 16 + 3) * 4 + 1:1)) - 1
     COMPUTE WS-P2 = FUNCTION ORD(B-IMG((2 * 16 + 3) * 4 + 2:1)) - 1
     COMPUTE WS-P3 = FUNCTION ORD(B-IMG((2 * 16 + 3) * 4 + 3:1)) - 1
     COMPUTE WS-P4 = FUNCTION ORD(B-IMG((2 * 16 + 3) * 4 + 4:1)) - 1
     MOVE SPACES TO TL-OBSERVED
     STRING WS-P1 "," WS-P2 "," WS-P3 "," WS-P4 DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "0030,0020,0200,0105" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WATER-OVERLAY-TEXTURE-BUILD" USING CLIENT-STATE
     MOVE "water overlay texture: built again (the old image freed) the size stays" TO TL-CASE
     MOVE UW-W TO WS-P1
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-P1 TO TL-OBSERVED
     MOVE "0016" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   TEST-PACK-START made a new client: the view of example 5 again.
     MOVE 1 TO PL-EYES-WATER PL-HAS-SKY
     MOVE 0 TO CL-CAMERA PL-MODE PL-SLEEP PL-AMBIENT
     MOVE 6000 TO PL-TIME
     MOVE 0.5 TO PL-X PL-Z
     MOVE 10 TO PL-Y
     MOVE 90 TO PL-YAW
     MOVE 30 TO PL-PITCH
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: the eyes in water in first person give one quad (six vertices: corners 1 2 3 1 3 4)" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "6" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "water overlay: the corners are (-1, -1), (1, -1), (1, 1), (-1, 1) at z -0.5, vertices 4 and 5 repeat corners 1 and 3" TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-V
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
         COMPUTE WS-E1 ROUNDED = RL-HW-X(WS-I)
         COMPUTE WS-E2 ROUNDED = RL-HW-Y(WS-I)
         COMPUTE WS-E3 ROUNDED = RL-HW-Z(WS-I)
         STRING WS-E1(1:2) WS-E2(1:2) WS-E3(1:4) " " DELIMITED BY SIZE INTO TL-OBSERVED POINTER WS-V
     END-PERFORM
     MOVE "-1-1-0.5  1-1-0.5  1 1-0.5 -1-1-0.5  1 1-0.5 -1 1-0.5" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "water overlay: at yaw 90 and pitch 30 the texture coordinates are those of example 5 (uO -1.40625, vO 0.46875)" TO TL-CASE
     PERFORM UV-TEXT
     MOVE " 2.59375  4.46875|-1.40625  4.46875|-1.40625  0.46875| 2.59375  0.46875|" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "water overlay: by day under the open sky (L 15) the colour is white with alpha 25 / 255 (0x19FFFFFF), no brightness or sky term but 1 and 0" TO TL-CASE
     PERFORM COLOUR-TEXT
     MOVE " 1.00000  1.00000  1.00000  0.09804" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 106 TO PL-YAW
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: at yaw 106 the pattern has moved a quarter repeat (example 6: uO -1.65625)" TO TL-CASE
     PERFORM UV-TEXT
     MOVE " 2.34375  4.46875|-1.65625  4.46875|-1.65625  0.46875| 2.34375  0.46875|" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The light at the eye: L 4 at night (15 less the sky darkness 11): c = (4 / 15) / (4 - 0.8) = 0.083333, channel floor(21.25) = 21.
     MOVE 18000 TO PL-TIME
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: at night under the open sky (L 4) the channels are 21 / 255" TO TL-CASE
     PERFORM COLOUR-TEXT
     MOVE " 0.08235  0.08235  0.08235  0.09804" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   L 9 at tick 23000: c = 0.6 / 2.2 = 0.272727, channel floor(69.5) = 69.
     MOVE 23000 TO PL-TIME
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: at tick 23000 under the open sky (L 9) the channels are 69 / 255" TO TL-CASE
     PERFORM COLOUR-TEXT
     MOVE " 0.27059  0.27059  0.27059  0.09804" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6000 TO PL-TIME
     MOVE 0 TO PL-HAS-SKY
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: with L 0 and ambient light 0 the colour is black (0x19000000)" TO TL-CASE
     PERFORM COLOUR-TEXT
     MOVE " 0.00000  0.00000  0.00000  0.09804" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0.1 TO PL-AMBIENT
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: with L 0 and the nether's ambient light 0.1 the channels are 25 / 255 (0x19191919)" TO TL-CASE
     PERFORM COLOUR-TEXT
     MOVE " 0.09804  0.09804  0.09804  0.09804" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0.25 TO PL-AMBIENT
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: with L 0 and the end's ambient light 0.25 the channels are 63 / 255 (0x193F3F3F)" TO TL-CASE
     PERFORM COLOUR-TEXT
     MOVE " 0.24706  0.24706  0.24706  0.09804" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-AMBIENT
     MOVE 1 TO PL-HAS-SKY

*>   What draws nothing (example 6 and section 1.6a): third person, a spectator, sleeping, the eyes out of water, no world behind the screen.
     MOVE 1 TO CL-CAMERA
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: in third person nothing is drawn" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CL-CAMERA
     MOVE 3 TO PL-MODE
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: for a spectator nothing is drawn" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-MODE
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: in creative mode it is drawn" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "6" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-MODE
     MOVE 1 TO PL-SLEEP
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: while sleeping nothing is drawn" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-SLEEP
     MOVE 0 TO PL-EYES-WATER
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: with the eyes out of water nothing is drawn" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-EYES-WATER
     MOVE 0 TO WS-WORLD
     CALL "WATER-OVERLAY-MESH" USING CLIENT-STATE WS-WORLD
     MOVE "water overlay: with no world behind the screen nothing is drawn" TO TL-CASE
     PERFORM COUNT-TEXT
     MOVE "0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 COUNT-TEXT.
     MOVE "T" TO TL-MODE
     MOVE RL-HW-COUNT TO WS-N
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-N TO TL-OBSERVED.

*> The texture coordinates of the corners 1 to 4 (vertices 1, 2, 3 and 6).
 UV-TEXT.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-V
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         MOVE WS-CORNERS(WS-I:1) TO WS-N
         COMPUTE WS-E1 ROUNDED = RL-HW-U(WS-N)
         COMPUTE WS-E2 ROUNDED = RL-HW-V(WS-N)
         STRING WS-E1 " " WS-E2 "|" DELIMITED BY SIZE INTO TL-OBSERVED POINTER WS-V
     END-PERFORM.

*> Red, green, blue and alpha of the first vertex; the other five have the same, brightness 1 and sky term 0 (else "differ" is shown).
 COLOUR-TEXT.
     MOVE "T" TO TL-MODE
     COMPUTE WS-E1 ROUNDED = RL-HW-R(1)
     COMPUTE WS-E2 ROUNDED = RL-HW-G(1)
     COMPUTE WS-E3 ROUNDED = RL-HW-BLUE(1)
     COMPUTE WS-E4 ROUNDED = RL-HW-A(1)
     MOVE SPACES TO TL-OBSERVED
     STRING WS-E1 " " WS-E2 " " WS-E3 " " WS-E4 DELIMITED BY SIZE INTO TL-OBSERVED
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
         IF RL-HW-R(WS-I) NOT = RL-HW-R(1) OR RL-HW-G(WS-I) NOT = RL-HW-R(1) OR RL-HW-BLUE(WS-I) NOT = RL-HW-R(1)
                 OR RL-HW-A(WS-I) NOT = RL-HW-A(1) OR RL-HW-B(WS-I) NOT = 1 OR RL-HW-SKY(WS-I) NOT = 0
             MOVE "differ" TO TL-OBSERVED
         END-IF
     END-PERFORM.
 END PROGRAM TEST-WATER-OVERLAY.
 COPY CLTEST.
 COPY PACKTEST.
