-- oink.industries
-- lua source: addons/kvn_carte/lua/kvn_carte/sh_config.lua







KvnCarte = KvnCarte or {}
KvnCarte.Recevoir = KvnCarte.Recevoir or {}

local C = {}
KvnCarte.Config = C

C.Arme = "kvn_carte"



C.ArmesRemplacees = {}


C.Papiers = "kvn_papiers"

C.DistanceMontrer = 120
C.DelaiMontrer = 2.5
C.DureeVue = 7
C.DistanceVue = 260



C.Gamme = "grandemaison"
C.RenduVersion = "1"


C.Police = true


C.Villes = {
	"Rockford", "Kaven", "Lyon", "Marseille", "Lille", "Bordeaux", "Nantes", "Toulouse", "Rennes", "Grenoble",
	"Dijon", "Reims", "Metz", "Tours", "Angers", "Brest", "Nice", "Montpellier", "Limoges", "Amiens",
}






C.ArmeGN = "kvn_carte_gn"
C.GN = {


	Unites = {
		policier = "Brigade territoriale de Rockford",
		gipn = "GIGN",
		bac = "Brigade anticriminalité",
		commissaire = "Commandement de compagnie",
	},

	UnitesCourtes = { policier = "BRIGADE", gipn = "GIGN", bac = "BAC", commissaire = "COMMANDEMENT" },
	Affectation = "Compagnie de gendarmerie de Rockford",
	Autorite = "Commandement de la gendarmerie de Kaven",
	ValiditeAns = 5,


	FonctionsIntitule = { "IntituleGrade", "Intitule" },
}


KvnCarte.EstCarte = function(classe) return classe == C.Arme or classe == C.ArmeGN end

KvnCarte.OP = {

	DEMANDE = 1,

	MA_CARTE = 101,
	VUE = 102,
	MA_CARTE_GN = 103,
}



local NOM = "kvn_carte"
local ANTIFLOOD, JSON_MAX = 4, 16384
local JSON_JOUEUR = 1024
if SERVER then util.AddNetworkString(NOM) end

function KvnCarte.Envoyer(op, tbl, cible)
	local donnees = util.Compress(util.TableToJSON(tbl or {}) or "{}")
	if not donnees then return end
	if SERVER then
		if type(cible) == "table" and not cible.IsPlayer then
			local valides = {}
			for _, p in ipairs(cible) do
				if IsValid(p) then valides[#valides + 1] = p end
			end
			if #valides == 0 then return end
			cible = valides
		elseif not IsValid(cible) then
			return
		end
	end
	net.Start(NOM)
	net.WriteUInt(op, 8)
	net.WriteUInt(#donnees, 16)
	net.WriteData(donnees, #donnees)
	if CLIENT then net.SendToServer() else net.Send(cible) end
end

net.Receive(NOM, function(len, ply)
	if SERVER then
		if not IsValid(ply) then return end

		local t = CurTime()
		local jetons = math.min(ANTIFLOOD, (ply.KvnCarteJetons or ANTIFLOOD) + (t - (ply.KvnCarteJetonsT or t)))
		ply.KvnCarteJetonsT = t
		if jetons < 1 then ply.KvnCarteJetons = jetons return end
		ply.KvnCarteJetons = jetons - 1
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(16)
	if n <= 0 or n > JSON_MAX or n * 8 > len then return end
	local f = KvnCarte.Recevoir[op]


	local max = JSON_MAX
	if SERVER then
		if not f then return end
		max = JSON_JOUEUR
	end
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
	if f then f(tbl, SERVER and ply or nil) end
end)




function KvnCarte.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(tostring(s or ""), "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kvn_carte = { name = "Carte d'identité", code = "CNI", cat = "util" }
KAVEN.ColumnsWeapons.kvn_carte_gn = { name = "Carte de gendarmerie", code = "CGN", cat = "util" }

