-- Hyprland session (Hyprland 0.55+ Lua config)

local mod = "SUPER"

-- The Surface panel at 150% has a fractional logical height. Allow that scale.
hl.config({ debug = { disable_scale_checks = true } })

-- Preserve the dock layout and the built-in panel's logical scale.
hl.monitor({ output = "desc:Dell Inc. DELL U2414H R9F1P47R1FNL", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "desc:HP Inc. HP 27mq CNC3091QWK", mode = "2560x1440@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "2400x1600@60", position = "4480x0", scale = 1.5 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Let elogind suspend an undocked laptop. Fold the internal output only
-- when another output is active, so closing the lid never removes the last one.
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd([[hyprctl -j monitors | jq -e 'any(.[]; .name != "eDP-1")' >/dev/null && hyprctl eval 'hl.monitor({output="eDP-1",disabled=true})']]), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd([[hyprctl eval 'hl.monitor({output="eDP-1",mode="2400x1600@60",position="4480x0",scale=1.5})']]), { locked = true })

-- Pond's locker: dedicated PAM service (modules/desktop-hyprland.nix).
hl.env("POND_PAM_SERVICE", "pond-lock")

-- Core options
hl.config({
  cursor = {
    no_hardware_cursors = 2, -- automatic on the Surface graphics stack
  },
  general = {
    gaps_in = 6,
    gaps_out = 12,
    -- Japandi hairline: 1px, near-invisible. The pane is defined by its
    -- glass + shadow, not its outline; focus reads from the azure glow below.
    border_size = 1,
    ["col.active_border"] = "rgba(f4f7fc50)",
    ["col.inactive_border"] = "rgba(f4f7fc0d)",
    layout = "dwindle",
    allow_tearing = false,
    resize_on_border = true,
  },
  dwindle = {
    -- `pseudotile` is no longer a dwindle config option in 0.55 — it's a
    -- per-window state via the `pseudo` dispatcher (bound to SUPER+P below).
    preserve_split = true,
  },
  binds = {
    scroll_event_delay = 0, -- no artificial latency on scroll binds
  },
  -- Glassy blur + rounding + soft shadows + glow
  decoration = {
    rounding = 14,
    rounding_power = 2.500000, -- subtle squircle — smoother corner flow than pure circle
    -- Opacity strategy: globals stay 1.0; translucency is granted per-app via
    -- window rules below (the terminal is the only glass pane by default).
    active_opacity = 1.0,
    inactive_opacity = 0.95,
    fullscreen_opacity = 1.0,
    dim_inactive = true,
    dim_strength = 0.08, -- carries more focus signal now that borders are hairlines
    blur = {
      enabled = true,
      -- Numbers carried over from the gentoo dotfiles' mango/scenefx
      -- block (config/mango/config.conf), where the glass idiom was
      -- worked out against a real wallpaper and the findings written
      -- down. Two of them are load-bearing:
      --
      --   brightness BELOW 1.0 darkens the backdrop toward invisibility.
      --   At 0.86 there it pulled the blurred wallpaper down ~40%, which
      --   was most of why the glass could not be seen. Above 1.0 lifts.
      --
      --   radius is what makes a surface read as glass rather than grey
      --   paint. At 26 the desktop looked solid; 14 kept enough shape
      --   to see through.
      --
      -- Now driven by lib/auseklis.nix (blur.*): one extra pass at a
      -- slightly smaller size is the Auseklis frost: heavier diffusion
      -- with the same shape, and the tint floor keeps text legible.
      size = 12,
      passes = 3, -- was 5; lowered 2026-11-22 for Iris Xe driving 3 monitors (120Hz internal)
      new_optimizations = true,
      xray = true, -- biggest NVIDIA perf lever: blur samples the wallpaper, not stacked windows
      ignore_opacity = true,
      noise = 0.055000, -- coarser grain = the diffusion through the frost
      contrast = 0.940000,
      brightness = 1.120000,
      -- The one value without a 1:1 mapping: scenefx takes a saturation
      -- multiplier (1.7 there), Hyprland takes a 0–1 vibrancy. 0.5 was
      -- the eyeball equivalent; Auseklis runs it at 0.7 for the heavier
      -- frost. Tune it first if the backdrop reads too grey or too lurid.
      vibrancy = 0.700000,
      vibrancy_darkness = 0.0,
      popups = true, -- blurred right-click menus
      popups_ignorealpha = 0.2,
      special = false, -- expensive; scratchpad gets opacity instead
    },
    shadow = {
      enabled = true,
      range = 20, -- big radius, fast falloff = "lifted pane"
      render_power = 4,
      color = "rgba(00000033)", -- heavy shadow kills glass; keep it soft
      color_inactive = "rgba(0000001a)",
      offset = { 0, 4 }, -- light from above
    },
    -- Inner glow (new in 0.55): light-through-glass edge on the active pane.
    -- With the border reduced to a hairline this IS the focus indicator,
    -- so it breathes a little wider/brighter than before.
    glow = {
      enabled = true,
      range = 12,
      render_power = 3,
      color = "rgba(3b6bff30)", -- soft azure halo
      color_inactive = "rgba(00000000)",
    },
  },
  animations = {
    enabled = true,
  },
  input = {
    kb_layout = "us",
    -- kb_options = "caps:escape", -- opt-in: uncomment to map CapsLock→Esc (vim hands)
    repeat_delay = 250,
    repeat_rate = 40, -- snappy held-key repeat for vim motions
    accel_profile = "flat", -- desktop mouse: no accel
    follow_mouse = 1,
    sensitivity = 0,
    touchpad = {
      natural_scroll = true,
      tap_to_click = true, -- 0.55 lua name (was `tap-to-click` in hyprlang)
    },
  },
  gestures = {
    workspace_swipe_distance = 300,
  },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    focus_on_activate = true,
    -- Wake directly on input even if the idle daemon misses a resume.
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
    -- `vfr` moved to debug.vfr in newer versions and defaults to true; dropped.
  },
  xwayland = {
    force_zero_scaling = true, -- no blurry XWayland on scaled outputs
  },
  ecosystem = {
    no_update_news = true,
  },
})

