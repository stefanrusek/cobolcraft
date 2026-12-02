*> Head and body yaw of a standard mob (CC-0104; docs/protocol/44-residual-mob-questions-8 section 15.11; 18 sections 4.2 and 4.4).
*>
*>   MOB-LOOK-INFO USING entity type, mode, head limit, look distance, look odds, random flag, over flag
*>       the row of the table below for the type: mode 1 = the default body rotation rule and look control (15.11.1, 15.11.4), 0 = a mob with a control
*>       of its own, a move control that writes the body yaw (15.11.1, Open question 26) or facing code of its own (the villager and the wandering
*>       trader, mob-vil-trade.cob), and every type that is no standard mob: such a row keeps the one yaw. The head limit is getMaxHeadYRot (15.11.3).
*>       Look distance > 0: the mob has LookAtPlayerGoal(Player, distance) with probability 1 / odds; random 1: it has RandomLookAroundGoal; over 1: the
*>       look goal's priority is above the random goal's (documents 19, 20 and 21, the goal tables).
*>   MOB-LOOK-INFO-MODE USING entity type, mode     the mode alone
*>   MOB-HEAD-TICK USING tracker row, x and z before the step (FLOAT-LONG)
*>       one tick of a mode 1 mob after its standard step: the two look goals (15.11.6), the look control (15.11.4), the body rotation rule (15.11.2),
*>       then ENTITY-HEAD-SEND (15.11.5).
*>
*> How the rules meet the standard step (core/src/stdmobs.cob), which has no goal selector and no navigation object: a look goal starts and runs only
*> while the step takes its stroll branch (EN-AI-FREE); the stroll (EN-COOLDOWN > 0) is the path being followed ("the navigation is not done") and the
*> goal that holds the MOVE flag. The look control runs after the movement of the tick. The draws are RNG-HASH of the entity id, CW-TICKS and a number
*> per draw (31 to 35). The player looked at is the nearest player of the dimension who is alive, by the distance between the two positions. Not
*> carried: the pitch of the look control, a mob that carries a mob (case 3 of 15.11.2), the head yaw of the constructor (taken as 0, 15.11.8).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-LOOK-INFO.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY STDMOBS.
 78 LK-COUNT               VALUE 78.
 01 LK-DATA.
