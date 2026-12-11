-- OmniShell: the bundled Default style in Gruvbox. Default already puts the
-- Apple and app menus, workspaces and scratchpads on the left, the window title
-- in the middle and the Focus Ribbon island on every display; only what differs
-- is set here.
return {
    profile = "default",
    profiles = {
        default = {
            theme = "gruvbox",
            -- Default's list plus input-source, for switching between four layouts.
            trailing = {
                "media",
                "notifications",
                "input-source",
                "volume",
                "wifi",
                "battery-details",
                "control-center",
                "system-stats",
                "clock",
            },
        },
    },
}