-- Animation curves + tree
-- Philosophy: decel-heavy In, fast-linear Out, In > Out asymmetry, spring for
-- windows, nothing over 4.5ds. (1ds = 100ms)
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 },  { 0.1, 1 }    } }) -- MD3 decel (scratchpad drop-in)
hl.curve("menuDecel",       { type = "bezier", points = { { 0.1, 1 },     { 0, 1 }      } }) -- instant-feel layer fades
hl.curve("menuAccel",       { type = "bezier", points = { { 0.52, 0.03 }, { 0.72, 0.08 } } }) -- layer exit
hl.curve("almostLinear",    { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 }   } }) -- upstream fade default
-- House easing tokens (reveal / snap / stage).
hl.curve("easeReveal", { type = "bezier", points = { { 0.19, 1 },    { 0.22, 1 }  } }) -- --ease-reveal: aggressive expo-like decel
hl.curve("easeSnap",   { type = "bezier", points = { { 0.65, 0.05 }, { 0, 1 }     } }) -- --ease-snap: late accel, hard settle
hl.curve("easeStage",  { type = "bezier", points = { { 0.77, 0 },    { 0.175, 1 } } }) -- --ease-stage: deliberate in-out
-- Upstream default spring, near-critically damped.
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "windows",     enabled = true, speed = 3.5, spring = "easy" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3,   bezier = "easeReveal", style = "popin 85%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 1.8, bezier = "almostLinear", style = "popin 90%" }) -- close gets out of the way
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3,   bezier = "easeSnap",   style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 3,   bezier = "easeReveal" })
hl.animation({ leaf = "fade",        enabled = true, speed = 2,   bezier = "almostLinear" })
hl.animation({ leaf = "fadeIn",      enabled = true, speed = 1.7, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",     enabled = true, speed = 1.5, bezier = "almostLinear" })
hl.animation({ leaf = "fadeDim",     enabled = true, speed = 2,   bezier = "almostLinear" })
-- Layers: bar / fuzzel / swaync / swayosd get real entrances instead of defaults.
hl.animation({ leaf = "layersIn",      enabled = true, speed = 2.5, bezier = "easeReveal", style = "popin 93%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.6, bezier = "menuAccel",       style = "popin 94%" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.6, bezier = "menuDecel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.8, bezier = "menuAccel" })
-- Workspaces: the site's "stage transition" in-out — deliberate, cinematic slide.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "easeStage", style = "slide" })
-- Scratchpad drop-in/out (see SUPER+grave below).
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 2.8, bezier = "emphasizedDecel", style = "slidefadevert 15%" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.5, bezier = "menuAccel",       style = "slidefadevert 15%" })
-- NOTE: never add `borderangle` with style="loop" — it forces full-refresh-rate
-- rendering permanently (~2x idle power on NVIDIA).

