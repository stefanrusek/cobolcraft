*> Acceptance test of feature 003, success criterion SC-001, client (specs/003-vanilla-movement/spec.md; research "Worked
*> examples for SC-001"): the worked examples of docs/protocol/59 that the research assigns to the client, each asserted at
*> every step it prints: sections 2.3 (the sneak timing table), 5.3 (sprint start and stop), 7.8 (the three flight toggle
*> examples), 11.1 (an effect that runs out), 11.2 and 11.3 (the amounts table, Jump Boost, Levitation, Slow Falling), 13.1
*> (pushes), 13.2 (teleport flags), 13.3 (the own attack) and 13.6 (the lift of a standing Player). The values are the
*> document's, compared to 7 decimals (tighter than SC-001's 0.001 blocks) where it prints 7. The hook example of 13.1 is
*> outside the feature (research).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-WORKED-EXAMPLES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 COPY CONTENT.
 COPY PROTO.
 COPY PBATTR.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-PACKET              BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-M                   BINARY-LONG.
 01 WS-A-ID                BINARY-LONG.
 01 WS-A-BASE              FLOAT-LONG.
 01 WS-M-ID                PIC X(64).
 01 WS-M-AMT               FLOAT-LONG.
 01 WS-M-OP                BINARY-LONG.
 01 WS-SPEED-AMT           FLOAT-LONG VALUE 0.
 01 WS-SLOW-AMT            FLOAT-LONG VALUE 0.
 01 WS-SOUL-AMT            FLOAT-LONG VALUE 0.
 01 WS-SPRINT-MOD          BINARY-LONG VALUE 0.
 01 WS-E-ID                BINARY-LONG.
 01 WS-E-AMP               BINARY-LONG.
 01 WS-E-DUR               BINARY-LONG.
 01 WS-E-FLAGS             BINARY-LONG VALUE 14.
 01 WS-BKEY                PIC X(40).
 01 WS-PROPS               PIC X(80).
 01 WS-WATER               BINARY-LONG.
 01 WS-AT-X                FLOAT-LONG VALUE 7.5.
 01 WS-AT-Y                FLOAT-LONG.
 01 WS-AT-Z                FLOAT-LONG VALUE 3.5.
 01 WS-STEADY              FLOAT-LONG.
 01 WS-ID                  BINARY-LONG VALUE 1.
 01 WS-PRESENT             BINARY-LONG VALUE 1.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-73                  BINARY-LONG VALUE 73.
 01 WS-TID                 BINARY-LONG VALUE 5.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-TVX                 FLOAT-LONG.
 01 WS-TVY                 FLOAT-LONG.
 01 WS-TVZ                 FLOAT-LONG.
 01 WS-TYAW                FLOAT-SHORT.
 01 WS-TPITCH              FLOAT-SHORT.
 01 WS-TFLAGS              BINARY-LONG.
 01 WS-PATH                PIC X(256).
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
*>   59 section 2.3: walking steadily, shift pressed on tick T, forward held.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 48 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "SC-001 client: 59 2.3: shift pressed on tick T: ticks T to T + 3" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2158591 0.1472591 0.1098035 0.0893527" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "SC-001 client: 59 2.3: steady 0.0647577; the tick shift is released still uses 0.0294, the next 0.098" TO WS-NAME
     MOVE "0.0647577 0.1333577" TO WS-LIST
     PERFORM RUN-LIST

*>   59 section 5.3: sprint start and stop.
     PERFORM START-PLAY
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "SC-001 client: 59 5.3: standing, forward pressed with sprint held on tick T" TO WS-NAME
     MOVE "0.1274000" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 48 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-CONTROL TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "SC-001 client: 59 5.3: walking steadily then pressing sprint" TO WS-NAME
     MOVE "0.2452591 0.2613115 0.2700761" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "SC-001 client: 59 5.3: the steady sprint" TO WS-NAME
     MOVE "0.2806168" TO WS-LIST
     PERFORM RUN-LIST
*>   Blindness before tick T: the sprint ends in T and T uses the walk acceleration on the kept velocity.
     MOVE 14 TO WS-E-ID
     MOVE 0 TO WS-E-AMP
     MOVE 600 TO WS-E-DUR
     PERFORM FEED-EFFECT
     PERFORM ONE-TICK
     MOVE "SC-001 client: 59 5.3: Blindness before tick T: the sprint ends in tick T" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "SC-001 client: 59 5.3: Blindness: tick T displaces 0.2806168 x 0.546 + 0.098" TO TL-CASE
     MOVE 0.25122 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     PERFORM FEED-REMOVE
