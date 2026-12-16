-- Hyprland config (Lua, Hyprland 0.55+). Linked live from ~/nixos/home/hypr/,
-- so edits apply on save (Hyprland reloads automatically), no rebuild needed.
-- Docs: https://wiki.hypr.land/configuring/
--
-- Cheat sheet (SUPER = Windows key):
--   SUPER + Return         terminal (foot)
--   SUPER + d              app launcher (fuzzel)
--   SUPER + q              close window
--   SUPER + h/j/k/l        move focus (vim keys)
--   SUPER + SHIFT + hjkl   move window
--   SUPER + CTRL + hjkl    resize window
--   SUPER + 1..9           go to workspace
--   SUPER + SHIFT + 1..9   send window to workspace
--   SUPER + Tab            previous workspace
--   SUPER + f              fullscreen      SUPER + m   maximize (keeps bar)
--   SUPER + space          toggle floating
--   SUPER + e              flip split direction
--   SUPER + s              scratchpad      SUPER + SHIFT + s  send window there
--   SUPER + v              clipboard history
--   SUPER + SHIFT + t      toggle light / dark theme
--   SUPER + Escape         lock screen
--   Print / SHIFT + Print  screenshot region / whole screen to clipboard
--   SUPER + SHIFT + e      log out

---- Monitors ----------------------------------------------------------------
-- `hyprctl monitors` lists names. Example for a fixed setup:
-- hl.monitor({ output = "DP-1", mode = "2560x1440@165", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

---- Programs ----------------------------------------------------------------
-- `uwsm app --` starts each app in its own systemd scope (clean session handling)
local terminal = "uwsm app -- foot"
local menu = "fuzzel --launch-prefix='uwsm app -- '"

---- Autostart ---------------------------------------------------------------
-- waybar, mako and hypridle start as systemd user services; only extras here.
hl.on("hyprland.start", function()
	hl.exec_cmd("uwsm app -- wl-paste --watch cliphist store")
end)

---- Look and feel -----------------------------------------------------------
-- Colors come from ~/.config/hypr/theme.lua, which Home Manager writes from
-- home/theme/palettes.nix. Fallback values in case it's missing.
local ok, theme = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/theme.lua")
if not ok then
	theme = { active = "4a5353", inactive = "b3b5b2", shadow = "4a5353", bg = "e5dfd3" }
end

hl.config({
	general = {
		gaps_in = 4,
		gaps_out = 8,
		border_size = 2,
		col = {
			active_border = "rgb(" .. theme.active .. ")",
			inactive_border = "rgb(" .. theme.inactive .. ")",
		},
		layout = "dwindle",
	},

	decoration = {
		rounding = 0,
		--shadow = { enabled = false },
		shadow = { enabled = true, range = 8, render_power = 2, color = "rgba(" .. theme.shadow .. "55)" },
		blur = { enabled = false },
	},

	animations = { enabled = false }, -- snappy; set true if you like motion

	dwindle = { preserve_split = true },

	misc = {
		force_default_wallpaper = 0,
		background_color = "rgb(" .. theme.bg .. ")", -- shown when there's no wallpaper
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},

	-- avoids an invisible or flickering cursor on NVIDIA
	cursor = { no_hardware_cursors = true },
})

---- Input -------------------------------------------------------------------
hl.config({
	input = {
		kb_layout = "us", -- CHANGE ME, e.g. "de", or "us,de" with kb_options "grp:alt_shift_toggle"
		kb_variant = "dvorak",
		kb_options = "caps:escape", -- Caps Lock acts as Escape (great for vim)
		repeat_delay = 250,
		repeat_rate = 40,
		follow_mouse = 1,
		sensitivity = 0,
		accel_profile = "flat",
	},
})

---- Keybinds ----------------------------------------------------------------
local mod = "alt"
local function bind(keys, action, opts)
	hl.bind(mod .. " + " .. keys, action, opts)
end

bind("Return", hl.dsp.exec_cmd(terminal))
bind("d", hl.dsp.exec_cmd(menu))
bind("q", hl.dsp.window.close())
bind("SHIFT + e", hl.dsp.exec_cmd("uwsm stop"))
bind("Escape", hl.dsp.exec_cmd("loginctl lock-session"))
bind("f", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("m", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("space", hl.dsp.window.float({ action = "toggle" }))
bind("e", hl.dsp.layout("togglesplit"))
bind("p", hl.dsp.window.pseudo())
bind("SHIFT + t", hl.dsp.exec_cmd("theme-toggle")) -- light <-> dark
bind("v", hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu | cliphist decode | wl-copy"))

-- vim-style focus / move / resize
local dirs = { h = "left", j = "down", k = "up", l = "right" }
local resize = { h = { -40, 0 }, j = { 0, 40 }, k = { 0, -40 }, l = { 40, 0 } }
for key, dir in pairs(dirs) do
	bind(key, hl.dsp.focus({ direction = dir }))
	bind("SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
	bind(
		"CTRL + " .. key,
		hl.dsp.window.resize({ x = resize[key][1], y = resize[key][2], relative = true }),
		{ repeating = true }
	)
end

-- workspaces 1..9
for i = 1, 9 do
	bind(tostring(i), hl.dsp.focus({ workspace = i }))
	bind("SHIFT + " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end
bind("Tab", hl.dsp.focus({ workspace = "previous" }))

-- scratchpad
bind("s", hl.dsp.workspace.toggle_special("scratch"))
bind("SHIFT + s", hl.dsp.window.move({ workspace = "special:scratch" }))

-- mouse: SUPER + left drag moves, SUPER + right drag resizes
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- screenshots
hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim - | wl-copy"))

-- media keys (also work on the lock screen)
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

---- Window rules ------------------------------------------------------------
hl.window_rule({
	name = "float-small-tools",
	match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|nm-connection-editor|.blueman-manager-wrapped)$" },
	float = true,
})

hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})
