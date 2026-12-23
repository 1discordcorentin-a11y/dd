-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_fils.lua






KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
local OP = F.OP
local J = F.Jeu
local C = J.C

local COULEURS = { Color(240, 60, 40), Color(255, 201, 60), Color(61, 155, 255) }
local CUIVRE, CUIVRE_CLAIR = Color(199, 131, 43), Color(255, 217, 160)
local ACIER = Color(168, 176, 183)


local YG = { 170, 276, 382 }
local YD = { 170, 270, 370 }
local XG, XD = 266, 825

local PANNEAU = {}

function PANNEAU:Init()
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(true)
	self:SetMouseInputEnabled(true)
	self.duree = 7
	self:Melanger()
	J.Ouvert = self
end

function PANNEAU:Melanger()
	local o = { 1, 2, 3 }
	for i = 3, 2, -1 do
		local j = math.random(i)
		o[i], o[j] = o[j], o[i]
	end
	if o[1] == 1 and o[2] == 2 then o[1], o[3] = o[3], o[1] end
	self.ordre = o
	self.liens = {}
	self.sel = nil
	self.debut = RealTime()
	self.lentT = nil
end

function PANNEAU:Repere(w, h)
	local k = math.min(w / 1920, h / 1080)
	return k, w / 2 - 500 * k, h / 2 - 250 * k
end


function PANNEAU:Sous(mx, my)
	local k, ox, oy = self:Repere(self:GetWide(), self:GetTall())
	for i = 1, 3 do
		if math.Distance(mx, my, ox + XG * k, oy + YG[i] * k) < 40 * k then return "fil", i end
		if math.abs(mx - (ox + XD * k)) < 55 * k and math.abs(my - (oy + YD[i] * k)) < 40 * k then return "borne", i end
	end
end

function PANNEAU:OnMousePressed(code)
	if code ~= MOUSE_LEFT or self.fini or self.lentT then return end
	local quoi, i = self:Sous(self:CursorPos())
	if quoi == "fil" then
		if not self.liens[i] then
			self.sel = i
			if F.Sons then F.Sons.Jouer("clic") end
		end
	elseif quoi == "borne" and self.sel then
		for _, b in pairs(self.liens) do
			if b == i then return end
		end
		if self.ordre[i] == self.sel then
			self.liens[self.sel] = i
			self.sel = nil
			if F.Sons then F.Sons.Jouer("clic") end
			if table.Count(self.liens) == 3 then
				self.fait = true
				F.Envoyer(OP.FILS_FIN, { ok = true })
			end
		else
			self.sel = nil
			self.etincelle = { t = RealTime(), y = YD[i] }
			F.Envoyer(OP.FILS_ETINCELLE, {})
		end
	end
end

function PANNEAU:Quitter()
	if self.fini then return end
	self.fini = true
	F.Envoyer(OP.FILS_QUITTER, {})
	self:Remove()
end

function PANNEAU:OnKeyCodePressed(code)
	if code == KEY_ESCAPE then self:Quitter() end
end

function PANNEAU:Think()
	if self.fini then return end
	local maintenant = RealTime()
	if not self.fait and not self.lentT and maintenant - self.debut > self.duree then

		self.lentT = maintenant
		F.Envoyer(OP.FILS_FIN, { ok = false })
		if F.Sons then F.Sons.Jouer("echec") end
	end
	if self.lentT and maintenant - self.lentT > 0.8 then self:Melanger() end
	if self.fait and maintenant - (self.faitT or maintenant) > 3 then self:Remove() end
	if self.fait and not self.faitT then self.faitT = maintenant end
	if not LocalPlayer():Alive() or not LocalPlayer():InVehicle() then self:Remove() end
end

function PANNEAU:OnRemove()
	if J.Ouvert == self then J.Ouvert = nil end
end


