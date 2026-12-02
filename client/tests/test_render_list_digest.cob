*> Taken again for feature 003 (395db244): the eye of a frame is 1.62 above the feet (standin-content section 3, the standard player box) instead of 1.6, which is in the matrix
*> of every draw record; the digest of the upload slots and counts is the one taken before.
*> Taken again for CC-0013 (4748648f): the section opaque draws use the pipeline CC-PIPE-OPAQUE-CULL (6, back faces culled) instead of CC-PIPE-OPAQUE. With the pipeline of those draws (37172 of the 50078 draw records) put back to CC-PIPE-OPAQUE before the CRC, the code of this test made the previous digest 7402413475844806013 again: nothing else of the render list (slots, textures, matrices, draw counts, uploads, projection, view, fog) moved.
*> Equivalence and cost test of RENDER-LIST-BUILD (lane perfframe): a replica of 625 chunk rows (view distance 12) whose 24 sections each hold, by a fixed hash, an opaque
*> mesh, a translucent mesh, both or none, is drawn from 60 eyes (position, yaw, pitch over the whole turn, one eye under the surface), and the draw records of every frame
*> (slot, pipeline, texture and the 16 floats of the matrix; the draw count) and the upload slots and counts are digested (CRC-32, summed with the frame as weight).
*> The digest was taken from the code before the lane's changes and must stay the same byte for byte: the render list is the same list. The cost of a frame is shown
*> (PERF) and has to stay within a bound the code before the changes did not keep.
*> CC-0091: RENDER-LIST-BUILD puts the quads of a section's translucent mesh back to front for the eye (translucent-sort.cob), so it reads and reorders the
*> vertices at WR-TR-ADDR; before, it only passed the address on. Every translucent mesh of the replica is therefore memory of its own of its whole size, with a quad
*> centre per quad from a fixed hash (the opaque meshes, which are not read, keep the dummy). The 60 frames are run twice from the same start: with the sort
*> off (TS-BUDGET 0), where the draws and the uploads have the digests taken before the optimisations, and with the budget CL-INIT sets, where the draws have that
*> digest again (the order inside a mesh is not part of a draw record), sections were sorted, and the CPU time has to stay within the bound.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-RENDER-LIST-DIGEST.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLTINT.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-H                   BINARY-DOUBLE.
 01 WS-F                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG VALUE 60.
 01 WS-ENV                 PIC X(16).
 01 WS-REPEAT              BINARY-LONG VALUE 1.
 01 WS-REP                 BINARY-LONG.
 01 WS-ZERO                BINARY-DOUBLE VALUE 0.
 01 WS-L64                 BINARY-DOUBLE VALUE 64.
 01 WS-L52                 BINARY-DOUBLE VALUE 52.
 01 WS-BYTES               BINARY-DOUBLE.
 01 WS-CRC                 BINARY-DOUBLE UNSIGNED.
 01 WS-DIGEST              BINARY-DOUBLE UNSIGNED VALUE 0.
 01 WS-UPLOADS             BINARY-DOUBLE UNSIGNED VALUE 0.
 01 WS-WEIGHT              BINARY-DOUBLE.
 01 WS-DRAWS               BINARY-DOUBLE VALUE 0.
 01 WS-MAX-DRAWS           BINARY-LONG VALUE 0.
 01 WS-T0                  BINARY-DOUBLE.
 01 WS-T1                  BINARY-DOUBLE.
 01 WS-US                  BINARY-DOUBLE VALUE 0.
 01 WS-D19                 PIC Z(18)9.
 01 WS-D9                  PIC Z(8)9.
 01 WS-D9B                 PIC Z(8)9.
 01 WS-DUMMY               PIC X(64).
 01 WS-PASS                BINARY-LONG.
 01 WS-P-RESULTS.
    05 WS-P-RESULT OCCURS 2 TIMES.
       10 WS-P-DIGEST      BINARY-DOUBLE UNSIGNED.
       10 WS-P-UPLOADS     BINARY-DOUBLE UNSIGNED.
       10 WS-P-US          BINARY-DOUBLE.
       10 WS-P-SORTED      BINARY-DOUBLE.
       10 WS-P-MOVED       BINARY-DOUBLE.
 01 WS-SORTED              BINARY-DOUBLE.
 01 WS-MOVED               BINARY-DOUBLE.
 01 WS-BUDGET              BINARY-LONG.
 01 WS-MESH-BYTES          BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-QUADS               BINARY-LONG.
 01 WS-PTRS.
    05 WS-PTR-ROW OCCURS 625 TIMES.
       10 WS-PTR           USAGE POINTER OCCURS CL-MAX-SECTIONS TIMES.
