-- oink.industries
-- lua source: addons/kvn_ciel/lua/autorun/kvn_ciel.lua



KvnCiel = KvnCiel or {}

if SERVER then
	AddCSLuaFile("kvn_ciel/sh_config.lua")
	AddCSLuaFile("kvn_ciel/sh_logique.lua")
	AddCSLuaFile("kvn_ciel/cl_ciel.lua")
end

include("kvn_ciel/sh_config.lua")
include("kvn_ciel/sh_logique.lua")

if SERVER then
	include("kvn_ciel/sv_ciel.lua")
else
	include("kvn_ciel/cl_ciel.lua")
end

