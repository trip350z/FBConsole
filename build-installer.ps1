param(
  [string]$Version = '0.3.80',
  [string]$SetupBuilder = (Join-Path $PSScriptRoot '..\SetupBuilder\SetupBuilder.exe'),
  [string]$Compiler = (Join-Path $PSScriptRoot '..\SetupBuilder\toolchain\ISCC.exe')
)
$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw 'Use a three-part product version.' }
$builderPath = (Get-Item -LiteralPath $SetupBuilder).FullName
$compilerPath = (Get-Item -LiteralPath $Compiler).FullName
$exe = Get-Item -LiteralPath (Join-Path $PSScriptRoot "bin\FBConsole-$Version.exe")
$guide = Get-Item -LiteralPath (Join-Path $PSScriptRoot "docs\FBConsole_UsersGuide_ja_$Version.pdf")
$out = Join-Path $PSScriptRoot 'output\installer'
$payload = Join-Path $out "payload-$Version"
$outputExe = Join-Path $out "FBConsole-$Version-win64-SetupBuilder.exe"
$settingsPath = Join-Path $PSScriptRoot 'FBConsole.setupbuilder.ini'
if (Test-Path -LiteralPath $outputExe) { throw "Output already exists: $outputExe" }
if (Test-Path -LiteralPath $payload) { throw "Payload already exists; select an empty payload path before rebuilding: $payload" }
[void][IO.Directory]::CreateDirectory($payload)
Copy-Item -LiteralPath $exe.FullName -Destination (Join-Path $payload 'FBConsole.exe')
Copy-Item -LiteralPath $guide.FullName -Destination (Join-Path $payload 'FBConsole_UsersGuide_ja.pdf')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "docs\compatibility-$Version.md") -Destination (Join-Path $payload 'VALIDATION.md')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'third_party') -Destination (Join-Path $payload 'third_party') -Recurse
$utf8 = [Text.UTF8Encoding]::new($true)
$readme = @"
FBConsole $Version (Windows 64ビット版)
作成者: 164SYSTEMS / 開発支援: OpenAI Codex

Firebird 2.1 / 2.5 / 3 / 4 / 5向けデータベース管理ツールです。
64ビット版のFirebirdクライアント（fbclient.dll）は別途用意してください。
初回起動時にクライアントライブラリを指定します。

本体: FBConsole.exe
日本語ユーザーズガイド: FBConsole_UsersGuide_ja.pdf
検証記録: VALIDATION.md
ライセンス表記: third_party

インストール先は「参照」で選択できます。
設定はインストール先のconfigフォルダーに保存します。
書き込み可能なフォルダーを選択してください。
アンインストールはWindowsの「設定 → アプリ」から実行できます。
"@
[IO.File]::WriteAllText((Join-Path $payload 'README.txt'),$readme,$utf8)
[IO.File]::WriteAllText((Join-Path $out "setup-information-$Version.txt"),$readme,$utf8)
$settings = @"
[Setup]
Id={40353B2B-E6E0-4EE5-84B2-E66A7A259CE5}
Compiler=$compilerPath
Source=$payload
Name=FBConsole
Version=$Version
Folder=FBConsole
Executable=FBConsole.exe
Output=$outputExe
Publisher=164SYSTEMS
Readme=$(Join-Path $out "setup-information-$Version.txt")
Icon=$(Join-Path $PSScriptRoot 'assets\FBConsole.ico')

[Options]
ExtractOnly=0
AllUsers=0
StartMenu=1
Desktop=1
Launch=1
"@
[IO.File]::WriteAllText($settingsPath,$settings,$utf8)
$build = Start-Process -FilePath $builderPath -ArgumentList @('--build',('"' + $settingsPath + '"')) -WindowStyle Hidden -Wait -PassThru
if ($build.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $outputExe)) { throw "SetupBuilder failed: $($build.ExitCode)" }
$hash = (Get-FileHash -LiteralPath $outputExe -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText((Join-Path $out "SHA256SUMS-$Version.txt"),"$hash  $([IO.Path]::GetFileName($outputExe))`n",[Text.UTF8Encoding]::new($false))
Get-Item -LiteralPath $outputExe | Select-Object FullName,Length
