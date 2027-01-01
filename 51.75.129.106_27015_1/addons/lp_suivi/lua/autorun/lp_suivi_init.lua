-- oink.industries
-- lua source: addons/lp_suivi/lua/autorun/lp_suivi_init.lua
local base = "lp_suivi/"
if SERVER then
    LPSuivi = { Version = "1.0.1" }
    AddCSLuaFile(base .. "cl_f6.lua")
    include(base .. "sv_config.lua")
    include(base .. "sv_dossiers.lua")
    include(base .. "sv_detection.lua")
else
    include(base .. "cl_f6.lua")
end

