-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_ark_fps_ecran.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- L'ECRAN « MODE FPS » : les modes, puis chaque reglage un par un. Ouvert par ARK_FPS.Menu() (menu Echap, /fps).
--
-- Il n'applique RIEN. Il montre ARK_FPS.REGLAGES (cl_fps_reglages.lua) et appelle ChoisirMode / Poser.
-- Le panneau est a gauche et le jeu reste net, sans flou : le joueur voit l'effet de son choix, et les FPS affiches
-- sont les vrais (un flou plein ecran en couterait).

if SERVER then return end

ARK_FPS = ARK_FPS or {}
local F = ARK_FPS

-- Charte : l'or agit (mode choisi, bouton), le cyan glace a plat informe, le reste est neutre.
local OR, ENCRE = Color(232, 168, 72), Color(26, 18, 6)
local GLACE, GLACE_T = Color(143, 208, 255), Color(191, 229, 255)
local TEXTE, MUET, SOURD = Color(232, 238, 246), Color(146, 160, 181), Color(104, 117, 138)
local FOND, BLANC, NOIR = Color(15, 19, 27), Color(255, 255, 255), Color(0, 0, 0)

-- Plan en 1080p. La hauteur suit le nombre de reglages ; l'echelle suit l'ecran sans jamais le depasser.
local L, MARGE, BORD = 800, 28, 32
local H_TETE, H_MODES, H_COL, H_LIGNE, H_PIED = 92, 68, 34, 42, 66
local L_CHOIX, X_GAIN = 330, 246
local ECART = 14

local K = 1
local function E(v) return math.Round(v * K) end

-- Taille GMod = hauteur de cellule, pas le corps du web : facteur par famille.
local CELLULE = { ["Poppins"] = 1.762, ["Poppins SemiBold"] = 1.762, ["Chakra Petch"] = 1.814 }
local POLICES = {
	Titre = { "Poppins SemiBold", 24, 600 },
	Gros = { "Chakra Petch", 38, 600 },
	Mode = { "Poppins SemiBold", 16, 600 },
	Nom = { "Poppins SemiBold", 15, 600 },
	Corps = { "Poppins", 13, 500 },
	Gras = { "Poppins SemiBold", 13, 600 },
	Petit = { "Poppins", 12, 500 },
	Sur = { "Poppins SemiBold", 11, 600 },
}
local echellePolices
local function Polices()
	if echellePolices == K then return end
	echellePolices = K
	for nom, p in pairs(POLICES) do
		surface.CreateFont("ArkFpsE_" .. nom, { font = p[1], size = math.max(12, E(p[2] * CELLULE[p[1]])), weight = p[3],
			antialias = true, extended = true })
	end
end

local GAUCHE, MILIEU, DROITE = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local function T(texte, police, x, y, col, ax) return draw.SimpleText(texte, "ArkFpsE_" .. police, x, y, col, ax or GAUCHE, MILIEU) end

local SOUS_MODE = { quality = "Tout affiché", boost = "Conseillé", ultra = "Petits PC", perso = "Tes réglages" }
-- gain : 3 a 1 d'apres les mesures, 0 = mesure et nul, nil = jamais mesure : la case reste vide, on n'invente rien
local GAINS = { [0] = "presque rien", "petit gain", "gain moyen", "gros gain" }

local function NomMode(id)
	for _, m in ipairs(F.MODES) do
		if m.id == id then return m.nom end
	end
end

--- Le nom du mode en cours, pour le menu Echap.
function F.NomMode()
	local m = F.Mode and F.Mode()
	return m == "perso" and "Personnalisé" or m and NomMode(m) or nil
end

local function Son() surface.PlaySound("ui/buttonclickrelease.wav") end

-- ── Le panneau ──────────────────────────────────────────────────

local ecran
local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)   -- le clavier reste au jeu
	self.Ne, self.Images, self.Depuis = SysTime(), 0, SysTime()
	self.Fps = "…"
	self.Cases = {}
	self:Construire()
	-- Echap ferme cet ecran avant d'ouvrir le menu (pile commune d'ARK_UI)
	ARK_UI.PrendreEchap(self, self.Fermer)
end

function PANEL:Fermer()
	if IsValid(self) then self:Remove() end
end

