*> Opt-out marker of the world templates (CC-0074, specs/007-test-world-templates). A test program whose subject is a freshly created world (the created flag, the spawn search,
*> the cost or output of generating the spawn area) or that interposes a library program before it opens does COPY WORLDTPL. and MOVE 1 TO WT-FRESH before its first open:
*> TEST-OPEN-WORLD-IN then neither uses nor saves a template (the world is created, as before templates). Other programs get a template of the same settings when
*> one exists (CORETEST.cpy; tools/testlib/worldtpl.sh).
 01 WORLDTPL-OPTIONS EXTERNAL.
    05 WT-FRESH               BINARY-LONG.
