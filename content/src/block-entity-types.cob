*> The block entity types and their valid blocks (docs/protocol/31-block-entities-1 section 3.1), moved unchanged from
*> core/src/be-31-1.cob so that the movement tables of content (content/src/block-movement.cob, the block entity bit of BSH-FLAGS)
*> and the core read one table:
*>   BE-TYPE-ROW the row of a type; BE-VALID-BLOCK USING type, block key ("minecraft:" form, PIC X(48)), key length, valid out.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BE-TYPE-ROW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROWS.
    05 FILLER PIC X(126) VALUE "furnace                 0 |furnace|                                                                                           ".
    05 FILLER PIC X(126) VALUE "chest                   0C|chest|                                                                                             ".
    05 FILLER PIC X(126) VALUE "trapped_chest           0 |trapped_chest|                                                                                     ".
    05 FILLER PIC X(126) VALUE "ender_chest             0 |ender_chest|                                                                                       ".
    05 FILLER PIC X(126) VALUE "jukebox                 0 |jukebox|                                                                                           ".
    05 FILLER PIC X(126) VALUE "dispenser               0 |dispenser|                                                                                         ".
    05 FILLER PIC X(126) VALUE "dropper                 0 |dropper|                                                                                           ".
    05 FILLER PIC X(126) VALUE "sign                    1S|                                                                                                   ".
    05 FILLER PIC X(126) VALUE "hanging_sign            1H|                                                                                                   ".
    05 FILLER PIC X(126) VALUE "mob_spawner             1 |spawner|                                                                                           ".
    05 FILLER PIC X(126) VALUE "creaking_heart          0 |creaking_heart|                                                                                    ".
    05 FILLER PIC X(126) VALUE "piston                  0 |moving_piston|                                                                                     ".
    05 FILLER PIC X(126) VALUE "brewing_stand           0 |brewing_stand|                                                                                     ".
    05 FILLER PIC X(126) VALUE "enchanting_table        0 |enchanting_table|                                                                                  ".
    05 FILLER PIC X(126) VALUE "end_portal              0 |end_portal|                                                                                        ".
    05 FILLER PIC X(126) VALUE "beacon                  0 |beacon|                                                                                            ".
    05 FILLER PIC X(126) VALUE "skull                   0K|                                                                                                   ".
    05 FILLER PIC X(126) VALUE "daylight_detector       0 |daylight_detector|                                                                                 ".
    05 FILLER PIC X(126) VALUE "hopper                  0 |hopper|                                                                                            ".
    05 FILLER PIC X(126) VALUE "comparator              0 |comparator|                                                                                        ".
    05 FILLER PIC X(126) VALUE "banner                  0B|                                                                                                   ".
    05 FILLER PIC X(126) VALUE "structure_block         0 |structure_block|                                                                                   ".
    05 FILLER PIC X(126) VALUE "end_gateway             0 |end_gateway|                                                                                       ".
    05 FILLER PIC X(126) VALUE "command_block           1 |command_block|chain_command_block|repeating_command_block|                                         ".
    05 FILLER PIC X(126) VALUE "shulker_box             0X|shulker_box|                                                                                       ".
    05 FILLER PIC X(126) VALUE "conduit                 0 |conduit|                                                                                           ".
    05 FILLER PIC X(126) VALUE "barrel                  0 |barrel|                                                                                            ".
    05 FILLER PIC X(126) VALUE "smoker                  0 |smoker|                                                                                            ".
    05 FILLER PIC X(126) VALUE "blast_furnace           0 |blast_furnace|                                                                                     ".
    05 FILLER PIC X(126) VALUE "lectern                 1 |lectern|                                                                                           ".
    05 FILLER PIC X(126) VALUE "bell                    0 |bell|                                                                                              ".
    05 FILLER PIC X(126) VALUE "jigsaw                  0 |jigsaw|                                                                                            ".
    05 FILLER PIC X(126) VALUE "campfire                0 |campfire|soul_campfire|                                                                            ".
    05 FILLER PIC X(126) VALUE "beehive                 0 |bee_nest|beehive|                                                                                  ".
    05 FILLER PIC X(126) VALUE "sculk_sensor            0 |sculk_sensor|                                                                                      ".
    05 FILLER PIC X(126) VALUE "calibrated_sculk_sensor 0 |calibrated_sculk_sensor|                                                                           ".
    05 FILLER PIC X(126) VALUE "sculk_catalyst          0 |sculk_catalyst|                                                                                    ".
    05 FILLER PIC X(126) VALUE "sculk_shrieker          0 |sculk_shrieker|                                                                                    ".
    05 FILLER PIC X(126) VALUE "chiseled_bookshelf      0 |chiseled_bookshelf|                                                                                ".
    05 FILLER PIC X(126) VALUE "shelf                   0F|                                                                                                   ".
    05 FILLER PIC X(126) VALUE "brushable_block         0 |suspicious_sand|suspicious_gravel|                                                                 ".
    05 FILLER PIC X(126) VALUE "decorated_pot           0 |decorated_pot|                                                                                     ".
    05 FILLER PIC X(126) VALUE "crafter                 0 |crafter|                                                                                           ".
    05 FILLER PIC X(126) VALUE "trial_spawner           1 |trial_spawner|                                                                                     ".
    05 FILLER PIC X(126) VALUE "vault                   0 |vault|                                                                                             ".
    05 FILLER PIC X(126) VALUE "test_block              0 |test_block|                                                                                        ".
    05 FILLER PIC X(126) VALUE "test_instance_block     0 |test_instance_block|                                                                               ".
    05 FILLER PIC X(126) VALUE "copper_golem_statue     0G|                                                                                                   ".
    05 FILLER PIC X(126) VALUE "potent_sulfur           0 |potent_sulfur|                                                                                     ".

 01 FILLER REDEFINES WS-ROWS.
    05 WS-ROW OCCURS 49 TIMES.
       10 WS-KEY             PIC X(24).
       10 WS-OP              PIC 9.
       10 WS-FAMILY          PIC X.
       10 WS-LIST            PIC X(100).
 LINKAGE SECTION.
 01 L-TYPE                 BINARY-LONG.
 01 L-ROW                  PIC X(126).
 PROCEDURE DIVISION USING L-TYPE L-ROW.
     MOVE WS-ROW(L-TYPE + 1) TO L-ROW
     GOBACK.
 END PROGRAM BE-TYPE-ROW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BE-VALID-BLOCK.
