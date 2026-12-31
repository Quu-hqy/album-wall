# 我的专辑墙 - 安卓壳打包脚本（aapt2 -> javac -> d8 -> zipalign -> apksigner）
# 用法：pwsh -File build_apk.ps1
$ErrorActionPreference = 'Stop'

$root = 'C:\Users\quu\AppData\Local\apkbuild'
$src  = Join-Path $root 'albumandroid'
$t    = Join-Path $root 'tools'
$java = Join-Path $t 'jdk\bin\java.exe'
$javac= Join-Path $t 'jdk\bin\javac.exe'
$aapt2= Join-Path $t 'bt\aapt2.exe'
$zipa = Join-Path $t 'bt\zipalign.exe'
$androidJar = Join-Path $t 'platform\android.jar'
$d8Jar = Join-Path $t 'bt\lib\d8.jar'
$signJar = Join-Path $t 'bt\lib\apksigner.jar'
$ks = Join-Path $root 'keystore.jks'

$repo = Split-Path -Parent $PSScriptRoot
$ver = (Get-Content -LiteralPath (Join-Path $repo 'VERSION') -Raw).Trim()
if ($ver -notmatch '^(\d+)\.(\d+)\.(\d+)$') { throw "VERSION 格式不对：$ver" }
# versionCode 由版本号唯一推算（1.7.4 → 10704），并写回 AndroidManifest，避免两处手写
$verCode = [int]$Matches[1] * 10000 + [int]$Matches[2] * 100 + [int]$Matches[3]
$manifest = Join-Path $src 'AndroidManifest.xml'
$xml = Get-Content -LiteralPath $manifest -Raw
$xml = $xml -replace 'android:versionCode="\d+"', "android:versionCode=`"$verCode`""
$xml = $xml -replace 'android:versionName="[^"]+"', "android:versionName=`"$ver`""
Set-Content -LiteralPath $manifest -Value $xml -Encoding utf8 -NoNewline
# 页面始终取仓库里的 android/assets/index.html，避免本地构建目录残留旧页面
Copy-Item -LiteralPath (Join-Path $repo 'android\assets\index.html') -Destination (Join-Path $src 'assets\index.html') -Force
$out = Join-Path $env:TEMP ("aw_" + $ver)
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Path $out | Out-Null
$gen = Join-Path $out 'gen'; $cls = Join-Path $out 'classes'; $dex = Join-Path $out 'dex'
New-Item -ItemType Directory -Path $gen, $cls, $dex | Out-Null

Write-Host "编译资源..."
& $aapt2 compile --dir (Join-Path $src 'res') -o (Join-Path $out 'res.zip')
& $aapt2 link -o (Join-Path $out 'base.apk') -I $androidJar --manifest $manifest `
    -R (Join-Path $out 'res.zip') --auto-add-overlay --java $gen -A (Join-Path $src 'assets') --min-sdk-version 26 --target-sdk-version 36
if ($LASTEXITCODE -ne 0) { throw 'aapt2 link 失败' }

Write-Host "编译 Java..."
$files = Get-ChildItem -Path (Join-Path $src 'src') -Recurse -Filter *.java | ForEach-Object { $_.FullName }
$genFiles = Get-ChildItem -Path $gen -Recurse -Filter *.java -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }
& $javac -encoding UTF-8 -source 17 -target 17 -nowarn -classpath $androidJar -d $cls ($files + $genFiles)
if ($LASTEXITCODE -ne 0) { throw 'javac 失败' }

Write-Host "dex..."
$classFiles = Get-ChildItem -Path $cls -Recurse -Filter *.class | ForEach-Object { $_.FullName }
& $java -cp $d8Jar com.android.tools.r8.D8 --release --min-api 26 --lib $androidJar --output $dex $classFiles
if ($LASTEXITCODE -ne 0) { throw 'd8 失败' }

Write-Host "合并 classes.dex..."
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$apkPath = Join-Path $out 'base.apk'
$zip = [System.IO.Compression.ZipFile]::Open($apkPath, 'Update')
$old = $zip.GetEntry('classes.dex'); if ($old) { $old.Delete() }
$entry = $zip.CreateEntry('classes.dex', [System.IO.Compression.CompressionLevel]::Optimal)
$es = $entry.Open()
$ds = [System.IO.File]::OpenRead((Join-Path $dex 'classes.dex'))
$ds.CopyTo($es); $ds.Dispose(); $es.Dispose(); $zip.Dispose()

Write-Host "对齐 + 签名..."
& $zipa -f 4 (Join-Path $out 'base.apk') (Join-Path $out 'aligned.apk')
$final = Join-Path $out ("AlbumWall-$ver.apk")
& $java -jar $signJar sign --ks $ks --ks-pass pass:tomato2026 --key-pass pass:tomato2026 --out $final (Join-Path $out 'aligned.apk')
if ($LASTEXITCODE -ne 0) { throw '签名失败' }
& $java -jar $signJar verify $final
Write-Host ("DONE " + $final + "  " + (Get-Item $final).Length + " bytes")