-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_ui.lua
--[[ CLIENT — Outils communs des fenêtres du courrier (LimuleLib v3).

     Refait le 10/11 : toutes les fenêtres du courrier sont faites avec les composants de LimuleLib v3
     (LimuleUIButton, LimuleUIIconButton, LimuleUIEntry, LimuleUISelect, LimuleUIScroll, LimuleUIToggle),
     dessinées par UI.RoundRect, UI.DrawIcon, UI.Text / UI.TextMid / UI.Wrap, avec les couleurs de UI.Colors
     lues au dessin, les tailles en UI.S et les polices en UI.Font aux tailles sûres (13, 14, 20, 24).
     Avant : DFrame, DButton peints à la main, DLabel, DComboBox, DCheckBox, polices Georgia / Tahoma / Impact,
     palette olive en dur, Derma_StringRequest, Derma_Query, DermaMenu, notification.AddLegacy.

     Ce fichier porte ce que les fenêtres partagent :
       - K.UIv3()        : la lib et ses composants sont là (sinon nil : la fenêtre répond dans le chat) ;
       - K.Fenetre()     : voile, boîte centrée, en-tête (icône dans un rond, titre, aide), croix, sons
                           d'ouverture et de fermeture, Échap par OnPauseMenuShow (posé à l'ouverture, retiré
                           quand la dernière fenêtre du courrier se ferme) ;
       - K.LigneLettre() : une ligne de lettre (boîte aux lettres et archives) ;
       - la feuille de papier et ses champs (voir plus bas).

     La feuille de papier. La lettre elle-même reste une feuille couleur papier écrite à l'encre : c'est le
     contenu (comme une image), pas l'habillage de la fenêtre. Sa palette (papier, encre, liseré) vient de
     COURRIER.Config.Theme, lue au dessin ; ses champs sont des LimuleUIEntry et un LimuleUISelect de la lib,
     dessinés à l'encre sur le papier. Le texte d'une lettre garde la police de son style d'écriture (machine
     à écrire, plume, imprimé : réglage C.Styles), seules polices créées ici. ]]--

local C = COURRIER.Config

COURRIER.UI = COURRIER.UI or {}
local K = COURRIER.UI

------------------------------------------------------------------------
-- LA LIB
------------------------------------------------------------------------

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUISelect",
	"LimuleUIToggle" }

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
function K.UIv3()
	local L = Limule
	if not L or not L.Booted or L.BootError then return nil end
	local UI = L.UI
	if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.Scale and UI.S and UI.Font
		and UI.RoundRect and UI.DrawIcon and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap
		and UI.Ellipsis and UI.Mix and UI.Alpha and UI.Anim and UI.Sound and UI.Confirm and UI.Prompt) then
		return nil
	end
	for _, nom in ipairs(COMPOSANTS) do
		if not vgui.GetControlTable(nom) then return nil end
	end
	return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Ceux qui sont coupés en
     lignes avant d'être dessinés (paragraphes, fenêtres d'UI.Confirm et d'UI.Prompt, notifications) et les textes
     d'attente des champs (dessinés par le moteur) lui échappent : ils sont traduits ici. ]]
function K.Tr(texte)
	local Lg = LBDH_Langue
	if Lg and Lg.T then return Lg.T(texte) end
	return texte
end

local COL_TAG, COL_TEXTE = Color(180, 160, 110), Color(230, 228, 215)

