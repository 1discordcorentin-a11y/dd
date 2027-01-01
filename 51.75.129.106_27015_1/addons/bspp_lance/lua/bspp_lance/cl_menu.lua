-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_menu.lua
local CONFIG = BsppLance.Config
local ACTION = BsppLance.ACTION
local S = BsppLance.S
local THEME = BsppLance.Theme
local PORTEE_VISEE = 450

local curseurActif = false
local menuOuvert
local cibleSurvolee

local function Envoyer(action, cible)
	return function()
		net.Start("bspp/lance/action")
		net.WriteUInt(action, 4)
		net.WriteEntity(cible)
		net.SendToServer()
	end
end

local function PompeDuCamion(camion)
	for pompe in BsppLance.Iterer(BsppLance.Pompes) do
		if pompe:GetParent() == camion then return pompe end
	end
end

local function CamionDe(ent)
	while IsValid(ent) do
		if PompeDuCamion(ent) then return ent end
		ent = ent:GetParent()
	end
end

local function ChercherCible(direction)
	local ply = LocalPlayer()
	local point = BsppLance.PointVise(ply, direction)

	if point and (point.genre == "borne" or point.genre == "posee") then return point.genre, point.ent end
	if point then return "camion", point.ent:GetParent() end

	local oeil = ply:GetShootPos()
	local trace = util.TraceLine({start = oeil, endpos = oeil + direction * PORTEE_VISEE, filter = ply})
	local ent = trace.Entity
	if not IsValid(ent) then return end
	if BsppLance.Bornes[ent] then return "borne", ent end
	if BsppLance.Posees[ent] then return "posee", ent end

	local camion = CamionDe(ent)
	if camion then return "camion", camion end
end

local function EstProche(cible)
	return BsppLance.PresDe(LocalPlayer(), cible)
end

local CHOIX = {}

local function NomCamion(camion)
	local pompe = PompeDuCamion(camion)
	local parNom = pompe and BsppLance.PointsParNom[pompe:GetNomVehicule()]
	local defaut = parNom or BsppLance.PointsParDefaut[string.lower(camion:GetModel() or "")]

	return defaut and defaut.nom or "Véhicule de secours"
end

local MAINS_PRISES = "mains prises"

local function MainsPrises()
	return BsppLance.TuyauTenu(LocalPlayer()) ~= nil
end

local function ChoixLance(pompe)
	local tenu = BsppLance.TuyauTenu(LocalPlayer())

	if tenu and not tenu:EstAlimentation() and tenu:GetPompe() == pompe then
		return {texte = "Ranger la lance", icone = "ranger", clic = Envoyer(ACTION.RANGER, pompe)}
	end

	local points = pompe:PointsModele()
	local libres, total = 0, points and #points.sorties or 0

	for i = 1, total do
		if not BsppLance.TuyauDe(pompe, i) then libres = libres + 1 end
	end

	local occupe = MainsPrises()

	return {
		texte = "Prendre une lance",
		icone = "lance",
		detail = occupe and MAINS_PRISES or libres .. "/" .. total,
		bloque = occupe or libres == 0,
		clic = Envoyer(ACTION.PRENDRE_LANCE, pompe),
	}
end

local function ChoixBorne(pompe)
	local alimentation = BsppLance.TuyauDe(pompe, BsppLance.LIGNE_ALIMENTATION)

	if not alimentation then
		local occupe = MainsPrises()

		return {
			texte = "Raccorder à une borne",
			icone = "brancher",
			detail = occupe and MAINS_PRISES or nil,
			bloque = occupe,
			clic = Envoyer(ACTION.TUYAU_BORNE, pompe),
		}
	end

	if alimentation == BsppLance.TuyauTenu(LocalPlayer()) then
		return {texte = "Ranger le tuyau de borne", icone = "ranger", clic = Envoyer(ACTION.RANGER, pompe)}
	end

	local ouverte = alimentation:GetBorneOuverte()

	return {
		texte = "Débrancher la borne",
		icone = "debrancher",
		detail = ouverte and "borne ouverte" or nil,
		bloque = ouverte,
		clic = Envoyer(ACTION.TUYAU_BORNE, pompe),
	}
end

local ACTIONS_EXTINCTEUR = {ACTION.EXTINCTEUR_EAU, ACTION.EXTINCTEUR_POUDRE}

