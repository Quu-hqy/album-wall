# 我的专辑墙 - Windows 单文件 exe 打包脚本
# 用法：pwsh -File build_exe.ps1   （在 windows 目录下执行，或直接给绝对路径）
# 流程：把仓库根目录的 index.html 压成 gzip -> 用 .NET Framework 自带的 csc 编成 winexe
#       -> 产物 AlbumWall-<版本>.exe，双击后释放页面到 %LOCALAPPDATA%\AlbumWall\app 并用默认浏览器打开
param([switch]$NoVerify)
$ErrorActionPreference = 'Stop'

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
$src  = Join-Path $repo 'index.html'
$csc  = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }

$ver = (Get-Content -LiteralPath (Join-Path $repo 'VERSION') -Raw).Trim()
if ($ver -notmatch '^\d+\.\d+\.\d+$') { throw "VERSION 格式不对：$ver" }
$out = Join-Path $here "AlbumWall-$ver.exe"
$work = Join-Path $env:TEMP ("awexe_" + $ver)
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Path $work | Out-Null

# 页面压成 gzip，嵌进 exe
$gz = Join-Path $work 'index.html.gz'
$in = [System.IO.File]::ReadAllBytes($src)
$fs = [System.IO.File]::Create($gz)
$gs = New-Object System.IO.Compression.GZipStream($fs, [System.IO.Compression.CompressionMode]::Compress)
$gs.Write($in, 0, $in.Length); $gs.Dispose(); $fs.Dispose()

# 图标直接用目录里的 app.ico（从 1.2 的 exe 里提出来的，几十字节级的小图）
$icon = Join-Path $here 'app.ico'

$cscArgs = @(
    '/nologo', '/target:winexe', '/optimize+', "/out:$out",
    '/r:System.Management.dll',
    "/resource:$gz,index.html", "/win32manifest:$work/app.manifest"
)
if (Test-Path $icon) { $cscArgs += "/win32icon:$icon" }

# 程序集版本 = 打包版本：启动器用它当「页面解压戳」，改了版本才会替换旧页面
# （之前没写版本，一直是 0.0.0.0，升级后可能继续用上一版的页面）
$asmVer = ($ver + '.0')
@"
using System.Reflection;
[assembly: AssemblyVersion("$asmVer")]
[assembly: AssemblyFileVersion("$asmVer")]
"@ | Set-Content -Path (Join-Path $work 'ver.cs') -Encoding utf8
$cscArgs += (Join-Path $work 'ver.cs')
$cscArgs += (Join-Path $here 'AlbumWall.cs')
@'
<?xml version="1.0" encoding="utf-8"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
  <assemblyIdentity version="1.0.0.0" name="AlbumWall"/>
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v3">
    <security><requestedPrivileges>
      <requestedExecutionLevel level="asInvoker" uiAccess="false"/>
    </requestedPrivileges></security>
  </trustInfo>
  <compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1">
    <application>
      <supportedOS Id="{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}"/>
      <supportedOS Id="{1f676c76-80e1-4239-95bb-83d0f6d0da78}"/>
    </application>
  </compatibility>
</assembly>
'@ | Set-Content -Path (Join-Path $work 'app.manifest') -Encoding utf8

& $csc $cscArgs
if ($LASTEXITCODE -ne 0) { throw 'csc 失败' }

# 自检：解出来一次，核对页面和仓库里的一致（winexe 不会阻塞，要 -Wait）
# CI 里没有桌面、也不该启动浏览器，用 -NoVerify 跳过这一步
$h1 = (Get-FileHash $src -Algorithm MD5).Hash
if (-not $NoVerify) {
$p = Start-Process -FilePath $out -ArgumentList '/x' -Wait -PassThru
$dst = Join-Path $env:LOCALAPPDATA 'AlbumWall\app\index.html'
if (-not (Test-Path $dst)) { throw '释放页面失败' }
$h2 = (Get-FileHash $dst -Algorithm MD5).Hash
if ($h1 -ne $h2) { throw "页面释放后不一致：$h1 vs $h2" }
}

$size = (Get-Item $out).Length
Write-Host "DONE $out  $size bytes  page_md5=$h1"