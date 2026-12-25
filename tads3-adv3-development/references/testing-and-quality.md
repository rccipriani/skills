# Testing and quality

## Layered validation

1. Compile the changed target.
2. Run a focused command transcript for the changed behavior.
3. Inspect actual output and state transitions.
4. Add stable regression assertions.
5. Run all project targets and transcript suites.
6. Build and test release mode; debug-only definitions can hide release failures.

Compilation alone does not prove parser resolution, implicit actions, inherited reports, containment, scope, or event timing.

## Three complementary playtest layers

- **Solution testing** demonstrates that a fair release path can complete the
  game and reach the intended ending.
- **Exploratory testing** starts from player-visible state and tries reasonable
  commands without relying on the author's walkthrough: examine prominent
  objects, use ordinary synonyms, explore furniture/containers/doors/machinery
  and NPCs, try alternate action orders, and inspect generic refusals.
- **State regression** repeats examination and actions before and after state
  changes, confirms failed actions do not mutate state, checks scope and
  available actions, and tests recovery from plausible mistakes.

Keep the original exploratory transcript immutable. Derived regression inputs
may normalize wrapping or add semantic markers, but must live separately.

## FrobTADS transcript pattern

For FrobTADS 2.0, a useful non-interactive invocation is:

```sh
frob -i plain -p build/game.t3 < tests/feature.txt > "$output"
```

Confirm options against `frob --help` on other versions. Capture output in `mktemp`, install a cleanup trap, and include any required quit confirmation so the process cannot wait for a person.

Plain output can wrap at a fixed width. Assert several stable semantic
fragments rather than one complete prose line. Use command-specific output
blocks rather than searching the whole transcript. Use ordered semantic
markers, exact occurrence counts where appropriate, positive and negative
assertions, and assertions that an unsuccessful command did not change state.
Normalize whitespace only to tolerate interpreter line wrapping; do not
normalize away command boundaries. A phrase elsewhere in the transcript must
not satisfy a feature belonging to another command or state.

## Test design

Use deterministic setup and explicit noun phrases when ambiguity is not under test. Cover:

- startup and basic room health separately from feature behavior;
- examine, take/drop, containment, state changes, preconditions, and invalid actions;
- obvious synonyms and natural commands suggested by descriptions;
- ambiguity and disambiguation deliberately;
- NPC dialogue, repetition, state dependence, presence, and event timing;
- puzzle prerequisites in multiple orders;
- recovery from plausible mistakes, alternate solutions, and endings;
- dead-end detection and reachability;
- scoring exactly once;
- debug-only command presence in debug and absence in release.
- both common player phrasings when several grammar words should dispatch the
  same standard action;
- locked travel from the starting side, synchronized paired-door state after
  a puzzle change, and traversal in both directions;
- ordinary-command reachability for every puzzle-critical object.

Preserve original player transcripts as evidence. Add derived regression transcripts separately so normalization or appended commands do not rewrite what the player actually did.

## Debug commands

Debug commands should inspect or establish test state narrowly, live under `#ifdef __DEBUG`, use `actionTime = 0` when non-fictional, and never be required for a release solution. Test their release exclusion.

## Fairness and parser review

For every noun or action emphasized by prose, ask:

- Can the parser resolve it?
- Are likely synonyms present?
- Does the described affordance have a sensible action or refusal?
- Does output reveal the actual state?
- Can the player diagnose a failed precondition without being handed a complete solution?

Blind-play evidence outranks author familiarity: a technically valid puzzle can still be unfair if vocabulary, feedback, or state visibility is poor.

## Interactive container testing

Automated transcript execution and interactive play are separate interfaces.
Use `scripts/tads3-container.sh interactive` for a PTY and ordinary stdin/stdout;
use `--save-dir` for a narrow writable save mount and `--transcript` for a host
PTY recording. The compiled project remains read-only. Test clean termination,
save to `/saves/name.t3`, then start a later disposable container with the same
save directory and restore that file. Do not call PTY behavior verified from a
mock alone; retain a real smoke transcript when the runtime permits it.
