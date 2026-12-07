<#
.SYNOPSIS
Runs the room tests of tests\e2e against the real Python server (spec 14, D13).

.DESCRIPTION
Starts `uv run uvicorn hack_star_server.app:app` from the server folder on port 18180 (not the
game's 8180, so a server in use is not disturbed), waits for /api/health, runs the Godot tests of
tests\e2e (files e2e_*.gd, with HACK_STAR_E2E_URL set to the server's room socket) and always
stops the server again, with everything it started, by process id. Needs uv and the server's
packages (cd server; uv sync). Exit code 1 if uv is missing, the server does not start, Godot
fails, a test fails or no test ran. tools\test.ps1, tools\lint.ps1 and tools\export_web.ps1 do not
call it: the default tests never need a server.

.PARAMETER Port
The port of the test server (default 18180).
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [int]$Port = 18180
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'godot.ps1')

function Stop-ProcessTree {
    param([int]$ProcessId)
    $children = @(Get-CimInstance Win32_Process -Filter "ParentProcessId = $ProcessId" -ErrorAction SilentlyContinue)
    foreach ($child in $children) {
        Stop-ProcessTree -ProcessId $child.ProcessId
    }
    Stop-Process -Id $ProcessId -Force -ErrorAction SilentlyContinue
}

$projectRoot = Split-Path -Parent $PSScriptRoot
$serverFolder = Join-Path (Split-Path -Parent $projectRoot) 'server'

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host 'uv not found: the room tests need it to start the Python server. Run tools\check_tools.ps1 for the install command.'
    exit 1
}
$godot = Find-Godot
if (-not $godot) {
    Write-Host 'Godot not found. Run tools\check_tools.ps1 for the install command (or set $env:GODOT).'
    exit 1
}
Write-GodotVersionWarning $godot

$buildFolder = Join-Path $projectRoot 'build'
New-Item -ItemType Directory -Force -Path $buildFolder | Out-Null
$serverLog = Join-Path $buildFolder 'e2e_server.log'
$serverErrorLog = Join-Path $buildFolder 'e2e_server_error.log'
$previousUrl = $env:HACK_STAR_E2E_URL
$server = $null
$exitCode = 1
try {
    $server = Start-Process -FilePath 'uv' `
        -ArgumentList @('run', 'uvicorn', 'hack_star_server.app:app', '--host', '127.0.0.1', '--port', "$Port") `
        -WorkingDirectory $serverFolder -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput $serverLog -RedirectStandardError $serverErrorLog

    $healthUrl = "http://127.0.0.1:$Port/api/health"
    $ready = $false
    $deadline = (Get-Date).AddSeconds(30)
    while ((Get-Date) -lt $deadline -and -not $server.HasExited) {
        try {
            $answer = Invoke-WebRequest -Uri $healthUrl -UseBasicParsing -TimeoutSec 2
            if ($answer.StatusCode -eq 200) { $ready = $true; break }
        }
        catch {
            Start-Sleep -Milliseconds 500
        }
    }
    if (-not $ready) {
        Write-Host "The server did not answer at $healthUrl within 30 s. Its log: $serverErrorLog"
        exit 1
    }
    Write-Host "Server ready on port $Port (process $($server.Id))."

    $env:HACK_STAR_E2E_URL = "ws://127.0.0.1:$Port/api/rooms"
    Push-Location -LiteralPath $projectRoot
    try {
        & $godot --headless --path . --import
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Godot import failed (exit code $LASTEXITCODE)."
            exit 1
        }

        # Windows PowerShell 5.1 turns Godot's stderr lines into terminating errors under 'Stop'.
        $ErrorActionPreference = 'Continue'
        $output = & $godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests/e2e -gprefix=e2e_ -gpre_run_script=res://tests/pre_run_hook.gd -gexit 2>&1 |
            ForEach-Object { $_.ToString() }
        $godotExit = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        $output | ForEach-Object { Write-Host $_ }

        if ($godotExit -ne 0) {
            Write-Host "Room tests failed (Godot exit code $godotExit)."
            exit 1
        }
        $summary = $output | Select-String -Pattern '^\s*Tests\s+(\d+)\s*$' | Select-Object -Last 1
        $count = if ($summary) { [int]$summary.Matches[0].Groups[1].Value } else { 0 }
        if ($count -lt 1) {
            Write-Host 'No test ran.'
            exit 1
        }
        Write-Host "Room tests passed: $count."
        $exitCode = 0
    }
    finally {
        Pop-Location
    }
}
finally {
    $env:HACK_STAR_E2E_URL = $previousUrl
    if ($server) {
        Stop-ProcessTree -ProcessId $server.Id
        Write-Host 'Server stopped.'
    }
}
exit $exitCode
