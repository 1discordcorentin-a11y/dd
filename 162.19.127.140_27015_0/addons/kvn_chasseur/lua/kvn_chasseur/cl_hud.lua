-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/cl_hud.lua


















if SERVER then return end

KvnChasseur = KvnChasseur or {}
local K = KvnChasseur
K.Hud = K.Hud or {}
local HC = K.Hud

local TAU = math.pi * 2
local E = "\194\160"



local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end
HC.Hex = hex

local C = {
	contour = hex("07111B"), craie = hex("F4F7F3"), piste = hex("05141B"),
	ambre = hex("FFB547"), ambreClair = hex("FFC56B"), barreHaut = hex("FFE2A8"), barreBas = hex("FF9F1C"),
	encre = hex("2B1600"), fondInsigne = hex("0F2A33"), orPale = hex("FFE9A8"), jaune = hex("FFD166"),
	vert = hex("9BE15D"), fondObjet = hex("0A1F26"), rubisCentre = hex("FF8C7E"), rubisBord = hex("8E1F16"),
}
HC.C = C

local function melange(a, b, t)
	return Color(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t)
end
HC.Melange = melange




local DEFAUT_GRADES = {
	{ id = 1, nom = "Bleu", seuil = 0 }, { id = 2, nom = "Pisteur", seuil = 2 }, { id = 3, nom = "Traqueur", seuil = 5 },
	{ id = 4, nom = "Chasseur", seuil = 10 }, { id = 5, nom = "Limier", seuil = 20 }, { id = 6, nom = "Fin limier", seuil = 35 },
	{ id = 7, nom = "Vieux loup", seuil = 60 }, { id = 8, nom = "Légende", seuil = 100 },
}

function HC.Grades()
	local c = K.Config
	if c and istable(c.Grades) and #c.Grades > 0 then return c.Grades end
	return DEFAUT_GRADES
end