*>   The double tap with window 7: forward pressed on tick 10, released, pressed again on tick 16: the sprint starts.
     PERFORM START-PLAY
     MOVE 9 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE 4 TO WS-N
     PERFORM RUN-TICKS
     PERFORM KEY-DOWN
     MOVE "SC-001 client: 59 5.3: forward pressed on tick 10 and again on tick 16 (timer 1): the sprint starts" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM START-PLAY
     MOVE 9 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
     PERFORM KEY-DOWN
     MOVE "SC-001 client: 59 5.3: forward pressed on tick 10 and again on tick 17 (timer 0): no sprint, the window restarts" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   59 section 7.8: the double tap while already jumping (creative).
     PERFORM START-PLAY
     MOVE "contract/fixtures/wire/play-s2c-41-player-abilities-creative.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     PERFORM KEY-DOWN
     MOVE "SC-001 client: 59 7.8: double tap while jumping: the tick of the second tap moves up 0.3981360" TO TL-CASE
     MOVE 0.3981360 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: double tap while jumping: it ends with vy 0.2388816" TO TL-CASE
     MOVE 0.2388816 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     PERFORM KEY-UP
*>   Flight ends on landing: flying 0.2 above the floor with stored vy -0.225, shift held.
     MOVE 10.2 TO PL-Y
     MOVE 0 TO PL-VX PL-VZ PL-ON-GROUND
     MOVE -0.225 TO PL-VY
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "SC-001 client: 59 7.8: flight ends on landing: the move goes down 0.2" TO TL-CASE
     MOVE -0.2 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: flight ends on landing: the flight rule stores vy -0.225" TO TL-CASE
     MOVE -0.225 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: flight ends on landing: on the ground and no longer flying (10 x onGround + flying)" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-ON-GROUND * 10 + PL-FLYING
     PERFORM ASSERT-N
     PERFORM ONE-TICK
     MOVE "SC-001 client: 59 7.8: flight ends on landing: the next tick is stopped and ends with vy -0.0784" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     COMPUTE WS-GOT = PL-VY + PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-UP
*>   A flying tick that starts on the ground: forward and jump held, stored velocity (0, -0.0784, 0.1178591), the second tap
*>   of the toggle (the window of the first still open: PL-FLY-TRIG) on a tick on which onGround is true.
     PERFORM START-PLAY
     MOVE "contract/fixtures/wire/play-s2c-41-player-abilities-creative.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 47 TO WS-N
     PERFORM RUN-TICKS
     MOVE 5 TO PL-FLY-TRIG
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "SC-001 client: 59 7.8: flying tick from the ground: y displacement 0.57" TO TL-CASE
     MOVE 0.57 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: flying tick from the ground: z displacement 0.2158591" TO TL-CASE
     MOVE 0.2158591 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: flying tick from the ground: stored vy 0.342" TO TL-CASE
     MOVE 0.342 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: flying tick from the ground: stored vz 0.1178591" TO TL-CASE
     MOVE 0.1178591 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR
     PERFORM ONE-TICK
     MOVE "SC-001 client: 59 7.8: the next tick is airborne: y displacement 0.492" TO TL-CASE
     MOVE 0.492 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: the next tick: z displacement 0.1668591" TO TL-CASE
     MOVE 0.1668591 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: the next tick: stored vy 0.2952" TO TL-CASE
     MOVE 0.2952 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 7.8: the next tick: stored vz 0.1518418" TO TL-CASE
     MOVE 0.1518418 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR

*>   59 section 11.1: Levitation I of duration 3, Remove Mob Effect before the sixth tick.
     PERFORM START-PLAY
     MOVE 24 TO WS-E-ID
     MOVE 0 TO WS-E-AMP
     MOVE 3 TO WS-E-DUR
     PERFORM FEED-EFFECT
     MOVE "SC-001 client: 59 11.1: Levitation I of duration 3 still acts on ticks 4 and 5" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 0.0098 0.0174832 0.0235068 0.0282294" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM FEED-REMOVE
     MOVE "SC-001 client: 59 11.1: after Remove Mob Effect, ticks 6 and 7" TO WS-NAME
     MOVE "0.0319318 -0.0471068" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "SC-001 client: 59 11.1: tick 6 ended with vy -0.0471068 (the move of tick 7)" TO TL-CASE
     MOVE -0.0471068 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
