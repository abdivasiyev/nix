--!strict
local settings: OmniWMSettings = {
    general = {
        ipcEnabled = true,
    },

    hotkeys = {},

    gaps = {
        size = 0,
        outer = { left = 0, right = 0, top = 0, bottom = 0 },
    },

    -- An enabled border keeps its width as a minimum gap around every window.
    borders = {
        enabled = true,
        width = 2,
        color = { red = 0.996, green = 0.502, blue = 0.098, alpha = 1 },
    },

    hiddenBar = {
        hiddenBundleIDs = {
            "pro.betterdisplay.BetterDisplay",
            "com.crystalidea.macsfancontrol",
            "dev.kdrag0n.MacVirt",
            "net.tunnelblick.tunnelblick",
            "com.fortinet.forticlient.macos.vpn",
            "com.jetbrains.toolbox",
            "com.bitwarden.desktop",
        },
    },

    island = {
        enabled = false,
    },

    windowSwitcher = {
        enabled = true,
    },

    gestures = {
        scrollEnabled = true,
        fingerCount = 3,
        workspaceSwipeEnabled = true,
        workspaceSwipeFingerCount = 3,
        workspaceSwipeAxis = "vertical",
        overviewGestureEnabled = true,
        overviewGestureFingerCount = 4,
    },
}

return settings