*>     key (24), mode (1), head limit (3), look distance (2), look odds (2), random look (1), look above random (1)
    05 FILLER PIC X(34) VALUE "shulker                 0075000000".
    05 FILLER PIC X(34) VALUE "phantom                 0075000000".
    05 FILLER PIC X(34) VALUE "camel                   0075000000".
    05 FILLER PIC X(34) VALUE "camel_husk              0075000000".
    05 FILLER PIC X(34) VALUE "armadillo               0075000000".
    05 FILLER PIC X(34) VALUE "creaking                0075000000".
    05 FILLER PIC X(34) VALUE "happy_ghast             0075000000".
    05 FILLER PIC X(34) VALUE "fox                     0075000000".
    05 FILLER PIC X(34) VALUE "bee                     0075000000".
    05 FILLER PIC X(34) VALUE "frog                    0075000000".
    05 FILLER PIC X(34) VALUE "sulfur_cube             0075000000".
    05 FILLER PIC X(34) VALUE "axolotl                 0075000000".
    05 FILLER PIC X(34) VALUE "dolphin                 0075000000".
    05 FILLER PIC X(34) VALUE "cod                     0075000000".
    05 FILLER PIC X(34) VALUE "salmon                  0075000000".
    05 FILLER PIC X(34) VALUE "pufferfish              0075000000".
    05 FILLER PIC X(34) VALUE "tropical_fish           0075000000".
    05 FILLER PIC X(34) VALUE "squid                   0075000000".
    05 FILLER PIC X(34) VALUE "glow_squid              0075000000".
    05 FILLER PIC X(34) VALUE "turtle                  0075000000".
    05 FILLER PIC X(34) VALUE "guardian                0075000000".
    05 FILLER PIC X(34) VALUE "elder_guardian          0075000000".
    05 FILLER PIC X(34) VALUE "vex                     0075000000".
    05 FILLER PIC X(34) VALUE "drowned                 0075000000".
    05 FILLER PIC X(34) VALUE "slime                   0075000000".
    05 FILLER PIC X(34) VALUE "magma_cube              0075000000".
    05 FILLER PIC X(34) VALUE "ghast                   0075000000".
    05 FILLER PIC X(34) VALUE "endermite               0075000000".
    05 FILLER PIC X(34) VALUE "silverfish              0075000000".
    05 FILLER PIC X(34) VALUE "tadpole                 0075000000".
    05 FILLER PIC X(34) VALUE "nautilus                0075000000".
    05 FILLER PIC X(34) VALUE "zombie_nautilus         0075000000".
    05 FILLER PIC X(34) VALUE "parrot                  0075000000".
    05 FILLER PIC X(34) VALUE "allay                   0075000000".
    05 FILLER PIC X(34) VALUE "bat                     0075000000".
    05 FILLER PIC X(34) VALUE "villager                0075000000".
    05 FILLER PIC X(34) VALUE "wandering_trader        0075000000".
    05 FILLER PIC X(34) VALUE "pig                     1075065011".
    05 FILLER PIC X(34) VALUE "cow                     1075065011".
    05 FILLER PIC X(34) VALUE "sheep                   1075065011".
    05 FILLER PIC X(34) VALUE "chicken                 1075065011".
    05 FILLER PIC X(34) VALUE "mooshroom               1075065011".
    05 FILLER PIC X(34) VALUE "horse                   1075065011".
    05 FILLER PIC X(34) VALUE "donkey                  1075065011".
    05 FILLER PIC X(34) VALUE "mule                    1075065011".
    05 FILLER PIC X(34) VALUE "zombie_horse            1075065011".
    05 FILLER PIC X(34) VALUE "llama                   1075065011".
    05 FILLER PIC X(34) VALUE "trader_llama            1075065011".
    05 FILLER PIC X(34) VALUE "iron_golem              1075065011".
    05 FILLER PIC X(34) VALUE "snow_golem              1075065011".
    05 FILLER PIC X(34) VALUE "polar_bear              1075065011".
    05 FILLER PIC X(34) VALUE "zombie                  1075085010".
    05 FILLER PIC X(34) VALUE "zombie_villager         1075085010".
    05 FILLER PIC X(34) VALUE "husk                    1075085010".
    05 FILLER PIC X(34) VALUE "spider                  1075085010".
    05 FILLER PIC X(34) VALUE "cave_spider             1075085010".
    05 FILLER PIC X(34) VALUE "creeper                 1075085010".
    05 FILLER PIC X(34) VALUE "skeleton                1075085010".
    05 FILLER PIC X(34) VALUE "stray                   1075085010".
    05 FILLER PIC X(34) VALUE "bogged                  1075085010".
    05 FILLER PIC X(34) VALUE "parched                 1075085010".
    05 FILLER PIC X(34) VALUE "wither_skeleton         1075085010".
    05 FILLER PIC X(34) VALUE "enderman                1075085010".
    05 FILLER PIC X(34) VALUE "wolf                    1075085010".
    05 FILLER PIC X(34) VALUE "witch                   1075085010".
    05 FILLER PIC X(34) VALUE "blaze                   1075085010".
    05 FILLER PIC X(34) VALUE "strider                 1075085010".
    05 FILLER PIC X(34) VALUE "rabbit                  1075105000".
    05 FILLER PIC X(34) VALUE "cat                     1075105000".
    05 FILLER PIC X(34) VALUE "ocelot                  1075105000".
    05 FILLER PIC X(34) VALUE "vindicator              1075030100".
    05 FILLER PIC X(34) VALUE "pillager                1075150100".
    05 FILLER PIC X(34) VALUE "evoker                  1075030100".
    05 FILLER PIC X(34) VALUE "illusioner              1075030100".
    05 FILLER PIC X(34) VALUE "ravager                 1045065000".
    05 FILLER PIC X(34) VALUE "goat                    1015000000".
    05 FILLER PIC X(34) VALUE "sniffer                 1050000000".
    05 FILLER PIC X(34) VALUE "breeze                  1030000000".
 01 LK-TABLE REDEFINES LK-DATA.
    05 LK-ROW OCCURS LK-COUNT TIMES.
       10 LK-KEY           PIC X(24).
       10 LK-MODE          PIC 9.
       10 LK-MAX           PIC 999.
       10 LK-DIST          PIC 99.
       10 LK-ODDS          PIC 99.
       10 LK-RANDOM        PIC 9.
       10 LK-OVER          PIC 9.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CACHE.
    05 WS-C OCCURS SM-COUNT TIMES.
       10 WS-C-MODE        BINARY-LONG.
       10 WS-C-MAX         BINARY-LONG.
       10 WS-C-DIST        BINARY-LONG.
       10 WS-C-ODDS        BINARY-LONG.
       10 WS-C-RANDOM      BINARY-LONG.
       10 WS-C-OVER        BINARY-LONG.
 01 WS-M                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-TYPE                 BINARY-LONG.
 01 L-MODE                 BINARY-LONG.
 01 L-MAX                  FLOAT-LONG.
 01 L-DIST                 FLOAT-LONG.
 01 L-ODDS                 BINARY-LONG.
 01 L-RANDOM               BINARY-LONG.
 01 L-OVER                 BINARY-LONG.
 PROCEDURE DIVISION USING L-TYPE L-MODE L-MAX L-DIST L-ODDS L-RANDOM L-OVER.
     IF WS-READY = 0
