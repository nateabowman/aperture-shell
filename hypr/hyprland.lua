-- Independent APERTURE session. Hyprland 0.56.2 Lua API.
hl.monitor({ output="eDP-1", mode="2560x1600@165", position="0x0", scale=1.6 })
hl.monitor({ output="", mode="preferred", position="auto", scale=1 })
hl.config({ input={accel_profile="flat"}, general={gaps_in=6,gaps_out=12,border_size=2,layout="dwindle"}, decoration={rounding=6}, animations={enabled=false} })
local ctl = os.getenv("HOME") .. "/.local/bin/aperturectl "
hl.on("hyprland.start", function() hl.exec_cmd(ctl .. "start") end)
for key,panel in pairs({Space="launcher",Tab="overview",X="controls",Z="settings",A="notifications",L="lock"}) do
 hl.bind("SUPER + "..key,hl.dsp.exec_cmd(ctl..panel))
end
hl.bind("SUPER + ALT + C",hl.dsp.exec_cmd(ctl.."session"))
hl.bind("SUPER + Return",hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + Q",hl.dsp.window.close())
hl.bind("SUPER + F",hl.dsp.window.fullscreen())
hl.bind("SUPER + ALT + Space",hl.dsp.window.float({action="toggle"}))
for i=1,9 do
 hl.bind("SUPER + code:"..(9+i),hl.dsp.focus({workspace=i}))
 hl.bind("SUPER + SHIFT + code:"..(9+i),hl.dsp.window.move({workspace=i}))
end
for _,key in ipairs({"Left","Right","Up","Down"}) do hl.bind("SUPER + "..key,hl.dsp.focus({direction=key:lower()})) end
hl.bind("SUPER + mouse:272",hl.dsp.window.drag())
hl.bind("SUPER + mouse:273",hl.dsp.window.resize())
for key,action in pairs({XF86AudioRaiseVolume="volume-up",XF86AudioLowerVolume="volume-down",XF86AudioMute="volume-mute"}) do hl.bind(key,hl.dsp.exec_cmd(ctl..action),{repeating=true}) end
