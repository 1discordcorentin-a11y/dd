-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_recuperation_init.lua
-- Passerelle LockDown entre les ateliers et l'inventaire geraltmine.
if SERVER then
    AddCSLuaFile("ld_recuperation/sh_config.lua")
    AddCSLuaFile("ld_recuperation/cl_recuperation.lua")
end

include("ld_recuperation/sh_config.lua")
if SERVER then
    include("ld_recuperation/sv_recuperation.lua")
else
    include("ld_recuperation/cl_recuperation.lua")
end