*>       A standard mob the table does not name has the default rule, the limit 75 and no look goal.
         PERFORM VARYING WS-M FROM 1 BY 1 UNTIL WS-M > SM-COUNT
             MOVE 1 TO WS-C-MODE(WS-M)
             MOVE 75 TO WS-C-MAX(WS-M)
             MOVE 0 TO WS-C-DIST(WS-M) WS-C-ODDS(WS-M) WS-C-RANDOM(WS-M) WS-C-OVER(WS-M)
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > LK-COUNT
                 IF LK-KEY(WS-I) = SM-KEY(WS-M)
                     MOVE LK-MODE(WS-I) TO WS-C-MODE(WS-M)
                     MOVE LK-MAX(WS-I) TO WS-C-MAX(WS-M)
                     MOVE LK-DIST(WS-I) TO WS-C-DIST(WS-M)
                     MOVE LK-ODDS(WS-I) TO WS-C-ODDS(WS-M)
                     MOVE LK-RANDOM(WS-I) TO WS-C-RANDOM(WS-M)
                     MOVE LK-OVER(WS-I) TO WS-C-OVER(WS-M)
                 END-IF
             END-PERFORM
         END-PERFORM
         MOVE 1 TO WS-READY
     END-IF
     MOVE 0 TO L-MODE L-MAX L-DIST L-ODDS L-RANDOM L-OVER
     CALL "STDMOB-INDEX" USING L-TYPE WS-M
     IF WS-M > 0
         MOVE WS-C-MODE(WS-M) TO L-MODE
         MOVE WS-C-MAX(WS-M) TO L-MAX
         MOVE WS-C-DIST(WS-M) TO L-DIST
         MOVE WS-C-ODDS(WS-M) TO L-ODDS
         MOVE WS-C-RANDOM(WS-M) TO L-RANDOM
         MOVE WS-C-OVER(WS-M) TO L-OVER
     END-IF
     GOBACK.
 END PROGRAM MOB-LOOK-INFO.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-LOOK-INFO-MODE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MAX                 FLOAT-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-ODDS                BINARY-LONG.
 01 WS-RANDOM              BINARY-LONG.
 01 WS-OVER                BINARY-LONG.
 LINKAGE SECTION.
 01 L-TYPE                 BINARY-LONG.
 01 L-MODE                 BINARY-LONG.
 PROCEDURE DIVISION USING L-TYPE L-MODE.
     CALL "MOB-LOOK-INFO" USING L-TYPE L-MODE WS-MAX WS-DIST WS-ODDS WS-RANDOM WS-OVER
     GOBACK.
 END PROGRAM MOB-LOOK-INFO-MODE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOB-HEAD-TICK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-MODE                BINARY-LONG.
 01 WS-MAX                 FLOAT-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-ODDS                BINARY-LONG.
 01 WS-RANDOM              BINARY-LONG.
 01 WS-OVER                BINARY-LONG.
 01 WS-FREE                BINARY-LONG.
 01 WS-EVAL                BINARY-LONG.
 01 WS-WALKING             BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-BEST                BINARY-LONG.
 01 WS-BEST-D2             FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-HEAD                FLOAT-LONG.
 01 WS-BODY                FLOAT-LONG.
 01 WS-LAST                FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG.
 01 WS-WANT                FLOAT-LONG.
 01 WS-DIFF                FLOAT-LONG.
 01 WS-LIMIT               FLOAT-LONG.
 01 WS-RATIO               FLOAT-LONG.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-Q                   BINARY-DOUBLE.
 01 WS-COUNT               BINARY-LONG VALUE 3.
 01 WS-ARGS.
    05 WS-ARG              BINARY-DOUBLE OCCURS 16 TIMES.
 01 WS-R                   BINARY-DOUBLE.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-OX                   FLOAT-LONG.
 01 L-OZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING L-ROW L-OX L-OZ.
     MOVE L-ROW TO WS-ROW
     MOVE EN-AI-FREE(WS-ROW) TO WS-FREE
     MOVE 0 TO EN-AI-FREE(WS-ROW)
     CALL "MOB-LOOK-INFO" USING EN-TYPE(WS-ROW) WS-MODE WS-MAX WS-DIST WS-ODDS WS-RANDOM WS-OVER
     IF WS-MODE = 0 OR EN-HEALTH(WS-ROW) <= 0
         GOBACK
     END-IF
     MOVE EN-HEAD-YAW(WS-ROW) TO WS-HEAD
     MOVE EN-BODY-YAW(WS-ROW) TO WS-BODY
     MOVE EN-HEAD-LAST(WS-ROW) TO WS-LAST
     MOVE EN-YAW(WS-ROW) TO WS-YAW
