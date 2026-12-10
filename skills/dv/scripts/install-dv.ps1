[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
$assetDir = Join-Path $PSScriptRoot '../assets'
$familyDir = Join-Path $env:LOCALAPPDATA 'NexusTool/RebarDetails/Templates'
$templateDir = Join-Path $env:LOCALAPPDATA 'NexusTool/RebarDetails/QuantityTemplates'
$addinDir = Join-Path $env:APPDATA 'Autodesk/Revit/Addins/2025'
$programRoot = Join-Path $env:ProgramW6432 'Autodesk/Revit 2025'
if (!(Test-Path -LiteralPath (Join-Path $programRoot 'Revit.exe'))) { throw 'Cần Autodesk Revit 2025.' }
if (!$WhatIfPreference -and (Get-Process -Name Revit -ErrorAction SilentlyContinue)) { throw 'Đóng Revit trước khi cài DLL.' }

$manifest = Join-Path $addinDir 'HIEUVQ.RebarDetails.addin'
$addinId = 'ADA632C9-4AFE-4219-B900-8C2EEF2AA4FA'
$defaultDll = Join-Path $env:LOCALAPPDATA 'RebarShape/2025/HIEUVQ.RebarDetails.dll'
$dll = $defaultDll
if (Test-Path -LiteralPath $manifest) {
    $registration = ([xml](Get-Content -Raw -LiteralPath $manifest)).RevitAddIns.AddIn
    if ($registration.AddInId -ne $addinId -or $registration.FullClassName -ne 'HIEUVQ.RebarDetails.App') {
        throw 'Manifest hiện có thuộc công cụ khác.'
    }
    $dll = [string]$registration.Assembly
    $isFullyQualified = ($dll -match '^[A-Za-z]:[\\/]' -or $dll -match '^\\\\[^\\]+\\[^\\]+')
    if (!$isFullyQualified -or [IO.Path]::GetFileName($dll) -ne 'HIEUVQ.RebarDetails.dll') {
        throw 'Kiểm tra đường dẫn DLL trong manifest đang cài.'
    }
}
$binaryDir = Split-Path -Parent $dll
$copies = @(
    @{ Source = 'dv.json'; Target = Join-Path $templateDir 'dv.json' },
    @{ Source = 'DV-Shared-Parameters.txt'; Target = Join-Path $templateDir 'DV-Shared-Parameters.txt' },
    @{ Source = 'families/RebarDetail.rfa'; Target = Join-Path $familyDir 'RebarDetail.rfa' },
    @{ Source = 'families/RebarDetailTag.rfa'; Target = Join-Path $familyDir 'RebarDetailTag.rfa' },
    @{ Source = 'tool/HIEUVQ.RebarDetails.dll'; Target = $dll },
    @{ Source = 'tool/HIEUVQ.RebarDetails.deps.json'; Target = Join-Path $binaryDir 'HIEUVQ.RebarDetails.deps.json' },
    @{ Source = 'tool/Resources/CanvasIcons.LICENSE.txt'; Target = Join-Path $binaryDir 'Resources/CanvasIcons.LICENSE.txt' }
)
$initialDvLayoutHash = '6A1893A8C874861B1B9F6F797D04BE2C28857D6244DC3A869003AB92416392D4'
foreach ($entry in $copies) {
    $source = Join-Path $assetDir $entry.Source
    if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Thiếu tệp $($entry.Source)." }
    if ($entry.Source -notlike 'tool/*' -and (Test-Path -LiteralPath $entry.Target) -and
        (Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $entry.Target).Hash) {
        $isInitialDv = $entry.Source -eq 'dv.json' -and (Get-FileHash -LiteralPath $entry.Target).Hash -eq $initialDvLayoutHash
        if (!$isInitialDv) { throw "Đã có template khác tại $($entry.Target)." }
    }
}
if (!$WhatIfPreference -and (Test-Path -LiteralPath $dll)) { [IO.File]::Open($dll, 'Open', 'ReadWrite', 'None').Dispose() }
foreach ($entry in $copies) {
    if ($PSCmdlet.ShouldProcess($entry.Target, 'Cài DV')) {
        [IO.Directory]::CreateDirectory((Split-Path -Parent $entry.Target)) | Out-Null
        Copy-Item -LiteralPath (Join-Path $assetDir $entry.Source) -Destination $entry.Target -Force
    }
}
if (!(Test-Path -LiteralPath $manifest) -and $PSCmdlet.ShouldProcess($manifest, 'Đăng ký Rebar shape')) {
    [IO.Directory]::CreateDirectory($addinDir) | Out-Null
    $escapedAssembly = [System.Security.SecurityElement]::Escape($dll)
    @"
<?xml version="1.0" encoding="utf-8"?>
<RevitAddIns>
  <AddIn Type="Application">
    <Name>Rebar shape</Name>
    <Assembly>$escapedAssembly</Assembly>
    <AddInId>$addinId</AddInId>
    <FullClassName>HIEUVQ.RebarDetails.App</FullClassName>
    <VendorId>HIEUVQ</VendorId>
    <VendorDescription>Rebar shape</VendorDescription>
  </AddIn>
</RevitAddIns>
"@ | Set-Content -LiteralPath $manifest -Encoding utf8
}


