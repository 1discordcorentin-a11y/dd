-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/autorun/kvn_gn_tablette.lua










KvnGnTab = KvnGnTab or {}
KvnGnTab.Version = "1.0.0"

local D = "kvn_gn_tablette/"

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end

local function partages()
	local l = { "sh_config.lua" }
	for _, f in ipairs(liste("sh_*.lua")) do
		if f ~= "sh_config.lua" then l[#l + 1] = f end
	end
	return l
end

local function estDonneesBatiment(f)
	return string.match(f, "^sv_bat_data_") ~= nil
end

local PARTAGES = partages()

if SERVER then
	for _, f in ipairs(PARTAGES) do
		if file.Exists(D .. f, "LUA") then AddCSLuaFile(D .. f) end
	end
	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do
	if file.Exists(D .. f, "LUA") then include(D .. f) end
end

if SERVER then
	for _, f in ipairs(liste("sv_*.lua")) do
		if not estDonneesBatiment(f) then include(D .. f) end
	end

	if file.Exists(D .. "outils/sv_essais.lua", "LUA") then include(D .. "outils/sv_essais.lua") end
else
	for _, f in ipairs(liste("cl_*.lua")) do include(D .. f) end
end

MsgC(Color(78, 168, 240), "[Kaven Tablette GN] ", Color(230, 240, 238),
	"version " .. KvnGnTab.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

