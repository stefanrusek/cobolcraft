*> CC-0219: the set of the chunks whose entities are in the entity table (core/copy/ENTCHUNKS.cpy) holds at most EC-MAX chunks; one more is fatal (FR-012), like a
*> full chunk cache. The expected exit status and error line are in test_entfull_setfull.expect.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTFULL-SETFULL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENTCHUNKS.
 PROCEDURE DIVISION.
     MOVE EC-MAX TO EC-COUNT
     CALL "EC-ROOM"
     STOP RUN.
 END PROGRAM TEST-ENTFULL-SETFULL.
