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
