#!/usr/bin/env bash
# Self-check of openrouter-review.sh. Nothing is sent: dry runs only.
set -euo pipefail
script="$(cd "$(dirname "$0")" && pwd)/openrouter-review.sh"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export OPENROUTER_SCRIPT=/dev/null

echo "A login story." > "$t/US.md"
"$script" --dry-run doc "$t" | grep -q 'not sent'

echo 'password: hunter2secret' > "$t/SDS.md"
code=0; "$script" --dry-run doc "$t" >/dev/null 2>&1 || code=$?
[[ $code == 3 ]]

echo "A design." > "$t/SDS.md"
code=0; "$script" --dry-run code "$t" >/dev/null 2>&1 || code=$?
[[ $code == 1 ]]
echo OK
