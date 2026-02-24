# Codex Execution Loop Scripts

Cross-platform scripts for running iterative Codex loops until the task is complete or a max iteration cap is reached.

## Why This Works

The loop pattern is most effective when your task prompt is:

- Single-goal and scoped
- Explicit about per-iteration validation
- Clear about what "done" means
- Strict about completion output (`TASK_COMPLETE`)

Prompt style in this repo is based on Ralph loop guidance:

- https://awesomeclaude.ai/ralph-wiggum
- https://www.wiggum.dev/concepts/ralph-loop

## Prerequisites

1. Install Codex CLI:

```bash
npm i -g @openai/codex
```

2. Create a task file, or use one from `examples/`.

## Scripts

- `codex-loop.sh` (Bash)
- `codex-loop.ps1` (PowerShell)
- `codex-loop.cmd` (Windows CMD)

All scripts:

- Read the base task from a file
- Accept `max-iterations` from command line
- Write per-iteration logs to `logs/iteration-N.log`
- Stop early when output contains `TASK_COMPLETE`
- Validate required inputs and that `codex` is installed

## Arguments

Each script accepts:

1. `task-file` (optional): path to the task prompt file  
   Default: `task.txt`
2. `max-iterations` (optional): positive integer  
   Default: `15`

Invalid input exits with code `2`.

## Usage

### Bash

```bash
chmod +x ./codex-loop.sh
./codex-loop.sh ./examples/01-typescript-utils-hardening.txt 20
```

```bash
./codex-loop.sh --help
```

### PowerShell

```powershell
powershell -ExecutionPolicy Bypass -File .\codex-loop.ps1 .\examples\01-typescript-utils-hardening.txt 20
```

```powershell
powershell -ExecutionPolicy Bypass -File .\codex-loop.ps1 -Help
```

### Windows CMD

```cmd
.\codex-loop.cmd .\examples\01-typescript-utils-hardening.txt 20
```

```cmd
.\codex-loop.cmd --help
```

## Prompt Examples

Use any of these directly as `task-file`:

- `examples/task-template.txt`
- `examples/01-typescript-utils-hardening.txt`
- `examples/02-bugfix-with-regression-test.txt`
- `examples/03-safe-refactor-with-checkpoints.txt`
- `examples/04-docs-and-maintenance-sweep.txt`

## Runtime Behavior

Every iteration sends:

```text
<task-file-content>. Review previous changes and continue. Output 'TASK_COMPLETE' when finished.
```

Exit codes:

- `0`: task completed (`TASK_COMPLETE` detected)
- `1`: max iterations reached
- `2`: invalid input (missing/empty task file, bad iteration value, or missing `codex`)
