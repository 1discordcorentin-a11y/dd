-- oink.industries
-- lua source: lua/autorun/monopoly_loader.lua
if SERVER then
    AddCSLuaFile("monopoly/sh_monopoly.lua")
    AddCSLuaFile("monopoly/cl_monopoly.lua")
    include("monopoly/sv_monopoly.lua")
end

include("monopoly/sh_monopoly.lua")

if CLIENT then
    include("monopoly/cl_monopoly.lua")
end
