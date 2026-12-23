-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_polices.lua






































KvnTueur = KvnTueur or {}
KvnTueur.Polices = KvnTueur.Polices or {}
local P = KvnTueur.Polices
KvnTueur.Natif = KvnTueur.Natif or {}
local N = KvnTueur.Natif





KvnTueur.Teinte = {
	Noir = Color(12, 11, 11),
	Carton = Color(18, 17, 16),
	Ivoire = Color(242, 238, 232),
	IvoireCarte = Color(226, 221, 213),
	Gris = Color(168, 160, 151),


	GrisVerre = Color(200, 193, 184),
	GrisSombre = Color(118, 112, 105),
	Rouge = Color(255, 51, 88),
	Or = Color(255, 193, 77),
	Menthe = Color(60, 242, 176),
	Glacier = Color(111, 211, 255),
}
local T = KvnTueur.Teinte










local function decS(v)
	v = v / 255
	return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
end
local function encS(l)
	l = math.Clamp(l, 0, 1)
	return 255 * (l <= 0.0031308 and l * 12.92 or 1.055 * l ^ (1 / 2.4) - 0.055)
end
local LUT, LIN = {}, {}
for i = 0, 255 do
	LIN[i] = decS(i)
	LUT[i] = math.Clamp(math.Round(255 * LIN[i] ^ (1 / 2.2)), 0, 255)
end
N.LUT = LUT
local function octet(v) return math.Clamp(math.floor(v + 0.5), 0, 255) end

local CANAUX = { "r", "g", "b" }
local POIDS = { 0.2126, 0.7152, 0.0722 }
local alphas = setmetatable({}, { __mode = "k" })




function N.Lin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	f = f or P.FOND_VERRE
	local parC = alphas[c]
	if not parC then parC = setmetatable({}, { __mode = "k" }) alphas[c] = parC end
	local parF = parC[f]
	if not parF then parF = {} parC[f] = parF end
	local cle = math.floor(a * 1000 + 0.5)
	local v = parF[cle]
	if v then return v end
	local num, den = 0, 0
	for i = 1, 3 do
		local k = CANAUX[i]
		local cc, ff = octet(c[k]), octet(f[k])
		if math.abs(LIN[cc] - LIN[ff]) > 1e-6 then
			num = num + POIDS[i] * (decS(a * cc + (1 - a) * ff) - LIN[ff])
			den = den + POIDS[i] * (LIN[cc] - LIN[ff])
		end
	end
	v = den ~= 0 and math.Clamp(num / den, 0, 1) or a
	parF[cle] = v
	return v
end

local tmp, ombre = Color(0, 0, 0), Color(0, 0, 0)
local NOIR = Color(0, 0, 0)



function N.A(c, a, f)
	tmp.r, tmp.g, tmp.b = LUT[octet(c.r)], LUT[octet(c.g)], LUT[octet(c.b)]
	tmp.a = 255 * N.Lin((c.a or 255) / 255 * a, c, f)
	return tmp
end



P.FACADE = Color(235, 232, 225)
P.MONDE = Color(118, 124, 120)


P.VERRE = 0.69
P.VERRE_A = math.Round(255 * N.Lin(P.VERRE, T.Noir, P.FACADE))
do
	local al = P.VERRE_A / 255
	local f = P.MONDE
	P.FOND_VERRE = Color(octet(encS(al * LIN[T.Noir.r] + (1 - al) * LIN[f.r])),
		octet(encS(al * LIN[T.Noir.g] + (1 - al) * LIN[f.g])), octet(encS(al * LIN[T.Noir.b] + (1 - al) * LIN[f.b])))
end
P.FILET = 0.10
P.FILET_SENS = 0.43



local DOSSIER = {
	sans = { [300] = "Kaven Dossier Leger", [400] = "Kaven Dossier", [500] = "Kaven Dossier Moyen" },
	serif = "Kaven Dossier Serif",
	italique = "Kaven Dossier Serif Italique",
}

