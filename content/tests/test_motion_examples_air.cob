*> Implementation test of MOTION-TRAVEL (content/src/motion-travel.cob), air and ground branch, through a test world (MOWORLD.cpy)
*> of the standard set: every row of the worked tables of docs/protocol/59-player-movement-simulation.md section 7.2 (start, stop
*> and sprint on ordinary ground; ordinary ground onto ice and releasing on ice; back onto ordinary ground; the sprint jump and the
*> walking jump; air control and free fall), the unloaded-chunk rule and the vertical rule of step 6 with Levitation and Slow
*> Falling. Values at every tick to 7 decimals. A steady speed is reached by walking, not set.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-AIR.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-SPRINT               BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET

*>   Start, stop, sprint on ordinary ground.
     PERFORM STONE-WORLD
     MOVE 0 TO WS-SPRINT
     PERFORM GROUND-PLAYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "air 59 7.2 worked: from rest, forward held" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.0980000 0.1515080 0.1807234 0.1966750 0.2053846 0.2101400 0.2127364 0.2141541" TO WS-LIST
     MOVE 2 TO WS-KIND2
     MOVE "0.0535080 0.0827234 0.0986750 0.1073846 0.1121400 0.1147364 0.1161541 0.1169282" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "air 59 7.2 worked: steady walk" TO WS-NAME
     MOVE "0.2158591" TO WS-LIST
     MOVE "0.1178591" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-FORWARD WS-TOTAL
     MOVE "air 59 7.2 worked: release from steady" TO WS-NAME
     MOVE "0.1178591 0.0643511 0.0351357 0.0191841 0.0104745 0.0057191 0.0031226 0 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "air 59 7.2 worked: release from steady: total 0.2558461 blocks" TO TL-CASE
     MOVE 0.2558461 TO WS-WANT
     MOVE WS-TOTAL TO WS-GOT
     PERFORM NEAR-TOTAL
     MOVE "air 59 7.2 worked: on the ground each tick ends with vy -0.0784" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM STONE-WORLD
     MOVE 1 TO WS-SPRINT
     PERFORM GROUND-PLAYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "air 59 7.2 worked: sprint steady" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.2806168" TO WS-LIST
     MOVE "0.1532168" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-FORWARD WS-TOTAL
     MOVE "air 59 7.2 worked: sprint, release without pressing anything" TO WS-NAME
     MOVE "0.1532168 0.0836564 0.0456764 0.0249393 0.0136169 0.0074348 0.0040594 0 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "air 59 7.2 worked: sprint release: total 0.3325999" TO TL-CASE
     MOVE 0.3325999 TO WS-WANT
     MOVE WS-TOTAL TO WS-GOT
     PERFORM NEAR-TOTAL

*>   From ordinary ground onto ice: stone for z < 10, ice from z 10, z = 9.5 before tick 1 at the steady walk.
     PERFORM CROSSING
     MOVE "air 59 7.2 crossing onto ice" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.2158591 0.2158591 0.2158591 0.1403497 0.1476545 0.1541689 0.1599785 0.1651594 0.1697798 0.1739003 0.1775749 0.1808519" TO WS-LIST
     MOVE 2 TO WS-KIND2
     MOVE "0.1178591 0.1178591 0.1178591 0.1251639 0.1316783 0.1374878 0.1426688 0.1472892 0.1514097 0.1550843 0.1583613 0.1612838" TO WS-LIST2
     PERFORM RUN-LIST
     PERFORM CROSSING
     MOVE "air 59 7.2 crossing onto ice (position)" TO WS-NAME
     MOVE 6 TO WS-KIND1
     MOVE "9.7158591 9.9317181 10.1475772 10.2879269 10.4355814 10.5897503 10.7497288 10.9148882 11.0846680 11.2585683 11.4361432 11.6169952" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "air 59 7.2 crossing onto ice (ticks 13 to 45)" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "- - - - - - - - - 0.1992677 0.2001976 - - - - - - - - - - - - - - - - - - - - - 0.2072446" TO WS-LIST
     MOVE 2 TO WS-KIND2
     MOVE "- - - - - - - - - 0.1777070 0.1785362 - - - - - - - - - - - - - - - - - - - - - 0.1848208" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE "air 59 7.2 crossing onto ice: z after tick 45 is 18.2588996" TO TL-CASE
     MOVE 18.2588996 TO WS-WANT
     MOVE MO-Z TO WS-GOT
     PERFORM NEAR
     MOVE 200 TO WS-N
     PERFORM RUN-TICKS
     MOVE "air 59 7.2: steady walk on ice" TO WS-NAME
     MOVE "0.2078617" TO WS-LIST
     MOVE "0.1853711" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-FORWARD WS-TOTAL
     MOVE "air 59 7.2: release while walking steadily on ice" TO WS-NAME
     MOVE "0.1853711 0.1653140 0.1474270 0.1314754 0.1172498 0.1045633 0.0932496 0.0831600 0.0741621 0.0661378 0.0589817 0.0525998 "
         & "- - - - - - - - - - - - - - - - - - - - - - 0.0037769 0.0033682 0.0030038 0 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "air 59 7.2: release on ice: total 1.6884693 blocks in 37 ticks" TO TL-CASE
     MOVE 1.6884693 TO WS-WANT
     MOVE WS-TOTAL TO WS-GOT
     PERFORM NEAR-TOTAL
