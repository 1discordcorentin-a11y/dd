-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_hud.lua
local CONFIG = BsppLance.Config
local S = BsppLance.S

local THEME = BsppLance.Theme
local TEXTE, DOUX = THEME.Texte, THEME.Doux
local AMBRE, BLEU = THEME.Ambre, THEME.Bleu
local ROUGE = Color(226, 66, 54)

net.Receive("bspp/lance/points", function()
	local taille = net.ReadUInt(16)
	local json = util.Decompress(net.ReadData(taille))
	BsppLance.DefinirPoints(json and util.JSONToTable(json) or {})
end)

hook.Add("InitPostEntity", "bspp/lance/demander-points", function()
	net.Start("bspp/lance/demande-points")
	net.SendToServer()
end)

net.Receive("bspp/lance/notification", function()
	local texte = net.ReadString()
	local erreur = net.ReadBool()

	notification.AddLegacy(texte, erreur and NOTIFY_ERROR or NOTIFY_GENERIC, 5)
	surface.PlaySound(erreur and "buttons/button10.wav" or "buttons/button14.wav")
end)

hook.Add("NetworkEntityCreated", "bspp/lance/reconnaitre-borne", function(ent)
	if CONFIG.ModelesBornes[string.lower(ent:GetModel() or "")] then BsppLance.Bornes[ent] = true end
end)

local function TexteSortie(point)
	local tenu = BsppLance.TuyauTenu(LocalPlayer())

	if tenu and tenu:GetPompe() == point.ent and tenu:GetLigne() == point.indice then
		return "Ranger la lance " .. point.indice
	end

	if BsppLance.TuyauDe(point.ent, point.indice) then return end

	return "Prendre la lance " .. point.indice
end

local function TexteAspiration(point)
	local tuyau = BsppLance.TuyauDe(point.ent, BsppLance.LIGNE_ALIMENTATION)
	if not tuyau then return "Prendre le tuyau pour la borne" end
	if tuyau:GetBorneOuverte() then return end

	return "Ranger le tuyau de la borne"
end

local function TexteBorne(point)
	for tuyau in BsppLance.Iterer(BsppLance.Tuyaux) do
		if tuyau:GetExtremite() == point.ent then
			return tuyau:GetBorneOuverte() and "Fermer la borne" or "Ouvrir la borne"
		end
	end

	local tenu = BsppLance.TuyauTenu(LocalPlayer())
	if tenu and tenu:EstAlimentation() then return "Brancher le tuyau" end
end

local TEXTES = {
	sortie = TexteSortie,
	aspiration = TexteAspiration,
	borne = TexteBorne,
	panneau = function() return "Régler la pompe" end,
	posee = function() return "Ramasser" end,
}

local function DessinerInvite(point)
	local texte = TEXTES[point.genre](point)
	if not texte then return end

	local ecran = point.pos:ToScreen()
	if not ecran.visible then return end

	BsppLance.DessinerTouche("E", texte, ecran.x, ecran.y - S(58))
end

local function CouleurPression(pression)
	if pression > CONFIG.PressionDanger then return ROUGE end
	if pression < 50 then return AMBRE end

	return TEXTE
end