*>   59 section 11.3: Levitation II; Slow Falling in free fall; Jump Boost II.
     PERFORM START-PLAY
     MOVE 24 TO WS-E-ID
     MOVE 1 TO WS-E-AMP
     MOVE 600 TO WS-E-DUR
     PERFORM FEED-EFFECT
     MOVE "SC-001 client: 59 11.3: Levitation II standing on the ground" TO WS-NAME
     MOVE "0 0.0196 0.0349664 0.0470137" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM FEED-REMOVE
     PERFORM START-PLAY
     MOVE 27 TO WS-E-ID
     MOVE 0 TO WS-E-AMP
     PERFORM FEED-EFFECT
     MOVE 60 TO PL-Y
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND
     MOVE "SC-001 client: 59 11.3: Slow Falling, free fall from rest" TO WS-NAME
     MOVE "0 -0.0098 -0.019404 -0.0288159" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM FEED-REMOVE
     PERFORM START-PLAY
     MOVE 7 TO WS-E-ID
     MOVE 1 TO WS-E-AMP
     PERFORM FEED-EFFECT
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "SC-001 client: 59 11.3: Jump Boost II from flat ground, heights" TO WS-NAME
     MOVE 4 TO WS-KIND
     MOVE "0.62 1.1492 1.5894160 1.9424278 2.2099792 2.3937797 2.4955041 2.5167941" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-UP
     PERFORM FEED-REMOVE
*>   59 section 11.3, the amounts table: Speed II, Speed II sprinting, Slowness I, Swift Sneak I to III.
     PERFORM START-PLAY
     MOVE 0.4000000059604645 TO WS-SPEED-AMT
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Speed II: steady walk 0.3022027" TO TL-CASE
     MOVE 0.3022027 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Speed II, sprinting: steady 0.3928635" TO TL-CASE
     MOVE 0.3928635 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     PERFORM RESET-PLAYER
     MOVE 0 TO WS-SPEED-AMT
     MOVE -0.15000000596046448 TO WS-SLOW-AMT
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Slowness I: steady walk 0.1834802" TO TL-CASE
     MOVE 0.1834802 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0 TO WS-SLOW-AMT
     MOVE 0.0615 TO WS-SOUL-AMT
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Soul Speed III active: steady walk 0.3486124" TO TL-CASE
     MOVE 0.3486124 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0 TO WS-SOUL-AMT
     PERFORM FEED-SPEED
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 0.15 TO WS-M-AMT
     PERFORM FEED-SNEAK
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Swift Sneak I sneaking: steady 0.0971366" TO TL-CASE
     MOVE 0.0971366 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0.3 TO WS-M-AMT
     PERFORM FEED-SNEAK
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Swift Sneak II sneaking: steady 0.1295155" TO TL-CASE
     MOVE 0.1295155 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0.45 TO WS-M-AMT
     PERFORM FEED-SNEAK
     PERFORM WALK-STEADY
     MOVE "SC-001 client: 59 11.3: Swift Sneak III sneaking: steady 0.1618943" TO TL-CASE
     MOVE 0.1618943 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-M-AMT
     PERFORM FEED-SNEAK
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-UP
     PERFORM RESET-PLAYER

*>   59 section 13.1: client velocity (0, -0.0784, 0.2158591); Set Entity Motion (0.4, 0.4, 0) replaces, the Explode
*>   knockback (0.4, 0.4, 0) adds.
     PERFORM START-PLAY
     MOVE 1 TO PL-ENTITY-ID
     PERFORM PUSH-VELOCITY
     CALL "TEST-MOTION" USING CLIENT-STATE WS-CONN WS-ID WS-VX WS-VY WS-VZ