*> The valid blocks of a type (31-1 section 3.1): an exact block name of its row, or a family: copper chests and copper golem
*> statues (optional waxed_, optional weathering prefix), a wood, colour or skull-kind name with one of the family suffixes.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-FAMILIES.
    05 FILLER PIC X(22) VALUE "S_wall_sign        10W".
    05 FILLER PIC X(22) VALUE "S_sign             05W".
    05 FILLER PIC X(22) VALUE "H_wall_hanging_sign18W".
    05 FILLER PIC X(22) VALUE "H_hanging_sign     13W".
    05 FILLER PIC X(22) VALUE "B_wall_banner      12C".
    05 FILLER PIC X(22) VALUE "B_banner           07C".
    05 FILLER PIC X(22) VALUE "X_shulker_box      12C".
    05 FILLER PIC X(22) VALUE "F_shelf            06W".
    05 FILLER PIC X(22) VALUE "K_wall_skull       11S".
    05 FILLER PIC X(22) VALUE "K_skull            06S".
    05 FILLER PIC X(22) VALUE "K_wall_head        10H".
    05 FILLER PIC X(22) VALUE "K_head             05H".
 01 FILLER REDEFINES WS-FAMILIES.
    05 WS-FAM OCCURS 12 TIMES.
       10 WS-FAM-CODE        PIC X.
       10 WS-FAM-SUFFIX      PIC X(18).
       10 WS-FAM-LENGTH      PIC 99.
       10 WS-FAM-LIST        PIC X.
 01 WS-WOODS               PIC X(120) VALUE "|oak|spruce|birch|acacia|cherry|jungle|dark_oak|pale_oak|crimson|warped|mangrove|bamboo|poplar|".
 01 WS-COLOURS             PIC X(150) VALUE "|white|orange|magenta|light_blue|yellow|lime|pink|gray|light_gray|cyan|purple|blue|brown|green|red|black|".
 01 WS-SKULLS              PIC X(40) VALUE "|skeleton|wither_skeleton|".
 01 WS-HEADS               PIC X(60) VALUE "|zombie|creeper|dragon|player|piglin|".
 01 WS-WEATHER             PIC X(30) VALUE "exposed_  weathered_oxidized_ ".
 01 WS-NAME                PIC X(48).
 01 WS-NAME-LENGTH         BINARY-LONG.
 01 WS-BASE                PIC X(48).
 01 WS-BASE-LENGTH         BINARY-LONG.
 01 WS-PROBE               PIC X(52).
 01 WS-COUNT               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-SL                  BINARY-LONG.
 01 WS-START               BINARY-LONG.
 01 WS-CORE                PIC X(24).
 01 WS-CORE-LENGTH         BINARY-LONG.
 01 WS-ROWKEY              PIC X(24).
 01 WS-ROWLEN              BINARY-LONG.
 01 WS-OP                  BINARY-LONG.
 01 WS-FAMILY              PIC X.
 01 WS-LIST                PIC X(100).
 01 WS-TAB                 PIC X(126).
 LINKAGE SECTION.
 01 L-TYPE                 BINARY-LONG.
 01 L-KEY                  PIC X(48).
 01 L-KEY-LENGTH           BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-TYPE L-KEY L-KEY-LENGTH L-RESULT.
     MOVE 0 TO L-RESULT
     IF L-TYPE < 0 OR L-TYPE > 48 OR L-KEY-LENGTH < 12 OR L-KEY(1:10) NOT = "minecraft:"
         GOBACK
     END-IF
     COMPUTE WS-NAME-LENGTH = L-KEY-LENGTH - 10
     MOVE SPACES TO WS-NAME
     MOVE L-KEY(11:WS-NAME-LENGTH) TO WS-NAME
     CALL "BE-TYPE-ROW" USING L-TYPE WS-TAB
     MOVE WS-TAB(26:1) TO WS-FAMILY
     MOVE WS-TAB(27:100) TO WS-LIST
     MOVE SPACES TO WS-PROBE
     STRING "|" WS-NAME(1:WS-NAME-LENGTH) "|" DELIMITED BY SIZE INTO WS-PROBE
     COMPUTE WS-SL = WS-NAME-LENGTH + 2
     MOVE 0 TO WS-COUNT
     INSPECT WS-LIST TALLYING WS-COUNT FOR ALL WS-PROBE(1:WS-SL)
     IF WS-COUNT > 0
         MOVE 1 TO L-RESULT
         GOBACK
     END-IF
