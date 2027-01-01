-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/sh_outils.lua
local CONFIG = BsppLance.Config

BsppLance.MAX_LIGNES = 4
BsppLance.LIGNE_ALIMENTATION = 0
BsppLance.TEMP_AMBIANTE = 20
BsppLance.TEMP_PANNE = 110

BsppLance.CMD = {
	PRISE = 1,
	REGIME = 2,
	CITERNE = 3,
	BORNE = 4,
	REMPLISSAGE = 5,
	LIGNE = 6,
	MOUSSE = 7,
	ARRET = 8,
}

BsppLance.ACTION = {
	PRENDRE_LANCE = 1,
	RANGER = 2,
	POMPE = 3,
	TUYAU_BORNE = 4,
	BORNE = 5,
	RAMASSER = 6,
	DEBRANCHER = 7,
	EXTINCTEUR_EAU = 8,
	EXTINCTEUR_POUDRE = 9,
	RANGER_EXTINCTEUR = 10,
}

function BsppLance.DefinirPoints(points)
	BsppLance.Points = setmetatable(points, {__index = BsppLance.PointsParDefaut})
end

BsppLance.DefinirPoints(BsppLance.Points or {})
BsppLance.Pompes = BsppLance.Pompes or {}
BsppLance.Tuyaux = BsppLance.Tuyaux or {}
BsppLance.Posees = BsppLance.Posees or {}
BsppLance.Bornes = BsppLance.Bornes or {}

function BsppLance.Iterer(registre)
	for ent in pairs(registre) do
		if not IsValid(ent) then registre[ent] = nil end
	end

	return pairs(registre)
end

local metiersAcceptes = {}

local function MetierAccepte(equipe)
	local accepte = metiersAcceptes[equipe]
	if accepte ~= nil then return accepte end

	local metier = string.lower(team.GetName(equipe) or "")
	accepte = false

	for _, mot in ipairs(CONFIG.MotsMetiers) do
		if string.find(metier, mot, 1, true) then
			accepte = true

			break
		end
	end

	metiersAcceptes[equipe] = accepte

	return accepte
end

function BsppLance.PeutUtiliser(ply)
	if CONFIG.ToutLeMonde or CONFIG.SuperAdmins and ply:IsSuperAdmin() then return true end

	return MetierAccepte(ply:Team())
end

function BsppLance.PeutConfigurer(ply)
	return CONFIG.GroupesOutil[ply:GetUserGroup()] == true
end

local R_LANCE = 100 / 150 ^ 2
local R_TUYAU = 70 / 150 ^ 2
local R_VANNE = 0.0003
local R_POMPE = 0.0001
local R_BORNE = 0.00002
local OUVERTURE_MIN = 0.02

function BsppLance.PressionLance(debit, coefDebit)
	local debitNominal = debit / (coefDebit or 1)

	return R_LANCE * debitNominal ^ 2
end

function BsppLance.CalculerPompe(etat)
	local resultat = {}
	local entree = 0

	if etat.borne then
		local chute = R_BORNE * etat.debitPrecedent ^ 2
		entree = math.max(0, CONFIG.PressionBorne - chute)
	end

	local conductance = 0
	local conductances = {}

	for i, ligne in pairs(etat.lignes) do
		local ouverte = ligne.lance and ligne.vanne > OUVERTURE_MIN

		if ouverte then
			local rVanne = R_VANNE / ligne.vanne ^ 4
			local rLance = R_LANCE / ligne.coef ^ 2
			conductances[i] = 1 / math.sqrt(rVanne + R_TUYAU + rLance)
			conductance = conductance + conductances[i]
		end
	end

	local alimentee = etat.citerne or etat.borne
	local poussee = 0

	if etat.prise and alimentee then
		poussee = CONFIG.PressionMaxPompe * (etat.regime / CONFIG.RegimeMax) ^ 2
	end

	local pression = (entree + poussee) / (1 + R_POMPE * conductance ^ 2)
	local debitTotal = 0

	for i, ligne in pairs(etat.lignes) do
		local debit = (conductances[i] or 0) * math.sqrt(pression)
		local perteVanne = 0

		if debit > 0 then perteVanne = R_VANNE / ligne.vanne ^ 4 * debit ^ 2 end

		resultat[i] = {
			pression = ligne.vanne > OUVERTURE_MIN and pression - perteVanne or 0,
			debit = debit,
		}
		debitTotal = debitTotal + debit
	end

	return pression, entree, debitTotal, resultat
