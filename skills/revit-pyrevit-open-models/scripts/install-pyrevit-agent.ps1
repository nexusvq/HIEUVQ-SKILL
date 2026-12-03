<#
.SYNOPSIS
    Tu dong tai va cai dat pyRevit (>= 7.1, co pyRevit Agent) tu repo chinh thuc pyrevitlabs/pyRevit
    va bat san [agent] enabled = true, policy = "auto" cho Revit tren may tinh hien tai.
.PARAMETER ForceReinstall
    Tai va cai dat lai ke ca khi da co pyrevit.exe.
.PARAMETER AdminInstaller
    Dung goi *_admin_signed.exe (can quyen Administrator, cai All Users) thay vi goi per-user *_signed.exe.
#>
[CmdletBinding()]
param(
    [switch]$ForceReinstall,
    [switch]$AdminInstaller
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Resolve-PyRevitExe {
    $candidates = @(
        (Join-Path $env:APPDATA 'pyRevit-Master\bin\pyrevit.exe'),
        (Join-Path $env:ProgramFiles 'pyRevit-Master\bin\pyrevit.exe')
    )
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c) { return $c }
    }
    $cmd = Get-Command pyrevit -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

function Test-PyRevitAgentSupport([string]$ExePath) {
    if (-not $ExePath -or -not (Test-Path -LiteralPath $ExePath)) { return $false }
    try {
        $helpOut = & $ExePath agent --help 2>&1 | Out-String
        return ($LASTEXITCODE -eq 0 -and $helpOut -match 'pyrevit agent status')
    } catch {
        return $false
    }
}

function Enable-PyRevitAgentConfig {
    $cfgDir  = Join-Path $env:APPDATA 'pyRevit'
    $cfgPath = Join-Path $cfgDir 'pyRevit_config.ini'
    if (-not (Test-Path -LiteralPath $cfgDir)) {
        New-Item -ItemType Directory -Path $cfgDir -Force | Out-Null
    }
    if (-not (Test-Path -LiteralPath $cfgPath)) {
        $content = "[agent]`r`nenabled = true`r`npolicy = `"auto`"`r`n"
        [System.IO.File]::WriteAllText($cfgPath, $content, [System.Text.UTF8Encoding]::new($false))
        Write-Host "[OK] Da tao moi $cfgPath va bat [agent]." -ForegroundColor Green
        return
    }

    $raw = [System.IO.File]::ReadAllText($cfgPath, [System.Text.Encoding]::UTF8)
    if ($raw -match '(?ms)^\[agent\]\r?\n(.*?)(?=^\[|\z)') {
        $section = $Matches[0]
        $updated = $section
        if ($updated -match '(?m)^enabled\s*=.*$') {
            $updated = [regex]::Replace($updated, '(?m)^enabled\s*=.*$', 'enabled = true')
        } else {
            $updated = $updated.TrimEnd() + "`r`nenabled = true`r`n"
        }
        if ($updated -match '(?m)^policy\s*=.*$') {
            $updated = [regex]::Replace($updated, '(?m)^policy\s*=.*$', 'policy = "auto"')
        } else {
            $updated = $updated.TrimEnd() + "`r`npolicy = `"auto`"`r`n"
        }
        $raw = $raw.Replace($section, $updated)
    } else {
        $raw = $raw.TrimEnd() + "`r`n`r`n[agent]`r`nenabled = true`r`npolicy = `"auto`"`r`n"
    }
    [System.IO.File]::WriteAllText($cfgPath, $raw, [System.Text.UTF8Encoding]::new($false))
    Write-Host "[OK] Da cap nhat [agent] (enabled=true, policy=auto) trong $cfgPath." -ForegroundColor Green
}

$exe = Resolve-PyRevitExe
if (-not $ForceReinstall -and (Test-PyRevitAgentSupport $exe)) {
    Write-Host "[OK] May da co san pyRevit Agent tai: $exe" -ForegroundColor Green
    Enable-PyRevitAgentConfig
    & $exe agent status --json
    exit 0
}

Write-Host "=== Dang kiem tra ban phat hanh moi nhat tu github.com/pyrevitlabs/pyRevit ===" -ForegroundColor Cyan
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$release = Invoke-RestMethod -Uri 'https://api.github.com/repos/pyrevitlabs/pyRevit/releases/latest' -Headers @{
    'User-Agent' = 'HIEUVQ-Skill-PyRevitInstaller'
}

$pattern = if ($AdminInstaller) { '^pyRevit_[\d\.]+_admin_signed\.exe$' } else { '^pyRevit_[\d\.]+_signed\.exe$' }
$asset = $release.assets | Where-Object { $_.name -match $pattern } | Select-Object -First 1
if (-not $asset) {
    throw "Khong tim thay goi cai dat khop '$pattern' trong release $($release.tag_name) ($($release.html_url))."
}

$downloadDir = Join-Path $env:TEMP 'pyrevit-installer'
if (-not (Test-Path -LiteralPath $downloadDir)) {
    New-Item -ItemType Directory -Path $downloadDir -Force | Out-Null
}
$installerPath = Join-Path $downloadDir $asset.name
Write-Host "Dang tai $($asset.name) ($($release.tag_name))..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $installerPath -UseBasicParsing

Write-Host "Dang cai dat im lang $installerPath..." -ForegroundColor Cyan
$proc = Start-Process -FilePath $installerPath -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait -PassThru
if ($proc.ExitCode -ne 0) {
    throw "Trinh cai dat pyRevit ket thuc voi ExitCode=$($proc.ExitCode)."
}

$exe = Resolve-PyRevitExe
if (-not (Test-PyRevitAgentSupport $exe)) {
    throw "Da cai xong nhung khong tim thay pyrevit.exe ho tro subcommand 'agent'. Kiem tra thu muc %APPDATA%\pyRevit-Master."
}

Enable-PyRevitAgentConfig

Write-Host "Dang gan pyRevit vao cac phien ban Revit da cai..." -ForegroundColor Cyan
& $exe attach master default --installed

Write-Host "`n[OK] Cai dat va cau hinh pyRevit Agent thanh cong ($exe)." -ForegroundColor Green
Write-Host "LUU Y: Neu Revit dang mo san truoc khi cai, hay khoi dong lai Revit 1 lan de nap pyRevit Agent." -ForegroundColor Yellow
