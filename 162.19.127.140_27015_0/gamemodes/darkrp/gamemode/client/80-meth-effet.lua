-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/80-meth-effet.lua























local C = KAVEN.Charte

KAVEN.Meth = KAVEN.Meth or {}
local M = KAVEN.Meth
M.Net = "kaven_meth"

M.Type = 0
M.Fin = 0
M.Duree = 1
M.Effets = ""
M.Coup = -10

local POLICE_NOM = "Kaven.SousTitre"
local POLICE_EFFETS = "Kaven.Petit"
local DESCENTE = 10



local ombre = Color(8, 24, 32, 150)
local rebord = Color(C.Craie.r, C.Craie.g, C.Craie.b, 90)
local fond = Color(C.Encre.r, C.Encre.g, C.Encre.b, 238)
local craie = Color(C.Craie.r, C.Craie.g, C.Craie.b, 255)
local faible = Color(C.Craie.r, C.Craie.g, C.Craie.b, 170)
local rail = Color(C.Craie.r, C.Craie.g, C.Craie.b, 34)
local reflet = Color(255, 255, 255, 110)
local eclair = Color(255, 255, 255, 0)
local accent = Color(C.Turquoise.r, C.Turquoise.g, C.Turquoise.b, 255)
local clair = Color(C.Turquoise.r, C.Turquoise.g, C.Turquoise.b, 255)
local halo = Color(C.Turquoise.r, C.Turquoise.g, C.Turquoise.b, 40)


local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["î"] = "Î",
	["ï"] = "Ï", ["ô"] = "Ô", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç" }
local function majuscules(texte)
	texte = string.upper(texte)
	for petit, grand in pairs(ACCENTS) do texte = string.gsub(texte, petit, grand) end
	return texte
end



local styles = {}
local function style(typ)
	local s = styles[typ]
	if s then return s end
	local d = zmlab2 and zmlab2.config and zmlab2.config.MethTypes and zmlab2.config.MethTypes[typ]
	local c = istable(d) and istable(d.color) and d.color or C.Turquoise
	local r, g, b = tonumber(c.r) or 34, tonumber(c.g) or 201, tonumber(c.b) or 190
	local lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
	local k = lum < 150 and math.min(0.6, (150 - lum) / (255 - lum)) or 0
	local nom = istable(d) and isstring(d.name) and d.name ~= "" and d.name or "Méth"
	s = {
		nom = majuscules(nom),
		r = r, g = g, b = b,
		cr = math.floor(r + (255 - r) * k), cg = math.floor(g + (255 - g) * k), cb = math.floor(b + (255 - b) * k),
	}
	styles[typ] = s
	return s
end



local P = { sale = true }

local function mettreEnPage()
	P.sale = false
	local W, H = ScrW(), ScrH()
	local u = math.Clamp(H / 1080, 0.7, 2)
	local sv = math.min(W / 1920, H / 1080)
	local s = style(M.Type)

	surface.SetFont(POLICE_NOM)
	local ln, hn = surface.GetTextSize(s.nom)
	local lt1 = surface.GetTextSize("8:88")
	local lt2 = surface.GetTextSize("88 s")
	local lt = math.max(lt1, lt2)
	local le, he = 0, 0
	if M.Effets ~= "" then
		surface.SetFont(POLICE_EFFETS)
		le, he = surface.GetTextSize(M.Effets)
	end

	local padG, icone, ecart, padD = 14 * u, 28 * u, 12 * u, 16 * u
	local interieur = math.max(ln + 16 * u + lt, le)
	P.u = u
	P.l = math.floor(math.Clamp(padG + icone + ecart + interieur + padD, 220 * u, 420 * u))
	P.h = math.floor(9 * u + hn + (he > 0 and he or 0) + 6 * u + 5 * u + 9 * u)


	P.x = math.floor(392 * sv + 60 * u)
	P.y = math.floor(H - 30 * u - P.h)
	P.colonne = padG + icone + ecart
	P.cx = padG + icone / 2
	P.ligneNom = 9 * u
	P.ligneEffets = 9 * u + hn
	P.barreH = math.max(2, math.floor(5 * u + 0.5))
	P.barreY = P.h - 9 * u - P.barreH
	P.padD = padD
	P.rayon = math.floor(14 * u)
	P.cristal = 15 * u
end

hook.Add("OnScreenSizeChanged", "kaven_meth_effet", function() P.sale = true end)
hook.Add("Kaven_PolicesRefaites", "kaven_meth_effet", function() P.sale = true end)


local function teindre(typ)
	local s = style(typ)
	accent.r, accent.g, accent.b = s.r, s.g, s.b
	halo.r, halo.g, halo.b = s.r, s.g, s.b
	clair.r, clair.g, clair.b = s.cr, s.cg, s.cb
	P.sale = true
end



net.Receive(M.Net, function()
	local typ = net.ReadUInt(8)
	if typ == 0 then
		M.Fin = 0
		return
	end
	M.Type = typ
	net.ReadUInt(7)
	M.Fin = net.ReadFloat()
	M.Duree = math.max(1, net.ReadFloat())
	M.Effets = net.ReadString() or ""
	M.Coup = RealTime()
	teindre(typ)
end)






local FORME = { { 0, -1 }, { 0.62, -0.48 }, { 0.62, 0.48 }, { 0, 1 }, { -0.62, 0.48 }, { -0.62, -0.48 } }
local GAUCHE = { { 0, -1 }, { 0, 1 }, { -0.62, 0.48 }, { -0.62, -0.48 } }
local REFLET = { { 0, -1 }, { 0, -0.25 }, { -0.62, -0.48 } }
local DESSOUS = { { 0, 0.25 }, { 0.62, 0.48 }, { 0, 1 } }

