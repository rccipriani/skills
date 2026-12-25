#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
PROJECT="$ROOT/assets/examples/world-events-project"
WRAPPER="$ROOT/scripts/tads3-container.sh"
RESULTS="$PROJECT/tests/container-results/state-descriptions"

normalize() { tr '\n' ' ' < "$1" | tr -s '[:space:]' ' '; }
block() {
    local file="$1" ordinal="$2"
    awk -v wanted="$ordinal" '
        /^>/ { ++n; if (n == wanted) { sub(/^>/, ""); print; next } }
        n == wanted { print }
    ' "$file"
}
require_in() {
    local file="$1" wanted="$2"
    normalize "$file" | grep -F -- "$wanted" >/dev/null || {
        printf 'ERROR[assertion]: missing %s in %s\n' "$wanted" "$file" >&2
        return 1
    }
}
reject_in() {
    local file="$1" forbidden="$2"
    if normalize "$file" | grep -F -- "$forbidden" >/dev/null; then
        printf 'ERROR[assertion]: forbidden %s in %s\n' "$forbidden" "$file" >&2
        return 1
    fi
}

mkdir -p "$PROJECT/build/release/obj" "$RESULTS"
"$WRAPPER" build --project "$PROJECT" --manifest config/release.t3m --release \
    --results-dir tests/container-results/state-build
"$WRAPPER" run --project "$PROJECT" --output build/release/world-events.t3 \
    --input tests/input/state-descriptions.txt --results-dir tests/container-results/state-descriptions --release

transcript="$RESULTS/release-transcript.log"
closed_before="$(mktemp)"
note_before="$(mktemp)"
open_block="$(mktemp)"
note_open="$(mktemp)"
closed_after="$(mktemp)"
trap 'rm -f "$closed_before" "$note_before" "$open_block" "$note_open" "$closed_after"' EXIT
block "$transcript" 1 >"$closed_before"
block "$transcript" 2 >"$note_before"
block "$transcript" 4 >"$open_block"
block "$transcript" 5 >"$note_open"
block "$transcript" 7 >"$closed_after"
require_in "$closed_before" "It's closed."
reject_in "$closed_before" "It's closed. It's closed."
reject_in "$note_before" "[WORLD note-visible]"
require_in "$open_block" "It's open"
require_in "$note_open" "[WORLD note-visible]"
require_in "$closed_after" "It's closed."
reject_in "$closed_after" "It's closed. It's closed."
printf '%s\n' 'description_state=pass' 'closed_contents_hidden=pass' \
    'open_contents_visible=pass' 'native_state_report_no_duplicate=pass'
