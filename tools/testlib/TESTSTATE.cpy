*> Shared test helpers for block states and tags (test infrastructure, excluded from coverage). COPY it after the test program;
*> the test links the content library. A helper that cannot give what was asked prints one FAIL line of the test
*> harness that names the key, so the calling test fails loudly and never passes for lack of an input.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-STATE-OF.
*> USING block key (PIC X(40); "minecraft:" is optional in the standard set), property text (PIC X(80): comma separated "name=value"
*> items, spaces = none), state id out (BINARY-LONG): the first state of the block of the open content set that holds every named
*> property. An unknown key, or a block without such a state, prints "TEST state of <key> [<properties>] FAIL ..." and gives -1.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 CT-PROPS.
    05 CTP-COUNT            BINARY-LONG.
    05 CTP-ENTRY OCCURS 16 TIMES.
       10 CTP-NAME          PIC X(24).
       10 CTP-VALUE         PIC X(32).
 01 WS-ID                  BINARY-LONG.
 01 WS-ROW                 PIC X(819).
 01 WS-VIEW REDEFINES WS-ROW.
    05 FILLER              PIC X(359).
    05 WS-R-COUNT          PIC X(4).
    05 WS-R-FIRST          PIC X(5).
    05 FILLER              PIC X(451).
 01 WS-STATUS              BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-STATES              BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-HAS                 BINARY-LONG.
 01 WS-LIST                PIC X(90).
 01 WS-POINTER             BINARY-LONG.
 01 WS-WANT                PIC X(60).
 01 WS-HAVE                PIC X(60).
 LINKAGE SECTION.
 01 L-KEY                  PIC X(40).
 01 L-PROPS                PIC X(80).
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-KEY L-PROPS L-STATE.
     MOVE -1 TO L-STATE
     MOVE L-KEY TO WS-KEY
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEY WS-ID WS-ROW WS-STATUS
     IF WS-STATUS NOT = CT-OK
         DISPLAY "TEST state of " FUNCTION TRIM(L-KEY) " [" FUNCTION TRIM(L-PROPS)
                 "] FAIL expected=a block of the open content set observed=unknown key " FUNCTION TRIM(L-KEY)
         GOBACK
     END-IF
     COMPUTE WS-FIRST = FUNCTION NUMVAL(WS-R-FIRST)
     COMPUTE WS-STATES = FUNCTION NUMVAL(WS-R-COUNT)
     MOVE SPACES TO WS-LIST
     STRING FUNCTION TRIM(L-PROPS) "," DELIMITED BY SIZE INTO WS-LIST
     MOVE 0 TO WS-OK
     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I >= WS-STATES OR WS-OK = 1
         COMPUTE WS-STATE = WS-FIRST + WS-I
         CALL "CONTENT-STATE-PROPS" USING WS-STATE CT-PROPS WS-STATUS
         MOVE 1 TO WS-OK
         MOVE 1 TO WS-POINTER
         PERFORM UNTIL WS-POINTER > 90
             MOVE SPACES TO WS-WANT
             UNSTRING WS-LIST DELIMITED BY "," INTO WS-WANT WITH POINTER WS-POINTER
             IF WS-WANT NOT = SPACES
                 MOVE 0 TO WS-HAS
                 PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > CTP-COUNT
                     MOVE SPACES TO WS-HAVE
                     STRING FUNCTION TRIM(CTP-NAME(WS-J)) "=" FUNCTION TRIM(CTP-VALUE(WS-J)) DELIMITED BY SIZE INTO WS-HAVE
                     IF WS-HAVE = FUNCTION TRIM(WS-WANT)
                         MOVE 1 TO WS-HAS
                     END-IF
                 END-PERFORM
                 IF WS-HAS = 0
                     MOVE 0 TO WS-OK
                 END-IF
             END-IF
         END-PERFORM
         IF WS-OK = 1
             MOVE WS-STATE TO L-STATE
         END-IF
     END-PERFORM
     IF WS-OK = 0
         DISPLAY "TEST state of " FUNCTION TRIM(L-KEY) " [" FUNCTION TRIM(L-PROPS)
                 "] FAIL expected=a state with these properties observed=none of " FUNCTION TRIM(L-KEY)
     END-IF
     GOBACK.
 END PROGRAM TEST-STATE-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-TAG-NEED.
*> USING block tag key (PIC X(112)), block key (PIC X(40)): makes the block a member of the block tag of the open content set. A
*> block the tag holds changes nothing; else the tag is bound again through TAG-PUT with its members and the block. A tag that
*> cannot be set (unknown block key, more than 4095 members, a full tag table) prints "TEST tag need <tag> <key> FAIL ...".
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-REGISTRY            PIC X(48).
 01 WS-KEY                 PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-ROW                 PIC X(819).
 01 WS-STATUS              BINARY-LONG.
 01 WS-HAS                 BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 4095.
 01 WS-IDS-TABLE.
    05 WS-IDS              BINARY-LONG OCCURS 4096 TIMES.
 LINKAGE SECTION.
 01 L-TAG                  PIC X(112).
 01 L-KEY                  PIC X(40).
 PROCEDURE DIVISION USING L-TAG L-KEY.
     MOVE "block" TO WS-REGISTRY
     MOVE L-KEY TO WS-KEY
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEY WS-ID WS-ROW WS-STATUS
     IF WS-STATUS NOT = CT-OK
         DISPLAY "TEST tag need " FUNCTION TRIM(L-TAG) " " FUNCTION TRIM(L-KEY)
                 " FAIL expected=a block of the open content set observed=unknown key " FUNCTION TRIM(L-KEY)
         GOBACK
     END-IF
     CALL "CONTENT-TAG-HAS" USING WS-REGISTRY L-TAG WS-ID WS-HAS
     IF WS-HAS = 1
         GOBACK
     END-IF
     MOVE 0 TO WS-COUNT
     CALL "CONTENT-TAG-MEMBERS" USING WS-REGISTRY L-TAG WS-COUNT WS-IDS-TABLE WS-CAPACITY WS-STATUS
     IF WS-STATUS = CT-OK OR WS-STATUS = CT-NOT-FOUND
         ADD 1 TO WS-COUNT
         MOVE WS-ID TO WS-IDS(WS-COUNT)
         CALL "TAG-PUT" USING WS-REGISTRY L-TAG WS-COUNT WS-IDS-TABLE WS-STATUS
     END-IF
     IF WS-STATUS NOT = CT-OK
         DISPLAY "TEST tag need " FUNCTION TRIM(L-TAG) " " FUNCTION TRIM(L-KEY)
                 " FAIL expected=the tag set observed=status " WS-STATUS
     END-IF
     GOBACK.
 END PROGRAM TEST-TAG-NEED.
