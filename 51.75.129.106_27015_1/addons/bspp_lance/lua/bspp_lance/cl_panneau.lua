-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_panneau.lua
local CONFIG = BsppLance.Config
local CMD = BsppLance.CMD

local LARGEUR, HAUTEUR = 1240, 760
local ENTETE = 70

local ALU = Color(186, 191, 196)
local ALU_CLAIR = Color(212, 216, 220)
local ALU_SURVOL = Color(232, 235, 238)
local BROSSE = Color(255, 255, 255, 16)
local BORD = Color(112, 118, 125)
local CREUX = Color(48, 52, 57)
local ECRAN = Color(20, 23, 26)
local BLANC = Color(246, 247, 248)
local NOIR = Color(24, 26, 29)
local GRIS = Color(74, 80, 87)
local ROUGE = Color(206, 32, 30)
local ROUGE_PLAQUE = Color(176, 20, 26)
local ROUGE_SURVOL = Color(232, 52, 44)
local JAUNE = Color(250, 204, 20)
local VERT = Color(70, 200, 96)
local VERT_FONCE = Color(20, 116, 52)
local AMBRE = Color(240, 172, 44)
local AMBRE_FONCE = Color(160, 88, 0)
local BLEU = Color(40, 116, 200)
local MOUSSE = Color(236, 226, 190)
local CADRAN = Color(250, 249, 244)
local ETEINT = Color(96, 102, 108)
local LOGO = Material("bspp_lance/logo_bspp.png", "smooth mips")

local echelle = 1

local function S(valeur)
	return math.Round(valeur * echelle)
end

local function CreerPolices()
	echelle = math.min(ScrW() / 1920, ScrH() / 1080) * 1.1
	echelle = math.Clamp(echelle, 0.6, 2.2)

	local polices = {
		Titre = {30, 800},
		Sous = {19, 700},
		Texte = {18, 500},
		Petit = {15, 600},
		Valeur = {26, 800},
		Grand = {38, 800},
		MenuTexte = {17, 600},
		MenuPetit = {14, 500},
		ListeTexte = {16, 500},
		ListePetit = {14, 500},
		ListeTitre = {12, 800},
	}

	for nom, infos in pairs(polices) do
		surface.CreateFont("BsppLance" .. nom, {
			font = "Roboto",
			size = S(infos[1]),
			weight = infos[2],
			extended = true,
		})
	end

	surface.CreateFont("BsppLanceCadran", {font = "Roboto", size = 26, weight = 800, extended = true})
	surface.CreateFont("BsppLanceCadranPetit", {font = "Roboto", size = 18, weight = 700, extended = true})
end

CreerPolices()
hook.Add("OnScreenSizeChanged", "bspp/lance/polices", CreerPolices)

BsppLance.S = S

local ANGLE_DEBUT, ANGLE_TOTAL = 135, 270
local disques = {}