local CELLULE = {
	["Kaven Dossier Leger"] = 1.35, ["Kaven Dossier"] = 1.35, ["Kaven Dossier Moyen"] = 1.35,
	["Kaven Dossier Serif"] = 1.30, ["Kaven Dossier Serif Italique"] = 1.30,
	["Kaven Texte"] = 1.251, ["Kaven Texte Moyen"] = 1.251,
	["Georgia"] = 1.136, ["Times New Roman"] = 1.15, ["Segoe UI"] = 1.33, ["Tahoma"] = 1.207,
}

local CAPITALES = {
	["Kaven Dossier Leger"] = 0.71, ["Kaven Dossier"] = 0.71, ["Kaven Dossier Moyen"] = 0.71,
	["Kaven Dossier Serif"] = 0.72, ["Kaven Dossier Serif Italique"] = 0.72,
	["Kaven Texte"] = 0.70, ["Kaven Texte Moyen"] = 0.70,
	["Georgia"] = 0.693, ["Times New Roman"] = 0.662, ["Segoe UI"] = 0.70, ["Tahoma"] = 0.727,
}
local REPLIS = {
	["Kaven Dossier Leger"] = { "Kaven Texte", "Segoe UI", "Tahoma" },
	["Kaven Dossier"] = { "Kaven Texte", "Segoe UI", "Tahoma" },
	["Kaven Dossier Moyen"] = { "Kaven Texte Moyen", "Segoe UI", "Tahoma" },
	["Kaven Dossier Serif"] = { "Georgia", "Times New Roman", "Tahoma" },
	["Kaven Dossier Serif Italique"] = { "Georgia", "Times New Roman", "Tahoma" },
}

local TABULAIRE = { ["Kaven Dossier Leger"] = true, ["Kaven Dossier"] = true, ["Kaven Dossier Moyen"] = true }

P.Servie = P.Servie or {}
P.Facteur = P.Facteur or {}
P.Liste = P.Liste or {}
P.Info = P.Info or {}
P.Cache = P.Cache or {}
P.Capitales = P.Capitales or {}
P.Largeurs = P.Largeurs or {}

local ESSAI = "Jean-Michel Bagarre 12 450 $ éèàçù"

local function temoin()
	if not P.LargeurTemoin then
		surface.CreateFont("KvnTueur.P.Temoin", { font = "Tahoma", size = 40, weight = 400, antialias = true, extended = true })
		surface.SetFont("KvnTueur.P.Temoin")
		P.LargeurTemoin = surface.GetTextSize(ESSAI)
	end
	return P.LargeurTemoin
end
local function differe(famille)
	surface.CreateFont("KvnTueur.P.Essai", { font = famille, size = 40, weight = 400, antialias = true, extended = true })
	surface.SetFont("KvnTueur.P.Essai")
	return surface.GetTextSize(ESSAI) ~= temoin()
end


local function etalonner(famille)
	surface.CreateFont("KvnTueur.P.Etalon", { font = famille, size = 100, weight = 400, antialias = true, extended = true })
	local h = draw.GetFontHeight("KvnTueur.P.Etalon")
	local c = CELLULE[famille] or 1.25
	if not h or h <= 0 then return c end
	return 100 * c / h
end

local function servir(voulue)
	local s = P.Servie[voulue]
	if s then return s end
	s = voulue
	if not differe(voulue) then
		s = "Tahoma"
		for _, r in ipairs(REPLIS[voulue] or {}) do
			if r == "Tahoma" or differe(r) then s = r break end
		end
	end
	P.Servie[voulue] = s
	if not P.Facteur[s] then P.Facteur[s] = etalonner(s) end
	return s
end





local function echelle() return math.Clamp(ScrH() / 1080, 0.7, 2) end
N.Echelle = echelle


local PLANCHER = 11