*>   Release during the transition: forward released on tick 12 of the table.
     PERFORM CROSSING
     MOVE 11 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0 TO WS-HOLD-FORWARD WS-TOTAL
     MOVE "air 59 7.2: release during the transition (from tick 12)" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.1583613 0.1412266 0.1259459 0.1123186 0.1001657" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 45 TO WS-N
     PERFORM RUN-TICKS
     MOVE "air 59 7.2: release during the transition: the slide totals 1.4370047" TO TL-CASE
     MOVE 1.4370047 TO WS-WANT
     MOVE WS-TOTAL TO WS-GOT
     PERFORM NEAR-TOTAL

*>   Back onto ordinary ground: ice for z < 1, stone after; the steady ice speed is walked up on the ice, then z = 0.5.
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     MOVE WS-ICE TO WS-FLOOR
     MOVE -50 TO WS-Z0
     MOVE 0 TO WS-Z1
     PERFORM LAY-Z
     MOVE WS-STONE TO WS-FLOOR
     MOVE 1 TO WS-Z0
     MOVE 8 TO WS-Z1
     PERFORM LAY-Z
     MOVE 0 TO WS-SPRINT
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE -48.5 TO MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 200 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0.5 TO MO-Z
     MOVE 0 TO MO-SUPPORT-Z
     MOVE "air 59 7.2: back onto ordinary ground" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.2078617 0.2078617 0.2078617 0.2833711 0.2527206 0.2359855 0.2268481 0.2218591 0.2191351 0.2176478" TO WS-LIST
     MOVE 6 TO WS-KIND2
     MOVE "- - 1.1235852" TO WS-LIST2
     PERFORM RUN-LIST

*>   Jumps with horizontal speed.
     PERFORM STONE-WORLD
     MOVE 1 TO WS-SPRINT
     PERFORM GROUND-PLAYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0 TO WS-TOTAL
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "air 59 7.2 worked: sprint jump from steady sprint" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.4806168" TO WS-LIST
     MOVE 2 TO WS-KIND2
     MOVE "0.2624168" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-JUMP
     MOVE "air 59 7.2 worked: sprint jump, ticks 2 to 12 (tick n here is tick n + 1)" TO WS-NAME
     MOVE "0.2878968 0.2874661 0.2870742 0.2867175 0.2863929 0.2860976 0.2858288 0.2855842 0.2853616 0.2851591 0.2849748" TO WS-LIST
     MOVE "- - - - - - - - - - 0.2593271" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE "air 59 7.2 worked: sprint jump: total 3.6291704" TO TL-CASE
     MOVE 3.6291704 TO WS-WANT
     MOVE WS-TOTAL TO WS-GOT
     PERFORM NEAR-TOTAL
     PERFORM STONE-WORLD
     MOVE 0 TO WS-SPRINT
     PERFORM GROUND-PLAYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0 TO WS-TOTAL
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "air 59 7.2 worked: walking jump" TO WS-NAME
     MOVE "0.2158591" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-JUMP
     MOVE "air 59 7.2 worked: walking jump, ticks 2 to 12 (tick n here is tick n + 1)" TO WS-NAME
     MOVE "0.1374591 0.1446878 0.1512659 0.1572519 0.1626993 0.1676563 0.1721673 0.1762722 0.1800077 0.1834070 0.1865004" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "air 59 7.2 worked: walking jump: total 2.0352341" TO TL-CASE
     MOVE 2.0352341 TO WS-WANT
     MOVE WS-TOTAL TO WS-GOT
     PERFORM NEAR-TOTAL

