[CmdletBinding()]
param([string]$CoreConsole)

$ErrorActionPreference = 'Stop'
$skill = Split-Path -Parent $PSScriptRoot
$checks = @(
    'assets/图框模板.dwg'
    'assets/散热器排版参考.png'
    'references/制图与验收.md'
    'SKILL.md'
)
foreach ($item in $checks) {
    if (!(Test-Path -LiteralPath (Join-Path $skill $item) -PathType Leaf)) {
        throw "缺少资源 $item"
    }
}
$frame = Join-Path $skill 'assets/图框模板.dwg'
if ((Get-FileHash -LiteralPath $frame -Algorithm SHA256).Hash -ne '402CBF0B8C1A9EF9E5895A9E938BB8CD72E4E9A256079B5507C2017B9D560C70') {
    throw '随包图框与基准文件不同，请核实来源。'
}
Write-Output '图框 SHA256 与基准一致，样图和规则文件齐全。'

$fontKeys = @(
    'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
    'HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
)
$registered = foreach ($key in $fontKeys) {
    if (Test-Path -LiteralPath $key) {
        (Get-ItemProperty -LiteralPath $key).PSObject.Properties |
            Where-Object { $_.Name -match 'HYSWLongFangSong|汉仪长仿宋体' }
    }
}
$fonts = foreach ($entry in $registered) {
    $file = [Environment]::ExpandEnvironmentVariables([string]$entry.Value)
    if ([IO.Path]::IsPathRooted($file)) {
        $file
    } else {
        Join-Path "$env:WINDIR\Fonts" $file
        Join-Path "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" $file
    }
}
$fonts = @($fonts | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Sort-Object -Unique)
if ($fonts.Count -eq 0) {
    Write-Warning '未找到已注册的汉仪长仿宋体，请在目标设备安装后重启 CAD 并核实实际字体。'
} else {
    foreach ($font in $fonts) {
        Write-Output "长仿宋 $([IO.Path]::GetFileName($font))"
        if ((Get-FileHash -LiteralPath $font).Hash -ne '2906A5F79B73256E0CC947860C3293A03878B25B7CDE3CFB1D40472EC7112A70') {
            Write-Warning '字体版本与样图有差异，请复核字符宽度和打印效果。'
        }
    }
}

if ($CoreConsole) {
    if (!(Test-Path -LiteralPath $CoreConsole -PathType Leaf)) { throw '请核对 -CoreConsole 路径。' }
    Write-Output "指定的 AutoCAD 控制台 $CoreConsole"
} else {
    $installs = @(Get-ChildItem -Path "$env:ProgramFiles\Autodesk\AutoCAD *\accoreconsole.exe" -File -ErrorAction SilentlyContinue)
    if ($installs.Count) {
        $installs | ForEach-Object { Write-Output "检测到 $($_.FullName)" }
    } else {
        Write-Warning '默认位置未检测到 AutoCAD Core Console，请核实其他安装路径或可用的 DWG 引擎。'
    }
}
Write-Output '以上为文件及环境检查。出图时另行验证引擎启动、DWG 重开和原生预览。'