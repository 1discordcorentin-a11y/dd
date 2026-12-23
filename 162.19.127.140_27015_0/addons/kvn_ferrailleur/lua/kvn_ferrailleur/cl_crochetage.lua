-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_crochetage.lua









KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
local OP = F.OP
F.Jeu = F.Jeu or {}
local J = F.Jeu

local function hex(s, a) return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255) end
local C = {
	contour = hex("050607"), craie = hex("F2F4F5"), ["or"] = hex("FFD166"), orange = hex("FF6A1A"), orangeClair = hex("FF8A3D"),
	rouge = hex("F03C28"), rougeClair = hex("FF7A66"), lagon = hex("7FE8DC"),
	acierBord = hex("0D1013"), acierMilieu = hex("171B1F"), acierHaut = hex("2C3239"), creux = hex("08090B"), creuxHaut = hex("13171B"),
	metalBord = hex("3A4148"), metalMilieu = hex("7A838B"), metalHaut = hex("C3CAD0"), eteint = hex("1A1F24"),
	trait = Color(242, 244, 245, 41), traitFort = Color(242, 244, 245, 107), filet = Color(242, 244, 245, 40),
	piste = hex("050607"), touche = hex("8C969E"), fond = Color(12, 15, 18, 225),

	panneauHaut = hex("23292F"), panneauBas = hex("171B1F"), panneauCreux = hex("0B0D10"), gaine = hex("2A3037"),
	borne = hex("2A3037"), borneHaut = hex("343B42"), vis = hex("3A4148"),
}
J.C = C



local grad = { Material("vgui/gradient-l"), Material("vgui/gradient-r"), Material("vgui/gradient-u"), Material("vgui/gradient-d") }
function J.Voile(w, h, couleurBords, alphaBords)
	surface.SetDrawColor(5, 8, 10, 95)
	surface.DrawRect(0, 0, w, h)
	local c = couleurBords or C.contour
	local a = alphaBords or 150
	local bx, by = w * 0.24, h * 0.28
	surface.SetDrawColor(c.r, c.g, c.b, a)
	surface.SetMaterial(grad[1]) surface.DrawTexturedRect(0, 0, bx, h)
	surface.SetMaterial(grad[2]) surface.DrawTexturedRect(w - bx, 0, bx, h)
	surface.SetMaterial(grad[3]) surface.DrawTexturedRect(0, 0, w, by)
	surface.SetMaterial(grad[4]) surface.DrawTexturedRect(0, h - by, w, by)
	draw.NoTexture()
end

local function lerpC(t, a, b) return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), 255) end


function J.DisqueDegrade(x, y, r, cBord, cMilieu, cHaut, dx, dy)
	local n = 12
	for i = 0, n - 1 do
		local t = i / (n - 1)
		local c = t < 0.6 and lerpC(t / 0.6, cBord, cMilieu) or lerpC((t - 0.6) / 0.4, cMilieu, cHaut)
		J.Disque(x + (dx or 0) * t, y + (dy or 0) * t, r * (1 - t * 0.82), c)
	end
end


function J.Badge(x, cy, h, lettre, couleur, k)
	lettre = lettre or "?"
	local corps = math.floor(h * 0.62 + 0.5)
	surface.SetFont(J.Police("T", corps, k))
	local tw = surface.GetTextSize(lettre)
	local w = math.max(h * 1.22 * k, tw + h * 0.55 * k)
	local hh, s, b = h * k, h * k * 0.106, 3 * k
	local x0, y0 = x + s + b, cy - hh / 2
	local function para(dy, ins, col)
		draw.NoTexture()
		surface.SetDrawColor(col.r, col.g, col.b, 255)
		surface.DrawPoly({ { x = x0 + s + ins, y = y0 + dy + ins }, { x = x0 + w + s - ins, y = y0 + dy + ins },
			{ x = x0 + w - s - ins, y = y0 + dy + hh - ins }, { x = x0 - s + ins, y = y0 + dy + hh - ins } })
	end
	para(4 * k, -b, C.contour)
	para(0, -b, C.contour)
	para(0, 0, couleur)
	J.Texte(lettre, "T", corps, x0 + w / 2, cy + 1 * k, C.contour, k)
	return w + 2 * s + 2 * b
