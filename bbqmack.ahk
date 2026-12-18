#NoEnv
#SingleInstance Force
SendMode Input

; === ПЕРЕКЛЮЧАТЕЛЬ РЕЖИМОВ ===
; 0 = работает ТОЛЬКО EDIT (постройки выключены)
; 1 = работает ВСЁ (и EDIT, и постройки)
; 2 = работают ТОЛЬКО постройки (EDIT выключен)
switcher := 1

; === НАСТРОЙКА КЛАВИШ ===
EDIT  := "E"
WALL  := "Q"
FLOOR := "X"
RAMP  := "V"
CONE  := "CTRL"

; Привязка EDIT (работает в режимах 0 и 1)
if (switcher = 0 || switcher = 1) {
    Hotkey, ~*%EDIT%, PressZero
}

; Привязка построек (работают в режимах 1 и 2)
if (switcher = 1 || switcher = 2) {
    Hotkey, ~*%WALL%, PressZero
    Hotkey, ~*%FLOOR%, PressZero
    Hotkey, ~*%RAMP%, PressZero
    Hotkey, ~*%CONE%, PressZero
}
return

; === ОБЩАЯ ЛОГИКА ===
PressZero:
    triggerKey := SubStr(A_ThisHotkey, 3)
    
    ; Если нажата не сама клавиша EDIT, проверяем, не зажата ли EDIT прямо сейчас.
    ; Если EDIT зажата (логически или физически), макрос для постройки не сработает.
    if (triggerKey != EDIT) {
        if (GetKeyState(EDIT, "P") || GetKeyState(EDIT)) {
            return
        }
    }
    
    Random, delay, 1.5, 3.5
    PreciseSleep(delay)
    
    SendInput, {Blind}{0 Down}
    KeyWait, %triggerKey%
    SendInput, {Blind}{0 Up}
return

; Общая пауза всего скрипта
End::
    Suspend, Toggle
return

; === ВЫСОКОТОЧНЫЙ ТАЙМЕР ===
PreciseSleep(ms) {
    static freq := 0
    if !freq
        DllCall("QueryPerformanceFrequency", "Int64*", freq)
    DllCall("QueryPerformanceCounter", "Int64*", start)
    target := start + (ms / 1000.0) * freq
    Loop {
        DllCall("QueryPerformanceCounter", "Int64*", curr)
        if (curr >= target)
            break
        if (target - curr > freq * 0.002)
            DllCall("Sleep", "UInt", 1)
    }
}
