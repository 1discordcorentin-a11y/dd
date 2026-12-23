-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_menu.lua







local I = KvnImpact
local C = I.Config
local CO = C.Couleurs
local CR = C.Reticule
local R = I.R

local function ecouter()
	local liste = { { 0, "corps" }, { 0.2, "corps" }, { 0.45, "gilet" }, { 0.8, "tete" }, { 1.5, "giletCasse" },
		{ 2.2, "munitions" }, { 2.4, "munitions" } }
	for _, e in ipairs(liste) do timer.Simple(e[1], function() I.Son(e[2]) end) end
end



local panneau

local function bascule(parent, x, y, w, h, lire, ecrire)
	local b = vgui.Create("DButton", parent)
	b:SetPos(x, y) b:SetSize(w, h) b:SetText("")
	b.k = lire() and 1 or 0
	function b:Paint(pw, ph)
		local on = lire()
		self.k = Lerp(math.min(1, FrameTime() * 14), self.k, on and 1 or 0)
		draw.RoundedBox(ph / 2, 0, 0, pw, ph, on and CO.turquoise or CO.grisClair)
		local r = ph - 6
		draw.RoundedBox(r / 2, 3 + (pw - r - 6) * self.k, 3, r, r, CO.craie)
		return true
	end
	function b:DoClick() ecrire(not lire()) I.Son("menu") end
	return b
end

local function curseur(parent, x, y, w, h, lire, ecrire)
	local c = vgui.Create("DButton", parent)
	c:SetPos(x, y) c:SetSize(w, h) c:SetText("")
	function c:Paint(pw, ph)
		local v = lire()
		draw.RoundedBox(3, 0, ph / 2 - 3, pw, 6, CO.grisClair)
		draw.RoundedBox(3, 0, ph / 2 - 3, pw * v, 6, CO.turquoise)
		draw.RoundedBox(ph / 2 - 2, pw * v - (ph - 4) / 2, 2, ph - 4, ph - 4, CO.craie)
		if self.tient and not input.IsMouseDown(MOUSE_LEFT) then self.tient = false I.Son("menu") end
		if self.tient then
			local mx = self:ScreenToLocal(gui.MouseX(), 0)
			ecrire(math.Round(math.Clamp(mx / pw, 0, 1), 2))
		end
		return true
	end
	function c:OnMousePressed() self.tient = true end
	return c
end


