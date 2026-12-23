-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/entities/kvn_broyeur/cl_init.lua




include("shared.lua")

local F = KvnFerrailleur
local E = { ATTENTE = 0, RECONNUE = 1, BROIE = 2, PAS_LISTE = 3, PAS_TIENNE = 4, REFROIDIT = 5, BLOQUE = 6 }

local function hex(s) return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16)) end
local ECRAN, BANDE, CONTOUR = hex("0B0E10"), hex("14181C"), hex("050607")
local CRAIE, CRAIE70 = hex("F2F4F5"), Color(242, 244, 245, 178)
local ORANGE, ORANGE_FONCE, AMBRE, AMBRE_FONCE = hex("FF8A3D"), hex("E5520C"), hex("FFB020"), hex("E58A00")
local ROUGE, ROUGE_CLAIR, LAGON, VERT = hex("F03C28"), hex("FF7A66"), hex("7FE8DC"), hex("9BE15D")
local GRIS_CLE = hex("8C969E")

local PORTEE = 300 * 300




local polices = {}
local function police(fam, px)
	local cle = fam .. px
	if polices[cle] then return polices[cle] end
	local nom = "KvnFer.Ecran." .. cle
	local def = fam == "T" and { "Kaven Titre", 1.145 } or fam == "G" and { "Kaven Texte Gras", 1.251 } or { "Kaven Texte Fort", 1.251 }
	surface.CreateFont(nom, { font = def[1], size = math.Round(px * def[2]), weight = 400, antialias = true, extended = true })
	polices[cle] = nom
	return nom
end

local function texte(t, fam, px, x, y, col, ax, ay)
	draw.SimpleText(t, police(fam, px), x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER)
end

local function largeur(t, fam, px)
	surface.SetFont(police(fam, px))
	return (surface.GetTextSize(t))
end



local X0, W, H = 9, 505, 305
local HAUT_TETE, HAUT_BANDE = 56, 10


local function bandeDanger(y)
	draw.RoundedBox(0, X0, y, W, HAUT_BANDE, AMBRE)
	draw.NoTexture()
	surface.SetDrawColor(CONTOUR)
	local x = X0 + HAUT_BANDE
	while x + 14 <= X0 + W do
		surface.DrawPoly({ { x = x, y = y }, { x = x + 14, y = y }, { x = x + 14 - HAUT_BANDE, y = y + HAUT_BANDE },
			{ x = x - HAUT_BANDE, y = y + HAUT_BANDE } })
		x = x + 28
	end
end

local function tete(couleur)
	draw.RoundedBoxEx(10, X0, 0, W, HAUT_TETE, BANDE, true, true, false, false)
	texte("LA CASSE DU PORT", "T", 28, X0 + W / 2, HAUT_TETE / 2 + 1, couleur or CRAIE, TEXT_ALIGN_CENTER)
	bandeDanger(HAUT_TETE)
end


local function badge(x, cy, lettre)
	if not lettre or lettre == "" then return 0 end
	local def
	for _, t in ipairs(F.Config.Tranches) do
		if t.lettre == lettre then def = t end
	end
	local couleur = hex(def and def.couleur or "8FA9B0")
	local h = 32
	local w = math.max(40, largeur(lettre, "T", 21) + 18)
	local s, b = h * 0.106, 3
	local x0, y0 = x + s + b, cy - h / 2
	local function para(dy, ins, col)
		draw.NoTexture()
		surface.SetDrawColor(col)
		surface.DrawPoly({ { x = x0 + s + ins, y = y0 + dy + ins }, { x = x0 + w + s - ins, y = y0 + dy + ins },
			{ x = x0 + w - s - ins, y = y0 + dy + h - ins }, { x = x0 - s + ins, y = y0 + dy + h - ins } })
	end
	para(3, -b, CONTOUR)
	para(0, -b, CONTOUR)
	para(0, 0, couleur)
	texte(lettre, "T", 21, x0 + w / 2, cy + 1, CONTOUR, TEXT_ALIGN_CENTER)
	return w + 2 * s + 2 * b
end


