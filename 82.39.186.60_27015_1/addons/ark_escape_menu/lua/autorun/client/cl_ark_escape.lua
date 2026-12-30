-- oink.industries
-- lua source: addons/ark_escape_menu/lua/autorun/client/cl_ark_escape.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE MENU ECHAP : le jeu floute derriere, cinq grandes cartes illustrees, les raccourcis dessous, le logo en bas.
--
-- Tout est pose sur un plan de 1920x1080 et suit le plus petit cote de l'ecran : rien ne sort, meme en 4:3.
-- Images : vraies captures du jeu, materials/slayn/arkaia/arkaia_echap (Workshop). Une image qui manque laisse une carte
-- de couleur unie, jamais un damier. ARK_UI se charge apres ce fichier : ici, la brique de rendu et des polices a nous.

local RNDX = include("rndx.lua")

local function Image(nom) return Material("slayn/arkaia/arkaia_echap/" .. nom, "smooth mips") end

local mat_logo = Image("logo.png")
local mat_quitter = Image("ico_quitter.png")
local mat_flou = Material("pp/blurscreen")
local DEG_HAUT, DEG_BAS = Material("vgui/gradient-u"), Material("vgui/gradient-d")
local DEG_GAUCHE, DEG_DROITE = Material("vgui/gradient-l"), Material("vgui/gradient-r")

local BLANC, DOUX, OR = Color(255, 255, 255), Color(255, 255, 255, 225), Color(236, 182, 92)
local FOND_CARTE = Color(20, 20, 26)
local HAUT_SANS, BAS_SANS = RNDX.NO_TL + RNDX.NO_TR, RNDX.NO_BL + RNDX.NO_BR

-- Plan : le bloc des cartes fait 1458 de large, il commence a 238 du haut.
local LARGE, HAUT = 1458, 238
-- Place autour d'une carte dans son bouton : elle y grossit au survol, et deux voisines se touchent sans zone morte.
local MARGE = 11

local CARTES = {
	-- Le hub (Slayn, 10/12) a la place de « Reprendre » : Echap ferme deja le menu. Image de l'entree de Konoha
	-- (carte_reprendre.jpg, deja publiee), pas d'icone.
	{ id = "hub", image = "reprendre", icone = false, x = 0, y = 0, w = 490, h = 272, col = Color(48, 190, 102),
		titre = "HUB", ligne = "Aller sur le hub d'Arkaïa." },
	{ id = "parametres", x = 512, y = 0, w = 562, h = 272, col = Color(232, 66, 46),
		titre = "PARAMÈTRES", ligne = "Graphismes, son, touches." },
	{ id = "boutique", x = 0, y = 294, w = 562, h = 272, col = Color(240, 166, 36),
		titre = "BOUTIQUE", ligne = "Caisses, auras, soutien au serveur." },
	{ id = "discord", x = 584, y = 294, w = 490, h = 272, col = Color(140, 90, 244),
		titre = "DISCORD", ligne = "Annonces, tickets, événements." },
	{ id = "camera", x = 1096, y = 0, w = 362, h = 566, col = Color(48, 116, 236), haute = true,
		titre = "CAMÉRA", ligne = "Vue, distance, champ." },
}
for _, c in ipairs(CARTES) do
	c.img = Image("carte_" .. (c.image or c.id) .. ".jpg")
	c.ico = c.icone ~= false and Image("ico_" .. c.id .. ".png") or nil
end

-- Les menus du jeu, avec la touche du joueur.
local RACCOURCIS = {
	{ "inventory_toggle", "Inventaire" },
	{ "combat_menu", "Jutsu" },
	{ "character_menu", "Personnage" },
	{ "keybindings_menu", "Raccourcis" },
}

local K = 0
local function E(v) return math.Round(v * K) end