*>   A mob a player rides is turned by its rider (tickRidden, 15.11.1): head and body are the entity yaw.
     IF EN-RIDER(WS-ROW) > 0
         MOVE EN-YAW(WS-ROW) TO EN-HEAD-YAW(WS-ROW) EN-BODY-YAW(WS-ROW) EN-HEAD-LAST(WS-ROW)
         MOVE 0 TO EN-LOOK-GOAL(WS-ROW) EN-LOOK-CD(WS-ROW) EN-HEAD-STABLE(WS-ROW)
         CALL "ENTITY-HEAD-SEND" USING WS-ROW
         GOBACK
     END-IF
*>   The look goals (15.11.6). A full evaluation runs every second tick (18 section 2.7).
     COMPUTE WS-Q = CW-TICKS + EN-ID(WS-ROW)
     MOVE 0 TO WS-EVAL WS-WALKING
     IF FUNCTION MOD(WS-Q, 2) = 0
         MOVE 1 TO WS-EVAL
     END-IF
     IF EN-COOLDOWN(WS-ROW) > 0
         MOVE 1 TO WS-WALKING
     END-IF
     IF WS-FREE = 0
         MOVE 0 TO EN-LOOK-GOAL(WS-ROW)
     END-IF
     IF EN-LOOK-GOAL(WS-ROW) = 2 AND WS-WALKING = 1
         MOVE 0 TO EN-LOOK-GOAL(WS-ROW)
     END-IF
     MOVE EN-ID(WS-ROW) TO WS-ARG(1)
     MOVE CW-TICKS TO WS-ARG(2)
     IF WS-EVAL = 1 AND EN-LOOK-GOAL(WS-ROW) = 1