--[[ Notification de LimuleLib v3, si elle tourne (renvoie alors true ; sinon false, rien n'est affiché).
     genre : "INFO" (défaut), "SUCCESS", "WARN" ou "ERROR" (clés de Limule.NOTIFY) ; id : remplace celle du même id.
     La notification tient sur une ligne (368 px à 1920x1080) et coupe le reste : le texte doit être court. ]]
function K.Notifier(texte, genre, duree, id)
	local L = Limule
	if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show and L.NOTIFY then
		L.Notify.Show(K.Tr(texte), L.NOTIFY[genre] or L.NOTIFY.INFO, duree, id)
		return true
	end
	return false
end

-- Message au joueur : la notification, sinon une ligne dans le chat. Renvoie true si la lib l'a pris.
function K.Dire(texte, genre, duree)
	if K.Notifier(texte, genre, duree) then return true end
	chat.AddText(COL_TAG, "[Courrier] ", COL_TEXTE, texte)
	return false
end

-- Sans la lib v3 : la fenêtre ne s'ouvre pas, le joueur sait pourquoi.
function K.SansLib()
	chat.AddText(COL_TAG, "[Courrier] ", COL_TEXTE, "Le courrier demande LimuleLib v3.")
end

--[[ Nom d'un poste sans le symbole de camp en tête (✠, ✪) : Manrope ne les a pas, ils sortent en petit rectangle.
     Même remède que l'armurerie et le menu des spawns. Traduit d'abord : la version anglaise connaît le nom
     entier, symbole compris. La valeur envoyée au serveur garde le nom d'origine. ]]
function K.SansSymbole(nom)
	nom = K.Tr(tostring(nom or ""))
	for _ = 1, 3 do
		local s = string.gsub(nom, "^[\226-\239][\128-\191][\128-\191]%s*", "")
		if s == nom then break end
		nom = s
	end
	return nom
end

-- Couleur d'un type de courrier, éclaircie vers le texte du thème (les teintes d'origine sont faites pour le papier).
function K.Teinte(UI, info, t)
	return UI.Mix(info.couleur, UI.Colors.Text, t)
end

------------------------------------------------------------------------
-- FENÊTRE
------------------------------------------------------------------------

-- Fenêtres du courrier ouvertes, la dernière au-dessus (une lettre se lit par-dessus la boîte aux lettres).
local pile = {}

local function Purger()
	for i = #pile, 1, -1 do
		if not IsValid(pile[i]) then table.remove(pile, i) end
	end
	if #pile == 0 then hook.Remove("OnPauseMenuShow", "Courrier.Fenetres") end
end

--[[ Un seul voile, quel que soit le nombre de fenêtres empilées (une lettre lue par-dessus la boîte aux lettres,
     une page de journal par-dessus les archives) : il est dessiné par la première fenêtre ouverte de la pile.
     Quand toutes se ferment, par la première encore là : le voile part avec elle. ]]
local function PorteVoile(fr)
	local repli
	for _, f in ipairs(pile) do
		if IsValid(f) then
			if not f.ferme then return f == fr end
			repli = repli or f
		end
	end
	return repli == fr
end

--[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre du dessus se ferme. Une fenêtre de la lib ouverte
     par-dessus (UI.Confirm, UI.Prompt) se ferme d'abord par son propre hook ; une liste déroulante ouverte se
     referme avant la fenêtre. Pendant le fondu de fermeture, Échap reste retenu. ]]
local function Echap()
	Purger()
	local fr = pile[#pile]
	if not fr then return end
	local UI = Limule and Limule.UI
	if UI and IsValid(UI.Dialog) then return end
	for _, sel in ipairs(fr.listes) do
		if IsValid(sel) and IsValid(sel.drop) then
			sel:CloseDrop()
			return false
		end
	end
	fr.Fermer()
	return false
end

--[[ Ouvre une fenêtre du courrier : EditablePanel plein écran (voile + boîte centrée).
     o = {
         cle     = "PanneauBoite",   -- champ de COURRIER qui garde la fenêtre (une seule par genre)
         w, h    = 640, 680,         -- taille de la boîte, pensée pour 1920x1080
         icone, titre, aide, droite, -- en-tête : icône Phosphor, titre, ligne d'aide, texte à droite (facultatifs)
         peindre = function(fr, Co)  -- dessin propre à la fenêtre, après le cadre et l'en-tête
         refaire = function()        -- rouvre la fenêtre dans son état (changement d'échelle de l'interface)
     }
     La fenêtre rendue porte bx, by, W, H (la boîte), pad (marge), hautY (sous l'en-tête), tx (début des textes de
     l'en-tête), Fermer(sansSon) et listes (les LimuleUISelect à refermer avec elle). ]]
function K.Fenetre(UI, o)
	local S = UI.S
	local ancienne = COURRIER[o.cle]
	-- rouverte pendant qu'elle est ouverte (le serveur renvoie la liste après une action) : ni fondu ni son
	local remplace = IsValid(ancienne) and not ancienne.ferme
	if IsValid(ancienne) then
		ancienne:Remove()
		-- sortie de la pile tout de suite (son OnRemove ne vient qu'à l'image suivante)
		for i = #pile, 1, -1 do
			if pile[i] == ancienne then table.remove(pile, i) end
		end
	end
	-- elle prend la suite d'une fenêtre qui se ferme (boîte aux lettres -> courrier officiel) : pas de fondu non
	-- plus, le voile passe de l'une à l'autre sans s'éclaircir
	local ouvertes, fermees = 0, 0
	for _, f in ipairs(pile) do
		if IsValid(f) then
			if f.ferme then fermees = fermees + 1 else ouvertes = ouvertes + 1 end
		end
	end
	local fondu = not remplace and not (ouvertes == 0 and fermees > 0)
	K.PolicesStyle(UI)

	local pad = S(20)
	local W = math.min(S(o.w), ScrW() - S(40))
	local H = math.min(S(o.h), ScrH() - S(40))
	local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
	local r = S(18)
	local tx = bx + pad + r * 2 + S(12)

	local fr = vgui.Create("EditablePanel")
	COURRIER[o.cle] = fr
	fr:SetPos(0, 0)
	fr:SetSize(ScrW(), ScrH())
	fr:MakePopup()
	if fondu then
		fr:SetAlpha(0)
		fr:AlphaTo(255, 0.16, 0)
	end
	fr.bx, fr.by, fr.W, fr.H, fr.pad = bx, by, W, H, pad
	fr.hautY = by + S(80)
	fr.tx = tx
	fr.listes = {}
	fr.Refaire = o.refaire

	local croix = vgui.Create("LimuleUIIconButton", fr)
	croix:SetIcon("x", 16)
	croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
	local croixX = bx + W - pad - croix:GetWide()

	function fr.Fermer(sansSon)
		if not IsValid(fr) or fr.ferme then return end
		fr.ferme = true
		for _, sel in ipairs(fr.listes) do
			if IsValid(sel) then sel:CloseDrop(true) end
		end
		if sansSon ~= true then UI.Sound("close") end
		fr:SetMouseInputEnabled(false)
		fr:SetKeyboardInputEnabled(false)
		fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
	end
	croix.DoClick = function() fr.Fermer() end

	fr.Paint = function(s, w, h)
		local Co = UI.Colors
		-- voile : la couleur du thème, à l'opacité des autres menus LBDH ; un seul pour toute la pile
		if PorteVoile(s) then
			surface.SetDrawColor(UI.Alpha(Co.Veil, 110))
			surface.DrawRect(0, 0, w, h)
		end

		UI.RoundRect(bx, by, W, H, S(12), Co.Line)
		UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, Co.Surface1)

		-- en-tête : icône dans un rond, titre, aide ; texte de droite avant la croix
		UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(Co.Surface1, Co.Accent, 0.16))
		UI.DrawIcon(o.icone, bx + pad + r, by + pad + r, 18, Co.Accent)
		local fin = croixX - S(12)
		if o.droite then
			local dw = UI.TextMid(o.droite, UI.Font(13, 500), fin, by + pad + r, Co.Text3, TEXT_ALIGN_RIGHT)
			fin = fin - dw - S(16)
		end
		if o.aide then
			UI.TextMidFit(s, o.titre, UI.Font(20, 700), tx, by + pad + S(8), fin - tx, Co.Text)
			UI.TextMidFit(s, o.aide, UI.Font(13, 500), tx, by + pad + S(29), fin - tx, Co.Text2)
		else
			UI.TextMidFit(s, o.titre, UI.Font(20, 700), tx, by + pad + (o.sousTitre and S(8) or r), fin - tx, Co.Text)
		end

		if o.peindre then o.peindre(s, Co) end
	end
	-- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix, ses boutons ou Échap

	fr.OnRemove = function()
		if COURRIER[o.cle] == fr then COURRIER[o.cle] = nil end
		for i = #pile, 1, -1 do
			if pile[i] == fr then table.remove(pile, i) end
		end
		Purger()
	end

	pile[#pile + 1] = fr
	hook.Add("OnPauseMenuShow", "Courrier.Fenetres", Echap)

	if not remplace then UI.Sound("open") end
	return fr
end

-- L'échelle de l'interface change : chaque fenêtre ouverte se refait à la bonne taille, dans l'ordre de la pile.
hook.Add("Limule.UI.ScaleChanged", "Courrier.Fenetres", function()
	if #pile == 0 then return end
	timer.Create("Courrier.Fenetres.Refaire", 0, 1, function()
		local ouvertes = {}
		for i, fr in ipairs(pile) do ouvertes[i] = fr end
		for _, fr in ipairs(ouvertes) do
			if IsValid(fr) and not fr.ferme then
				if fr.Refaire then fr.Refaire() else fr.Fermer(true) end
			end
		end
	end)
end)

------------------------------------------------------------------------
-- DESSIN
------------------------------------------------------------------------

-- Carte du thème (bord fin, fond Surface2).
function K.Carte(UI, x, y, w, h)
	local Co, S = UI.Colors, UI.S
	UI.RoundRect(x, y, w, h, S(10), Co.Line)
	UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, Co.Surface2)
end

-- Paragraphe coupé à la largeur (traduit avant d'être coupé) ; ax : alignement de chaque ligne. Renvoie le y suivant.
function K.Paragraphe(UI, texte, police, x, y, col, largeur, interligne, ax)
	for _, ligne in ipairs(UI.Wrap(K.Tr(texte), police, largeur)) do
		UI.Text(ligne, police, x, y, col, ax)
		y = y + interligne
	end
	return y
end

--[[ Bouton d'une action qui détruit (lettre, dossier) : le LimuleUIButton de la lib, teinté par le rouge du
     thème. Les couleurs sont relues à chaque dessin (SetColors, lui, garderait celles de l'ouverture). ]]
function K.BoutonRouge(UI, b)
	local peindre = vgui.GetControlTable("LimuleUIButton").Paint
	b.colors = {}
	b.Paint = function(s, w, h)
		local Co = UI.Colors
		local c = s.colors
		c[1], c[2] = UI.Mix(Co.Surface3, Co.Bad, 0.22), UI.Mix(Co.Surface3, Co.Bad, 0.40)
		c[3] = UI.Mix(Co.Text, Co.Bad, 0.30)
		c[4] = Co.Text
		return peindre(s, w, h)
	end
	return b
end

--[[ Une ligne de lettre, pour les listes de la boîte aux lettres et des archives : barre de la couleur du type,
     point d'une lettre non lue, objet, expéditeur, date et type. Les textes trop longs sont coupés par la lib
     (le texte entier passe en info-bulle). ]]
function K.LigneLettre(UI, parent, l, surClic)
	local S = UI.S
	local info = COURRIER.InfosType(l.type)
	local exp = l.de or {}
	local sujet = l.sujet or "(Sans objet)"
	local grade = K.SansSymbole(exp.grade)
	local expTxt = (grade ~= "" and (grade .. " ") or "") .. (exp.nom or "Inconnu")
	local dateTxt = COURRIER.FormaterDate(l.date)

	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:Dock(TOP)
	b:DockMargin(0, 0, S(6), S(6))
	b:SetTall(S(58))
	b.Paint = function(s, w, h)
		local Co = UI.Colors
		local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
		UI.RoundRect(0, 0, w, h, S(8), hov > 0 and UI.Mix(Co.Line, Co.Line2, hov) or Co.Line)
		UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, hov > 0 and UI.Mix(Co.Surface2, Co.Surface3, hov) or Co.Surface2)
		UI.RoundRect(S(8), S(10), S(4), h - S(20), S(2), K.Teinte(UI, info, 0.2))

		local f13 = UI.Font(13, 500)
		local gauche, droite = S(22), w - S(14)
		local x = gauche
		if not l.lue then
			UI.RoundRect(x, S(19) - S(4), S(8), S(8), S(4), Co.Accent)
			x = x + S(16)
		end
		local dw = UI.TextMid(dateTxt, f13, droite, S(19), Co.Text3, TEXT_ALIGN_RIGHT)
		UI.TextMidFit(s, sujet, UI.Font(14, l.lue and 500 or 700), x, S(19), droite - dw - S(16) - x,
			l.lue and Co.Text2 or Co.Text)
		local tw = UI.TextMid(info.label, f13, droite, S(40), K.Teinte(UI, info, 0.45), TEXT_ALIGN_RIGHT)
		UI.TextMidFit(s, expTxt, f13, gauche, S(40), droite - tw - S(16) - gauche, Co.Text3)
		return true
	end
	b.DoClick = function()
		UI.Sound("click")
		surClic(l)
	end
	return b
end

------------------------------------------------------------------------
-- FEUILLE DE PAPIER
------------------------------------------------------------------------

--[[ Polices des styles d'écriture (C.Styles : machine à écrire, plume, imprimé), à l'échelle de l'interface.
     Créées à la première fenêtre. Ce sont les seules polices créées par l'addon : le texte d'une lettre garde
     l'écriture choisie par son auteur.
     GMod ne sait pas recréer une police sous le même nom : comme celles de la lib, leur nom porte la taille
     réelle (« Courrier_Style_plume@21 »), un changement d'échelle donne donc de nouveaux noms.
     COURRIER.PoliceStyle(id) rend le nom du moment, noté ici dans COURRIER.NomsPolices. ]]
local policesCreees = {}
function K.PolicesStyle(UI)
	local e = UI.Scale or 1
	local noms = {}
	for _, s in ipairs(C.Styles) do
		local taille = math.Round(s.taille * e)
		local nom = "Courrier_Style_" .. s.id .. "@" .. taille
		if not policesCreees[nom] then
			policesCreees[nom] = true
			surface.CreateFont(nom, {
				font = s.police, size = taille, weight = 500, antialias = true, extended = true,
			})
		end
		noms[s.id] = nom
	end
	COURRIER.NomsPolices = noms
end

-- Hauteur d'une ligne de texte dans cette police (mesurée à chaque appel : la police suit l'échelle).
function K.HauteurLigne(police)
	surface.SetFont(police)
	local _, h = surface.GetTextSize("Ag")
	return h
end

-- La feuille : ombre, papier, liseré intérieur.
function K.Papier(UI, x, y, w, h)
	local T, S = C.Theme, UI.S
	UI.RoundRect(x + S(3), y + S(4), w, h, S(6), UI.Alpha(UI.Colors.Veil, 90))
	UI.RoundRect(x, y, w, h, S(6), T.papier)
	surface.SetDrawColor(T["liseré"])
	surface.DrawOutlinedRect(x + S(6), y + S(6), w - S(12), h - S(12), 1)
end

--[[ Champ écrit sur le papier : un LimuleUIEntry de la lib, dessiné à l'encre.
     o = { police, attente (texte d'attente), multi (plusieurs lignes), cadre (cadre fin au lieu de la ligne
     d'écriture), icone (icône à gauche, avec cadre) } ]]
function K.ChampPapier(UI, parent, o)
	local S = UI.S
	local e = vgui.Create("LimuleUIEntry", parent)
	if o.multi then e:SetMultiline(true) end
	e.entry:SetFont(o.police)
	local cote = o.cadre and S(8) or 0
	e.entry:DockMargin(o.icone and S(30) or cote, o.multi and S(2) or 0, cote, o.multi and S(2) or 0)
	if o.attente then e:SetPlaceholder(K.Tr(o.attente)) end

	e.Paint = function(s, w, h)
		local T = C.Theme
		local trait = s.error and UI.Colors.Bad or (s.entry:HasFocus() and T.encre or T["liseré"])
		if o.cadre then
			UI.RoundRect(0, 0, w, h, S(6), trait)
			UI.RoundRect(1, 1, w - 2, h - 2, S(6) - 1, T.papier)
			if o.icone then UI.DrawIcon(o.icone, S(16), h / 2, 16, T.encrePale) end
		elseif not o.multi then
			surface.SetDrawColor(trait)
			surface.DrawRect(0, h - 1, w, 1)
		elseif s.error then
			surface.SetDrawColor(trait)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
		end
	end
	-- Même dessin que la lib (texte d'attente compris), à l'encre au lieu du texte clair du thème.
	e.PaintText = function(s, ent)
		local T = C.Theme
		local selection = UI.Alpha(T["liseré"], 110)
		if ent:GetValue() == "" and s.placeholder and not ent:HasFocus() then
			ent:SetText(s.placeholder)
			ent:DrawTextEntryText(T.encrePale, selection, T.encrePale)
			ent:SetText("")
			return
		end
		ent:DrawTextEntryText(T.encre, selection, T.encre)
	end
	return e
end

-- Liste déroulante posée sur le papier : le LimuleUISelect de la lib, dessiné à l'encre (sa liste garde le thème).
function K.ListePapier(UI, sel)
	local S = UI.S
	sel.Paint = function(s, w, h)
		local T = C.Theme
		local ouverte = IsValid(s.drop)
		local trait = s.error and UI.Colors.Bad or ((ouverte or s:IsHovered()) and T.encre or T["liseré"])
		UI.RoundRect(0, 0, w, h, S(6), trait)
		UI.RoundRect(1, 1, w - 2, h - 2, S(6) - 1, T.papier)
		local label, col = s:LabelOf(s.value), T.encre
		if not label or label == "" then label, col = s.placeholder or "", T.encrePale end
		UI.TextMidFit(s, label, UI.Font(14, 500), S(10), h / 2, w - S(40), col)
		UI.DrawIcon(ouverte and "caret-up" or "caret-down", w - S(16), h / 2, 14, T.encrePale)
		return true
	end
	return sel
end

--[[ Choix de l'écriture (lettre et page de journal) : « Écriture : » puis un bouton par style ; le style en cours
     est le bouton plein, les autres sont discrets. Renvoie le panneau (sa largeur suit ses boutons). ]]
function K.ChoixStyle(UI, parent, x, y, h, actif, surChoix)
	local S = UI.S
	local police = UI.Font(13, 500)
	local barre = vgui.Create("Panel", parent)
	barre:SetPos(x, y)
	barre.Paint = function(_, _, bh)
		UI.TextMid("Écriture :", police, 0, bh / 2, UI.Colors.Text3)
	end

	local boutons = {}
	local function Marquer()
		for id, b in pairs(boutons) do b:SetVariant(id == actif and "secondary" or "ghost") end
	end
	local bx = UI.TextW("Écriture :", police) + S(10)
	for _, s in ipairs(C.Styles) do
		local b = vgui.Create("LimuleUIButton", barre)
		b:SetLabel(s.label)
		b:SetTall(h)
		b:SetPos(bx, 0)
		bx = bx + b:GetWide() + S(4)
		boutons[s.id] = b
		b.DoClick = function()
			actif = s.id
			Marquer()
			surChoix(s.id)
		end
	end
	Marquer()
	barre:SetSize(bx, h)
	return barre
end