local function ChoixExtincteurs(pompe)
	local arme = BsppLance.ExtincteurDe(LocalPlayer())

	if arme then
		return {
			texte = "Ranger l'extincteur",
			icone = "ranger",
			detail = math.ceil(arme:GetCharge() * 100) .. " %",
			muet = true,
			clic = Envoyer(ACTION.RANGER_EXTINCTEUR, pompe),
		}
	end

	local sousMenu = {}

	for genre, infos in ipairs(CONFIG.Extincteurs) do
		local stock = BsppLance.StockExtincteur(pompe, genre)
		sousMenu[genre] = {
			texte = infos.court,
			detail = stock .. "/" .. BsppLance.DotationExtincteur(pompe, genre),
			bloque = stock < 1,
			muet = true,
			clic = Envoyer(ACTIONS_EXTINCTEUR[genre], pompe),
		}
	end

	local occupe = MainsPrises()

	return {
		texte = "Extincteurs",
		icone = "extincteur",
		detail = occupe and MAINS_PRISES or nil,
		bloque = occupe,
		sousMenu = sousMenu,
	}
end

function CHOIX.camion(camion)
	local liste = {}
	local pompe = PompeDuCamion(camion)

	if pompe and not pompe:SansPompe() and BsppLance.PeutUtiliser(LocalPlayer()) then
		liste[#liste + 1] = ChoixLance(pompe)
		liste[#liste + 1] = {
			texte = "Régler la pompe",
			icone = "pompe",
			detail = pompe:GetPrise() and "en marche" or "arrêtée",
			clic = Envoyer(ACTION.POMPE, pompe),
		}
		liste[#liste + 1] = ChoixBorne(pompe)
	end

	if pompe and BsppLance.PeutUtiliser(LocalPlayer()) then liste[#liste + 1] = ChoixExtincteurs(pompe) end

	return NomCamion(camion), liste
end

function CHOIX.borne(borne)
	local branche = BsppLance.TuyauSurBorne(borne)

	if branche then
		local ouverte = branche:GetBorneOuverte()

		return "Borne incendie", {
			{
				texte = ouverte and "Fermer la borne" or "Ouvrir la borne",
				icone = "vanne",
				clic = Envoyer(ACTION.BORNE, borne),
			},
			{
				texte = "Débrancher le tuyau",
				icone = "debrancher",
				detail = ouverte and "borne ouverte" or nil,
				bloque = ouverte,
				clic = Envoyer(ACTION.DEBRANCHER, borne),
			},
		}
	end

	local tenu = BsppLance.TuyauTenu(LocalPlayer())
	local pret = tenu ~= nil and tenu:EstAlimentation()

	return "Borne incendie", {
		{
			texte = "Brancher le tuyau",
			icone = "brancher",
			detail = not pret and "tuyau au camion" or nil,
			bloque = not pret,
			clic = Envoyer(ACTION.BORNE, borne),
		},
	}
end

function CHOIX.posee(posee)
	local occupe = MainsPrises()

	return posee:EstAlimentation() and "Tuyau de borne" or "Lance", {
		{
			texte = "Ramasser",
			icone = "ramasser",
			detail = occupe and MAINS_PRISES or nil,
			bloque = occupe,
			clic = Envoyer(ACTION.RAMASSER, posee),
		},
	}
end

local HAUTEUR_TITRE = 26
local HAUTEUR_LIGNE = 30
local LARGEUR_MIN = 190
local TEXTE_AVEC_ICONE = 36
local TEXTE_SANS_ICONE = 12
local ESPACE_DETAIL = 34
local DELAI_SOUS_MENU = 0.15

local function Fermer()
	if IsValid(menuOuvert) then
		if IsValid(menuOuvert.enfant) then menuOuvert.enfant:Remove() end
		menuOuvert:Remove()
	end

	menuOuvert = nil
end

local function LargeurListe(liste)
	local largeur = S(LARGEUR_MIN)

	for _, choix in ipairs(liste) do
		surface.SetFont("BsppLanceListeTexte")
		local ligne = surface.GetTextSize(choix.texte) + S(choix.icone and TEXTE_AVEC_ICONE or TEXTE_SANS_ICONE)
		surface.SetFont("BsppLanceListePetit")
		ligne = ligne + surface.GetTextSize(choix.detail or "") + S(ESPACE_DETAIL)
		largeur = math.max(largeur, ligne)
	end

	return math.ceil(largeur)
end

local function AjouterLigne(menu, choix, y)
	local bouton = vgui.Create("DButton", menu)
	bouton:SetPos(1, y)
	bouton:SetSize(menu:GetWide() - 2, S(HAUTEUR_LIGNE))
	bouton:SetText("")
	bouton:SetCursor(choix.bloque and "arrow" or "hand")
	bouton.choix = choix

	function bouton:Paint(w, h)
		local actif = not choix.bloque and (self:IsHovered() or menu.ligneOuverte == self)
		local couleur = choix.bloque and THEME.Eteint or actif and THEME.Texte or THEME.Clair

		if actif then
			surface.SetDrawColor(THEME.Survol)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(THEME.Accent)
			surface.DrawRect(0, 0, S(2), h)
		end

		local xTexte = S(TEXTE_SANS_ICONE)

		if choix.icone then
			BsppLance.DessinerIcone(choix.icone, S(11), (h - S(16)) / 2, S(16), couleur)
			xTexte = S(TEXTE_AVEC_ICONE)
		end

		draw.SimpleText(choix.texte, "BsppLanceListeTexte", xTexte, h / 2, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local droite = choix.detail
		if choix.sousMenu and not choix.bloque then droite = "›" end

		if droite then
			draw.SimpleText(
				droite, "BsppLanceListePetit", w - S(11), h / 2,
				choix.bloque and THEME.Eteint or THEME.Doux, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
			)
		end
	end

	function bouton:DoClick()
		if choix.bloque then return end

		if choix.sousMenu then
			menu:OuvrirSousMenu(self)

			return
		end

		if not choix.muet then surface.PlaySound("ui/buttonclick.wav") end
		choix.clic()
		Fermer()
	end

	return bouton
end

local function CreerListe(titre, liste)
	local haut = titre and S(HAUTEUR_TITRE) or 1
	local menu = vgui.Create("EditablePanel")
	menu:SetSize(LargeurListe(liste), haut + #liste * S(HAUTEUR_LIGNE) + 1)
	menu:MakePopup()
	menu:SetKeyboardInputEnabled(false)
	menu.lignes = {}

	function menu:Paint(w, h)
		surface.SetDrawColor(THEME.Liste)
		surface.DrawRect(0, 0, w, h)

		if titre then
			surface.SetDrawColor(THEME.ListeTitre)
			surface.DrawRect(0, 0, w, haut)
			surface.SetDrawColor(THEME.Accent)
			surface.DrawRect(0, 0, w, S(2))
			draw.SimpleText(
				string.upper(titre), "BsppLanceListeTitre", S(12), haut / 2 + S(1),
				THEME.Doux, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
			)
		end

		surface.SetDrawColor(THEME.Trait)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	for i, choix in ipairs(liste) do
		menu.lignes[i] = AjouterLigne(menu, choix, haut + (i - 1) * S(HAUTEUR_LIGNE))
	end

	return menu
end

local function AjouterSousMenus(menu)
	function menu:FermerSousMenu()
		if IsValid(self.enfant) then self.enfant:Remove() end
		self.enfant, self.ligneOuverte = nil, nil
	end

	function menu:OuvrirSousMenu(ligne)
		if self.ligneOuverte == ligne then return end

		self:FermerSousMenu()

		local enfant = CreerListe(nil, ligne.choix.sousMenu)
		local x = self:GetX() + self:GetWide() + S(2)
		if x + enfant:GetWide() > ScrW() then x = self:GetX() - enfant:GetWide() - S(2) end
		enfant:SetPos(x, math.min(self:GetY() + ligne:GetY() - 1, ScrH() - enfant:GetTall()))
		self.enfant, self.ligneOuverte = enfant, ligne
	end

	function menu:SuivreSurvol()
		local survolee

		for _, ligne in ipairs(self.lignes) do
			if ligne:IsHovered() then survolee = ligne end
		end

		if survolee ~= self.survolee then
			self.survolee = survolee
			self.depuis = RealTime()
		end

		if not survolee or survolee == self.ligneOuverte or RealTime() - self.depuis < DELAI_SOUS_MENU then return end

		if survolee.choix.sousMenu and not survolee.choix.bloque then
			self:OuvrirSousMenu(survolee)
		else
			self:FermerSousMenu()
		end
	end
end

local function Ouvrir(genre, cible)
	Fermer()

	local titre, liste = CHOIX[genre](cible)
	if #liste == 0 then return end

	local menu = CreerListe(titre, liste)
	menuOuvert = menu
	AjouterSousMenus(menu)

	local x, y = input.GetCursorPos()
	menu:SetPos(
		math.Clamp(x + S(4), 0, ScrW() - menu:GetWide()),
		math.Clamp(y + S(4), 0, ScrH() - menu:GetTall())
	)

	function menu:Think()
		local perdu = not IsValid(cible) or not LocalPlayer():Alive() or not EstProche(cible)

		if perdu or input.IsKeyDown(KEY_ESCAPE) then
			Fermer()
		else
			self:SuivreSurvol()
		end
	end
end

BsppLance.OuvrirMenu = Ouvrir
BsppLance.FermerMenu = Fermer

local function EstPompier(ply)
	return BsppLance.PeutUtiliser(ply)
end

local function PeutAvoirCurseur(ply)
	if not ply:Alive() or ply:InVehicle() or not EstPompier(ply) then return false end
	if IsValid(BsppLance.Fenetre) or gui.IsGameUIVisible() or ply:IsTyping() then return false end

	return ply:KeyDown(CONFIG.ToucheMenu) or input.IsKeyDown(KEY_LALT)
end

local function ActiverCurseur(actif)
	if curseurActif == actif then return end

	curseurActif = actif
	cibleSurvolee = nil
	gui.EnableScreenClicker(actif)
end

hook.Add("Think", "bspp/lance/curseur", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	ActiverCurseur(PeutAvoirCurseur(ply))
	if not curseurActif or IsValid(menuOuvert) then return end

	local x, y = input.GetCursorPos()
	local genre, cible = ChercherCible(gui.ScreenToVector(x, y))
	cibleSurvolee = genre and {genre = genre, ent = cible, proche = EstProche(cible)} or nil
end)

hook.Add("GUIMousePressed", "bspp/lance/clic", function(bouton)
	if IsValid(menuOuvert) then
		Fermer()
		if bouton ~= MOUSE_RIGHT then return end
	end

	if not curseurActif or bouton ~= MOUSE_RIGHT then return end

	local x, y = input.GetCursorPos()
	local genre, cible = ChercherCible(gui.ScreenToVector(x, y))
	if genre and EstProche(cible) then Ouvrir(genre, cible) end
end)

local NOMS = {borne = "Borne incendie", posee = "Au sol"}

hook.Add("HUDPaint", "bspp/lance/aide-curseur", function()
	if not curseurActif or not cibleSurvolee or IsValid(menuOuvert) then return end

	local cible = cibleSurvolee.ent
	if not IsValid(cible) then return end

	local x, y = input.GetCursorPos()
	local titre = NOMS[cibleSurvolee.genre] or NomCamion(cible)
	if not cibleSurvolee.proche then titre = titre .. "  (trop loin)" end

	surface.SetFont("BsppLanceListeTexte")
	local largeur, hauteur = surface.GetTextSize(titre) + S(22), S(24)
	x, y = x + S(18), y + S(14)

	surface.SetDrawColor(THEME.Liste)
	surface.DrawRect(x, y, largeur, hauteur)
	surface.SetDrawColor(cibleSurvolee.proche and THEME.Accent or THEME.Eteint)
	surface.DrawRect(x, y, S(2), hauteur)
	draw.SimpleText(
		titre, "BsppLanceListeTexte", x + S(12), y + hauteur / 2, THEME.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
end)

local UNITES_PAR_METRE = 52.5

hook.Add("HUDPaint", "bspp/lance/repere-borne", function()
	local arme = LocalPlayer():GetActiveWeapon()
	if not IsValid(arme) or arme.ObjetBsppLance ~= "alimentation" then return end

	local oeil = LocalPlayer():GetShootPos()
	local choix, distance

	for borne in BsppLance.Iterer(BsppLance.Bornes) do
		local d = BsppLance.PosBorne(borne):Distance(oeil)
		if not distance or d < distance then choix, distance = borne, d end
	end

	if not choix or distance < CONFIG.DistanceUtilisation then return end

	local ecran = (BsppLance.PosBorne(choix) + Vector(0, 0, 30)):ToScreen()
	if not ecran.visible then return end

	local texte = "Borne  " .. math.Round(distance / UNITES_PAR_METRE) .. " m"
	BsppLance.DessinerPlaque(ecran.x - S(60), ecran.y - S(15), S(120), S(30), S(5), THEME.FondLeger)
	draw.SimpleText(texte, "BsppLanceMenuPetit", ecran.x, ecran.y, THEME.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

