-- Ambxst owns its appearance, layer rules and keybindings.
local generated = os.getenv("HOME") .. "/.local/share/ambxst/hyprland.lua"
local profile = loadfile(generated)
if profile then
    profile()
else
    -- A fresh Ambxst profile generates its Lua file after the shell starts.
    hl.on("hyprland.start", function() hl.exec_cmd("ambxst") end)
end

-- The Surface panel at 150% has a fractional logical height. Allow that scale.
hl.config({ debug = { disable_scale_checks = true } })

-- Same monitor geometry as the main Auseklis session.
hl.monitor({ output = "desc:Dell Inc. DELL U2414H R9F1P47R1FNL", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "desc:HP Inc. HP 27mq CNC3091QWK", mode = "2560x1440@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "2400x1600@60", position = "4480x0", scale = 1.5 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Lid switch: fold internal panel when docked, restore on open.
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd([[hyprctl -j monitors | jq -e 'any(.[]; .name != "eDP-1")' >/dev/null && hyprctl eval 'hl.monitor({output="eDP-1",disabled=true})']]), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd([[hyprctl eval 'hl.monitor({output="eDP-1",mode="2400x1600@60",position="4480x0",scale=1.5})']]), { locked = true })


hl.config({ ecosystem = { no_update_news = true } })
hl.bind("SUPER + RETURN", hl.dsp.exec_cmd("ghostty"), { description = "Open terminal" })
hl.bind("SUPER + SHIFT + E", hl.dsp.exit(), { description = "Return to Ly" })