*>       It keeps running while the player is alive, at most the distance away, and lookTime is above 0.
         MOVE EN-LOOK-WHO(WS-ROW) TO WS-P
         COMPUTE WS-DX = PL-X(WS-P) - EN-X(WS-ROW)
         COMPUTE WS-DY = PL-Y(WS-P) - EN-Y(WS-ROW)
         COMPUTE WS-DZ = PL-Z(WS-P) - EN-Z(WS-ROW)
         COMPUTE WS-D2 = WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ
         IF PL-USED(WS-P) NOT = 1 OR PL-DIM(WS-P) NOT = EN-DIM(WS-ROW) OR PL-HEALTH(WS-P) <= 0
                 OR WS-D2 > WS-DIST * WS-DIST OR EN-LOOK-TIME(WS-ROW) <= 0
             MOVE 0 TO EN-LOOK-GOAL(WS-ROW)
         END-IF
     END-IF
     IF WS-EVAL = 1 AND EN-LOOK-GOAL(WS-ROW) = 2 AND EN-LOOK-TIME(WS-ROW) < 0
         MOVE 0 TO EN-LOOK-GOAL(WS-ROW)
     END-IF
     IF WS-EVAL = 1 AND WS-FREE = 1 AND WS-DIST > 0
             AND (EN-LOOK-GOAL(WS-ROW) = 0 OR (EN-LOOK-GOAL(WS-ROW) = 2 AND WS-OVER = 1))
         MOVE 31 TO WS-ARG(3)
         CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
         IF FUNCTION MOD(WS-R, WS-ODDS) = 0
             MOVE 0 TO WS-BEST
             PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > CORE-MAX-PLAYERS
                 IF PL-USED(WS-P) = 1 AND PL-DIM(WS-P) = EN-DIM(WS-ROW) AND PL-HEALTH(WS-P) > 0
                     COMPUTE WS-DX = PL-X(WS-P) - EN-X(WS-ROW)
                     COMPUTE WS-DY = PL-Y(WS-P) - EN-Y(WS-ROW)
                     COMPUTE WS-DZ = PL-Z(WS-P) - EN-Z(WS-ROW)
                     COMPUTE WS-D2 = WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ
                     IF WS-D2 <= WS-DIST * WS-DIST AND (WS-BEST = 0 OR WS-D2 < WS-BEST-D2)
                         MOVE WS-P TO WS-BEST
                         MOVE WS-D2 TO WS-BEST-D2
                     END-IF
                 END-IF
             END-PERFORM
             IF WS-BEST > 0
*>               lookTime = adjustedTickDelay(40 + nextInt(40)) = ceil((40 + n) / 2).
                 MOVE 32 TO WS-ARG(3)
                 CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
                 COMPUTE WS-Q = 41 + FUNCTION MOD(WS-R, 40)
                 COMPUTE EN-LOOK-TIME(WS-ROW) = WS-Q / 2
                 MOVE WS-BEST TO EN-LOOK-WHO(WS-ROW)
                 MOVE 1 TO EN-LOOK-GOAL(WS-ROW)
             END-IF
         END-IF
     END-IF
     IF WS-EVAL = 1 AND WS-FREE = 1 AND WS-RANDOM = 1 AND EN-LOOK-GOAL(WS-ROW) = 0 AND WS-WALKING = 0
         MOVE 33 TO WS-ARG(3)
         CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
         IF FUNCTION MOD(WS-R, 50) = 0
             MOVE 34 TO WS-ARG(3)
             CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
             COMPUTE WS-ANGLE = 6.283185307179586 * FUNCTION MOD(WS-R, 10000) / 10000
             COMPUTE EN-LOOK-RX(WS-ROW) = FUNCTION COS(WS-ANGLE)
             COMPUTE EN-LOOK-RZ(WS-ROW) = FUNCTION SIN(WS-ANGLE)
             MOVE 35 TO WS-ARG(3)
             CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
             COMPUTE EN-LOOK-TIME(WS-ROW) = 20 + FUNCTION MOD(WS-R, 20)
             MOVE 2 TO EN-LOOK-GOAL(WS-ROW)
         END-IF
     END-IF
     IF WS-EVAL = 1 AND EN-LOOK-GOAL(WS-ROW) = 1
         MOVE EN-LOOK-WHO(WS-ROW) TO WS-P
         MOVE PL-X(WS-P) TO EN-LOOK-X(WS-ROW)
         MOVE PL-Z(WS-P) TO EN-LOOK-Z(WS-ROW)
         MOVE 2 TO EN-LOOK-CD(WS-ROW)
         SUBTRACT 1 FROM EN-LOOK-TIME(WS-ROW)
     END-IF
     IF EN-LOOK-GOAL(WS-ROW) = 2
         SUBTRACT 1 FROM EN-LOOK-TIME(WS-ROW)
         COMPUTE EN-LOOK-X(WS-ROW) = EN-X(WS-ROW) + EN-LOOK-RX(WS-ROW)
         COMPUTE EN-LOOK-Z(WS-ROW) = EN-Z(WS-ROW) + EN-LOOK-RZ(WS-ROW)
         MOVE 2 TO EN-LOOK-CD(WS-ROW)
     END-IF
