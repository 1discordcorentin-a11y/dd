-- oink.industries
-- lua source: addons/lbdh_weapon_holster/lua/autorun/client/wh_gui.lua
--[[
	Weapon Holsters LBDH - éditeur (superadmin), réglages du menu Q, repère d'os. CLIENT.

	Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
	lib v3, pas simplement les convertir ») :
	  - fenêtre : EditablePanel plein écran (voile + boîte centrée), cartes en UI.RoundRect, icônes Phosphor,
	    textes en UI.TextMid / UI.TextMidFit / UI.Wrap, polices UI.Font aux tailles sûres (13, 14, 20) ;
	  - boutons LimuleUIButton, croix et corbeille LimuleUIIconButton, champs LimuleUIEntry, listes
	    LimuleUIScroll, os d'attache en LimuleUISelect, curseurs LimuleUISlider, cases en LimuleUIToggle ;
	  - couleurs lues dans UI.Colors au dessin, tailles en UI.S (repère 1920x1080) ;
	  - sons de la lib, Échap par OnPauseMenuShow, refus par Limule.Notify.Show.
	Avant : DFrame, DButton peints à la main, DTextEntry, DComboBox, DermaMenu, DCheckBoxLabel, polices Tahoma,
	palette en dur. Sans la lib v3, la commande répond dans le chat et le menu Q garde deux réglages natifs.

	Même disposition et mêmes fonctions qu'avant :
	  - à gauche la recherche, les filtres par emplacement, la liste (clic = éditer, clic droit = copier /
	    coller / retirer, corbeille en deux clics), l'ajout par classe ou de l'arme tenue en main ;
	  - à droite le nom, « Tester en jeu », « Sauvegarder », le mannequin (glisser = tourner, molette = zoom,
	    quatre vues) et les réglages en direct : mode, emplacement ou os, position, rotation, modèle ;
	  - curseurs : glisser, molette (pas de 1, Maj = 0,1) et saisie exacte dans le champ ;
	  - en bas : remise à zéro, valeurs par défaut, copier / coller la position.
	Le mannequin reste un DModelPanel : la lib n'a pas de vue 3D.

	Rien n'est décidé ici : le serveur revérifie le rang et le contenu à chaque message.
]]

WepHolster = WepHolster or {}
WepHolster.wepInfo = WepHolster.wepInfo or {}

local FAMILIES = {
	{id = "longgun",  name = "Dos",      desc = "Fusils, SMG, mitrailleuses"},
	{id = "launcher", name = "Dos G.",   desc = "Lance-roquettes (diagonale opposée)"},
	{id = "pistol",   name = "Hanche",   desc = "Pistolets"},
	{id = "grenade",  name = "Ceinture", desc = "Grenades"},
}

local FAMILY_NAME = {}

for _, f in ipairs(FAMILIES) do
	FAMILY_NAME[f.id] = f.name
end

local playerBones = {"ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_R_Clavicle", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot"}

-- Libellé d'un réglage = texte d'aide de sa convar. Les deux convars du serveur sont répliquées sans leur
-- texte : on le reprend ici, mot pour mot (sh_weapon_holsters.lua).
local AIDE_CONVAR = {
	cl_weapon_holsters = "Afficher les armes rengainées des joueurs",
	sv_weapon_holsters = "Active les holsters d'armes (côté serveur ; pour couper durablement, ligne dans cfg/server.cfg)",
	sv_weapon_holsters_auto_arc9 = "Génère automatiquement un holster pour chaque arme ARC9 installée",
}

----------------------------------------------------------------
-- LimuleLib v3, traduction, notifications
----------------------------------------------------------------

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = {"LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUISelect", "LimuleUISlider", "LimuleUIToggle"}

local function UIv3()
	local L = Limule

	if not L or not L.Booted or L.BootError then return nil end

	local UI = L.UI

	if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
		and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap and UI.Mix and UI.Alpha and UI.Anim and UI.Sound) then
		return nil
	end

	for _, nom in ipairs(COMPOSANTS) do
		if not vgui.GetControlTable(nom) then return nil end
	end

	return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Trois cas lui
     échappent, traduits ici : le texte d'attente d'un champ (dessiné par le moteur), un texte coupé en lignes
     avant d'être dessiné (UI.Wrap, info-bulles) et une notification. ]]
local function Tr(texte)
	local Lg = LBDH_Langue

	if Lg and Lg.T then return Lg.T(texte) end

	return texte
end

-- Retour d'action côté client : notification de la lib, sinon le chat.
local function Notifier(texte, genre)
	local L = Limule

	if L and L.Booted and not L.BootError and L.NOTIFY and istable(L.Notify) and isfunction(L.Notify.Show) then
		L.Notify.Show(Tr(texte), L.NOTIFY[genre] or L.NOTIFY.INFO)
	else
		chat.AddText(Color(210, 160, 50), "[Holsters] ", color_white, texte)
	end
end

----------------------------------------------------------------
-- Briques d'interface
----------------------------------------------------------------

-- Carte : bord d'un pixel et fond, coins de 10.
local function Carte(UI, x, y, w, h, fond)
	local C = UI.Colors
	local r = UI.S(10)
	UI.RoundRect(x, y, w, h, r, C.Line)
	UI.RoundRect(x + 1, y + 1, w - 2, h - 2, r - 1, fond or C.Surface2)
end

-- Bouton de la lib. Sa taille est posée par la mise en page de son parent.
local function Bouton(parent, label, variante, icone, clic)
	local b = vgui.Create("LimuleUIButton", parent)
	b:SetVariant(variante or "secondary")

	if icone then b:SetIcon(icone) end

	b:SetLabel(label)
	b.DoClick = clic

	return b
end

-- Info-bulle de la lib : elle coupe le texte en lignes avant de le dessiner, il est donc traduit ici.
local function Bulle(pnl, texte)
	pnl.LimuleTip = function()
		return Tr(isfunction(texte) and texte() or texte)
	end
end

