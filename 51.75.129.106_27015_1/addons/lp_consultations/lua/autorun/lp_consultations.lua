-- oink.industries
-- lua source: addons/lp_consultations/lua/autorun/lp_consultations.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_consultations/sh_formats.lua")
    AddCSLuaFile("lp_consultations/cl_communaute.lua")
    AddCSLuaFile("lp_consultations/cl_menu.lua")
    AddCSLuaFile("lp_consultations/cl_staff.lua")
    AddCSLuaFile("lp_consultations/sh_liens.lua")
    include("lp_consultations/sv_consultations.lua")
else
    include("lp_consultations/cl_menu.lua")
end