*>   Copper chest and copper golem statue: waxed_ and one weathering prefix are optional.
     IF WS-FAMILY = "C" OR WS-FAMILY = "G"
         MOVE "copper_chest" TO WS-CORE
         MOVE 12 TO WS-CORE-LENGTH
         IF WS-FAMILY = "G"
             MOVE "copper_golem_statue" TO WS-CORE
             MOVE 19 TO WS-CORE-LENGTH
         END-IF
         MOVE 1 TO WS-START
         IF WS-NAME-LENGTH > 6 AND WS-NAME(1:6) = "waxed_"
             MOVE 7 TO WS-START
         END-IF
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
             COMPUTE WS-K = (WS-I - 1) * 10 + 1
             MOVE WS-WEATHER(WS-K:10) TO WS-ROWKEY
             MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-ROWKEY)) TO WS-ROWLEN
             COMPUTE WS-SL = WS-NAME-LENGTH - WS-START + 1
             IF WS-SL > WS-ROWLEN AND WS-NAME(WS-START:WS-ROWLEN) = WS-ROWKEY(1:WS-ROWLEN)
                 COMPUTE WS-START = WS-START + WS-ROWLEN
                 EXIT PERFORM
             END-IF
         END-PERFORM
         COMPUTE WS-SL = WS-NAME-LENGTH - WS-START + 1
         IF WS-SL = WS-CORE-LENGTH AND WS-NAME(WS-START:WS-SL) = WS-CORE(1:WS-CORE-LENGTH)
             MOVE 1 TO L-RESULT
         END-IF
         GOBACK
     END-IF
*>   Suffix families: the part before the suffix must be a member of the family's list.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         IF WS-FAM-CODE(WS-I) = WS-FAMILY AND L-RESULT = 0
             MOVE WS-FAM-LENGTH(WS-I) TO WS-SL
             COMPUTE WS-BASE-LENGTH = WS-NAME-LENGTH - WS-SL
             IF WS-BASE-LENGTH > 0 AND WS-NAME(WS-BASE-LENGTH + 1:WS-SL) = WS-FAM-SUFFIX(WS-I)(1:WS-SL)
                 MOVE SPACES TO WS-PROBE
                 STRING "|" WS-NAME(1:WS-BASE-LENGTH) "|" DELIMITED BY SIZE INTO WS-PROBE
                 COMPUTE WS-SL = WS-BASE-LENGTH + 2
                 MOVE 0 TO WS-COUNT
                 EVALUATE WS-FAM-LIST(WS-I)
                     WHEN "W" INSPECT WS-WOODS TALLYING WS-COUNT FOR ALL WS-PROBE(1:WS-SL)
                     WHEN "C" INSPECT WS-COLOURS TALLYING WS-COUNT FOR ALL WS-PROBE(1:WS-SL)
                     WHEN "S" INSPECT WS-SKULLS TALLYING WS-COUNT FOR ALL WS-PROBE(1:WS-SL)
                     WHEN OTHER INSPECT WS-HEADS TALLYING WS-COUNT FOR ALL WS-PROBE(1:WS-SL)
                 END-EVALUATE
                 IF WS-COUNT > 0
                     MOVE 1 TO L-RESULT
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM BE-VALID-BLOCK.
