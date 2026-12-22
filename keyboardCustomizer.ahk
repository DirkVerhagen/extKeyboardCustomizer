/************************************************************************
 * @description Script where you can configure hotkeys from a specific keyboard so you can convert any keyboard to a macro keyboard (or switch to any other mode really)
 * This script does depend on AutoHotInterception being installed (see installation instructions at https://github.com/evilC/AutoHotInterception )
 * It uses taphandlers so in your JSON you can configure multiple actions for one hotkey in an array (see example JSON)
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
#include "..\lib\personal\converters.ahk"
#include "..\lib\personal\fileoperations.ahk"

; Initialize keyboard context manager
global AHI := AutoHotInterception()
global keyboardId := AHI.GetKeyboardId(0x27A7, 0x2501)
;global keyboardId := AHI.GetKeyboardIdFromHandle("HID\{00001812-0000-1000-8000-00805f9b34fb}_Dev_VID&02046d_PID&b378_REV&0015&Col01")
macroKeyboardCM := AHI.CreateContextManager(keyboardId)

; Read settings for keyboard from JSON
global settings := readJSON("settings.json")
global modes := MapToArray(settings["modes"])
global modeIndex := IndexOf(modes, "Window Management")
global keyBindings := settings["modes"][modes[modeIndex]]
global actions := Map(
    "alignLeft", alignLeft,
    "alignRight", alignRight,
    "alignUp", alignUp,
    "alignDown", alignDown,
    "shiftWindowMonitorRight", shiftWindowMonitorRight,
    "shiftWindowMonitorLeft", shiftWindowMonitorLeft
)
;; SUPPORTING FUNCTIONS
executeFunction(funcName, params*) {
    if Actions.Has(funcName) {
        return Actions[funcName](params*)
    }
    throw ValueError("Unknown action from JSON: " funcName)
}
;; FUNCTIONS PERFORMING CONFIGURABLE ACTIONS
alignLeft() {
    Send("#{Left}")
    return 1
}
alignRight() {
    Send("#{Right}")
    return 1
}
alignUp() {
    Send("#{Up}")
    return 1
}
alignDown() {
    Send("#{Down}")
    return 1
}
shiftWindowMonitorRight() {
    Send("#+{Right}")
    return 1
}
shiftWindowMonitorLeft() {
    Send("#+{Left}")
    return 1
}
;; KEYBOARD HANDLING FUNCTIONS
escHandler(n) {
    switch n {
        case 1:
            Send("{Esc}")
        default:
            flyOut("Ending Macro Keyboard script", , , 2)
            SetTimer(ExitApp, -1000)
    }
}
handleConfiguredHotkey(keyCode, n) {
    global keyBindings
    actions := []
    try
        actions := keyBindings[keyCode]
    catch
        errorFlyOut("No hotkey defined for key: [ " . keyCode . " ]")
    ; we could just run actions n instead of looking at the length
    ; but in this way we are guarded against multi-taps for single command keys
    if actions.Length == 1
        executeFunction(actions[1])
    else if actions.Length > 1 {
        executeFunction(actions[n])
    }
}

;; #HOTIF Section used by ONLY the macro keyboard
#HotIf macroKeyboardCM.IsActive
Right:: HandleTap("Generic", handleConfiguredHotkey.Bind("Right"))
Left:: HandleTap("Generic", handleConfiguredHotkey.Bind("Left"))
Up:: HandleTap("Generic", handleConfiguredHotkey.Bind("Up"))
Down:: HandleTap("Generic", handleConfiguredHotkey.Bind("Down"))
PgDn:: {
    global modeIndex
    global modes
    global keyBindings
    modeIndex := cycleArrayIndex(modes, modeIndex)
    keyBindings := settings["modes"][modes[modeIndex]]
    flyOut(arrayIndexToCarousselString(modeIndex, modes, "vertical"), flyOutduration_StatusUpdate, , 2)
}
PgUp:: {
    global modeIndex
    global modes
    global keyBindings
    modeIndex := cycleArrayIndex(modes, modeIndex, -1)
    keyBindings := settings["modes"][modes[modeIndex]]
    flyOut(arrayIndexToCarousselString(modeIndex, modes, "vertical"), flyOutduration_StatusUpdate, , 2)
}
Ins::^#Right
Del::^#Left
;; #HOTIF Section used by any keyboard EXCEPT the macro keyboard
#HotIf !macroKeyboardCM.IsActive

;; #HOTIF Section used by ALL keyboards (put AutoHotInterception subscriptions here)
#HotIf
Esc:: HandleTap("Esc", escHandler)