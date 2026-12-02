<#
.SYNOPSIS
    Validates rules, skills, memory index links, and checks for accidental secrets in HIEUVQ-SKILL.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$Errors   = [System.Collections.Generic.List[string]]::new()
$Warnings = [System.Collections.Generic.List[string]]::new()

Write-Host "=== Validate HIEUVQ-SKILL ($RepoRoot) ===" -ForegroundColor Cyan

# 1. Check Rule file sizes (Antigravity hard cap: 24,000 bytes; warn at 18,000 bytes)
$RulesRoot = Join-Path $RepoRoot 'rules'
$RuleFiles = Get-ChildItem -Path $RulesRoot -Filter '*.md' -Recurse -File | Where-Object {
    $_.FullName -notlike (Join-Path $RulesRoot 'local\*') -and $_.Name -ne 'README.md'
}

foreach ($f in $RuleFiles) {
    $rel = $f.FullName.Substring($RepoRoot.Length + 1)
    if ($f.Length -gt 24000) {
        $Errors.Add("Rule vuot nguong 24,000 bytes: $rel ($($f.Length) bytes)")
    } elseif ($f.Length -gt 18000) {
        $Warnings.Add("Rule gan cham nguong 24 KB (>18 KB): $rel ($($f.Length) bytes)")
    }
    if ($rel -eq 'rules\global.md' -and $f.Length -gt 10000) {
        $Warnings.Add("rules\global.md nen giu < 10 KB de tiet kiem token always-on ($($f.Length) bytes)")
    }
}
Write-Host "  [Rules] Checked $($RuleFiles.Count) rule file(s)." -ForegroundColor Gray

# 2. Check Skills structure & YAML frontmatter
$SkillsRoot = Join-Path $RepoRoot 'skills'
$SkillDirs = Get-ChildItem -Path $SkillsRoot -Directory -ErrorAction SilentlyContinue
foreach ($dir in $SkillDirs) {
    $skillFile = Join-Path $dir.FullName 'SKILL.md'
    if (-not (Test-Path $skillFile)) {
        $Errors.Add("Thieu SKILL.md trong skills\$($dir.Name)")
        continue
    }
    $raw = [System.IO.File]::ReadAllText($skillFile, [System.Text.Encoding]::UTF8)
    if ($raw -notmatch '(?s)^---\r?\n(.+?)\r?\n---') {
        $Errors.Add("skills\$($dir.Name)\SKILL.md thieu YAML frontmatter (--- ... ---)")
        continue
    }
    $fm = $Matches[1]
    if ($fm -notmatch '(?m)^name:\s*([a-z0-9-]+)\s*$') {
        $Errors.Add("skills\$($dir.Name)\SKILL.md thieu hoac sai dinh dang 'name:' (chu thuong, noi bang '-')")
    } else {
        $fmName = $Matches[1]
        if ($fmName -ne $dir.Name) {
            $Warnings.Add("skills\$($dir.Name)\SKILL.md co name '$fmName' khac ten thu muc '$($dir.Name)'")
        }
    }
    if ($fm -notmatch '(?m)^description:\s*\S+') {
        $Errors.Add("skills\$($dir.Name)\SKILL.md thieu 'description:'")
    }
}
Write-Host "  [Skills] Checked $($SkillDirs.Count) skill(s)." -ForegroundColor Gray

# 3. Check Memory INDEX.md links & orphan memory files
$MemoryRoot = Join-Path $RepoRoot 'memory'
$IndexFile  = Join-Path $MemoryRoot 'INDEX.md'
if (-not (Test-Path $IndexFile)) {
    $Errors.Add("Thieu memory\INDEX.md")
} else {
    $idxContent = [System.IO.File]::ReadAllText($IndexFile, [System.Text.Encoding]::UTF8)
    $linkMatches = [regex]::Matches($idxContent, '\]\((\./[^)]+\.md)\)')
    $linkedPaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    foreach ($m in $linkMatches) {
        $relLink = $m.Groups[1].Value -replace '^\./', '' -replace '/', '\'
        $target  = Join-Path $MemoryRoot $relLink
        if (-not (Test-Path $target)) {
            $Errors.Add("Link gay trong memory\INDEX.md: $($m.Groups[1].Value)")
        } else {
            [void]$linkedPaths.Add((Resolve-Path $target).Path)
        }
    }

    $allMemoryFiles = Get-ChildItem -Path $MemoryRoot -Filter '*.md' -Recurse -File | Where-Object {
        $_.FullName -ne $IndexFile -and
        $_.FullName -notlike (Join-Path $MemoryRoot 'local\*') -and
        $_.Name -ne 'README.md'
    }
    foreach ($mf in $allMemoryFiles) {
        if (-not $linkedPaths.Contains($mf.FullName)) {
            $rel = $mf.FullName.Substring($RepoRoot.Length + 1)
            $Warnings.Add("File memory chua duoc liet ke trong memory\INDEX.md: $rel")
        }
    }
    Write-Host "  [Memory] Checked $($linkMatches.Count) index link(s), $($allMemoryFiles.Count) memory file(s)." -ForegroundColor Gray
}

