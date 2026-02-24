param(
    [Parameter(Position = 0)]
    [string]$TaskFile = "task.txt",

    [Parameter(Position = 1)]
    [int]$MaxIterations = 15
)

if (-not (Test-Path -LiteralPath $TaskFile -PathType Leaf)) {
    Write-Error "Task file not found: $TaskFile"
    exit 2
}

$Task = (Get-Content -LiteralPath $TaskFile -Raw).Trim()
if ([string]::IsNullOrWhiteSpace($Task)) {
    Write-Error "Task file is empty: $TaskFile"
    exit 2
}

if ($MaxIterations -le 0) {
    Write-Error "MaxIterations must be greater than 0."
    exit 2
}

$Iteration = 0

New-Item -ItemType Directory -Path "logs" -Force | Out-Null

while ($Iteration -lt $MaxIterations) {
    $Iteration++
    Write-Host "=== Iteration $Iteration of $MaxIterations ==="

    $Prompt = "$Task. Review previous changes and continue. Output 'TASK_COMPLETE' when finished."
    $LogFile = Join-Path "logs" ("iteration-{0}.log" -f $Iteration)

    codex exec --full-auto --sandbox workspace-write $Prompt 2>&1 | Tee-Object -FilePath $LogFile

    if (Select-String -Path $LogFile -Pattern "TASK_COMPLETE" -Quiet) {
        Write-Host "Task completed at iteration $Iteration"
        exit 0
    }

    Start-Sleep -Seconds 5
}

Write-Host "Max iterations reached"
exit 1
