-- oink.industries
-- lua source: addons/kvn_chat/lua/autorun/kvn_chat.lua

















KvnChat = KvnChat or {}

local D = "kvn_chat/"
local PARTAGES = { "sh_config.lua", "sh_gifs.lua" }
local CLIENT = { "cl_emojis_noms.lua", "cl_pages.lua", "cl_dessin.lua", "cl_emojis.lua", "cl_lignes.lua", "cl_gifs.lua",
	"cl_avatars.lua", "cl_chat.lua", "cl_fenetre.lua", "cl_choix.lua" }


local images = {}
for _, f in ipairs(file.Find(D .. "cl_images_*.lua", "LUA")) do
	local n = tonumber(string.match(f, "^cl_images_(%d+)%.lua$"))
	if n then images[#images + 1] = { n = n, f = f } end
end
table.sort(images, function(a, b) return a.n < b.n end)

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, i in ipairs(images) do AddCSLuaFile(D .. i.f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end

if SERVER then
	include(D .. "sv_chat.lua")
else
	for _, i in ipairs(images) do include(D .. i.f) end
	for _, f in ipairs(CLIENT) do include(D .. f) end
end

