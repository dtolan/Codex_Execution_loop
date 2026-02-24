@echo off
setlocal EnableExtensions EnableDelayedExpansion

if "%~1"=="/?" goto :usage
if /I "%~1"=="-h" goto :usage
if /I "%~1"=="--help" goto :usage

set "TASK_FILE=%~1"
if "%~1"=="" set "TASK_FILE=task.txt"

set "MAX_ITERATIONS=%~2"
if "%~2"=="" set "MAX_ITERATIONS=15"

where codex >nul 2>&1
if errorlevel 1 (
    echo Codex CLI not found. Install with: npm i -g @openai/codex
    exit /b 2
)

if not exist "!TASK_FILE!" (
    echo Task file not found: !TASK_FILE!
    exit /b 2
)

set /a _MAX_TEST=!MAX_ITERATIONS! >nul 2>&1
if errorlevel 1 (
    echo Max iterations must be a positive integer.
    exit /b 2
)
if !_MAX_TEST! LEQ 0 (
    echo Max iterations must be greater than 0.
    exit /b 2
)
set "MAX_ITERATIONS=!_MAX_TEST!"

set "ITERATION=0"

if not exist "logs" mkdir "logs"

:loop
if !ITERATION! GEQ !MAX_ITERATIONS! goto max_reached
set /a ITERATION+=1
echo === Iteration !ITERATION! of !MAX_ITERATIONS! ===

set "LOGFILE=logs\iteration-!ITERATION!.log"

powershell -NoProfile -Command "$task = (Get-Content -Raw -LiteralPath '!TASK_FILE!').Trim(); if ([string]::IsNullOrWhiteSpace($task)) { Write-Error 'Task file is empty.'; exit 2 }; $prompt = $task + '. Review previous changes and continue. Output ''TASK_COMPLETE'' when finished.'; & codex exec --full-auto --sandbox workspace-write $prompt 2>&1 | Tee-Object -FilePath '!LOGFILE!'"
if errorlevel 2 exit /b 2

findstr /C:"TASK_COMPLETE" "!LOGFILE!" >nul
if not errorlevel 1 (
    echo Task completed at iteration !ITERATION!
    exit /b 0
)

timeout /t 5 /nobreak >nul
goto loop

:max_reached
echo Max iterations reached
exit /b 1

:usage
echo Usage: codex-loop.cmd [task-file] [max-iterations]
echo   task-file: path to task prompt file ^(default: task.txt^)
echo   max-iterations: positive integer ^(default: 15^)
exit /b 0
