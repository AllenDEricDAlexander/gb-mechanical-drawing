[CmdletBinding()]
param(
    [string]$SkillsRoot = $(if ($env:CODEX_HOME) {
        Join-Path $env:CODEX_HOME 'skills'
    } else {
        Join-Path $env:USERPROFILE '.codex\skills'
    }),
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Stop'
$name = 'gb-mechanical-drawing'
$source = Join-Path $PSScriptRoot "skills\$name"
& (Join-Path $source 'scripts\check.ps1')
if ($CheckOnly) { return }

$target = Join-Path $SkillsRoot $name
if (Test-Path -LiteralPath $target) {
    $changes = foreach ($file in Get-ChildItem -LiteralPath $source -File -Recurse) {
        $relative = $file.FullName.Substring($source.Length + 1)
        $other = Join-Path $target $relative
        if (!(Test-Path -LiteralPath $other -PathType Leaf) -or
            (Get-FileHash -LiteralPath $file.FullName).Hash -ne (Get-FileHash -LiteralPath $other).Hash) {
            $relative
        }
    }
    if ($changes) { throw "已有同名技能，保留现场。差异文件：$($changes -join '、')" }
    Write-Output "此版本已安装 $target"
    return
}
[IO.Directory]::CreateDirectory($SkillsRoot) | Out-Null
$stage = Join-Path $SkillsRoot ('.gb-drawing-' + [guid]::NewGuid().ToString('N'))
Copy-Item -LiteralPath $source -Destination $stage -Recurse
[IO.Directory]::Move($stage, $target)
Write-Output "已安装 $target，打开新会话调用 $name。"