local function centre(signe, couleur, titre, sous)
	local cx = X0 + W / 2
	draw.RoundedBox(18, cx - 38, 104 + 5, 76, 76, CONTOUR)
	draw.RoundedBox(18, cx - 38, 104, 76, 76, CONTOUR)
	draw.RoundedBox(15, cx - 35, 107, 70, 70, couleur)
	surface.SetDrawColor(CONTOUR)
	if signe == "x" then
		for i = -2, 2 do
			surface.DrawLine(cx - 15 + i, 127, cx + 15 + i, 157)
			surface.DrawLine(cx + 15 + i, 127, cx - 15 + i, 157)
		end
	elseif signe == "ok" then
		for i = -2, 2 do
			surface.DrawLine(cx - 16, 142 + i, cx - 5, 153 + i)
			surface.DrawLine(cx - 5, 153 + i, cx + 17, 130 + i)
		end
	elseif signe == "!" then
		draw.RoundedBox(2, cx - 4, 122, 8, 26, CONTOUR)
		draw.RoundedBox(4, cx - 4, 154, 8, 8, CONTOUR)
	end
	texte(titre, "T", 32, cx, 222, CRAIE, TEXT_ALIGN_CENTER)
	if sous and sous ~= "" then texte(sous, "F", 20, cx, 260, CRAIE70, TEXT_ALIGN_CENTER) end
end

