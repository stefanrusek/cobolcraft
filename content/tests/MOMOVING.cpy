*> The moving-block program of the content-level tests (test infrastructure; contracts/moving-blocks.md section 2). COPY it after
*> the test program. TEST-MOVING-SET stores the one record; TEST-MOVING-CELL (the pointer a test hands the world access) answers
*> it for its cell while its kind is not 0.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-STORE.
*> USING operation (PIC X: S set, G get), a moving block record: the one record of the test's moving-block program.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOVING REPLACING LEADING ==MV-== BY ==KP-==.
 LINKAGE SECTION.
 01 L-OP                    PIC X.
 COPY CTMOVING.
 PROCEDURE DIVISION USING L-OP MV-RECORD.
     IF L-OP = "S"
         MOVE MV-RECORD TO KP-RECORD
     ELSE
         MOVE KP-RECORD TO MV-RECORD
     END-IF
     GOBACK.
 END PROGRAM TEST-MOVING-STORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-SET.
*> USING a moving block record: the record the test's moving-block program answers for its cell (kind 0: none).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                   PIC X VALUE "S".
 LINKAGE SECTION.
 COPY CTMOVING.
 PROCEDURE DIVISION USING MV-RECORD.
     CALL "TEST-MOVING-STORE" USING WS-OP MV-RECORD
     GOBACK.
 END PROGRAM TEST-MOVING-SET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-CELL.
*> The moving-block program of the test (contracts/moving-blocks.md section 2). USING handle, block x, y, z (BINARY-LONG), record
*> out, found out: the stored record when its kind is not 0 and its cell is the one asked.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                   PIC X VALUE "G".
 COPY CTMOVING REPLACING LEADING ==MV-== BY ==KP-==.
 LINKAGE SECTION.
 01 L-HANDLE                BINARY-LONG.
 01 L-X                     BINARY-LONG.
 01 L-Y                     BINARY-LONG.
 01 L-Z                     BINARY-LONG.
 COPY CTMOVING.
 01 L-FOUND                 BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z MV-RECORD L-FOUND.
     MOVE 0 TO L-FOUND
     CALL "TEST-MOVING-STORE" USING WS-OP KP-RECORD
     IF KP-KIND NOT = 0 AND KP-X = L-X AND KP-Y = L-Y AND KP-Z = L-Z
         MOVE KP-RECORD TO MV-RECORD
         MOVE 1 TO L-FOUND
     END-IF
     GOBACK.
 END PROGRAM TEST-MOVING-CELL.