-- Touchpad gesture: 3-finger horizontal swipe switches workspace
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Layer rules: frost the bar / launcher / notifications / OSD
-- ignore_alpha must sit below each surface's tint or Hyprland skips the blur
-- entirely (a 0.42 frost card under a 0.5 threshold renders as flat
-- tint), and above zero so transparent gaps don't haze. Glass surfaces
-- take auseklis.glass.blurThreshold, which sits under the tint floor.
hl.layer_rule({ match = { namespace = "^pond-" }, no_anim = true })
hl.layer_rule({ match = { namespace = "^pond-((sidebar|volume|brightness|keyboard)$|calendar-)" }, blur = true, ignore_alpha = 0.2, xray = false })
hl.layer_rule({ match = { namespace = "^vicinae$" }, blur = true, ignore_alpha = 0.2, xray = false })

-- Window rules
-- The terminal is the glass centerpiece. Ghostty owns its background alpha
-- (home/ghostty.nix) so glyphs stay fully opaque over the frost; this rule
-- only adds the inactive dim step on top.
hl.window_rule({ match = { class = "^(com.mitchellh.ghostty)$" }, opacity = "1.0 0.94" })
-- Content surfaces: opaque + unblurred (readability + perf; no video shimmer).
hl.window_rule({ match = { class = "^(firefox|chromium|zen|Brave-browser)$" }, opacity = "1.0 override 1.0 override" })
hl.window_rule({ match = { class = "^(mpv|vlc|imv)$" }, opaque = true, no_blur = true })
-- Video shouldn't lock the screen mid-movie (hypridle fires at 300s otherwise).
hl.window_rule({ match = { class = "^(mpv|vlc)$" }, idle_inhibit = "always" })
hl.window_rule({ match = { fullscreen = true }, idle_inhibit = "fullscreen" })
-- Floats get deterministic geometry. Keep BOTH pavucontrol class patterns until
-- `hyprctl clients` confirms which one the packaged build reports.
hl.window_rule({ match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol)$" }, float = true, size = "900 600", center = true })
hl.window_rule({ match = { class = "^(TUI.float)$" }, float = true, size = "1100 700", center = true })
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, float = true })
hl.window_rule({ match = { title = "^(Open File|Save File|File Upload)" }, float = true, center = true })
-- XWayland legacy junk: no shadow artifacts on undecorated floats.
hl.window_rule({ match = { xwayland = true, float = true }, no_shadow = true })
-- Scratchpad: slightly translucent so it reads as an overlay.
hl.window_rule({ match = { workspace = "special:scratch" }, opacity = "0.92 0.92" })
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Keybinds
-- Programs
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("ghostty"), { description = "Terminal" })
-- canonical tmux session ("work"), same bind as the niri session
hl.bind(mod .. " + ALT + RETURN", hl.dsp.exec_cmd("ghostty -e fish -c 'tmux attach; or tmux new -s work'"), { description = "Terminal in tmux session work" })
hl.bind(mod .. " + SPACE",  hl.dsp.exec_cmd("pond-session launcher toggle"), { description = "App launcher" })
hl.bind(mod .. " + V",      hl.dsp.exec_cmd([[pond-session launcher deeplink "vicinae://launch/clipboard/history?toggle=true"]]), { description = "Clipboard history" })
hl.bind(mod .. " + slash",       hl.dsp.exec_cmd("auseklis-keys"), { description = "Keybinding cheatsheet" })
hl.bind(mod .. " + O",           hl.dsp.exec_cmd("auseklis-project"), { description = "Open a project" })
hl.bind(mod .. " + SHIFT + A",   hl.dsp.exec_cmd("auseklis-agents menu"), { description = "Agent switcher" })
hl.bind(mod .. " + SHIFT + slash", hl.dsp.exec_cmd("pond-shell ipc call manual open"), { description = "Pond manual" })

