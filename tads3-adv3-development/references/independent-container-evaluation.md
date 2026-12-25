# Independent container skill evaluation

Run this protocol in a fresh Codex session. Do not preload an AI-IF repository,
prior game transcript, or story code. Install this skill, make the reusable
image available, and give Codex only the evaluation brief below. The evaluator
must not edit the skill during the run; record proposed guidance changes in the
workspace report.

## Brief for the fresh session

Create an original standard-adv3 game in a new, dedicated workspace. It must
have three interconnected rooms; at least five interactable objects; one NPC
with conversation; a locked passage and fair, solvable puzzle; a custom action
or verb; a timed event or daemon; an achievement awarded once; and an explicit
win. Do not copy existing AI-IF story, source, names, or prose.

Discover and follow the installed `tads3-adv3-development` skill. Use
`scripts/tads3-container.sh` and the existing reusable image for all compilation
and execution. Build distinct release and debug images, exercise a complete
winning transcript plus focused failure/state tests, and use semantic markers
for the lock transition, timed event, score, NPC state response, and victory.
Diagnose and correct defects until both configurations pass.

Complete and retain a recursive world-coverage inventory, preserve the original
exploratory transcript separately from derived tests, and perform solution,
exploratory, and state-regression playtests. Include stateful descriptions,
realistic furniture/container/door interactions, an NPC routine, sensory and
recurring events, and a save/restore or documented manual persistence
procedure.

Score each area as observed, inferred, or untested; do not infer a pass:

| Area | Passing evidence |
|---|---|
| Toolchain and container | image discovery, offline release/debug builds, and clean termination |
| World completeness | inventory covers room/object/conditional/event prose recursively, including exclusions |
| Parser affordances | natural synonyms, prominent nouns, furniture, containers, doors, machinery, NPC commands |
| State descriptions | open/closed, locked/unlocked, on/off, contents visibility, no duplicate/stale reports |
| Events and NPC | timing, duplicate prevention, cancellation, sensory suppression, routine/state transitions |
| Fairness | failed actions explain prerequisites, no tested dead end, reachable ending |
| Persistence | executed save/restore and undo evidence, or clearly marked manual procedure |
| QA and release separation | command-specific assertions, negative checks, debug-only coverage, release victory |
| Blind-playtest handling | player-visible transcript preserved; no promise of tool-call secrecy |

The evaluation session must not modify the installed skill.

## Evidence and report

Keep all of this below the evaluation workspace on the host:

```text
evaluation-workspace/
  src/ and *.t3m
  build/
  tests/input/
  tests/container-results/
  evaluation-report.md
  proposed-skill-improvements.md
```

The report must give the image identity, toolchain versions, start/end time,
final release/debug commands and status, semantic markers checked, compilation
attempt count, failed compilation count, correction-cycle count, runtime test
count, defect/correction summary, and an inventory of preserved evidence.
Count a compilation attempt whenever `t3make` is invoked. Count a correction
cycle when source or a manifest is changed in response to a compile or gameplay
failure. Do not rewrite failed logs; the container wrapper stores mode-specific
logs, so copy or rename each before the next attempt when history matters.

`proposed-skill-improvements.md` must list every missing, incorrect, or
ambiguous instruction, the evidence that exposed it, and a proposed change.
Write `none observed` when appropriate. This file is feedback only: applying
it during the evaluation invalidates independence.

The evaluation passes only when source, manifests, all inputs, release/debug
images, transcripts, status files, and both reports remain on the host and the
winning path proves each required feature. Image building or source acquisition
is outside the evaluation and must not be silently authorized by the session.
