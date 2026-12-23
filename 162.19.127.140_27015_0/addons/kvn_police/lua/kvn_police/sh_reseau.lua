-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_reseau.lua












KvnPolice = KvnPolice or {}
KvnPolice.Recevoir = KvnPolice.Recevoir or {}



local BASE = {

	F3 = 1,
	RADIO = 2,
	APPEL_PRENDRE = 3,
	APPEL_ABANDONNER = 4,
	APPEL_CREER = 5,
	APPEL_ANNULER = 6,
	GIPN_CHOISIR = 10,
	FIN_BAC = 11,
	BAC_CHOISIR = 12,
	BAC_DE = 13,
	GEOLIER_ECROUER = 20,
	GEOLIER_FERMER = 21,
	ORDI_ACTION = 30,
	ORDI_FERMER = 31,
	MENU_DEMANDER = 40,
	ETAT_DEMANDE = 41,



	ETAT = 100,
	EFFECTIF = 101,
	PRISE_DE_SERVICE = 102,
	PROMOTION = 103,
	ALERTE = 110,
	ALERTE_FIN = 111,
	APPEL = 120,
	APPEL_SUIVI = 121,
	APPEL_ETAT = 122,
	RADIO_PARLE = 130,
	INDICE = 140,
	AVERTISSEMENT = 141,
	CHAT = 142,
	PRISON = 150,
	MENU = 160,
	GIPN_OUVRIR = 170,
	BAC_OUVRIR = 171,
	GEOLIER_OUVRIR = 180,
	ORDI_OUVRIR = 190,
	ORDI_DONNEES = 191,
}
KvnPolice.OP = KvnPolice.OP or {}
for nom, code in pairs(BASE) do KvnPolice.OP[nom] = code end



local NOM = "kvn_police"
local ANTIFLOOD, JSON_MAX, JSON_MAX_CLIENT = 8, 65536, 4096
if SERVER then util.AddNetworkString(NOM) end

function KvnPolice.Envoyer(op, tbl, cible)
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
	net.WriteUInt(#donnees, 32)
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
		local jetons = math.min(ANTIFLOOD, (ply.KvnPoliceJetons or ANTIFLOOD) + (t - (ply.KvnPoliceJetonsT or t)) * ANTIFLOOD)
		ply.KvnPoliceJetonsT = t
		if jetons < 1 then ply.KvnPoliceJetons = jetons return end
		ply.KvnPoliceJetons = jetons - 1
		max = JSON_MAX_CLIENT
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnPolice.Recevoir[op] then return end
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
	local f = KvnPolice.Recevoir[op]
	if not f then return end
	if SERVER then

		local ok, err = pcall(f, tbl, ply)
		if not ok then ErrorNoHalt("[Kaven Police] op " .. op .. " : " .. tostring(err) .. "\n") end
	else
		f(tbl, nil)
	end
end)


function KvnPolice.Pos(v)
	if not v then return nil end
	return { x = math.floor(v.x + 0.5), y = math.floor(v.y + 0.5), z = math.floor(v.z + 0.5) }
end