-- Screenshots (grimblast adds --freeze: the screen stops while you aim)
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd([[grimblast --freeze save area - | satty -f - --output-filename ~/Pictures/Screenshots/satty-$(date +%Y%m%d-%H%M%S).png]]), { description = "Screenshot area → annotate" })
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd("grimblast --freeze copy output"), { description = "Screenshot monitor → clipboard" })
hl.bind("Print",               hl.dsp.exec_cmd([[grimblast save output ~/Pictures/Screenshots/$(date +%Y%m%d-%H%M%S).png]]), { description = "Screenshot monitor → ~/Pictures/Screenshots" })

-- Color picker → clipboard
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"), { description = "Color picker → clipboard" })

-- Window management
hl.bind(mod .. " + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mod .. " + W", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mod .. " + F",         hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Maximize (keeps gaps and bar)" })
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "Fullscreen" })
hl.bind(mod .. " + T", hl.dsp.window.float(), { description = "Toggle floating" })
hl.bind(mod .. " + C", hl.dsp.window.center(), { description = "Center window" })
hl.bind(mod .. " + P", hl.dsp.window.pseudo(), { description = "Pseudo-tile" })
hl.bind(mod .. " + S",       hl.dsp.exec_cmd("pond-shell ipc call screenshot capture area"), { description = "Screenshot area" })
hl.bind(mod .. " + ALT + S", hl.dsp.layout("togglesplit"), { description = "Toggle split direction (dwindle)" })

-- Scratchpad (special workspace) — drops in with slidefadevert; keep a
-- persistent ghostty+tmux session here.
hl.bind(mod .. " + grave",         hl.dsp.workspace.toggle_special({ name = "scratch" }), { description = "Scratchpad" })
hl.bind(mod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratch", follow = false }), { description = "Send window to scratchpad" })

-- Vim + arrow focus
hl.bind(mod .. " + H", hl.dsp.focus({ direction = "l" }), { description = "Focus left" })
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "d" }), { description = "Focus down" })
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "u" }), { description = "Focus up" })
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "r" }), { description = "Focus right" })
hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "l" }), { description = "Focus left" })
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "d" }), { description = "Focus down" })
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "u" }), { description = "Focus up" })
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "r" }), { description = "Focus right" })

-- Vim + arrow move
hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }), { description = "Move window left" })
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }), { description = "Move window down" })
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }), { description = "Move window up" })
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }), { description = "Move window right" })
hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "l" }), { description = "Move window left" })
hl.bind(mod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "d" }), { description = "Move window down" })
hl.bind(mod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "u" }), { description = "Move window up" })
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }), { description = "Move window right" })

-- Resize: numeric pixel deltas (x/y).
hl.bind(mod .. " + minus", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { description = "Narrow window" })
hl.bind(mod .. " + equal", hl.dsp.window.resize({ x = 100,  y = 0, relative = true }), { description = "Widen window" })

-- tmux prefix mode: SUPER+A ≈ C-a (mirrors home/tmux.nix)
-- One-shot like tmux: each action drops back to the root keymap.
-- Resize (SHIFT+HJKL) repeats and stays in the mode, like tmux `bind -r`;
-- catchall swallows unknown keys and exits, so a mistyped prefix command
-- never leaks into the focused app. Waybar shows the mode while active.
local function oneshot(...)
  local ds = { ... }
  return function()
    for _, d in ipairs(ds) do hl.dispatch(d) end
    hl.dispatch(hl.dsp.submap("reset"))
  end