*>   The look control (15.11.4 steps 2 to 4): towards(from, to, max) = from + clamp(wrapDegrees(to - from), -max, max).
     IF EN-LOOK-CD(WS-ROW) > 0
         SUBTRACT 1 FROM EN-LOOK-CD(WS-ROW)
         COMPUTE WS-DX = EN-LOOK-X(WS-ROW) - EN-X(WS-ROW)
         COMPUTE WS-DZ = EN-LOOK-Z(WS-ROW) - EN-Z(WS-ROW)
         IF FUNCTION ABS(WS-DX) > 9.999999747378752E-6 OR FUNCTION ABS(WS-DZ) > 9.999999747378752E-6
             CALL "ATAN2-DEGREES" USING WS-DZ WS-DX WS-ANGLE
             COMPUTE WS-WANT = WS-ANGLE - 90
             COMPUTE WS-DIFF = FUNCTION MOD(WS-WANT - WS-HEAD + 180, 360) - 180
             COMPUTE WS-HEAD = WS-HEAD + FUNCTION MAX(-10, FUNCTION MIN(10, WS-DIFF))
         END-IF
     ELSE
         COMPUTE WS-DIFF = FUNCTION MOD(WS-BODY - WS-HEAD + 180, 360) - 180
         COMPUTE WS-HEAD = WS-HEAD + FUNCTION MAX(-10, FUNCTION MIN(10, WS-DIFF))
     END-IF
*>   within(a, centre, max) = centre - clamp(wrapDegrees(centre - a), -max, max).
     IF WS-WALKING = 1
         COMPUTE WS-DIFF = FUNCTION MOD(WS-BODY - WS-HEAD + 180, 360) - 180
         COMPUTE WS-HEAD = WS-BODY - FUNCTION MAX(0 - WS-MAX, FUNCTION MIN(WS-MAX, WS-DIFF))
     END-IF
*>   The body rotation rule (15.11.2).
     COMPUTE WS-DX = EN-X(WS-ROW) - L-OX
     COMPUTE WS-DZ = EN-Z(WS-ROW) - L-OZ
     COMPUTE WS-D2 = WS-DX * WS-DX + WS-DZ * WS-DZ
     EVALUATE TRUE
         WHEN WS-D2 > 2.500000277905201E-7
             MOVE WS-YAW TO WS-BODY
             COMPUTE WS-DIFF = FUNCTION MOD(WS-BODY - WS-HEAD + 180, 360) - 180
             COMPUTE WS-HEAD = WS-BODY - FUNCTION MAX(0 - WS-MAX, FUNCTION MIN(WS-MAX, WS-DIFF))
             MOVE WS-HEAD TO WS-LAST
             MOVE 0 TO EN-HEAD-STABLE(WS-ROW)
         WHEN FUNCTION ABS(WS-HEAD - WS-LAST) > 15
             MOVE 0 TO EN-HEAD-STABLE(WS-ROW)
             MOVE WS-HEAD TO WS-LAST
             COMPUTE WS-DIFF = FUNCTION MOD(WS-HEAD - WS-BODY + 180, 360) - 180
             COMPUTE WS-BODY = WS-HEAD - FUNCTION MAX(0 - WS-MAX, FUNCTION MIN(WS-MAX, WS-DIFF))
         WHEN OTHER
             ADD 1 TO EN-HEAD-STABLE(WS-ROW)
             IF EN-HEAD-STABLE(WS-ROW) > 10
                 COMPUTE WS-RATIO = FUNCTION MIN(1, (EN-HEAD-STABLE(WS-ROW) - 10) / 10)
                 COMPUTE WS-LIMIT = WS-MAX * (1 - WS-RATIO)
                 COMPUTE WS-DIFF = FUNCTION MOD(WS-HEAD - WS-BODY + 180, 360) - 180
                 COMPUTE WS-BODY = WS-HEAD - FUNCTION MAX(0 - WS-LIMIT, FUNCTION MIN(WS-LIMIT, WS-DIFF))
             END-IF
     END-EVALUATE
     MOVE WS-HEAD TO EN-HEAD-YAW(WS-ROW)
     MOVE WS-BODY TO EN-BODY-YAW(WS-ROW)
     MOVE WS-LAST TO EN-HEAD-LAST(WS-ROW)
     CALL "ENTITY-HEAD-SEND" USING WS-ROW
     GOBACK.
 END PROGRAM MOB-HEAD-TICK.
