#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
PROJECT="$ROOT/assets/examples/world-events-project"
WRAPPER="$ROOT/scripts/tads3-container.sh"
RESULTS="$PROJECT/tests/container-results/parser-coverage"

normalize() { tr '\n' ' ' < "$1" | tr -s '[:space:]' ' '; }
require_marker() {
    local file="$1" marker="$2"
    normalize "$file" | grep -F -- "$marker" >/dev/null || {
        printf 'ERROR[assertion]: missing %s\n' "$marker" >&2
        return 1
    }
}

mkdir -p "$PROJECT/build/release/obj" "$RESULTS"
"$WRAPPER" build --project "$PROJECT" --manifest config/release.t3m --release \
    --results-dir tests/container-results/parser-build
"$WRAPPER" run --project "$PROJECT" --output build/release/world-events.t3 \
    --input tests/input/scenery.txt --results-dir tests/container-results/parser-coverage --release

transcript="$RESULTS/release-transcript.log"
for marker in '[WORLD chandelier]' '[WORLD nested-scenery]' '[WORLD played]' \
    '[WORLD under-chair]' '[WORLD chair-moved]' '[WORLD cabinet]' \
    '[WORLD note-visible]' '[WORLD room-part]'; do
    require_marker "$transcript" "$marker"
done
if grep -Eiq "I don't understand|You see no|You cannot see|Which do you mean" \
        "$transcript"; then
    printf 'ERROR[parser]: exploratory affordance produced a generic parser failure\n' >&2
    exit 1
fi
printf '%s\n' 'parser_coverage=pass' 'natural_nouns=pass' \
    'furniture_affordances=pass' 'container_visibility=pass'
