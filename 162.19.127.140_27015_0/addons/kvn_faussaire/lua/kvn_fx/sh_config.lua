-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/sh_config.lua






KvnFx = KvnFx or {}
KvnFx.Recevoir = KvnFx.Recevoir or {}

local C = {}
KvnFx.Config = C

C.CommandeMetier = "faussaire"
C.Boutique = "Pressing Delorme"



C.Formules = {
	{ gamme = "retouche", nom = "Retouche", duree = 20, impression = 20, film = false, tenue = false },
	{ gamme = "surmesure", nom = "Sur-mesure", duree = 40, impression = 30, film = false, tenue = true },
	{ gamme = "grandemaison", nom = "Grande maison", duree = 60, impression = 45, film = true, tenue = true },
}
C.Fourchettes = { { 5000, 30000 }, { 15000, 70000 }, { 40000, 150000 } }
C.TarifsDefaut = { 8000, 22000, 45000 }
C.Quand = { [0] = true, [10] = true, [20] = true }

C.NoteMax = 120
C.DelaiEntreCommandes = 60
C.DelaiReponse = 5 * 60
C.DelaiFabrication = 20 * 60
C.DelaiEnveloppe = 10 * 60
C.GardeTerminee = 5 * 60
C.RappelFin = 5 * 60
C.RayonSurPlace = 200
C.DistancePresse = 150
C.DistanceCarte = 120
C.SignatureMax = 6000
C.OuvertParDefaut = true

C.Presse = {
	classe = "kvn_fx_presse", nom = "Presse", modele = "models/props_interiors/copymachine01.mdl",
	prix = 15000, max = 1, vie = 300,
	papierDepart = 5, papierMax = 10, filmDepart = 0, filmMax = 5,

	sortieEnveloppe = Vector(0, 28, 42),
	sonImpression = "ambient/levels/labs/equipment_printer_loop1.wav",
	sonFin = "buttons/bell1.wav",
}
C.Ramette = { classe = "kvn_fx_ramette", nom = "Ramette de papier", modele = "models/dimitri/kobralost/paper.mdl", prix = 2500, max = 3, quantite = 5 }
C.Film = { classe = "kvn_fx_film", nom = "Film holographique", modele = "models/props_lab/box01a.mdl", prix = 4000, max = 3, quantite = 5 }
C.Enveloppe = { classe = "kvn_fx_enveloppe", modele = "models/player/spike/envelope.mdl" }
C.CategorieF4 = "Faussaire"







C.Tenues = {
	{ id = "costume_ouvert", nom = "Costume ouvert", genre = "", modele = "models/player/suits/group1/male_01_open.mdl" },
	{ id = "costume_cravate", nom = "Costume ouvert, cravate", genre = "", modele = "models/player/suits/group2/male_02_open_tie.mdl" },
	{ id = "costume_gilet", nom = "Costume ouvert · 2", genre = "", modele = "models/player/suits/group3/male_03_open.mdl" },
	{ id = "costume_ferme", nom = "Costume, cravate · 2", genre = "", modele = "models/player/suits/group1/male_04_open_tie.mdl" },
	{ id = "manteau", nom = "Costume, cravate · 3", genre = "", modele = "models/player/suits/group2/male_06_open_tie.mdl" },
	{ id = "chemise", nom = "Chemise", genre = "", modele = "models/player/suits/group1/male_07_shirt.mdl" },
	{ id = "chemise_cravate", nom = "Chemise, cravate", genre = "", modele = "models/player/suits/group2/male_08_shirt_tie.mdl" },
	{ id = "costume_ferme_2", nom = "Costume, cravate · 4", genre = "", modele = "models/player/suits/group3/male_09_open_tie.mdl" },
	{ id = "veste_sombre", nom = "Veste sombre", genre = "", modele = "models/player/suits/robber_open.mdl" },
	{ id = "chemise_sombre", nom = "Chemise sombre", genre = "", modele = "models/player/suits/robber_shirt.mdl" },
	{ id = "chemise_sombre_cravate", nom = "Chemise sombre, cravate", genre = "", modele = "models/player/suits/robber_tie.mdl" },
	{ id = "smoking", nom = "Smoking", genre = "", modele = "models/player/tuxmale_01player.mdl" },
	{ id = "smoking_2", nom = "Smoking · 2", genre = "", modele = "models/player/tuxmale_05player.mdl" },



	{ id = "ville_h1", nom = "Tenue de ville · 1", genre = "", modele = "models/player/group01/male_01.mdl" },
	{ id = "ville_h2", nom = "Tenue de ville · 2", genre = "", modele = "models/player/group01/male_04.mdl" },
	{ id = "ville_h3", nom = "Tenue de ville · 3", genre = "", modele = "models/player/group01/male_08.mdl" },
	{ id = "decontracte_h", nom = "Tenue décontractée", genre = "", modele = "models/smalls_civilians/pack2/male/leatherjacket/male_01_leather_jacket_pm.mdl" },
}
KvnFx.TenueParId = {}
for _, t in ipairs(C.Tenues) do KvnFx.TenueParId[t.id] = t end

