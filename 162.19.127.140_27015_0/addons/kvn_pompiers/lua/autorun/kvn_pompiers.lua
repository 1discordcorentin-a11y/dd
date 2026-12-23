-- oink.industries
-- lua source: addons/kvn_pompiers/lua/autorun/kvn_pompiers.lua





KvnPompiers = KvnPompiers or {}
KvnPompiers.Version = "1.0.0"

local D = "kvn_pompiers/"


local PARTAGES = { "sh_config.lua", "sh_reseau.lua", "sh_outils.lua" }


local SERVEUR = { "sv_donnees.lua", "sv_service.lua", "sv_equipement.lua", "sv_feux.lua", "sv_eau.lua", "sv_voitures.lua",
	"sv_radio.lua", "sv_admin.lua" }



local function estMorceau(f)
	return string.match(f, "^cl_images_%d+%.lua$") ~= nil
end

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end

local function partages()
	local l, vus = {}, {}
	for _, f in ipairs(PARTAGES) do
		l[#l + 1] = f
		vus[f] = true
	end
	for _, f in ipairs(liste("sh_*.lua")) do
		if not vus[f] then l[#l + 1] = f end
	end
	return l
end

local LISTE_PARTAGES = partages()

if SERVER then
	for _, f in ipairs(LISTE_PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(LISTE_PARTAGES) do include(D .. f) end

if SERVER then
	local faits = {}
	for _, f in ipairs(SERVEUR) do
		if file.Exists(D .. f, "LUA") then include(D .. f) end
		faits[f] = true
	end
	for _, f in ipairs(liste("sv_*.lua")) do
		if not faits[f] then include(D .. f) end
	end
else

	local morceaux = {}
	for _, f in ipairs(liste("cl_images_*.lua")) do
		local n = tonumber(string.match(f, "^cl_images_(%d+)%.lua$"))
		if n then morceaux[#morceaux + 1] = { n = n, f = f } end
	end
	table.sort(morceaux, function(a, b) return a.n < b.n end)
	for _, m in ipairs(morceaux) do include(D .. m.f) end
	for _, f in ipairs(liste("cl_*.lua")) do
		if not estMorceau(f) then include(D .. f) end
	end
end

MsgC(Color(232, 72, 60), "[Kaven Pompiers] ", Color(230, 240, 238), "version " .. KvnPompiers.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