local function choixMultiple(parent, x, y, w, h, options, lire, ecrire, dessin, apres)
	local n = #options
	local lb = w / n
	for i, o in ipairs(options) do
		local b = vgui.Create("DButton", parent)
		b:SetPos(math.Round(x + (i - 1) * lb), y) b:SetSize(math.Round(lb - 4), h) b:SetText("")
		function b:Paint(pw, ph)
			local sel = lire() == o[1]
			draw.RoundedBox(6, 0, 0, pw, ph, sel and CO.turquoise or (self:IsHovered() and CO.grisClair or CO.gris))
			if dessin then
				dessin(o, pw, ph, sel)
			else
				draw.SimpleText(o[2], "KvnImp.MenuPetit", pw / 2, ph / 2, sel and CO.encreProfond or CO.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return true
		end
		function b:DoClick()
			ecrire(o[1])
			I.Son("menu")
			if apres then apres(o[1]) end
		end
	end
end

local function bouton(parent, x, y, w, h, texte, plein, clic)
	local b = vgui.Create("DButton", parent)
	b:SetPos(x, y) b:SetSize(w, h) b:SetText("")
	function b:Paint(pw, ph)
		local survol = self:IsHovered()
		local fond = plein and (survol and CO.turquoiseClair or CO.turquoise) or (survol and CO.grisClair or CO.gris)
		draw.RoundedBox(8, 0, 0, pw, ph, fond)
		draw.SimpleText(texte, "KvnImp.Menu", pw / 2, ph / 2, plein and CO.encreProfond or CO.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end
	function b:DoClick() I.Son("menu") clic() end
	return b
end



local FONDS = { Color(150, 190, 225), Color(74, 98, 52), Color(16, 16, 20), Color(236, 236, 232) }
local BOUCLE = { { 0, 1 }, { 0.35, 1 }, { 0.75, 3 }, { 1.5, 4 }, { 2.6, 5 } }
local function apercu(parent, x, y, w, h)
	local p = vgui.Create("DPanel", parent)
	p:SetPos(x, y) p:SetSize(w, h)
	function p:Paint(pw, ph)
		local forme, s, coul = I.ReglageReticule(ScrH())
		local q = math.floor(pw / #FONDS)
		local t = RealTime() % 3.4
		local g, age = nil, 0
		for _, b in ipairs(BOUCLE) do if t >= b[1] then g, age = b[2], t - b[1] end end
		for i, f in ipairs(FONDS) do
			local x0 = (i - 1) * q
			draw.RoundedBoxEx(8, x0, 0, q, ph, f, i == 1, i == #FONDS, i == 1, i == #FONDS)
			local cx, cy = x0 + math.floor(q / 2), math.floor(ph / 2)
			if R.reticule then I.DessinerReticule(cx, cy, forme, s, coul, 255) end
			if R.marqueur and g then
				local G = I.GeometrieReticule(cx * 2, cy * 2, s, forme)
				I.DessinerMarque(cx, cy, g, age, G.rayon, ScrH() / 1080)
			end
		end
		return true
	end
	return p
end

function I.OuvrirMenu()
	if IsValid(panneau) then panneau:Remove() end
	local s = math.max(0.8, ScrH() / 1080)
	local function E(v) return math.Round(v * s) end
	local LW, RW, marge, ecart = E(440), E(400), E(18), E(20)
	local w = marge * 2 + LW + ecart + RW
	local ligne = E(42)
	local gauche, droite = {}, {}
	for _, r in ipairs(I.Reglages) do
		if r.colonne == 2 then droite[#droite + 1] = r else gauche[#gauche + 1] = r end
	end
	local hApercu = E(120)
	local corps = math.max(#gauche * ligne, hApercu + E(12) + #droite * ligne)
	local haut = E(92)
	local h = haut + corps + E(70)
	local p = vgui.Create("EditablePanel")
	panneau = p
	p:SetSize(w, h)
	p:Center()
	p:MakePopup()
	p:SetKeyboardInputEnabled(false)
	function p:Paint(pw, ph)
		draw.RoundedBox(E(14), 0, 0, pw, ph, Color(CO.encreProfond.r, CO.encreProfond.g, CO.encreProfond.b, 245))
		surface.SetDrawColor(CO.turquoise.r, CO.turquoise.g, CO.turquoise.b, 255)
		surface.DrawRect(E(16), 0, pw - E(32), math.max(2, E(3)))
		draw.SimpleText("COMBAT", "KvnImp.MenuTitre", marge + E(4), E(16), CO.turquoise)
		local pack = I.SonsKaven() and "Sons KAVEN installés." or "Sons de base pour l'instant : les sons KAVEN arrivent avec le pack."
		draw.SimpleText("Touches, réticule, sons. Tape !impact pour revenir ici.", "KvnImp.MenuPetit", marge + E(4), E(48), Color(244, 247, 243, 170))
		draw.SimpleText(pack, "KvnImp.MenuPetit", marge + E(4), E(66), Color(127, 232, 220, 200))
		draw.SimpleText("RÉTICULE", "KvnImp.Menu", marge + LW + ecart, haut - E(4), CO.turquoise, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		return true
	end
	local fermer = vgui.Create("DButton", p)
	fermer:SetPos(w - E(42), E(14)) fermer:SetSize(E(28), E(28)) fermer:SetText("")
	function fermer:Paint(pw, ph)
		draw.SimpleText("×", "KvnImp.MenuTitre", pw / 2, ph / 2, self:IsHovered() and CO.turquoise or CO.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end
	function fermer:DoClick() p:Remove() end

	local function rangee(r, x, y, largeur)
		local nom, genre = r[1], r[5]
		local rg = vgui.Create("DPanel", p)
		rg:SetPos(x, y) rg:SetSize(largeur, ligne - E(4))
		function rg:Paint(pw, ph)
			if self:IsHovered() or self:IsChildHovered() then draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 44, 52, 200)) end
			if r[4] then
				draw.SimpleText(r[3], "KvnImp.Menu", E(10), ph / 2 - E(8), CO.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(r[4], "KvnImp.MenuPetit", E(10), ph / 2 + E(9), Color(244, 247, 243, 130), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText(r[3], "KvnImp.Menu", E(10), ph / 2, CO.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			return true
		end
		local cv = GetConVar(nom)
		local xd = largeur - E(10)
		local function lireInt() return cv:GetInt() end
		local function ecrireInt(v) RunConsoleCommand(nom, tostring(v)) end
		if genre == "case" then
			bascule(rg, xd - E(48), E(8), E(48), E(24), function() return cv:GetBool() end,
				function(v) RunConsoleCommand(nom, v and "1" or "0") end)
		elseif genre == "curseur" then
			curseur(rg, xd - E(150), E(8), E(150), E(24), function() return math.Clamp(cv:GetFloat(), 0, 1) end,
				function(v) RunConsoleCommand(nom, tostring(v)) end)
		elseif genre == "couleur" then
			choixMultiple(rg, xd - E(250), E(6), E(250), E(26), r[6], lireInt, ecrireInt, function(o, pw, ph)
				local c = CR.couleurs[o[1]][2]
				draw.RoundedBox(4, E(5), E(5), pw - E(10), ph - E(10), c)
			end)
		elseif nom == "kvn_impact_reticule_forme" then
			choixMultiple(rg, xd - E(250), E(3), E(250), E(32), r[6], lireInt, ecrireInt, function(o, pw, ph, sel)
				local _, sc, coul = I.ReglageReticule(ScrH())
				I.DessinerReticule(math.floor(pw / 2), math.floor(ph / 2), CR.formes[o[1]][1], sc, sel and CO.encreProfond or coul, 255)
			end)
		elseif genre == "choix" then
			local lc = #r[6] <= 2 and E(150) or E(250)
			choixMultiple(rg, xd - lc, E(6), lc, E(26), r[6], lireInt, ecrireInt, nil,
				nom == "kvn_impact_son_tete" and function() timer.Simple(0.05, function() I.Son("tete") end) end or nil)
		end
	end

	local y = haut
	for _, r in ipairs(gauche) do
		rangee(r, marge, y, LW)
		y = y + ligne
	end
	local xr = marge + LW + ecart
	apercu(p, xr, haut, RW, hApercu)
	y = haut + hApercu + E(12)
	for _, r in ipairs(droite) do
		rangee(r, xr, y, RW)
		y = y + ligne
	end

	local bh = E(38)
	local by = h - bh - E(16)
	local moitie = (w - marge * 2 - E(8)) / 2
	bouton(p, marge, by, moitie, bh, "Écouter", true, ecouter)
	bouton(p, math.Round(marge + moitie + E(8)), by, moitie, bh, "Par défaut", false, function()
		for _, r in ipairs(I.Reglages) do I.Defaut(r[1]) end
	end)
end

concommand.Add("kvn_impact_menu", function() I.OuvrirMenu() end)


hook.Add("OnPlayerChat", "kvn_impact", function(ply, texte)
	if ply ~= LocalPlayer() or not isstring(texte) then return end
	local t = string.lower(string.Trim(texte))
	if t == "!impact" or t == "/impact" or t == "!reticule" or t == "!réticule" then
		I.OuvrirMenu()
	end
end)