*>   The packet carries the vector in its own quantised form (05b 0x67), so the comparison is to 0.001 (SC-001).
     MOVE "SC-001 client: 59 13.1: Set Entity Motion (0.4, 0.4, 0) gives (0.4, 0.4, 0) (thousandths: vx, vy, vz as 400400000)" TO TL-CASE
     MOVE 400400000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 1000
     COMPUTE WS-N ROUNDED = PL-VY * 1000
     COMPUTE TL-OBSERVED-N = TL-OBSERVED-N * 1000000 + WS-N * 1000
     COMPUTE WS-N ROUNDED = PL-VZ * 1000
     ADD WS-N TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM PUSH-VELOCITY
     CALL "TEST-EXPLODE" USING CLIENT-STATE WS-CONN WS-PRESENT WS-VX WS-VY WS-VZ
     MOVE "SC-001 client: 59 13.1: the Explode knockback (0.4, 0.4, 0) gives vx 0.4" TO TL-CASE
     MOVE 0.4 TO WS-WANT
     MOVE PL-VX TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 13.1: the Explode knockback gives vy 0.3216" TO TL-CASE
     MOVE 0.3216 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 13.1: the Explode knockback leaves vz 0.2158591" TO TL-CASE
     MOVE 0.2158591 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR
*>   59 section 13.2: old velocity (0, -0.0784, 0.2), yaw 0.
     PERFORM TELEPORT-VELOCITY
     MOVE 0 TO WS-TFLAGS
     PERFORM FEED-HERE
     MOVE "SC-001 client: 59 13.2: a zero delta and no flags give (0, 0, 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)
     PERFORM NEAR
     PERFORM TELEPORT-VELOCITY
     MOVE 224 TO WS-TFLAGS
     PERFORM FEED-HERE
     MOVE "SC-001 client: 59 13.2: DELTA_X, DELTA_Y, DELTA_Z and a zero delta leave (0, -0.0784, 0.2): vx + vy + 10 vz = 1.9216" TO TL-CASE
     MOVE 1.9216 TO WS-WANT
     COMPUTE WS-GOT = PL-VX + PL-VY + 10 * PL-VZ
     PERFORM NEAR
     PERFORM TELEPORT-VELOCITY
     MOVE 480 TO WS-TFLAGS
     MOVE 90 TO WS-TYAW
     PERFORM FEED-HERE
     MOVE "SC-001 client: 59 13.2: with ROTATE_DELTA and a new yaw of 90: vx -0.2 (to the sine table's precision)" TO TL-CASE
     MOVE -0.2 TO WS-WANT
     MOVE PL-VX TO WS-GOT
     PERFORM NEAR5
     MOVE "SC-001 client: 59 13.2: with ROTATE_DELTA: vy -0.0784" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 13.2: with ROTATE_DELTA: vz 0.0000" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR5
     MOVE 0 TO PL-YAW
*>   59 section 13.3: a sprinting player with v = (0, -0.0784, 0.1532168) makes a full-strength sprint hit on another player.
     MOVE 1 TO EN-COUNT
     MOVE 1 TO EN-USED(1)
     MOVE 0 TO EN-VANILLA(1)
     MOVE ET-OPERATOR TO EN-TYPE(1)
     MOVE 77 TO EN-ID(1) TG-ENTITY
     MOVE 1 TO TG-ENTITY-HIT
     MOVE 0 TO PL-SLOT-COUNT(PL-HELD + 1)
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.1532168 TO PL-VZ
     MOVE 1 TO PL-SPRINTING
     MOVE 10 TO CL-ATK-TICKER
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "SC-001 client: 59 13.3: the sprint hit makes vz 0.1532168 x 0.6 = 0.0919301" TO TL-CASE
     MOVE 0.0919301 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 13.3: vy is unchanged and the sprint is off (vy - sprint = -0.0784)" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     COMPUTE WS-GOT = PL-VY - PL-SPRINTING
     PERFORM NEAR
*>   59 section 13.6, the standing example: feet (10.5, 63.9375, 20.5), velocity (0, -0.0784, 0), onGround true; the lift
*>   (the fixture: change (0, 0.0625, 0), all nine flags).
     MOVE 10.5 TO PL-X
     MOVE 63.9375 TO PL-Y
     MOVE 20.5 TO PL-Z
     MOVE 0 TO PL-VX PL-VZ PL-YAW PL-PITCH
     MOVE -0.0784 TO PL-VY
     MOVE 1 TO PL-ON-GROUND
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "SC-001 client: 59 13.6: the lift raises the standing Player to y 64.0" TO TL-CASE
     MOVE 64 TO WS-WANT
     MOVE PL-Y TO WS-GOT
     PERFORM NEAR
     MOVE "SC-001 client: 59 13.6: the velocity is still (0, -0.0784, 0) and onGround true (vx + vy + vz + onGround)" TO TL-CASE
     MOVE 0.9216 TO WS-WANT
     COMPUTE WS-GOT = PL-VX + PL-VY + PL-VZ + PL-ON-GROUND
     PERFORM NEAR
     STOP RUN.

