-- oink.industries
-- lua source: addons/ark_dependance/lua/autorun/ark_dependance.lua
ARK_DEPENDANCE = ARK_DEPENDANCE or {}
if SERVER then AddCSLuaFile("ark_dependance/sh_laboratoire.lua") end
include("ark_dependance/sh_laboratoire.lua")
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_dependance/cl_dependance.lua")
    AddCSLuaFile("ark_dependance/cl_laboratoire.lua")
    AddCSLuaFile("ark_dependance/cl_lab_effects.lua")
    include("ark_dependance/sv_dependance.lua")
    include("ark_dependance/sv_laboratoire.lua")
    include("ark_dependance/sv_lab_placement.lua")
else
    include("ark_dependance/cl_dependance.lua")
    include("ark_dependance/cl_laboratoire.lua")
    include("ark_dependance/cl_lab_effects.lua")
end

