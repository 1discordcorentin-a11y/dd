-- oink.industries
-- lua source: addons/kvn_chasseur/lua/autorun/kvn_chasseur.lua





KvnChasseur = KvnChasseur or {}

local D = "kvn_chasseur/"



local PARTAGES = { "sh_config.lua", "sh_reseau.lua", "sh_outils.lua", "sh_zones.lua", "sh_armes.lua" }
local OPTIONNELS = { ["sh_zones.lua"] = true }


local SERVEUR = {
	"sv_donnees.lua", "sv_contrats.lua", "sv_localisation.lua", "sv_capture.lua", "sv_service.lua", "sv_carriere.lua",
	"sv_admin.lua",
}


local function estMorceauWeb(f)
	return string.match(f, "^cl_web_.+_%d+%.lua$") ~= nil
end

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end

local function partages()
	local l, vus = {}, {}
	for _, f in ipairs(PARTAGES) do
		vus[f] = true
		if not OPTIONNELS[f] or file.Exists(D .. f, "LUA") then l[#l + 1] = f end
	end
	for _, f in ipairs(liste("sh_*.lua")) do
		if not vus[f] then l[#l + 1] = f end
	end
	return l
end


local function inclure(f)
	local ok, err = pcall(include, D .. f)
	if not ok then ErrorNoHalt("[Kaven Chasseur] " .. f .. " : " .. tostring(err) .. "\n") end
end

local LISTE_PARTAGES = partages()

if SERVER then
	for _, f in ipairs(LISTE_PARTAGES) do AddCSLuaFile(D .. f) end

	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(LISTE_PARTAGES) do inclure(f) end

if SERVER then
	local faits = {}
	for _, f in ipairs(SERVEUR) do
		if file.Exists(D .. f, "LUA") then inclure(f) end
		faits[f] = true
	end
	for _, f in ipairs(liste("sv_*.lua")) do
		if not faits[f] then inclure(f) end
	end
else
	for _, f in ipairs(liste("cl_*.lua")) do
		if not estMorceauWeb(f) then inclure(f) end
	end
end

MsgC(Color(255, 176, 59), "[Kaven Chasseur] ", Color(230, 240, 238), "version " .. tostring(KvnChasseur.Version)
	.. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

