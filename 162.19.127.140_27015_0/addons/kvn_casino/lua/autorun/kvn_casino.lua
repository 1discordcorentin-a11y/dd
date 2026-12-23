-- oink.industries
-- lua source: addons/kvn_casino/lua/autorun/kvn_casino.lua








KvnCasino = KvnCasino or {}

if SERVER then
	AddCSLuaFile("kvn_casino/sh_textes.lua")
	AddCSLuaFile("kvn_casino/sh_jeux.lua")
	AddCSLuaFile("kvn_casino/sh_blackjack.lua")
	include("kvn_casino/sh_textes.lua")
	include("kvn_casino/sh_jeux.lua")
	include("kvn_casino/sh_blackjack.lua")
	include("kvn_casino/sv_config.lua")
	include("kvn_casino/sv_caisse.lua")
	include("kvn_casino/sv_pose.lua")
	include("kvn_casino/sv_blackjack.lua")
	include("kvn_casino/sv_mises.lua")
	AddCSLuaFile("kvn_casino/cl_enseignes.lua")
else
	include("kvn_casino/sh_textes.lua")
	include("kvn_casino/sh_jeux.lua")
	include("kvn_casino/sh_blackjack.lua")
	include("kvn_casino/cl_enseignes.lua")
end

