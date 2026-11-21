---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"
local browser	  = "firefox"
local launcher	  = "fuzzel"
local vscode      = "code"


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier
local ipc = "noctalia msg"

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd(terminal))
local closeWindowBind = hl.bind(mainMod .. " + X", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
-- close() asks the app to quit; kill() sends SIGKILL when it won't.
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.kill())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + T", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("noctalia msg session lock"))
hl.bind(mainMod .. " + escape", hl.dsp.exec_cmd("noctalia msg session lock-and-suspend"))
-- $HOME is required: ~/.local/bin is not on Hyprland's PATH, and a bare name
-- would fail with "command not found". Binds run via a shell, so $HOME expands.
hl.bind(mainMod .. " + adiaeresis", hl.dsp.exec_cmd("$HOME/.local/bin/brightness-target.sh up"), { locked = true })
hl.bind(mainMod .. " + odiaeresis", hl.dsp.exec_cmd("$HOME/.local/bin/brightness-target.sh down"), { locked = true })

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with CTRL + mainMod + left/right
hl.bind("CTRL + " .. mainMod .. " + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind("CTRL + " .. mainMod .. " + right", hl.dsp.focus({ workspace = "e+1" }))

-- Move active window with CTRL + SHIFT + mainMod + left/right
hl.bind("CTRL + SHIFT + " .. mainMod .. " + left",  hl.dsp.window.move({ workspace = "e-1" }))
hl.bind("CTRL + SHIFT + " .. mainMod .. " + right", hl.dsp.window.move({ workspace = "e+1" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Core binds
hl.bind(mainMod .. "+ Space", hl.dsp.exec_cmd(ipc .. " panel-toggle launcher"))
hl.bind(mainMod .. "+ C", hl.dsp.exec_cmd(vscode))
hl.bind(mainMod .. "+ H", hl.dsp.exec_cmd(ipc .. " panel-toggle control-center"))
hl.bind(mainMod .. "+ K", hl.dsp.exec_cmd(ipc .. " caffeine-toggle"))
-- Cycles performance -> power-saver -> balanced -> performance (wraps).
hl.bind(mainMod .. "+ P", hl.dsp.exec_cmd(ipc .. " power-cycle"), { locked = true })
hl.bind(mainMod .. "+ comma", hl.dsp.exec_cmd(ipc .. " settings-toggle"))

-- Screenshots
hl.bind("Print",         hl.dsp.exec_cmd(ipc .. " screenshot-fullscreen"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(ipc .. " screenshot-region"))

-- Media keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. " volume-up"), { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. " volume-down"), { locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. " volume-mute"), { locked = true })
-- Cycle WirePlumber's default device and pop a notification naming the new one:
-- SUPER + O for outputs (headset -> HDMI -> receiver, wraps), SUPER + I for mics.
-- EasyEffects' filter chain always ends at the *default* sink, so it re-links
-- itself when this moves. Locked to match the volume keys above.
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("$HOME/.local/bin/switch-audio-device.sh sink"), { locked = true })
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("$HOME/.local/bin/switch-audio-device.sh source"), { locked = true })
-- Same bare-form failure as the SUPER brightness keys had: noctalia defaults to
-- the focused output, which has no brightness control when a DDC-less display is
-- focused. Routed through the wrapper for the same reason -- see the note above
-- its bind. This is a workaround for this machine's monitor layout, not a fix;
-- the real fix belongs in Noctalia's own target resolution.
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("$HOME/.local/bin/brightness-target.sh up"), { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("$HOME/.local/bin/brightness-target.sh down"), { locked = true })