*> The client velocity of the worked example of 13.1 and the packet's vector (0.4, 0.4, 0).
 PUSH-VELOCITY.
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.2158591 TO PL-VZ
     MOVE 0.4 TO WS-VX WS-VY
     MOVE 0 TO WS-VZ.

*> The old velocity of the worked example of 13.2, yaw 0.
 TELEPORT-VELOCITY.
     MOVE 0 TO PL-VX PL-YAW PL-PITCH WS-TYAW WS-TPITCH
     MOVE -0.0784 TO PL-VY
     MOVE 0.2 TO PL-VZ.

*> Player Position (0x49) at the player's own position with a zero delta, the yaw WS-TYAW and the flags WS-TFLAGS.
 FEED-HERE.
     MOVE PL-X TO WS-TX
     MOVE PL-Y TO WS-TY
     MOVE PL-Z TO WS-TZ
     MOVE 0 TO WS-TVX WS-TVY WS-TVZ
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TID
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TZ
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TVX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TVY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TVZ
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-TYAW
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-TPITCH
     CALL "PB-PUT-INT" USING PB-BUFFER WS-TFLAGS
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-73.

*> Forward held for 81 ticks, the Player set back to z 0.5 every 20; WS-STEADY the displacement of one more tick.
 WALK-STEADY.
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM 4 TIMES
         MOVE 0.5 TO PL-Z
         MOVE 20 TO WS-N
         PERFORM RUN-TICKS
     END-PERFORM
     MOVE 0.5 TO PL-Z
     PERFORM ONE-TICK
     COMPUTE WS-STEADY = PL-Z - WS-PREV-Z.

*> Forward released, the Player back at the start at rest.
 RESET-PLAYER.
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 0.5 TO PL-X PL-Z
     MOVE 10 TO PL-Y
     MOVE 0 TO PL-VX PL-VY PL-VZ
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS.

 PLACE.
     MOVE WS-AT-X TO PL-X
     MOVE WS-AT-Y TO PL-Y
     MOVE WS-AT-Z TO PL-Z
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

*> Update Attributes of the movement speed (26): base 0.1f and the modifiers the amounts name; with Soul Speed the movement
*> efficiency (25) too.
 FEED-SPEED.
     MOVE 0 TO PB-AT-COUNT
     MOVE 26 TO WS-A-ID
     MOVE 0.10000000149011612 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-SPRINT-MOD = 1
         MOVE "minecraft:sprinting" TO WS-M-ID
         MOVE 0.30000001192092896 TO WS-M-AMT
         MOVE 2 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     IF WS-SPEED-AMT NOT = 0
         MOVE "minecraft:effect.speed" TO WS-M-ID
         MOVE WS-SPEED-AMT TO WS-M-AMT
         MOVE 2 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     IF WS-SLOW-AMT NOT = 0
         MOVE "minecraft:effect.slowness" TO WS-M-ID
         MOVE WS-SLOW-AMT TO WS-M-AMT
         MOVE 2 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     IF WS-SOUL-AMT NOT = 0
         MOVE "minecraft:enchantment.soul_speed/feet" TO WS-M-ID
         MOVE WS-SOUL-AMT TO WS-M-AMT
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     MOVE 25 TO WS-A-ID
     MOVE 0 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-SOUL-AMT NOT = 0
         MOVE "minecraft:enchantment.soul_speed/feet" TO WS-M-ID
         MOVE 1 TO WS-M-AMT
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     PERFORM ATTR-FEED.

*> Update Attributes of the sneaking speed (31): base 0.3f and Swift Sneak's amount WS-M-AMT (0 = none).
 FEED-SNEAK.
     MOVE 0 TO PB-AT-COUNT
     MOVE 31 TO WS-A-ID
     MOVE 0.30000001192092896 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-M-AMT NOT = 0
         MOVE "minecraft:enchantment.swift_sneak/legs" TO WS-M-ID
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     PERFORM ATTR-FEED.

