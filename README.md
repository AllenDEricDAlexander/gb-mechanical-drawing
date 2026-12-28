# 国标机械加工图 · 跨设备复用

在另一台 Windows 电脑上安装 `$gb-mechanical-drawing`，用同一套图框、标注规则和版面样图制作机械零件加工图。需要当前零件资料、可用 CAD 引擎及人工确认预览。

**[复制另一台设备复用指令](另一台设备复用指令.md)**　·　[制图与验收清单](skills/gb-mechanical-drawing/references/制图与验收.md)　·　[图框模板 DWG](skills/gb-mechanical-drawing/assets/图框模板.dwg)

![已确认的散热器 A2 原生打印效果，供布局和字体对照](skills/gb-mechanical-drawing/assets/散热器排版参考.png)

## 第一次使用

1. 使用有权限的 GitHub 账号克隆仓库，或下载 ZIP 并完整解压。也可在 Codex 中直接打开项目，指定读取 [SKILL.md](skills/gb-mechanical-drawing/SKILL.md) 并按其流程工作。
2. 在 Windows 上安装已获授权的汉仪长仿宋体，字体族 HYSWLongFangSong。样图所用文件为 `hyswlongfangsong.ttf`。字体由各设备本地提供，重启 CAD 后检查中文、直径符号、小数尾零及标题栏有无替换。
3. 在项目根目录运行下面的 PowerShell 命令。第一条仅检查，第二条安装到当前用户的 Codex 技能目录。

```powershell
.\install.ps1 -CheckOnly
.\install.ps1
```

安装器优先读取 CODEX_HOME，缺省目录为 `%USERPROFILE%\.codex\skills\gb-mechanical-drawing`。已存在同名目录时比对文件并保留差异。脚本受限时可直接将 `skills\gb-mechanical-drawing` 整个文件夹复制到个人 skills 目录下的空缺位置，逐项检查字体、图框与 CAD。打开新会话，输入下方指令。

> 用 $gb-mechanical-drawing 按附件制作机械加工图。按随包图框和散热器样图排版，先给我一张 PNG，等我确认后再交 DWG。

## 如何在新设备上核对效果

| 检查项 | 目标 |
|---|---|
| 图框 | 打开副本，能读取 GB_A3、GB_TITLE。换幅时保留标题栏真实尺寸 |
| 字体 | 汉仪长仿宋体覆盖模板、属性、尺寸、引线和技术要求。原生预览无替换 |
| 图面 | 第一角、毫米、1:1、单张自适应图幅、粗细线 0.50 / 0.25 mm |
| 尺寸 | 直接标在视图、原生可编辑、普通尺寸保留一位小数和尾零 |
| 交付 | 先确认 PNG，再保存并重开 DWG，核查实体、字体、线宽、打印和 FILEDIA |

`check.ps1` 检查资源、字体注册和 AutoCAD 控制台文件。非默认路径可运行 `& .\skills\gb-mechanical-drawing\scripts\check.ps1 -CoreConsole '完整的 accoreconsole.exe 路径'`。原生出图和打印能力需结合目标机器的 CAD 环境验证。三维输入需有能读取该格式的工具，涉及螺纹时优先提供原生模型或孔特征说明。

## 规则来源

依据个人机械制图偏好、annotate-mechanical-dwg 的标注流程、AutoCAD 自动化检查要点及已确认的散热器图整理。样图用于对照分区视图、剖面和标题栏。每个零件另建工作目录，按本次资料重新确定全部加工参数。项目内的公差等级为个人默认，出图前按零件复核标准版本和适用性。