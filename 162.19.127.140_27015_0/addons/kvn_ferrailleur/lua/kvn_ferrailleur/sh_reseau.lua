-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/sh_reseau.lua









KvnFerrailleur = KvnFerrailleur or {}
KvnFerrailleur.Recevoir = KvnFerrailleur.Recevoir or {}

KvnFerrailleur.OP = {

	PRENDRE = 1,
	ABANDONNER = 3,
	FERMER = 4,
	ETAT_DEMANDE = 5,
	ACHETER = 6,
	CROCHET_ESSAI = 10,
	CROCHET_QUITTER = 11,
	FILS_ETINCELLE = 12,
	FILS_FIN = 13,
	FILS_QUITTER = 14,


	ETAT = 100,
	MENU = 101,
	MOMENT = 102,
	INDICE = 103,
	SIGNAL = 104,
	CIBLE = 105,
	CROCHET = 106,
	CROCHET_FIN = 107,
	CROCHET_MAJ = 110,
	FILS = 108,
	FILS_FIN = 109,
	VICTIME = 111,
	POLICE = 112,
	VENTE = 113,
}



local NOM = "kvn_ferrailleur"
local ANTIFLOOD, JSON_MAX, JSON_MAX_CLIENT = 12, 262144, 2048
if SERVER then util.AddNetworkString(NOM) end

function KvnFerrailleur.Envoyer(op, tbl, cible)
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
		local jetons = math.min(ANTIFLOOD, (ply.KvnFerJetons or ANTIFLOOD) + (t - (ply.KvnFerJetonsT or t)) * ANTIFLOOD)
		ply.KvnFerJetonsT = t
		if jetons < 1 then ply.KvnFerJetons = jetons return end
		ply.KvnFerJetons = jetons - 1
		max = JSON_MAX_CLIENT
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnFerrailleur.Recevoir[op] then return end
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
	local f = KvnFerrailleur.Recevoir[op]
	if not f then return end
	local ok, err = pcall(f, tbl, SERVER and ply or nil)
	if not ok then ErrorNoHalt("[Kaven Ferrailleur] op " .. op .. " : " .. tostring(err) .. "\n") end
end)


function KvnFerrailleur.Pos(v)
	if not v then return nil end
	return { x = math.floor(v.x + 0.5), y = math.floor(v.y + 0.5), z = math.floor(v.z + 0.5) }
end