end
hl.define_submap("tmux", function()
  -- prefix | / - : preselect the dwindle direction, spawn the terminal there
  hl.bind("backslash",         oneshot(hl.dsp.layout("preselect r"), hl.dsp.exec_cmd("ghostty")), { description = "Split right (new terminal)" })
  hl.bind("SHIFT + backslash", oneshot(hl.dsp.layout("preselect r"), hl.dsp.exec_cmd("ghostty")), { description = "Split right (new terminal)" })
  hl.bind("minus",             oneshot(hl.dsp.layout("preselect d"), hl.dsp.exec_cmd("ghostty")), { description = "Split down (new terminal)" })
  -- prefix c : new "window" → first empty workspace + terminal
  hl.bind("C", oneshot(hl.dsp.focus({ workspace = "empty" }), hl.dsp.exec_cmd("ghostty")), { description = "New workspace with a terminal" })
  -- prefix hjkl : pane navigation
  hl.bind("H", oneshot(hl.dsp.focus({ direction = "l" })), { description = "Focus left" })
  hl.bind("J", oneshot(hl.dsp.focus({ direction = "d" })), { description = "Focus down" })
  hl.bind("K", oneshot(hl.dsp.focus({ direction = "u" })), { description = "Focus up" })
  hl.bind("L", oneshot(hl.dsp.focus({ direction = "r" })), { description = "Focus right" })
  -- prefix HJKL : repeatable resize (stays in the mode; ESC to leave)
  hl.bind("SHIFT + H", hl.dsp.window.resize({ x = -80, y = 0,   relative = true }), { description = "Shrink width (repeats)", repeating = true })
  hl.bind("SHIFT + J", hl.dsp.window.resize({ x = 0,   y = 80,  relative = true }), { description = "Grow height (repeats)", repeating = true })
  hl.bind("SHIFT + K", hl.dsp.window.resize({ x = 0,   y = -80, relative = true }), { description = "Shrink height (repeats)", repeating = true })
  hl.bind("SHIFT + L", hl.dsp.window.resize({ x = 80,  y = 0,   relative = true }), { description = "Grow width (repeats)", repeating = true })
  -- prefix z / x : zoom pane, kill pane
  hl.bind("Z", oneshot(hl.dsp.window.fullscreen({ mode = "maximized" })), { description = "Zoom window" })
  hl.bind("X", oneshot(hl.dsp.window.close()), { description = "Close window" })
  -- prefix n / p : next / previous "window" (workspace)
  hl.bind("N", oneshot(hl.dsp.focus({ workspace = "e+1" })), { description = "Next workspace" })
  hl.bind("P", oneshot(hl.dsp.focus({ workspace = "e-1" })), { description = "Previous workspace" })
  -- prefix 1-9,0 : jump to workspace N (tmux select-window parity)
  for i = 1, 10 do
    local key = (i == 10) and "0" or tostring(i)
    hl.bind(key, oneshot(hl.dsp.focus({ workspace = i })), { description = "Workspace " .. i })
  end
  hl.bind("ESCAPE", hl.dsp.submap("reset"), { description = "Leave tmux mode" })
  hl.bind("catchall", hl.dsp.submap("reset"), { description = "Leave tmux mode" })
end)
hl.bind(mod .. " + A", hl.dsp.submap("tmux"), { description = "tmux mode (prefix)" })

