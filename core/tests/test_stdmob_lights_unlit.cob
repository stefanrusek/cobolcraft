*> Implementation test (CC-0068): STDMOB-LIGHTS in a chunk that is loaded and not yet lit. WORLD-CHUNK-LOAD installs a chunk without light (CK-LIT 0, light
*> arrays zero); the mob rules that read STDMOB-LIGHTS there must get the light engine's levels (docs/protocol/32 section 5.2: an open cell above the
*> terrain has sky light 15), not the zeros of the unlit arrays.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-STDMOB-LIGHTS-UNLIT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG VALUE 5.
 01 WS-CZ                  BINARY-LONG VALUE 5.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   BINARY-LONG VALUE 88.
 01 WS-Y                   BINARY-LONG VALUE 150.
 01 WS-Z                   BINARY-LONG VALUE 88.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE "N" TO TL-MODE
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW
     MOVE "test stdmob lights unlit given chunk (5, 5) loaded by WORLD-CHUNK-LOAD then it is not lit (CK-LIT 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CK-LIT(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "STDMOB-LIGHTS" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK
     MOVE "test stdmob lights unlit when STDMOB-LIGHTS reads the open cell (88, 150, 88) then sky is 15 and block 0 (1500)" TO TL-CASE
     MOVE 1500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-SKY * 100 + WS-BLOCK
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test stdmob lights unlit and the chunk is lit afterwards (CK-LIT 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CK-LIT(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-STDMOB-LIGHTS-UNLIT.
 COPY CORETEST.