-- Une zone cliquable ; tout le dessin du panneau est ici, sans enfant Derma qui ait son propre style.
function PANEL:Case(x, y, w, h, peindre, clic)
	local b = self:Add("DButton")
	b:SetText("")
	b:SetPos(self.X0 + E(x), self.Y0 + E(y))
	b:SetSize(E(w), E(h))
	b.Anim = 0
	b.Paint = function(s, pw, ph)
		s.Anim = ARK_UI.Approach(s.Anim, s:IsHovered() and 1 or 0, FrameTime(), 14)
		peindre(s, pw, ph)
	end
	b.DoClick = clic
	self.Cases[#self.Cases + 1] = b
	return b
end

-- Quitter en combat, menotte, porte... serait une fuite : cl_fps_multicoeur.lua decide et donne la raison.
function PANEL:LireRefus()
	local raison = self.Attente > 0 and F.Fils.Refus()
	self.Refus = raison and "Impossible : " .. raison or nil
end

function PANEL:Lire()
	self.Mode = F.Mode()
	self.Origine = F.Base and F.Base() or nil
	self.Attente = F.EnAttente() or 0
	self.Retour = self.Mode == "perso" and self.Origine and NomMode(self.Origine) or nil
	-- duree relevee le 16/12 sur un seul PC : sans elle, le joueur croit a un blocage
	self.PhraseAttente = (self.Attente == 1 and "1 réglage attend" or self.Attente .. " réglages attendent") .. " ton retour (environ 4 minutes)"
	self:LireRefus()
	for _, b in ipairs(self.Lignes) do
		b.Valeur, b.Attend = F.Lire(b.Reglage.id), F.EnAttente(b.Reglage.id) and true or false
	end
end

function PANEL:Construire()
	local UI = ARK_UI
	for _, b in ipairs(self.Cases) do
		if IsValid(b) then b:Remove() end
	end
	self.Cases, self.Lignes = {}, {}

	local liste = {}
	for _, r in ipairs(F.REGLAGES) do
		if not r.dispo or r.dispo() then liste[#liste + 1] = r end
	end

	local h = H_TETE + H_MODES + ECART + H_COL + #liste * H_LIGNE + H_PIED
	-- un peu plus grand que 1080p ne le demande sur un petit ecran, tant que tout tient
	K = math.min(math.max(ScrH() / 1080, 0.86), (ScrH() - 24) / h, (ScrW() - 24) / L)
	Polices()
	self.W, self.H = E(L), E(h)
	-- X0 et Y0, jamais X et Y : sur un panneau, ecrire self.X ou self.Y le deplace vraiment
	self.X0 = math.min(E(BORD), math.floor((ScrW() - self.W) / 2))
	-- au-dessus de la barre de vie (bas gauche) quand la place existe
	self.Y0 = math.max(12, math.min(math.floor((ScrH() - self.H) / 2), ScrH() - math.floor(ScrH() * 0.215) - self.H))

	-- la croix
	self:Case(L - MARGE - 30, 30, 30, 30, function(s, pw, ph)
		UI.Draw(ph / 2, 0, 0, pw, ph, UI.C(BLANC, 14 + 24 * s.Anim))
		T("✕", "Corps", pw / 2, ph / 2, UI.C(BLANC, 170 + 85 * s.Anim), MILIEU)
	end, function() self:Fermer() end)

	-- les modes : une seule barre, quatre cases
	local lm = (L - 2 * MARGE) / 4
	for i = 1, 4 do
		local m = F.MODES[i]
		local id = m and m.id or "perso"
		local nom, sous = m and m.nom or "Personnalisé", SOUS_MODE[id] or ""
		self:Case(MARGE + (i - 1) * lm, H_TETE, lm, H_MODES, function(s, pw, ph)
			local choisi, m4 = self.Mode == id, E(4)
			local r = E(9)
			if choisi then
				UI.Draw(r, m4, m4, pw - 2 * m4, ph - 2 * m4, UI.C(OR, 30))
				UI.Out(r, m4, m4, pw - 2 * m4, ph - 2 * m4, OR, math.max(1, E(1.5)))
			elseif id ~= "perso" then
				UI.Draw(r, m4, m4, pw - 2 * m4, ph - 2 * m4, UI.C(BLANC, 16 * s.Anim))
			end
			-- « Personnalise » n'est pas un bouton : il s'allume quand le joueur change une ligne
			local vif = choisi and TEXTE or id == "perso" and SOURD or UI.Mix(MUET, TEXTE, 0.35 + 0.65 * s.Anim)
			T(nom, "Mode", pw / 2, ph / 2 - E(9), vif, MILIEU)
			T(sous, "Petit", pw / 2, ph / 2 + E(12), choisi and MUET or SOURD, MILIEU)
		end, function()
			if id == "perso" or self.Mode == id then return end
			Son()
			F.ChoisirMode(id)
		end)
	end

	-- les reglages
	local y0 = H_TETE + H_MODES + ECART + H_COL
	self.YLignes = E(y0)
	for i, r in ipairs(liste) do
		local n = #r.choix
		local x0, pas = L - 2 * MARGE - L_CHOIX, L_CHOIX / n
		local b = self:Case(MARGE, y0 + (i - 1) * H_LIGNE, L - 2 * MARGE, H_LIGNE, function(s, pw, ph)
			local cx = s:CursorPos()
			local vise = s:IsHovered() and cx >= E(x0) and math.Clamp(math.floor((cx - E(x0)) / E(pas)) + 1, 1, n) or 0
			UI.Draw(E(8), -E(8), 0, pw + E(16), ph, UI.C(BLANC, 8 * s.Anim))
			if i > 1 then
				surface.SetDrawColor(255, 255, 255, 14)
				surface.DrawRect(0, 0, pw, 1)
			end

			local ln = T(r.nom, "Nom", 0, ph / 2, TEXTE)
			if r.rejoindre then
				-- la pastille dit que le choix attend le retour sur le serveur
				local t = s.Attend and "en attente" or "au retour"
				surface.SetFont("ArkFpsE_Sur")
				local lt, ht = surface.GetTextSize(t) + E(14), E(19)
				local xt = ln + E(9)
				UI.Draw(ht / 2, xt, (ph - ht) / 2, lt, ht, UI.C(s.Attend and OR or GLACE, 38))
				T(t, "Sur", xt + lt / 2, ph / 2, s.Attend and OR or GLACE_T, MILIEU)
			end

			-- le gain : trois barres et deux mots
			if r.gain then
				local xg = E(X_GAIN)
				for j = 1, 3 do
					local plein = r.gain >= j
					UI.Draw(E(2), xg + (j - 1) * E(13), ph / 2 - E(2), E(10), E(4), UI.C(plein and GLACE or BLANC, plein and 255 or 28))
				end
				T(GAINS[r.gain], "Petit", xg + E(47), ph / 2, r.gain > 0 and MUET or SOURD)
			end

			-- les choix
			local hc = E(30)
			local yc = math.floor((ph - hc) / 2)
			UI.Draw(E(8), E(x0), yc, E(L_CHOIX), hc, UI.C(NOIR, 90))
			UI.Out(E(8), E(x0), yc, E(L_CHOIX), hc, UI.C(BLANC, 20), 1)
			for j, c in ipairs(r.choix) do
				local xj, pris = E(x0 + (j - 1) * pas), s.Valeur == c[1]
				local lj = E(x0 + j * pas) - xj
				if pris then
					UI.Draw(E(6), xj + E(3), yc + E(3), lj - E(6), hc - E(6), UI.C(BLANC, 40))
				elseif vise == j then
					UI.Draw(E(6), xj + E(3), yc + E(3), lj - E(6), hc - E(6), UI.C(BLANC, 14))
				end
				T(c[2], pris and "Gras" or "Corps", xj + lj / 2, ph / 2, pris and BLANC or vise == j and TEXTE or MUET, MILIEU)
			end
		end, function(s)
			-- sur un choix : ce choix ; ailleurs sur la ligne : le suivant
			local cx, v = s:CursorPos(), nil
			if cx >= E(x0) then
				v = r.choix[math.Clamp(math.floor((cx - E(x0)) / E(pas)) + 1, 1, n)][1]
			else
				for j, c in ipairs(r.choix) do
					if c[1] == s.Valeur then v = r.choix[j % n + 1][1] end
				end
				v = v or r.choix[1][1]
			end
			if v == s.Valeur then return end
			Son()
			F.Poser(r.id, v)
		end)
		b.Reglage = r
		self.Lignes[#self.Lignes + 1] = b
	end

	-- le pied : revenir au mode d'origine, et rejoindre quand un choix l'attend
	local yp = y0 + #liste * H_LIGNE + (H_PIED - 34) / 2 + 2
	self.YPied = E(yp + 17)
	self.BRetour = self:Case(L - MARGE - 190, yp, 190, 34, function(s, pw, ph)
		if not self.Retour then return end
		UI.Draw(E(9), 0, 0, pw, ph, UI.C(BLANC, 10 + 16 * s.Anim))
		UI.Out(E(9), 0, 0, pw, ph, UI.C(BLANC, 34 + 40 * s.Anim), 1)
		T(self.TexteRetour, "Corps", pw / 2, ph / 2, TEXTE, MILIEU)
	end, function()
		if not self.Retour then return end
		Son()
		F.ChoisirMode(self.Origine)
	end)
	self.BRejoindre = self:Case(MARGE, yp, 182, 34, function(s, pw, ph)
		if self.Attente == 0 then return end
		local libre = not self.Refus
		UI.Draw(E(9), 0, 0, pw, ph, libre and UI.Mix(OR, BLANC, 0.16 * s.Anim) or UI.C(BLANC, 16))
		T("Rejoindre le serveur", "Gras", pw / 2, ph / 2, libre and ENCRE or SOURD, MILIEU)
	end, function()
		if self.Attente == 0 then return end
		Son()
		F.Fils.Rejoindre()      -- reverifie au clic
	end)

	self:Lire()
	self:Relire()
end

-- Ce qui ne se calcule qu'apres un changement, jamais pendant le dessin.
function PANEL:Relire()
	self:Lire()
	self.TexteRetour = self.Retour and "Revenir à " .. self.Retour or ""
	self.BRetour:SetCursor(self.Retour and "hand" or "arrow")
	self.BRejoindre:SetCursor(self.Attente > 0 and not self.Refus and "hand" or "arrow")
end

function PANEL:Think()
	-- les FPS reels, deux fois par seconde
	self.Images = self.Images + 1
	local t = SysTime()
	local d = t - self.Depuis
	if d < 0.5 then return end
	self.Fps = tostring(math.Round(self.Images / d))
	self.Images, self.Depuis = 0, t

	self:LireRefus()
	-- la console ou le menu du jeu passe devant : on se retire
	if gui.IsGameUIVisible() then self:Fermer() end
end

-- un clic hors du panneau ferme
function PANEL:OnMousePressed()
	local x, y = self:CursorPos()
	if x < self.X0 or y < self.Y0 or x > self.X0 + self.W or y > self.Y0 + self.H then self:Fermer() end
end

function PANEL:Paint()
	local UI = ARK_UI
	local x, y, w, h, r = self.X0, self.Y0, self.W, self.H, E(16)
	UI.Shadow(r, x, y, w, h, UI.C(NOIR, 150), E(28), E(36))
	UI.Draw(r, x, y, w, h, FOND)
	UI.Out(r, x, y, w, h, UI.C(BLANC, 26), 1)

	local xm, xd = x + E(MARGE), x + w - E(MARGE)
	T("AFFICHAGE", "Sur", xm, y + E(30), GLACE)
	T("Mode FPS", "Titre", xm, y + E(56), TEXTE)

	-- les FPS en direct
	local xf = xd - E(54)
	T("FPS", "Gras", xf, y + E(45), MUET, DROITE)
	surface.SetFont("ArkFpsE_Gras")
	T(self.Fps, "Gros", xf - surface.GetTextSize("FPS") - E(8), y + E(44), BLANC, DROITE)

	-- le lit des quatre modes
	UI.Draw(E(12), xm, y + E(H_TETE), w - 2 * E(MARGE), E(H_MODES), UI.C(NOIR, 90))
	UI.Out(E(12), xm, y + E(H_TETE), w - 2 * E(MARGE), E(H_MODES), UI.C(BLANC, 20), 1)

	local yc = y + self.YLignes - E(H_COL / 2)
	T("RÉGLAGE", "Sur", xm, yc, SOURD)
	T("GAIN MESURÉ", "Sur", xm + E(X_GAIN), yc, SOURD)
	T("TON CHOIX", "Sur", xd - E(L_CHOIX), yc, SOURD)

	if self.Attente > 0 then
		T(self.Refus or self.PhraseAttente, "Corps", xm + E(196), y + self.YPied, self.Refus and MUET or TEXTE)
	end
end

vgui.Register("ArkFpsEcran", PANEL, "EditablePanel")

--- Ouvre l'ecran (le referme s'il est deja la).
function F.Menu()
	if IsValid(ecran) then ecran:Fermer() return end
	if not ARK_UI or not F.REGLAGES then return end
	ecran = vgui.Create("ArkFpsEcran")
end

hook.Add("ARK_FPS_Change", "ArkFpsEcran", function()
	if IsValid(ecran) then ecran:Relire() end
end)

hook.Add("OnScreenSizeChanged", "ArkFpsEcran", function()
	if IsValid(ecran) then ecran:Fermer() end
end)

