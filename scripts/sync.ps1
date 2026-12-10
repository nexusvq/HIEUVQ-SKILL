<#
.SYNOPSIS
    Single-source sync tool for HIEUVQ-SKILL across Antigravity, Codex, and Claude Code.
.PARAMETER Mode
    status | link | pull | push | doctor
.PARAMETER Message
    Optional commit message when using -Mode push.
.PARAMETER WhatIf
    Preview link changes without modifying the filesystem.
#>
[CmdletBinding()]
param(
    [ValidateSet('status', 'link', 'pull', 'push', 'doctor')]
    [string]$Mode = 'status',
    [string]$Message = '',
    [switch]$WhatIf,
    [switch]$SkipRevitAddins
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$RepoRoot  = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$HomeDir   = $env:USERPROFILE
$SkillsDir = Join-Path $RepoRoot 'skills'
$GlobalRuleSrc = Join-Path $RepoRoot 'rules\global.md'
$SharedRulesDir = Join-Path $RepoRoot 'rules\shared'
$CodexDefaultRulesSrc = Join-Path $RepoRoot 'rules\tools\codex\default.rules'

# Helper C# P/Invoke to compare NTFS FileIndex (checks true HardLink without Admin)
if (-not ('HieuvqFileIdHelper' -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.IO;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

public static class HieuvqFileIdHelper {
    [StructLayout(LayoutKind.Sequential)]
    private struct BY_HANDLE_FILE_INFORMATION {
        public uint FileAttributes;
        public System.Runtime.InteropServices.ComTypes.FILETIME CreationTime;
        public System.Runtime.InteropServices.ComTypes.FILETIME LastAccessTime;
        public System.Runtime.InteropServices.ComTypes.FILETIME LastWriteTime;
        public uint VolumeSerialNumber;
        public uint FileSizeHigh;
        public uint FileSizeLow;
        public uint NumberOfLinks;
        public uint FileIndexHigh;
        public uint FileIndexLow;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetFileInformationByHandle(SafeFileHandle hFile, out BY_HANDLE_FILE_INFORMATION lpFileInformation);

    public static bool AreSameFile(string pathA, string pathB) {
        if (!File.Exists(pathA) || !File.Exists(pathB)) return false;
        using (var fsA = File.Open(pathA, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
        using (var fsB = File.Open(pathB, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) {
            BY_HANDLE_FILE_INFORMATION infoA, infoB;
            if (!GetFileInformationByHandle(fsA.SafeFileHandle, out infoA)) return false;
            if (!GetFileInformationByHandle(fsB.SafeFileHandle, out infoB)) return false;
            return infoA.VolumeSerialNumber == infoB.VolumeSerialNumber
                && infoA.FileIndexHigh == infoB.FileIndexHigh
                && infoA.FileIndexLow == infoB.FileIndexLow;
        }
    }
}
"@
}

function Normalize-Path([string]$p) {
    if (-not $p) { return '' }
    $clean = $p -replace '^\\\\\?\\', ''
    return $clean.TrimEnd('\', '/').ToLowerInvariant()
}

function Get-JunctionTarget([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        $t = $item.Target
        if ($t -is [array]) { $t = $t[0] }
        return $t
    }
    return $null
}

function Ensure-ParentDir([string]$Path) {
    $parent = Split-Path -Parent $Path
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        if ($WhatIf) {
            Write-Host "  [WhatIf] Create dir: $parent" -ForegroundColor Yellow
        } else {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
    }
}

function Ensure-FileLink([string]$Source, [string]$Dest, [string]$Label) {
    Ensure-ParentDir $Dest
    $sameVolume = ([System.IO.Path]::GetPathRoot($Source).ToLowerInvariant() -eq [System.IO.Path]::GetPathRoot($Dest).ToLowerInvariant())

    if (Test-Path -LiteralPath $Dest) {
        if ($sameVolume -and [HieuvqFileIdHelper]::AreSameFile($Source, $Dest)) {
            Write-Host "  [OK] $Label -> HardLink synced ($Dest)" -ForegroundColor Green
            return
        }
        $srcHash  = (Get-FileHash -LiteralPath $Source -Algorithm SHA256).Hash
        $destItem = Get-Item -LiteralPath $Dest -Force
        if (-not $sameVolume) {
            $dstHash = (Get-FileHash -LiteralPath $Dest -Algorithm SHA256).Hash
            if ($srcHash -eq $dstHash) {
                Write-Host "  [OK] $Label -> Copy synced (SHA256 match) ($Dest)" -ForegroundColor Green
                return
            }
        }
        $needsBackup = ($destItem.Length -gt 0) -and ((Get-FileHash -LiteralPath $Dest -Algorithm SHA256).Hash -ne $srcHash)
        if ($WhatIf) {
            Write-Host "  [WhatIf] Replace $Dest with link to $Source (backup=$needsBackup)" -ForegroundColor Yellow
            return
        }
        if ($needsBackup) {
            $bak = "$Dest.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Copy-Item -LiteralPath $Dest -Destination $bak -Force
            Write-Host "  [BACKUP] Saved existing file to $bak" -ForegroundColor DarkYellow
        }
        Remove-Item -LiteralPath $Dest -Force
    } elseif ($WhatIf) {
        Write-Host "  [WhatIf] Create HardLink $Dest -> $Source" -ForegroundColor Yellow
        return
    }

    if ($sameVolume) {
        New-Item -ItemType HardLink -Path $Dest -Target $Source | Out-Null
        Write-Host "  [LINKED] $Label -> HardLink ($Dest)" -ForegroundColor Cyan
    } else {
        Copy-Item -LiteralPath $Source -Destination $Dest -Force
        Write-Host "  [COPIED] $Label -> Cross-volume sync ($Dest)" -ForegroundColor Cyan
    }
}

function Ensure-DirJunction([string]$TargetDir, [string]$LinkPath, [string]$Label) {
    Ensure-ParentDir $LinkPath
    $normTarget = Normalize-Path $TargetDir

    if (Test-Path -LiteralPath $LinkPath) {
        $existingTarget = Get-JunctionTarget $LinkPath
        if ($existingTarget) {
            if ((Normalize-Path $existingTarget) -eq $normTarget) {
                Write-Host "  [OK] $Label -> Junction synced ($LinkPath)" -ForegroundColor Green
                return
            }
            if ($WhatIf) {
                Write-Host "  [WhatIf] Update Junction $LinkPath -> $TargetDir" -ForegroundColor Yellow
                return
            }
            [System.IO.Directory]::Delete($LinkPath, $false)
        } else {
            $children = Get-ChildItem -LiteralPath $LinkPath -Force -ErrorAction SilentlyContinue
            if ($WhatIf) {
                Write-Host "  [WhatIf] Backup existing dir ($($children.Count) items) and create Junction $LinkPath -> $TargetDir" -ForegroundColor Yellow
                return
            }
            if ($children.Count -gt 0) {
                $bak = "$LinkPath.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
                Move-Item -LiteralPath $LinkPath -Destination $bak
                Write-Host "  [BACKUP] Moved existing directory to $bak" -ForegroundColor DarkYellow
            } else {
                [System.IO.Directory]::Delete($LinkPath, $false)
            }
        }
    } elseif ($WhatIf) {
        Write-Host "  [WhatIf] Create Junction $LinkPath -> $TargetDir" -ForegroundColor Yellow
        return
    }

    New-Item -ItemType Junction -Path $LinkPath -Target $TargetDir | Out-Null
    Write-Host "  [LINKED] $Label -> Junction ($LinkPath)" -ForegroundColor Cyan
}

function Sync-PerSkillJunctions([string]$DestSkillsRoot, [string]$ToolName) {
    Ensure-ParentDir (Join-Path $DestSkillsRoot 'placeholder')
    if (-not (Test-Path -LiteralPath $DestSkillsRoot)) {
        if ($WhatIf) {
            Write-Host "  [WhatIf] Create dir: $DestSkillsRoot" -ForegroundColor Yellow
        } else {
            New-Item -ItemType Directory -Path $DestSkillsRoot -Force | Out-Null
        }
    }

    $repoSkills = Get-ChildItem -Path $SkillsDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }
    $activeNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    foreach ($sk in $repoSkills) {
        [void]$activeNames.Add($sk.Name)
        $destSkill = Join-Path $DestSkillsRoot $sk.Name
        Ensure-DirJunction -TargetDir $sk.FullName -LinkPath $destSkill -Label "$ToolName skill '$($sk.Name)'"
    }

    # Clean up stale junctions that specifically point inside our repo's skills/ dir
    if (Test-Path -LiteralPath $DestSkillsRoot) {
        $normSkillsPrefix = (Normalize-Path $SkillsDir) + '\'
        Get-ChildItem -LiteralPath $DestSkillsRoot -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
            $t = Get-JunctionTarget $_.FullName
            if ($t -and (Normalize-Path $t).StartsWith($normSkillsPrefix) -and -not $activeNames.Contains($_.Name)) {
                if ($WhatIf) {
                    Write-Host "  [WhatIf] Remove stale $ToolName skill junction: $($_.FullName)" -ForegroundColor Yellow
                } else {
                    [System.IO.Directory]::Delete($_.FullName, $false)
                    Write-Host "  [CLEANED] Removed stale $ToolName skill junction: $($_.Name)" -ForegroundColor DarkYellow
                }
            }
        }
    }
}

function Ensure-AntigravitySkillsJson {
    $skillsJsonPath = Join-Path $HomeDir '.gemini\config\skills.json'
    Ensure-ParentDir $skillsJsonPath

    # Antigravity requires an absolute filesystem path in skills.json (not '~/...').
    $declaredPath = (Resolve-Path -LiteralPath $SkillsDir).Path
    $normDeclared = Normalize-Path $declaredPath

    $obj = $null
    if (Test-Path -LiteralPath $skillsJsonPath) {
        $raw = [System.IO.File]::ReadAllText($skillsJsonPath, [System.Text.Encoding]::UTF8)
        if ($raw.Trim()) {
            $obj = $raw | ConvertFrom-Json
        }
    }
    if (-not $obj) {
        $obj = [PSCustomObject]@{ entries = @() }
    }
    if (-not ($obj.PSObject.Properties.Name -contains 'entries')) {
        $obj | Add-Member -NotePropertyName 'entries' -NotePropertyValue @()
    }

    $entriesList = [System.Collections.Generic.List[object]]::new()
    $already = $false
    $removedLegacy = $false
    foreach ($e in @($obj.entries)) {
        if ($null -eq $e) { continue }
        $p = if ($e.path) { [string]$e.path } else { '' }
        # Drop legacy tilde entry ('~/.hieuvq-skill/skills') so it never breaks Antigravity discovery
        if ($p -match '^[~][/\\]\.hieuvq-skill[/\\]skills[/\\]?$') {
            $removedLegacy = $true
            continue
        }
        $pNorm = if ($p) { (Normalize-Path ($p -replace '/', '\')) } else { '' }
        if ($pNorm -eq $normDeclared) {
            if (-not $already) {
                $entriesList.Add([PSCustomObject]@{ path = $declaredPath })
                $already = $true
            }
            if ($p -cne $declaredPath) { $removedLegacy = $true }
        } else {
            $entriesList.Add($e)
        }
    }

    if ($already -and -not $removedLegacy) {
        Write-Host "  [OK] Antigravity skills.json -> registered ($declaredPath)" -ForegroundColor Green
        return
    }

    if (-not $already) {
        $entriesList.Add([PSCustomObject]@{ path = $declaredPath })
    }
    $obj.entries = @($entriesList)

    if ($WhatIf) {
        Write-Host "  [WhatIf] Update $skillsJsonPath with absolute path '$declaredPath'" -ForegroundColor Yellow
        return
    }

    $json = $obj | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($skillsJsonPath, $json + "`n", [System.Text.UTF8Encoding]::new($false))
    Write-Host "  [UPDATED] Antigravity skills.json -> registered absolute path ($declaredPath)" -ForegroundColor Cyan
}

function Get-DvSyncState {
    $installScript = Join-Path $SkillsDir 'dv\scripts\install-dv.ps1'
    $assetDir      = Join-Path $SkillsDir 'dv\assets'
    if (-not (Test-Path -LiteralPath $installScript) -or -not (Test-Path -LiteralPath $assetDir)) {
        return [PSCustomObject]@{ Status = 'NoPackage'; Message = 'Khong co goi skills/dv'; Script = $null; Dll = $null }
    }
    $revitExe = Join-Path $env:ProgramW6432 'Autodesk\Revit 2025\Revit.exe'
    if (-not (Test-Path -LiteralPath $revitExe)) {
        return [PSCustomObject]@{ Status = 'NoRevit'; Message = 'May chua cai Autodesk Revit 2025'; Script = $installScript; Dll = $null }
    }

    $addinDir    = Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2025'
    $manifest    = Join-Path $addinDir 'HIEUVQ.RebarDetails.addin'
    $addinId     = 'ADA632C9-4AFE-4219-B900-8C2EEF2AA4FA'
    $dll         = Join-Path $env:LOCALAPPDATA 'RebarShape\2025\HIEUVQ.RebarDetails.dll'
    $needsUpdate = $false

    if (Test-Path -LiteralPath $manifest) {
        try {
            $reg = ([xml](Get-Content -Raw -LiteralPath $manifest)).RevitAddIns.AddIn
            if ($reg.AddInId -ne $addinId -or $reg.FullClassName -ne 'HIEUVQ.RebarDetails.App') {
                return [PSCustomObject]@{ Status = 'ManifestConflict'; Message = 'Manifest HIEUVQ.RebarDetails.addin thuoc cong cu khac'; Script = $installScript; Dll = $null }
            }
            $dll = [string]$reg.Assembly
            $isFull = ($dll -match '^[A-Za-z]:[\\/]' -or $dll -match '^\\\\[^\\]+\\[^\\]+')
            if (-not $isFull -or [IO.Path]::GetFileName($dll) -ne 'HIEUVQ.RebarDetails.dll') {
                return [PSCustomObject]@{ Status = 'ManifestConflict'; Message = "Duong dan DLL trong manifest khong hop le: $dll"; Script = $installScript; Dll = $dll }
            }
        } catch {
            return [PSCustomObject]@{ Status = 'ManifestConflict'; Message = "Khong doc duoc manifest: $($_.Exception.Message)"; Script = $installScript; Dll = $null }
        }
    } else {
        $needsUpdate = $true
    }

    $binDir      = Split-Path -Parent $dll
    $familyDir   = Join-Path $env:LOCALAPPDATA 'NexusTool\RebarDetails\Templates'
    $templateDir = Join-Path $env:LOCALAPPDATA 'NexusTool\RebarDetails\QuantityTemplates'
    $pairs = @(
        @{ Source = 'dv.json';                                Target = Join-Path $templateDir 'dv.json' }
        @{ Source = 'DV-Shared-Parameters.txt';               Target = Join-Path $templateDir 'DV-Shared-Parameters.txt' }
        @{ Source = 'families\RebarDetail.rfa';               Target = Join-Path $familyDir 'RebarDetail.rfa' }
        @{ Source = 'families\RebarDetailTag.rfa';            Target = Join-Path $familyDir 'RebarDetailTag.rfa' }
        @{ Source = 'tool\HIEUVQ.RebarDetails.dll';           Target = $dll }
        @{ Source = 'tool\HIEUVQ.RebarDetails.deps.json';     Target = Join-Path $binDir 'HIEUVQ.RebarDetails.deps.json' }
        @{ Source = 'tool\Resources\CanvasIcons.LICENSE.txt'; Target = Join-Path $binDir 'Resources\CanvasIcons.LICENSE.txt' }
    )

    $changed = [System.Collections.Generic.List[string]]::new()
    foreach ($p in $pairs) {
        $src = Join-Path $assetDir $p.Source
        if (-not (Test-Path -LiteralPath $src)) { continue }
        if (-not (Test-Path -LiteralPath $p.Target)) {
            $needsUpdate = $true
            $changed.Add($p.Source)
        } else {
            $hSrc = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
            $hDst = (Get-FileHash -LiteralPath $p.Target -Algorithm SHA256).Hash
            if ($hSrc -ne $hDst) {
                $needsUpdate = $true
                $changed.Add($p.Source)
            }
        }
    }

    $ver = ''
    if (Test-Path -LiteralPath $dll) {
        $ver = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($dll).FileVersion
    }

    if (-not $needsUpdate) {
        return [PSCustomObject]@{ Status = 'UpToDate'; Message = "v$ver (7/7 SHA-256 khop)"; Script = $installScript; Dll = $dll; Changed = @() }
    }
    return [PSCustomObject]@{ Status = 'NeedsUpdate'; Message = "Co $($changed.Count) file thay doi/thieu: $($changed -join ', ')"; Script = $installScript; Dll = $dll; Changed = @($changed) }
}

function Sync-DvRevitAddin {
    Write-Host "`n[Revit Add-in: DV Rebar shape]" -ForegroundColor White
    $state = Get-DvSyncState
    switch ($state.Status) {
        'NoPackage' { return }
        'NoRevit' {
            Write-Host "  [SKIP] $($state.Message)" -ForegroundColor Gray
            return
        }
        'ManifestConflict' {
            Write-Host "  [WARN] $($state.Message) -> bo qua tu cap nhat." -ForegroundColor Yellow
            return
        }
        'UpToDate' {
            Write-Host "  [OK]   DV Rebar shape -> da o ban moi nhat $($state.Message)" -ForegroundColor Green
            return
        }
        'NeedsUpdate' {
            Write-Host "  [INFO] $($state.Message)" -ForegroundColor Cyan
            if (-not $WhatIf -and (Get-Process -Name Revit -ErrorAction SilentlyContinue)) {
                Write-Host "  [WARN] Revit 2025 dang mo -> KHONG ghi de DLL. Hay dong Revit roi chay lai pull hoac install-dv.ps1." -ForegroundColor Yellow
                return
            }
            try {
                if ($WhatIf) {
                    & $state.Script -WhatIf
                } else {
                    & $state.Script
                    $newVer = if ($state.Dll -and (Test-Path -LiteralPath $state.Dll)) { [System.Diagnostics.FileVersionInfo]::GetVersionInfo($state.Dll).FileVersion } else { '' }
                    Write-Host "  [UPDATED] DV Rebar shape -> da tu dong cap nhat ban moi (v$newVer)" -ForegroundColor Green
                }
            } catch {
                Write-Host "  [WARN] Khong the tu dong cap nhat DV: $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
    }
}

function Invoke-LinkAll {
    Write-Host "=== Linking HIEUVQ-SKILL -> Antigravity / Codex / Claude Code ===" -ForegroundColor Cyan

    Write-Host "`n[1/3] Antigravity (~/.gemini)" -ForegroundColor White
    Ensure-FileLink -Source $GlobalRuleSrc -Dest (Join-Path $HomeDir '.gemini\GEMINI.md') -Label 'Antigravity global rule'
    Ensure-DirJunction -TargetDir $SharedRulesDir -LinkPath (Join-Path $HomeDir '.gemini\config\rules') -Label 'Antigravity shared rules'
    Sync-PerSkillJunctions -DestSkillsRoot (Join-Path $HomeDir '.gemini\config\skills') -ToolName 'Antigravity'
    Ensure-AntigravitySkillsJson

    Write-Host "`n[2/3] Codex (~/.codex)" -ForegroundColor White
    Ensure-FileLink -Source $GlobalRuleSrc -Dest (Join-Path $HomeDir '.codex\AGENTS.md') -Label 'Codex global rule'
    Ensure-FileLink -Source $CodexDefaultRulesSrc -Dest (Join-Path $HomeDir '.codex\rules\default.rules') -Label 'Codex default.rules'
    Sync-PerSkillJunctions -DestSkillsRoot (Join-Path $HomeDir '.codex\skills') -ToolName 'Codex'

    Write-Host "`n[3/3] Claude Code (~/.claude)" -ForegroundColor White
    Ensure-FileLink -Source $GlobalRuleSrc -Dest (Join-Path $HomeDir '.claude\CLAUDE.md') -Label 'Claude global rule'
    Ensure-DirJunction -TargetDir $SharedRulesDir -LinkPath (Join-Path $HomeDir '.claude\rules') -Label 'Claude shared rules'
    Sync-PerSkillJunctions -DestSkillsRoot (Join-Path $HomeDir '.claude\skills') -ToolName 'Claude'
}

function Invoke-Doctor {
    Write-Host "=== HIEUVQ-SKILL Doctor ===" -ForegroundColor Cyan
    $issues = 0

    Write-Host "`n[Git Status]" -ForegroundColor White
    if (Test-Path (Join-Path $RepoRoot '.git')) {
        git -C $RepoRoot status -sb
        $rem = git -C $RepoRoot remote -v
        if ($rem) { $rem | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray } }
        else { Write-Host "  [WARN] Chua gan remote 'origin'." -ForegroundColor Yellow }
    } else {
        Write-Host "  [FAIL] Chua khoi tao Git repository." -ForegroundColor Red
        $issues++
    }

    Write-Host "`n[File & Directory Links]" -ForegroundColor White
    $fileChecks = @(
        @{ Label = 'Antigravity GEMINI.md'; Src = $GlobalRuleSrc; Dst = (Join-Path $HomeDir '.gemini\GEMINI.md') }
        @{ Label = 'Codex AGENTS.md';       Src = $GlobalRuleSrc; Dst = (Join-Path $HomeDir '.codex\AGENTS.md') }
        @{ Label = 'Codex default.rules';   Src = $CodexDefaultRulesSrc; Dst = (Join-Path $HomeDir '.codex\rules\default.rules') }
        @{ Label = 'Claude CLAUDE.md';      Src = $GlobalRuleSrc; Dst = (Join-Path $HomeDir '.claude\CLAUDE.md') }
    )
    foreach ($fc in $fileChecks) {
        if (-not (Test-Path -LiteralPath $fc.Dst)) {
            Write-Host "  [FAIL] $($fc.Label): MISSING ($($fc.Dst))" -ForegroundColor Red; $issues++
        } elseif ([HieuvqFileIdHelper]::AreSameFile($fc.Src, $fc.Dst)) {
            Write-Host "  [OK]   $($fc.Label): HardLink OK" -ForegroundColor Green
        } elseif ((Get-FileHash -LiteralPath $fc.Src -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $fc.Dst -Algorithm SHA256).Hash) {
            Write-Host "  [OK]   $($fc.Label): Copy SHA256 match" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] $($fc.Label): OUT OF SYNC ($($fc.Dst))" -ForegroundColor Red; $issues++
        }
    }

    $dirChecks = @(
        @{ Label = 'Antigravity rules/'; Target = $SharedRulesDir; Link = (Join-Path $HomeDir '.gemini\config\rules') }
        @{ Label = 'Claude rules/';      Target = $SharedRulesDir; Link = (Join-Path $HomeDir '.claude\rules') }
    )
    foreach ($dc in $dirChecks) {
        $t = Get-JunctionTarget $dc.Link
        if ($t -and (Normalize-Path $t) -eq (Normalize-Path $dc.Target)) {
            Write-Host "  [OK]   $($dc.Label): Junction OK -> $t" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] $($dc.Label): Junction missing or mismatch ($($dc.Link))" -ForegroundColor Red; $issues++
        }
    }

    # Check skills.json (must use absolute path, no '~' entry)
    $skillsJsonPath = Join-Path $HomeDir '.gemini\config\skills.json'
    $expectedSkillsNorm = Normalize-Path (Resolve-Path -LiteralPath $SkillsDir).Path
    if (Test-Path -LiteralPath $skillsJsonPath) {
        $raw = Get-Content -LiteralPath $skillsJsonPath -Raw
        $hasTilde = $raw -match '"~[/\\]\.hieuvq-skill'
        $hasAbs = $false
        try {
            $parsed = $raw | ConvertFrom-Json
            foreach ($ent in @($parsed.entries)) {
                if ($ent -and $ent.path -and -not ($ent.path -match '^~') -and ((Normalize-Path ($ent.path -replace '/', '\')) -eq $expectedSkillsNorm)) {
                    $hasAbs = $true
                }
            }
        } catch {}
        if ($hasAbs -and -not $hasTilde) {
            Write-Host "  [OK]   Antigravity skills.json: registered (absolute path)" -ForegroundColor Green
        } elseif ($hasTilde) {
            Write-Host "  [FAIL] Antigravity skills.json: still contains '~' path (chay sync.ps1 -Mode link de sua)" -ForegroundColor Red; $issues++
        } else {
            Write-Host "  [FAIL] Antigravity skills.json: missing absolute path '$expectedSkillsNorm'" -ForegroundColor Red; $issues++
        }
    } else {
        Write-Host "  [FAIL] Antigravity skills.json: MISSING" -ForegroundColor Red; $issues++
    }

    # Check per-skill junctions in Antigravity, Codex & Claude
    $repoSkills = Get-ChildItem -Path $SkillsDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }
    foreach ($toolPair in @(
        @{ Name = 'Antigravity'; Root = (Join-Path $HomeDir '.gemini\config\skills') }
        @{ Name = 'Codex';       Root = (Join-Path $HomeDir '.codex\skills') }
        @{ Name = 'Claude';      Root = (Join-Path $HomeDir '.claude\skills') }
    )) {
        $okCount = 0
        foreach ($sk in $repoSkills) {
            $t = Get-JunctionTarget (Join-Path $toolPair.Root $sk.Name)
            if ($t -and (Normalize-Path $t) -eq (Normalize-Path $sk.FullName)) { $okCount++ }
        }
        if ($okCount -eq $repoSkills.Count) {
            Write-Host "  [OK]   $($toolPair.Name) skills: $okCount/$($repoSkills.Count) Junction OK" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] $($toolPair.Name) skills: $okCount/$($repoSkills.Count) linked" -ForegroundColor Red; $issues++
        }
    }

    Write-Host "`n[Revit Add-in (DV)]" -ForegroundColor White
    $dvState = Get-DvSyncState
    switch ($dvState.Status) {
        'UpToDate'    { Write-Host "  [OK]   DV Rebar shape: $($dvState.Message)" -ForegroundColor Green }
        'NoRevit'     { Write-Host "  [INFO] DV Rebar shape: $($dvState.Message)" -ForegroundColor Gray }
        'NoPackage'   { Write-Host "  [INFO] DV Rebar shape: $($dvState.Message)" -ForegroundColor Gray }
        'NeedsUpdate' { Write-Host "  [WARN] DV Rebar shape: $($dvState.Message) (chay sync.ps1 -Mode pull khi dong Revit)" -ForegroundColor Yellow }
        default       { Write-Host "  [WARN] DV Rebar shape: $($dvState.Message)" -ForegroundColor Yellow }
    }

    Write-Host ""
    & (Join-Path $PSScriptRoot 'validate.ps1')
    if ($LASTEXITCODE -ne 0) { $issues++ }

    if ($issues -gt 0) {
        Write-Host "`n[DOCTOR] Found $issues issue(s). Chay: sync.ps1 -Mode link" -ForegroundColor Red
        exit 1
    }
    Write-Host "`n[DOCTOR] All checks passed! Kho dong bo khoe manh 100%." -ForegroundColor Green
}

switch ($Mode) {
    'status' {
        Write-Host "=== HIEUVQ-SKILL Status ===" -ForegroundColor Cyan
        if (Test-Path (Join-Path $RepoRoot '.git')) {
            git -C $RepoRoot status -sb
        }
        $rCount = (Get-ChildItem -Path (Join-Path $RepoRoot 'rules') -Filter '*.md' -Recurse -File | Where-Object { $_.Name -ne 'README.md' }).Count
        $sCount = (Get-ChildItem -Path $SkillsDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }).Count
        $mCount = (Get-ChildItem -Path (Join-Path $RepoRoot 'memory') -Filter '*.md' -Recurse -File | Where-Object { $_.Name -ne 'README.md' }).Count
        Write-Host "Inventory: $rCount rules | $sCount skills | $mCount memory files" -ForegroundColor Gray
    }
    'link' {
        Invoke-LinkAll
    }
    'doctor' {
        Invoke-Doctor
    }
    'pull' {
        $dirty = git -C $RepoRoot status --porcelain
        if ($dirty) {
            Write-Host "[BLOCKED] Repo dang co thay doi chua commit. Hay commit/stash truoc khi pull:" -ForegroundColor Red
            $dirty | ForEach-Object { Write-Host "  $_" }
            exit 1
        }
        git -C $RepoRoot pull --rebase
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Invoke-LinkAll
        if (-not $SkipRevitAddins) {
            Sync-DvRevitAddin
        }
        & (Join-Path $PSScriptRoot 'validate.ps1')
    }
    'push' {
        & (Join-Path $PSScriptRoot 'validate.ps1')
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[ABORTED] Validation failed; push cancelled." -ForegroundColor Red
            exit 1
        }
        git -C $RepoRoot add -A
        $staged = git -C $RepoRoot diff --cached --name-only
        if ($staged) {
            $commitMsg = if ($Message) { $Message } else { "chore: sync rules/skills/memory ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))" }
            git -C $RepoRoot commit -m $commitMsg
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        } else {
            Write-Host "Khong co thay doi moi can commit." -ForegroundColor Gray
        }
        $hasUpstream = git -C $RepoRoot rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>$null
        if ($hasUpstream) {
            git -C $RepoRoot push
        } else {
            git -C $RepoRoot push -u origin main
        }
    }
}
exit 0
