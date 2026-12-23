-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/91f-createurs-cadre.lua


















KAVEN = KAVEN or {}
KAVEN.Createurs = KAVEN.Createurs or {}
local CR = KAVEN.Createurs
CR.Cadre = CR.Cadre or {}
local K = CR.Cadre
K.L, K.H = 1216, 688
K.Ombre, K.Rayon = 9, 30


local function zoom()
	local z = math.Clamp(ScrH() / 1080, 0.75, 2)
	if math.abs(z - 1) <= 0.12 then z = 1 end
	return z
end

local function createurs(BJ)
	return BJ and BJ.Lieu and BJ.Lieu() == "createurs"
end





local forme = {}
function K.Forme(w, h, tw, th)
	local cle = w .. "x" .. h .. ":" .. tw .. "x" .. th
	if forme.cle == cle then return forme.pts end
	local hz = tonumber(string.format("%.3f", zoom()))
	local s = hz * math.Round(math.min(1, w / hz / K.L, h / hz / K.H) * 1000) / 1000
	local cw, ch = K.L * s, K.H * s
	local x0, y0 = math.Round((w - cw) / 2), math.Round((h - ch) / 2)
	local x1, y1 = math.Round(x0 + cw), math.Round(y0 + ch + K.Ombre * s)
	local r = K.Rayon * s
	local pts, n = {}, 16
	local function arc(cx, cy, a0)
		for i = 0, n do
			local a = math.rad(a0 + 90 * i / n)
			local x, y = cx + math.cos(a) * r, cy + math.sin(a) * r
			pts[#pts + 1] = { x = x, y = y, u = x / tw, v = y / th }
		end
	end
	arc(x0 + r, y0 + r, 180)
	arc(x1 - r, y0 + r, 270)
	arc(x1 - r, y1 - r, 0)
	arc(x0 + r, y1 - r, 90)
	forme.cle, forme.pts = cle, pts
	return pts
end





local function peindre(self, w, h)
	self.kvnOpacite = nil
	if self:IsLoading() then return true end
	if not createurs(KAVEN.BoutiqueJeu) then return end
	self.kvnOpacite = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(0)
end

local function peindreDessus(self, w, h)
	local a = self.kvnOpacite
	if not a then return end
	self.kvnOpacite = nil
	surface.SetAlphaMultiplier(a)
	local mat = self:GetHTMLMaterial()
	if not mat or mat:Width() < w or mat:Height() < h then return end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(K.Forme(w, h, mat:Width(), mat:Height()))
end

function K.Ajuster()
	local BJ = KAVEN.BoutiqueJeu
	local p = BJ and BJ.Panneau and BJ.Panneau()
	if not IsValid(p) then return end
	if p.Paint ~= peindre then p.Paint = peindre end
	if p.PaintOver ~= peindreDessus then p.PaintOver = peindreDessus end

	if p:GetWide() ~= ScrW() or p:GetTall() ~= ScrH() then
		p:SetPos(0, 0)
		p:SetSize(ScrW(), ScrH())
	end
end

local BJ = KAVEN.BoutiqueJeu
if BJ and isfunction(BJ.Ouvrir) and not K.Ouvrir0 then
	K.Ouvrir0 = BJ.Ouvrir
	BJ.Ouvrir = function(...)
		local p = BJ.Panneau and BJ.Panneau()
		if IsValid(p) and (p:GetWide() ~= ScrW() or p:GetTall() ~= ScrH()) then
			p:SetPos(0, 0)
			p:SetSize(ScrW(), ScrH())
		end
		local a, b = K.Ouvrir0(...)
		K.Ajuster()
		return a, b
	end
end

timer.Create("kvn_createurs_cadre", 0.2, 0, function() K.Ajuster() end)







local D = CR.Dessin
if D and vgui and not K.Medaillon then
	local m = vgui.Create("DPanel")
	m:SetPaintedManually(true)
	m:SetMouseInputEnabled(false)
	m:SetKeyboardInputEnabled(false)
	m.SetSteamID = function() end
	function m:Paint(w, h)
		local mat = D.Mat and D.Mat("embleme")
		if mat then
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(0, 0, w, h)
		end
	end
	K.Medaillon = m
	if IsValid(D.Avatar) and D.Avatar ~= m then D.Avatar:Remove() end
	D.Avatar, D.AvatarDe = m, nil
end
function K.Etoile()
	local G = KvnNotif and KvnNotif.Config and KvnNotif.Config.Genres
	if not G then return end
	G.createur = G.createur or { couleur = Color(127, 232, 220), icone = "star", son = (D and D.Son and D.Son("tictac")) or "garrysmod/ui_click.wav", hauteur = 100, duree = 6 }
	G.createur.icone = "star"
end
K.Etoile()
timer.Simple(5, function() K.Etoile() end)