local function Disque(x, y, rayon, couleur)
	local cle = x .. ":" .. y .. ":" .. rayon
	local points = disques[cle]

	if not points then
		if table.Count(disques) > 120 then disques = {} end

		points = {}

		for i = 0, 47 do
			local a = i / 48 * math.pi * 2
			points[#points + 1] = {x = x + math.cos(a) * rayon, y = y + math.sin(a) * rayon}
		end

		disques[cle] = points
	end

	draw.NoTexture()
	surface.SetDrawColor(couleur)
	surface.DrawPoly(points)
end

local function Trait(x, y, angle, depart, fin, epaisseur, couleur)
	local a = math.rad(angle)
	local milieu = (depart + fin) / 2

	draw.NoTexture()
	surface.SetDrawColor(couleur)
	surface.DrawTexturedRectRotated(
		x + math.cos(a) * milieu,
		y + math.sin(a) * milieu,
		fin - depart,
		epaisseur,
		-angle
	)
end

local function FondManometre(x, y, rayon, infos)
	Disque(x, y, rayon, BORD)
	Disque(x, y, rayon * 0.94, NOIR)
	Disque(x, y, rayon * 0.89, CADRAN)

	local graduations = infos.max / infos.pas * 2

	for i = 0, graduations do
		local part = i / graduations
		local majeure = i % 2 == 0
		local danger = part * infos.max >= infos.rouge
		local angle = ANGLE_DEBUT + ANGLE_TOTAL * part
		local teinte = danger and ROUGE or NOIR

		Trait(x, y, angle, rayon * (majeure and 0.7 or 0.77), rayon * 0.85, rayon * (majeure and 0.035 or 0.02), teinte)

		if majeure then
			local a = math.rad(angle)
			local tx, ty = x + math.cos(a) * rayon * 0.56, y + math.sin(a) * rayon * 0.56
			draw.SimpleText(
				math.Round(part * infos.max), infos.policePetite, tx, ty, teinte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)
		end
	end

	draw.SimpleText(
		infos.unite, infos.policePetite, x, y + rayon * 0.3, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
end

local function AiguilleManometre(x, y, rayon, valeur, infos)
	local part = math.Clamp(valeur / infos.max, 0, 1.03)
	Trait(x, y, ANGLE_DEBUT + ANGLE_TOTAL * part, -rayon * 0.16, rayon * 0.74, rayon * 0.05, ROUGE)
	Disque(x, y, rayon * 0.1, NOIR)

	draw.SimpleText(
		BsppLance.TexteBars(valeur), infos.police, x, y + rayon * 0.62, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
end

local function Manometre(x, y, rayon, valeur, infos)
	FondManometre(x, y, rayon, infos)
	AiguilleManometre(x, y, rayon, valeur, infos)
end

local function Amortir(panneau, cle, cible)
	panneau.lisse = panneau.lisse or {}
	panneau.lisse[cle] = Lerp(math.min(FrameTime() * 7, 1), panneau.lisse[cle] or cible, cible)

	return panneau.lisse[cle]
end

local function Envoyer(pompe, cmd, ligne, valeur)
	if not IsValid(pompe) then return end

	net.Start("bspp/lance/commande")
	net.WriteEntity(pompe)
	net.WriteUInt(cmd, 4)
	net.WriteUInt(ligne, 3)
	net.WriteFloat(valeur)
	net.SendToServer()
end

local function Plaque(x, y, w, h, texte, police)
	draw.RoundedBox(S(3), x, y, w, h, ROUGE_PLAQUE)
	draw.SimpleText(
		texte, police or "BsppLanceSous", x + w / 2, y + h / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
end

local function Rond(x, y, rayon, couleur)
	draw.RoundedBox(rayon, x - rayon, y - rayon, rayon * 2, rayon * 2, couleur)
end

local function Vis(x, y)
	Rond(x, y, S(5), BORD)
	Rond(x, y, S(4), ALU_SURVOL)
	Trait(x, y, 35, -S(3), S(3), math.max(1, S(1)), GRIS)
end

local function Cadre(x, y, w, h)
	draw.RoundedBox(S(5), x, y, w, h, BORD)
	draw.RoundedBox(S(5), x + 1, y + 1, w - 2, h - 2, ALU_CLAIR)
end

local function Voyant(x, y, rayon, allume, couleur)
	Rond(x, y, rayon, BORD)
	Rond(x, y, rayon * 0.82, CREUX)
	Rond(x, y, rayon * 0.68, allume and couleur or ETEINT)
	if allume then Rond(x - rayon * 0.2, y - rayon * 0.2, rayon * 0.22, BLANC) end
end

local function Bouton(parent, x, y, w, h, infos)
	local bouton = vgui.Create("DButton", parent)
	bouton:SetPos(S(x), S(y))
	bouton:SetSize(S(w), S(h))
	bouton:SetText("")

	function bouton:Paint(largeur, hauteur)
		local survol = self:IsHovered()

		if infos.urgence then
			draw.RoundedBox(S(5), 0, 0, largeur, hauteur, NOIR)
			draw.RoundedBox(S(5), 2, 2, largeur - 4, hauteur - 4, JAUNE)
			local rayon = hauteur * 0.4
			Rond(S(52), hauteur / 2 + S(2), rayon, NOIR)
			Rond(S(52), hauteur / 2, rayon, ROUGE_PLAQUE)
			Rond(S(52), hauteur / 2 - S(2), rayon * 0.84, survol and ROUGE_SURVOL or ROUGE)
			draw.SimpleText(
				infos.texte, "BsppLanceValeur", (largeur + S(80)) / 2, hauteur / 2, NOIR,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)

			return
		end

		if infos.plein then
			draw.RoundedBox(S(4), 0, 0, largeur, hauteur, BLANC)
			draw.RoundedBox(S(4), 2, 2, largeur - 4, hauteur - 4, survol and ROUGE_SURVOL or ROUGE_PLAQUE)
			draw.SimpleText(
				infos.texte, "BsppLanceSous", largeur / 2, hauteur / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)

			return
		end

		local actif = infos.actif and infos.actif() or false
		draw.RoundedBox(S(4), 0, 0, largeur, hauteur, BORD)
		draw.RoundedBox(S(4), 1, 1, largeur - 2, hauteur - 2, survol and ALU_SURVOL or ALU)
		Voyant(S(22), hauteur / 2, S(12), actif, infos.couleur)
		draw.SimpleText(infos.texte, "BsppLanceSous", S(42), hauteur / 2, NOIR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if infos.etats then
			draw.SimpleText(
				actif and infos.etats[1] or infos.etats[2], "BsppLancePetit", largeur - S(12), hauteur / 2,
				actif and VERT_FONCE or GRIS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
			)
		end
	end

	function bouton:DoClick()
		infos.clic(not (infos.actif and infos.actif()))
	end

	return bouton
end
local INTERVALLE_ENVOI = 0.08
local DELAI_ECHO = 0.5

local function Levier(parent, x, y, w, h, infos)
	local levier = vgui.Create("DPanel", parent)
	levier:SetPos(S(x), S(y))
	levier:SetSize(S(w), S(h))
	levier:SetCursor("hand")
	levier.valeur = infos.lire()

	function levier:Poser()
		local mx, my = self:CursorPos()
		local part = infos.horizontal and mx / self:GetWide() or 1 - my / self:GetTall()
		self.valeur = math.Clamp(math.Remap(part, 0.06, 0.94, 0, 1), 0, 1)
		self.tenuJusque = CurTime() + DELAI_ECHO

		if CurTime() > (self.prochainEnvoi or 0) then
			self.prochainEnvoi = CurTime() + INTERVALLE_ENVOI
			infos.ecrire(self.valeur)
		end
	end

	function levier:OnMousePressed()
		if infos.actif and not infos.actif() then return end

		self.saisi = true
		self:MouseCapture(true)
		self:Poser()
	end

	function levier:OnMouseReleased()
		if not self.saisi then return end

		self.saisi = false
		self:MouseCapture(false)
		infos.ecrire(self.valeur)
	end

	function levier:OnMouseWheeled(delta)
		if infos.actif and not infos.actif() then return end

		self.valeur = math.Clamp(self.valeur + delta * 0.05, 0, 1)
		self.tenuJusque = CurTime() + DELAI_ECHO
		infos.ecrire(self.valeur)

		return true
	end

	function levier:Think()
		if self.saisi then
			self:Poser()
		elseif CurTime() > (self.tenuJusque or 0) then
			self.valeur = infos.lire()
		end
	end

	function levier:Paint(largeur, hauteur)
		local actif = not infos.actif or infos.actif()
		local part = Lerp(self.valeur, 0.06, 0.94)
		local teinte = actif and infos.couleur or ETEINT
		local rail = S(12)

		if infos.horizontal then
			local cy = hauteur / 2
			draw.RoundedBox(rail / 2, 0, cy - rail / 2, largeur, rail, CREUX)
			draw.RoundedBox(rail / 2, 0, cy - rail / 2, largeur * part, rail, teinte)
			draw.RoundedBox(S(4), largeur * part - S(13), cy - S(20), S(26), S(40), NOIR)
			draw.RoundedBox(S(3), largeur * part - S(10), cy - S(17), S(20), S(34), actif and ROUGE or ETEINT)
			draw.RoundedBox(0, largeur * part - S(1), cy - S(12), S(2), S(24), BLANC)

			return
		end

		local cx, py = largeur / 2, hauteur * (1 - part)
		draw.RoundedBox(rail / 2, cx - rail / 2, 0, rail, hauteur, CREUX)
		draw.RoundedBox(rail / 2, cx - rail / 2, py, rail, hauteur - py, teinte)

		for i = 0, 4 do
			draw.RoundedBox(0, cx + S(17), hauteur * (0.06 + 0.22 * i) - 1, S(i % 2 == 0 and 12 or 7), S(2), GRIS)
		end

		Rond(cx, py + S(2), S(15), NOIR)
		Rond(cx, py, S(14), actif and ROUGE or ETEINT)
		Rond(cx - S(4), py - S(4), S(4), actif and Color(255, 150, 140) or ALU)
	end

	return levier
end

local function TuyauxDe(pompe)
	local liste = {}

	for tuyau in BsppLance.Iterer(BsppLance.Tuyaux) do
		if tuyau:GetPompe() == pompe then liste[tuyau:GetLigne()] = tuyau end
	end

	return liste
end

function BsppLance.EstAlimentee(pompe)
	local alimentation = TuyauxDe(pompe)[BsppLance.LIGNE_ALIMENTATION]

	return alimentation ~= nil and alimentation:GetBorneOuverte()
end

-- 31/12 (Liberty Paris) : la tonne se lit sur la pompe (réserve par engin), plus sur le réglage commun.
local function AvecTonne(pompe)
	return pompe:CapaciteEau() > 0
end

local function Conseil(pompe, tuyaux)
	if pompe:GetPanne() then return "Surchauffe : pompe arrêtée jusqu'à 60 °C.", ROUGE end
	if not pompe:GetPrise() then return "Enclenche la prise de mouvement pour mettre la pompe en service.", AMBRE end

	local alimentation = tuyaux[BsppLance.LIGNE_ALIMENTATION]
	local borneOuverte = alimentation and alimentation:GetBorneOuverte()
	local eauCiterne = pompe:GetCiterne() and pompe:GetEau() > 0

	if not eauCiterne and not (borneOuverte and pompe:GetBorne()) then
		if AvecTonne(pompe) then return "Pas d'eau : ouvre « Tonne - pompe » ou alimente-toi sur une borne.", ROUGE end
		if not alimentation then return "Pas d'eau : tire le tuyau jaune à l'arrière du camion.", ROUGE end
		if not BsppLance.Bornes[alimentation:GetExtremite()] then return "Pas d'eau : branche le tuyau jaune sur une borne incendie.", ROUGE end
		if not borneOuverte then return "Pas d'eau : ouvre la borne incendie (E sur la borne).", ROUGE end

		return "Pas d'eau : ouvre « Borne - pompe ».", ROUGE
	end

	local sortie, ouverte = false, false

	for i = 1, BsppLance.MAX_LIGNES do
		if tuyaux[i] then
			sortie = true
			ouverte = ouverte or pompe:Vanne(i) > 0

			if pompe:Pression(i) >= CONFIG.PressionEclatement then
				return "Refoulement " .. i .. " : pression trop haute, le tuyau va éclater !", ROUGE
			end
		end
	end

	if not sortie then return "Pompe en service. Établis une lance.", VERT end
	if not ouverte then return "Lance établie : ouvre son refoulement pour envoyer l'eau.", AMBRE end

	if pompe:GetTemperature() > 80 then
		return "La pompe chauffe : fais couler une lance ou réduis l'accélérateur.", AMBRE
	end

	if pompe:GetSortie() < 120 then return "Pression faible : accélère (vise 10 à 13 bars).", AMBRE end
	if pompe:GetSortie() > 260 then return "Pression élevée : réduis l'accélérateur.", AMBRE end

	if AvecTonne(pompe) and pompe:GetEau() < pompe:CapaciteEau() * 0.25 and not borneOuverte then
		return "Tonne presque vide : alimente-toi sur une borne incendie.", AMBRE
	end

	return "Établissement alimenté, pression correcte.", VERT
end

local GRAND_MANO = {max = 25, rouge = 17, pas = 5, unite = "bar", police = "BsppLanceValeur", policePetite = "BsppLancePetit"}
local MANO_ENTREE = {max = 10, rouge = 8, pas = 2, unite = "bar", police = "BsppLanceValeur", policePetite = "BsppLancePetit"}

local function Niveau(x, y, w, h, part, couleur)
	draw.RoundedBox(S(3), x, y, w, h, NOIR)
	draw.RoundedBox(S(2), x + 2, y + 2, w - 4, h - 4, CREUX)
	draw.RoundedBox(S(2), x + 2, y + 2, (w - 4) * math.Clamp(part, 0, 1), h - 4, couleur)

	for i = 1, 3 do
		draw.RoundedBox(0, x + w * i / 4 - 1, y + 2, 2, h - 4, BLANC)
	end
end

local CARTE_X, CARTE_Y, CARTE_H, CARTE_ECART = 486, 84, 400, 12
local LARGEUR_CARTES = 724

local function NombreLignes(pompe)
	local points = pompe:PointsModele()

	return points and math.Clamp(#points.sorties, 1, BsppLance.MAX_LIGNES) or BsppLance.MAX_LIGNES
end

local function PlaceCarte(pompe, i)
	local nombre = NombreLignes(pompe)
	local largeur = (LARGEUR_CARTES - (nombre - 1) * CARTE_ECART) / nombre

	return CARTE_X + (i - 1) * (largeur + CARTE_ECART), largeur
end

local function ConstruireLigne(fenetre, pompe, i)
	local x, largeur = PlaceCarte(pompe, i)

	local function Etablie()
		return IsValid(pompe) and fenetre.tuyaux[i] ~= nil
	end

	Levier(fenetre, x + largeur / 2 - 34, CARTE_Y + 212, 68, 126, {
		couleur = BLEU,
		actif = Etablie,
		lire = function() return IsValid(pompe) and pompe:Vanne(i) or 0 end,
		ecrire = function(valeur) Envoyer(pompe, CMD.LIGNE, i, valeur) end,
	})

	Bouton(fenetre, x + 10, CARTE_Y + CARTE_H - 48, largeur - 20, 38, {
		texte = "MOUSSE",
		couleur = MOUSSE,
		etats = {"OUI", "NON"},
		actif = function() return IsValid(pompe) and pompe:MousseActive(i) end,
		clic = function(valeur) Envoyer(pompe, CMD.MOUSSE, i, valeur and 1 or 0) end,
	})
end

local function Cote(pompe, i)
	local points = pompe:PointsModele()
	local sortie = points and points.sorties[i]
	if not sortie then return "" end

	return sortie.cote or sortie.pos.y > 0 and "Gauche" or "Droite"
end

local function DessinerLigne(fenetre, pompe, i)
	local x, w = PlaceCarte(pompe, i)
	local y = S(CARTE_Y)
	x, w = S(x), S(w)

	Cadre(x, y, w, S(CARTE_H))
	Plaque(x + S(8), y + S(8), w - S(44), S(26), "REFOULEMENT " .. i, "BsppLancePetit")
	Voyant(x + w - S(19), y + S(21), S(11), fenetre.tuyaux[i] ~= nil, VERT)

	fenetre.manosLignes[i] = fenetre.manosLignes[i] or {
		max = 25, rouge = 17, pas = 5, unite = "bar", police = "BsppLanceSous", policePetite = "BsppLancePetit",
	}

	local pression = Amortir(fenetre, "ligne" .. i, BsppLance.Bars(pompe:Pression(i)))
	Manometre(x + w / 2, y + S(112), S(68), pression, fenetre.manosLignes[i])
	draw.SimpleText(Cote(pompe, i), "BsppLancePetit", x + S(12), y + S(186), GRIS)
	draw.SimpleText(
		BsppLance.Litres(pompe:DebitLigne(i)) .. " L/min", "BsppLancePetit", x + w - S(12), y + S(186), NOIR, TEXT_ALIGN_RIGHT
	)
	draw.SimpleText("O", "BsppLancePetit", x + w / 2 - S(56), y + S(212), GRIS, TEXT_ALIGN_CENTER)
	draw.SimpleText("F", "BsppLancePetit", x + w / 2 - S(56), y + S(322), GRIS, TEXT_ALIGN_CENTER)
end

local function DessinerGauche(fenetre, pompe)
	Cadre(S(24), S(84), S(448), S(288))
	Plaque(S(56), S(92), S(168), S(26), "ALIMENTATION")
	Plaque(S(272), S(92), S(168), S(26), "REFOULEMENT")
	Manometre(S(140), S(226), S(98), Amortir(fenetre, "entree", BsppLance.Bars(pompe:GetEntree())), MANO_ENTREE)
	Manometre(S(356), S(226), S(98), Amortir(fenetre, "sortie", BsppLance.Bars(pompe:GetSortie())), GRAND_MANO)
	draw.SimpleText(
		"Débit pompe : " .. BsppLance.Litres(pompe:GetDebit()) .. " L/min",
		"BsppLanceSous", S(248), S(340), NOIR, TEXT_ALIGN_CENTER
	)

	Cadre(S(24), S(384), S(448), S(152))
	Plaque(S(40), S(394), S(168), S(26), "ACCÉLÉRATEUR")
	draw.SimpleText(
		math.Round(Amortir(fenetre, "regime", pompe:GetRegime())) .. " tr/min",
		"BsppLanceValeur", S(456), S(393), NOIR, TEXT_ALIGN_RIGHT
	)
	draw.SimpleText("Ralenti", "BsppLancePetit", S(40), S(478), GRIS)
	draw.SimpleText("Plein régime", "BsppLancePetit", S(456), S(478), GRIS, TEXT_ALIGN_RIGHT)

	local temperature = pompe:GetTemperature()
	local chaude = temperature > 80
	draw.SimpleText("Temp. pompe", "BsppLanceTexte", S(40), S(504), NOIR)
	Niveau(S(160), S(504), S(224), S(20), temperature / BsppLance.TEMP_PANNE, chaude and ROUGE or AMBRE)
	draw.SimpleText(
		math.Round(temperature) .. " °C", "BsppLanceTexte", S(456), S(504), chaude and ROUGE_PLAQUE or NOIR, TEXT_ALIGN_RIGHT
	)
end

local function DessinerReserve(x, y, nom, valeur, capacite, couleur)
	draw.SimpleText(nom, "BsppLanceSous", x, y, NOIR)
	draw.SimpleText(
		BsppLance.Litres(valeur) .. " / " .. BsppLance.Litres(capacite) .. " L", "BsppLanceTexte",
		x + S(306), y, NOIR, TEXT_ALIGN_RIGHT
	)
	Niveau(x, y + S(24), S(306), S(24), valeur / capacite, couleur)
end

local function DessinerReserves(fenetre, pompe)
	local x, y = S(CARTE_X), S(496)
	local alimentation = fenetre.tuyaux[BsppLance.LIGNE_ALIMENTATION]

	Cadre(x, y, S(724), S(184))
	Plaque(x + S(12), y + S(10), S(168), S(26), AvecTonne(pompe) and "TONNE ET ÉMULSEUR" or "EAU ET ÉMULSEUR", "BsppLancePetit")
	if AvecTonne(pompe) then
		DessinerReserve(x + S(16), y + S(48), "Tonne", pompe:GetEau(), pompe:CapaciteEau(), BLEU)
	else
		local ouverte = alimentation ~= nil and alimentation:GetBorneOuverte()
		Voyant(x + S(36), y + S(76), S(18), ouverte, BLEU)
		draw.SimpleText(ouverte and "EAU DISPONIBLE" or "PAS D'EAU", "BsppLanceValeur", x + S(66), y + S(62), ouverte and NOIR or ROUGE_PLAQUE)
	end

	DessinerReserve(x + S(16), y + S(114), "Émulseur", pompe:GetMousse(), CONFIG.CapaciteMousse, MOUSSE)

	local texte, couleur = "Borne incendie : non branchée", GRIS

	if alimentation then
		local branchee = BsppLance.Bornes[alimentation:GetExtremite()] ~= nil
		texte, couleur = "Alimentation établie, à brancher sur la borne", AMBRE_FONCE
		if branchee then texte = "Borne incendie : branchée, à ouvrir" end
		if alimentation:GetBorneOuverte() then texte, couleur = "Borne incendie : ouverte", VERT_FONCE end
	end

	draw.SimpleText(texte, "BsppLanceTexte", x + S(708), y + S(12), couleur, TEXT_ALIGN_RIGHT)
end

local function DessinerFond(w, h)
	draw.RoundedBox(S(8), 0, 0, w, h, BORD)
	draw.RoundedBox(S(8), 2, 2, w - 4, h - 4, ALU)
	surface.SetDrawColor(BROSSE)

	for y = S(ENTETE), h - S(10), 3 do
		surface.DrawRect(S(6), y, w - S(12), 1)
	end

	draw.RoundedBoxEx(S(8), 2, 2, w - 4, S(ENTETE), ROUGE_PLAQUE, true, true, false, false)
	draw.RoundedBox(S(6), S(24), S(5), S(60), S(60), BLANC)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(LOGO)
	surface.DrawTexturedRect(S(26), S(7), S(56), S(56))
	draw.SimpleText(
		"POMPIERS DE PARIS", "BsppLanceTitre", S(100), S(ENTETE / 2), BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
	for _, x in ipairs({S(12), w - S(12)}) do
		Vis(x, S(ENTETE + 14))
		Vis(x, h - S(14))
	end
end

local function Ouvrir(pompe)	if IsValid(BsppLance.Fenetre) then BsppLance.Fenetre:Remove() end

	local fenetre = vgui.Create("DFrame")
	BsppLance.Fenetre = fenetre
	fenetre:SetSize(S(LARGEUR), S(HAUTEUR))
	fenetre:Center()
	fenetre:SetTitle("")
	fenetre:ShowCloseButton(false)
	fenetre:SetDraggable(false)
	fenetre:MakePopup()
	fenetre:SetKeyboardInputEnabled(false)
	fenetre.tuyaux = TuyauxDe(pompe)
	fenetre.manosLignes = {}

	function fenetre:Think()
		local points = IsValid(pompe) and pompe:PointsModele()
		local ply = LocalPlayer()

		if input.IsKeyDown(KEY_ESCAPE) then
			self:Remove()
			gui.HideGameUI()

			return
		end

		if not points or not points.panneau or not ply:Alive() then
			self:Remove()

			return
		end

		if not BsppLance.PresDe(ply, pompe:GetParent()) then self:Remove() end
	end

	function fenetre:Paint(w, h)
		if not IsValid(pompe) then return end

		self.tuyaux = TuyauxDe(pompe)
		DessinerFond(w, h)
		DessinerGauche(self, pompe)

		for i = 1, NombreLignes(pompe) do
			DessinerLigne(self, pompe, i)
		end

		DessinerReserves(self, pompe)

		local conseil, couleur = Conseil(pompe, self.tuyaux)
		draw.RoundedBox(S(4), S(24), S(694), w - S(48), S(44), NOIR)
		draw.RoundedBox(S(4), S(27), S(697), w - S(54), S(38), ECRAN)
		Rond(S(48), S(716), S(8), couleur)
		draw.SimpleText(conseil, "BsppLanceSous", S(70), S(716), couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local function Lire(methode)
		return function() return IsValid(pompe) and pompe[methode](pompe) end
	end

	local function Basculer(cmd)
		return function(valeur) Envoyer(pompe, cmd, 0, valeur and 1 or 0) end
	end

	Bouton(fenetre, LARGEUR - 134, 14, 110, 42, {
		texte = "FERMER",
		couleur = ROUGE,
		plein = true,
		clic = function() fenetre:Remove() end,
	})

	local amplitude = CONFIG.RegimeMax - CONFIG.RegimeRalenti

	Levier(fenetre, 40, 434, 416, 48, {
		horizontal = true,
		couleur = AMBRE,
		actif = Lire("GetPrise"),
		lire = function()
			return IsValid(pompe) and (pompe:GetRegimeVoulu() - CONFIG.RegimeRalenti) / amplitude or 0
		end,
		ecrire = function(valeur)
			Envoyer(pompe, CMD.REGIME, 0, CONFIG.RegimeRalenti + valeur * amplitude)
		end,
	})

	Bouton(fenetre, 24, 548, 448, 62, {
		texte = "PRISE DE MOUVEMENT",
		couleur = VERT,
		etats = {"EN SERVICE", "ARRÊT"},
		actif = Lire("GetPrise"),
		clic = Basculer(CMD.PRISE),
	})

	Bouton(fenetre, 24, 618, 448, 62, {
		texte = "ARRÊT D'URGENCE",
		urgence = true,
		clic = function() Envoyer(pompe, CMD.ARRET, 0, 1) end,
	})

	for i = 1, NombreLignes(pompe) do
		ConstruireLigne(fenetre, pompe, i)
	end

	local vannes = {
		{"TONNE - POMPE", "GetCiterne", CMD.CITERNE},
		{"BORNE - POMPE", "GetBorne", CMD.BORNE},
		{"REMPLISSAGE TONNE", "GetRemplissage", CMD.REMPLISSAGE},
	}

	if not AvecTonne(pompe) then vannes = {vannes[2]} end

	for i, vanne in ipairs(vannes) do
		Bouton(fenetre, CARTE_X + 344, 496 + 44 + (i - 1) * 44, 364, 38, {
			texte = vanne[1],
			couleur = BLEU,
			etats = {"OUVERTE", "FERMÉE"},
			actif = Lire(vanne[2]),
			clic = Basculer(vanne[3]),
		})
	end
end

BsppLance.OuvrirPanneau = Ouvrir

net.Receive("bspp/lance/ouvrir-panneau", function()
	local pompe = net.ReadEntity()
	if IsValid(pompe) then Ouvrir(pompe) end
end)

local DISTANCE_MANOS = 420 ^ 2
local ECHELLE_MANOS = 0.06
local MANO_3D_ENTREE = {
	max = 10, rouge = 8, pas = 2, unite = "bar", police = "BsppLanceCadran", policePetite = "BsppLanceCadranPetit",
}
local MANO_3D_SORTIE = {
	max = 25, rouge = 17, pas = 5, unite = "bar", police = "BsppLanceCadran", policePetite = "BsppLanceCadranPetit",
}

local RETROECLAIRAGE = 0.4
local voile = Color(0, 0, 0)

local EPAISSEUR_BOITIER = 1.6
local teinteBoitier = Color(0, 0, 0)

local function DessinerBoitier(pos, ang, echelle, r, g, b)
	local demiLargeur, demiHauteur = 236 * echelle, 134 * echelle
	teinteBoitier.r, teinteBoitier.g, teinteBoitier.b = 58 * r, 62 * g, 68 * b

	render.SetColorMaterial()
	render.DrawBox(
		pos, ang, Vector(-0.5, -demiLargeur, -demiHauteur), Vector(EPAISSEUR_BOITIER, demiLargeur, demiHauteur), teinteBoitier
	)

	return pos + ang:Forward() * (EPAISSEUR_BOITIER + 0.05)
end

local function DessinerFondBoitier(x, y)
	draw.RoundedBox(10, x - 230, y - 128, 460, 256, ALU_CLAIR)
	draw.RoundedBoxEx(10, x - 230, y - 128, 460, 44, ROUGE_PLAQUE, true, true, false, false)
	draw.SimpleText("POMPIERS DE PARIS", "BsppLanceCadran", x, y - 106, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	FondManometre(x - 132, y + 24, 92, MANO_3D_ENTREE)
	FondManometre(x + 132, y + 24, 92, MANO_3D_SORTIE)
	draw.RoundedBox(6, x - 32, y - 58, 64, 64, BLANC)
	Rond(x, y + 70, 24, BORD)
end
local TAILLE_FOND = 512
local FOND_L, FOND_H = 472, 268
local DUREE_FOND = 5
local imageFond = GetRenderTarget("bspp_lance_tableau_fond", TAILLE_FOND, TAILLE_FOND)
local matiereFond = CreateMaterial("bspp_lance_tableau_fond", "UnlitGeneric", {
	["$basetexture"] = imageFond:GetName(),
	["$vertexcolor"] = "1",
})
local fondVoulu, finFond = false, 0

hook.Add("HUDPaint", "bspp/lance/fond-tableau", function()
	if not fondVoulu or RealTime() < finFond then return end

	fondVoulu = false
	finFond = RealTime() + DUREE_FOND

	render.PushRenderTarget(imageFond)
	render.Clear(BORD.r, BORD.g, BORD.b, 255)
	cam.Start2D()
		DessinerFondBoitier(FOND_L / 2, FOND_H / 2)
	cam.End2D()
	render.PopRenderTarget()
end)

hook.Add("OnScreenSizeChanged", "bspp/lance/fond-tableau", function() finFond = 0 end)

local function DessinerFaceBoitier(pompe)
	fondVoulu = true

	if finFond > 0 then
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(matiereFond)
		surface.DrawTexturedRectUV(
			-FOND_L / 2, -FOND_H / 2, FOND_L, FOND_H, 0, 0, FOND_L / TAILLE_FOND, FOND_H / TAILLE_FOND
		)
	else
		DessinerFondBoitier(0, 0)
	end

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(LOGO)
	surface.DrawTexturedRect(-30, -56, 60, 60)
	AiguilleManometre(-132, 24, 92, Amortir(pompe, "entree", BsppLance.Bars(pompe:GetEntree())), MANO_3D_ENTREE)
	AiguilleManometre(132, 24, 92, Amortir(pompe, "sortie", BsppLance.Bars(pompe:GetSortie())), MANO_3D_SORTIE)
	Rond(0, 70, 19, BsppLance.EstAlimentee(pompe) and BLEU or CREUX)
end

local function DessinerManos(pompe, panneau)
	local camion = pompe:GetParent()
	local pos = camion:LocalToWorld(panneau.pos)
	if pos:DistToSqr(EyePos()) > DISTANCE_MANOS then return end

	local ang = camion:LocalToWorldAngles(panneau.ang)
	local avant = ang:Forward()
	if (EyePos() - pos):Dot(avant) < 0 then return end

	local r, g, b = BsppLance.Eclairage(pos + avant * 12)
	local lumiere = math.max(RETROECLAIRAGE, (r + g + b) / 3)
	voile.a = 255 * (1 - math.min(lumiere, 1))

	local echelle = panneau.echelle or ECHELLE_MANOS
	if panneau.boitier then pos = DessinerBoitier(pos, ang, echelle, r, g, b) end

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	cam.Start3D2D(pos, ang, echelle)
		if panneau.boitier then
			DessinerFaceBoitier(pompe)
			draw.RoundedBox(14, -236, -134, 472, 268, voile)
			cam.End3D2D()

			return
		end

		draw.RoundedBox(14, -236, -134, 472, 268, BORD)
		draw.RoundedBox(10, -230, -128, 460, 256, ALU_CLAIR)
		draw.RoundedBox(4, -190, -122, 156, 24, ROUGE_PLAQUE)
		draw.RoundedBox(4, 34, -122, 156, 24, ROUGE_PLAQUE)
		draw.SimpleText("ALIMENTATION", "BsppLanceCadranPetit", -112, -110, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("REFOULEMENT", "BsppLanceCadranPetit", 112, -110, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		Manometre(-112, -4, 86, Amortir(pompe, "entree", BsppLance.Bars(pompe:GetEntree())), MANO_3D_ENTREE)
		Manometre(112, -4, 86, Amortir(pompe, "sortie", BsppLance.Bars(pompe:GetSortie())), MANO_3D_SORTIE)

		if AvecTonne(pompe) then
			local part = pompe:GetEau() / pompe:CapaciteEau()
			draw.RoundedBox(4, -204, 94, 408, 20, CREUX)
			draw.RoundedBox(4, -204, 94, 408 * part, 20, part < 0.25 and ROUGE or BLEU)
		else
			local alimentee = BsppLance.EstAlimentee(pompe)
			draw.RoundedBox(4, -204, 92, 408, 26, alimentee and BLEU or CREUX)
			draw.SimpleText(
				alimentee and "BORNE OUVERTE" or "PAS D'EAU : BRANCHER UNE BORNE", "BsppLanceCadranPetit", 0, 105, BLANC,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)
		end
		draw.RoundedBox(14, -236, -134, 472, 268, voile)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "bspp/lance/dessiner-manos", function(_, _, ciel3d)
	if not CONFIG.ManosSurCamion or BsppLance.RenduInutile(ciel3d) then return end

	for pompe in BsppLance.Iterer(BsppLance.Pompes) do
		local points = pompe:PointsModele()

		if points then
			for _, panneau in ipairs(BsppLance.PanneauxDe(points)) do
				DessinerManos(pompe, panneau)
			end
		end
	end
end)

