;==================================================================
;  PotPlayer —— 长按「方向右键」加速播放（模仿 B 站长按快进）
;  松开方向键立即回到原速，不会像旧版那样掉到 0.2x
;  需要 AutoHotkey v2.0
;==================================================================
#Requires AutoHotkey v2.0
#SingleInstance Force
#MaxThreadsPerHotkey 1
CoordMode("ToolTip", "Screen")

;================== 只改这里就够了 ==================
global BoostSpeed  := 2.0        ; 长按时的倍速：1.5 / 2.0 / 2.5 / 3.0 …
global HoldMs      := 300        ; 按住超过多少毫秒算「长按」
global RestoreMode := "Inverse"  ; Inverse = 加了几个 0.1 就退几个 0.1（推荐，精确还原）
                                 ; Reset   = 松手时按 Z 强制回到 1.0x
;====================================================

;---------------- 以下一般不用动 ----------------
global NormalSpeed := 1.0        ; PotPlayer 的基准倍速
global StepSize    := 0.1        ; PotPlayer 每按一次 C / X 的步进（默认 0.1x）
global KeyDelay    := 18         ; 每次按键之间的间隔(ms)，太小 PotPlayer 可能漏键

#HotIf WinActive("ahk_exe PotPlayerMini64.exe") || WinActive("ahk_exe PotPlayerMini.exe")

$Right::{
    global BoostSpeed, NormalSpeed, StepSize, KeyDelay, HoldMs, RestoreMode

    ; 带着 Ctrl / Shift / Alt / Win 时，保持 PotPlayer 原来的功能
    ;（Ctrl+→ 快进 30 秒、Shift+→ 快进 1 分钟 等）
    withMod := GetKeyState("Ctrl", "P") || GetKeyState("Shift", "P") || GetKeyState("Alt", "P")
    withMod := withMod || GetKeyState("LWin", "P") || GetKeyState("RWin", "P")
    if withMod {
        Send("{Right}")
        return
    }

    ; ---------- 短按：原样交给 PotPlayer（快进 5 秒） ----------
    holdSec := Format("{:.3f}", HoldMs / 1000)
    if KeyWait("Right", "T" holdSec) {
        Send("{Right}")
        return
    }

    ; ---------- 长按：加速 ----------
    steps := Max(1, Round((BoostSpeed - NormalSpeed) / StepSize))
    Press("c", steps)                        ; 按 steps 次 C，每次 +0.1x
    ShowTip(Format("▶▶ {:.1f}x", BoostSpeed))

    KeyWait("Right")                         ; 一直等到松手

    ; ---------- 松手：精确还原 ----------
    if (RestoreMode = "Reset")
        Send("z")                            ; Z = 恢复 1.0x
    else
        Press("x", steps)                    ; 按了几次 C 就补几次 X，回到原速

    ToolTip()
}
#HotIf

;==================================================================
;  工具函数
;==================================================================
Press(Key, Count) {
    global KeyDelay
    Loop Count {
        Send(Key)
        Sleep(KeyDelay)
    }
}

ShowTip(Text, Ms := 0) {
    WinGetPos(&x, &y, &w, &h, "A")
    ToolTip(Text, x + 24, y + 24)
    if (Ms > 0)
        SetTimer(HideTip, -Ms)
}

HideTip(*) {
    ToolTip()
}

;==================================================================
;  托盘菜单：随时调倍速
;==================================================================
A_TrayMenu.Add()
A_TrayMenu.Add("设置长按倍速…", AskSpeed)
A_TrayMenu.Add("恢复默认 2.0x", (*) => SetSpeed(2.0))

AskSpeed(*) {
    global BoostSpeed
    ib := InputBox("长按方向右键时使用的倍速（0.5 ~ 12）：", "设置倍速",
        "w320 h140", Format("{:.1f}", BoostSpeed))
    if (ib.Result != "OK")
        return
    SetSpeed(ib.Value)
}

SetSpeed(Value) {
    global BoostSpeed, NormalSpeed, StepSize
    if !IsNumber(Value) {
        MsgBox("请输入数字，例如 2 或 2.5", "输入有误", "Icon!")
        return
    }
    v := Round(Value * 10) / 10
    if (v < NormalSpeed + StepSize) {
        MsgBox("倍速需要大于 " NormalSpeed "x", "输入有误", "Icon!")
        return
    }
    if (v > 12)
        v := 12
    BoostSpeed := v
    ShowTip("长按倍速 = " Format("{:.1f}", BoostSpeed) "x", 1500)
}

TrayTip("长按方向右键 " Format("{:.1f}", BoostSpeed) "x，松开自动恢复原速", "PotPlayer 倍速")
