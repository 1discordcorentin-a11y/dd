-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/autorun/marnal_aa_fixe.lua
-- Addon isolé, sans import des anciens projectiles ou de la banque SQLite.
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("marnal_aa_fixe/sh_config.lua")
	AddCSLuaFile("marnal_aa_fixe/cl_service.lua")
end

MarnalFixedAA = MarnalFixedAA or {}
include("marnal_aa_fixe/sh_config.lua")
if CLIENT then
	include("marnal_aa_fixe/cl_service.lua")
	return
end

for _, name in ipairs({"sv_defense", "sv_store", "sv_service", "sv_runtime"}) do
	include("marnal_aa_fixe/" .. name .. ".lua")
end

