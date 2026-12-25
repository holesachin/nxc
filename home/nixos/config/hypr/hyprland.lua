
local MODZ = "SUPER"
local NIPC = "noctalia msg "

-- Shell-side vars (lua substitutes at bind time; sh sees literal path).
local VOLUME     = "~/.local/scripts/volume"
local ARCHVM     = "waypipe -n ssh sachin@192.168.122.78"
local HLAUNCH    = "~/.local/xbin/hlaunch"

-- MONITORS --

local MON1 = "eDP-1"
local MON2 = "HDMI-A-1"

hl.monitor({ output = MON1, mode = "1920x1080@144.0", position = "0x420", scale = 1.0 })
hl.monitor({ output = MON2, mode = "1920x1080@74.97", position = "1920x0", scale = 1.0, transform = 3 })

-- WORKSPACES --

-- Match .conf: ws1/2 eDP, ws3-5 HDMI.
hl.workspace_rule({ workspace = "1", monitor = MON1, default = true })
hl.workspace_rule({ workspace = "2", monitor = MON2 })
hl.workspace_rule({ workspace = "3", monitor = MON2, default = true })
hl.workspace_rule({ workspace = "4", monitor = MON2 })
hl.workspace_rule({ workspace = "5", monitor = MON2 })
hl.workspace_rule({ workspace = "special:lyr", on_created_empty = "" })
hl.workspace_rule({ workspace = "special:scratchpad", gaps_out = "21", border_size = 0 })

hl.layout.register("vertical", {
	recalculate = function(ctx)
		local n = #ctx.targets
		local ratios = ({
			[2] = { 0.3, 0.7 },
			[3] = { 0.2, 0.5, 0.3 },
		})[n] or {}

		local area, remaining = ctx.area, 1

		for i, target in ipairs(ctx.targets) do
			local weight = ratios[i] or 1 / n
			local ratio = weight / remaining

			if i == n then
				target:place(area)
			else
				target:place(ctx:split(area, "top", ratio))
				area = ctx:split(area, "bottom", 1 - ratio)
			end

			remaining = remaining - weight
		end
	end,
})

hl.workspace_rule({ workspace = "3", layout = "lua:vertical" })
hl.workspace_rule({ workspace = "4", layout = "lua:vertical" })

-- Launch scrcpy the first time the empty special:special workspace is created.
hl.on("workspace.created", function(ws)
	if ws.name == "special:special" and ws.is_empty then
		hl.exec_cmd("scrcpy --render-driver=opengles2")
	end
end)

-- ENVIRONMENT VARIABLES

-- AQ_DRM_DEVICES is set before startup by NixOS environment.sessionVariables.
hl.env("NIXOS_OZONE_WL",                  "1")
hl.env("XDG_CURRENT_DESKTOP",             "Hyprland")
hl.env("XDG_SESSION_TYPE",                "wayland")
hl.env("XDG_SESSION_DESKTOP",             "Hyprland")
hl.env("QT_QPA_PLATFORM",                 "wayland")
hl.env("QT_QPA_PLATFORMTHEME",            "qt5ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR",     "1")
hl.env("MOZ_ENABLE_WAYLAND",              "1")

-- LOOK AND FEEL

hl.config({
	general = {
		gaps_in     = 0,
		gaps_out    = 0,
		border_size = 1,
		col = {
			active_border   =  "#CAA9FA",
			inactive_border = "rgba(5D5D6BDF)",
		},
		layout = "master",
	},
})

hl.config({
	decoration = {
		rounding         = 0,
		active_opacity   = 1.0,
		inactive_opacity = 1.0,
		blur = { enabled = false },
		shadow = { enabled = false },
	},
	master = {
		mfact = 0.36
	},
})

hl.config({
	animations = { enabled = false },
})

hl.config({
	misc = {
		disable_hyprland_logo   = true,
		force_default_wallpaper = -1,
	},
})

hl.config({
	input = {
		kb_layout    = "us",
		follow_mouse = 1,
		sensitivity  = 0,
		touchpad = {
			natural_scroll = false,
		},
	},
})

