*> Test of the fallback of CobolCraft keys (CC-0217; docs/protocol/09 §1 "Fallback for CobolCraft keys", 00 §9.3): a translate
*> text whose key starts "cobolcraft." carries "fallback" = the key's en_us text right after "translate", in the JSON form
*> (TEXT-JSON, Login Disconnect) and in the network NBT form (PB-PUT-TEXT, PB-PUT-STYLED-TEXT: System Chat and Disconnect);
*> a standard key carries none, and our own decoder PB-GET-TEXT still reads the key and the arguments.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-TEXT-FALLBACK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==FB-==.
 01 WS-CAPACITY            BINARY-LONG VALUE 512.
 01 WS-EXPECTED            PIC X(512).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-TEXT                PIC X(200).
 01 WS-KEY                 PIC X(72).
 01 WS-TEXT-LENGTH         BINARY-LONG.
 01 B-OUT                  PIC X(512) BASED.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE

*>   JSON form.
     PERFORM SET-HOST-TEXT
     CALL "PB-INIT" USING FB-BUFFER WS-CAPACITY
     CALL "TEXT-JSON" USING PB-TEXT FB-BUFFER
     SET ADDRESS OF B-OUT TO FB-ADDR
     MOVE SPACES TO WS-EXPECTED
     STRING '{"translate":"cobolcraft.disconnect.name_is_host","fallback":"The name %s belongs to the host of this world",'
         '"with":["BackTickMC"]}' DELIMITED BY SIZE INTO WS-EXPECTED
     MOVE "text fallback given the name_is_host refusal when it is written as JSON then fallback follows the key"
         TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE WS-EXPECTED TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE B-OUT(1:FB-LENGTH) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-FREE" USING FB-BUFFER

     INITIALIZE PB-TEXT
     MOVE PB-TEXT-TRANSLATE TO PB-TX-KIND
     MOVE "multiplayer.disconnect.incompatible" TO PB-TX-VALUE
     MOVE 35 TO PB-TX-LENGTH
     CALL "PB-INIT" USING FB-BUFFER WS-CAPACITY
     CALL "TEXT-JSON" USING PB-TEXT FB-BUFFER
     SET ADDRESS OF B-OUT TO FB-ADDR
     MOVE "text fallback given a standard key when it is written as JSON then it has no fallback" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE '{"translate":"multiplayer.disconnect.incompatible"}' TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE B-OUT(1:FB-LENGTH) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-FREE" USING FB-BUFFER

*>   NBT form: Compound, String "translate", String "fallback", List "with", End.
     PERFORM SET-HOST-TEXT
     CALL "PB-INIT" USING FB-BUFFER WS-CAPACITY
     CALL "PB-PUT-TEXT" USING FB-BUFFER PB-TEXT
     SET ADDRESS OF B-OUT TO FB-ADDR
     MOVE SPACES TO WS-EXPECTED
     STRING X"0A" X"08" X"0009" "translate" X"0022" "cobolcraft.disconnect.name_is_host"
         X"08" X"0008" "fallback" X"002D" "The name %s belongs to the host of this world"
         X"09" X"0004" "with" X"08" X"00000001" X"000A" "BackTickMC" X"00"
         DELIMITED BY SIZE INTO WS-EXPECTED
     COMPUTE WS-LENGTH = 1 + 1 + 2 + 9 + 2 + 34 + 1 + 2 + 8 + 2 + 45 + 1 + 2 + 4 + 1 + 4 + 2 + 10 + 1
     MOVE "text fallback given the name_is_host refusal when it is written as network NBT then the bytes carry fallback"
         TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE FUNCTION HEX-OF(WS-EXPECTED(1:WS-LENGTH)) TO TL-EXPECTED
     MOVE FUNCTION HEX-OF(B-OUT(1:FB-LENGTH)) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 0 TO FB-POS FB-ERROR
     INITIALIZE PB-TEXT
     CALL "PB-GET-TEXT" USING FB-BUFFER PB-TEXT
     MOVE "text fallback given that NBT when CobolCraft's decoder reads it then the key and the argument come back" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "cobolcraft.disconnect.name_is_host BackTickMC 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     STRING PB-TX-VALUE(1:PB-TX-LENGTH) " " PB-TX-ARG-VALUE(1)(1:PB-TX-ARG-LENGTH(1)) " " FB-ERROR
         DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-FREE" USING FB-BUFFER

*>   The styled writer (command feedback) adds it too.
     PERFORM SET-HOST-TEXT
     INITIALIZE PB-TEXT-STYLE
     MOVE SPACES TO PB-TS-COLOR
     CALL "PB-INIT" USING FB-BUFFER WS-CAPACITY
     CALL "PB-PUT-STYLED-TEXT" USING FB-BUFFER PB-TEXT PB-TEXT-STYLE
     SET ADDRESS OF B-OUT TO FB-ADDR
     MOVE "text fallback given the styled writer when it writes a CobolCraft key then the bytes are those of PB-PUT-TEXT"
         TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE FUNCTION HEX-OF(WS-EXPECTED(1:WS-LENGTH)) TO TL-EXPECTED
     MOVE FUNCTION HEX-OF(B-OUT(1:FB-LENGTH)) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-FREE" USING FB-BUFFER

*>   The lookup: a key of the command catalog's table, a key no table has, and a standard key.
     MOVE "cobolcraft.selector.unsupported" TO WS-KEY
     MOVE 31 TO WS-LENGTH
     CALL "PB-TEXT-FALLBACK-FIND" USING WS-KEY WS-LENGTH WS-TEXT WS-TEXT-LENGTH
     MOVE "text fallback given a cobolcraft key of the command catalog when its fallback is looked up then one is found"
         TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TEXT-LENGTH > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "cobolcraft.no_such_key" TO WS-KEY
     MOVE 22 TO WS-LENGTH
     CALL "PB-TEXT-FALLBACK-FIND" USING WS-KEY WS-LENGTH WS-TEXT WS-TEXT-LENGTH
     MOVE "text fallback given a cobolcraft key no table has when its fallback is looked up then there is none" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TEXT-LENGTH TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "commands.gamemode.success.self" TO WS-KEY
     MOVE 30 TO WS-LENGTH
     CALL "PB-TEXT-FALLBACK-FIND" USING WS-KEY WS-LENGTH WS-TEXT WS-TEXT-LENGTH
     MOVE "text fallback given a standard key when its fallback is looked up then there is none" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TEXT-LENGTH TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SET-HOST-TEXT.
     INITIALIZE PB-TEXT
     MOVE PB-TEXT-TRANSLATE TO PB-TX-KIND
     MOVE "cobolcraft.disconnect.name_is_host" TO PB-TX-VALUE
     MOVE 34 TO PB-TX-LENGTH
     MOVE 1 TO PB-TX-ARG-COUNT
     MOVE "BackTickMC" TO PB-TX-ARG-VALUE(1)
     MOVE 10 TO PB-TX-ARG-LENGTH(1).
 END PROGRAM TEST-TEXT-FALLBACK.