function HC.DefGrade(g)
	local gr = HC.Grades()
	return gr[math.Clamp(math.floor(tonumber(g) or 1), 1, #gr)] or DEFAUT_GRADES[1]
end


function HC.GradeDe(t)
	local gr = HC.Grades()
	local g = tonumber(t and t.grade)
	if not g then
		local n = tonumber(t and t.primes) or 0
		g = 1
		for i, d in ipairs(gr) do if n >= (tonumber(d.seuil) or 0) then g = i end end
	end
	return math.Clamp(math.floor(g), 1, #gr)
end




function HC.Argent(n)
	if K.Argent then
		local ok, s = pcall(K.Argent, n)
		if ok and isstring(s) then return s end
	end
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. E .. "%2") until k == 0
	return (n < 0 and "-" or "") .. s .. E .. "$"
end


function HC.Temps(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	if sec < 60 then return sec .. " s" end
	local m = math.floor(sec / 60)
	if m < 60 then return m .. " min" end
	local h = math.floor(m / 60)
	m = m % 60
	if m == 0 then return h .. " h" end
	return string.format("%d h %02d", h, m)
end


function HC.Rang(n)
	n = math.floor(tonumber(n) or 0)
	return n == 1 and "1er" or (n .. "e")
end

function HC.Primes(n)
	n = math.floor(tonumber(n) or 0)
	return n .. (n > 1 and " primes" or " prime")
end




local H
local BESOINS = { "Sprite", "Poser", "FondCarte", "Boite", "BoiteDegrade", "Cercle", "PolyPlat", "Texte", "TexteEspace",
	"Largeur", "LargeurEspacee", "LigneDeBase", "Normale", "Tronquer", "Majuscules", "Visible" }
local function outils()
	local P = KvnPolice and KvnPolice.Hud
	if P == H and H ~= nil then return H end
	if not P then H = nil return nil end
	for _, f in ipairs(BESOINS) do
		if not isfunction(P[f]) then H = nil return nil end
	end
	H = P
	return H
end
HC.Outils = outils




local plat4 = { 0, 0, 0, 0, 0, 0, 0, 0 }


local anneaux = {}
local function anneauPlat(cx, cy, r1, r2, n)
	local cle = cx .. ":" .. cy .. ":" .. r1 .. ":" .. r2 .. ":" .. n
	local l = anneaux[cle]
	if l then return l end
	l = {}
	for i = 0, n - 1 do
		local a1, a2 = i / n * TAU, (i + 1) / n * TAU
		local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
		l[#l + 1] = { cx + c1 * r2, cy + s1 * r2, cx + c2 * r2, cy + s2 * r2, cx + c2 * r1, cy + s2 * r1, cx + c1 * r1, cy + s1 * r1 }
	end
	anneaux[cle] = l
	return l
end

local function anneau(ox, oy, s, cx, cy, r1, r2, c, n)
	local l = anneauPlat(cx, cy, r1, r2, n or 40)
	for i = 1, #l do H.PolyPlat(l[i], ox, oy, s, s, c) end
end


local function trait(ox, oy, s, x1, y1, x2, y2, w, c, rond)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l <= 0 then return end
	local nx, ny = -dy / l * w / 2, dx / l * w / 2
	plat4[1], plat4[2] = x1 + nx, y1 + ny
	plat4[3], plat4[4] = x2 + nx, y2 + ny
	plat4[5], plat4[6] = x2 - nx, y2 - ny
	plat4[7], plat4[8] = x1 - nx, y1 - ny
	H.PolyPlat(plat4, ox, oy, s, s, c)
	if rond then
		H.Cercle(ox + x1 * s, oy + y1 * s, w / 2 * s, c)
		H.Cercle(ox + x2 * s, oy + y2 * s, w / 2 * s, c)
	end
end
HC.Trait = trait






local METAUX = {
	bronze = { hex("F0B27A"), hex("9A5A2C") },
	argent = { hex("F4F8FA"), hex("8E9DA6") },
	["or"] = { hex("FFE9A8"), hex("E09A1E") },
}
local PAR_GRADE = { { "bronze", 1 }, { "bronze", 2 }, { "bronze", 3 }, { "argent", 1 }, { "argent", 2 }, { "argent", 3 },
	{ "or", 1 }, { "or", 3 } }
local POINTS = {
	{ 24, 41.5 },
	{ 19.2, 40.8, 28.8, 40.8 },
	{ 17.4, 40.2, 24, 41.5, 30.6, 40.2 },
}

local TRAITS = { ext = 3, int = 2, vis = 2.3, point = 2.1 }
local TRAITS_FIN = { ext = 2.4, int = 1.8, vis = 2.2, point = 2 }


local degrades = {}
local function degradeMetal(metal, fin)
	local cle = metal .. (fin and "f" or "n")
	local d = degrades[cle]
	if d then return d end
	local T = fin and TRAITS_FIN or TRAITS
	local r = 21 - T.ext / 2
	local m = METAUX[metal]
	d = { melange(m[1], m[2], (24 - r - 3) / 42), melange(m[1], m[2], (24 + r - 3) / 42) }
	degrades[cle] = d
	return d
end


local rubis = {}
local function cellulesRubis(rf)
	local l = rubis[rf]
	if l then return l end
	l = {}
	local R, N = 9, 36
	for j = 0, R - 1 do
		local r1, r2 = rf * j / R, rf * (j + 1) / R
		for i = 0, N - 1 do
			local a1, a2 = i / N * TAU, (i + 1) / N * TAU
			local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
			local p
			if j == 0 then
				p = { 24, 24, 24 + c1 * r2, 24 + s1 * r2, 24 + c2 * r2, 24 + s2 * r2 }
			else
				p = { 24 + c1 * r2, 24 + s1 * r2, 24 + c2 * r2, 24 + s2 * r2, 24 + c2 * r1, 24 + s2 * r1, 24 + c1 * r1, 24 + s1 * r1 }
			end
			local rm, am = (r1 + r2) / 2, (a1 + a2) / 2
			local px, py = 24 + math.cos(am) * rm, 24 + math.sin(am) * rm
			local t = math.Clamp(math.sqrt((px - 24) ^ 2 + (py - 21.3) ^ 2) / 18.9, 0, 1)
			l[#l + 1] = { p, melange(C.rubisCentre, C.rubisBord, t) }
		end
	end
	rubis[rf] = l
	return l
end

local HALO = hex("FFB547")
local halos = {}
local function couleurHalo(a)
	local k = math.floor(a * 255 + 0.5)
	local c = halos[k]
	if not c then c = Color(HALO.r, HALO.g, HALO.b, k) halos[k] = c end
	return c
end



function HC.Insigne(g, x, y, taille, fin, halo, haloA)
	g = math.Clamp(math.floor(tonumber(g) or 1), 1, 8)
	local def = PAR_GRADE[g]
	local T = fin and TRAITS_FIN or TRAITS
	local s = taille / 48
	local cx, cy = x + 24 * s, y + 24 * s
	local legende = g == 8
	local R = (21 + T.ext / 2) * s
	if halo and halo > 0 then

		local couches = 6
		local a = 1 - (1 - (haloA or 0.4)) ^ (1 / couches)
		local c = couleurHalo(a)
		for i = couches, 1, -1 do
			local e = 2 * halo * (i / couches) - halo
			if e > 0 then H.Cercle(cx, cy, R + e, c) end
		end
	end

	H.Cercle(cx, cy, R, C.contour)
	local d = degradeMetal(def[1], fin)
	local r = (21 - T.ext / 2) * s
	H.BoiteDegrade(cx - r, cy - r, 2 * r, 2 * r, r, d[1], d[2])

	H.Cercle(cx, cy, (13.5 + T.int / 2) * s, C.contour)
	if legende then
		local l = cellulesRubis(13.5 - T.int / 2)
		for i = 1, #l do H.PolyPlat(l[i][1], x, y, s, s, l[i][2]) end
	else
		H.Cercle(cx, cy, (13.5 - T.int / 2) * s, C.fondInsigne)
	end

	local A = legende and C.orPale or C.ambre
	local w = T.vis
	anneau(x, y, s, 24, 24, 6.6 - w / 2, 6.6 + w / 2, A, 40)
	H.Boite(cx - w / 2 * s, y + (12.8 - w / 2) * s, w * s, (5.6 + w) * s, w / 2 * s, A)
	H.Boite(cx - w / 2 * s, y + (29.6 - w / 2) * s, w * s, (5.6 + w) * s, w / 2 * s, A)
	H.Boite(x + (12.8 - w / 2) * s, cy - w / 2 * s, (5.6 + w) * s, w * s, w / 2 * s, A)
	H.Boite(x + (29.6 - w / 2) * s, cy - w / 2 * s, (5.6 + w) * s, w * s, w / 2 * s, A)
	H.Cercle(cx, cy, 1.9 * s, A)

	local p = POINTS[def[2]]
	for i = 1, #p, 2 do H.Cercle(x + p[i] * s, y + p[i + 1] * s, T.point * s, C.contour) end
end





local function bouclier()
	local p = { "p", 12, 2, 20, 5 }
	local function bez(a, b, c, d, t)
		local u = 1 - t
		return u * u * u * a + 3 * u * u * t * b + 3 * u * t * t * c + t * t * t * d
	end
	for i = 0, 10 do
		local t = i / 10
		p[#p + 1] = bez(20, 20, 16.6, 12, t)
		p[#p + 1] = bez(11, 16, 20, 22, t)
	end
	for i = 1, 10 do
		local t = i / 10
		p[#p + 1] = bez(12, 7.4, 4, 4, t)
		p[#p + 1] = bez(22, 20, 16, 11, t)
	end
	p[#p + 1] = 4
	p[#p + 1] = 5
	return p
end

HC.Icones = {
	r8 = { w = 26, h = 18, c = C.craie,
		{ "p", 1, 4, 15, 4, 15, 7.5, 1, 7.5 }, { "p", 12, 7.5, 11, 16, 7, 16, 8, 7.5 },
		{ "a", 17.5, 6, 2.2, 4.2 }, { "p", 20.5, 3.8, 25, 3.8, 25, 6.2, 20.5, 6.2 } },
	taser = { w = 24, h = 18, c = C.jaune,
		{ "p", 1, 4, 18, 4, 18, 8, 1, 8 }, { "p", 14, 8, 12.8, 16, 8.6, 16, 9.6, 8 },
		{ "t", 19, 3, 22, 6, 1.6 }, { "t", 22, 6, 19, 7, 1.6 }, { "t", 19, 7, 22, 10, 1.6 },
		{ "o", 22, 6, 0.8 }, { "o", 19, 7, 0.8 } },
	menottes = { w = 26, h = 18, c = C.craie,
		{ "a", 7, 10, 3.3, 5.9 }, { "a", 19, 10, 3.3, 5.9 }, { "p", 11.5, 7.8, 14.5, 7.8, 14.5, 10.2, 11.5, 10.2 } },
	belier = { w = 30, h = 18, c = C.craie,
		{ "b", 2, 5, 20, 8, 2 }, { "b", 22, 3, 6, 12, 1.5 }, { "p", 6, 2, 9, 2, 9, 5.5, 6, 5.5 },
		{ "p", 14, 2, 17, 2, 17, 5.5, 14, 5.5 } },
	kevlar = { w = 24, h = 24, c = C.ambre, bouclier() },
}

for _, ic in pairs(HC.Icones) do
	for _, f in ipairs(ic) do
		if f[1] == "p" then
			local q = {}
			for i = 2, #f do q[i - 1] = f[i] end
			f.plat = q
		end
	end
end


function HC.Icone(nom, x, y, w, h, couleur)
	local ic = HC.Icones[nom]
	if not ic then return end
	local s = math.min(w / ic.w, h / ic.h)
	local ox, oy = x + (w - ic.w * s) / 2, y + (h - ic.h * s) / 2
	local c = couleur or ic.c
	for _, f in ipairs(ic) do
		local t = f[1]
		if t == "p" then
			H.PolyPlat(f.plat, ox, oy, s, s, c)
		elseif t == "a" then
			anneau(ox, oy, s, f[2], f[3], f[4], f[5], c, 28)
		elseif t == "b" then
			H.Boite(ox + f[2] * s, oy + f[3] * s, f[4] * s, f[5] * s, f[6] * s, c)
		elseif t == "t" then
			trait(ox, oy, s, f[2], f[3], f[4], f[5], f[6], c)
		elseif t == "o" then
			H.Cercle(ox + f[2] * s, oy + f[3] * s, f[4] * s, c)
		end
	end
end




local STYLE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
HC.Style = STYLE
local MG = { 16, 4, 16, 30 }
local LARGEUR_TEXTE = 215

local dC = { version = 0, titre = "", sous = "", frac = 0, g = 1, taille = 16 }


local function majCarte()
	local m = K.Moi
	if not (m and m.chasseur) then return nil end
	if dC.m == m and dC.hk == H then return dC end
	dC.m, dC.hk = m, H
	local gr = HC.Grades()
	local g = HC.GradeDe(m)
	local def = gr[g]
	local primes = math.max(0, math.floor(tonumber(m.primes) or 0))
	local titre, sous, frac
	if g >= #gr then
		sous, frac = primes .. " primes au compteur", 1
	else
		local suivant = gr[g + 1]
		local prochain = tonumber(m.prochain) or tonumber(suivant.seuil) or (primes + 1)
		local depart = tonumber(def.seuil) or 0
		sous = suivant.nom .. " dans " .. HC.Primes(math.max(1, prochain - primes))
		frac = math.Clamp((primes - depart) / math.max(1, prochain - depart), 0, 1)
	end
	titre = H.Majuscules(def.nom)
	local taille = 16
	while taille > 12 and H.LargeurEspacee(titre, "titre", taille, 0.06) > LARGEUR_TEXTE do taille = taille - 1 end
	sous = H.Tronquer(sous, "fort", 13, LARGEUR_TEXTE)
	if titre ~= dC.titre or sous ~= dC.sous or frac ~= dC.frac or g ~= dC.g or taille ~= dC.taille then
		dC.titre, dC.sous, dC.frac, dC.g, dC.taille = titre, sous, frac, g, taille
		dC.version = dC.version + 1
	end
	return dC
end

local function dessinerCarte(ox, oy, u, d)
	H.FondCarte(ox, oy, 307 * u, 76 * u, u, STYLE)
	HC.Insigne(d.g, ox + 15 * u, oy + 15 * u, 46 * u, false, d.g == 8 and 3.2 * u or 0, 0.45)
	local x = ox + 73 * u

	local n13 = H.Normale("fort", 13)
	local haut = 3 + (70 - (18 + 3 + n13 + 3 + 4 + 8)) / 2
	H.TexteEspace(d.titre, "titre", d.taille, x, oy + (haut + H.LigneDeBase("titre", d.taille, 18)) * u, C.craie, 0.06, u)
	local y2 = haut + 18 + 3
	H.Texte(d.sous, "fort", 13, x, oy + (y2 + H.LigneDeBase("fort", 13)) * u, C.ambreClair, 0, u)
	local yb = oy + (y2 + n13 + 3 + 4) * u
	H.Boite(x, yb, LARGEUR_TEXTE * u, 8 * u, 4 * u, C.piste)
	if d.frac > 0 then
		H.BoiteDegrade(x, yb, math.max(8, LARGEUR_TEXTE * d.frac) * u, 8 * u, 4 * u, C.barreHaut, C.barreBas)
	end
end
HC.DessinerCarte = dessinerCarte

local function carte()
	local d = majCarte()
	if not d then return end
	local sp = H.Sprite("chasseur_carte", d.version, 0, 307, 76, MG, dessinerCarte, d)
	H.Poser(sp, 40 * H.k, 128 * H.k, 1)
end




local repli = { texte = nil, fin = 0, debut = 0, police = nil, k = 0 }

local function policeRepli()
	local k = math.min(ScrW() / 1920, ScrH() / 1080)
	if repli.k ~= k then
		repli.k = k
		repli.police = "KvnChasseur.Repli." .. math.floor(18 * k + 0.5)
		surface.CreateFont(repli.police, { font = "Kaven Texte Fort", size = math.max(12, math.floor(18 * k + 0.5)),
			weight = 400, antialias = true, extended = true })
	end
	return repli.police, k
end

local FOND_REPLI = Color(7, 17, 27, 219)
local function dessinerRepli(maintenant)
	if not repli.texte then return end
	if maintenant > repli.fin then repli.texte = nil return end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() or gui.IsGameUIVisible() then return end
	if hook.Run("HUDShouldDraw", "KvnChasseur") == false then return end
	local police, k = policeRepli()
	surface.SetFont(police)
	local tw, th = surface.GetTextSize(repli.texte)
	local w, h = tw + 28 * k, 44 * k
	local x, y = ScrW() / 2 - w / 2, 940 * k
	draw.RoundedBox(14 * k, x, y, w, h, FOND_REPLI)
	surface.SetTextColor(C.craie.r, C.craie.g, C.craie.b, 255)
	surface.SetTextPos(x + 14 * k, y + (h - th) / 2)
	surface.DrawText(repli.texte)
end


function HC.Indice(texte, duree)
	local P = KvnPolice and KvnPolice.Hud
	if P and isfunction(P.Indice) then
		local ok = pcall(P.Indice, texte, duree or 3)
		if ok then return end
	end
	repli.texte = string.gsub(tostring(texte), "[%[%]]", "")
	repli.debut, repli.fin = RealTime(), RealTime() + (duree or 3)
	HC.MajCrochet()
end



local erreurs = {}
local function erreur(nom, err)
	local t = RealTime()
	if (erreurs[nom] or -100) > t - 10 then return end
	erreurs[nom] = t
	ErrorNoHalt("[Kaven Chasseur] HUD (" .. nom .. ") : " .. tostring(err) .. "\n")
end



local function visible(maintenant)
	if H.EstVisible ~= nil and H.Maintenant and maintenant - H.Maintenant < 0.05 and maintenant >= H.Maintenant then
		return H.EstVisible
	end
	local ok, v = pcall(H.Visible)
	return ok and v == true
end

local actif = false

local function aDessiner()
	local m = K.Moi
	if m and m.chasseur then return true end
	if HC.MomentsEnCours and HC.MomentsEnCours() then return true end
	return repli.texte ~= nil
end

local retrait = false
local function retirerPlusTard()
	if retrait then return end
	retrait = true

	timer.Simple(0, function()
		retrait = false
		HC.MajCrochet()
	end)
end

local dernier = 0
local function dessiner()
	local maintenant = RealTime()
	local dt = math.Clamp(maintenant - dernier, 0, 0.1)
	dernier = maintenant
	if not outils() then
		dessinerRepli(maintenant)
		if HC.RepliMoments then HC.RepliMoments() end
		if not aDessiner() then retirerPlusTard() end
		return
	end
	if not visible(maintenant) then return end
	render.PushFilterMag(TEXFILTER.LINEAR)
	render.PushFilterMin(TEXFILTER.LINEAR)
	local m = K.Moi
	if m and m.chasseur then
		local ok, err = pcall(carte)
		if not ok then erreur("carte", err) end
	end
	if HC.DessinerMoments then
		local ok, err = pcall(HC.DessinerMoments, H, maintenant, dt)
		if not ok then erreur("moments", err) end
	end
	render.PopFilterMin()
	render.PopFilterMag()
	if repli.texte then dessinerRepli(maintenant) end
	if not aDessiner() then retirerPlusTard() end
end


function HC.MajCrochet()
	local b = aDessiner()
	if b == actif then return end
	actif = b
	if b then
		dernier = RealTime()
		hook.Add("HUDPaint", "KvnChasseur_HUD", dessiner)
	else
		hook.Remove("HUDPaint", "KvnChasseur_HUD")
	end
end


function HC.Etat(t, ancien)
	dC.m = nil
	HC.MajCrochet()
end


HC.Apercu = { carte = function() if outils() then carte() end end, majCarte = majCarte }


if K.Moi then timer.Simple(0, HC.MajCrochet) end

