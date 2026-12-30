-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_fps_choix.lua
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

-- LA QUESTION « QUEL MODE ? » : trois cartes. Performance est conseille (seul bouton plein) ; l'Ultra passe par un
-- avertissement qui dit tout ce qu'il retire (Slayn, 16/12/2026). Posee a tout le monde une fois par numero de QUESTION, apres
-- le journal et le planning de l'arrivee. Pour la reposer a tous : augmenter QUESTION.
--
-- Le choix d'avant reste applique tant que le joueur n'a pas repondu : rien n'est perdu s'il quitte avant.
-- Les reglages un par un restent dans l'ecran « Mode FPS » (/fps, menu Echap).

if SERVER then return end

ARK_FPS = ARK_FPS or {}
local F = ARK_FPS

local QUESTION = "2"                      -- 16/12/2026 : refonte des modes
local FICHIER = "ark_fps_question.txt"
local CALME = 3                           -- secondes d'ecran libre avant de poser la question

-- Charte : l'or agit, le cyan glace a plat informe, le reste est neutre.
local OR, ENCRE = Color(232, 168, 72), Color(26, 18, 6)
local GLACE, GLACE_T = Color(143, 208, 255), Color(191, 229, 255)
local TEXTE, MUET, SOURD = Color(232, 238, 246), Color(146, 160, 181), Color(104, 117, 138)
local ALERTE = Color(240, 128, 112)
local FOND, BLANC, NOIR = Color(15, 19, 27), Color(255, 255, 255), Color(0, 0, 0)

local CARTES = {
	{ id = "quality", nom = "Qualité", sur = "BON PC", beaute = 3, fps = 1,
		"Tu as un bon PC et tu préfères", "un jeu le plus beau possible." },
	{ id = "boost", nom = "Performance", sur = "L'ENTRE-DEUX", beaute = 2, fps = 2, conseille = true,
		"Plus de FPS, et le jeu reste beau.", "Le bon choix pour la plupart." },
	{ id = "ultra", nom = "Ultra", sur = "MAUVAIS PC SEULEMENT", beaute = 1, fps = 3, alerte = true,
		"Énormément de FPS, mais retire", "beaucoup de choses du jeu." },
}

-- Ce que l'Ultra retire vraiment (cl_fpsboost.lua, cl_fps_reglages.lua, cl_ultra_vue.lua).
local RETIRE = {
	"Tout ce qui est à plus de 65 m,", "joueurs compris (95 m en combat)",
	"Les montagnes au loin", "Les ombres, impacts et débris",
	"Les accessoires, sacs et auras des autres", "Les animaux et familiers des autres",
	"Les visages animés", "Une partie des effets de combat",
}

local L, H, MARGE, ECART = 900, 404, 28, 14
local H_TETE, H_CARTE = 96, 250
local K = 1
local function E(v) return math.Round(v * K) end

-- Taille GMod = hauteur de cellule, pas le corps du web.
local POLICES = {
	Titre = { "Poppins SemiBold", 24, 600 },
	Nom = { "Poppins SemiBold", 22, 600 },
	Corps = { "Poppins", 14, 500 },
	Gras = { "Poppins SemiBold", 14, 600 },
	Petit = { "Poppins", 12, 500 },
	Sur = { "Poppins SemiBold", 11, 600 },
}
local echellePolices
local function Polices()
	if echellePolices == K then return end
	echellePolices = K
	for nom, p in pairs(POLICES) do
		surface.CreateFont("ArkFpsQ_" .. nom, { font = p[1], size = math.max(12, E(p[2] * 1.762)), weight = p[3],
			antialias = true, extended = true })
	end
end

local GAUCHE, MILIEU, DROITE = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local function T(texte, police, x, y, col, ax) return draw.SimpleText(texte, "ArkFpsQ_" .. police, x, y, col, ax or GAUCHE, MILIEU) end

