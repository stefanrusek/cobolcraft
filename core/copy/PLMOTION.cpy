*> The core's motion state of every player (specs/003-vanilla-movement/data-model.md section 1; contracts/motion-engine.md
*> section 2): one motion record of contract/copy/CTMOTION.cpy per row of CORE-PLAYERS (CORESTATE.cpy), under the names PM-
*> in place of MO- (PM-ENTRY(row) is one MO-STATE and is passed to the motion engine as it is). EXTERNAL, so every program
*> that COPYs this book shares the one record. Kept beside CORESTATE.cpy, not in it.
*>   PM-FALL-DISTANCE  the server fall distance of 59 section 12 (replaces the fall start of CORESTATE.cpy).
*>   PM-FALL-MODE      1 for every player: a move of the engine only resets the distance, MOTION-FALL accumulates it per
*>                     position packet (59 section 12.1).
*>   PLAYER-MOTION-NEW (core/src/player-motion.cob) clears the record of a row for a new player.
 01 CORE-PLMOTION EXTERNAL.
 COPY CTMOTION REPLACING ==01 MO-STATE.== BY ==05 PM-ENTRY OCCURS 64 TIMES.== LEADING ==MO-== BY ==PM-==.
*> The movement attributes of every player (data-model section 4; 59 sections 11.2 to 11.5; core/src/player-attributes.cob).
*>   PA-IN(row, n)     what the modifiers follow from, as PLAYER-ATTR-EVAL last found it: 1 the Speed level, 2 the Slowness level,
*>                     3 the sprint flag, 4 the level of the active Soul Speed (0 inactive), 5 the Depth Strider level of the feet
*>                     slot, 6 the Swift Sneak level of the legs slot, 7 the Jump Boost level.
*>   PA-SENT(row, n)   the same as the player was last told (Update Attributes; a new player's are all 0, the defaults).
*>   PA-SAFE-FALL      the effective safe fall distance (the other effective values are PM-ATTR-SPEED, -SNEAK, -WATER and
*>                     -EFFICIENCY of the motion record).
*>   PA-SEEN-*         what the Soul Speed activation last saw (11.4): the block position, the feet slot's item and patch, the mode.
*>   PA-TICKS          the tick count of the player's tracker pass (update interval 2, 18 section 9.2).
*> The server velocity of a player is PM-VX, PM-VY, PM-VZ of its motion record (59 section 13.5).
*>   PA-VEL-MARK       1 while the velocity was changed by an impact and not yet sent (59 section 13.5).
    05 PA-ENTRY OCCURS 64 TIMES.
       10 PA-IN                   BINARY-LONG OCCURS 7 TIMES.
       10 PA-SENT                 BINARY-LONG OCCURS 7 TIMES.
       10 PA-SAFE-FALL            FLOAT-LONG.
       10 PA-SEEN                 BINARY-LONG.
       10 PA-SEEN-X               BINARY-LONG.
       10 PA-SEEN-Y               BINARY-LONG.
       10 PA-SEEN-Z               BINARY-LONG.
       10 PA-SEEN-ITEM            BINARY-LONG.
       10 PA-SEEN-VAR             BINARY-LONG.
       10 PA-SEEN-MODE            BINARY-LONG.
       10 PA-TICKS                BINARY-LONG.
       10 PA-VEL-MARK             BINARY-LONG.
*> Teleports and the known movement (59 section 13.2; core/src/player-teleport.cob).
*>   PA-KNOWN-X, -Y, -Z  the known movement: the displacement of the last accepted movement packet (zero for one without a
*>                       position change, for a new player, and after a Client Tick End with no accepted packet since the last).
*>   PA-MOVED            1 when a movement packet was accepted since the last Client Tick End.
*>   PA-AWAIT-X, -Y, -Z  the awaited position of the last teleport sent (unconfirmed while CN-TELEPORT-ACKED of the connection is 0).
*>   PA-AWAIT-TICK       CW-TICKS when that teleport was sent or last re-sent.
       10 PA-KNOWN-X              FLOAT-LONG.
       10 PA-KNOWN-Y              FLOAT-LONG.
       10 PA-KNOWN-Z              FLOAT-LONG.
       10 PA-MOVED                BINARY-LONG.
       10 PA-AWAIT-X              FLOAT-LONG.
       10 PA-AWAIT-Y              FLOAT-LONG.
       10 PA-AWAIT-Z              FLOAT-LONG.
       10 PA-AWAIT-TICK           BINARY-DOUBLE.