# 4. Secret & forbidden file scan
$ForbiddenFilePatterns = @('*.sqlite', '*.sqlite-shm', '*.sqlite-wal', '*.key', '*.pem', '*.pfx', 'auth.json', 'mcp_oauth_tokens.json')
$AllFiles = Get-ChildItem -Path $RepoRoot -Recurse -File -Force | Where-Object {
    $_.FullName -notlike (Join-Path $RepoRoot '.git\*') -and
    $_.FullName -notlike (Join-Path $RepoRoot 'rules\local\*') -and
    $_.FullName -notlike (Join-Path $RepoRoot 'memory\local\*')
}

$SecretRegexes = @(
    @{ Name = 'GitHub Token';   Pattern = 'gh[pousr]_[A-Za-z0-9_]{20,}' }
    @{ Name = 'OpenAI/Anthropic Key'; Pattern = 'sk-[A-Za-z0-9_-]{24,}' }
    @{ Name = 'Google API Key'; Pattern = 'AIza[0-9A-Za-z_-]{30,}' }
    @{ Name = 'Private Key Block'; Pattern = '-----BEGIN [A-Z ]*PRIVATE KEY-----' }
)

$ScanExtensions = @('.md', '.txt', '.json', '.ps1', '.rules', '.yaml', '.yml', '.toml', '.py', '.cs', '.sh', '.env', '')

foreach ($f in $AllFiles) {
    $rel = $f.FullName.Substring($RepoRoot.Length + 1)
    foreach ($pat in $ForbiddenFilePatterns) {
        if ($f.Name -like $pat) {
            $Errors.Add("File cam commit xuat hien trong repo: $rel")
        }
    }
    if ($f.FullName -eq $PSCommandPath) { continue }
    if ($f.Extension.ToLowerInvariant() -in $ScanExtensions) {
        $text = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
        foreach ($sr in $SecretRegexes) {
            if ($text -match $sr.Pattern) {
                $Errors.Add("Phat hien nghi ngo lo bi mat ($($sr.Name)) trong working tree: $rel")
            }
        }
    }
}

# 4b. Scan Git STAGED index blobs so secrets staged-then-removed from working tree cannot bypass pre-commit!
$StagedScanned = 0
if (Test-Path (Join-Path $RepoRoot '.git')) {
    $stagedLines = @(git -C $RepoRoot diff --cached --name-only --diff-filter=ACMR 2>$null)
    foreach ($stagedRel in $stagedLines) {
        if (-not $stagedRel) { continue }
        $stagedRelNorm = $stagedRel.Trim()
        if (-not $stagedRelNorm) { continue }
        $StagedScanned++
        $fileName = [System.IO.Path]::GetFileName($stagedRelNorm)
        $ext = [System.IO.Path]::GetExtension($stagedRelNorm).ToLowerInvariant()

        # Block accidentally force-staged local/ private files
        if (($stagedRelNorm -match '^(rules|memory)/local/') -and ($fileName -ne 'README.md')) {
            $Errors.Add("Khong duoc stage file local rieng may: $stagedRelNorm")
        }
        foreach ($pat in $ForbiddenFilePatterns) {
            if ($fileName -like $pat) {
                $Errors.Add("File cam commit dang duoc stage: $stagedRelNorm")
            }
        }
        if ($stagedRelNorm -ieq 'scripts/validate.ps1') { continue }
        if ($ext -in $ScanExtensions) {
            $blobRaw = git -C $RepoRoot show ":$stagedRelNorm" 2>$null | Out-String
            if ($blobRaw) {
                foreach ($sr in $SecretRegexes) {
                    if ($blobRaw -match $sr.Pattern) {
                        $Errors.Add("Phat hien nghi ngo lo bi mat ($($sr.Name)) trong noi dung DA STAGE: $stagedRelNorm")
                    }
                }
            }
        }
    }
}
Write-Host "  [Security] Scanned $($AllFiles.Count) working file(s) and $StagedScanned staged file(s) for secrets/forbidden artifacts." -ForegroundColor Gray

# Summary
if ($Warnings.Count -gt 0) {
    Write-Host "`nWARNINGS ($($Warnings.Count)):" -ForegroundColor Yellow
    foreach ($w in $Warnings) { Write-Host "  [WARN] $w" -ForegroundColor Yellow }
}
if ($Errors.Count -gt 0) {
    Write-Host "`nERRORS ($($Errors.Count)):" -ForegroundColor Red
    foreach ($e in $Errors) { Write-Host "  [FAIL] $e" -ForegroundColor Red }
    exit 1
}

Write-Host "`n[OK] Validation passed (0 errors, $($Warnings.Count) warnings)." -ForegroundColor Green
exit 0
