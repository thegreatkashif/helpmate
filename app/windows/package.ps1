$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$versionLine = Select-String -Path pubspec.yaml -Pattern '^version: (\d+\.\d+\.\d+)\+\d+$'
$version = $versionLine.Matches[0].Groups[1].Value
$compiler = Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'
if (!(Test-Path $compiler)) {
  choco install innosetup --yes --no-progress
  if ($LASTEXITCODE -ne 0) { throw 'Inno Setup unavailable' }
}
& $compiler "/DAppVersion=$version" windows/helpmate.iss
if ($LASTEXITCODE -ne 0) { throw 'Installer build failed' }
$exe = Resolve-Path "build/installer/Helpmate-Setup-$version-x64.exe"
$target = Join-Path $env:RUNNER_TEMP 'HelpmateSmoke'
$proc = Start-Process -FilePath $exe.Path -ArgumentList "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR=`"$target`"" -Wait -PassThru
if ($proc.ExitCode -ne 0) { throw 'Install failed' }
foreach ($file in 'helpmate.exe', 'flutter_windows.dll', 'data/flutter_assets/config/tiers.json') {
  if (!(Test-Path (Join-Path $target $file))) { throw "Missing installed file $file" }
}
$proc = Start-Process -FilePath (Join-Path $target 'unins000.exe') -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait -PassThru
if ($proc.ExitCode -ne 0 -or (Test-Path (Join-Path $target 'helpmate.exe'))) { throw 'Uninstall failed' }
