#Requires -Version 5.1
<#
  Install Flutter SDK (stable) if missing. Web-only project — no Android/Windows precache.
#>
$ErrorActionPreference = 'Stop'
$FlutterRoot = if (Test-Path 'C:\Users\HUAWEI\flutter\bin\flutter.bat') {
  'C:\Users\HUAWEI\flutter'
} else {
  'D:\flutter'
}
$FlutterBat = Join-Path $FlutterRoot 'bin\flutter.bat'

function Test-Flutter {
  return (Test-Path $FlutterBat)
}

if (Test-Flutter) {
  Write-Host "Flutter already at $FlutterRoot"
  & $FlutterBat --version
  exit 0
}

Write-Host 'Flutter not found. Installing...'

$env:PUB_HOSTED_URL = 'https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL = 'https://storage.flutter-io.cn'

$cloned = $false
$mirrors = @(
  'https://gitee.com/mirrors/Flutter.git',
  'https://github.com/flutter/flutter.git'
)

foreach ($url in $mirrors) {
  Write-Host "Cloning from $url ..."
  try {
    if (Test-Path $FlutterRoot) { Remove-Item -Recurse -Force $FlutterRoot }
    git clone $url -b stable --depth 1 $FlutterRoot
    if (Test-Flutter) { $cloned = $true; break }
  } catch {
    Write-Warning $_.Exception.Message
  }
}

if (-not $cloned) {
  Write-Host 'Git clone failed. Trying zip release...'
  $zip = Join-Path $env:TEMP 'flutter_windows_stable.zip'
  $urls = @(
    'https://storage.flutter-io.cn/flutter_infra_release/releases/stable/windows/flutter_windows_3.32.5-stable.zip',
    'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.32.5-stable.zip'
  )
  foreach ($u in $urls) {
    try {
      Write-Host "Download $u"
      Invoke-WebRequest -Uri $u -OutFile $zip -UseBasicParsing
      if (Test-Path $FlutterRoot) { Remove-Item -Recurse -Force $FlutterRoot }
      Expand-Archive -Path $zip -DestinationPath (Split-Path $FlutterRoot) -Force
      if (Test-Flutter) { $cloned = $true; break }
    } catch {
      Write-Warning $_.Exception.Message
    }
  }
}

if (-not (Test-Flutter)) {
  Write-Error 'Failed to install Flutter. Install manually: https://docs.flutter.dev/get-started/install/windows'
  exit 1
}

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$bin = Join-Path $FlutterRoot 'bin'
if ($userPath -notlike "*$bin*") {
  [Environment]::SetEnvironmentVariable('Path', "$userPath;$bin", 'User')
  $env:PATH = "$env:PATH;$bin"
  Write-Host "Added $bin to user PATH"
}

Write-Host 'Running flutter doctor (web)...'
& $FlutterBat config --no-analytics
& $FlutterBat config --enable-web
& $FlutterBat precache --web
& $FlutterBat doctor -v
Write-Host 'Done.'
