# Codex Execution Loop Scripts

Cross-platform loop scripts for repeatedly running `codex exec` until the task is complete or a max iteration count is reached.

## Prerequisites

1. Install Codex CLI:

```bash
npm i -g @openai/codex
```

2. Create a task file (default: `task.txt`) with your task text:

```text
Add TypeScript types to all files in src/utils
```

## Files

- `codex-loop.sh` (Bash)
- `codex-loop.ps1` (PowerShell)
- `codex-loop.cmd` (Windows CMD)

All scripts:

- Read task text from a file
- Accept max iterations from command line
- Write per-iteration logs to `logs/iteration-N.log`
- Stop early if `TASK_COMPLETE` appears in output

## Arguments

Each script accepts:

1. `task-file` (optional): path to the task text file  
   Default: `task.txt`
2. `max-iterations` (optional): positive integer  
   Default: `15`

If the task file is missing/empty, or max iterations is invalid, scripts exit with code `2`.

## Usage

### Bash

```bash
chmod +x ./codex-loop.sh
./codex-loop.sh ./my-task.txt 20
```

Use defaults:

```bash
./codex-loop.sh
```

### PowerShell

```powershell
powershell -ExecutionPolicy Bypass -File .\codex-loop.ps1 .\my-task.txt 20
```

Use defaults:

```powershell
powershell -ExecutionPolicy Bypass -File .\codex-loop.ps1
```

### Windows CMD

```cmd
.\codex-loop.cmd my-task.txt 20
```

Use defaults:

```cmd
.\codex-loop.cmd
```

## Runtime Behavior

On each iteration, scripts run:

```text
codex exec --full-auto --sandbox workspace-write "<task>. Review previous changes and continue. Output 'TASK_COMPLETE' when finished."
```

Exit codes:

- `0`: task completed (`TASK_COMPLETE` detected)
- `1`: max iterations reached
- `2`: invalid input (missing/empty task file, bad iteration value)