local function fil(ox, oy, k, i, borne, col)
	local x0, y0 = ox + 150 * k, oy + 276 * k
	local x1, y1 = ox + XG * k, oy + YG[i] * k
	local pts = {}
	for s = 0, 12 do
		local t = s / 12
		local mx = (1 - t) ^ 3 * x0 + 3 * (1 - t) ^ 2 * t * (x0 + 50 * k) + 3 * (1 - t) * t * t * (x1 - 66 * k) + t ^ 3 * x1
		local my = (1 - t) ^ 3 * y0 + 3 * (1 - t) ^ 2 * t * y0 + 3 * (1 - t) * t * t * y1 + t ^ 3 * y1
		pts[#pts + 1] = { mx, my }
	end
	if borne then
		local x2, y2 = ox + (XD - 35) * k, oy + YD[borne] * k
		for s = 1, 16 do
			local t = s / 16
			local mx = (1 - t) ^ 3 * x1 + 3 * (1 - t) ^ 2 * t * (x1 + 194 * k) + 3 * (1 - t) * t * t * (x2 - 190 * k) + t ^ 3 * x2
			local my = (1 - t) ^ 3 * y1 + 3 * (1 - t) ^ 2 * t * y1 + 3 * (1 - t) * t * t * y2 + t ^ 3 * y2
			pts[#pts + 1] = { mx, my }
		end
	end
	for e, c in ipairs({ { 24, C.contour }, { 15, col } }) do
		for s = 1, #pts - 1 do
			J.Trait(pts[s][1], pts[s][2], pts[s + 1][1], pts[s + 1][2], c[1] * k, c[2])
			J.Disque(pts[s + 1][1], pts[s + 1][2], c[1] * k / 2, c[2])
		end
	end
end

function PANNEAU:Paint(w, h)
	local k, ox, oy = self:Repere(w, h)
	local maintenant = RealTime()
	J.Voile(w, h)
	local e = self.etincelle
	local choc = e and maintenant - e.t or 10
	local sx = choc < 0.3 and math.sin(choc * 60) * 10 * k * (1 - choc / 0.3) or 0
	ox = ox + sx

	J.Texte(self.fait and "Ça tourne" or (self.lentT and "Trop lent" or "Fais le contact"), "T", 44, w / 2, oy - 124 * k,
		self.lentT and C.rougeClair or C.craie, k)
	local reste = self.fait and 0 or math.max(0, self.duree - (maintenant - self.debut))
	local bx, by, bw, bh = w / 2 - 400 * k, oy - 56 * k, 800 * k, 14 * k
	local cb = reste < 2.5 and C.rouge or C.orange
	draw.RoundedBox(bh / 2, bx, by, bw, bh, C.piste)
	draw.RoundedBox(bh / 2, bx, by, math.max(bh, bw * reste / self.duree), bh, cb)
	J.Texte((string.gsub(string.format("%.1f s", reste), "%.", ",")), "T", 26, bx + bw + 16 * k, by + bh / 2, cb, k, TEXT_ALIGN_LEFT)

	draw.RoundedBox(40 * k, ox, oy + 12 * k, 1000 * k, 532 * k, C.contour)
	draw.RoundedBox(40 * k, ox - 4 * k, oy - 4 * k, 1008 * k, 540 * k, C.contour)
	draw.RoundedBox(40 * k, ox, oy, 1000 * k, 532 * k, C.panneauBas)
	draw.RoundedBox(36 * k, ox + 4 * k, oy + 2 * k, 992 * k, 120 * k, C.panneauHaut)
	draw.RoundedBox(36 * k, ox + 4 * k, oy + 40 * k, 992 * k, 120 * k, C.panneauBas)
	draw.RoundedBox(26 * k, ox + 24 * k, oy + 24 * k, 952 * k, 484 * k, C.panneauCreux)
	for _, v in ipairs({ { 64, 64 }, { 936, 64 }, { 64, 488 }, { 936, 488 } }) do
		J.Disque(ox + v[1] * k, oy + v[2] * k, 11 * k, C.contour)
		J.Disque(ox + v[1] * k, oy + v[2] * k, 8 * k, C.vis)
		J.Trait(ox + (v[1] - 6) * k, oy + v[2] * k, ox + (v[1] + 6) * k, oy + v[2] * k, 3 * k, C.contour)
	end

	draw.RoundedBox(33 * k, ox + 2 * k, oy + 243 * k, 152 * k, 66 * k, C.contour)
	draw.RoundedBox(27 * k, ox + 8 * k, oy + 249 * k, 140 * k, 54 * k, C.gaine)

	for i = 1, 3 do fil(ox, oy, k, i, self.liens[i], COULEURS[i]) end

	draw.RoundedBox(22 * k, ox + 740 * k, oy + 112 * k, 170 * k, 332 * k, C.contour)
	draw.RoundedBox(18 * k, ox + 746 * k, oy + 104 * k, 158 * k, 332 * k, C.borne)
	for b = 1, 3 do
		local x, y = ox + XD * k, oy + YD[b] * k
		draw.RoundedBox(14 * k, x - 49 * k, y - 35 * k, 98 * k, 74 * k, C.contour)
		draw.RoundedBox(12 * k, x - 45 * k, y - 31 * k, 90 * k, 62 * k, C.borne)
		draw.RoundedBox(12 * k, x - 45 * k, y - 31 * k, 90 * k, 30 * k, C.borneHaut)
		J.Disque(x - 14 * k, y, 15 * k, COULEURS[self.ordre[b]])
		J.Disque(x - 14 * k, y, 9 * k, C.creux)
		draw.RoundedBox(3 * k, x + 6 * k, y - 6 * k, 22 * k, 12 * k, C.contour)
		draw.RoundedBox(3 * k, x + 8 * k, y - 4 * k, 18 * k, 8 * k, ACIER)
	end

	for i = 1, 3 do
		local x, y = ox + XG * k, oy + YG[i] * k
		if self.sel == i then J.Disque(x, y, 46 * k, Color(255, 106, 26, 110)) end
		J.Disque(x, y + 4 * k, 36 * k, C.contour)
		J.Disque(x, y, 36 * k, C.contour)
		J.Disque(x, y, 32 * k, COULEURS[i])
		J.Disque(x, y, 13 * k, C.contour)
		J.Disque(x, y, 10 * k, CUIVRE)
		J.Disque(x - 2 * k, y - 3 * k, 5 * k, CUIVRE_CLAIR)
	end

	if choc < 0.26 and e then
		local a = 1 - choc / 0.26
		local x, y = ox + (XD - 35) * k, oy + e.y * k
		local r = (34 + choc * 120) * k
		J.Disque(x, y, r, Color(255, 209, 102, 255 * a))
		J.Disque(x, y, r * 0.45, Color(255, 243, 196, 255 * a))
	end
	J.Touche("CLIC", "un fil, puis la borne de sa couleur", w / 2, oy + 620 * k, k)
end

vgui.Register("KvnFerrailleurFils", PANNEAU, "EditablePanel")

F.Recevoir[OP.FILS] = function(t)
	if IsValid(J.Fils) then J.Fils:Remove() end
	local p = vgui.Create("KvnFerrailleurFils")
	p.duree = math.Clamp(tonumber(t.duree) or 7, 3, 20)
	J.Fils = p
end

F.Recevoir[OP.FILS_FIN] = function(t)
	local p = J.Fils
	if t.ok then
		if F.Sons then F.Sons.Jouer("ouvert") end
		if IsValid(p) then
			p.fait = true
			p.fini = true
			timer.Simple(0.6, function() if IsValid(p) then p:Remove() end end)
		end
	elseif IsValid(p) and not p.lentT then
		p.fini = true
		p:Remove()
	end
end

