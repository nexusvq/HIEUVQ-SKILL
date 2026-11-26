<#
.SYNOPSIS
    One-command setup for HIEUVQ-SKILL on this PC or any new machine after git clone.
#>
[CmdletBinding()]
param(
    [switch]$WhatIf
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Write-Host "=== HIEUVQ-SKILL Quick Setup ($RepoRoot) ===" -ForegroundColor Cyan

# 1. Install Git pre-commit hook (runs scripts/validate.ps1)
$gitHooksDir = Join-Path $RepoRoot '.git\hooks'
if (Test-Path $gitHooksDir) {
    $hookPath = Join-Path $gitHooksDir 'pre-commit'
    $hookContent = @'
#!/bin/sh
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(git rev-parse --show-toplevel)/scripts/validate.ps1"
exit $?
'@
    if ($WhatIf) {
        Write-Host "  [WhatIf] Install Git pre-commit hook at $hookPath" -ForegroundColor Yellow
    } else {
        [System.IO.File]::WriteAllText($hookPath, ($hookContent -replace "`r`n", "`n"), [System.Text.UTF8Encoding]::new($false))
        Write-Host "  [OK] Installed Git pre-commit hook -> scripts/validate.ps1" -ForegroundColor Green
    }
} else {
    Write-Host "  [INFO] .git/hooks chua ton tai (se cai hook sau khi git init)." -ForegroundColor Gray
}

# 2. Link Antigravity + Codex + Claude Code
$global:LASTEXITCODE = 0
& (Join-Path $PSScriptRoot 'sync.ps1') -Mode link -WhatIf:$WhatIf
if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 3. Verify health
if (-not $WhatIf) {
    Write-Host ""
    $global:LASTEXITCODE = 0
    & (Join-Path $PSScriptRoot 'sync.ps1') -Mode doctor
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "`n=== HOAN TAT SETUP HIEUVQ-SKILL ===" -ForegroundColor Green
Write-Host "  - Antigravity: ~/.gemini/GEMINI.md + ~/.gemini/config/rules + ~/.gemini/config/skills.json"
Write-Host "  - Codex:       ~/.codex/AGENTS.md + ~/.codex/rules/default.rules + ~/.codex/skills/<custom>"
Write-Host "  - Claude Code: ~/.claude/CLAUDE.md + ~/.claude/rules + ~/.claude/skills/<custom>"
