[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$EnginePath = Join-Path $ProjectRoot "vendor\Byparr"
$ManagerPath = Join-Path $ProjectRoot "manager"

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    throw "uv is required. Install it from https://docs.astral.sh/uv/getting-started/installation/ and reopen PowerShell."
}

if (-not (Test-Path (Join-Path $EnginePath "main.py"))) {
    Write-Host "Preparing the pinned Byparr engine source..."
    & (Join-Path $PSScriptRoot "Get-Upstream.ps1")
    if ($LASTEXITCODE -ne 0) { throw "Could not prepare the Byparr source." }
}

Write-Host "Installing the pinned Byparr engine dependencies (Python 3.14.x)..."
uv sync --project $EnginePath --no-dev
if ($LASTEXITCODE -ne 0) { throw "Byparr engine dependency installation failed." }

Write-Host "Installing Byparr Manager dependencies..."
uv sync --project $ManagerPath
if ($LASTEXITCODE -ne 0) { throw "Manager dependency installation failed." }

Write-Host ""
Write-Host "Source and dependencies are prepared. Starting Byparr Manager..."
Write-Host "Use Dashboard > Start engine to launch Byparr on 127.0.0.1:8191."
uv run --project $ManagerPath python (Join-Path $ManagerPath "main.py")
if ($LASTEXITCODE -ne 0) { throw "Byparr Manager exited with an error." }