end






local polices = {}
function J.Police(fam, px, k)
	local cle = fam .. px .. "." .. math.Round(k * 100)
	if polices[cle] then return polices[cle] end
	local def = fam == "T" and { "Kaven Titre", 1.145 } or fam == "G" and { "Kaven Texte Gras", 1.251 } or { "Kaven Texte Fort", 1.251 }
	local nom = "KvnFer.Jeu." .. cle
	surface.CreateFont(nom, { font = def[1], size = math.max(8, math.Round(px * def[2] * k)), weight = 400, antialias = true, extended = true })
	polices[cle] = nom
	return nom
end

function J.Texte(t, fam, px, x, y, col, k, ax)
	draw.SimpleText(t, J.Police(fam, px, k), x, y, col, ax or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local unite = {}
for i = 0, 63 do
	local a = i / 64 * math.pi * 2
	unite[i + 1] = { math.cos(a), math.sin(a) }
end
local tampon = {}
for i = 1, 64 do tampon[i] = { x = 0, y = 0 } end

function J.Disque(x, y, r, col)
	for i = 1, 64 do
		tampon[i].x, tampon[i].y = x + unite[i][1] * r, y + unite[i][2] * r
	end
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	surface.DrawPoly(tampon)
end

local quad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function poserQuad(ax, ay, bx, by, cx, cy, dx, dy)
	quad[1].x, quad[1].y = ax, ay
	quad[2].x, quad[2].y = bx, by
	quad[3].x, quad[3].y = cx, cy
	quad[4].x, quad[4].y = dx, dy
	surface.DrawPoly(quad)
end


function J.Trait(x1, y1, x2, y2, ep, col)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l < 0.01 then return end
	local nx, ny = -dy / l * ep / 2, dx / l * ep / 2
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	poserQuad(x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny)

	poserQuad(x1 - nx, y1 - ny, x2 - nx, y2 - ny, x2 + nx, y2 + ny, x1 + nx, y1 + ny)
end


function J.Arc(cx, cy, r, a1, a2, ep, col)
	local n = math.max(4, math.ceil(math.abs(a2 - a1) / 4))
	local function p(a, rr)
		local rad = math.rad(a)
		return cx + math.sin(rad) * rr, cy - math.cos(rad) * rr
	end
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	for i = 0, n - 1 do
		local aa, ab = a1 + (a2 - a1) * i / n, a1 + (a2 - a1) * (i + 1) / n
		local x1, y1 = p(aa, r - ep / 2)
		local x2, y2 = p(aa, r + ep / 2)
		local x3, y3 = p(ab, r + ep / 2)
		local x4, y4 = p(ab, r - ep / 2)
		poserQuad(x1, y1, x2, y2, x3, y3, x4, y4)
		poserQuad(x4, y4, x3, y3, x2, y2, x1, y1)
	end
	local x, y = p(a1, r)
	J.Disque(x, y, ep / 2, col)
	x, y = p(a2, r)
	J.Disque(x, y, ep / 2, col)
end


function J.Touche(touche, texte, x, y, k)
	surface.SetFont(J.Police("T", 17, k))
	local wt = surface.GetTextSize(touche) + 26 * k
	surface.SetFont(J.Police("F", 22, k))
	local wx = surface.GetTextSize(texte)
	local w, h = 8 * k + wt + 14 * k + wx + 24 * k, 56 * k
	local px, py = x - w / 2, y - h / 2
	draw.RoundedBox(h / 2, px, py, w, h, C.fond)
	draw.RoundedBox(10 * k, px + 8 * k, py + 8 * k + 4 * k, wt, 38 * k, C.touche)
	draw.RoundedBox(10 * k, px + 8 * k, py + 8 * k, wt, 38 * k, C.craie)
	J.Texte(touche, "T", 17, px + 8 * k + wt / 2, py + 27 * k, C.contour, k)
	J.Texte(texte, "F", 22, px + 8 * k + wt + 14 * k, y, C.craie, k, TEXT_ALIGN_LEFT)
end






function J.Cadran(cx, cy, k, angle, zone, alarme)
	J.Disque(cx, cy + 14 * k, 250 * k, C.contour)
	J.Disque(cx, cy, 250 * k, C.contour)
	J.DisqueDegrade(cx, cy, 238 * k, C.acierBord, C.acierMilieu, C.acierHaut, 0, -40 * k)
	for i = 0, 59 do
		local grand = i % 5 == 0
		local a = math.rad(i * 6)
		local r1, r2 = (grand and 188 or 198) * k, 210 * k
		J.Trait(cx + math.sin(a) * r1, cy - math.cos(a) * r1, cx + math.sin(a) * r2, cy - math.cos(a) * r2,
			(grand and 3 or 2) * k, grand and C.traitFort or C.trait)
	end
	if zone then
		local a1, a2 = zone.c - zone.l / 2, zone.c + zone.l / 2
		local coul = alarme and C["or"] or C.orange
		J.Arc(cx, cy, 201 * k, a1, a2, 42 * k, Color(coul.r, coul.g, coul.b, 46))
		J.Arc(cx, cy, 201 * k, a1, a2, 32 * k, C.contour)
		J.Arc(cx, cy, 201 * k, a1, a2, 22 * k, coul)
	end
	J.Disque(cx, cy, 124 * k, C.creux)
	J.Disque(cx, cy - 5 * k, 112 * k, C.creuxHaut)
	J.Disque(cx, cy, 98 * k, C.creux)

	local a = math.rad(angle)
	local px, py = math.sin(a), -math.cos(a)
	J.Trait(cx + px * 50 * k, cy + py * 50 * k, cx + px * 196 * k, cy + py * 196 * k, 16 * k, C.contour)
	J.Trait(cx + px * 52 * k, cy + py * 52 * k, cx + px * 192 * k, cy + py * 192 * k, 9 * k, C.craie)
	J.Disque(cx + px * 190 * k, cy + py * 190 * k, 6 * k, C.orange)

	J.Disque(cx, cy, 64 * k, C.contour)
	J.DisqueDegrade(cx, cy, 58 * k, C.metalBord, C.metalMilieu, C.metalHaut, -10 * k, -16 * k)
	draw.NoTexture()
	surface.SetDrawColor(C.contour)
	surface.DrawPoly({ { x = cx - 4 * k, y = cy - 38 * k }, { x = cx + 4 * k, y = cy - 38 * k }, { x = cx + 6 * k, y = cy - 12 * k },
		{ x = cx - 6 * k, y = cy - 12 * k } })
	surface.DrawPoly({ { x = cx - 6 * k, y = cy - 12 * k }, { x = cx + 6 * k, y = cy - 12 * k }, { x = cx + 16 * k, y = cy },
		{ x = cx + 6 * k, y = cy + 12 * k }, { x = cx - 6 * k, y = cy + 12 * k }, { x = cx - 14 * k, y = cy + 2 * k } })
	surface.DrawPoly({ { x = cx - 6 * k, y = cy + 12 * k }, { x = cx + 6 * k, y = cy + 12 * k }, { x = cx + 6 * k, y = cy + 36 * k },
		{ x = cx - 6 * k, y = cy + 36 * k } })
end


function J.LargeurRangee(n, bruitMax, k)
	return n * 22 * k + (n - 1) * 10 * k + 30 * k + 2 * k + 30 * k + bruitMax * 18 * k + (bruitMax - 1) * 9 * k
end



function J.Rangee(x0, ly, k, n, pin, bruit, bruitMax)
	bruitMax = bruitMax or 3
	local gw, gh, ge = 22 * k, 44 * k, 10 * k
	local x = x0 - J.LargeurRangee(n, bruitMax, k) / 2
	for i = 1, n do
		local faite, active = i < pin, i == pin
		local dy = faite and 14 * k or 0
		if faite then draw.RoundedBox(6 * k, x, ly - gh / 2 + dy + 3 * k, gw, gh, C.contour) end
		draw.RoundedBox(6 * k, x, ly - gh / 2 + dy, gw, gh, faite and C.contour or (active and C.craie or C.filet))
		draw.RoundedBox(4 * k, x + 3 * k, ly - gh / 2 + dy + 3 * k, gw - 6 * k, gh - 6 * k,
			faite and C.orangeClair or (active and C.metalMilieu or C.eteint))
		x = x + gw + ge
	end
	x = x + 30 * k - ge
	draw.RoundedBox(0, x, ly - 18 * k, 2 * k, 36 * k, C.filet)
	x = x + 2 * k + 30 * k
	for i = 1, bruitMax do
		local allume = i <= bruit
		if allume then J.Disque(x + 9 * k, ly, 15 * k, Color(240, 60, 40, 70)) end
		J.Disque(x + 9 * k, ly, 9 * k, C.contour)
		J.Disque(x + 9 * k, ly, 6 * k, allume and C.rouge or C.eteint)
		x = x + 18 * k + 9 * k
	end
end


function J.Grince(x, y, k, mot)
	surface.SetFont(J.Police("T", 21, k))
	local mw = surface.GetTextSize(mot) + 40 * k
	draw.RoundedBox(10 * k, x - mw / 2, y - 21 * k, mw, 42 * k, Color(240, 60, 40, 46))
	J.Texte(mot, "T", 21, x, y, C.rougeClair, k)
end


J.Ouvert = nil
hook.Add("OnPauseMenuShow", "KvnFerrailleur_Jeux", function()
	local p = J.Ouvert
	if IsValid(p) and p.Quitter then
		p:Quitter()
		return false
	end
end)



local PANNEAU = {}

function PANNEAU:Init()
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(true)
	self:SetMouseInputEnabled(true)
	self.angle, self.dir, self.pin, self.bruit = 0, 1, 1, 0
	self.dernierT, self.chocT, self.rateT, self.ouvertT = RealTime(), -10, -10, nil
	self.debut = RealTime()
	J.Ouvert = self
end

function PANNEAU:Configurer(t)
	self.n = math.Clamp(tonumber(t.n) or 4, 1, 8)
	self.vitesses = istable(t.vitesses) and t.vitesses or {}
	self.largeurs = istable(t.largeurs) and t.largeurs or {}
	self.voiture = t.voiture or ""
	self.lettre = isstring(t.lettre) and t.lettre or nil
	self.teinte = isstring(t.teinte) and #t.teinte == 6 and hex(t.teinte) or hex("8FA9B0")
	self.ratesAlarme = tonumber(t.rates) or 3
	self.alarme = t.alarme == true
	self:Appliquer(t.etat)
end



function PANNEAU:Appliquer(e)
	if not istable(e) then return end
	self.a0, self.t0 = tonumber(e.a0) or 0, tonumber(e.t0) or CurTime()
	self.dir = (tonumber(e.dir) or 1) < 0 and -1 or 1
	self.zone = { c = tonumber(e.zc) or 0, l = tonumber(e.zl) or 30 }
	self.pin = math.Clamp((tonumber(e.faites) or 0) + 1, 1, self.n + 1)
	self.bruit = math.min(self.ratesAlarme, tonumber(e.rates) or 0)
end

function PANNEAU:Essayer()
	if self.pin > self.n or self.fini then return end
	local maintenant = RealTime()

	if maintenant - self.dernierT < 0.32 then return end
	self.dernierT = maintenant
	F.Envoyer(OP.CROCHET_ESSAI, {})
end


function PANNEAU:Reponse(e)
	if self.fini then return end
	local maintenant = RealTime()
	self:Appliquer(e)
	if e.ok then
		if F.Sons then F.Sons.Jouer("clic") end
	else
		self.chocT, self.rateT = maintenant, maintenant
		if self.bruit >= self.ratesAlarme then self.alarme = true end
		if F.Sons then F.Sons.Jouer("rate") end
	end
end

function PANNEAU:Quitter()
	if self.fini then return end
	self.fini = true
	F.Envoyer(OP.CROCHET_QUITTER, {})
	self:Remove()
end

function PANNEAU:OnKeyCodePressed(code)
	if code == KEY_SPACE then self:Essayer()
	elseif code == KEY_ESCAPE then self:Quitter() end
end

function PANNEAU:OnMousePressed(code)
	if code == MOUSE_LEFT then self:Essayer() end
end

function PANNEAU:Think()
	if self.pin <= self.n and not self.fini and self.a0 then
		local v = tonumber(self.vitesses[self.pin]) or 200
		self.angle = (self.a0 + self.dir * v * (CurTime() - self.t0)) % 360
	end

	if self.ouvertT and RealTime() - self.ouvertT > 3 then self:Remove() end
	if not LocalPlayer():Alive() then self:Remove() end
end

function PANNEAU:OnRemove()
	if J.Ouvert == self then J.Ouvert = nil end
end

function PANNEAU:Paint(w, h)
	local k = math.min(w / 1920, h / 1080)
	local maintenant = RealTime()

	J.Voile(w, h, self.alarme and C.rouge or nil, self.alarme and 170 or nil)

	local choc = maintenant - self.chocT
	local sx = choc < 0.32 and math.sin(choc * 60) * 12 * k * (1 - choc / 0.32) or 0
	local cx, cy = w / 2 + sx, h / 2 - 18 * k

	surface.SetFont(J.Police("T", 38, k))
	local tw = surface.GetTextSize(self.voiture)
	local bw = self.lettre and 70 * k or 0
	local tx = w / 2 - (tw + bw) / 2
	if self.lettre then J.Badge(tx, cy - 362 * k, 44, self.lettre, self.teinte, k) end
	J.Texte(self.voiture, "T", 38, tx + bw, cy - 360 * k, C.craie, k, TEXT_ALIGN_LEFT)
	if self.alarme then
		local bw2, bh = 560 * k, 62 * k
		draw.RoundedBox(14 * k, w / 2 - bw2 / 2, cy - 470 * k + 5 * k, bw2, bh, C.contour)
		draw.RoundedBox(14 * k, w / 2 - bw2 / 2, cy - 470 * k, bw2, bh, C.rouge)
		J.Texte("L'alarme hurle. Finis vite.", "T", 26, w / 2, cy - 470 * k + bh / 2, C.contour, k)
	end

	J.Cadran(cx, cy, k, self.angle, (self.pin <= self.n and self.zone) and self.zone or nil, self.alarme)
	J.Rangee(w / 2, cy + 300 * k, k, self.n, self.pin, self.bruit, 3)
	if maintenant - self.rateT < 0.7 then J.Grince(w / 2, cy - 316 * k, k, "Ça grince…") end
	J.Touche("ESPACE", "dans la zone", w / 2, cy + 392 * k, k)
end

vgui.Register("KvnFerrailleurCrochetage", PANNEAU, "EditablePanel")

F.Recevoir[OP.CROCHET] = function(t)
	if IsValid(J.Crochetage) then J.Crochetage:Remove() end
	local p = vgui.Create("KvnFerrailleurCrochetage")
	p:Configurer(t)
	J.Crochetage = p
end

F.Recevoir[OP.CROCHET_MAJ] = function(t)
	local p = J.Crochetage
	if IsValid(p) then p:Reponse(t) end
end

F.Recevoir[OP.CROCHET_FIN] = function(t)
	local p = J.Crochetage
	if IsValid(p) then
		p.fini = true
		p:Remove()
	end
	if t.ok then
		if F.Sons then F.Sons.Jouer("ouvert") end
	elseif t.raison == "loin" and F.Hud then
		F.Hud.Indice("Tu t'es éloigné de la portière.", 3)
	end
end