end

local COEF_VITESSE = 110
local GRAVITE = 600
local PAS_TRAJET = 0.1
local PAS_MAX = 27
local CHUTE_PAS = Vector(0, 0, GRAVITE * PAS_TRAJET * PAS_TRAJET / 2)

BsppLance.GRAVITE_JET = GRAVITE

function BsppLance.VitesseJet(pressionLance, mode)
	local portee = BsppLance.Modes[mode].portee

	return COEF_VITESSE * math.sqrt(math.max(pressionLance, 0)) * portee
end

local trajetTrace = {}
local trajetData = {output = trajetTrace, mask = MASK_SHOT}

function BsppLance.Trajectoire(origine, direction, vitesse, filtre, visiter)
	local pos = Vector(origine)
	local vel = direction * vitesse
	local distance = 0

	trajetData.filter = filtre

	for _ = 1, PAS_MAX do
		local suivant = pos + vel * PAS_TRAJET - CHUTE_PAS
		trajetData.start = pos
		trajetData.endpos = suivant
		util.TraceLine(trajetData)

		distance = distance + trajetTrace.HitPos:Distance(pos)
		if visiter then visiter(trajetTrace.HitPos, distance) end
		if trajetTrace.Hit then return trajetTrace, vel end

		pos = suivant
		vel.z = vel.z - GRAVITE * PAS_TRAJET
	end

	return nil, vel
end

function BsppLance.OrigineJet(ply)
	local oeil = ply:GetShootPos()
	local ang = ply:EyeAngles()
	local decalage = CONFIG.SortieJetVue
	local voulu = oeil + ang:Forward() * decalage.x + ang:Right() * decalage.y + ang:Up() * decalage.z
	local trace = util.TraceLine({start = oeil, endpos = voulu, filter = ply, mask = MASK_SHOT})

	return trace.Hit and oeil or voulu, ang:Forward()
end

local RAYON_PRISE = 13
local RAYON_PANNEAU = 24
local RAYON_BORNE = 26
local RAYON_POSEE = 22
local PORTEE_RECHERCHE = 700 ^ 2
local PORTEE_BORNE = 300 ^ 2

local function TesterPoint(meilleur, oeil, visee, cible, rayon, genre, ent, indice)
	local vers = cible - oeil
	local avant = vers:Dot(visee)
	if avant < 0 or avant > CONFIG.DistanceUtilisation then return end

	local ecart = (vers - visee * avant):Length()
	local score = ecart / rayon
	if score > 1 or score >= meilleur.score then return end

	meilleur.score = score
	meilleur.genre = genre
	meilleur.ent = ent
	meilleur.indice = indice
	meilleur.pos = cible
end

BsppLance.ARME_EXTINCTEUR = "bspp_extincteur"

function BsppLance.ExtincteurDe(ply)
	local arme = ply:GetWeapon(BsppLance.ARME_EXTINCTEUR)
	if IsValid(arme) then return arme end
end

function BsppLance.StockExtincteur(pompe, genre)
	return pompe:GetNWInt("bspp_extincteur" .. genre)
end

function BsppLance.DotationExtincteur(pompe, genre)
	local points = pompe:PointsModele()
	local propre = points and points.extincteurs and points.extincteurs[genre]

	return propre or CONFIG.Extincteurs[genre].dotation
end

local panneauxParPoints = setmetatable({}, {__mode = "k"})

