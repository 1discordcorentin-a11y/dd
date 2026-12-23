-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_reseau.lua










KvnPompiers = KvnPompiers or {}
KvnPompiers.Recevoir = KvnPompiers.Recevoir or {}

KvnPompiers.OP = {

	RADIO = 2,
	ETAT_DEMANDE = 3,
	LANCE = 4,
	BORNE = 5,


	ETAT = 100,
	EFFECTIF = 101,
	PRISE = 102,
	PROMOTION = 103,
	ALERTE = 110,
	FIN = 111,
	RADIO_PARLE = 130,
	INDICE = 140,
	CHAT = 142,
}

local NOM = "kvn_pompiers"
local ANTIFLOOD, JSON_MAX, JSON_MAX_CLIENT = 6, 32768, 512
if SERVER then util.AddNetworkString(NOM) end

function KvnPompiers.Envoyer(op, tbl, cible)
	if SERVER then
		if type(cible) == "table" and not cible.IsPlayer then
			local valides = {}
			for _, p in ipairs(cible) do
				if IsValid(p) and p:IsPlayer() and not p:IsBot() then valides[#valides + 1] = p end
			end
			if #valides == 0 then return end
			cible = valides
		elseif cible ~= nil then
			if not IsValid(cible) or cible:IsBot() then return end
		end
	end
	local donnees = util.Compress(util.TableToJSON(tbl or {}) or "{}")
	if not donnees then return end
	net.Start(NOM)
	net.WriteUInt(op, 8)
	net.WriteUInt(#donnees, 16)
	net.WriteData(donnees, #donnees)
	if CLIENT then
		net.SendToServer()
	elseif cible == nil then
		net.Broadcast()
	else
		net.Send(cible)
	end
end

net.Receive(NOM, function(len, ply)
	local max = JSON_MAX
	if SERVER then
		if not IsValid(ply) then return end
		local t = CurTime()
		local jetons = math.min(ANTIFLOOD, (ply.KvnPompJetons or ANTIFLOOD) + (t - (ply.KvnPompJetonsT or t)) * ANTIFLOOD)
		ply.KvnPompJetonsT = t
		if jetons < 1 then ply.KvnPompJetons = jetons return end
		ply.KvnPompJetons = jetons - 1
		max = JSON_MAX_CLIENT
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(16)
	if n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnPompiers.Recevoir[op] then return end
	local json = util.Decompress(net.ReadData(n), max)
	if not json or #json > max then return end
	local tbl
	if SERVER then
		local lire = KAVEN and KAVEN.Net and KAVEN.Net.LireJson
		tbl = lire and lire(ply, json, max, NOM)
	else
		tbl = util.JSONToTable(json)
	end
	if type(tbl) ~= "table" then return end
	local f = KvnPompiers.Recevoir[op]
	if not f then return end
	local ok, err = pcall(f, tbl, SERVER and ply or nil)
	if not ok then ErrorNoHalt("[Kaven Pompiers] op " .. op .. " : " .. tostring(err) .. "\n") end
end)


function KvnPompiers.Pos(v)
	if not v then return nil end
	return { x = math.floor(v.x + 0.5), y = math.floor(v.y + 0.5), z = math.floor(v.z + 0.5) }
end

function KvnPompiers.Vecteur(t)
	if isvector(t) then return t end
	if istable(t) and isnumber(t.x) and isnumber(t.y) then return Vector(t.x, t.y, tonumber(t.z) or 0) end
	return nil
end

