#!/usr/bin/env bash
# codex-loop.sh - Ralph Wiggum loop for OpenAI Codex CLI
# Requires: npm i -g @openai/codex

set -u

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: ./codex-loop.sh [task-file] [max-iterations]

Arguments:
  task-file        Path to task prompt file (default: task.txt)
  max-iterations   Positive integer iteration cap (default: 15)
EOF
  exit 0
fi

TASK_FILE="${1:-task.txt}"
MAX_ITERATIONS="${2:-15}"
ITERATION=0

if ! command -v codex >/dev/null 2>&1; then
  echo "Codex CLI not found. Install with: npm i -g @openai/codex"
  exit 2
fi

if [[ ! -f "$TASK_FILE" ]]; then
  echo "Task file not found: $TASK_FILE"
  exit 2
fi

TASK="$(<"$TASK_FILE")"
if [[ -z "${TASK//[[:space:]]/}" ]]; then
  echo "Task file is empty: $TASK_FILE"
  exit 2
fi

if ! [[ "$MAX_ITERATIONS" =~ ^[1-9][0-9]*$ ]]; then
  echo "Max iterations must be a positive integer."
  exit 2
fi

mkdir -p logs

while [[ "$ITERATION" -lt "$MAX_ITERATIONS" ]]; do
  ITERATION=$((ITERATION + 1))
  echo "=== Iteration $ITERATION of $MAX_ITERATIONS ==="

  PROMPT="$TASK. Review previous changes and continue. Output 'TASK_COMPLETE' when finished."
  LOG_FILE="logs/iteration-$ITERATION.log"

  codex exec --full-auto --sandbox workspace-write \
    "$PROMPT" \
    2>&1 | tee "$LOG_FILE"

  if grep -q "TASK_COMPLETE" "$LOG_FILE"; then
    echo "Task completed at iteration $ITERATION"
    exit 0
  fi

  sleep 5
done

echo "Max iterations reached"
exit 1
