#Requires AutoHotkey v2.0
#SingleInstance Force

; Launch Windows Terminal
#Enter::Run("wt.exe")

; Switch between open windows
#Left::Send("!{Esc}")
#Right::Send("!+{Esc}")

; Snap active window to left or right half of screen via Win32 API
#!Left::SnapActive("left")
#!Right::SnapActive("right")

SnapActive(side) {
    hwnd := WinGetID("A")
    if (!hwnd)
        return
    if (WinGetMinMax(hwnd) = 1)
        WinRestore(hwnd)
    MonitorGetWorkArea(MonitorGetPrimary(), &L, &T, &R, &B)
    W := (R - L) // 2
    H := B - T
    X := (side = "left") ? L : L + W
    WinMove(X, T, W, H, hwnd)
}
