hl.window_rule({
    name = "steam-workspace",
    match = {
        class = "steam",
    },
    workspace = "13",
})
hl.on("hyprland.start", function()
    hl.exec_cmd("steam")
end)