# The clean-room process

CobolCraft reproduces the behaviour of a closed-source game. It does so without anyone who writes code ever reading
the game's code. This page describes how, with examples from the project's history.

The rule is Principle II of the constitution ([`.specify/memory/constitution.md`](../../.specify/memory/constitution.md)):

> Implementation MUST work from `docs/protocol/` only. Implementers MUST NOT read the shipped client jar's bytecode.
> When the spec is missing, ambiguous, or wrong, the gap MUST be resolved by updating the spec first, and only then
> implementing against the updated spec.

The procedure that applies it is the `clean-room` skill,
[`.claude/skills/clean-room/SKILL.md`](../../.claude/skills/clean-room/SKILL.md), with its reader and reviewer briefs in
`.claude/skills/clean-room/references/`.

## Three roles, three agents

Each role runs in its own fresh agent session. One agent never plays two roles.

| Role | May read | May write | Must not |
|---|---|---|---|
| **Orchestrator** | the request, `docs/`, the reader's and reviewer's reports | the briefs, the commit | open the artifact, or quote artifact content in briefs to implementers |
| **Reader** | the artifact (static reading only), `docs/` | only the target files under `docs/protocol/` or `docs/design/`, plus a scratch notes file outside the repository | read or edit code in the repository, copy code |
| **Reviewer** | the reader's doc diff, `docs/`, and the artifact when it checks a claim | a review report only | edit the docs, which go back to the reader |

Implementers, the agents that write tests and code, only ever see the committed documents. Briefs to them cite
document sections and never repeat findings that are not in the documents.

## The steps of a round

1. **Scope.** Write down what behaviour is needed and why: the ticket or spec item, the questions the documents must
   answer, and the target file.
2. **Artifact.** The operator supplies the artifact; it is never committed. Its SHA-256 is recorded. For most rounds it
   is `minecraft-26.3-client.jar`, SHA-256 `4508d006…9a2d`, as listed in
   [`docs/protocol/README.md`](../protocol/README.md).
3. **Reader.** A fresh agent reads the artifact statically (`javap`, no execution unless the operator allows it for that
   round) and writes prose, tables and data schemas into the target document, plus a short report.
4. **Review.** A second fresh agent checks the diff. If it finds problems the reader is resumed with the findings, and a
   *new* reviewer checks again. At most three rounds; anything still open becomes a numbered Open question in the
   document, or a question to the operator.
5. **Index.** The reader updates the Documents table of `docs/protocol/README.md`.
6. **Commit.** A `docs(protocol): …` commit names the artifact's SHA-256, "clean-room reader/reviewer", and the review
   verdicts. Only then may spec, plan or implementation phases use the new text.
7. **Hand-off.** Tests and code cite the new sections by number. If an implementer finds a gap, it goes back through this
   procedure; nobody opens the artifact to fill it.

## What the reader may write

- Prose, tables and formulas. No source code, no decompiled code, and no pseudocode that mirrors the artifact's control
  flow line by line. Behaviour is described in its own terms: inputs, outputs, steps, invariants.
- Data schemas are interfaces, not code: JSON Schema, schema-style tables, grammars, byte layouts and short example
  snippets of a data file are allowed. Bulk copies of data files are not.
- Class, method and field names may be cited in backticks to say *where* something was read. They are never presented as
  the design.
- Every value is either read directly or marked "(inferred)". Untraced behaviour goes into the document's numbered Open
  questions, never guessed silently.
- Each document starts with what it covers, its source artifact and SHA-256, and the method used.
- An implementer must be able to build the behaviour from the document alone; worked examples with inputs and expected
  outputs are added where they help, so tests can be written from them.

## What counts as contamination

The reviewer's brief ([`review-brief.md`](../../.claude/skills/clean-room/references/review-brief.md)) checks six things:
contamination, sufficiency, accuracy (at least five concrete claims checked against the artifact), marking, house style,
and recall. Contamination is:

- source code, decompiled code, or pseudocode that follows the artifact's control flow line by line;
- long verbatim excerpts of the artifact's strings or data beyond the constants and names an implementation needs;
- schemas padded with bulk copies of data files, or an example that stands in for a rule the text never states;
- **transcribed recall**: prose that reproduces remembered source code or wiki pages.

The last item was added after the first rounds. The operator observed on 2026-11-06 that the models running the reader
and reviewer roles carry Minecraft source code and wiki text from their training data. Such recall may describe an older
version, a mod or another edition, and it is itself a path for contamination. So the skill says "recall steers, it never
fills": a value goes into the documents only if it was read from the artifact in that round, even when it matches what
the agent remembers. Anything not read is marked "(recalled, not verified)" and listed as an Open question. Reviewers
treat claims with no visible trace to the artifact (round numbers, behaviour of an older version, wiki phrasing, values
with no class cited) as suspect and check each one.

