-- oink.industries
-- lua source: addons/kvn_glide_3389728250/lua/glide/vsweps/homing_launcher.lua
VSWEP.Base = "missile_launcher"
VSWEP.Name = "#glide.weapons.homing_missiles"
VSWEP.Icon = "glide/icons/rocket.png"

if SERVER then
    VSWEP.FireDelay = 1
    VSWEP.EnableLockOn = true
end

