-- Hyprland Configuration (Lua) - v0.55+ syntax

local mainMod = "SUPER"

-- MONITORS
hl.monitor("eDP-1", "1920x1080@144.0", "1841x1093", "1.0")
hl.monitor("HDMI-A-1", "1920x1080@74.97", "1841x13", "1.0", { bitdepth = "10" })
hl.monitor("eDp-1", "disable")
hl.monitor("HDMI-1-A", "disable")

-- WORKSPACES
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "special:special", bordersize = 1, on_created_empty = "scrcpy --render-driver=opengles2" })
hl.workspace_rule({ workspace = "special:scratchpad", on_created_empty = "foot" })

-- ENVIRONMENT
hl.env {
	["WLR_NO_HARDWARE_CURSORS"] = "1",
	["NIXOS_OZONE_WL"] = "1",
	["XDG_CURRENT_DESKTOP"] = "Hyprland",
	["XDG_SESSION_TYPE"] = "wayland",
	["XDG_SESSION_DESKTOP"] = "Hyprland",
	["QT_QPA_PLATFORM"] = "wayland",
	["QT_QPA_PLATFORMTHEME"] = "qt5ct",
	["QT_WAYLAND_DISABLE_WINDOWDECORATION"] = "1",
	["QT_AUTO_SCREEN_SCALE_FACTOR"] = "1",
	["MOZ_ENABLE_WAYLAND"] = "1",
}

-- LOOK AND FEEL
hl.config {
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 2,
		col = {
			active_border = "rgba(AE88E3DF)",
			inactive_border = "rgba(5D5D6BDF)",
		},
		layout = "master",
	},

	decoration = {
		rounding = 0,
		active_opacity = 1,
		inactive_opacity = 1,
		blur = {
			enabled = false,
			size = 1,
			passes = 3,
			ignore_opacity = true,
			xray = false,
			new_optimizations = true,
		},
	},

	misc = {
		disable_hyprland_logo = true,
		force_default_wallpaper = 0,
	},

	input = {
		kb_layout = "us",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = false,
		},
	},

	dwindle = {
		pseudotile = true,
	},
}

-- ANIMATIONS
hl.animation({ leaf = "windows",    enabled = false, speed = 7, bezier = "default" })
hl.animation({ leaf = "windowsOut", enabled = false, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = false, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle",enabled = false, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = false, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = false, speed = 6, bezier = "default" })

-- AUTOSTART
hl.on("hyprland.start", function()
	hl.exec_cmd("blueman-applet")
	hl.exec_cmd("mpd")
	hl.exec_cmd("dunst")
	hl.exec_cmd("~/.local/scripts/rofi-polkit -theme ~/.config/rofi/config.rasi")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("pkill swaybg; swaybg --output eDP-1 --mode fit -i ~/.config/bg.png --output HDMI-A-1 --mode fit -i ~/.config/bg2.png")
end)

-- KEYBINDINGS
-- Window Management
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SPACE", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F", hl.dsp.fullscreen())

-- Reload
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Applications
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("$HYPRLAUNCH alacritty 1 \"alacritty --title ATx -e tmux new -As nixos\""))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("$HYPRLAUNCH zen 2"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("$HYPRLAUNCH qutebrowser 3"))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.exec_cmd("$HYPRLAUNCH caja"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("~/.local/scripts/zinput &"))

-- Color Picker
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd("pkill hyprpicker || hyprpicker | wl-copy"), { release = true })

-- Launcher
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("pkill rofi || rofi -show drun"), { release = true })
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("pkill rofi || cliphist list | rofi -dmenu -theme ~/.config/rofi/config.rasi -display-columns 2 | cliphist decode | wl-copy"), { release = true })
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("$HOME/.local/xbin/zinput"), { release = true })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("pkill waybar || waybar &"), { release = true })

-- Terminal Applications
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("pkill ncmpcpp || alacritty -t ' Music Player - ncmpcpp ' --class float -e ncmpcpp"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("pkill pulsemixer || alacritty -t ' Audio Mixer - pulsemixer ' --class float -e pulsemixer"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("pkill blt || alacritty -t ' Bluetooth ' --class portrait -e ~/.local/xbin/blt"))
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd("pkill glances || alacritty -t ' Glances ' -e glances"))

-- Wallpaper
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("pkill swayimg || swayimg -rgw 1047x570 $HOME/pix/walls"))