local function fabriquer(d)
	local s = servir(d.voulue)
	local em = d.fixe and d.taille or math.max(d.taille * echelle(), math.min(d.taille, PLANCHER))
	local size = math.max(6, math.Round(em * P.Facteur[s]))
	surface.CreateFont(d.nom, {
		font = s, size = size, weight = 400,
		antialias = true, extended = true,
		italic = d.italique and s ~= DOSSIER.italique or false,
		blursize = d.flou > 0 and math.max(1, math.Round(d.flou * (d.fixe and 1 or echelle()))) or 0,
	})
	d.servie, d.size = s, size
	d.em = size / P.Facteur[s]
	P.Capitales[d.nom] = d.em * (CAPITALES[s] or 0.7)
	P.Largeurs[d.nom] = nil
end


function KvnTueur.Police(famille, taillePx, poids, opts)
	poids = poids or 400
	local italique = opts ~= nil and opts.italique == true
	local fixe = opts ~= nil and opts.fixe == true
	local flou = opts ~= nil and opts.flou or 0
	local drapeau = (italique and 1 or 0) + (fixe and 2 or 0) + flou * 4
	local c1 = P.Cache[famille]
	if not c1 then c1 = {} P.Cache[famille] = c1 end
	local c2 = c1[poids]
	if not c2 then c2 = {} c1[poids] = c2 end
	local c3 = c2[drapeau]
	if not c3 then c3 = {} c2[drapeau] = c3 end
	local nom = c3[taillePx]
	if nom then return nom end
	local voulue
	if famille == "serif" then voulue = italique and DOSSIER.italique or DOSSIER.serif
	else voulue = DOSSIER.sans[poids] or DOSSIER.sans[400] end
	nom = "KvnTueur.P." .. famille .. poids .. "." .. drapeau .. "." .. taillePx
	local d = { nom = nom, voulue = voulue, taille = taillePx, fixe = fixe, italique = italique, flou = flou }
	P.Liste[#P.Liste + 1] = d
	P.Info[nom] = d
	fabriquer(d)
	c3[taillePx] = nom
	return nom
end


function P.Refaire(toutes)
	for _, d in ipairs(P.Liste) do
		if toutes or not d.fixe then fabriquer(d) end
	end
	hook.Run("KvnTueur_PolicesRefaites")
end

hook.Add("OnScreenSizeChanged", "KvnTueur_Polices", function() P.Refaire(false) end)



local ESSAIS = { 3, 8, 15, 30, 60, 120 }
local function manquantes()
	local n = 0
	for voulue, servie in pairs(P.Servie) do if voulue ~= servie then n = n + 1 end end
	return n
end
local function essayer(i)
	local arrivee = false
	for voulue, servie in pairs(P.Servie) do
		if voulue ~= servie and differe(voulue) then
			P.Servie[voulue] = voulue
			P.Facteur[voulue] = P.Facteur[voulue] or etalonner(voulue)
			arrivee = true
		end
	end
	if arrivee then P.Refaire(true) end
	if manquantes() > 0 and ESSAIS[i + 1] then
		timer.Create("KvnTueur_Polices", ESSAIS[i + 1] - ESSAIS[i], 1, function() essayer(i + 1) end)
	end
end
timer.Create("KvnTueur_Polices", ESSAIS[1], 1, function() essayer(1) end)










local aChauffer, rtChauffe = {}, nil
local function longueur(b) return b < 0x80 and 1 or b < 0xE0 and 2 or b < 0xF0 and 3 or 4 end
local function chauffer()
	local e = aChauffer[1]
	if not e then hook.Remove("PostRenderVGUI", "KvnTueur_Chauffe") return end
	rtChauffe = rtChauffe or GetRenderTargetEx("kvn_tueur_chauffe", 1024, 256, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		256, 0, IMAGE_FORMAT_BGRA8888)
	render.PushRenderTarget(rtChauffe)
	cam.Start2D()
	if e.image then
		surface.SetMaterial(e.image)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, 32, 32)
		table.remove(aChauffer, 1)
	else
		local nom = KvnTueur.Police(e.famille, e.taille, e.poids, e.opts)
		surface.SetFont(nom)
		surface.SetTextColor(255, 255, 255, 255)
		surface.SetTextPos(0, 0)
		local t, i = e.texte, e.i
		local n = #t
		if e.opts and e.opts.flou and e.taille >= 30 then n = echelle() > 1.34 and 1 or 3 end
		local fin = i
		for _ = 1, n do
			if fin > #t then break end
			fin = fin + longueur(string.byte(t, fin))
		end
		surface.DrawText(string.sub(t, i, fin - 1))
		e.i = fin
		if fin > #t then table.remove(aChauffer, 1) end
	end
	cam.End2D()
	render.PopRenderTarget()