local function Echelle()
	local k = math.min(ScrW() / 1920, ScrH() / 1080)
	if k == K then return end
	K = k
	local function Police(nom, famille, taille, poids)
		surface.CreateFont("ArkEchap_" .. nom, { font = famille, size = math.max(10, E(taille)), weight = poids, antialias = true, extended = true })
	end
	Police("Titre", "Chinese Rocks Rg", 86, 500)
	Police("Ligne", "Poppins", 30, 500)
	Police("Nom", "Poppins", 46, 500)
	Police("NomGras", "Poppins SemiBold", 46, 600)
	Police("Texte", "Poppins", 25, 500)
	Police("Gras", "Poppins SemiBold", 25, 600)
	Police("Touche", "Poppins SemiBold", 22, 600)
end

-- Une seule couleur de travail : rien n'est alloue pendant le dessin.
local sc = Color(0, 0, 0)
local function C(r, g, b, a) sc.r, sc.g, sc.b, sc.a = r, g, b, a return sc end
local function Vers(col, t, a)
	return C(col.r + (255 - col.r) * t, col.g + (255 - col.g) * t, col.b + (255 - col.b) * t, a)
end

local function Survol(s)
	s.Anim = s.Anim + ((s:IsHovered() and 1 or 0) - s.Anim) * math.min(1, FrameTime() * 14)
	return s.Anim
end

local function Texte(t, police, x, y, col, ax, ay)
	draw.SimpleText(t, police, x, y + math.max(1, E(2)), C(0, 0, 0, 120), ax, ay)
	draw.SimpleText(t, police, x, y, col, ax, ay)
end

local function Icone(mat, x, y, t, a)
	if not mat or mat:IsError() then return false end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, a or 255)
	surface.DrawTexturedRect(x, y, t, t)
	return true
end

