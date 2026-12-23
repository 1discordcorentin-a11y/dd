-- oink.industries
-- lua source: addons/kvn_casier/lua/autorun/kvn_casier.lua




KvnCasier = KvnCasier or {}

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("kvn_casier/sh_config.lua")
	AddCSLuaFile("kvn_casier/cl_casier.lua")
	AddCSLuaFile("kvn_casier/cl_alerte.lua")
	AddCSLuaFile("kvn_casier/web/cl_web_index.lua")
	for _, f in ipairs((file.Find("kvn_casier/web/cl_web_*.lua", "LUA"))) do AddCSLuaFile("kvn_casier/web/" .. f) end

	include("kvn_casier/sh_config.lua")
	include("kvn_casier/sv_regles.lua")
	include("kvn_casier/sv_base.lua")
	include("kvn_casier/sv_casier.lua")
	include("kvn_casier/sv_sam.lua")
	include("kvn_casier/sv_discord.lua")

	return
end

include("kvn_casier/sh_config.lua")
include("kvn_casier/web/cl_web_index.lua")
KvnCasier.Web = {}
for i = 1, KvnCasier.WebMorceaux or 0 do include(string.format("kvn_casier/web/cl_web_%03d.lua", i)) end
include("kvn_casier/cl_casier.lua")
include("kvn_casier/cl_alerte.lua")