--[[ Petit menu (clic droit sur une arme, « Parcourir ») : la lib n'en a pas, celui-ci est fait de ses briques
     (UI.RoundRect, LimuleUIScroll). options = { { label, icon, fn, off, danger, actif, muet } ou { sep = true } }.
     Sous le panneau « ancre » s'il est donné, sinon sous la souris. Un clic à côté ou Échap le referme. ]]
local function OuvrirMenu(UI, fr, options, ancre)
	if IsValid(fr.popover) then fr.popover:Remove() end

	local S = UI.S
	local police = UI.Font(13, 500)
	local ligneH, sepH, marge = S(32), S(9), S(6)
	local largeur, hauteur = S(200), marge * 2

	for _, o in ipairs(options) do
		if o.sep then
			hauteur = hauteur + sepH
		else
			hauteur = hauteur + ligneH
			largeur = math.max(largeur, UI.TextW(o.label, police) + S(24) + (o.icon and S(26) or 0) + marge * 2 + S(12))
		end
	end

	largeur = math.min(largeur, S(560))
	local boiteH = math.min(hauteur, S(420))

	local voile = vgui.Create("Panel", fr)
	fr.popover = voile
	voile:SetPos(0, 0)
	voile:SetSize(fr:GetSize())
	voile:MoveToFront()

	function voile:Fermer(choisi)
		if not choisi then UI.Sound("dropdown_close") end

		self:Remove()
	end

	voile.OnMousePressed = function(s) s:Fermer() end

	local x, y

	if IsValid(ancre) then
		x, y = ancre:LocalToScreen(0, ancre:GetTall() + S(4))
		x, y = fr:ScreenToLocal(x, y)

		-- plus large que son bouton : alignée sur son bord droit, elle ne sort pas de la fenêtre
		if largeur > ancre:GetWide() then x = x + ancre:GetWide() - largeur end

		-- pas la place dessous : au-dessus du bouton, sans le couvrir
		if y + boiteH > fr:GetTall() - S(4) then y = y - ancre:GetTall() - S(8) - boiteH end
	else
		x, y = fr:CursorPos()
	end

	local boite = vgui.Create("Panel", voile)
	boite:SetSize(largeur, boiteH)
	boite:SetPos(math.Clamp(x, S(4), fr:GetWide() - largeur - S(4)), math.Clamp(y, S(4), fr:GetTall() - boiteH - S(4)))
	boite:DockPadding(marge, marge, marge, marge)

	boite.Paint = function(_, w, h)
		local C = UI.Colors
		UI.RoundRect(0, 0, w, h, S(8), C.Line2)
		UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, C.Surface2)
	end

	local liste = vgui.Create("LimuleUIScroll", boite)
	liste:Dock(FILL)

	for _, o in ipairs(options) do
		if o.sep then
			local s = vgui.Create("Panel", liste)
			s:Dock(TOP)
			s:SetTall(sepH)

			s.Paint = function(_, w, h)
				surface.SetDrawColor(UI.Colors.Line)
				surface.DrawRect(S(4), math.floor(h / 2), w - S(8), 1)
			end
		else
			local b = vgui.Create("DButton", liste)
			b:SetText("")
			b:Dock(TOP)
			b:SetTall(ligneH)

			b.Paint = function(s, w, h)
				local C = UI.Colors
				local hov = UI.Anim(s, "h", (s:IsHovered() and not o.off) and 1 or 0, 20)

				if hov > 0 then UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov)) end

				local col = o.off and C.Text3 or (o.danger and C.Bad or (o.actif and C.Accent or C.Text))
				local tx = S(10)

				if o.icon then
					UI.DrawIcon(o.icon, tx + S(8), h / 2, 16, col)
					tx = tx + S(26)
				end

				UI.TextMidFit(s, o.label, police, tx, h / 2, w - tx - S(10), col)

				return true
			end

			b.DoClick = function()
				if o.off then
					UI.Sound("refused")

					return
				end

				if not o.muet then UI.Sound("pick") end -- muet : l'action joue son propre son

				voile:Fermer(true)

				if o.fn then o.fn() end
			end
		end
	end

	UI.Sound("dropdown_open")

	return voile
end