local function sommetsDe(forme)
	local t = {}
	for i = 1, #forme do t[i] = { x = 0, y = 0 } end
	return t
end
local sForme, sGauche, sReflet, sDessous = sommetsDe(FORME), sommetsDe(GAUCHE), sommetsDe(REFLET), sommetsDe(DESSOUS)

local function poly(cible, forme, cx, cy, r, couleur)
	for i = 1, #forme do
		cible[i].x = cx + forme[i][1] * r
		cible[i].y = cy + forme[i][2] * r
	end
	surface.SetDrawColor(couleur)
	surface.DrawPoly(cible)
end

local blanc = Color(255, 255, 255, 80)
local encre = Color(C.Encre.r, C.Encre.g, C.Encre.b, 70)



local visible = 0
local seconde, texteTemps = -1, ""
local drawhud = GetConVar("cl_drawhud")

local function sortie(t) return 1 - (1 - t) ^ 3 end

local function temps(sec)
	if sec >= 60 then return string.format("%d:%02d", math.floor(sec / 60), sec % 60) end
	return sec .. " s"
end

hook.Add("HUDPaint", "kaven_meth_effet", function()
	local reste = M.Fin - CurTime()
	if reste <= 0 and visible <= 0 then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if not ply:Alive() then M.Fin, reste = 0, 0 end

	visible = math.Approach(visible, reste > 0 and 1 or 0, RealFrameTime() / C.Transition)
	if visible <= 0 then return end
	if drawhud and not drawhud:GetBool() then return end
	if hook.Run("HUDShouldDraw", "KavenMeth") == false then return end
	local arme = ply:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return end

	if P.sale then mettreEnPage() end
	local u, l, h = P.u, P.l, P.h
	local k = sortie(visible)
	local x = math.floor(P.x - (1 - k) * 20 * u)
	local y = P.y
	local t = RealTime()

	local Z = KAVEN.Zones
	if Z and Z.Poser then Z.Poser("meth", P.x, y, l, h, Z.RANG.fixe) end


	ombre.a, rebord.a, fond.a = 150 * k, 90 * k, 238 * k
	draw.RoundedBox(P.rayon, x + 2 * u, y + 3 * u, l, h, ombre)
	draw.RoundedBox(P.rayon, x, y, l, h, rebord)
	draw.RoundedBox(math.max(0, P.rayon - 2), x + 2, y + 2, l - 4, h - 4, fond)


	local descente = reste > 0 and reste <= DESCENTE
	local pouls = descente and (0.55 + 0.45 * math.abs(math.sin(t * 4))) or 1


	local dt = t - M.Coup
	local pop = dt >= 0 and dt < 1.5 and (1 + 0.35 * math.exp(-dt * 7)) or 1
	local cx, cy = x + P.cx, y + h / 2
	local r = P.cristal * pop
	halo.a = (40 + (pop - 1) * 300) * k
	draw.RoundedBox(math.floor(r * 0.9), cx - r * 0.9, cy - r * 0.9, r * 1.8, r * 1.8, halo)
	draw.NoTexture()
	accent.a, blanc.a, reflet.a, encre.a = 255 * k, 80 * k, 110 * k, 70 * k
	poly(sForme, FORME, cx, cy, r, accent)
	poly(sGauche, GAUCHE, cx, cy, r, blanc)
	poly(sReflet, REFLET, cx, cy, r, reflet)
	poly(sDessous, DESSOUS, cx, cy, r, encre)


	local sec = math.max(0, math.ceil(reste))
	if sec ~= seconde then seconde, texteTemps = sec, temps(sec) end
	local tx = x + P.colonne
	clair.a, craie.a, faible.a = 255 * k, 255 * k * pouls, 170 * k
	draw.SimpleText(style(M.Type).nom, POLICE_NOM, tx, y + P.ligneNom, clair)
	draw.SimpleText(texteTemps, POLICE_NOM, x + l - P.padD, y + P.ligneNom, craie, TEXT_ALIGN_RIGHT)
	if M.Effets ~= "" then
		draw.SimpleText(M.Effets, POLICE_EFFETS, tx, y + P.ligneEffets, faible)
	end


	local bx, by = tx, y + P.barreY
	local bl, bh = x + l - P.padD - tx, P.barreH
	rail.a = 34 * k
	draw.RoundedBox(math.floor(bh / 2), bx, by, bl, bh, rail)
	local part = math.Clamp(reste / M.Duree, 0, 1)
	if part > 0 then
		local rempli = math.max(bh, bl * part)

		clair.a = 255 * k * pouls
		draw.RoundedBox(math.floor(bh / 2), bx, by, rempli, bh, clair)
		if dt >= 0 and dt < 1 then
			eclair.a = 140 * math.exp(-dt * 5) * k
			draw.RoundedBox(math.floor(bh / 2), bx, by, rempli, bh, eclair)
		end
	end
end)




concommand.Add("kaven_meth_apercu", function(_, _, args)
	local typ = math.Clamp(math.floor(tonumber(args[1]) or 2), 1, 255)
	local duree = math.Clamp(tonumber(args[2]) or 40, 1, 600)
	M.Type = typ
	M.Duree = duree
	M.Fin = CurTime() + duree
	M.Effets = "Vitesse +200 % · Dégâts reçus -50 %"
	M.Coup = RealTime()
	teindre(typ)
	print("[KAVEN] apercu de la carte de meth : " .. style(typ).nom .. ", " .. duree .. " s (effets d'exemple)")
end, nil, "Montre la carte de la meth sans en prendre : kaven_meth_apercu [1-7] [secondes]")

