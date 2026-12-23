-- oink.industries
-- lua source: addons/kvn_faussaire/lua/autorun/kvn_faussaire.lua





KvnFx = KvnFx or {}
KvnFx.Version = "1.0.0"

local D = "kvn_fx/"
local SERVEUR = { "sv_darkrp.lua", "sv_couverture.lua", "sv_pressing.lua", "sv_presse.lua" }

local CLIENT = { "cl_web.lua" }

local function estMorceauWeb(f)
	return string.match(f, "^cl_web_%d+%.lua$") ~= nil
end

if SERVER then
	AddCSLuaFile(D .. "sh_config.lua")
	for _, f in ipairs(file.Find(D .. "cl_*.lua", "LUA")) do AddCSLuaFile(D .. f) end
end

include(D .. "sh_config.lua")

if SERVER then
	for _, f in ipairs(SERVEUR) do include(D .. f) end
else
	local faits = {}
	for _, f in ipairs(CLIENT) do
		if file.Exists(D .. f, "LUA") then include(D .. f) end
		faits[f] = true
	end
	local autres = file.Find(D .. "cl_*.lua", "LUA")
	table.sort(autres)
	for _, f in ipairs(autres) do
		if not faits[f] and not estMorceauWeb(f) then include(D .. f) end
	end
end

MsgC(Color(34, 201, 190), "[Kaven Faussaire] ", Color(230, 240, 238), "version " .. KvnFx.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