-- Scratchpad
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:scratchpad" }))
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("scratchpad"))

-- Screenshot
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m output -o $HOME/pix/shots -f shot:$(date +%I%N%d%m%Y).png"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("hyprshot -m region -o $HOME/pix/shots -f shot:$(date +%I%N%d%m%Y).png"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m window -o $HOME/pix/shots -f shot:$(date +%I%N%d%m%Y).png"))

-- Media Keys - Audio
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("$VOLUME inc"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("$VOLUME dec"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("$VOLUME mute"), { locked = true, repeating = true })

-- Media Keys - Music
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("mpc next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("mpc prev"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("mpc toggle"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("mpc stop"), { locked = true })

-- Media Keys - Brightness
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 1%-"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 1%+"), { locked = true, repeating = true })

-- Window Focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))
for i = 1, 9 do
	hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Mouse Keybinds
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- WINDOW RULES
hl.window_rule({ name = "float", match = { class = "file_progress" } })
hl.window_rule({ name = "float", match = { class = "confirm" } })
hl.window_rule({ name = "float", match = { class = "dialog" } })
hl.window_rule({ name = "float", match = { class = "download" } })
hl.window_rule({ name = "float", match = { class = "notification" } })
hl.window_rule({ name = "float", match = { class = "error" } })
hl.window_rule({ name = "float", match = { class = "splash" } })
hl.window_rule({ name = "float", match = { class = "confirmreset" } })
hl.window_rule({ name = "float", match = { title = "Open File" } })
hl.window_rule({ name = "float", match = { title = "branchdialog" } })
hl.window_rule({ name = "float", match = { class = "Lxappearance" } })
hl.window_rule({ name = "float", match = { class = "Viewnior" } })
hl.window_rule({ name = "float", match = { class = "feh" } })
hl.window_rule({ name = "float", match = { class = "float" } })
hl.window_rule({ name = "float", match = { class = "portrait" } })
hl.window_rule({ name = "float", match = { class = "pavucontrol-qt" } })
hl.window_rule({ name = "float", match = { class = "pavucontrol" } })
hl.window_rule({ name = "float", match = { class = "file-roller" } })

hl.window_rule({ name = "tile", match = { class = "^(kitty)$" } })
hl.window_rule({ name = "center", match = { class = "feh" } })

hl.window_rule({ name = "float", match = { class = "float" }, size = { 1115, 600 } })
hl.window_rule({ name = "float", match = { class = "portrait" }, size = { 450, 600 } })
hl.window_rule({ name = "float", match = { class = "^(.blueman-manager-wrapped)$" }, size = { 1110, 600 } })
hl.window_rule({ name = "float", match = { title = "^(Amberol)$" }, size = { 400, 650 } })
hl.window_rule({ name = "float", match = { title = "^(Volume Control)$" }, size = { 800, 600 } })
hl.window_rule({ name = "float", match = { title = "^(Volume Control)$" }, move = { 75, 44 } })

hl.window_rule({ name = "fullscreen", match = { class = "wlogout" } })
hl.window_rule({ name = "fullscreen", match = { title = "wlogout" } })
hl.window_rule({ name = "idleinhibit", match = { class = "mpv" } })

hl.window_rule({ name = "float", match = { title = "^(Media viewer)$" } })
hl.window_rule({ name = "float", match = { title = "^(Picture-in-Picture)$" } })
hl.window_rule({ name = "float", match = { title = "^(Blueman Manager)$" } })
hl.window_rule({ name = "float", match = { title = "^(nwg-displays)$" } })
hl.window_rule({ name = "float", match = { title = "^(Amberol)$" } })
hl.window_rule({ name = "float", match = { title = "^(Extension:)$" } })

hl.window_rule({ name = "opacity", match = { class = "^(xwaylandvideobridge)$" }, opacity = { 0, 0 } })
hl.window_rule({ name = "noanim", match = { class = "^(xwaylandvideobridge)$" } })
hl.window_rule({ name = "noinitialfocus", match = { class = "^(xwaylandvideobridge)$" } })
hl.window_rule({ name = "maxsize", match = { class = "^(xwaylandvideobridge)$" }, size = { 1, 1 } })
hl.window_rule({ name = "noblur", match = { class = "^(xwaylandvideobridge)$" } })
hl.window_rule({ name = "nofocus", match = { class = "^(xwaylandvideobridge)$" } })