-- Workspaces 1-10 as numbered in Pond's sidebar (focus + move-window-to)
for i = 1, 10 do
  local key = (i == 10) and "0" or tostring(i)
  hl.bind(mod .. " + " .. key,         hl.dsp.exec_cmd("pond-shell ipc call workspaces focus " .. i), { description = "Workspace " .. i })
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.exec_cmd("pond-shell ipc call workspaces moveWindow " .. i), { description = "Move window to workspace " .. i })
end
hl.bind(mod .. " + TAB",         hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mod .. " + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- Notifications (pond)
hl.bind(mod .. " + N",             hl.dsp.exec_cmd("pond-shell ipc call sidebar toggle"), { description = "Sidebar (notifications)" })
hl.bind(mod .. " + comma",         hl.dsp.exec_cmd("pond-shell ipc call settings toggle"), { description = "Settings" })
hl.bind(mod .. " + SHIFT + comma", hl.dsp.exec_cmd("pond-shell ipc call settings open display"), { description = "Display settings" })

-- Control panels
-- CTRL+A is the full mixer; CTRL+S is the quick output picker (three
-- outputs are in regular rotation, so switching shouldn't need a GUI).
hl.bind(mod .. " + CTRL + A", hl.dsp.exec_cmd("pavucontrol"), { description = "Audio mixer" })
hl.bind(mod .. " + CTRL + S", hl.dsp.exec_cmd("hypr-audio-sink"), { description = "Audio output picker" })
hl.bind(mod .. " + CTRL + B", hl.dsp.exec_cmd("blueman-manager"), { description = "Bluetooth" })
hl.bind(mod .. " + CTRL + T", hl.dsp.exec_cmd("ghostty -e btop"), { description = "System monitor" })
hl.bind(mod .. " + CTRL + D", hl.dsp.exec_cmd("ghostty -e btop"), { description = "Resource dashboard" })

-- Utilities
hl.bind(mod .. " + CTRL + L",  hl.dsp.exec_cmd("pond-session lock"), { description = "Lock screen", locked = true })
hl.bind(mod .. " + SHIFT + X", hl.dsp.exec_cmd("pond-shell ipc call settings toggle"), { description = "Power menu (settings)" })
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd("pond-shell ipc call settings open appearance"), { description = "Wallpaper and appearance" })
hl.bind(mod .. " + SHIFT + SPACE", hl.dsp.exec_cmd("pond-session restart-shell"), { description = "Restart the shell" })
hl.bind(mod .. " + B", hl.dsp.exec_cmd("pond-shell ipc call sidebar toggle"), { description = "Show/hide the sidebar" })
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"), { description = "Reload Hyprland" })
hl.bind(mod .. " + CTRL + N",  hl.dsp.exec_cmd("hypr-night-toggle"), { description = "Night light" })
hl.bind(mod .. " + ALT + R",   hl.dsp.exec_cmd("hypr-record"), { description = "Record focused monitor → ~/Videos/Recordings" })
-- The laptop's local dictation helper owns the model and microphone.
hl.bind(mod .. " + ALT + L", hl.dsp.exec_cmd("~/.local/bin/toggle-dictation.sh"), { description = "Dictation (offline)" })
hl.bind(mod .. " + ALT + SHIFT + L", hl.dsp.exec_cmd("~/.local/bin/toggle-dictation-live.sh"), { description = "Dictation (live)" })

-- Session
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit(), { description = "Exit Hyprland" })

-- Repeating volume/brightness (Pond draws the OSD)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pond-shell ipc call volume increase"), { description = "Volume up", repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pond-shell ipc call volume decrease"), { description = "Volume down", repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("pond-shell ipc call brightness increase"), { description = "Brightness up", repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("pond-shell ipc call brightness decrease"), { description = "Brightness down", repeating = true, locked = true })

-- Locked binds (work while the lock screen is active)
hl.bind("XF86AudioMute",    hl.dsp.exec_cmd("pond-shell ipc call volume muteOutput"), { description = "Mute", locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pond-shell ipc call volume muteInput"),  { description = "Mute mic", locked = true })
hl.bind("XF86AudioPlay",    hl.dsp.exec_cmd("pond-shell ipc call media playPause"), { description = "Play/pause", locked = true })
hl.bind("XF86AudioPause",   hl.dsp.exec_cmd("pond-shell ipc call media playPause"), { description = "Play/pause", locked = true })
hl.bind("XF86AudioNext",    hl.dsp.exec_cmd("pond-shell ipc call media next"),      { description = "Next track", locked = true })
hl.bind("XF86AudioPrev",    hl.dsp.exec_cmd("pond-shell ipc call media previous"),  { description = "Previous track", locked = true })

-- Mouse drag/resize
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { description = "Drag window", mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { description = "Resize window", mouse = true })

-- OpenRC login environment and session-owned desktop services.
hl.on("hyprland.start", function()
  hl.exec_cmd("setsid ~/.config/hypr/session-autostart")
end)

-- Stop this session's Pond shell, launcher and locker on a clean exit.
hl.on("hyprland.shutdown", function() hl.exec_cmd("pond-session stop") end)
