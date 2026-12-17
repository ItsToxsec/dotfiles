---@module 'hl'
hl.window_rule({
    name = "brave-workspace",
    match = {
        class = "brave-browser",
    },
    workspace = "1",
})
hl.window_rule({
    name = "terminator-workspace",
    match = {
        class = "terminator",
    },
    workspace = "2",
})
hl.on("hyprland.start", function()
    hl.exec_cmd("lxqt-policykit-agent")
    hl.exec_cmd("systemctl --user start sunshine.service")
    hl.exec_cmd([[
        case "$(hostname)" in
            nixosPC)
                exec hypridle -c "$HOME/.config/hypr/idle/desktop.conf" >> "$HOME/hypridle.log" 2>&1
                ;;
            nixosLaptop)
                exec hypridle -c "$HOME/.config/hypr/idle/laptop.conf" >> "$HOME/hypridle.log" 2>&1
                ;;
            *)
                exec hypridle -c "$HOME/.config/hypr/idle/desktop.conf" >> "$HOME/hypridle.log" 2>&1
                ;;
        esac
    ]])
    hl.exec_cmd("brave")
    hl.exec_cmd("terminator")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mouseless")
end)

hl.on("config.reloaded", function()
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme Adwaita")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
    hl.exec_cmd("hyprshade auto")
    hl.exec_cmd("pkill waybar; sleep 1; exec waybar")
end)