function BsppLance.PanneauxDe(points)
	local liste = panneauxParPoints[points]
	if liste then return liste end

	liste = {points.panneau}

	for _, panneau in ipairs(points.panneaux or {}) do
		liste[#liste + 1] = panneau
	end

	panneauxParPoints[points] = liste

	return liste
end

local function TesterPompe(meilleur, oeil, visee, pompe)
	local points = pompe:PointsModele()
	local camion = pompe:GetParent()
	if not points or not IsValid(camion) then return end
	if camion:GetPos():DistToSqr(oeil) > PORTEE_RECHERCHE then return end

	for i, sortie in ipairs(points.sorties) do
		TesterPoint(meilleur, oeil, visee, camion:LocalToWorld(sortie.pos), RAYON_PRISE, "sortie", pompe, i)
	end

	if points.aspiration then
		local pos = camion:LocalToWorld(points.aspiration.pos)
		TesterPoint(meilleur, oeil, visee, pos, RAYON_PRISE, "aspiration", pompe)
	end

	for _, panneau in ipairs(BsppLance.PanneauxDe(points)) do
		TesterPoint(meilleur, oeil, visee, camion:LocalToWorld(panneau.pos), RAYON_PANNEAU, "panneau", pompe)
	end
end

function BsppLance.TuyauSurBorne(borne)
	for tuyau in BsppLance.Iterer(BsppLance.Tuyaux) do
		if tuyau:GetExtremite() == borne then return tuyau end
	end
end

function BsppLance.PresDe(ply, ent)
	local oeil = ply:GetShootPos()

	return ent:NearestPoint(oeil):Distance(oeil) <= CONFIG.DistanceMenu
end

function BsppLance.PointVise(ply, direction)
	local oeil = ply:GetShootPos()
	local visee = direction or ply:GetAimVector()
	local meilleur = {score = 2}

	for pompe in BsppLance.Iterer(BsppLance.Pompes) do
		TesterPompe(meilleur, oeil, visee, pompe)
	end

	for posee in BsppLance.Iterer(BsppLance.Posees) do
		TesterPoint(meilleur, oeil, visee, posee:GetPos(), RAYON_POSEE, "posee", posee)
	end

	for borne in BsppLance.Iterer(BsppLance.Bornes) do
		if borne:GetPos():DistToSqr(oeil) < PORTEE_BORNE then
			TesterPoint(meilleur, oeil, visee, BsppLance.PosBorne(borne), RAYON_BORNE, "borne", borne)
		end
	end

	if meilleur.genre then return meilleur end
end

BsppLance.SORTIE_BORNE = Vector(-18.64, -9.7, 28.62)

local ANGLE_SORTIE = Angle(15, -90, 0)

function BsppLance.DirBorne(borne)
	return borne:LocalToWorldAngles(ANGLE_SORTIE):Forward()
end

function BsppLance.PosBorne(borne)
	return borne:LocalToWorld(BsppLance.SORTIE_BORNE)
end

function BsppLance.TuyauDe(pompe, ligne)
	for tuyau in BsppLance.Iterer(BsppLance.Tuyaux) do
		if tuyau:GetPompe() == pompe and tuyau:GetLigne() == ligne then return tuyau end
	end
end

function BsppLance.TuyauTenu(ply)
	for tuyau in BsppLance.Iterer(BsppLance.Tuyaux) do
		if tuyau:GetExtremite() == ply then return tuyau end
	end
end

local function FreinerTuyau(ply, mv)
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or not arme.EstTuyauBsppLance then return end

	local tuyau = arme:GetTuyau()
	if not IsValid(tuyau) then return end

	if arme:OuvertEtSousPression() then
		local lent = mv:GetMaxClientSpeed() * CONFIG.RalentissementJet
		mv:SetMaxClientSpeed(lent)
		mv:SetMaxSpeed(lent)
	end

	local ecart = mv:GetOrigin() - tuyau:PosDepart()
	if ecart:Length() < tuyau:LongueurMax() then return end

	ecart:Normalize()
	local vel = mv:GetVelocity()
	local fuite = vel:Dot(ecart)
	if fuite > 0 then mv:SetVelocity(vel - ecart * (fuite + 30)) end
end

hook.Add("SetupMove", "bspp/lance/retenir-porteur", FreinerTuyau)

for genre, infos in ipairs(CONFIG.Extincteurs) do
	scripted_ents.Register({
		Type = "anim",
		Base = "bspp_extincteur_pose",
		PrintName = infos.nom,
		Category = "Sapeurs-Pompiers de Paris",
		Spawnable = true,
		AdminOnly = true,
		IndexGenre = genre,
		IconOverride = "entities/bspp_extincteur_" .. infos.id .. ".png",
	}, "bspp_extincteur_" .. infos.id)
end

