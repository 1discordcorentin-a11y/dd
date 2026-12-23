-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/autorun/kvn_ferrailleur.lua













KvnFerrailleur = KvnFerrailleur or {}

local D = "kvn_ferrailleur/"



local PARTAGES = { "sh_config.lua", "sh_reseau.lua", "sh_outils.lua", "sh_crochet.lua" }
local SERVEUR = {
	"sv_donnees.lua", "sv_cibles.lua", "sv_contrats.lua", "sv_effraction.lua", "sv_traceur.lua", "sv_broyeur.lua",
	"sv_placement.lua", "sv_garde.lua", "sv_admin.lua",
}
local CLIENT = {
	"cl_icones.lua", "cl_etat.lua", "cl_sons.lua", "cl_hud.lua", "cl_monde.lua", "cl_crochetage.lua", "cl_fils.lua", "cl_photos.lua",
	"cl_menu.lua",
}


local function estMorceauWeb(f)
	return string.match(f, "^cl_web_%d+%.lua$") ~= nil
end


local function inclure(f)
	local ok, err = pcall(include, D .. f)
	if not ok then ErrorNoHalt("[Kaven Ferrailleur] " .. f .. " : " .. tostring(err) .. "\n") end
end

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(file.Find(D .. "cl_*.lua", "LUA") or {}) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do inclure(f) end

if SERVER then
	for _, f in ipairs(SERVEUR) do inclure(f) end
else
	for _, f in ipairs(CLIENT) do
		if not estMorceauWeb(f) then inclure(f) end
	end
end