local function Repondu() return file.Read(FICHIER, "DATA") == QUESTION end

local PANEL = {}

function PANEL:Construire()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)   -- le clavier reste au jeu
	K = math.min(math.max(ScrH() / 1080, 0.86), (ScrH() - 24) / H, (ScrW() - 24) / L)
	Polices()
	-- X0 et Y0, jamais X et Y : sur un panneau, ecrire self.X ou self.Y le deplace vraiment
	self.X0, self.Y0 = math.floor((ScrW() - E(L)) / 2), math.floor((ScrH() - E(H)) / 2)
	self.Actuel = F.Choix and F.Choix() or nil

	self.Boutons = {}
	self:Modes()
	self.Pret = true
end

-- vgui.Create ne protege pas Init : une erreur ici laisserait un panneau qui garde la souris, sans rien pour l'enlever
function PANEL:Init()
	local ok, err = pcall(self.Construire, self)
	if not ok then ErrorNoHalt("[ARK FPS] question : " .. tostring(err) .. "\n") end
end

function PANEL:Vider()
	for _, b in ipairs(self.Boutons) do
		if IsValid(b) then b:Remove() end
	end
	self.Boutons = {}
end

function PANEL:Modes()
	self:Vider()
	self.Avertit = false
	local lc = (L - 2 * MARGE - 2 * ECART) / 3
	for i, c in ipairs(CARTES) do self:Carte(c, MARGE + (i - 1) * (lc + ECART), lc) end
end