local function PeindreCarte(s, w, h)
	local c, a = s.Carte, Survol(s)
	local m = E(MARGE) - math.Round(E(6) * a)
	local x, y, r = m, m, E(24)
	w, h = w - 2 * m, h - 2 * m

	RNDX.Draw(r, x, y, w, h, FOND_CARTE)
	if not c.img:IsError() then
		local v = 222 + 33 * a
		RNDX.DrawMaterial(r, x, y, w, h, C(v, v, v, 255), c.img)
	end

	-- la couleur de la carte monte du bas, sous le texte
	local d = math.floor(h * (c.haute and 0.5 or 0.36))
	RNDX.DrawMaterial(r, x, y + d, w, h - d, C(c.col.r, c.col.g, c.col.b, 255), DEG_BAS, HAUT_SANS)
	if c.haute then
		RNDX.DrawMaterial(r, x, y, w, math.floor(h * 0.5), C(0, 0, 0, 235), DEG_HAUT, BAS_SANS)
	else
		RNDX.DrawMaterial(r, x, y + d, w, h - d, C(c.col.r * 0.35, c.col.g * 0.35, c.col.b * 0.35, 60), DEG_BAS, HAUT_SANS)
	end
	RNDX.DrawOutlined(r, x, y, w, h, Vers(c.col, 0.15 + 0.6 * a, 255), math.max(1, E(2)))

	local tx, ty = x + E(30), c.haute and y + E(62) or y + h - E(82)
	local ico = E(34)
	local pas = Icone(c.ico, tx, ty - math.floor(ico / 2), ico) and ico + E(14) or 0
	Texte(c.titre, "ArkEchap_Titre", tx + pas, ty, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	Texte(c.ligne, "ArkEchap_Ligne", tx, ty + E(46), DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if c.haute and s.Info then
		local bx, bh = x + E(22), E(52)
		local by, bw = y + h - E(22) - bh, w - E(44)
		RNDX.Draw(E(14), bx, by, bw, bh, C(8, 12, 24, 120))
		RNDX.DrawOutlined(E(14), bx, by, bw, bh, C(255, 255, 255, 60), 1)
		draw.SimpleText("Vue", "ArkEchap_Texte", bx + E(18), by + bh / 2, DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(s.Info, "ArkEchap_Gras", bx + bw - E(18), by + bh / 2, BLANC, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

-- Une touche dans son carre ; rend la place qu'elle prend.
local function LargeurTouche(t)
	surface.SetFont("ArkEchap_Touche")
	return math.max(E(28), surface.GetTextSize(t) + E(16))
end
local function PeindreTouche(t, x, h, l)
	local c = E(28)
	RNDX.Draw(E(7), x, (h - c) / 2, l, c, C(255, 255, 255, 46))
	RNDX.DrawOutlined(E(7), x, (h - c) / 2, l, c, C(255, 255, 255, 70), 1)
	draw.SimpleText(t, "ArkEchap_Touche", x + l / 2, h / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PeindrePastille(s, w, h)
	local a = Survol(s)
	RNDX.Draw(E(14), 0, 0, w, h, C(12 + 40 * a, 12 + 40 * a, 18 + 40 * a, 165))
	RNDX.DrawOutlined(E(14), 0, 0, w, h, C(255, 255, 255, 50 + 110 * a), 1)
	draw.SimpleText(s.Texte, "ArkEchap_Gras", E(18), h / 2, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if s.Touche then PeindreTouche(s.Touche, w - s.LargeTouche - E(8), h, s.LargeTouche) end
end

local function PeindreQuitter(s, w, h)
	local v = 190 + 65 * Survol(s)
	local ico = E(20)
	Icone(mat_quitter, 0, (h - ico) / 2, ico, v)
	draw.SimpleText(s.Texte, "ArkEchap_Gras", w, h / 2, C(255, 255, 255, v), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function Raccourci(id)
	for _, b in ipairs(ARK_KEYBINDINGS and ARK_KEYBINDINGS.Binds or {}) do
		if b.id == id then return b end
	end
end

local PANEL = {}

function PANEL:Init()
	Echelle()
	self:SetSize(ScrW(), ScrH())
	self:Center()
	self:MakePopup()
	self:SetTitle("")
	self:ShowCloseButton(false)
	self:SetDraggable(false)
	self:SetAlpha(0)
	self:AlphaTo(255, 0.2)

	self.X0 = math.floor((ScrW() - E(LARGE)) / 2)
	self.Y0 = math.floor((ScrH() - E(1080)) / 2)

	self:LireJoueur()
	self:CreerCartes()
	self:CreerBas()
end

-- Ferme, puis ouvre autre chose une fois la place libre. Un double clic n'ouvre qu'une fois.
function PANEL:Puis(f)
	if self.Parti then return end
	self.Parti = true
	self:CloseMenu()
	timer.Simple(0.1, function()
		if ARK_MENU and ARK_MENU.Current == self then ARK_MENU.Current = nil end
		f()
	end)
end

function PANEL:LireJoueur()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local nom = lp:GetNWString("CharacterName", "")
	if nom == "" then nom = lp:Nick() end
	local prenom, famille = string.match(nom, "^(%S+)%s+(.+)$")
	self.Prenom, self.Famille = prenom or "", string.upper(famille or nom)

	local grade, village = lp:GetNWString("CharacterGrade", ""), lp:GetNWString("CharacterFaction", "")
	if grade ~= "" and ARK_GetGradeLabel then grade = ARK_GetGradeLabel(grade) end
	self.Rang = grade ~= "" and village ~= "" and (grade .. " · " .. village) or grade .. village

	surface.SetFont("ArkEchap_Nom")
	self.LPrenom = self.Prenom ~= "" and surface.GetTextSize(self.Prenom) + E(9) or 0
	surface.SetFont("ArkEchap_NomGras")
	self.LNom = self.LPrenom + surface.GetTextSize(self.Famille)
end

function PANEL:CreerCartes()
	local actions = {
		hub = function() gui.OpenURL("https://hub.arkaia-community.com/") end,
		parametres = function()
			self:Puis(function()
				gui.ActivateGameUI()
				RunConsoleCommand("gamemenucommand", "openoptionsdialog")
			end)
		end,
		boutique = function() gui.OpenURL("https://arkaia-community.com/") end,
		discord = function() gui.OpenURL("https://discord.gg/arkaia") end,
	}
	-- distance, champ de vision et vue (ark_core/cam/cl_ark_camera_menu.lua)
	local cam = ARK_CAM_REGLAGES
	if cam and cam.Menu then actions.camera = function() self:Puis(cam.Menu) end end

	local m = E(MARGE)
	for _, c in ipairs(CARTES) do
		if actions[c.id] then
			local b = self:Add("DButton")
			b:SetText("")
			b:SetPos(self.X0 + E(c.x) - m, self.Y0 + E(HAUT + c.y) - m)
			b:SetSize(E(c.w) + 2 * m, E(c.h) + 2 * m)
			b.Carte, b.Anim = c, 0
			if c.haute then b.Info = cam.NOMS[cam.Vue()] end
			b.Paint = PeindreCarte
			b.DoClick = actions[c.id]
		end
	end
end

function PANEL:CreerBas()
	local y, h, x = self.Y0 + E(830), E(44), self.X0

	local function Pastille(texte, touche, f)
		local b = self:Add("DButton")
		b:SetText("")
		b.Texte, b.Touche, b.Anim = texte, touche, 0
		surface.SetFont("ArkEchap_Gras")
		local l = surface.GetTextSize(texte) + E(36)
		if touche then
			b.LargeTouche = LargeurTouche(touche)
			l = l + b.LargeTouche - E(2)
		end
		b:SetPos(x, y)
		b:SetSize(l, h)
		b.Paint = PeindrePastille
		b.DoClick = f
		x = x + l + E(10)
	end

	for _, r in ipairs(RACCOURCIS) do
		local b = Raccourci(r[1])
		if b and b.func then
			local t = string.upper(Ark_GetKeyForAction and Ark_GetKeyForAction(b.id) or b.default or "")
			Pastille(r[2], t ~= "" and t or nil, function()
				self:Puis(function()
					-- comme la touche (ark_keybindings/cl_keybinds.lua) : la meme touche refermera ce menu
					if ARK_MENU then ARK_MENU.PendingAction = b.id end
					b.func()
				end)
			end)
		end
	end

	-- ce que le joueur veut afficher (ark_fpsboost)
	if ARK_FPS and ARK_FPS.Menu and ARK_FPS.REGLAGES then
		local mode = ARK_FPS.NomMode()
		Pastille(mode and "Mode FPS : " .. mode or "Mode FPS", nil, function() self:Puis(function() ARK_FPS.Menu() end) end)
	end

	-- effets visuels (ark_shaders) : seulement quand le contenu « Arkaia Shaders » est chez le joueur
	if ARK_SHADERS and ARK_SHADERS.Menu and ARK_SHADERS.Disponible() and ARK_SHADERS.ServeurActif() then
		Pastille("Effets visuels", nil, function() self:Puis(function() ARK_SHADERS.Menu() end) end)
	end

	local lp = LocalPlayer()
	if IsValid(lp) and lp:GetNWInt("Ark_StreamerLevel", 0) >= 1 then
		local actif = lp:GetNWBool("Ark_StreamerMode", false)
		Pastille(actif and "Stream : ON" or "Stream : OFF", nil, function()
			if ARK_STREAMER_Toggle then ARK_STREAMER_Toggle(not actif) end
			self:CloseMenu()
		end)
	end

	local q = self:Add("DButton")
	q:SetText("")
	q.Texte, q.Anim = "Quitter le serveur", 0
	surface.SetFont("ArkEchap_Gras")
	local l = surface.GetTextSize(q.Texte) + E(30)
	q:SetSize(l, h)
	q:SetPos(self.X0 + E(LARGE) - l, y)
	q.Paint = PeindreQuitter
	q.DoClick = function() RunConsoleCommand("disconnect") end
end

function PANEL:Close() self:CloseMenu() end

function PANEL:CloseMenu()
    if ARK_MENU and input.IsKeyDown(KEY_ESCAPE) then ARK_MENU.EscapeConsumedUntil=RealTime()+0.25 end
	self:AlphaTo(0, 0.2, 0, function()
		if IsValid(self) then self:Remove() end
	end)
	gui.HideGameUI()
end

local function Bord(mat, x, y, w, h, a)
	surface.SetMaterial(mat)
	surface.SetDrawColor(4, 4, 9, a)
	surface.DrawTexturedRect(x, y, w, h)
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(mat_flou)
	for i = 1, 3 do
		mat_flou:SetFloat("$blur", i / 3 * 8)
		mat_flou:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, w, h)
	end

	surface.SetDrawColor(6, 6, 12, 118)
	surface.DrawRect(0, 0, w, h)
	Bord(DEG_GAUCHE, 0, 0, w * 0.3, h, 130)
	Bord(DEG_DROITE, w * 0.7, 0, w * 0.3, h, 130)
	Bord(DEG_HAUT, 0, 0, w, h * 0.3, 150)
	Bord(DEG_BAS, 0, h * 0.65, w, h * 0.35, 190)

	local x, y = self.X0, self.Y0
	if self.Famille then
		draw.SimpleText("En pause", "ArkEchap_Texte", x, y + E(72), DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local yn = y + E(108)
		Texte(self.Prenom, "ArkEchap_Nom", x, yn, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Texte(self.Famille, "ArkEchap_NomGras", x + self.LPrenom, yn, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self.Rang, "ArkEchap_Gras", x + self.LNom + E(18), yn + E(3), OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local n = player.GetCount()
	if n ~= self.NbJoueurs then self.NbJoueurs, self.EnLigne = n, n .. " / " .. game.MaxPlayers() .. " en ligne" end
	draw.SimpleText(self.EnLigne, "ArkEchap_Gras", x + E(LARGE), y + E(108), DOUX, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	if not mat_logo:IsError() then
		local lw = E(330)
		local lh = math.Round(lw * 394 / 1024)
		surface.SetMaterial(mat_logo)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(math.floor((w - lw) / 2), y + E(906), lw, lh)
	end
end

function PANEL:OnKeyCodePressed(key)
    if key == KEY_ESCAPE then
        self:CloseMenu()
    end
end

vgui.Register("ArkEscapeMenu", PANEL, "DFrame")

hook.Add("OnPauseMenuShow", "ShowArkEscapeMenu", function()

	-- ECHAP appartient D'ABORD a ce qui est ouvert par-dessus le jeu. Une
	-- operation, un minijeu, un QTE ou un dossier medical doivent pouvoir s'en
	-- servir pour sortir — sinon le joueur reste coince dedans et n'a que F10.
	--
	-- Ce hook-ci est enregistre AVANT les leurs (ark_escape_menu passe avant
	-- ark_medical dans l'ordre alphabetique) et il renvoie `false` sur tous ses
	-- chemins : la chaine s'arretait ici et personne d'autre ne voyait ECHAP.
	-- On demande donc explicitement s'il y a preneur.
    if ARK_MENU and ARK_MENU.ConsumeEscape and ARK_MENU:ConsumeEscape() then return false end
	if not ARK_MENU and hook.Run("ARK_EscapeCapture") == true then
		return false
	end

	if ARK_MENU and IsValid(ARK_MENU.Current) then
		return false
	end

	local ply = LocalPlayer()
	if IsValid(ply) and ply:IsTyping() then
		return false
	end

	if IsValid(g_ArkMenu) then
		g_ArkMenu:CloseMenu()
		return false
	end

	g_ArkMenu = vgui.Create("ArkEscapeMenu")
    if ARK_MENU then ARK_MENU:Set(g_ArkMenu) end
	return false
end)