## Examples from the history

The commit messages record each round's verdicts. Some examples:

- **The despawn round, 2026-12-04** (commit `fe2901ea`, ticket CC-0207). The operator reported finding an end city with
  no shulkers in play. A round on the despawn rules rewrote 18 §6.11 and added §6.11.1 to §6.11.4, including a table of
  all 90 mob types and whether distance can remove them, with corrections in place in documents 20, 21, 36-6, 36-8, 36-9
  and 44-2. Three review rounds: CHANGES NEEDED (7 findings), CHANGES NEEDED (2 blocking, 7 minor), CLEAN (5 nits,
  applied by the reader and not reviewed again). The correction: earlier text had said the ordinary distance rule
  applies to the shulker, and that no persistence is set for the elder guardian. The fix (CC-0211, commit `1692572e`) was
  then written against the corrected text, test first.
- **Document 61, the crosshair entity pick, 2026-12-04** (commit `4646bac1`, CC-0212). Round 1: CHANGES NEEDED, "no
  contamination, no accuracy mismatch in 24 spot-checks; two findings". Round 2, a second reviewer: CHANGES NEEDED, "19
  further claims matched; two findings". The commit also records what was *not* done: an edit to another document
  that both reviewers asked for was denied by the session's permission system, so the correction is stated in 61 §4.4
  instead.
- **Body and head yaw of a mob, 2026-12-01** (commit `0fb8087d`, CC-0103): round 1 CHANGES NEEDED (8 findings,
  applied), round 2 CLEAN.
- **Sounds and music, 2026-11-28** (commit `a434cfce`, CC-0064): three review rounds plus focused checks. This round
  established that the jar contains no audio and no sound definition file, which is why CobolCraft has no sound.
- **Lifting a player when a block grows, 2026-11-28** (commit `a4ab5ffa`): four review passes; the commit says the final
  focused review of the last edits "was stopped by an API safeguard and has not run".

58 commit subjects name a clean-room round (`git log --oneline | grep -ci 'clean-room'`).

## Where the documents live and how big they are

| Folder | What | Files | Lines | Words |
|---|---|---:|---:|---:|
| [`docs/protocol/`](../protocol/README.md) | Behaviour read from the artifact: protocol, data formats, world generation, rendering, mobs, redstone, structures, the Nether, the End, sounds and more | 172 | 133,790 | 2,416,571 |
| [`docs/design/`](../design/README.md) | What CobolCraft decides for itself: the invented `cobolcraft` content, world types, the single-player process, generation workers, built-in UI art | 9 | 7,803 | 121,236 |

Large topics are split into numbered families (for example 24, the block registry, in nine parts). A passage corrected by
a later round carries a marker naming the round, and the README lists the corrected passages.

Besides the game jar, two other artifacts were read, each for one purpose and each recorded with its SHA-256: the
Brigadier command library jar (document 15a only) and a third-party resource pack, Faithful 32x (document 14 and
`docs/design/faithful-pack-mapping.md` only).

## How implementers stay on the documents

- **Separate sessions.** The constitution's process rules (SDD 1.1 and 1.2) require a new agent session for each phase,
  with the previous phase's written artifact as its only input. An implementer starts with the documents and the task
  list, not with the reader's context.
- **Briefs cite sections, not findings.** Tasks and tickets point at document sections ("18 section 6.11.2, the row of
  `shulker`"); see any ticket in [`tickets/`](../../tickets/).
- **Tests are written from the documents.** Expected values come from the documents' worked examples and formulas,
  computed independently (for example the COBOL conventions skill notes that expected mob spawn columns "come from the
  §1.4.1 hash, computed independently from the doc").
- **Generated tables come from the documents.** `tools/gen/gen_tables.py` builds the registry copybooks in
  `content/copy/gen/` from the tables in `docs/protocol/`, and `make gate-tables` fails if they drift.
- **Gaps go back to the docs.** When an implementation phase finds the documents missing something, the answer is a new
  clean-room round, not a look at the jar. Many tickets record exactly that ("whether this part of the doc is right is a
  question for a clean-room round", CC-0207).
- **One exception, recorded.** The vibrant lighting mode is not based on a document: it is the operator's request for
  the project's own take on a look, built from the model's recollection of it (CC-0071, FR-001).

## Where the process came from

The process was set up by the operator and written down as it was practised: the skill, the briefs, the constitution
principles, and the review verdicts in commit messages. Agents ran every role (reader, reviewer, implementer); the
operator supplied the artifacts, decided the scope, and play-tested the result.
