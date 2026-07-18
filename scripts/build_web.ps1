#Requires -Version 5.1
<#
  Build LiteConvert as a static Web site into dist/web.
#>
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$App = Join-Path $Root 'lite_convert'
$Dist = Join-Path $Root 'dist\web'

$Flutter = if (Test-Path 'C:\Users\HUAWEI\flutter\bin\flutter.bat') {
  'C:\Users\HUAWEI\flutter\bin\flutter.bat'
} elseif (Test-Path 'D:\flutter\bin\flutter.bat') {
  'D:\flutter\bin\flutter.bat'
} elseif (Get-Command flutter -ErrorAction SilentlyContinue) {
  'flutter'
} else {
  Write-Error 'Flutter not found. Run scripts\setup_flutter.ps1 first.'
}

$env:PUB_HOSTED_URL = if ($env:PUB_HOSTED_URL) { $env:PUB_HOSTED_URL } else { 'https://pub.flutter-io.cn' }
$env:FLUTTER_STORAGE_BASE_URL = if ($env:FLUTTER_STORAGE_BASE_URL) { $env:FLUTTER_STORAGE_BASE_URL } else { 'https://storage.flutter-io.cn' }

Set-Location $App

Write-Host '=== flutter pub get ==='
& $Flutter pub get
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host '=== flutter analyze ==='
& $Flutter analyze
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host '=== flutter test ==='
& $Flutter test
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host '=== flutter build web --release ==='
& $Flutter build web --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$built = Join-Path $App 'build\web'
if (-not (Test-Path $built)) {
  Write-Error "Build output missing: $built"
}

if (Test-Path $Dist) { Remove-Item -Recurse -Force $Dist }
New-Item -ItemType Directory -Force -Path (Split-Path $Dist) | Out-Null
Copy-Item $built $Dist -Recurse -Force

Write-Host ''
Write-Host "Web site: $Dist"
Write-Host 'Serve with any static server, e.g.:'
Write-Host "  npx --yes serve `"$Dist`""
Write-Host 'Done.'