KvnFx.OP = {

	PRESSING_DEMANDE = 1,
	COMMANDER = 2,
	ANNULER = 3,
	ATELIER_OUVERT = 4,
	ACCEPTER = 5,
	REFUSER = 6,
	TARIFS = 7,
	PRESSE_IMPRIMER = 20,
	PRESSE_FERMER = 21,
	PRESSE_CLIENT = 22,

	PRESSING = 101,
	PRESSE_OUVRIR = 120,
	PRESSE_ETAT = 121,
	COUVERTURE = 130,
	CARTE_VUE = 131,
}





function KvnFx.Euros(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local signe = ""
	if s:sub(1, 1) == "-" then signe, s = "-", s:sub(2) end
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1\194\160%2") until k == 0
	return signe .. s .. "\194\160$"
end


function KvnFx.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end


function KvnFx.Texte(v, max)
	if type(v) ~= "string" then return nil end
	v = string.gsub(string.sub(v, 1, max * 4), "[%z\1-\31\127]", " ")
	v = string.match(KvnFx.Tronquer(v, max), "^%s*(.-)%s*$")
	if v == "" then return nil end
	return v
end




function KvnFx.TrouverMetier()
	for i, job in pairs(RPExtraTeams or {}) do
		if job.command == C.CommandeMetier then
			KvnFx.TEAM = i
			return i
		end
	end
end

function KvnFx.EstFaussaire(ply)
	return KvnFx.TEAM ~= nil and IsValid(ply) and ply:Team() == KvnFx.TEAM
end


local function declarerEntites()
	if not DarkRP or not DarkRP.createEntity then return end
	if not KvnFx.TrouverMetier() then
		MsgC(Color(240, 106, 90), "[Kaven Faussaire] ", Color(230, 240, 238), "aucun métier avec la commande /"
			.. C.CommandeMetier .. " : le côté faussaire est désactivé (la couverture reste gérée).\n")
		return
	end
	local existe = false
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	for _, c in ipairs(cats and cats.entities or {}) do
		if c.name == C.CategorieF4 then existe = true break end
	end
	if not existe then
		DarkRP.createCategory({
			name = C.CategorieF4, categorises = "entities", startExpanded = true,
			color = Color(242, 181, 68), sortOrder = 40,
			canSee = function(ply) return KvnFx.EstFaussaire(ply) end,
		})
	end
	for _, e in ipairs({ C.Presse, C.Ramette, C.Film }) do
		DarkRP.createEntity(e.nom, {
			ent = e.classe, model = e.modele, price = e.prix, max = e.max,
			cmd = "acheter_" .. string.gsub(e.classe, "^kvn_fx_", ""),
			allowed = { KvnFx.TEAM }, category = C.CategorieF4,
		})
	end
end

hook.Add("loadCustomDarkRPItems", "KvnFx_Entites", function() declarerEntites() end)



local NOM = "kvn_fx"
local ANTIFLOOD, JSON_MAX = 8, 16384
if SERVER then util.AddNetworkString(NOM) end

function KvnFx.Envoyer(op, tbl, cible)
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
		elseif cible ~= nil and not IsValid(cible) then
			return
		end
	end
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
	if SERVER then
		if not IsValid(ply) then return end
		local t = CurTime()
		local jetons = math.min(ANTIFLOOD, (ply.KvnFxJetons or ANTIFLOOD) + (t - (ply.KvnFxJetonsT or t)) * ANTIFLOOD)
		ply.KvnFxJetonsT = t
		if jetons < 1 then ply.KvnFxJetons = jetons return end
		ply.KvnFxJetons = jetons - 1
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > JSON_MAX or n * 8 > len then return end
	local f = KvnFx.Recevoir[op]


	local max = JSON_MAX
	if SERVER then
		if not f then return end
		max = op == KvnFx.OP.PRESSE_IMPRIMER and C.SignatureMax + 2048 or 4096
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

