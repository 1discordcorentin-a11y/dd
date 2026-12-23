-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/sh_config.lua








KvnGnTab = KvnGnTab or {}
local C = {}
KvnGnTab.Config = C

C.Arme = "kvn_gn_tablette"





C.Unites = {
	commissaire = { nom = "Commissaire", ordre = 1 },
	colonel_gign = { nom = "Commandant du GIGN", ordre = 2 },
	gign = { nom = "GIGN", ordre = 3 },
	psig = { nom = "PSIG", ordre = 4 },
	gendarme = { nom = "Gendarme", ordre = 5 },
	bac = { nom = "BAC", ordre = 6 },
}

C.Prepare = { commissaire = true, psig = true, gign = true, colonel_gign = true }
C.Efface = { commissaire = true, colonel_gign = true }
C.Pilote = { psig = true, gign = true, colonel_gign = true }

C.Reprend = { commissaire = true, colonel_gign = true }

C.MetiersDotes = { "policier", "gipn", "bac", "commissaire" }



C.Casier = {
	rechercheMax = 32,
	listeMax = 170,
	horsLigneMax = 40,
	lignesMax = 60,
	infractionsMax = 8,
	noteMax = 160,
	motifMin = 4, motifMax = 120,
	delaiMention = 3,
	delaiMemeCible = 20,
	jourRemise = 2,
	heureRemise = 6,
	veille = 30,
}





C.Colonnes = {
	{ nom = "Alpha",   couleur = { 64, 156, 255 },  hex = "#409CFF" },
	{ nom = "Bravo",   couleur = { 255, 159, 10 },  hex = "#FF9F0A" },
	{ nom = "Charlie", couleur = { 48, 209, 88 },   hex = "#30D158" },
	{ nom = "Delta",   couleur = { 191, 90, 242 },  hex = "#BF5AF2" },
	{ nom = "Echo",    couleur = { 255, 69, 58 },   hex = "#FF453A" },
	{ nom = "Foxtrot", couleur = { 255, 214, 10 },  hex = "#FFD60A" },
}

C.Roles = {
	{ id = "chef_colonne", nom = "Chef de colonne" },
	{ id = "bouclier", nom = "Bouclier" },
	{ id = "belier", nom = "Bélier" },
	{ id = "assaut", nom = "Assaut" },
	{ id = "appui", nom = "Appui" },
	{ id = "tireur", nom = "Tireur d'élite" },
	{ id = "medecin", nom = "Médecin" },
}
C.RoleDefaut = "assaut"
C.RoleParId = {}
for i, r in ipairs(C.Roles) do C.RoleParId[r.id] = { id = r.id, nom = r.nom, ordre = i } end

C.Inter = {
	colonnesMax = #C.Colonnes,
	membresMax = 8,
	nomColonneMax = 16,
	noteMax = 200,
	decompteMin = 5, decompteMax = 300,
	distanceProche = 2500,
	margePoint = 512,
	sansChef = 60,
	dureeMax = 45 * 60,
	positionsParSeconde = 4,
	suiviDuree = 10,
	veilleAgents = 5,
	notifierCreation = true,
}




C.DelaiDefaut = 0.2
C.Delais = {
	["init"] = 0.5,
	["casier.liste"] = 0.25, ["casier.fiche"] = 0.2, ["casier.ajouter"] = 1, ["casier.effacer"] = 1,
	["avis.liste"] = 0.3, ["avis.joueurs"] = 0.8, ["avis.lancer"] = 0.7, ["avis.lever"] = 0.7,
	["effectifs"] = 0.8,
	["drone.etat"] = 0.4, ["drone.action"] = 1,
	["inter.creer"] = 2, ["inter.colonne"] = 0.1, ["inter.placer"] = 0.05, ["inter.note"] = 0.5,
	["inter.decompte"] = 0.5, ["inter.assaut"] = 1, ["inter.chef"] = 1, ["inter.terminer"] = 1,

	["inter.suivre"] = 0.1,
}
C.Jetons = 14
C.JetonsParSeconde = 7
C.DemandeMax = 2048
C.ReponseMax = 60000
C.Attente = 8




function KvnGnTab.UniteDeService(s)
	if type(s) ~= "table" then return nil end
	if s.metier == "commissaire" then return "commissaire" end
	if s.metier == "bac" then return "bac" end
	if s.metier == "gipn" then return s.branche == "commandement" and "colonel_gign" or "gign" end
	if s.metier == "policier" then return s.branche == "psig" and "psig" or "gendarme" end
	return nil
end


function KvnGnTab.SidValide(v, bots)
	if type(v) ~= "string" then return nil end
	if #v == 17 and string.match(v, "^7656%d+$") then return v end
	if bots and #v <= 8 and string.match(v, "^bot%d+$") then return v end
	return nil
end



function KvnGnTab.BornesSemaine(t)
	local R = C.Casier
	local d = os.date("*t", t)
	local recul = (d.wday - R.jourRemise) % 7
	local function borne(jours)
		return os.time({ year = d.year, month = d.month, day = d.day + jours, hour = R.heureRemise, min = 0, sec = 0 })
	end
	local debut = borne(-recul)
	if debut > t then
		recul = recul + 7
		debut = borne(-recul)
	end
	return debut, borne(7 - recul)
end




function KvnGnTab.PoserOutil()
	local P = KvnPolice and KvnPolice.Config
	if not P then return false end
	P.OutilsUnites = P.OutilsUnites or {}
	for _, metier in ipairs(C.MetiersDotes) do
		local l = P.OutilsUnites[metier]
		if not l then
			l = {}
			P.OutilsUnites[metier] = l
		end
		if not table.HasValue(l, C.Arme) then l[#l + 1] = C.Arme end
	end
	P.OutilsCase = P.OutilsCase or {}
	if not table.HasValue(P.OutilsCase, C.Arme) then P.OutilsCase[#P.OutilsCase + 1] = C.Arme end
	return true
end

KvnGnTab.PoserOutil()
hook.Add("InitPostEntity", "KvnGnTab_Outil", function() KvnGnTab.PoserOutil() end)

