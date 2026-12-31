-- oink.industries
-- lua source: addons/lp_tuto/lua/autorun/lp_tuto.lua
LPTuto = LPTuto or {}
if SERVER then
    AddCSLuaFile("lp_tuto/cl_guide.lua")
    AddCSLuaFile("lp_tuto/cl_tuto.lua")
    include("lp_tuto/sv_tuto.lua")
else
    include("lp_tuto/cl_guide.lua")
    include("lp_tuto/cl_tuto.lua")
end

