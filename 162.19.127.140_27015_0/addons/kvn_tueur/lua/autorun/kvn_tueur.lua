-- oink.industries
-- lua source: addons/kvn_tueur/lua/autorun/kvn_tueur.lua








KvnTueur = KvnTueur or {}
KvnTueur.Version = "1.0.0"

local D = "kvn_tueur/"

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end

local PARTAGES = { "sh_config.lua" }
for _, f in ipairs(liste("sh_*.lua")) do
	if f ~= "sh_config.lua" then PARTAGES[#PARTAGES + 1] = f end
end

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end



local PREMIERS = { sv_reseau = 1, sv_donnees = 2, cl_reseau = 1 }
local function ordonne(t)
	table.sort(t, function(a, b)
		local pa, pb = PREMIERS[string.StripExtension(a)] or 9, PREMIERS[string.StripExtension(b)] or 9
		if pa ~= pb then return pa < pb end
		return a < b
	end)
	return t
end

if SERVER then
	for _, f in ipairs(ordonne(liste("sv_*.lua"))) do include(D .. f) end

	if file.Exists(D .. "outils/sv_essais.lua", "LUA") then include(D .. "outils/sv_essais.lua") end
else
	for _, f in ipairs(ordonne(liste("cl_*.lua"))) do include(D .. f) end
end

MsgC(Color(200, 60, 70), "[Kaven Tueur] ", Color(230, 240, 238),
	"version " .. KvnTueur.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

