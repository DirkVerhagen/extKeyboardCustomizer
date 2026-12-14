/************************************************************************
 * @description Script where you can configure hotkeys from a specific keyboard so you can convert any keyboard to a macro keyboard (or switch to any other mode really)
 * This script does depend on AutoHotInterception being installed (see installation instructions at https://github.com/evilC/AutoHotInterception )
 * @author Dirk Verhagen
 * @date 2026/12/14
 * @version 0.0.1
 ***********************************************************************/
/**
 * Macro / Keypad
 * VID / PID:   0x27A7, 0x2501
 * Handle:      HID\VID_27A7&PID_2501&REV_0101&MI_00
 * 
 * Logitech Keyboard
 * VID / PID:   0x0000, 0x0000          (probably not useful, due to BT?)
 * Handle:      HID\{00001812-0000-1000-8000-00805f9b34fb}_Dev_VID&02046d_PID&b378_REV&0015&Col01
 * 
 * Work laptop internal keyboard
 * VID / PID:   0x0000, 0x0000          (guessing this means primary keyboard or smth)
 * Handle:      ACPI\VEN_DLLK&DEV_0A69  (nice)
 */
#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
#include "..\lib\AutoHotInterception.ahk"
#include "..\lib\personal\notifications.ahk"
#include "..\lib\personal\tapHandlers.ahk"

global AHI := AutoHotInterception()
global keyboardId := AHI.GetKeyboardId(0x27A7, 0x2501)
macroKeyboardCM := AHI.CreateContextManager(keyboardId)

;; FUNCTIONS
escHandler(n) {
    switch n {
        case 1:
            Send("{Esc}")
        default:
            flyOut("Ending Macro Keyboard script", , , 2)
            SetTimer(ExitApp, -1000)
    }
}
handleRight(n) {
    switch n {
        case 1:
            Send("#{Right}")
        case 2:
            Send("+#{Right}")

    }
}
handleLeft(n) {
    switch n {
        case 1:
            Send("#{Left}")
        case 2:
            Send("#+{Left}")

    }
}

;; #HOTIF Section used by ONLY the macro keyboard
#HotIf macroKeyboardCM.IsActive
Right:: HandleTap("Right", handleRight)
Left:: HandleTap("Left", handleLeft)
Up::#Up
Down::#Down

;; #HOTIF Section used by any keyboard EXCEPT the macro keyboard
#HotIf !macroKeyboardCM.IsActive

;; #HOTIF Section used by ALL keyboards (put AutoHotInterception subscriptions here)
#HotIf
Esc:: HandleTap("Esc", escHandler)