hl.config({
	dwindle = {
		preserve_split = true,
	},
})

hl.config({
	master = {
		new_status = "master",
	},
})

-- AUTOSTART --

hl.on("hyprland.start", function()
	hl.exec_cmd("noctalia")
	hl.exec_cmd("handy --start-hidden")
end)

-- KEYBINDINGS --

-- Window management
hl.bind(MODZ .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(MODZ .. " + SHIFT + X", hl.dsp.window.kill())
hl.bind(MODZ .. " + SPACE",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(MODZ .. " + F",         hl.dsp.window.fullscreen())

-- Reload
hl.bind(MODZ .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Applications
hl.bind(MODZ .. " + RETURN", hl.dsp.exec_cmd(
  -- HLAUNCH .. [[ '^(ATx|Alacritty)$' '' 'alacritty --class Alacritty --title ATx -e tmux new -As nixos']]
  HLAUNCH .. [[ '^(ATx|Alacritty)$' '' 'alacritty --class Alacritty --title ATx -e tmux new -As nixos']]
))
hl.bind(MODZ .. " + SHIFT + W", hl.dsp.exec_cmd(HLAUNCH .. " zen"))
hl.bind(MODZ .. " + W",         hl.dsp.exec_cmd(HLAUNCH .. " brave-origin"))
hl.bind(MODZ .. " + N",         hl.dsp.exec_cmd(HLAUNCH .. " neovide"))
hl.bind(MODZ .. " + SHIFT + F", hl.dsp.exec_cmd(HLAUNCH .. " caja"))
hl.bind(MODZ .. " + C",         hl.dsp.exec_cmd("~/.local/scripts/zinput &"))

-- Handy push-to-talk
local function bind_press_hold(key, cmd)
	hl.bind(key, hl.dsp.exec_cmd(cmd))
	hl.bind(key, hl.dsp.exec_cmd(cmd), { release = true })
end

-- Handy push-to-talk
bind_press_hold("Pause", "handy --toggle-transcription --toggle-post-process")
hl.bind("SHIFT + Pause", hl.dsp.exec_cmd("handy --cancel")) -- Emergency cancel

-- Color picker
hl.bind(MODZ .. " + ALT + P", hl.dsp.exec_cmd("pkill hyprpicker || hyprpicker | wl-copy"), { release = true })

-- Noctalia
hl.bind(MODZ .. " + V",         hl.dsp.exec_cmd(NIPC .. "panel-toggle clipboard"), { release = true })
hl.bind(MODZ .. " + X",         hl.dsp.exec_cmd(NIPC .. "panel-toggle session"), { release = true })

-- Launcher (rofi)
hl.bind(MODZ .. " + D",         hl.dsp.exec_cmd("pkill rofi || rofi -show drun"), { release = true })
hl.bind(MODZ .. " + R",         hl.dsp.exec_cmd("pkill rofi || rofi -show run"),  { release = true })
hl.bind(MODZ .. " + B",             hl.dsp.exec_cmd("pkill rofi || rofi-bluetooth"), { release = true })
hl.bind(MODZ .. " + SHIFT + ALT + B", hl.dsp.exec_cmd("pkill waybar || waybar &"),   { release = true }) -- waybar moved (B taken)

hl.bind("ALT + D", hl.dsp.exec_cmd(ARCHVM .. " rofi -show drun"), { release = true })

-- Terminal apps
hl.bind(MODZ .. " + SHIFT + C", hl.dsp.exec_cmd("pkill ncmpcpp   || alacritty -t ' Music Player - ncmpcpp ' --class float -e ncmpcpp"))
hl.bind(MODZ .. " + SHIFT + A", hl.dsp.exec_cmd("pkill wiremix   || alacritty -t ' Audio Mixer - wiremix ' --class float -e wiremix"))
hl.bind(MODZ .. " + SHIFT + G", hl.dsp.exec_cmd("pkill glances   || alacritty -t ' Glances ' -e glances"))

-- Wallpaper
hl.bind(MODZ .. " + SHIFT + B", hl.dsp.exec_cmd("pkill swayimg || swayimg -rgw 1047x570 $HOME/pix/walls"))

-- Scratchpad
hl.bind(MODZ .. " + S",             hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(MODZ .. " + SHIFT + S",     hl.dsp.window.move({ workspace = "special:scratchpad" }))
hl.bind(MODZ .. " + SHIFT + RETURN", hl.dsp.workspace.toggle_special("special"))

-- Screenshot
hl.bind("Print",                    hl.dsp.exec_cmd("noctalia msg screenshot-fullscreen"))
hl.bind(MODZ .. " + Print",         hl.dsp.exec_cmd("noctalia msg screenshot-region"))
hl.bind(MODZ .. " + SHIFT + Print", hl.dsp.exec_cmd("noctalia msg screenshot-window"))
hl.bind(MODZ .. " + ALT + Print",   hl.dsp.exec_cmd("noctalia msg screenshot-annotate"))

-- Media: audio
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(VOLUME .. " inc"),  { locked = true, repeating = true })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(VOLUME .. " dec"),  { locked = true, repeating = true })
-- hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(VOLUME .. " mute"), { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(VOLUME .. "volume-up 1"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(VOLUME .. "volume-down 1"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(VOLUME .. "volume-mute"), { locked = true })

-- Media: music
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("mpc next"),   { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("mpc prev"),   { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("mpc toggle"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("mpc stop"),   { locked = true })

-- Media: brightness
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 1%-"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 1%+"), { locked = true, repeating = true })

-- Focus: arrows
hl.bind(MODZ .. " + left",  hl.dsp.focus({ direction = "left"  }))
hl.bind(MODZ .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(MODZ .. " + up",    hl.dsp.focus({ direction = "up"    }))
hl.bind(MODZ .. " + down",  hl.dsp.focus({ direction = "down"  }))

-- Focus: vim
hl.bind(MODZ .. " + H", hl.dsp.focus({ direction = "left"  }))
hl.bind(MODZ .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(MODZ .. " + K", hl.dsp.focus({ direction = "up"    }))
hl.bind(MODZ .. " + J", hl.dsp.focus({ direction = "down"  }))

-- Window move (Shift + dir)
hl.bind(MODZ .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left"  }))
hl.bind(MODZ .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(MODZ .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up"    }))
hl.bind(MODZ .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down"  }))
hl.bind(MODZ .. " + SHIFT + H",     hl.dsp.window.move({ direction = "left"  }))
hl.bind(MODZ .. " + SHIFT + L",     hl.dsp.window.move({ direction = "right" }))
hl.bind(MODZ .. " + SHIFT + K",     hl.dsp.window.move({ direction = "up"    }))
hl.bind(MODZ .. " + SHIFT + J",     hl.dsp.window.move({ direction = "down"  }))

-- Window resize (Ctrl + dir)  | x,y in px, relative
hl.bind(MODZ .. " + CTRL + left",  hl.dsp.window.resize({ x = -5, y = 0,  relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + right", hl.dsp.window.resize({ x =  5, y = 0,  relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + up",    hl.dsp.window.resize({ x =  0, y = -5, relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + down",  hl.dsp.window.resize({ x =  0, y =  5, relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + H",     hl.dsp.window.resize({ x = -1, y = 0,  relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + L",     hl.dsp.window.resize({ x =  1, y = 0,  relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + K",     hl.dsp.window.resize({ x =  0, y = -1, relative = true }), { repeating = true })
hl.bind(MODZ .. " + CTRL + J",     hl.dsp.window.resize({ x =  0, y =  1, relative = true }), { repeating = true })

-- Switch workspaces
hl.bind(MODZ .. " + TAB", hl.dsp.focus({ workspace = "previous" }))
for i = 1, 9 do
	hl.bind(MODZ .. " + " .. i,         hl.dsp.focus({ workspace = i }))
	hl.bind(MODZ .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- U/I/O/P → workspaces 3-6 (focus)
local uiop = { U = 3, I = 4, O = 5, P = 6 }
for k, ws in pairs(uiop) do
	hl.bind(MODZ .. " + " .. k,         hl.dsp.focus({ workspace = ws }))
	hl.bind(MODZ .. " + SHIFT + " .. k, hl.dsp.window.move({ workspace = ws }))
end

-- Mouse
hl.bind(MODZ .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(MODZ .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(MODZ .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(MODZ .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- WINDOW RULES --

-- Float by class
for _, cls in ipairs({
	"file_progress", "confirm", "dialog", "download", "notification", "error",
	"splash", "confirmreset", "Lxappearance", "Viewnior", "feh", "float",
	"portrait", "pavucontrol-qt", "pavucontrol", "file-roller",
}) do
	hl.window_rule({ name = "float-class-" .. cls, match = { class = cls }, float = true })
end

-- Float by title
hl.window_rule({ name = "float-open-file",    match = { title = "Open File"    }, float = true })
hl.window_rule({ name = "float-branchdialog", match = { title = "branchdialog" }, float = true })

-- Tile kitty
hl.window_rule({ name = "tile-kitty", match = { class = "^(kitty)$" }, tile = true })

-- Center feh
hl.window_rule({ name = "center-feh", match = { class = "feh" }, center = true })

-- Sized floats
hl.window_rule({ name = "size-float",            match = { class = "float"                              }, float = true, size = { 1115, 600 } })
hl.window_rule({ name = "size-portrait",         match = { class = "portrait"                           }, float = true, size = { 450,  600 } })
hl.window_rule({ name = "size-blueman",          match = { class = "^(.blueman-manager-wrapped)$"       }, float = true, size = { 1110, 600 } })
hl.window_rule({ name = "size-amberol-title",    match = { title = "^(Amberol)$"                        }, float = true, size = { 400,  650 } })
hl.window_rule({ name = "size-vol-ctrl",         match = { title = "^(Volume Control)$"                 }, float = true, size = { 800,  600 }, move = "75 44" })

-- Fullscreen
hl.window_rule({ name = "fs-wlogout-class", match = { class = "wlogout" }, fullscreen = true })
hl.window_rule({ name = "fs-wlogout-title", match = { title = "wlogout" }, fullscreen = true })

-- mpv: inhibit idle
hl.window_rule({ name = "mpv-idleinhibit", match = { class = "mpv" }, idle_inhibit = "focus" })

-- Float misc titles
hl.window_rule({ name = "float-media-viewer", match = { title = "^(Media viewer)$"        }, float = true })
hl.window_rule({ name = "float-pip",          match = { title = "^(Picture-in-Picture)$" }, float = true })
hl.window_rule({ name = "float-blueman-mgr",  match = { title = "^(Blueman Manager)$"    }, float = true })
hl.window_rule({ name = "float-nwg",          match = { title = "^(nwg-displays)$"       }, float = true })
hl.window_rule({ name = "float-amberol",      match = { title = "^(Amberol)$"            }, float = true })
hl.window_rule({ name = "float-ext",          match = { title = "^(Extension:)$"         }, float = true })

-- xwaylandvideobridge: hide
local xwvb = { class = "^(xwaylandvideobridge)$" }
hl.window_rule({ name = "xwvb-opacity",   match = xwvb, opacity = 0 })
hl.window_rule({ name = "xwvb-noanim",    match = xwvb, no_anim = true })
hl.window_rule({ name = "xwvb-nofocusin", match = xwvb, no_initial_focus = true })
hl.window_rule({ name = "xwvb-maxsize",   match = xwvb, max_size = { 1, 1 } })
hl.window_rule({ name = "xwvb-noblur",    match = xwvb, no_blur = true })
hl.window_rule({ name = "xwvb-nofocus",   match = xwvb, no_focus = true })



-- For Noctalia Color templates
require("noctalia").apply_theme()