end

function P.Chauffer(famille, taille, poids, opts, texte)
	if not isstring(texte) or texte == "" then return end
	aChauffer[#aChauffer + 1] = { famille = famille, taille = taille, poids = poids, opts = opts, texte = texte, i = 1 }
	hook.Add("PostRenderVGUI", "KvnTueur_Chauffe", chauffer)
end


function P.ChaufferImage(m)
	if not m then return end
	aChauffer[#aChauffer + 1] = { image = m }
	hook.Add("PostRenderVGUI", "KvnTueur_Chauffe", chauffer)
end






P.Images = P.Images or {}
function P.Image(nom, b64, drapeaux)
	local m = P.Images[b64]
	if m ~= nil then return m or nil end
	P.Images[b64] = false
	local octets = util.Base64Decode(b64)
	if not octets or octets == "" then return nil end
	file.CreateDir("kvn_tueur")
	file.CreateDir("kvn_tueur/img")
	local chemin = "kvn_tueur/img/" .. nom .. "_" .. util.CRC(octets) .. ".png"
	if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
	m = Material("data/" .. chemin, drapeaux)
	if not m or m:IsError() then return nil end
	P.Images[b64] = m
	return m
end



local DEGRADE = Material("vgui/gradient-l")




function N.Verre(x, y, l, h, a, rayon, filet)
	a = a or 1
	local plaque = rayon ~= nil
	rayon = rayon or h / 2
	draw.RoundedBox(rayon, x, y, l, h, N.A(T.Noir, P.VERRE * a, P.FACADE))
	local c = N.A(filet or T.Ivoire, (filet and P.FILET_SENS or P.FILET) * a)
	if plaque then

		local x0, x1 = math.Round(x + rayon), math.Round(x + l - rayon)
		local mi = math.Round((x0 + x1) / 2)
		surface.SetMaterial(DEGRADE)
		surface.SetDrawColor(c)
		surface.DrawTexturedRectUV(x0, y, mi - x0, 1, 1, 0, 0, 1)
		surface.DrawTexturedRectUV(mi, y, x1 - mi, 1, 0, 0, 1, 1)
	else
		surface.SetDrawColor(c)
		surface.DrawRect(x + rayon, y, l - 2 * rayon, 1)
	end
end


function N.Texte(t, police, x, y, c, ax, ay, a)
	a = a or 1
	local o = N.A(NOIR, (c.a or 255) / 255 * a * 0.55)
	ombre.r, ombre.g, ombre.b, ombre.a = o.r, o.g, o.b, o.a
	draw.SimpleText(t, police, x, y + 1, ombre, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER)
	draw.SimpleText(t, police, x, y, N.A(c, a), ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER)
end





local OPT_NEON = { flou = 5 }
N.OPT_NEON = OPT_NEON
function N.Neon(t, famille, taille, poids, x, y, c, ax, ay, a, force)
	a = a or 1
	local flou = KvnTueur.Police(famille, taille, poids, OPT_NEON)
	local net = KvnTueur.Police(famille, taille, poids)
	draw.SimpleText(t, flou, x, y, N.A(c, (force or 0.45) * a), ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER)
	N.Texte(t, net, x, y, c, ax, ay, a)
end






local PUCE = "\226\128\162"
local PUCES = {
	["Kaven Dossier"] = { 0.2205, 0.1560, 0.3115, 1.088 },
	["Kaven Texte"] = { 0.161, 0.1175, 0.2945, 0.999 },
	["Segoe UI"] = { 0.246, 0.2031, 0.3223, 1.0791 },
	["Tahoma"] = { 0.343, 0.2273, 0.3232, 1.0005 },
}
local OPT_LUEUR = { flou = 3 }
local LUEUR_POINT = 0.8
local points = {}
hook.Add("KvnTueur_PolicesRefaites", "KvnTueur_Points", function()
	for k in pairs(points) do points[k] = nil end
end)

local function point(d)
	local p = points[d]
	if p then return p end
	local servie = servir(DOSSIER.sans[400])
	local m = PUCES[servie] or PUCES["Kaven Dossier"]
	local taille = d / m[1]
	local net = KvnTueur.Police("sans", taille, 400)
	local info = P.Info[net]
	local em = info and info.em or taille * echelle()
	p = { net = net, flou = KvnTueur.Police("sans", taille, 400, OPT_LUEUR), dx = m[2] * em, dy = (m[4] - m[3]) * em,
		taille = taille }
	points[d] = p
	return p
end


function N.ChaufferPoint(d)
	local p = point(d)
	P.Chauffer("sans", p.taille, 400, nil, PUCE)
	P.Chauffer("sans", p.taille, 400, OPT_LUEUR, PUCE)
end


function N.Point(cx, cy, d, c, a, lueur)
	a = a or 1
	local p = point(d)
	local x, y = math.floor(cx - p.dx + 0.5), math.floor(cy - p.dy + 0.5)
	if lueur then
		surface.SetFont(p.flou)
		surface.SetTextColor(N.A(c, LUEUR_POINT * a))
		surface.SetTextPos(x, y)
		surface.DrawText(PUCE)
	end
	surface.SetFont(p.net)
	surface.SetTextColor(N.A(c, a))
	surface.SetTextPos(x, y)
	surface.DrawText(PUCE)
end




local LUEUR = "iVBORw0KGgoAAAANSUhEUgAAAEAAAAAgCAYAAACinX6EAAAC7klEQVR42u1Za4+jMAz0YkorUPdW+/9/4+kktIiHkt4XW5qzEkgg5aTtIkWkNG2Y8fiBeXs8HvTKR0Uvfrw8AfXO3/FJRPsdv3E5i98yYgCvAOIT1OUTAPtcMlIIsMDZAOQNcuiJRDg4e3PNp5BQJ4K3wBu4ht9xojqOSNoHgOO5AvBe9nd7CLDg9XyRwYFzZUjggpa3Vl7g7IloljnLnFJIqDPANwD+FplzQBWlgiBKW8HqGGX/UT5TKgkpLoDgb0R0lXMH8xsQEVLCXjVYf0arK9gv2XuU/SbYd94KonVC6mIDviOilojuMjq4rus4EjD3KgB9XMGPRDTIvfSyN+7pgQQHWNwWAVa6FxgdAP8F83e5kda4Sqk44GRMAmgSy/cA/hJY72R/n6uACvxZh8q8FfAfMj6BiBbWhWLBkeCH1h8EeAduR2bdAgFygezwjwrqjZTFRgUq9Q7Af8pcFaGxoAGrHHUB9X2U/hX+HwPjCEGxgv3dkRhQAagrKKEFd/gAAjRecCEFWOs3oAwNhF+BbMRb5NeZNbytBW6B0ZrUeCQOOFAAkulEhZNJxY1Zx2c+DVaR/zuiAI6U26c9DfpIGeoChchgbhIrt6MxAAufScYItcBi7i35YajOiMILpCAFrNG4gui6QDFSygW8CXA9DPV/JGQGMnwOAS6QUmxq0RtowLKao+/w3aXAM4ElIFQD/Ib5EFDFal+hXpEemwePGWSOFvdyQ3ci+hMpiUvXAVgL9LJvH1CCC7jBZiXoABxacDJpBWXZAfhS1l9TwQhKGAC8qiAUF/yRILgErit4zPsN+D4XJiAUi2aQ/QDWx1jg14JinZgBZvPdYgiwPQJ6kgIokoEWA3oKNEuyW2KxnkBlSt2tDlHJhggWRh4svJg5NkxWW2NbPcFYV4hXrtGzihajBhdpicUs7442RauVPuEzeoG5vUF7zacURKltcV4pofk/vGjxZ7bFc2v7M9vip74YoZ93gz8EfL/jL4Ssd8mZv/RvAAAAAElFTkSuQmCC"
local LUEUR_TRAIT = 0.55
local function tranches(m, x, y, w, h)
	local bout = h
	local demi = 0.5 / 64
	surface.SetMaterial(m)
	if w >= 2 * bout then
		local x1, x2 = math.Round(x + bout), math.Round(x + w - bout)
		surface.DrawTexturedRectUV(math.Round(x), y, x1 - math.Round(x), h, 0, 0, 0.5 - demi, 1)
		if x2 > x1 then surface.DrawTexturedRectUV(x1, y, x2 - x1, h, 0.5 - demi, 0, 0.5 + demi, 1) end
		surface.DrawTexturedRectUV(x2, y, math.Round(x + w) - x2, h, 0.5 + demi, 0, 1, 1)
	else
		local b = w / 2
		local u = 0.5 * b / bout
		local xm = math.Round(x + b)
		surface.DrawTexturedRectUV(math.Round(x), y, xm - math.Round(x), h, 0, 0, u, 1)
		surface.DrawTexturedRectUV(xm, y, math.Round(x + w) - xm, h, 1 - u, 0, 1, 1)
	end
end


function N.Halo(x, y, w, h, c, a)
	a = a or 1
	local s = echelle()
	if math.abs(w - h) <= 1 then
		N.Point(x + w / 2, y + h / 2, w / s, c, a, true)
		return
	end
	local m = P.Image("lueur", LUEUR, "smooth mips")
	if m then
		local g = 6 * s
		local hl = h + 2 * g
		surface.SetDrawColor(N.A(c, LUEUR_TRAIT * a))
		tranches(m, x - g, math.Round(y + h / 2 - hl / 2), w + 2 * g, math.Round(hl))
	end
	surface.SetDrawColor(N.A(c, a))
	surface.DrawRect(x, y, w, h)
end





local function tabulaire(police)
	local d = P.Info[police]
	return d ~= nil and TABULAIRE[d.voulue] == true and P.Servie[d.voulue] == d.voulue
end


local CAR = {}
for b = 32, 126 do CAR[b] = string.char(b) end

local function chasse(police)
	local l = P.Largeurs[police]
	if l then return l end
	surface.SetFont(police)
	l = 0
	for b = 48, 57 do l = math.max(l, (surface.GetTextSize(CAR[b]))) end
	P.Largeurs[police] = l
	return l
end



local SUITE = {}
local function suite(t, i)
	local r = SUITE[t]
	if not r then r = string.sub(t, i) SUITE[t] = r end
	return r
end


function N.LargeurChiffres(t, police)
	surface.SetFont(police)
	if tabulaire(police) then return (surface.GetTextSize(t)) end
	local cd = chasse(police)
	surface.SetFont(police)
	local l = 0
	for i = 1, #t do
		local b = string.byte(t, i)
		if b >= 48 and b <= 57 then l = l + cd
		elseif CAR[b] then l = l + (surface.GetTextSize(CAR[b]))


		else return l + (surface.GetTextSize(suite(t, i))) end
	end
	return l
end



function N.Chiffres(t, police, x, y, c, a, ax)
	if tabulaire(police) then
		N.Texte(t, police, x, y, c, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
		return
	end
	local l = N.LargeurChiffres(t, police)
	if ax == TEXT_ALIGN_RIGHT then x = x - l end
	local cd = chasse(police)
	surface.SetFont(police)
	for i = 1, #t do
		local b = string.byte(t, i)
		local ch = CAR[b]

		if not ch then N.Texte(suite(t, i), police, x, y, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a) return end
		if b >= 48 and b <= 57 then
			N.Texte(ch, police, x + cd / 2, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, a)
			x = x + cd
		else
			if b ~= 32 then N.Texte(ch, police, x, y, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a) end
			x = x + (surface.GetTextSize(ch))
			surface.SetFont(police)
		end
	end
end