*>   Air control and free fall: no block anywhere.
     CALL "TEST-MOWORLD-RESET"
     PERFORM AIR-PLAYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "air 59 7.2 worked: airborne from horizontal rest, forward held" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.0196000 0.0374360 0.0536668 0.0684368" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM AIR-PLAYER
     MOVE 0.25 TO MO-VZ
     MOVE "air 59 7.2 worked: airborne with stored 0.25 and no keys" TO WS-NAME
     MOVE "0.25 0.2275 0.2070250 0.1883928" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM AIR-PLAYER
     MOVE "air 59 7.2 worked: free fall from vy 0" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0 -0.0784 -0.155232 -0.2305274 -0.3043168 -0.3766305 -0.4474979 -0.5169479 -0.5850090 -0.6517088" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "air 59 8.1 step 8: a move in the air leaves on ground 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   The unloaded-chunk rule: the below-affecting cell (0, 99, 0) of a player at y 100 answers "not loaded".
     PERFORM AIR-PLAYER
     MOVE 0 TO WS-CX WS-CZ
     MOVE 99 TO WS-CY
     CALL "TEST-MOWORLD-UNLOAD" USING WS-CX WS-CY WS-CZ
     MOVE 0.1 TO MO-VY
     MOVE "air 59 7.2 worked (unloaded chunk guard): airborne above the minimum y" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0.1 -0.098" TO WS-LIST
     MOVE 5 TO WS-KIND2
     MOVE "-0.098 -0.098" TO WS-LIST2
     PERFORM RUN-LIST
     PERFORM AIR-PLAYER
     MOVE -70 TO MO-Y
     MOVE -71 TO WS-CY
     CALL "TEST-MOWORLD-UNLOAD" USING WS-CX WS-CY WS-CZ
     MOVE -0.5 TO MO-VY
     MOVE "air 59 7.2 step 6 (unloaded chunk guard): not above the world's minimum y: w is 0" TO WS-NAME
     MOVE "-0.5" TO WS-LIST
     MOVE "0" TO WS-LIST2
     PERFORM RUN-LIST

*>   Step 6 with the effects.
     CALL "TEST-MOWORLD-RESET"
     PERFORM AIR-PLAYER
     MOVE 1 TO MO-LEVITATION
     MOVE "air 59 7.2 step 6: Levitation of amplifier 1 from vy 0: w = (0.1 - 0) x 0.2, stored 0.0196" TO WS-NAME
     MOVE 5 TO WS-KIND1
     MOVE "0.0196" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM AIR-PLAYER
     MOVE 1 TO MO-SLOW-FALLING
     MOVE "air 59 7.2 worked: Slow Falling with a stored vy not above 0: (0 - 0.01) x 0.98f" TO WS-NAME
     MOVE "-0.0098" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM AIR-PLAYER
     MOVE 1 TO MO-SLOW-FALLING
     MOVE 0.3 TO MO-VY
     MOVE "air 59 7.2 step 6: Slow Falling with a stored vy above 0: the gravity 0.08: (0.3 - 0.08) x 0.98f" TO WS-NAME
     MOVE "0.2156" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

 STONE-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE WS-STONE TO WS-FLOOR
     MOVE 63 TO WS-CY
     MOVE -2 TO WS-Z0
     MOVE 20 TO WS-Z1
     PERFORM LAY-Z.

 GROUND-PLAYER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y WS-BASE-Y
     IF WS-SPRINT = 1
         MOVE 1 TO MO-SPRINTING
         MOVE 0.13000001 TO WS-F
         MOVE WS-F TO MO-ATTR-SPEED
     END-IF
     PERFORM SETTLE.

 AIR-PLAYER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 100 TO MO-Y.

*> Stone for z < 10 and ice from z 10; the player reaches the steady walk on the stone and is put at z 9.5.
 CROSSING.
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -2 TO WS-Z0
     MOVE 9 TO WS-Z1
     PERFORM LAY-Z
     MOVE WS-ICE TO WS-FLOOR
     MOVE 10 TO WS-Z0
     MOVE 70 TO WS-Z1
     PERFORM LAY-Z
     MOVE 0 TO WS-SPRINT
     PERFORM GROUND-PLAYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE 9.5 TO MO-Z
     MOVE 9 TO MO-SUPPORT-Z
     MOVE 0 TO WS-TOTAL.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-AIR.
 COPY TESTSTATE.
 COPY MOWORLD.