--[[ Curseur d'un réglage : libellé sur la première ligne ; dessous, le LimuleUISlider et le champ de saisie
     exacte. Glisser, molette (o.pas, o.pasFin avec Maj) ou valeur tapée puis Entrée. La valeur vit ailleurs
     (o.get / o.set) : le curseur et le champ la relisent à chaque image, une remise à zéro se voit donc tout
     de suite. La valeur du LimuleUISlider n'est pas affichée par lui (son texte est vide, sa colonne de valeur
     nulle) : c'est le champ qui la montre et qui la prend. ]]
local CURSEUR_H = 46 -- hauteur d'une rangée, en px 1080p

local function Curseur(UI, parent, label, o)
	local S = UI.S
	local min, max, dec = o.min, o.max, o.dec or 1
	local format = "%." .. dec .. "f"
	local champW, ligne1, ligne2 = S(72), S(20), S(26)

	local p = vgui.Create("Panel", parent)
	p:SetTall(S(CURSEUR_H))

	local champ = vgui.Create("LimuleUIEntry", p)
	champ:SetNumeric(true)
	champ.entry.LBDH_LangueBrut = true -- une valeur : jamais traduite

	local sl = vgui.Create("LimuleUISlider", p)
	sl:SetMinMax(min, max)
	sl:SetDecimals(dec)
	sl:SetFormat(function() return "" end)
	sl.LabelW = function() return 0 end
	sl:SetValue(o.get())
	sl.OnChange = function(_, v) o.set(v) end

	sl.OnMouseWheeled = function(_, delta)
		local pas = input.IsKeyDown(KEY_LSHIFT) and o.pasFin or o.pas
		o.set(math.Clamp(math.Round(o.get() + delta * pas, dec), min, max))
		UI.Sound(delta > 0 and "step_up" or "step_down")

		return true
	end

	champ.OnEnter = function(s, v)
		local n = tonumber((string.gsub(tostring(v or ""), ",", ".")))

		if n then o.set(math.Clamp(n, min, max)) end

		p.texte = nil
		s.entry:KillFocus()
	end

	champ.OnBlur = function() p.texte = nil end

	function p:PerformLayout(w)
		champ:SetSize(champW, ligne2)
		champ:SetPos(w - champW, ligne1)
		-- le LimuleUISlider garde 12 px après sa piste : il va jusqu'au champ, la piste s'arrête avant
		sl:SetPos(0, ligne1)
		sl:SetSize(w - champW, ligne2)
	end

	function p:Paint(w)
		local C = UI.Colors
		UI.TextMidFit(self, label, UI.Font(13, 500), 0, math.floor(ligne1 / 2), w, C.Text2)

		-- repère du zéro, sous le curseur
		if min < 0 and max > 0 then
			local x0, x1 = sl:TrackBounds(sl:GetWide())
			local zx = math.Round(x0 + (x1 - x0) * (-min) / (max - min))
			surface.SetDrawColor(C.Line2)
			surface.DrawRect(zx - 1, ligne1 + math.floor(ligne2 / 2) - S(7), 2, S(14))
		end
	end

	function p:Think()
		local v = tonumber(o.get()) or 0

		if not sl.dragging and sl:GetValue() ~= math.Clamp(v, min, max) then sl:SetValue(v) end

		if not champ:HasFocus() then
			local t = string.format(format, v)

			if t ~= self.texte then
				self.texte = t
				champ:SetValue(t)
			end
		end
	end

	return p
end

----------------------------------------------------------------
-- État de l'éditeur
----------------------------------------------------------------

local WH = {}
WepHolster.Editeur = WH -- pour l'aperçu sans GMod (scénario « holster »)

local function info(class)
	return WepHolster.wepInfo[class]
end

local function Son(nom)
	local UI = UIv3()

	if UI then UI.Sound(nom) end
end

function WH:MarkDirty()
	self.Dirty = true
end

function WH:Save(class)
	local i = info(class)

	if not i then return end

	i.notSavedYet = nil
	net.Start("applyWepHolsterData")
	net.WriteString(class)
	net.WriteTable(i)
	net.SendToServer()
	self.Dirty = false
	Son("success")
end

-- presse-papier de placement : on copie le reglage (os, offsets, mode,
-- emplacement) sans le modele, qui reste propre a chaque arme
function WH:CopyPlacement(class)
	local i = info(class)

	if not i then return end

	local swep = weapons.Get(class)

	self.Clipboard = {
		Bone = i.Bone,
		BoneOffset = {Vector(i.BoneOffset[1]), Angle(i.BoneOffset[2])},
		Auto = i.Auto,
		Family = i.Family,
	}

	self.ClipboardFrom = swep and swep.PrintName or class
	Son("copy")
end

function WH:PastePlacement(class, andSave)
	local c = self.Clipboard
	local i = info(class)

	if not c or not i then return end

	i.Bone = c.Bone
	i.BoneOffset = {Vector(c.BoneOffset[1]), Angle(c.BoneOffset[2])}
	i.Auto = c.Auto
	i.Family = c.Family
	WepHolster.RemoveHolsters(class)

	if andSave then
		self:Save(class)
	else
		self:MarkDirty()
		Son("add")
	end

	self:RefreshList()

	if self.Selected == class then
		self:BuildEditor()
	end
end

function WH:Delete(class)
	net.Start("deleteWHData")
	net.WriteString(class)
	net.SendToServer()
	WepHolster.wepInfo[class] = nil
	WepHolster.RemoveHolsters(class)
	Son("remove")

	if self.Selected == class then
		self.Selected = nil
		self:BuildEditor()
	end

	self:RefreshList()
end

----------------------------------------------------------------
-- Panneau d'édition (carte de droite)
----------------------------------------------------------------

function WH:BuildEditor()
	local host = self.EditHost

	if not IsValid(host) then return end

	local UI = UIv3()

	if not UI then return end

	local S = UI.S
	local fr = self.Frame

	-- une liste encore ouverte (os d'attache, « Parcourir ») part avec les réglages qu'on refait
	if IsValid(self.SelOs) then self.SelOs:CloseDrop(true) end
	if IsValid(fr) and IsValid(fr.popover) then fr.popover:Remove() end

	host:Clear()
	self.SelOs = nil
	local class = self.Selected
	local i = class and info(class)

	-- le repère d'os (HUD) ne vaut que pour l'arme éditée, en placement manuel
	WepHolster.lookingBone = (i and not i.Auto) and i.Bone or nil

	if not i then
		self.BoundInfo = nil
		local empty = vgui.Create("Panel", host)
		empty:Dock(FILL)

		function empty:Paint(w, h)
			local C = UI.Colors
			UI.DrawIcon("cursor-click", w * 0.5, h * 0.5 - S(34), 18, C.Text3)
			UI.TextMid("Sélectionnez une arme dans la liste", UI.Font(14, 600), w * 0.5, h * 0.5 - S(6), C.Text2, TEXT_ALIGN_CENTER)
			UI.TextMid("L'aperçu montrera votre personnage avec l'arme rengainée.", UI.Font(13, 500), w * 0.5, h * 0.5 + S(16), C.Text3, TEXT_ALIGN_CENTER)
		end

		return
	end

	local swep = weapons.Get(class)
	self.BoundInfo = i

	-- barre d'actions du bas (dockée en premier pour rester en bas)
	local acts = vgui.Create("Panel", host)
	acts:Dock(BOTTOM)
	acts:SetTall(S(36))
	acts:DockMargin(0, S(12), 0, 0)

	local bReset = Bouton(acts, "Remettre à zéro", "secondary", "arrow-counter-clockwise", function()
		i.BoneOffset[1].x, i.BoneOffset[1].y, i.BoneOffset[1].z = 0, 0, 0
		i.BoneOffset[2].p, i.BoneOffset[2].y, i.BoneOffset[2].r = 0, 0, 0
		WH:MarkDirty()
	end)

	local bDefault = Bouton(acts, "Valeurs par défaut", "secondary", "arrows-clockwise", function()
		net.Start("resetWHDataToDefault")
		net.WriteString(class)
		net.SendToServer()

		timer.Simple(0.25, function()
			if IsValid(WH.Frame) then
				WH:BuildEditor()
			end
		end)
	end)

	local bCopy = Bouton(acts, "Copier la position", "secondary", "copy", function()
		WH:CopyPlacement(class)
	end)

	bCopy.noClickSound = true -- le son « copie » suffit
	Bulle(bCopy, "Copie l'os, les offsets, le mode et l'emplacement de cette arme.")

	local bPaste = Bouton(acts, "Coller la position", "primary", "clipboard-text", function()
		WH:PastePlacement(class, false)
	end)

	bPaste.noClickSound = true

	Bulle(bPaste, function()
		if WH.Clipboard then
			return "Colle la position copiée depuis " .. tostring(WH.ClipboardFrom) .. "."
		end

		return "Copiez d'abord la position d'une arme."
	end)

	bPaste:SetEnabled(WH.Clipboard ~= nil)

	function acts:Think()
		local has = WH.Clipboard ~= nil

		if bPaste:IsEnabled() ~= has then bPaste:SetEnabled(has) end
	end

	function acts:PerformLayout(w, h)
		local gap = S(8)
		local bw = math.floor((w - gap * 3) / 4)

		for k, b in ipairs({bReset, bDefault, bCopy, bPaste}) do
			b:SetPos((bw + gap) * (k - 1), 0)
			b:SetSize(bw, h)
		end
	end

	-- en-tête : nom, classe, boutons Tester / Sauvegarder
	local testW, saveW, btnH = S(140), S(140), S(34)
	local head = vgui.Create("Panel", host)
	head:Dock(TOP)
	head:SetTall(S(52))
	head:DockMargin(0, 0, 0, S(10))

	function head:Paint(w)
		local C = UI.Colors
		local dispo = w - testW - saveW - S(8) - S(16)
		UI.TextMidFit(self, swep and swep.PrintName or class, UI.Font(20, 700), 0, S(13), dispo, C.Text)
		local f13 = UI.Font(13, 500)
		local tw = UI.TextMidFit(self, class, f13, 0, S(40), dispo, C.Text3)

		if WH.Dirty then
			UI.TextMidFit(self, "   •   modifications non sauvegardées", f13, tw, S(40), math.max(w - tw, 1), C.Warn)
		end
	end

	local btnTest = Bouton(head, "Tester en jeu", "secondary", "play", function()
		net.Start("whGiveTest")
		net.WriteString(class)
		net.SendToServer()
	end)

	Bulle(btnTest, "Se donner ou retirer cette arme pour la voir sur soi en jeu.")

	local btnSave = Bouton(head, "Sauvegarder", "primary", "floppy-disk", function()
		WH:Save(class)
	end)

	btnSave.noClickSound = true -- le son « réussi » suffit

	function head:PerformLayout(w)
		btnSave:SetSize(saveW, btnH)
		btnSave:SetPos(w - saveW, 0)
		btnTest:SetSize(testW, btnH)
		btnTest:SetPos(w - saveW - S(8) - testW, 0)
	end

	-- zone centrale : mannequin à gauche, réglages à droite
	local mid = vgui.Create("Panel", host)
	mid:Dock(FILL)

	local wrap = vgui.Create("Panel", mid)
	wrap:Dock(LEFT)
	wrap:SetWide(S(290))
	wrap:DockMargin(0, 0, S(14), 0)

	function wrap:Paint(w, h)
		Carte(UI, 0, 0, w, h, UI.Colors.Bg)
	end

	local viewbar = vgui.Create("Panel", wrap)
	viewbar:Dock(BOTTOM)
	viewbar:SetTall(S(30))
	viewbar:DockMargin(S(8), S(4), S(8), S(8))

	local aide = vgui.Create("Panel", wrap)
	aide:Dock(BOTTOM)
	aide:SetTall(S(22))
	aide:SetMouseInputEnabled(false)

	function aide:Paint(w, h)
		UI.TextMid("Glisser : tourner   •   Molette : zoom", UI.Font(13, 500), w * 0.5, h * 0.5, UI.Colors.Text3, TEXT_ALIGN_CENTER)
	end

	-- aperçu du personnage avec l'arme rengainée (vue 3D : pas d'équivalent dans la lib)
	local mp = vgui.Create("DModelPanel", wrap)
	mp:Dock(FILL)
	mp:DockMargin(S(4), S(4), S(4), 0)
	mp:SetModel(LocalPlayer():GetModel())
	mp:SetFOV(36)
	mp.Yaw = 195
	mp.Dist = 78
	mp.Height = 36
	mp:SetAnimated(true)
	mp:SetMouseInputEnabled(true)

	function mp:LayoutEntity(ent)
		if not self.Posed then
			for _, n in ipairs({"idle_all_01", "idle_unarmed", "idle_subtle", "idle_passive", "idle", "menu_walk"}) do
				local id = ent:LookupSequence(n)

				if id and id > 0 then
					ent:ResetSequence(id)
					break
				end
			end

			self.Posed = true
		end

		ent:SetAngles(Angle(0, 0, 0))
		self:RunAnimation()
	end

	-- (re)crée le modèle d'arme de l'aperçu quand le modèle change
	function mp:EnsureWeapon()
		local cur = WH.BoundInfo

		if not cur then return end
		if IsValid(self.Wep) and self.WepModel == cur.Model then return end

		if IsValid(self.Wep) then
			self.Wep:Remove()
		end

		local w = ClientsideModel(cur.Model or "", RENDERGROUP_OPAQUE)

		if not IsValid(w) then
			self.Wep = nil

			return
		end

		w:SetNoDraw(true)

		if isstring(cur.Bodygroups) then
			for k = 1, #cur.Bodygroups do
				local v = tonumber(string.sub(cur.Bodygroups, k, k), 36)

				if v and v > 0 then
					w:SetBodygroup(k - 1, v)
				end
			end
		end

		if isnumber(cur.Skin) and cur.Skin > 0 then
			w:SetSkin(cur.Skin)
		end

		self.Wep = w
		self.WepModel = cur.Model
		self.Spec = WepHolster.MeasureModel(w, cur.Model)
	end

	-- l'arme est dessinée sur le mannequin avec EXACTEMENT le calcul du jeu
	function mp:PostDrawModel(ent)
		local cur = WH.BoundInfo
		local w = self.Wep

		if not cur or not IsValid(w) then return end

		local pos, ang = WepHolster.GetTransform(ent, cur, self.Spec)

		if not pos then return end

		WepHolster.CacherPieces(w, WH.Selected)
		w:SetRenderOrigin(pos)
		w:SetRenderAngles(ang)
		w:SetupBones()
		w:DrawModel()
		w:SetRenderOrigin()
		w:SetRenderAngles()
	end

	function mp:Think()
		self:EnsureWeapon()

		if self.Dragging then
			if input.IsMouseDown(MOUSE_LEFT) then
				local mx = input.GetCursorPos()
				self.Yaw = (self.Yaw + (mx - (self.LastX or mx)) * 0.6) % 360
				self.LastX = mx
			else
				self.Dragging = false
				self:MouseCapture(false)
			end
		end

		local rad = math.rad(self.Yaw)
		self:SetCamPos(Vector(math.cos(rad) * self.Dist, math.sin(rad) * self.Dist, self.Height + self.Dist * 0.18))
		self:SetLookAt(Vector(0, 0, self.Height))
	end

	function mp:OnMousePressed()
		self.Dragging = true
		self.LastX = input.GetCursorPos()
		self:MouseCapture(true)
	end

	function mp:OnMouseReleased()
		self.Dragging = false
		self:MouseCapture(false)
	end

	function mp:OnMouseWheeled(delta)
		self.Dist = math.Clamp(self.Dist - delta * 6, 30, 170)

		return true
	end

	-- l'arme de l'aperçu ET le mannequin (l'ancien éditeur laissait le mannequin derrière lui)
	function mp:OnRemove()
		if IsValid(self.Wep) then
			self.Wep:Remove()
		end

		if IsValid(self.Entity) then
			self.Entity:Remove()
		end
	end

	local views = {{"Dos", 195}, {"Face", 15}, {"Gauche", 105}, {"Droite", 285}}
	local viewBtns = {}

	for k, v in ipairs(views) do
		local vyaw = v[2]

		viewBtns[k] = Bouton(viewbar, v[1], "secondary", nil, function()
			mp.Yaw = vyaw
		end)
	end

	function viewbar:PerformLayout(w, h)
		local gap = S(6)
		local bw = math.floor((w - gap * (#viewBtns - 1)) / #viewBtns)

		for k, b in ipairs(viewBtns) do
			b:SetPos((bw + gap) * (k - 1), 0)
			b:SetSize(bw, h)
		end
	end

	-- colonne des réglages
	local body = vgui.Create("LimuleUIScroll", mid)
	body:Dock(FILL)
	local droite = S(6) -- air entre les réglages et la barre de défilement

	local function section(title, haut)
		local sec = vgui.Create("Panel", body)
		sec:Dock(TOP)
		sec:SetTall(S(24))
		sec:DockMargin(0, haut or S(6), droite, S(4))

		function sec:Paint(_, h)
			UI.TextMid(title, UI.Font(14, 700), 0, h * 0.5, UI.Colors.Text)
		end

		return sec
	end

	-- rangée de boutons de même largeur ; celui dont est() est vrai passe en couleur d'accent
	local function rangee()
		local row = vgui.Create("Panel", body)
		row:Dock(TOP)
		row:SetTall(S(34))
		row:DockMargin(0, 0, droite, S(4))
		row.boutons = {}

		function row:Choix(texte, est, clic)
			local b = Bouton(self, texte, "secondary", nil, clic)
			b.est = est
			self.boutons[#self.boutons + 1] = b

			return b
		end

		function row:Marquer()
			for _, b in ipairs(self.boutons) do
				b:SetVariant(b.est() and "primary" or "secondary")
			end
		end

		function row:PerformLayout(w, h)
			local n = math.max(#self.boutons, 1)
			local gap = S(6)
			local bw = math.floor((w - gap * (n - 1)) / n)

			for k, b in ipairs(self.boutons) do
				b:SetPos((bw + gap) * (k - 1), 0)
				b:SetSize(bw, h)
			end
		end

		return row
	end

	-- mode de placement
	section("Mode de placement", 0)
	local modes = rangee()

	for _, mode in ipairs({{"Automatique", true}, {"Manuel (os)", false}}) do
		local isauto = mode[2]

		modes:Choix(mode[1], function() return (i.Auto == true) == isauto end, function()
			if isauto then
				i.Auto = true
				i.Family = i.Family or (swep and WepHolster.ClassToPreset[swep.Class or ""]) or "longgun"
			else
				i.Auto = nil
			end

			WH:MarkDirty()
			WH:BuildEditor()
			WH:RefreshList()
		end)
	end

	modes:Marquer()

	if i.Auto then
		section("Emplacement sur le corps")
		local famp = rangee()

		for _, f in ipairs(FAMILIES) do
			local b = famp:Choix(f.name, function() return i.Family == f.id end, function()
				i.Family = f.id
				WH:MarkDirty()
				WH:RefreshList()
				famp:Marquer()
			end)

			Bulle(b, f.desc)
		end

		famp:Marquer()
	else
		section("Os d'attache")

		local sel = vgui.Create("LimuleUISelect", body)
		sel:Dock(TOP)
		sel:DockMargin(0, 0, droite, S(4))
		sel:SetTall(S(34))
		sel:SetOptions(playerBones)
		sel:SetValue(i.Bone)
		self.SelOs = sel

		sel.OnSelect = function(_, value)
			i.Bone = value
			WepHolster.lookingBone = value
			WH:MarkDirty()
		end
	end

	-- aide : coupée à la largeur de la colonne (la version anglaise traduit la phrase avant de la couper)
	local hint = vgui.Create("Panel", body)
	hint:Dock(TOP)
	hint:DockMargin(0, S(4), droite, 0)
	hint:SetMouseInputEnabled(false)

	local phrases = i.Auto and {
		"Ajustement fin par-dessus le placement auto (tout à 0 = auto pur).",
		"Molette sur un curseur : pas de 1  •  Maj + molette : 0,1",
	} or {
		"Position et angle absolus depuis l'os choisi.",
		"Molette sur un curseur : pas de 1  •  Maj + molette : 0,1",
	}

	function hint:Lignes(w)
		local lignes = {}

		for _, phrase in ipairs(phrases) do
			for _, l in ipairs(UI.Wrap(Tr(phrase), UI.Font(13, 500), w)) do
				lignes[#lignes + 1] = l
			end
		end

		return lignes
	end

	function hint:PerformLayout(w)
		if w < S(40) then return end

		local hh = #self:Lignes(w) * S(18) + S(2)

		if self:GetTall() ~= hh then self:SetTall(hh) end
	end

	function hint:Paint(w)
		local C = UI.Colors

		for k, l in ipairs(self:Lignes(w)) do
			UI.Text(l, UI.Font(13, 500), 0, (k - 1) * S(18), C.Text3)
		end
	end

	section("Position")
	local lim = i.Auto and 20 or 40

	local axes = {
		{"Droite / gauche   (X)", "x"},
		{"Avant / arrière   (Y)", "y"},
		{"Haut / bas   (Z)", "z"},
	}

	for _, a in ipairs(axes) do
		local key = a[2]

		local sl = Curseur(UI, body, a[1], {
			min = -lim, max = lim, dec = 1, pas = 1, pasFin = 0.1,
			get = function() return i.BoneOffset[1][key] end,
			set = function(v)
				i.BoneOffset[1][key] = v
				WH:MarkDirty()
			end,
		})

		sl:Dock(TOP)
		sl:DockMargin(0, 0, droite, S(4))
	end

	section("Rotation")

	local angs = {
		{"Pitch   (basculer avant / arrière)", "p"},
		{"Yaw   (pivoter à plat)", "y"},
		{"Roll   (rouler sur l'axe du canon)", "r"},
	}

	for _, a in ipairs(angs) do
		local key = a[2]

		local sl = Curseur(UI, body, a[1], {
			min = -180, max = 180, dec = 1, pas = 1, pasFin = 0.1,
			get = function() return i.BoneOffset[2][key] end,
			set = function(v)
				i.BoneOffset[2][key] = v
				WH:MarkDirty()
			end,
		})

		sl:Dock(TOP)
		sl:DockMargin(0, 0, droite, S(4))
	end

	section("Modèle affiché")

	local mdlRow = vgui.Create("Panel", body)
	mdlRow:Dock(TOP)
	mdlRow:DockMargin(0, 0, droite, S(2))
	mdlRow:SetTall(S(34))

	local mdlErr = vgui.Create("Panel", body)
	mdlErr:Dock(TOP)
	mdlErr:DockMargin(0, 0, droite, 0)
	mdlErr:SetTall(S(22))

	function mdlErr:Paint(w, h)
		if not self.Msg then return end

		local C = UI.Colors
		local col = self.Ok and C.Ok or C.Bad
		UI.DrawIcon(self.Ok and "check-circle" or "x-circle", S(7), h * 0.5, 14, col)
		UI.TextMidFit(self, self.Msg, UI.Font(13, 500), S(20), h * 0.5, w - S(20), col)
	end

	local mdlEntry = vgui.Create("LimuleUIEntry", mdlRow)
	mdlEntry:SetValue(i.Model or "")
	mdlEntry.entry.LBDH_LangueBrut = true -- un chemin de fichier : jamais traduit
	mdlEntry.noEnterSound = true

	-- applique un chemin de modèle. On valide avec file.Exists (fiable) plutôt
	-- qu'avec util.IsValidModel, qui renvoie faux pour des modèles valides mais
	-- pas encore précachés côté client — c'est ce qui annulait la saisie.
	local function applyModel(v)
		if not IsValid(mdlErr) then return false end

		v = string.Trim(v or "")
		v = string.gsub(v, "\\", "/")
		v = string.gsub(v, "\"", "")
		v = string.lower(v)
		mdlEntry:SetError(true)

		if v == "" then
			mdlErr.Msg, mdlErr.Ok = "Chemin vide.", false

			return false
		end

		if string.Right(v, 4) ~= ".mdl" then
			mdlErr.Msg, mdlErr.Ok = "Le chemin doit finir par .mdl", false

			return false
		end

		if not file.Exists(v, "GAME") and not util.IsValidModel(v) then
			mdlErr.Msg, mdlErr.Ok = "Introuvable : " .. v, false

			return false
		end

		i.Model = v
		mdlEntry:SetValue(v)
		mdlEntry:SetError(false)
		WepHolster.RemoveHolsters(class)
		WH:MarkDirty()
		mdlErr.Msg, mdlErr.Ok = "Modèle appliqué — pensez à sauvegarder.", true

		return true
	end

	mdlEntry.OnEnter = function(s, v)
		Son(applyModel(v) and "enter" or "error")
		s.entry:KillFocus()
	end

	mdlEntry.OnBlur = function(_, v)
		if string.lower(string.Trim(v or "")) ~= string.lower(i.Model or "") then
			applyModel(v)
		end
	end

	-- liste les autres modèles du même dossier (ex : variantes d'une arme)
	local browse
	browse = Bouton(mdlRow, "Parcourir", "secondary", "folder-open", function()
		if not IsValid(WH.Frame) then return end

		local dir = string.GetPathFromFilename(i.Model or "") or ""
		local options = {}

		if dir ~= "" then
			local files = file.Find(dir .. "*.mdl", "GAME")

			for _, f in ipairs(files or {}) do
				local full = dir .. f

				options[#options + 1] = {
					label = f,
					actif = string.lower(full) == string.lower(i.Model or ""),
					fn = function() applyModel(full) end,
				}
			end
		end

		if #options == 0 then
			options[1] = {label = "Aucun modèle dans " .. dir, off = true}
		end

		if swep then
			local orig = WepHolster.GetWeaponModel(swep)

			if orig and orig ~= "" then
				options[#options + 1] = {sep = true}
				options[#options + 1] = {
					label = "Modèle d'origine de l'arme",
					icon = "arrow-u-up-left",
					fn = function() applyModel(orig) end,
				}
			end
		end

		OuvrirMenu(UI, WH.Frame, options, browse)
	end)

	browse.noClickSound = true -- le son d'ouverture de la liste suffit
	browse:Dock(RIGHT)
	browse:SetWide(S(118))
	browse:DockMargin(S(6), 0, 0, 0)
	Bulle(browse, "Choisir un autre modèle du même dossier.")
	mdlEntry:Dock(FILL) -- docké en dernier : le FILL doit venir après le RIGHT
end

----------------------------------------------------------------
-- Liste (carte de gauche)
----------------------------------------------------------------

function WH:MakeRow(parent, class, i)
	local UI = UIv3()

	if not UI then return end

	local S = UI.S
	local swep = weapons.Get(class)
	local name = swep and swep.PrintName or WepHolster.HL2Weps[class] or class
	local row = vgui.Create("DButton", parent)
	row:Dock(TOP)
	row:DockMargin(0, 0, S(6), S(4))
	row:SetTall(S(48))
	row:SetText("")

	row.DoClick = function()
		UI.Sound("click")
		WH.Selected = class
		WH.Dirty = false
		WH:BuildEditor()
	end

	row.DoRightClick = function()
		if not IsValid(WH.Frame) then return end

		OuvrirMenu(UI, WH.Frame, {
			{label = "Copier la position", icon = "copy", muet = true, fn = function() WH:CopyPlacement(class) end},
			{label = "Coller la position (et sauvegarder)", icon = "clipboard-text", muet = true, off = not WH.Clipboard, fn = function() WH:PastePlacement(class, true) end},
			{sep = true},
			{label = "Retirer ce holster", icon = "trash", danger = true, muet = true, fn = function() WH:Delete(class) end},
		})
	end

	-- suppression directe depuis la liste : un clic arme la corbeille (3 s), le deuxième retire
	local del = vgui.Create("LimuleUIIconButton", row)
	del:SetIcon("trash", 16)
	del.Pending = 0
	del.noClickSound = true -- un son par clic : « clic » pour armer, « retrait » pour retirer

	Bulle(del, function()
		return del.Pending > CurTime() and "Cliquer encore pour retirer" or "Retirer ce holster"
	end)

	function del:Think()
		-- couleur lue à chaque image : elle suit le thème
		local arme = self.Pending > CurTime()
		local rouge = arme and UI.Colors.Bad or nil
		self:SetIcon(arme and "check" or "trash", 16)
		self:SetColors(rouge, rouge)
	end

	del.DoClick = function(s)
		if s.Pending > CurTime() then
			WH:Delete(class)
		else
			s.Pending = CurTime() + 3
			UI.Sound("click")
		end
	end

	function row:Paint(w, h)
		local C = UI.Colors
		local sel = WH.Selected == class
		local hov = UI.Anim(self, "h", (self:IsHovered() or del:IsHovered()) and 1 or 0, 20)

		if sel then
			UI.RoundRect(0, 0, w, h, S(8), UI.Mix(C.Surface2, C.Accent, 0.16))
			UI.RoundRect(S(4), S(12), S(3), h - S(24), S(2), C.Accent)
		elseif hov > 0 then
			UI.RoundRect(0, 0, w, h, S(8), UI.Alpha(C.Surface3, 255 * hov))
		end

		-- pastille : emplacement (placement automatique) ou « Manuel »
		local tag = i.Auto and (FAMILY_NAME[i.Family or "longgun"] or "Auto") or "Manuel"
		local ftag = UI.Font(13, 600)
		local tagw = UI.TextW(tag, ftag) + S(18)
		local tagx = w - S(40) - tagw
		-- sur la ligne choisie (déjà teintée), la pastille est plus soutenue pour rester visible
		UI.RoundRect(tagx, math.floor(h / 2) - S(11), tagw, S(22), S(11),
			i.Auto and UI.Mix(C.Surface2, C.Accent, sel and 0.3 or 0.16) or (sel and C.Line2 or C.Surface3))
		UI.TextMid(tag, ftag, tagx + tagw * 0.5, h * 0.5, i.Auto and C.Accent or C.Text2, TEXT_ALIGN_CENTER)

		local dispo = tagx - S(14) - S(10)
		UI.TextMidFit(self, name, UI.Font(14, 600), S(14), S(15), dispo, C.Text)

		if del.Pending > CurTime() then
			UI.TextMidFit(self, "Cliquer encore pour retirer", UI.Font(13, 500), S(14), S(33), dispo, C.Bad)
		else
			UI.TextMidFit(self, class, UI.Font(13, 500), S(14), S(33), dispo, C.Text3)
		end

		return true
	end

	function row:PerformLayout(w, h)
		del:SetPos(w - S(6) - del:GetWide(), math.floor((h - del:GetTall()) / 2))
	end

	return row
end

function WH:RefreshList()
	local list = self.List

	if not IsValid(list) then return end

	list:Clear()
	local filter = string.lower(self.Search or "")
	local fam = self.Filter
	local entries = {}

	for class, i in pairs(WepHolster.wepInfo) do
		local swep = weapons.Get(class)
		local name = swep and swep.PrintName or WepHolster.HL2Weps[class] or class
		local okfam = true

		if fam == "manual" then
			okfam = not i.Auto
		elseif fam then
			okfam = i.Auto and (i.Family or "longgun") == fam
		end

		if okfam and (filter == "" or string.find(string.lower(name), filter, 1, true) or string.find(string.lower(class), filter, 1, true)) then
			entries[#entries + 1] = {class = class, name = name, info = i}
		end
	end

	table.sort(entries, function(a, b)
		return a.name < b.name
	end)

	for _, e in ipairs(entries) do
		self:MakeRow(list, e.class, e.info)
	end

	self.Count = #entries
	self.LastCount = table.Count(WepHolster.wepInfo)
end

----------------------------------------------------------------
-- Fenêtre principale
----------------------------------------------------------------

local HOOK = "LBDH_WeaponHolster"

function WH:Fermer()
	local fr = self.Frame

	if not IsValid(fr) or fr.ferme then return end

	fr.ferme = true

	if IsValid(self.SelOs) then self.SelOs:CloseDrop(true) end
	if IsValid(fr.popover) then fr.popover:Remove() end

	WepHolster.lookingBone = nil
	Son("close")

	fr:AlphaTo(0, 0.12, 0, function()
		if IsValid(fr) then fr:Remove() end
	end)
end

--[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme. Une liste ouverte (clic droit, « Parcourir »,
     os d'attache) se referme d'abord. Posé à l'ouverture, retiré quand la fenêtre disparaît. ]]
local function Echap()
	local fr = WH.Frame

	if not IsValid(fr) then
		hook.Remove("OnPauseMenuShow", HOOK)

		return
	end

	local UI = Limule and Limule.UI

	if UI and IsValid(UI.Dialog) then return end

	if IsValid(fr.popover) then
		fr.popover:Fermer()
	elseif IsValid(WH.SelOs) and IsValid(WH.SelOs.drop) then
		WH.SelOs:CloseDrop()
	else
		WH:Fermer()
	end

	return false
end

-- garder = vrai : la fenêtre est refaite (échelle de l'interface), sans son et sans perdre l'état.
function WH:Open(garder)
	if IsValid(self.Frame) then
		local enFermeture = self.Frame.ferme

		if not garder and not enFermeture then
			self:Fermer()

			return
		end

		self.Frame:Remove()
	end

	local UI = UIv3()

	if not UI then
		chat.AddText(Color(210, 160, 50), "[Holsters] ", color_white, "L'éditeur demande LimuleLib v3.")

		return
	end

	local S = UI.S
	local pad, ecart = S(20), S(12)
	local W = math.min(S(1180), ScrW() - S(60))
	local H = math.min(S(900), ScrH() - S(60))
	local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
	local hautY = by + S(80)
	local carteH = H - S(80) - pad
	local gaucheW = S(376)
	local droiteW = W - pad * 2 - ecart - gaucheW

	-- plein écran : le voile couvre le jeu, la boîte est centrée dedans
	local frame = vgui.Create("EditablePanel")
	self.Frame = frame
	frame:SetPos(0, 0)
	frame:SetSize(ScrW(), ScrH())
	frame:MakePopup()

	if not garder then
		frame:SetAlpha(0)
		frame:AlphaTo(255, 0.16, 0)
	end

	function frame:Paint(pw, ph)
		local C = UI.Colors
		local f13 = UI.Font(13, 500)
		-- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
		surface.SetDrawColor(UI.Alpha(C.Veil, 110))
		surface.DrawRect(0, 0, pw, ph)

		UI.RoundRect(bx, by, W, H, S(12), C.Line)
		UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

		-- en-tête : icône dans un rond, titre, aide (nombre d'armes, presse-papier)
		local r = S(18)
		UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
		UI.DrawIcon("backpack", bx + pad + r, by + pad + r, 18, C.Accent)
		local tx = bx + pad + r * 2 + S(12)
		UI.TextMid("Holsters d'armes", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
		local tw = UI.TextMid(tostring(WH.Count or 0) .. " arme(s) affichée(s)", f13, tx, by + pad + S(29), C.Text2)

		if WH.ClipboardFrom then
			local cx = tx + tw + S(18)
			UI.DrawIcon("clipboard-text", cx + S(7), by + pad + S(29), 14, C.Accent)
			UI.TextMidFit(self, "Presse-papier : " .. WH.ClipboardFrom, f13, cx + S(20), by + pad + S(29), bx + W - pad - S(60) - cx - S(20), C.Accent)
		end
	end
	-- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix, par Échap ou par la commande

	local close = vgui.Create("LimuleUIIconButton", frame)
	close:SetIcon("x", 16)
	close:SetPos(bx + W - pad - close:GetWide(), by + pad + S(4))
	close.noClickSound = true -- le son de fermeture suffit
	close.DoClick = function() WH:Fermer() end

	---------------------------------------------------------------------------
	-- carte de gauche : recherche, filtres, liste, ajout
	---------------------------------------------------------------------------

	local m = S(12)
	local dedans = gaucheW - m * 2
	local left = vgui.Create("Panel", frame)
	left:SetPos(bx + pad, hautY)
	left:SetSize(gaucheW, carteH)

	function left:Paint(pw, ph)
		Carte(UI, 0, 0, pw, ph)

		if (WH.Count or 0) == 0 then
			UI.TextMid("Aucune arme ne correspond.", UI.Font(13, 500), pw * 0.5, m + S(80) + S(60), UI.Colors.Text3, TEXT_ALIGN_CENTER)
		end
	end

	-- le texte d'attente est dessiné par le moteur : la version anglaise ne le voit pas passer, on le traduit ici
	local attente = Tr("Rechercher une arme...")
	local search

	if UI.SearchField then
		search = UI.SearchField(left, attente)
		search.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur à droite : toute la largeur au texte
	else
		search = vgui.Create("LimuleUIEntry", left)
		search:SetPlaceholder(attente)
	end

	search:SetPos(m, m)
	search:SetSize(dedans, S(34))
	search.noEnterSound = true
	search.entry.LBDH_LangueBrut = true -- texte tapé : jamais traduit

	if (self.Search or "") ~= "" then search:SetValue(self.Search) end

	search.OnChange = function(_, val)
		WH.Search = val
		WH:RefreshList()
	end

	-- filtres par emplacement : des LimuleUIButton, celui du filtre en cours en couleur d'accent
	local filters = {{false, "Toutes"}, {"longgun", "Dos"}, {"pistol", "Hanche"}, {"grenade", "Ceinture"}, {"manual", "Manuel"}}
	local filtreBtns = {}

	local function MarquerFiltres()
		for _, b in ipairs(filtreBtns) do
			b:SetVariant((WH.Filter or false) == b.filtre and "primary" or "secondary")
		end
	end

	do
		-- la place est partagée selon la longueur des libellés : cinq boutons tiennent dans la carte
		local police, gap = UI.Font(13, 600), S(6)
		local total, larg = 0, {}

		for k, f in ipairs(filters) do
			larg[k] = UI.TextW(f[2], police)
			total = total + larg[k]
		end

		local marge = math.max(math.floor((dedans - gap * (#filters - 1) - total) / (#filters * 2)), S(4))
		local fx = m

		for k, f in ipairs(filters) do
			local id = f[1]

			local b = Bouton(left, f[2], "secondary", nil, function()
				WH.Filter = id or nil
				MarquerFiltres()
				WH:RefreshList()
			end)

			b.filtre = id
			local bw = k == #filters and (m + dedans - fx) or (larg[k] + marge * 2)
			b:SetPos(fx, m + S(42))
			b:SetSize(bw, S(30))
			fx = fx + bw + gap
			filtreBtns[k] = b
		end

		MarquerFiltres()
	end

	local basH = S(34) + S(8) + S(34) + m
	local list = vgui.Create("LimuleUIScroll", left)
	list:SetPos(m, m + S(80))
	list:SetSize(dedans, carteH - (m + S(80)) - S(8) - basH)
	self.List = list

	local function addWeapon(class, model, swep)
		if not class or class == "" then return end

		if not WepHolster.wepInfo[class] then
			local entry = {
				Model = model or "models/weapons/w_rif_ak47.mdl",
				Bone = "ValveBiped.Bip01_R_Clavicle",
				BoneOffset = {Vector(0, 0, 0), Angle(0, 0, 0)},
				Bodygroups = swep and swep.DefaultBodygroups or nil,
				Skin = swep and swep.DefaultSkin or nil,
				notSavedYet = true,
			}

			if swep and swep.ARC9 then
				entry.Auto = true
				entry.Family = WepHolster.ClassToPreset[swep.Class or ""] or "longgun"
			else
				entry.BoneOffset = {Vector(13, 4, 5), Angle(90, 0, 100)}
			end

			WepHolster.wepInfo[class] = entry
		end

		WH.Selected = class
		WH.Dirty = true
		WepHolster.RemoveHolsters(class)
		WH:RefreshList()
		WH:BuildEditor()
		UI.Sound("add")
	end

	local addW = S(104)
	local addY = carteH - basH
	local addEntry = vgui.Create("LimuleUIEntry", left)
	addEntry:SetPos(m, addY)
	addEntry:SetSize(dedans - addW - S(8), S(34))
	addEntry:SetPlaceholder(Tr("classe de l'arme (ex : arc9_doi_k98)"))
	addEntry:SetMono(true)
	addEntry.noEnterSound = true
	addEntry.entry.LBDH_LangueBrut = true -- une classe d'arme : jamais traduite

	local addBtn = Bouton(left, "Ajouter", "primary", "plus", function()
		local class = string.Trim(addEntry:GetValue())

		if class == "" then
			UI.Sound("refused")
			addEntry:Focus()

			return
		end

		local swep = weapons.Get(class)
		addWeapon(class, swep and WepHolster.GetWeaponModel(swep), swep)
		addEntry:SetValue("")
	end)

	addBtn.noClickSound = true -- le son « ajout » suffit
	addBtn:SetPos(m + dedans - addW, addY)
	addBtn:SetSize(addW, S(34))

	addEntry.OnEnter = function()
		addBtn:DoClick()
	end

	local handBtn = Bouton(left, "Ajouter l'arme que je tiens en main", "secondary", "hand-grabbing", function()
		local wep = LocalPlayer():GetActiveWeapon()

		if IsValid(wep) then
			addWeapon(wep:GetClass(), WepHolster.GetWeaponModel(wep), wep)
		else
			UI.Sound("refused")
		end
	end)

	handBtn.noClickSound = true
	handBtn:SetPos(m, addY + S(34) + S(8))
	handBtn:SetSize(dedans, S(34))

	---------------------------------------------------------------------------
	-- carte de droite : l'arme éditée
	---------------------------------------------------------------------------

	local right = vgui.Create("Panel", frame)
	right:SetPos(bx + pad + gaucheW + ecart, hautY)
	right:SetSize(droiteW, carteH)
	right:DockPadding(S(16), S(14), S(16), S(14))

	function right:Paint(pw, ph)
		Carte(UI, 0, 0, pw, ph)
	end

	self.EditHost = right

	if not garder then self.Dirty = false end

	self:RefreshList()
	self:BuildEditor()

	local nextCheck = 0

	function frame:Think()
		if self.ferme or CurTime() < nextCheck then return end

		nextCheck = CurTime() + 0.5

		if table.Count(WepHolster.wepInfo) ~= (WH.LastCount or 0) then
			WH:RefreshList()

			if WH.Selected and not WepHolster.wepInfo[WH.Selected] then
				WH.Selected = nil
				WH:BuildEditor()
			end
		end

		-- le serveur a renvoyé une nouvelle table pour l'arme éditée :
		-- on se rebranche dessus sinon les curseurs n'agiraient plus en direct
		if WH.Selected and WH.BoundInfo and WepHolster.wepInfo[WH.Selected] and WepHolster.wepInfo[WH.Selected] ~= WH.BoundInfo then
			WH.Dirty = false
			WH:BuildEditor()
			WH:RefreshList()
		end
	end

	function frame:OnRemove()
		if WH.Frame ~= self then return end

		hook.Remove("OnPauseMenuShow", HOOK)
		WepHolster.lookingBone = nil
		WH.Frame = nil
		WH.List = nil
		WH.EditHost = nil
		WH.SelOs = nil
	end

	hook.Add("OnPauseMenuShow", HOOK, Echap)

	if not garder then UI.Sound("open") end

	return frame
end

concommand.Add("weapon_holsters_editor", function()
	if not LocalPlayer():IsSuperAdmin() then
		Notifier("Réservé aux superadmins.", "ERROR")

		return
	end

	WH:Open()
end)

-- L'échelle de l'interface change : la fenêtre se refait à la bonne taille, sélection et réglages gardés.
hook.Add("Limule.UI.ScaleChanged", HOOK, function()
	if not IsValid(WH.Frame) or WH.Frame.ferme then return end

	timer.Simple(0, function()
		if IsValid(WH.Frame) and not WH.Frame.ferme then WH:Open(true) end
	end)
end)

----------------------------------------------------------------
-- Menu Options du spawnmenu (menu Q, onglet des réglages)
----------------------------------------------------------------

--[[ Un seul bloc aux composants de la lib, posé dans le panneau du menu Q : réglages du joueur (affichage,
     distance), réglages du serveur (les deux convars, envoyées au serveur qui vérifie le rang), bouton de
     l'éditeur. Chaque case relit sa convar : elle revient en place si le serveur refuse. ]]
function WepHolster.PanneauReglages(UI, parent)
	local S = UI.S
	local bloc = vgui.Create("Panel", parent)
	local elements = {}

	local function Titre(texte)
		elements[#elements + 1] = {titre = texte}
	end

	local function Case(con_name, changer)
		local con = GetConVar(con_name)

		if not con then return end

		local aide = con:GetHelpText()

		if not aide or aide == "" then aide = AIDE_CONVAR[con_name] or "Réglage" end

		local tg = vgui.Create("LimuleUIToggle", bloc)
		tg:SetValue(con:GetBool(), true)
		tg.OnChange = function(_, b) changer(b) end

		function tg:Think()
			local c = GetConVar(con_name)

			if c and c:GetBool() ~= self:GetValue() and RealTime() > (self.attente or 0) then
				self:SetValue(c:GetBool(), true)
			end
		end

		-- la convar suit avec un temps de retard : on lui laisse une seconde avant de la relire
		local base = tg.DoClick

		tg.DoClick = function(s)
			s.attente = RealTime() + 1
			base(s)
		end

		elements[#elements + 1] = {case = tg, texte = aide}
	end

	Titre("Réglages client :")

	Case("cl_weapon_holsters", function(b)
		RunConsoleCommand("cl_weapon_holsters", b and "1" or "0")
		WepHolster.RemoveHolsters()
	end)

	local cvDist = GetConVar("cl_weapon_holsters_distance")

	if cvDist then
		elements[#elements + 1] = {
			pnl = Curseur(UI, bloc, "Distance d'affichage", {
				min = 0, max = 10000, dec = 0, pas = 100, pasFin = 10,
				get = function() return bloc.distance or cvDist:GetInt() end,
				set = function(v)
					-- la convar ne change qu'à l'image suivante : on montre tout de suite la valeur demandée
					bloc.distance = math.Round(v)
					bloc.distanceT = RealTime() + 0.5
					RunConsoleCommand("cl_weapon_holsters_distance", tostring(bloc.distance))
				end,
			}),
			haut = S(CURSEUR_H),
		}
	end

	Titre("Réglages administrateur :")

	for _, con_name in ipairs({"sv_weapon_holsters", "sv_weapon_holsters_auto_arc9"}) do
		Case(con_name, function(b)
			net.Start("WepHolsters_Settings")
			net.WriteString(con_name)
			net.WriteString(b and "1" or "0")
			net.SendToServer()
		end)
	end

	local editeur = Bouton(bloc, "Ouvrir l'éditeur", "primary", "sliders-horizontal", function()
		RunConsoleCommand("weapon_holsters_editor")
	end)

	editeur:SetEnabled(LocalPlayer():IsSuperAdmin())
	elements[#elements + 1] = {pnl = editeur, haut = S(36)}

	function bloc:Think()
		if self.distance and RealTime() > (self.distanceT or 0) then self.distance = nil end
	end

	function bloc:PerformLayout(w)
		if w < S(80) then return end

		local m = S(14)
		local f13 = UI.Font(13, 500)
		local y = m

		for k, e in ipairs(elements) do
			if e.titre then
				if k > 1 then y = y + S(8) end

				e.y = y
				y = y + S(28)
			elseif e.case then
				local tw, th = e.case:GetSize()
				e.lignes = UI.Wrap(Tr(e.texte), f13, w - m * 2 - tw - S(12))
				local hh = math.max(#e.lignes * S(18), th)
				e.y = y
				e.case:SetPos(w - m - tw, y + math.floor((hh - th) / 2))
				y = y + hh + S(12)
			else
				e.pnl:SetPos(m, y)
				e.pnl:SetSize(w - m * 2, e.haut)
				y = y + e.haut + S(10)
			end
		end

		y = y - S(10) + m

		if self:GetTall() ~= y then self:SetTall(y) end
	end

	function bloc:Paint(w, h)
		local C = UI.Colors
		local m = S(14)
		local f13 = UI.Font(13, 500)
		Carte(UI, 0, 0, w, h, C.Surface1)

		for _, e in ipairs(elements) do
			if e.titre and e.y then
				UI.TextMid(e.titre, UI.Font(14, 700), m, e.y + S(10), C.Text)
			elseif e.case and e.lignes then
				local hh = math.max(#e.lignes * S(18), e.case:GetTall())
				local ty = e.y + math.floor((hh - #e.lignes * S(18)) / 2)

				for k, l in ipairs(e.lignes) do
					UI.Text(l, f13, m, ty + (k - 1) * S(18), C.Text2)
				end
			end
		end
	end

	return bloc
end

local panneauQ -- le panneau du menu Q qui porte le bloc (pour le refaire si l'échelle change)

hook.Add("PopulateToolMenu", "weapon_holsters_editor_spawnmenu", function()
	spawnmenu.AddToolMenuOption("Options", "Player", "weapon_holsters_editor_spawnmenu_entry", "Holsters d'armes", "", "", function(panel)
		local UI = UIv3()

		if not UI then
			-- sans LimuleLib v3 : les deux réglages du joueur, par les contrôles du menu Q
			panel:CheckBox(AIDE_CONVAR.cl_weapon_holsters, "cl_weapon_holsters")
			panel:NumSlider("Distance d'affichage", "cl_weapon_holsters_distance", 0, 10000, 0)

			return
		end

		panneauQ = panel
		panel:AddItem(WepHolster.PanneauReglages(UI, panel))
	end, {})
end)

-- L'échelle de l'interface change : les composants du bloc ont pris leur taille à leur création, il est refait.
hook.Add("Limule.UI.ScaleChanged", HOOK .. "_MenuQ", function()
	timer.Simple(0, function()
		local UI = UIv3()

		if not UI or not IsValid(panneauQ) or not panneauQ.Clear or not panneauQ.AddItem then return end

		panneauQ:Clear()
		panneauQ:AddItem(WepHolster.PanneauReglages(UI, panneauQ))
	end)
end)

----------------------------------------------------------------
-- Repère visuel de l'os pendant l'édition manuelle
----------------------------------------------------------------

hook.Add("HUDPaint", "whBoneIndicator", function()
	if not WepHolster.lookingBone then return end

	local UI = UIv3()

	if not UI then return end

	local C = UI.Colors
	local d = UI.S(10)
	local d2 = UI.S(6)

	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) and ply:Alive() and not ply:IsDormant() then
			local bone = ply:LookupBone(WepHolster.lookingBone)
			local matrix = bone and ply:GetBoneMatrix(bone)

			if matrix then
				local pos = matrix:GetTranslation():ToScreen()
				UI.RoundRect(pos.x - d / 2, pos.y - d / 2, d, d, d / 2, UI.Alpha(C.Bg, 200))
				UI.RoundRect(pos.x - d2 / 2, pos.y - d2 / 2, d2, d2, d2 / 2, C.Accent)
			end
		end
	end
end)

