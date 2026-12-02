# PotPlayer 长按倍速 · Hold-to-Speed

> 按住 `→` 倍速看，松开立刻回到 1.0x —— 把 B 站的「长按倍速」手感搬进 PotPlayer。

[![AutoHotkey](https://img.shields.io/badge/AutoHotkey-v2.0-334455.svg)](https://www.autohotkey.com/)
![Platform](https://img.shields.io/badge/platform-Windows-0078D6.svg)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

## 这是什么

一个 AutoHotkey v2 脚本。在 PotPlayer 窗口里**按住方向右键**超过 0.3 秒，播放速度立刻提升到 2.0x；**松开立即回到原来的速度**。短按（< 0.3 秒）仍然是 PotPlayer 原本的快进 5 秒，完全不影响原有操作习惯。

适合看网课、听讲座、追剧时「这段有点拖，快进一下」的场景 —— 比反复敲 `C` / `X` 调倍速顺手得多。

## 功能特性

- **按住加速、松手还原**：加减步进严格对称，倍速不会漂移（不会出现松手后卡在 0.2x 或 0.9x）
- **倍速可调**：1.5x / 2.0x / 2.5x / 3.0x …，改一个数字或走托盘菜单即可
- **短按不受影响**：小于 0.3 秒的点击照旧是「快进 5 秒」
- **组合键不冲突**：`Ctrl + →`（30 秒）、`Shift + →`（1 分钟）等原始快捷键全部保留
- **64 / 32 位通吃**：同时匹配 `PotPlayerMini64.exe` 与 `PotPlayerMini.exe`
- **状态提示**：加速时播放器左上角显示 `▶▶ 2.0x`

## 安装

1. 安装 [AutoHotkey v2.0](https://www.autohotkey.com/)（必须是 v2，v1 语法不兼容）
2. 下载本仓库的 `PotPlayer-HoldSpeed.ahk`
3. 双击运行，托盘出现绿色 **H** 图标即已生效
4. 需要开机自启：把脚本的快捷方式放进 `shell:startup` 文件夹

> 首次运行若提示「选择程序打开」，右键文件 → **Run with AutoHotkey v2**，或把 `.ahk` 默认关联到 AutoHotkey v2。

## 使用

| 操作 | 效果 |
| --- | --- |
| 短按 `→` | 快进 5 秒（PotPlayer 原生行为） |
| 按住 `→` ≥ 0.3 秒 | 加速到 2.0x，左上角显示 `▶▶ 2.0x` |
| 松开 `→` | 立即恢复按下前的速度 |
| `Ctrl / Shift + →` | 快进 30 秒 / 1 分钟（原生行为） |

## 自定义倍速

**方法一：改脚本（推荐，永久生效）**

打开 `PotPlayer-HoldSpeed.ahk`，改动顶部这几行后保存、重载脚本：

```ahk
global BoostSpeed  := 2.0        ; 长按时的倍速：1.5 / 2.0 / 2.5 / 3.0 …
global HoldMs      := 300        ; 按住超过多少毫秒算「长按」
global RestoreMode := "Inverse"  ; Inverse = 精确还原；Reset = 按 Z 强制回 1.0x
```

**方法二：托盘菜单（临时调整）**

右键托盘图标 → `设置长按倍速…`，输入数字即时生效（本次运行内有效）。

### 参数说明

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `BoostSpeed` | `2.0` | 长按时的目标倍速 |
| `HoldMs` | `300` | 长按判定时间（毫秒），手轻可调 400~500 |
| `RestoreMode` | `"Inverse"` | `Inverse`：加了几次 0.1x 就退几次，精确还原；`Reset`：松手按 `Z` 强制回 1.0x |
| `NormalSpeed` | `1.0` | PotPlayer 基准倍速 |
| `StepSize` | `0.1` | PotPlayer 每按一次 `C` / `X` 的步进 |
| `KeyDelay` | `18` | 每次按键间隔（ms），松手后速度不准时调大到 30~40 |

## 常见问题

**Q：松手后倍速回不到 1.0x？**
早期版本用「固定次数的 `C` + 固定次数的 `X`」，加减不对称，从 2.2x 退 20 次 `X` 会掉到 0.2x。当前版本按 `(目标倍速 - 1.0) / 0.1` 计算步数，加几次就退几次，不会漂移。

**Q：松手后停在 0.9x / 1.1x 这种奇怪的值？**
PotPlayer 漏掉了部分按键。把 `KeyDelay` 从 `18` 调到 `30`~`40`。

**Q：想让松手后永远回到 1.0x（哪怕原本在看 1.5x）？**
把 `RestoreMode` 改成 `"Reset"`。

**Q：PotPlayer 在后台 / 全屏时能用吗？**
只在 PotPlayer 窗口处于活动状态时生效，全屏同样有效；其他程序里 `→` 不受影响。

**Q：改过 PotPlayer 的「速度调整单位」怎么办？**
按 F5 → 播放 里查看步进值，把脚本里的 `StepSize` 改成对应数字。

## 工作原理

脚本拦截 PotPlayer 窗口内的 `→`（用 `$` 前缀避免自身 `Send` 递归触发），用 `KeyWait` 的 `T` 超时判断是短按还是长按；长按则连发 `C` 键提升倍速，松手时连发等量的 `X` 键回落。PotPlayer 默认键位：`C` 加速 0.1x、`X` 减速 0.1x、`Z` 恢复正常速度。

## English

A tiny AutoHotkey v2 script that recreates Bilibili's "hold to speed up" gesture in PotPlayer: hold the **Right arrow** for 0.3s to play at 2.0x, release to instantly restore the previous speed. Short presses still seek 5 seconds. Speed is configurable (default 2.0x, adjustable via the tray menu or the `BoostSpeed` variable).

## License

[MIT](LICENSE) © 2026 testpaper007