local function couper(t, n)
	if utf8.len(t) and utf8.len(t) > n then
		return string.sub(t, 1, (utf8.offset(t, n) or #t) - 1) .. "…"
	end
	return t
end


local function pointilles(x, y, w, h)
	surface.SetDrawColor(ORANGE)
	for a = x + 12, x + w - 20, 18 do
		surface.DrawRect(a, y, 10, 3)
		surface.DrawRect(a, y + h - 3, 10, 3)
	end
	for a = y + 12, y + h - 20, 18 do
		surface.DrawRect(x, a, 3, 10)
		surface.DrawRect(x + w - 3, a, 3, 10)
	end
end

local DESSIN = {}

DESSIN[E.ATTENTE] = function(ent)
	tete()
	local cx = X0 + W / 2
	pointilles(cx - 90, 96, 180, 88)

	surface.SetDrawColor(ORANGE)
	for i = -1, 1 do
		surface.DrawLine(cx - 52, 152 + i, cx + 52, 152 + i)
		surface.DrawLine(cx - 52, 152 + i, cx - 46, 136 + i)
		surface.DrawLine(cx + 52, 152 + i, cx + 48, 138 + i)
		surface.DrawLine(cx - 46, 136 + i, cx - 18, 132 + i)
		surface.DrawLine(cx - 18, 132 + i, cx - 6, 118 + i)
		surface.DrawLine(cx - 6, 118 + i, cx + 22, 118 + i)
		surface.DrawLine(cx + 22, 118 + i, cx + 34, 132 + i)
		surface.DrawLine(cx + 34, 132 + i, cx + 48, 138 + i)
	end
	draw.RoundedBox(9, cx - 38, 146, 18, 18, ORANGE)
	draw.RoundedBox(9, cx + 22, 146, 18, 18, ORANGE)
	draw.RoundedBox(5, cx - 34, 150, 10, 10, ECRAN)
	draw.RoundedBox(5, cx + 26, 150, 10, 10, ECRAN)
	texte("Pose la voiture ici", "T", 32, cx, 232, CRAIE, TEXT_ALIGN_CENTER)
end

DESSIN[E.RECONNUE] = function(ent)
	tete()
	local x = X0 + 24
	local wb = badge(x, 104, ent:GetClasse())
	texte(couper(ent:GetVoiture(), wb > 0 and 15 or 18), "T", 26, x + wb + (wb > 0 and 10 or 0), 104, CRAIE)
	texte(F.Argent(ent:GetPrime()), "T", 54, x, 196, CRAIE)

	draw.RoundedBox(14, 286, 226, 206, 66, CONTOUR)
	draw.RoundedBox(12, 288, 220, 202, 64, CONTOUR)
	draw.RoundedBox(11, 291, 223, 196, 58, ORANGE_FONCE)
	draw.RoundedBox(11, 291, 223, 196, 30, ORANGE)
	texte("BROYER", "T", 26, 372, 252, CONTOUR, TEXT_ALIGN_CENTER)
	draw.RoundedBox(7, 437, 241 + 3, 30, 30, GRIS_CLE)
	draw.RoundedBox(7, 437, 239, 30, 30, CRAIE)
	texte("E", "T", 18, 452, 254, CONTOUR, TEXT_ALIGN_CENTER)
end

DESSIN[E.BROIE] = function(ent)
	tete(AMBRE)
	local x = X0 + 28
	texte(string.upper(couper(ent:GetVoiture(), 26)), "T", 18, x, 92, AMBRE)
	local reste = math.max(0, ent:GetFin() - CurTime())
	texte(F.Duree(reste), "T", 74, x, 150, CRAIE)

	local frac = math.Clamp(1 - reste / F.Config.Broyeur.duree, 0, 1)
	local bx, by, bw, bh = x, 196, W - 56, 22
	draw.RoundedBox(bh / 2, bx, by, bw, bh, CONTOUR)
	if frac > 0 then
		local lw = math.max(bh, bw * frac)
		draw.RoundedBox(bh / 2, bx, by, lw, bh, AMBRE)
		draw.NoTexture()
		surface.SetDrawColor(AMBRE_FONCE)
		local sx = bx + 14
		while sx + 12 <= bx + lw - 8 do
			surface.DrawPoly({ { x = sx, y = by + 3 }, { x = sx + 12, y = by + 3 }, { x = sx + 4, y = by + bh - 3 }, { x = sx - 8, y = by + bh - 3 } })
			sx = sx + 24
		end
	end
	texte("Reste à côté, sinon pas de paie.", "F", 20, x, 252, ROUGE_CLAIR)
end

DESSIN[E.PAS_LISTE] = function(ent)
	tete(ROUGE_CLAIR)
	centre("x", ROUGE, "Pas sur la liste", "")
end

DESSIN[E.PAS_TIENNE] = function(ent)
	tete(ROUGE_CLAIR)
	centre("x", ROUGE, "Pas ton contrat", "")
end

DESSIN[E.BLOQUE] = function(ent)
	tete(AMBRE)
	centre("!", AMBRE, "Ça bloque", "Libère l'entrée.")
end

DESSIN[E.REFROIDIT] = function(ent)
	tete(LAGON)
	local paie = ent:GetPrime()
	centre("ok", VERT, paie > 0 and ("Livrée · " .. F.Argent(paie)) or "Le broyeur souffle", "")
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	local moi = LocalPlayer()
	if not IsValid(moi) or moi:GetPos():DistToSqr(self:GetPos()) > PORTEE * 2.2 then return end
	local pos = self:GetPos() + self:GetForward() * 86 + self:GetRight() * -79 + self:GetUp() * 10
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 180)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(pos, ang, 0.1)
		draw.RoundedBox(12, X0, 0, W, H, ECRAN)
		local f = DESSIN[self:GetEtat()] or DESSIN[E.ATTENTE]
		local ok, err = pcall(f, self)
		if not ok and (self.erreurT or 0) < RealTime() then
			self.erreurT = RealTime() + 10
			ErrorNoHalt("[Kaven Ferrailleur] écran du broyeur : " .. tostring(err) .. "\n")
		end
	cam.End3D2D()
end



function ENT:Think()
	if self:GetEtat() ~= E.BROIE then return end
	if (self.fumeeT or 0) > CurTime() then return end
	self.fumeeT = CurTime() + 0.05
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 2000 * 2000 then return end


	if not (self.emetteur and self.emetteur:IsValid()) then self.emetteur = ParticleEmitter(self:GetPos()) end
	for i = 2, 7 do
		local a = self:GetAttachment(i)
		if a then
			local p = self.emetteur:Add("particle/smokesprites_000" .. math.random(1, 9), a.Pos)
			if p then
				p:SetVelocity(Vector(0, 0, 130))
				p:SetDieTime(1)
				p:SetStartAlpha(150)
				p:SetEndAlpha(5)
				p:SetStartSize(math.random(3, 4))
				p:SetEndSize(math.random(7, 15))
				p:SetRoll(math.Rand(180, 480))
				p:SetRollDelta(math.Rand(-3, 3))
				p:SetColor(110, 110, 110)
				p:SetGravity(Vector(0, 0, 10))
				p:SetAirResistance(200)
			end
		end
	end
end

function ENT:OnRemove()
	if self.emetteur and self.emetteur:IsValid() then self.emetteur:Finish() end
end

