-- oink.industries
-- lua source: addons/kvn_bus/lua/autorun/kvn_bus.lua






KvnBus = KvnBus or {}
KvnBus.Version = "1.0.0"

local D = "kvn_bus/"


local PARTAGES = { "sh_config.lua", "sh_donnees.lua", "sh_arrets_cales.lua", "sh_reseau.lua", "sh_chemin.lua" }

local SERVEUR = { "sv_donnees.lua", "sv_tournee.lua", "sv_service.lua", "sv_abribus.lua", "sv_admin.lua" }

local CLIENT = { "cl_etat.lua", "cl_dessin.lua", "cl_guidage.lua", "cl_hud.lua", "cl_menu.lua", "cl_girouette.lua" }


local IMAGES = {}
for _, f in ipairs(file.Find(D .. "cl_images_*.lua", "LUA") or {}) do
	local n = tonumber(string.match(f, "^cl_images_(%d+)%.lua$"))
	if n then IMAGES[#IMAGES + 1] = { n = n, f = f } end
end
table.sort(IMAGES, function(a, b) return a.n < b.n end)

if SERVER then
	for _, f in ipairs(PARTAGES) do
		if file.Exists(D .. f, "LUA") then AddCSLuaFile(D .. f) end
	end
	for _, m in ipairs(IMAGES) do AddCSLuaFile(D .. m.f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do
	if file.Exists(D .. f, "LUA") then include(D .. f) end
end

if SERVER then
	for _, f in ipairs(SERVEUR) do include(D .. f) end
else
	for _, m in ipairs(IMAGES) do include(D .. m.f) end
	for _, f in ipairs(CLIENT) do include(D .. f) end
end

MsgC(Color(62, 207, 110), "[Kaven Bus] ", Color(230, 240, 238), "version " .. KvnBus.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

