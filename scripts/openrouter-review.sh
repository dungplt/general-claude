#!/usr/bin/env bash
# Second review by a free OpenRouter model. The files go to an outside service.
# Usage: openrouter-review.sh [--dry-run] doc <ticket-folder>
# doc sends US.md and SDS.md.
set -euo pipefail

plugin=${OPENROUTER_SCRIPT:-$(ls "$HOME"/.claude/plugins/cache/*/openrouter/*/scripts/openrouter.mjs 2>/dev/null | sort -V | tail -1 || true)}
[[ -n $plugin ]] || { echo "openrouter.mjs not found. Set OPENROUTER_SCRIPT." >&2; exit 1; }
models=(nvidia/nemotron-3-ultra-550b-a55b:free nvidia/nemotron-3.5-super-vl:free z-ai/glm-5.3:free)

for m in "${models[@]}"; do
  [[ $m == *:free ]] || { echo "STOP: $m is not a free model." >&2; exit 4; }
done

dry=0
if [[ ${1:-} == --dry-run ]]; then dry=1; shift; fi
mode=${1:-}
ticket=$(realpath "${2:?ticket folder missing}")

[[ $mode == doc ]] || { echo "First argument must be doc." >&2; exit 1; }
files=("$ticket/SDS.md" "$ticket/US.md")
[[ -f ${files[0]} ]] || files=("$ticket/US.md")
ask="Review this user story and design spec before the build. Find requirements
with no design or no test, contradictions, missing error cases, security and concurrency holes."

# Stop before the send if a line looks like it holds a secret. Print the place, not the value.
word='(password|passwd|pwd|secret|token|api[_-]?key)'
always='eyJ[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9_-]{16,}|BEGIN [A-Z ]*PRIVATE KEY|\$2[aby]\$[0-9]{2}\$'
hits=$(for f in "${files[@]}"; do
  grep -HniE "$word[\"'\`]?[[:space:]]*[:=|/][[:space:]]*[\"'\`]?[A-Za-z0-9!@#%^&*_+.-]{6,}|$always" "$f" | cut -d: -f1,2 || true
done)
if [[ -n $hits ]]; then
  printf 'Possible secret. Nothing sent. Check these lines:\n%s\n' "$hits" >&2
  exit 3
fi

if ((dry)); then
  printf '%s\n' "${files[@]}"
  cat "${files[@]}" | wc -c | sed 's/$/ bytes, not sent (dry run)/'
  exit 0
fi

empty=$(mktemp -d)
trap 'rm -rf "$empty"' EXIT

# Send one request with the given files. Try the next model if one fails.
send() {
  local task m t
  task=$(
    printf '%s\nGive at most 10 findings, worst first. For each: file, line, problem, fix.\n' "$ask"
    printf 'If you find nothing, say "No findings". All files are below, with line numbers.\n'
    for f in "$@"; do printf '\n===== %s =====\n' "$f"; grep -n '' "$f"; done
  )
  for m in "${models[@]}"; do
    t=$SECONDS
    for try in 1 2; do
      if node "$plugin" --model "$m" --dir "$empty" <<<"$task" 2>"$empty/err"; then
        echo "Model: $m"
        return 0
      fi
      # Retry once on a network error only. A 429 or 402 is not retried.
      grep -qE 'ETIMEDOUT|ECONNRESET|ENOTFOUND' "$empty/err" || break
      sleep 10
    done
    echo "$m failed after $((SECONDS - t))s: $(grep -m3 -E 'OpenRouter error|code:|Error:' "$empty/err" | head -c 300)" >&2
    # 402 means the call needs credit. Stop: only free models are allowed.
    if grep -q 'OpenRouter error 402' "$empty/err"; then
      echo "STOP: OpenRouter asks for credit. Tell the user now." >&2
      exit 4
    fi
  done
  return 1
}

send "${files[@]}" || { echo "All models failed. No review." >&2; exit 2; }