local function DessinerLance(arme)
	local tuyau = arme:GetTuyau()
	if not IsValid(tuyau) or not IsValid(tuyau:GetPompe()) then return end

	local pompe = tuyau:GetPompe()
	local w, h = S(430), S(112)
	local x, y = ScrW() / 2 - w / 2, ScrH() - h - S(36)

	BsppLance.DessinerPlaque(x, y, w, h, S(8), THEME.FondLeger)

	if tuyau:EstAlimentation() then
		draw.SimpleText("Tuyau d'alimentation", "BsppLanceValeur", x + w / 2, y + S(34), TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(
			"E sur une borne pour brancher   |   R pour poser",
			"BsppLancePetit", x + w / 2, y + S(76), DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)

		return
	end

	local ligne = tuyau:GetLigne()
	local ouverte = arme:GetOuvert()
	local pression = ouverte and arme:EtatJetBspp() or pompe:Pression(ligne)
	local couleur = ouverte and CouleurPression(pression) or TEXTE

	draw.RoundedBox(S(3), x + S(14), y + S(16), S(6), S(50), CONFIG.CouleursLignes[ligne])
	draw.SimpleText(BsppLance.TexteBars(BsppLance.Bars(pression)), "BsppLanceGrand", x + S(32), y + S(12), couleur)
	draw.SimpleText(ouverte and "bars à la lance" or "bars dans le tuyau", "BsppLancePetit", x + S(32), y + S(50), DOUX)

	draw.SimpleText(
		BsppLance.Modes[arme:GetMode()].nom .. (pompe:MousseActive(ligne) and " + mousse" or ""),
		"BsppLanceSous", x + w - S(16), y + S(16), TEXTE, TEXT_ALIGN_RIGHT
	)

	local alimentee = BsppLance.EstAlimentee(pompe)

	local capaciteEau = pompe:CapaciteEau()		-- 31/12 (Liberty Paris) : réserve par engin

	if capaciteEau > 0 then
		local part = pompe:GetEau() / capaciteEau
		local largeurEau = S(170)
		draw.RoundedBox(S(3), x + w - S(16) - largeurEau, y + S(46), largeurEau, S(10), THEME.Trait)
		draw.RoundedBox(S(3), x + w - S(16) - largeurEau, y + S(46), largeurEau * part, S(10), part < 0.25 and ROUGE or BLEU)
	else
		draw.SimpleText(
			alimentee and "Borne ouverte" or "Pas de borne ouverte", "BsppLancePetit", x + w - S(16), y + S(48),
			alimentee and BLEU or ROUGE, TEXT_ALIGN_RIGHT
		)
	end

	local aide = "Clic gauche : ouvrir   |   Clic droit : type de jet   |   R : poser"
	if ouverte and pression > CONFIG.PressionDanger then aide = "TROP DE PRESSION : accroupis-toi !" end
	if pression < 5 then aide = "Pas d'eau : ouvre le refoulement " .. ligne .. " au tableau de pompe" end

	if capaciteEau <= 0 and not alimentee then aide = "Pas d'eau : branche le camion sur une borne incendie et ouvre-la" end

	draw.SimpleText(aide, "BsppLancePetit", x + w / 2, y + S(90), DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local INTERVALLE_VISEE = 0.05
local pointVise, prochaineVisee = nil, 0

local function PointActuel(ply)
	if RealTime() >= prochaineVisee then
		prochaineVisee = RealTime() + INTERVALLE_VISEE
		pointVise = BsppLance.PointVise(ply)
	end

	if pointVise and IsValid(pointVise.ent) then return pointVise end
end

hook.Add("HUDPaint", "bspp/lance/interface", function()
	local ply = LocalPlayer()
	if not ply:Alive() or ply:InVehicle() then return end

	local arme = ply:GetActiveWeapon()
	if IsValid(arme) and arme.EstTuyauBsppLance then DessinerLance(arme) end
	if IsValid(BsppLance.Fenetre) or not BsppLance.PeutUtiliser(ply) then return end

	local point = PointActuel(ply)
	if point then DessinerInvite(point) end
end)

local function Marqueur(pos, texte, couleur)
	local ecran = pos:ToScreen()
	if not ecran.visible then return end

	draw.RoundedBox(S(6), ecran.x - S(6), ecran.y - S(6), S(12), S(12), couleur)
	draw.SimpleTextOutlined(
		texte, "BsppLancePetit", ecran.x, ecran.y - S(18), TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black
	)
end

function BsppLance.DessinerPointsOutil()
	for pompe in BsppLance.Iterer(BsppLance.Pompes) do
		local points, camion = pompe:PointsModele(), pompe:GetParent()

		if points and IsValid(camion) then
			for i, sortie in ipairs(points.sorties) do
				Marqueur(camion:LocalToWorld(sortie.pos), "Lance " .. i, CONFIG.CouleursLignes[i])
			end

			if points.panneau then Marqueur(camion:LocalToWorld(points.panneau.pos), "Panneau", TEXTE) end

			if points.aspiration then
				Marqueur(camion:LocalToWorld(points.aspiration.pos), "Arrivée d'eau", CONFIG.CouleurAlimentation)
			end
		end
	end

	for borne in BsppLance.Iterer(BsppLance.Bornes) do
		Marqueur(BsppLance.PosBorne(borne), "Borne", ROUGE)
	end
end

