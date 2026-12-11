--!strict
-- Niri bindings with Left Command as Mod. Only the left key is taken, so Right
-- Command keeps every app shortcut on these keys (Cmd+F, Cmd+, ...), and Emacs
-- keeps Control and Meta. Cmd+W already closes a window.
local wm = omniwm
local mod = "Left Command+"

wm.keymap.set(mod .. "Return", wm.act.launch({ "/usr/bin/open", "-na", "kitty" }))
wm.keymap.set(mod .. "D", wm.cmd.openCommandPalette("applications"))
wm.keymap.set(mod .. "B", wm.act.openApp("app.floorp.Floorp"))

wm.keymap.set(mod .. "H", wm.cmd.focus("left"))
wm.keymap.set(mod .. "J", wm.cmd.focusWindowOrWorkspaceDown())
wm.keymap.set(mod .. "K", wm.cmd.focusWindowOrWorkspaceUp())
wm.keymap.set(mod .. "L", wm.cmd.focus("right"))

wm.keymap.set(mod .. "Shift+H", wm.cmd.moveColumn("left"))
wm.keymap.set(mod .. "Shift+J", wm.cmd.moveWindowDownOrToWorkspaceDown())
wm.keymap.set(mod .. "Shift+K", wm.cmd.moveWindowUpOrToWorkspaceUp())
wm.keymap.set(mod .. "Shift+L", wm.cmd.moveColumn("right"))

wm.keymap.set(mod .. "Control+H", wm.cmd.focusMonitor("prev"))
wm.keymap.set(mod .. "Control+L", wm.cmd.focusMonitor("next"))
wm.keymap.set(mod .. "Control+Shift+H", wm.cmd.moveToMonitor("left"))
wm.keymap.set(mod .. "Control+Shift+L", wm.cmd.moveToMonitor("right"))

wm.keymap.set(mod .. "Comma", wm.cmd.consumeWindowIntoColumn())
wm.keymap.set(mod .. "Period", wm.cmd.expelWindowFromColumn())

wm.keymap.set(mod .. "R", wm.cmd.cycleSize("forward"))
wm.keymap.set(mod .. "F", wm.cmd.toggleContainerFullPrimarySpan())
wm.keymap.set(mod .. "Shift+F", wm.cmd.toggleFullscreen())
-- macOS's own Enter Full Screen chord, taken before apps see it, so it gives
-- OmniWM fullscreen instead of a native fullscreen Space.
wm.keymap.set("Control+Command+F", wm.cmd.toggleFullscreen())
wm.keymap.set(mod .. "Minus", wm.cmd.setContainerPrimarySpan("-10%"))
wm.keymap.set(mod .. "Equal", wm.cmd.setContainerPrimarySpan("+10%"))
wm.keymap.set(mod .. "O", wm.cmd.toggleOverview())

for n = 1, 9 do
    wm.keymap.set(mod .. "Control+" .. n, wm.cmd.switchWorkspace(n))
    wm.keymap.set(mod .. "Control+Shift+" .. n, wm.cmd.moveColumnToWorkspace(n))
end