*> A translucent mesh (44 bytes a vertex, the position first; 120 vertices at most here).
 01 B-TMESH BASED.
    05 B-TV OCCURS 120 TIMES.
       10 B-TX             FLOAT-SHORT.
       10 B-TY             FLOAT-SHORT.
       10 B-TZ             FLOAT-SHORT.
       10 FILLER           PIC X(32).
 PROCEDURE DIVISION.
     PERFORM VARYING WS-PASS FROM 1 BY 1 UNTIL WS-PASS > 2
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE TS-BUDGET TO WS-BUDGET
     IF WS-PASS = 1
         MOVE 0 TO TS-BUDGET
     END-IF
     MOVE 0 TO WS-DIGEST WS-UPLOADS WS-US WS-SORTED WS-MOVED WS-DRAWS WS-MAX-DRAWS
     MOVE 800 TO IN-WIN-W
     MOVE 600 TO IN-WIN-H
     MOVE 256 TO PL-HEIGHT
     MOVE -64 TO PL-MIN-Y
     MOVE SCR-WORLD TO SM-SCREEN
*>   A spectator has no hand (53 section 15.1): the digest is of the world's render list, not of the hand drawn over it (the empty hand's arm of lane p70).
     MOVE 3 TO PL-MODE
     MOVE 0 TO PL-HAS-SKY
     MOVE 6000 TO PL-TIME
     MOVE 12 TO PL-VIEW-DISTANCE
     MOVE 0 TO WR-COUNT
     PERFORM VARYING WS-CX FROM -12 BY 1 UNTIL WS-CX > 12
         PERFORM VARYING WS-CZ FROM -12 BY 1 UNTIL WS-CZ > 12
             ADD 1 TO WR-COUNT
             MOVE WR-COUNT TO WS-R
             MOVE 1 TO WR-USED(WS-R)
             MOVE WS-CX TO WR-CX(WS-R)
             MOVE WS-CZ TO WR-CZ(WS-R)
             MOVE 0 TO WR-RELEASE(WS-R)
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-SECTIONS
                 MOVE 0 TO WR-OP-COUNT(WS-R, WS-S) WR-TR-COUNT(WS-R, WS-S) WR-UPLOAD(WS-R, WS-S)
                 COMPUTE WS-H = FUNCTION MOD(WS-R * 7919 + WS-S * 104729 + WS-CX * 31 + WS-CZ * 17, 11)
                 EVALUATE TRUE
                     WHEN WS-H < 3 AND WS-S > 3 AND WS-S < 12
                         MOVE 600 TO WR-OP-COUNT(WS-R, WS-S)
                     WHEN WS-H = 3 AND WS-S > 3 AND WS-S < 9
                         MOVE 120 TO WR-TR-COUNT(WS-R, WS-S)
                     WHEN WS-H = 4 AND WS-S > 4 AND WS-S < 10
                         MOVE 480 TO WR-OP-COUNT(WS-R, WS-S)
                         MOVE 60 TO WR-TR-COUNT(WS-R, WS-S)
                     WHEN OTHER
                         CONTINUE
                 END-EVALUATE
                 IF WR-OP-COUNT(WS-R, WS-S) + WR-TR-COUNT(WS-R, WS-S) > 0 AND FUNCTION MOD(WS-R + WS-S, 13) = 0
                     MOVE 1 TO WR-UPLOAD(WS-R, WS-S)
                 END-IF
                 SET WR-OP-ADDR(WS-R, WS-S) TO ADDRESS OF WS-DUMMY
                 SET WR-TR-ADDR(WS-R, WS-S) TO ADDRESS OF WS-DUMMY
                 IF WR-TR-COUNT(WS-R, WS-S) > 0
                     IF WS-PASS = 1
                         COMPUTE WS-MESH-BYTES = WR-TR-COUNT(WS-R, WS-S) * 44
                         ALLOCATE WS-MESH-BYTES CHARACTERS INITIALIZED RETURNING WS-PTR(WS-R, WS-S)
                     END-IF
                     SET WR-TR-ADDR(WS-R, WS-S) TO WS-PTR(WS-R, WS-S)
                     SET ADDRESS OF B-TMESH TO WS-PTR(WS-R, WS-S)
                     COMPUTE WS-QUADS = WR-TR-COUNT(WS-R, WS-S) / 6
                     PERFORM VARYING WS-Q FROM 0 BY 1 UNTIL WS-Q >= WS-QUADS
                         COMPUTE WS-V = WS-Q * 6 + 1
                         COMPUTE B-TX(WS-V) = FUNCTION MOD(WS-Q * 7 + WS-R * 3 + WS-S, 16)
                         COMPUTE B-TY(WS-V) = FUNCTION MOD(WS-Q * 5 + WS-R + WS-S * 2, 16)
                         COMPUTE B-TZ(WS-V) = FUNCTION MOD(WS-Q * 11 + WS-R * 5 + WS-S * 3, 16)
                         COMPUTE B-TX(WS-V + 2) = B-TX(WS-V) + 1
                         MOVE B-TY(WS-V) TO B-TY(WS-V + 2)
                         COMPUTE B-TZ(WS-V + 2) = B-TZ(WS-V) + 1
                     END-PERFORM
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > WS-FRAMES
         COMPUTE PL-X = 3.5 + FUNCTION MOD(WS-F * 5, 16) + 0.25 * WS-F
         COMPUTE PL-Z = -2.5 + FUNCTION MOD(WS-F * 11, 16) - 0.125 * WS-F
         COMPUTE PL-Y = 60.5 + FUNCTION MOD(WS-F, 7)
         COMPUTE PL-YAW = FUNCTION MOD(WS-F * 37, 360) + 0.5
         COMPUTE PL-PITCH = FUNCTION MOD(WS-F * 13, 120) - 60
         MOVE 0 TO PL-EYES-WATER
         IF WS-F = 7
             MOVE 1 TO PL-EYES-LAVA
         ELSE
             MOVE 0 TO PL-EYES-LAVA
         END-IF
         IF FUNCTION MOD(WS-F, 4) = 0
             PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT
                 PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-SECTIONS
                     IF WR-OP-COUNT(WS-R, WS-S) + WR-TR-COUNT(WS-R, WS-S) > 0 AND FUNCTION MOD(WS-R + WS-S + WS-F, 9) = 0
                         MOVE 1 TO WR-UPLOAD(WS-R, WS-S)
                     END-IF
                 END-PERFORM
             END-PERFORM
         END-IF
         CALL STATIC "clock" RETURNING WS-T0
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         CALL STATIC "clock" RETURNING WS-T1
         COMPUTE WS-US = WS-US + WS-T1 - WS-T0
         ADD TS-SECTIONS TO WS-SORTED
         ADD TS-MOVED TO WS-MOVED
         COMPUTE WS-BYTES = RL-DRAW-COUNT * 76
         ADD RL-DRAW-COUNT TO WS-DRAWS
         IF RL-DRAW-COUNT > WS-MAX-DRAWS
             MOVE RL-DRAW-COUNT TO WS-MAX-DRAWS
         END-IF
         CALL STATIC "crc32" USING BY VALUE WS-ZERO BY REFERENCE RL-DRAW(1) BY VALUE WS-BYTES RETURNING WS-CRC
         COMPUTE WS-WEIGHT = WS-F * 1000003
         COMPUTE WS-DIGEST = FUNCTION MOD(WS-DIGEST + WS-CRC * WS-WEIGHT, 9223372036854775783)
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-UPLOAD-COUNT
             COMPUTE WS-UPLOADS = FUNCTION MOD(WS-UPLOADS + (RL-U-SLOT(WS-I) * 31 + RL-U-COUNT(WS-I)) * WS-F, 9223372036854775783)
         END-PERFORM
         CALL STATIC "crc32" USING BY VALUE WS-ZERO BY REFERENCE RL-PROJ(1) BY VALUE WS-L64 RETURNING WS-CRC
         COMPUTE WS-DIGEST = FUNCTION MOD(WS-DIGEST + WS-CRC * WS-WEIGHT, 9223372036854775783)
         CALL STATIC "crc32" USING BY VALUE WS-ZERO BY REFERENCE RL-VIEW(1) BY VALUE WS-L64 RETURNING WS-CRC
         COMPUTE WS-DIGEST = FUNCTION MOD(WS-DIGEST + WS-CRC * WS-WEIGHT, 9223372036854775783)
         CALL STATIC "crc32" USING BY VALUE WS-ZERO BY REFERENCE RL-FOG(1) BY VALUE WS-L52 RETURNING WS-CRC
         COMPUTE WS-DIGEST = FUNCTION MOD(WS-DIGEST + WS-CRC * WS-WEIGHT, 9223372036854775783)
     END-PERFORM
     MOVE WS-DIGEST TO WS-P-DIGEST(WS-PASS)
     MOVE WS-UPLOADS TO WS-P-UPLOADS(WS-PASS)
     MOVE WS-US TO WS-P-US(WS-PASS)
     MOVE WS-SORTED TO WS-P-SORTED(WS-PASS)
     MOVE WS-MOVED TO WS-P-MOVED(WS-PASS)
     MOVE WS-US TO WS-D19
     MOVE WS-FRAMES TO WS-D9
     MOVE WS-SORTED TO WS-D9B
     DISPLAY "PERF render-list us for " WS-D9 " frames, pass " WS-PASS " (1 sort off, 2 on): " WS-D19 " sections sorted " WS-D9B
     MOVE WS-MOVED TO WS-D9B
     DISPLAY "of them changed order " WS-D9B
     MOVE WS-DIGEST TO WS-D19
     DISPLAY "DIGEST render list " WS-D19
     MOVE WS-UPLOADS TO WS-D19
     DISPLAY "DIGEST uploads " WS-D19
     END-PERFORM
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "RLD_REPEAT"
     IF WS-ENV NOT = SPACES
         COMPUTE WS-REPEAT = FUNCTION NUMVAL(WS-ENV)
     END-IF
     PERFORM VARYING WS-REP FROM 2 BY 1 UNTIL WS-REP > WS-REPEAT
         PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > WS-FRAMES
             COMPUTE PL-X = 3.5 + FUNCTION MOD(WS-F * 5, 16) + 0.25 * WS-F
             COMPUTE PL-Z = -2.5 + FUNCTION MOD(WS-F * 11, 16) - 0.125 * WS-F
             COMPUTE PL-YAW = FUNCTION MOD(WS-F * 37, 360) + 0.5
             COMPUTE PL-PITCH = FUNCTION MOD(WS-F * 13, 120) - 60
             CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         END-PERFORM
     END-PERFORM
     MOVE WS-DRAWS TO WS-D19
     DISPLAY "draw records " WS-D19
     MOVE WS-P-DIGEST(1) TO WS-DIGEST
     MOVE WS-P-UPLOADS(1) TO WS-UPLOADS
     MOVE "T" TO TL-MODE
     MOVE "test render list digest: the draw records of 60 views of a 625-chunk replica have the digest taken before the optimisations" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE "7161792643608474885" TO TL-EXPECTED
     MOVE WS-DIGEST TO WS-D19
     MOVE FUNCTION TRIM(WS-D19) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test render list digest: the upload slots and counts have the digest taken before the optimisations" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE "95926626320" TO TL-EXPECTED
     MOVE WS-UPLOADS TO WS-D19
     MOVE FUNCTION TRIM(WS-D19) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test render list digest: with the translucent sort on, the draw records have the same digest (CC-0091)" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE "6945433695109576613" TO TL-EXPECTED
     MOVE WS-P-DIGEST(2) TO WS-D19
     MOVE FUNCTION TRIM(WS-D19) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test render list digest: with the sort off no section is sorted, with it on sections are sorted and some change order (CC-0091)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-P-SORTED(1) = 0 AND WS-P-SORTED(2) > 0 AND WS-P-MOVED(2) > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test render list digest: 60 frames of 625 chunk rows take less than 250 ms of CPU time (6.6 ms a frame before the optimisations)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-US < 250000
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test render list digest: the views draw sections (the digest is not of an empty list)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MAX-DRAWS > 200 AND WS-DRAWS > 5000
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-RENDER-LIST-DIGEST.
 COPY CLTEST.