*> Update Attributes of the water movement efficiency (37): base 0 and Depth Strider's amount WS-M-AMT (0 = none).
 FEED-WATER.
     MOVE 0 TO PB-AT-COUNT
     MOVE 37 TO WS-A-ID
     MOVE 0 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-M-AMT NOT = 0
         MOVE "minecraft:enchantment.depth_strider/feet" TO WS-M-ID
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     PERFORM ATTR-FEED.

 ATTR-NEW.
     MOVE PL-ENTITY-ID TO PB-AT-ENTITY
     ADD 1 TO PB-AT-COUNT
     MOVE PB-AT-COUNT TO WS-A
     MOVE WS-A-ID TO PB-AT-ATTRIBUTE(WS-A)
     MOVE WS-A-BASE TO PB-AT-BASE(WS-A)
     MOVE 0 TO PB-AT-MOD-COUNT(WS-A).

 ATTR-MOD.
     ADD 1 TO PB-AT-MOD-COUNT(WS-A)
     MOVE PB-AT-MOD-COUNT(WS-A) TO WS-M
     MOVE WS-M-ID TO PB-AT-MOD-ID(WS-A, WS-M)
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-M-ID)) TO PB-AT-MOD-ID-LENGTH(WS-A, WS-M)
     MOVE WS-M-AMT TO PB-AT-MOD-AMOUNT(WS-A, WS-M)
     MOVE WS-M-OP TO PB-AT-MOD-OPERATION(WS-A, WS-M).

 ATTR-FEED.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     MOVE 0 TO PB-POS
     MOVE 134 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

*> Update Mob Effect about the player: effect WS-E-ID, amplifier WS-E-AMP, duration WS-E-DUR.
 FEED-EFFECT.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-UPDATE-MOB-EFFECT" USING PB-BUFFER PL-ENTITY-ID WS-E-ID WS-E-AMP WS-E-DUR WS-E-FLAGS
     MOVE 0 TO PB-POS
     MOVE 135 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

*> Remove Mob Effect of effect WS-E-ID.
 FEED-REMOVE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER PL-ENTITY-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-E-ID
     MOVE 0 TO PB-POS
     MOVE 79 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-WORKED-EXAMPLES.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-EXPLODE.
*> USING CLIENT-STATE, connection, knockback present (0/1), kx, ky, kz (FLOAT-LONG): hands PROTO-PACKET an Explode (0x24) at the origin, radius 3, 0 blocks.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 01 WS-PACKET              BINARY-LONG VALUE 36.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-RADIUS              FLOAT-SHORT VALUE 3.
 01 WS-BLOCKS              BINARY-LONG VALUE 0.
 01 WS-FALSE               BINARY-LONG VALUE 0.
 01 WS-TRUE                BINARY-LONG VALUE 1.
 01 WS-PARTICLE            BINARY-LONG VALUE 30.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-DATA                PIC X(64).
 01 WS-SOUND               PIC X(32) VALUE "minecraft:entity.generic.explode".
 01 WS-SOUND-LENGTH        BINARY-LONG VALUE 32.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CONN                 BINARY-LONG.
 01 L-PRESENT              BINARY-LONG.
 01 L-KX                   FLOAT-LONG.
 01 L-KY                   FLOAT-LONG.
 01 L-KZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CONN L-PRESENT L-KX L-KY L-KZ.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-RADIUS
     CALL "PB-PUT-INT" USING PB-BUFFER WS-BLOCKS
     IF L-PRESENT = 1
         CALL "PB-PUT-BOOL" USING PB-BUFFER WS-TRUE
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-KX
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-KY
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-KZ
     ELSE
         CALL "PB-PUT-BOOL" USING PB-BUFFER WS-FALSE
     END-IF
     CALL "PB-PUT-PARTICLE" USING PB-BUFFER WS-PARTICLE WS-NONE WS-DATA
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-NONE
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-SOUND WS-SOUND-LENGTH
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-FALSE
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-NONE
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-TRUE
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE L-CONN PB-BUFFER WS-PACKET
     GOBACK.
 END PROGRAM TEST-EXPLODE.
 COPY CLTEST.
 COPY TESTSTATE.