function PANEL:Bouton(x, y, l, h, peindre, clic)
	local b = self:Add("DButton")
	b:SetText("")
	b:SetPos(self.X0 + E(x), self.Y0 + E(y))
	b:SetSize(E(l), E(h))
	b.Anim = 0
	b.Paint = function(s, pw, ph)
		s.Anim = ARK_UI.Approach(s.Anim, s:IsHovered() and 1 or 0, FrameTime(), 14)
		peindre(s, pw, ph)
	end
	b.DoClick = function()
		surface.PlaySound("ui/buttonclickrelease.wav")
		clic()
	end
	self.Boutons[#self.Boutons + 1] = b
end

-- plein et dore : ce qu'on conseille ; sinon un simple contour
local function Forme(UI, texte, plein, x, y, w, h, anim)
	if plein then
		UI.Draw(E(9), x, y, w, h, UI.Mix(OR, BLANC, 0.16 * anim))
	else
		UI.Draw(E(9), x, y, w, h, UI.C(BLANC, 10 + 18 * anim))
		UI.Out(E(9), x, y, w, h, UI.C(BLANC, 46 + 50 * anim), 1)
	end
	T(texte, "Gras", x + w / 2, y + h / 2, plein and ENCRE or TEXTE, MILIEU)
end

-- L'Ultra ne se prend jamais au premier clic.
function PANEL:Avertir()
	self:Vider()
	self.Avertit = true
	local y, h = H - 74, 42
	self:Bouton(MARGE, y, 120, h, function(s, pw, ph) Forme(ARK_UI, "Retour", false, 0, 0, pw, ph, s.Anim) end,
		function() self:Modes() end)
	self:Bouton(L - MARGE - 270 - 14 - 250, y, 250, h, function(s, pw, ph)
		Forme(ARK_UI, "Mon PC rame, prendre l'Ultra", false, 0, 0, pw, ph, s.Anim)
	end, function() self:Repondre(CARTES[3]) end)
	self:Bouton(L - MARGE - 270, y, 270, h, function(s, pw, ph)
		Forme(ARK_UI, "Prendre Performance", true, 0, 0, pw, ph, s.Anim)
	end, function() self:Repondre(CARTES[2]) end)
end

-- deux jauges de trois cases : la beaute et les FPS
local function Jauge(UI, nom, n, y, pw)
	T(nom, "Petit", E(20), y, MUET)
	for j = 1, 3 do
		local plein = n >= j
		UI.Draw(E(3), pw - E(20) - (4 - j) * E(34) + E(4), y - E(3), E(30), E(6), UI.C(plein and GLACE or BLANC, plein and 255 or 28))
	end
end

function PANEL:Carte(c, x, l)
	local UI = ARK_UI
	local actuel = self.Actuel == c.id
	self:Bouton(x, H_TETE, l, H_CARTE, function(s, pw, ph)
		local r = E(12)
		if c.conseille then
			UI.Draw(r, 0, 0, pw, ph, UI.C(OR, 26 + 12 * s.Anim))
			UI.Out(r, 0, 0, pw, ph, OR, math.max(1, E(2)))
		else
			UI.Draw(r, 0, 0, pw, ph, UI.C(BLANC, 8 + 10 * s.Anim))
			UI.Out(r, 0, 0, pw, ph, UI.C(BLANC, 24 + 50 * s.Anim), 1)
		end

		T(c.sur, "Sur", E(20), E(26), c.alerte and ALERTE or GLACE_T)
		if c.conseille then
			local lt, ht = E(92), E(22)
			UI.Draw(ht / 2, pw - E(16) - lt, E(26) - ht / 2, lt, ht, OR)
			T("CONSEILLÉ", "Sur", pw - E(16) - lt / 2, E(26), ENCRE, MILIEU)
		end
		T(c.nom, "Nom", E(20), E(54), TEXTE)
		if actuel then T("choix actuel", "Petit", pw - E(20), E(55), SOURD, DROITE) end
		T(c[1], "Corps", E(20), E(86), c.alerte and TEXTE or MUET)
		T(c[2], "Corps", E(20), E(107), c.alerte and TEXTE or MUET)
		Jauge(UI, "Beauté", c.beaute, E(142), pw)
		Jauge(UI, "FPS", c.fps, E(166), pw)
		Forme(UI, "Choisir", c.conseille, E(16), ph - E(56), pw - E(32), E(38), s.Anim)
	end, function()
		if c.alerte then self:Avertir() else self:Repondre(c) end
	end)
end

function PANEL:Repondre(c)
	file.Write(FICHIER, QUESTION)
	self:Remove()
	F.ChoisirMode(c.id)
	local suite = " Tu peux changer avec /fps."
	-- une phrase, jamais la fenetre « rejoindre » : tout le serveur repond en meme temps, personne ne doit partir
	if F.Fils.EnAttente() and F.Fils.Voulu() then suite = " Encore plus de FPS à ta prochaine connexion." .. suite end
	chat.AddText(OR, "[Arkaïa FPS] ", color_white, "Mode " .. c.nom .. " actif." .. suite)
end

-- En combat, menotte, a terre, ou menu du jeu ouvert : la question se retire et revient plus tard.
function PANEL:Think()
	if gui.IsGameUIVisible() or F.Fils.Refus() then self:Remove() end
end

function PANEL:Paint(pw, ph)
	local UI = ARK_UI
	surface.SetDrawColor(6, 9, 14, 120)
	surface.DrawRect(0, 0, pw, ph)
	local x, y, w, h, r = self.X0, self.Y0, E(L), E(H), E(16)
	UI.Shadow(r, x, y, w, h, UI.C(NOIR, 150), E(28), E(36))
	UI.Draw(r, x, y, w, h, FOND)
	UI.Out(r, x, y, w, h, UI.C(BLANC, 26), 1)
	local xm = x + E(MARGE)
	if self.Avertit then
		T("MAUVAIS PC SEULEMENT", "Sur", xm, y + E(32), ALERTE)
		T("L'Ultra retire beaucoup de choses du jeu", "Titre", xm, y + E(60), TEXTE)
		local hl, lc = E(46), (w - 2 * E(MARGE) - E(ECART)) / 2
		for i = 1, 8, 2 do
			-- la premiere ligne tient en deux morceaux, les autres sont deux objets cote a cote
			local yl = y + E(H_TETE) + (i - 1) / 2 * (hl + E(6))
			if i == 1 then
				UI.Draw(E(8), xm, yl, w - 2 * E(MARGE), hl, UI.C(ALERTE, 26))
				T(RETIRE[1] .. " " .. RETIRE[2], "Gras", xm + E(44), yl + hl / 2, TEXTE)
				UI.Draw(E(1), xm + E(16), yl + hl / 2 - E(1), E(12), E(3), ALERTE)
			else
				for j = 0, 1 do
					local xl = xm + j * (lc + E(ECART))
					UI.Draw(E(8), xl, yl, lc, hl, UI.C(BLANC, 9))
					T(RETIRE[i + j], "Corps", xl + E(44), yl + hl / 2, TEXTE)
					UI.Draw(E(1), xl + E(16), yl + hl / 2 - E(1), E(12), E(3), ALERTE)
				end
			end
		end
		return
	end
	T("NOUVEAUX MODES", "Sur", xm, y + E(32), GLACE)
	T("Choisis ton mode FPS", "Titre", xm, y + E(60), TEXTE)
	T("Masques, chapeaux et armes restent visibles dans les trois modes.", "Petit", xm, y + h - E(29), MUET)
	T("Tape /fps pour changer", "Petit", x + w - E(MARGE), y + h - E(29), MUET, DROITE)
end

vgui.Register("ArkFpsQuestion", PANEL, "EditablePanel")

-- ── Quand la poser ──────────────────────────────────────────────

local ECRANS = {
	"ARK_CharacterSelectMenu", "ARK_CharacterCreator", "ARK_PersistentBG",
	"ARK_LoadingScreen", "ARK_CharSelectBlackout", "ARK_AnimatorMenu", "ARK_PlanningCadre",
}

-- Les memes conditions que les autres ecrans d'arrivee : chacun attend son tour.
local function EcranLibre()
	if not ARK_UI or not F.ChoisirMode or not F.Fils then return false end
	if _G.ARK_CINEMA_ACTIVE then return false end
	if _G.ARK_JournalOccupe and _G.ARK_JournalOccupe() then return false end
	if _G.ARK_PlanningOccupe and _G.ARK_PlanningOccupe() then return false end
	for i = 1, #ECRANS do
		if IsValid(_G[ECRANS[i]]) then return false end
	end
	if ARK_MENU and ARK_MENU.IsAnyOpen and ARK_MENU:IsAnyOpen() then return false end
	if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return false end
	if gui.IsGameUIVisible() or vgui.CursorVisible() then return false end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() or F.Fils.Refus() then return false end
	-- le drapeau ne vient que de l'ecran de selection ; un perso recharge seul se voit a son numero
	return _G.ARK_CharacterSelectionCompleted == true or lp:GetNWInt("CharacterId", 0) > 0
end

local ecran
local function Poser()
	if IsValid(ecran) then return end
	ecran = vgui.Create("ArkFpsQuestion")
	-- fenetre mal construite : elle s'enleve et ne revient pas, plutot que de garder la souris du joueur
	if IsValid(ecran) and ecran.Pret then return end
	if IsValid(ecran) then ecran:Remove() end
	timer.Remove("ARK_FPS_Question")
end

if not Repondu() then
	local libreDepuis
	timer.Create("ARK_FPS_Question", 0.5, 0, function()
		if Repondu() then timer.Remove("ARK_FPS_Question") return end
		if IsValid(ecran) or not EcranLibre() then libreDepuis = nil return end
		libreDepuis = libreDepuis or RealTime()
		if RealTime() - libreDepuis < CALME then return end
		libreDepuis = nil
		Poser()
	end)
end

hook.Add("OnScreenSizeChanged", "ARK_FPS_Question", function()
	if IsValid(ecran) then ecran:Remove() end   -- revient a la bonne taille
end)

