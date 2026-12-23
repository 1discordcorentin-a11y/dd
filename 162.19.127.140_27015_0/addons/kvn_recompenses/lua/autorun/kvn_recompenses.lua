-- oink.industries
-- lua source: addons/kvn_recompenses/lua/autorun/kvn_recompenses.lua






local PARTAGE = { "sh_config.lua" }
local SERVEUR = { "sv_base.lua", "sv_serie.lua", "sv_menu.lua", "sv_rappels.lua" }
local CLIENT_ = { "cl_base.lua", "cl_serie.lua", "cl_menu.lua", "cl_niveaux.lua", "cl_rappels.lua" }



local IMAGES = file.Find("kvn_recompenses/cl_images_*.lua", "LUA") or {}
table.sort(IMAGES, function(a, b) return (tonumber(string.match(a, "%d+")) or 0) < (tonumber(string.match(b, "%d+")) or 0) end)

if SERVER then
	for _, f in ipairs(PARTAGE) do AddCSLuaFile("kvn_recompenses/" .. f) include("kvn_recompenses/" .. f) end
	for _, f in ipairs(IMAGES) do AddCSLuaFile("kvn_recompenses/" .. f) end
	for _, f in ipairs(CLIENT_) do AddCSLuaFile("kvn_recompenses/" .. f) end
	for _, f in ipairs(SERVEUR) do include("kvn_recompenses/" .. f) end
else
	for _, f in ipairs(PARTAGE) do include("kvn_recompenses/" .. f) end
	for _, f in ipairs(IMAGES) do include("kvn_recompenses/" .. f) end
	for _, f in ipairs(CLIENT_) do include("kvn_recompenses/" .. f) end
end

