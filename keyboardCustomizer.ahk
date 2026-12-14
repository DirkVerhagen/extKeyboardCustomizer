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
leftHandler(pressed) {
    if (!pressed)
        flyOut("YOU RELEASED THE LEFT", , "top")
    else {
        ; flyOut("YOU PRESSED THE LEFT", , "bottom")
        ; code that will fire on every keypress (so multiple times when holding)
    }
}

escHandler(n) {
    switch n {
        case 1:
            Send("{Esc}")
        default:
            flyOut("Ending Macro Keyboard script", , , 2)
            SetTimer(ExitApp, -1000)
    }
}

;; #HOTIF Section used by ONLY the macro keyboard
#HotIf macroKeyboardCM.IsActive
Right:: flyOut("YOU ARE ABSOLUTELY RIGHT")

;; #HOTIF Section used by any keyboard EXCEPT the macro keyboard
#HotIf !macroKeyboardCM.IsActive
Right:: flyOut("BUT YOU ARE ALSO RIGHT", , , 2)

;; #HOTIF Section used by ALL keyboards (put AutoHotInterception subscriptions here)
#HotIf
AHI.SubscribeKey(keyboardId, 331, true, leftHandler)
Esc:: HandleTap("Esc", escHandler)