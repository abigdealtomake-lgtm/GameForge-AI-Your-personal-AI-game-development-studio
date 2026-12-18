$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot '.github\agents\gameforge.agent.md'
if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
    Write-Host 'Could not find .github\agents\gameforge.agent.md.' -ForegroundColor Red
    Write-Host 'Please extract the complete GameForge ZIP before running the installer.'
    Read-Host 'Press Enter to close'
    exit 1
}

$agentDirectory = Join-Path $env:USERPROFILE '.copilot\agents'
$destination = Join-Path $agentDirectory 'gameforge.agent.md'

try {
    New-Item -ItemType Directory -Path $agentDirectory -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination -Force
    Write-Host ''
    Write-Host 'GameForge custom agent installed successfully.' -ForegroundColor Green
    Write-Host "Installed to: $destination"
    Write-Host ''
    Write-Host 'Next steps:'
    Write-Host '  1. Reload or restart VS Code.'
    Write-Host '  2. Open Copilot Chat and select GameForge in the agent picker.'
    Write-Host '  3. Open your game workspace and describe the game you want to build.'
    Write-Host ''
}
catch {
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
}

Read-Host 'Press Enter to close'
