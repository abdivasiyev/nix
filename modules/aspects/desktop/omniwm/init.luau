--!strict
local wm = omniwm
local mod = "Left Command+Control+"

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

wm.keymap.set(mod .. "Option+H", wm.cmd.focusMonitor("prev"))
wm.keymap.set(mod .. "Option+L", wm.cmd.focusMonitor("next"))
wm.keymap.set(mod .. "Option+Shift+H", wm.cmd.moveToMonitor("left"))
wm.keymap.set(mod .. "Option+Shift+L", wm.cmd.moveToMonitor("right"))

wm.keymap.set(mod .. "Comma", wm.cmd.consumeWindowIntoColumn())
wm.keymap.set(mod .. "Period", wm.cmd.expelWindowFromColumn())

wm.keymap.set(mod .. "R", wm.cmd.cycleSize("forward"))
wm.keymap.set(mod .. "F", wm.cmd.toggleFullscreen())
wm.keymap.set(mod .. "Shift+F", wm.cmd.toggleContainerFullPrimarySpan())
wm.keymap.set(mod .. "Minus", wm.cmd.setContainerPrimarySpan("-10%"))
wm.keymap.set(mod .. "Equal", wm.cmd.setContainerPrimarySpan("+10%"))
wm.keymap.set(mod .. "O", wm.cmd.toggleOverview())
wm.keymap.set(mod .. "M", wm.cmd.hiddenBar("panel"))

for n = 1, 9 do
    wm.keymap.set(mod .. n, wm.cmd.switchWorkspace(n))
    wm.keymap.set(mod .. "Shift+" .. n, wm.cmd.moveColumnToWorkspace(n))
end
