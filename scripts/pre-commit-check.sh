#!/bin/sh
# PreToolUse hook for `git commit`. Exit 2 blocks the commit and returns stderr to Claude.
input=$(cat)

# Attribution rules from foundation.md. Matched against the raw hook JSON, which contains the commit command.
if printf '%s' "$input" | grep -qiE 'Co-authored-by:|Generated with|claude\.ai/code/session_'; then
  echo "Blocked: commit message contains attribution (Co-authored-by, 'Generated with', or a session URL). Remove it and retry." >&2
  exit 2
fi

# Verification: plugin option first, then a package.json "verify" script, else pass through.
cmd="$CLAUDE_PLUGIN_OPTION_VERIFY_COMMAND"
if [ -z "$cmd" ] && [ -f package.json ] && grep -qE '"verify"[[:space:]]*:' package.json; then
  cmd="npm run --silent verify"
fi
[ -z "$cmd" ] && exit 0

if ! output=$(sh -c "$cmd" 2>&1); then
  echo "Blocked: verification failed ($cmd). Fix the failures before committing." >&2
  printf '%s\n' "$output" | tail -n 60 >&2
  exit 2
fi
exit 0
