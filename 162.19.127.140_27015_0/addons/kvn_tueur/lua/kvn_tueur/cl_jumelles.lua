-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_jumelles.lua




































KvnTueur = KvnTueur or {}
KvnTueur.Jumelles = KvnTueur.Jumelles or {}
local J = KvnTueur.Jumelles
local ARME = "kvn_tueur_jumelles"

local sqrt, abs, max, min, floor, ceil, sin, cos, rad, deg, tan, atan, exp, log = math.sqrt, math.abs, math.max,
	math.min, math.floor, math.ceil, math.sin, math.cos, math.rad, math.deg, math.tan, math.atan, math.exp, math.log
local Clamp = math.Clamp




local DEF = {
	Zooms = { 4, 8 },
	FovBase = 75,
	PorteeContour = 12000,
	EpaisseurContour = 1.0,
	LisereContour = 0.32,
	HaloContour = 0.52,
	RefletVerre = 10,
	FonduContour = 0.15,
	MaxContours = 4,
	Respiration = 0.075,
	SouffleDuree = 4.5,
	SouffleRepos = 3.5,
	MiseAuPoint = 0.2,
	NuitSeuil = 0.035,
	NuitSortie = 0.06,
	NuitEclairage = 2,
	PorteeTelemetre = 1500,
}
local function cfg(k)
	local C = KvnTueur.Config and KvnTueur.Config.Jumelles
	local v = C and C[k]
	if v == nil then v = DEF[k] end
	return v
end

local U_EN_M = 0.01905


local S = J.S or {}
J.S = S
S.zoomIdx = S.zoomIdx or 1
S.lz = S.lz or log(4)
S.souffle = S.souffle or 1
S.facteur = S.facteur or 1
S.reposJusqua = S.reposJusqua or 0
S.nuitK = S.nuitK or 0
S.cont = S.cont or {}
S.vPos = S.vPos or Vector()
S.dp, S.dy = 0, 0
S.cuitN = S.cuitN or 0

S.acc = S.acc or { v = 0, v0 = 0, t0 = 0, cible = 0, duree = 1 }
S.dim = S.dim or { v = 1, v0 = 1, t0 = 0, cible = 1, duree = 1 }
local VUE = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 }

local function MN() return KvnTueur.JumellesMains end
local function enMain(ply)
	local w = IsValid(ply) and ply:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == ARME and w or nil
end

local function lisse(x)
	x = Clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end


local function vers(e, cible, duree, t)
	if e.cible ~= cible then e.v0, e.t0, e.cible, e.duree = e.v, t, cible, duree end
	local x = 1 - (1 - Clamp((t - e.t0) / e.duree, 0, 1)) ^ 3
	e.v = e.v0 + (cible - e.v0) * x
	return e.v
end


local function forceMasque(e) return e >= 0.78 and 1 or lisse((e - 0.62) / 0.16) end
local function forceZoom(e) return lisse((e - 0.72) / 0.28) end
local function noirOeilletons(e)
	if e < 0.6 then return 0 end
	if e < 0.8 then return 0.92 * lisse((e - 0.6) / 0.2) end
	return 0.92 * (1 - lisse((e - 0.8) / 0.2))
end
local function progression()
	local m = MN()
	return m and m.Progression and m.Progression() or 0
end



local CAP = {}
for i = 0, 359 do CAP[i] = string.format("%03d", i) end
local CARDINAUX = { [0] = "N", [45] = "NE", [90] = "E", [135] = "SE", [180] = "S", [225] = "SO", [270] = "O", [315] = "NO" }
local NOMBRES_CAP = {}
for i = 30, 330, 30 do if not CARDINAUX[i] then NOMBRES_CAP[i] = tostring(i) end end
local TXT_ZOOM = {}
local function texteZoom(z)
	local t = TXT_ZOOM[z]
	if not t then t = z .. "×" TXT_ZOOM[z] = t end
	return t
end
local CHIFFRE = {}
for i = 0, 9 do CHIFFRE[48 + i] = tostring(i) end
local TXT_SANS = "– – –"
local TXT_M = "m"
local TXT_DEG = "°"
local TXT_NUIT = "Nuit"
local TXT_CIBLE = "Cible"
local TXT_PHOTO = "Photo prise"
local TXT_PHOTO_KO = "Photo impossible"

local AIDE = { { "Clic gauche", "photo" }, { "Molette", "zoom" }, { "Maj", "retenir son souffle" }, { "R", "vision de nuit" } }






local NOIR, BLANC = Color(0, 0, 0), Color(255, 255, 255)
local PILULE = Color(0, 0, 0)




local fondMonde, fondClair, fondSombre




local function teinte(c, a, f)
	local N = KvnTueur.Natif
	if N and N.A then
		local t = N.A(c, a, f)
		return t.r, t.g, t.b, t.a
	end
	return c.r, c.g, c.b, 255 * a
end








local POLICES = {

	{ "distance", 300, 40, 52, 26 }, { "unite", 400, 17, 22, 13 }, { "cap", 400, 18, 24, 14 },
	{ "ruban", 400, 14.5, 19, 13 }, { "texte", 400, 14.5, 19, 13 }, { "mini", 400, 11.5, 15, 11 },
	{ "touche", 500, 11.5, 15, 11 },
}
local OPT_LUEUR = { flou = 3 }
local TAILLE_LUEUR = 17



local LUEUR_CIBLE = 0.6
local BASE = 1088 / 1350
local F = J.F or {}
J.F = F
F.h = nil
local function creerPolice(px, poids, repli, cellule, mini, opts)
	local P = KvnTueur.Police
	if isfunction(P) then
		local ok, nom = pcall(P, "sans", px, poids, opts)
		if ok and isstring(nom) and nom ~= "" then return nom end
	end
	if opts then return nil end
	local nom = "KvnTueurJum_" .. repli
	surface.CreateFont(nom, { font = "Kaven Texte Moyen", size = max(mini, math.Round(cellule * ScrH() / 1080)),
		weight = 400, antialias = true, extended = true })
	return nom
end
local function polices()
	local H = ScrH()
	local p = isfunction(KvnTueur.Police)
	if F.h == H and F.p == p then return end
	F.h, F.p = H, p
	for i = 1, #POLICES do
		local d = POLICES[i]
		F[d[1]] = creerPolice(d[3], d[2], d[1], d[4], d[5])
	end
	F.lueur = creerPolice(TAILLE_LUEUR, 400, "lueur", 22, 13, OPT_LUEUR)
	F.cellule, F.haut, F.tab, F.aide = {}, {}, {}, nil
end


hook.Add("KvnTueur_PolicesRefaites", "KvnTueur_Jumelles", function()
	F.h = nil
	local Pr = J.Prep
	if Pr then Pr.police, Pr.lettres = 0, false end
	if J.Preparation then J.Preparation() end
end)



local function echelleTexte()
	local N = KvnTueur.Natif
	if N and N.Echelle then return N.Echelle() end
	return Clamp(ScrH() / 1080, 0.7, 2)
end


local function mesure(police)
	local c = F.cellule[police]
	if not c then
		surface.SetFont(police)
		local w, h = surface.GetTextSize("0")
		local w1 = surface.GetTextSize("1")
		c = w
		F.cellule[police], F.haut[police], F.tab[police] = w, h, w1 == w
	end
	return c, F.haut[police]
end



local function capitales(police)
	local P = KvnTueur.Polices
	local c = P and P.Capitales and P.Capitales[police]
	if c then return c end
	local _, h = mesure(police)
	return h * 0.71 / 1.35
end




local LISERE_TEXTE = 0.6



local function texte(s, police, x, y, ax, c, a, lis, f)
	surface.SetFont(police)
	local tw = surface.GetTextSize(s)
	local px, py = floor(x - tw * ax + 0.5), floor(y + 0.5)
	surface.SetTextColor(teinte(NOIR, a * (lis or LISERE_TEXTE), fondClair))
	surface.SetTextPos(px + 1, py) surface.DrawText(s)
	surface.SetTextPos(px - 1, py) surface.DrawText(s)
	surface.SetTextPos(px, py + 1) surface.DrawText(s)
	surface.SetTextPos(px, py - 1) surface.DrawText(s)
	surface.SetTextColor(teinte(c, a, f or fondMonde))
	surface.SetTextPos(px, py)
	surface.DrawText(s)
	return tw
end





local function chiffres(s, police, x, y, ax, c, a)
	local cw = mesure(police)
	if F.tab[police] then return texte(s, police, x, y, ax, c, a) end
	local n = #s
	local w = cw * n
	local x0, py = floor(x - w * ax + 0.5), floor(y + 0.5)
	surface.SetFont(police)
	for passe = 1, 2 do
		if passe == 1 then surface.SetTextColor(teinte(NOIR, a * LISERE_TEXTE, fondClair)) else surface.SetTextColor(teinte(c, a, fondMonde)) end
		for i = 1, n do
			local ch = CHIFFRE[string.byte(s, i)]
			if ch then
				local px = x0 + (i - 1) * cw + floor((cw - surface.GetTextSize(ch)) / 2)
				if passe == 1 then
					surface.SetTextPos(px + 1, py) surface.DrawText(ch)
					surface.SetTextPos(px - 1, py) surface.DrawText(ch)
					surface.SetTextPos(px, py + 1) surface.DrawText(ch)
					surface.SetTextPos(px, py - 1) surface.DrawText(ch)
				else
					surface.SetTextPos(px, py) surface.DrawText(ch)
				end
			end
		end
	end
	return w
end


local function trait(x, y, w, h, a, c)
	x, y = floor(x + 0.5), floor(y + 0.5)
	surface.SetDrawColor(teinte(NOIR, a * 0.3, fondClair))
	surface.DrawRect(x - 1, y - 1, w + 2, h + 2)
	surface.SetDrawColor(teinte(c or KvnTueur.Teinte.Ivoire, a, fondMonde))
	surface.DrawRect(x, y, w, h)
end







local function point(x, y, d, c, a, lueur, lis)
	local N = KvnTueur.Natif
	if N and N.Point then

		if lueur then N.Point(x, y, d, c, lueur, true) end
		if lis then
			local al = LISERE_TEXTE * a
			N.Point(x + 1, y, d, NOIR, al) N.Point(x - 1, y, d, NOIR, al)
			N.Point(x, y + 1, d, NOIR, al) N.Point(x, y - 1, d, NOIR, al)
		end
		N.Point(x, y, d, c, a)
		return
	end
	local p = max(2, math.Round(d * ScrH() / 1080))
	surface.SetDrawColor(c.r, c.g, c.b, 255 * a)
	surface.DrawRect(floor(x - p / 2 + 0.5), floor(y - p / 2 + 0.5), p, p)
end



local function pilule(x, y, l, h, a)
	if a <= 0.004 then return end
	PILULE.r, PILULE.g, PILULE.b, PILULE.a = teinte(KvnTueur.Teinte.Noir, a, fondClair)
	draw.RoundedBox(floor(h / 2), x, y, l, h, PILULE)
end


local function largeursAide(st)
	local L = F.aide
	if L then return L end
	L = { total = 0 }
	for i = 1, #AIDE do
		surface.SetFont(F.touche)
		local wk = surface.GetTextSize(AIDE[i][1])
		surface.SetFont(F.mini)
		local wa = surface.GetTextSize(AIDE[i][2])
		L[i] = { wk, wa }
		L.total = L.total + wk + 8 * st + wa + (i < #AIDE and 28 * st or 0)
	end
	F.aide = L
	return L
end


local R = J.R or {}
J.R = R
local function cibleRendu(nom, w, h, taille)
	return GetRenderTargetEx(nom, w, h, taille, MATERIAL_RT_DEPTH_NONE, 4 + 8, 0, IMAGE_FORMAT_RGBA8888)
end
local function materiau(nom, tex, add)
	local m = CreateMaterial(nom, "UnlitGeneric", {
		["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1,
		["$ignorez"] = 1, ["$nocull"] = 1, ["$additive"] = add and 1 or 0,
	})
	if tex then m:SetTexture("$basetexture", tex) end
	return m
end


local ETAPES = {
	function()
		R.masque = cibleRendu("kvn_tueur_jum_masque", 1024, 512, RT_SIZE_LITERAL)
		R.matMasque = materiau("kvn_tueur_jum_masque", R.masque)
		R.matSommets = materiau("kvn_tueur_jum_sommets", nil)
	end,
	function()
		R.reflet = cibleRendu("kvn_tueur_jum_reflet", 512, 256, RT_SIZE_LITERAL)
		R.matReflet = materiau("kvn_tueur_jum_reflet", R.reflet, true)
	end,
	function()
		R.bord = cibleRendu("kvn_tueur_jum_bord", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER)
		R.matBord = materiau("kvn_tueur_jum_bord", R.bord)
	end,
	function()
		R.bord2 = cibleRendu("kvn_tueur_jum_bord2", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER)
		R.matBord2 = materiau("kvn_tueur_jum_bord2", R.bord2)
	end,
	function()
		R.halo = cibleRendu("kvn_tueur_jum_halo", 512, 512, RT_SIZE_LITERAL)
		R.matHalo = materiau("kvn_tueur_jum_halo", R.halo)
		R.matSil = materiau("kvn_tueur_jum_sil", render.GetScreenEffectTexture(1))
		R.copie = Material("pp/copy")
		R.flou = Material("pp/blurscreen")
	end,
}

local function preparerRendu(n)
	local i = R.etape or 0
	while i < #ETAPES and (n == nil or n > 0) do
		i = i + 1
		R.etape = i
		ETAPES[i]()
		if n then n = n - 1 end
	end
end










local PROFIL = {
	{ 0.00, 0.000 }, { 0.50, 0.030 }, { 0.70, 0.080 }, { 0.82, 0.150 }, { 0.90, 0.260 }, { 0.94, 0.420 },
	{ 0.965, 0.660 }, { 0.98, 0.860 }, { 0.99, 0.950 }, { 1.00, 1.000 },
}
local CANAUX = { 1.000, 0.997, 0.993 }
local ONDES = { { 2, 0.005, 1.3 }, { 5, 0.0035, 0.4 }, { 9, 0.002, 2.1 } }
local SEGMENTS = 144

function J.Geometrie(W, H)
	local r = min(H * 0.465, W * 0.96 / 3.12)
	local e = r * 0.56
	return r, W / 2 - e, W / 2 + e, H / 2
end

function J.Bord(a, o)
	local k = 1
	for i = 1, #ONDES do
		local w = ONDES[i]
		k = k + w[2] * sin(w[1] * a + w[3] + o * 1.7)
	end
	return k
end



local COS, SIN, BORDS = {}, {}, { {}, {} }
for i = 0, SEGMENTS do
	local a = i / SEGMENTS * math.pi * 2
	COS[i], SIN[i] = cos(a), sin(a)
	BORDS[1][i], BORDS[2][i] = J.Bord(a, 1), J.Bord(a, 2)
end

local vSommet = Vector()
local function sommet(x, y, r, g, b)
	vSommet:SetUnpacked(x, y, 0)
	mesh.Position(vSommet)
	mesh.Color(r, g, b, 255)
	mesh.AdvanceVertex()
end



local function cuireOeil(o, canal, W, H)
	local r, c1, c2, cy = J.Geometrie(W, H)
	local cx = o == 1 and c1 or c2
	local sx, sy = 1024 / W, 512 / H
	local rk = r * CANAUX[canal]
	local bord = BORDS[o]
	local np = #PROFIL
	local mr, mg, mb = canal == 1, canal == 2, canal == 3
	mesh.Begin(MATERIAL_QUADS, SEGMENTS * (np - 1))
	for i = 0, SEGMENTS - 1 do
		local u0, v0 = COS[i] * bord[i] * rk, SIN[i] * bord[i] * rk
		local u1, v1 = COS[i + 1] * bord[i + 1] * rk, SIN[i + 1] * bord[i + 1] * rk
		for k = 1, np - 1 do
			local p, q = PROFIL[k], PROFIL[k + 1]
			local dp, dq = p[2] * 255, q[2] * 255
			local rp, gp, bp = mr and dp or 255, mg and dp or 255, mb and dp or 255
			local rq, gq, bq = mr and dq or 255, mg and dq or 255, mb and dq or 255
			local a, b = p[1], q[1]
			sommet((cx + u0 * a) * sx, (cy + v0 * a) * sy, rp, gp, bp)
			sommet((cx + u0 * b) * sx, (cy + v0 * b) * sy, rq, gq, bq)
			sommet((cx + u1 * b) * sx, (cy + v1 * b) * sy, rq, gq, bq)
			sommet((cx + u1 * a) * sx, (cy + v1 * a) * sy, rp, gp, bp)
		end
	end
	mesh.End()
end


local ANNEAUX = { { 0.70, 0 }, { 0.80, 0.55 }, { 0.855, 1 }, { 0.90, 0.45 }, { 0.93, 0 } }
local NREFLET = 40
local function cuireReflet(W, H)
	local r, c1, c2, cy = J.Geometrie(W, H)
	local rx, ry = 512 / W, 256 / H
	render.PushRenderTarget(R.reflet)
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX)
	render.SetMaterial(R.matSommets)
	for o = 1, 2 do
		local cx = o == 1 and c1 or c2
		mesh.Begin(MATERIAL_QUADS, NREFLET * (#ANNEAUX - 1))
		for i = 0, NREFLET - 1 do
			local f0, f1 = i / NREFLET, (i + 1) / NREFLET
			local a0, a1 = rad(196 + 70 * f0), rad(196 + 70 * f1)
			local ca0, sa0, ca1, sa1 = cos(a0), sin(a0), cos(a1), sin(a1)
			local w0, w1 = sin(f0 * math.pi) ^ 1.5, sin(f1 * math.pi) ^ 1.5
			for k = 1, #ANNEAUX - 1 do
				local p, q = ANNEAUX[k], ANNEAUX[k + 1]
				local v00, v10, v01, v11 = 255 * p[2] * w0, 255 * q[2] * w0, 255 * p[2] * w1, 255 * q[2] * w1
				local rp, rq = r * p[1], r * q[1]
				sommet((cx + ca0 * rp) * rx, (cy + sa0 * rp) * ry, v00, v00, v00)
				sommet((cx + ca0 * rq) * rx, (cy + sa0 * rq) * ry, v10, v10, v10)
				sommet((cx + ca1 * rq) * rx, (cy + sa1 * rq) * ry, v11, v11, v11)
				sommet((cx + ca1 * rp) * rx, (cy + sa1 * rp) * ry, v01, v01, v01)
			end
		end
		mesh.End()
	end
	render.OverrideBlend(false)
	cam.End2D()
	render.PopRenderTarget()
end


local function cuireBruit()
	if not R.bruit then
		R.bruit = GetRenderTargetEx("kvn_tueur_jum_bruit", 64, 64, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 1, 0, IMAGE_FORMAT_RGBA8888)
		R.matBruit = materiau("kvn_tueur_jum_bruit", R.bruit, true)
	end
	render.PushRenderTarget(R.bruit)
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
	for x = 0, 63 do
		for y = 0, 63 do
			local v = math.random(0, 255)
			surface.SetDrawColor(v, v, v, 255)
			surface.DrawRect(x, y, 1, 1)
		end
	end
	cam.End2D()
	render.PopRenderTarget()
end



local NCUISSON = 8
local function cuire(etape, W, H)
	if etape <= 6 then
		render.PushRenderTarget(R.masque)
		if etape == 1 then render.Clear(255, 255, 255, 255) end
		cam.Start2D()
		render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MIN, BLEND_ONE, BLEND_ONE, BLENDFUNC_MIN)
		render.SetMaterial(R.matSommets)
		cuireOeil(etape <= 3 and 1 or 2, (etape - 1) % 3 + 1, W, H)
		render.OverrideBlend(false)
		cam.End2D()
		render.PopRenderTarget()
	elseif etape == 7 then
		cuireReflet(W, H)
	else
		cuireBruit()
	end
end


local function construireMasque()
	local W, H = ScrW(), ScrH()
	if S.cuitW ~= W or S.cuitH ~= H then S.cuitW, S.cuitH, S.cuitN = W, H, 0 end
	if S.cuitN >= NCUISSON then return end
	preparerRendu()
	while S.cuitN < NCUISSON do
		S.cuitN = S.cuitN + 1
		cuire(S.cuitN, W, H)
	end
end












local PAS = 0.25
local prep = J.Prep or {}
J.Prep = prep
prep.police, prep.mains = prep.police or 0, prep.mains or 0


local LETTRES = {
	distance = "0123456789", unite = "m – " .. TXT_CIBLE, cap = "0123456789°", ruban = "NESO0123456789",
	texte = "0123456789× " .. TXT_NUIT, mini = "Photo prise impossible zoom retenir son souffle vision de nuit",
	touche = "Clic gauche Molette Maj R",
}
local function chaufferLettres()
	local P = KvnTueur.Polices
	if not (P and P.Chauffer) then return end
	for i = 1, #POLICES do
		local d = POLICES[i]
		P.Chauffer("sans", d[3], d[2], nil, LETTRES[d[1]])
	end
	P.Chauffer("sans", TAILLE_LUEUR, 400, OPT_LUEUR, TXT_CIBLE)
	local N = KvnTueur.Natif
	if N and N.ChaufferPoint then N.ChaufferPoint(5) end
end


local function tranche()
	if (R.etape or 0) < #ETAPES then preparerRendu(1) return true end
	if prep.police <= #POLICES then
		prep.police = prep.police + 1
		local d = POLICES[prep.police]
		if d then creerPolice(d[3], d[2], d[1], d[4], d[5]) else creerPolice(TAILLE_LUEUR, 400, "lueur", 22, 13, OPT_LUEUR) end
		return true
	end
	if not prep.lettres then
		prep.lettres = true
		chaufferLettres()
		return true
	end
	if prep.mains < 3 then
		prep.mains = prep.mains + 1
		local m = MN()
		if m and m.Preparer then m.Preparer(prep.mains) end
		return true
	end
	local W, H = ScrW(), ScrH()
	if S.cuitW ~= W or S.cuitH ~= H then S.cuitW, S.cuitH, S.cuitN = W, H, 0 end
	if S.cuitN < NCUISSON then
		S.cuitN = S.cuitN + 1
		cuire(S.cuitN, W, H)
		return true
	end
	return false
end

local function finPreparation()
	hook.Remove("PreRender", "KvnTueur_JumellesPrep")
	prep.actif, prep.vite = false, false
end


local function resteCuisson()
	return (R.etape or 0) >= #ETAPES and prep.police > #POLICES and prep.lettres == true and prep.mains >= 3
end



local function surveillerPlan()
	if timer.Exists("KvnTueur_JumellesPlan") then return end
	timer.Create("KvnTueur_JumellesPlan", 0.1, 0, function()
		local ply = LocalPlayer()
		if not (IsValid(ply) and ply:HasWeapon(ARME)) then
			timer.Remove("KvnTueur_JumellesPlan")
			prep.plan = nil
			return
		end
		local f = system.HasFocus()
		if f and prep.plan == false then J.Preparation(true) end
		prep.plan = f
	end)
end

local function preparer()
	local t = RealTime()
	if t < (prep.prochain or 0) and not (prep.vite and resteCuisson()) then return end
	prep.prochain = t + PAS
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if not ply:HasWeapon(ARME) then

		prep.attente = (prep.attente or 0) + 1
		if prep.attente > 20 then finPreparation() end
		return
	end
	prep.attente = 0
	surveillerPlan()
	if not tranche() then finPreparation() end
end


function J.Preparation(recuire)
	if recuire then S.cuitN = 0 end
	if prep.actif then return end
	prep.actif, prep.attente = true, 0
	hook.Add("PreRender", "KvnTueur_JumellesPrep", function() preparer() end)
end

hook.Add("OnScreenSizeChanged", "KvnTueur_Jumelles", function() J.Preparation(true) end)


local function zooms()
	local z = cfg("Zooms")
	return istable(z) and #z > 0 and z or DEF.Zooms
end
local function grossissementCible()
	local z = zooms()
	S.zoomIdx = Clamp(S.zoomIdx, 1, #z)
	return tonumber(z[S.zoomIdx]) or 4
end


local function repere(p, y, fov)
	local sp, cp, sy, cy = sin(rad(p)), cos(rad(p)), sin(rad(y)), cos(rad(y))
	VUE[1], VUE[5], VUE[9] = cp * cy, cp * sy, -sp
	VUE[2], VUE[6], VUE[10] = -sy, cy, 0
	VUE[3], VUE[7], VUE[11] = sp * cy, sp * sy, cp
	local W, H = ScrW(), ScrH()
	S.kx = (W / 2) / tan(atan(tan(rad(fov / 2)) * (W / H) / (4 / 3)))
end





local function autreSujet(d, ref)
	if (d == nil) ~= (ref == nil) then return true end
	return d ~= nil and abs(d - ref) > max(6, ref * 0.35)
end
local function mesurer(d, t)
	local ref = S.teleRef
	if not autreSujet(d, ref) then
		S.teleRef, S.teleCand = d, nil
		return
	end
	local c = S.teleCand
	local cv = c or nil
	if c == nil or autreSujet(d, cv) then
		S.teleCand, S.teleCandT = d or false, t
	elseif t - S.teleCandT >= 0.15 then
		if d and ref then S.focusT = t end
		S.teleRef, S.teleLisse, S.teleCand = d, d, nil
	else
		S.teleCand = d or false
	end
end

local function lisserDistance(dt)
	local ref = S.teleRef
	if ref then
		local l = S.teleLisse or ref
		l = l + (ref - l) * (1 - exp(-dt / 0.12))
		S.teleLisse = l
		local m = S.distM
		if not m or abs(l - m) >= 1 then m = floor(l + 0.5) end
		if m ~= S.distM then S.distM, S.distTexte = m, tostring(m) end
	elseif S.distM then
		S.distM, S.distTexte, S.teleLisse = nil, nil, nil
	end
end


local tr, trRes = {}, {}
tr.output = trRes
local vFin = Vector()
local function majImage()
	local f = FrameNumber()
	if S.image == f then return end
	S.image = f
	local t = RealTime()
	local dt = Clamp(t - (S.t or t), 0, 0.1)
	S.t = t
	local ply = LocalPlayer()
	if not IsValid(ply) then return end


	local auxYeux = forceZoom(progression()) >= 1
	if auxYeux and not S.auxYeux then S.focusT, S.cransT = t, t end
	S.auxYeux = auxYeux


	local lc = log(grossissementCible())
	S.lz = S.lz + (lc - S.lz) * min(1, dt * 11)
	S.zoom = exp(S.lz)


	local tenu = ply:KeyDown(IN_SPEED) and t >= S.reposJusqua and S.souffle > 0
	local duree, repos = cfg("SouffleDuree"), cfg("SouffleRepos")
	if tenu then
		S.souffle = max(0, S.souffle - dt / duree)
		if S.souffle <= 0 then S.reposJusqua = t + repos end
	elseif t >= S.reposJusqua then
		S.souffle = min(1, S.souffle + dt / (duree * 0.9))
	end
	if tenu ~= S.tenu then S.cransT = t end
	S.tenu = tenu
	local fCible = tenu and 0.1 or (t < S.reposJusqua and 1.7 or 1)
	S.facteur = S.facteur + (fCible - S.facteur) * min(1, dt * (tenu and 5 or 2.5))



	if t - (S.vitT or 0) > 0.1 then S.vitT, S.vitV = t, min(ply:GetVelocity():Length2D() / 200, 1.5) end
	S.mvt = (S.mvt or 0) + ((S.vitV or 0) - (S.mvt or 0)) * min(1, dt * 4)
	local A = cfg("Respiration") * S.facteur * (1 + S.mvt * 2.2) * (ply:Crouching() and 0.7 or 1)
	S.dp = A * (sin(t * 1.55) * 0.85 + sin(t * 0.37 + 1.3) * 0.35 + sin(t * 6.1) * 0.05 * S.mvt)
	S.dy = A * (sin(t * 0.71 + 0.4) * 0.55 + sin(t * 0.23 + 2.1) * 0.45 + sin(t * 5.3 + 1) * 0.05 * S.mvt)



	if f - (S.vueImage or -10) > 1 then
		S.vPos:Set(EyePos())
		local a = EyeAngles()
		S.vp, S.vy, S.vr = a.p, a.y, a.r
	end
	repere(S.vp, S.vy, S.fovActuel or 75)
	local vp = S.vPos


	if t >= (S.teleProchain or 0) then
		S.teleProchain = t + 0.066
		local portee = cfg("PorteeTelemetre") / U_EN_M
		vFin:SetUnpacked(vp.x + VUE[1] * portee, vp.y + VUE[5] * portee, vp.z + VUE[9] * portee)
		tr.start, tr.endpos, tr.filter, tr.mask = vp, vFin, ply, MASK_SHOT
		util.TraceLine(tr)
		local vu = trRes.Hit and not trRes.HitSky
		mesurer(vu and floor(trRes.Fraction * portee * U_EN_M + 0.5) or nil, t)
		if vu then
			S.visePos = S.visePos or Vector()
			S.visePos:Set(trRes.HitPos)
		end
	end
	lisserDistance(dt)


	if t >= (S.nuitProchain or 0) then
		S.nuitProchain = t + 0.25
		local p = S.visePos or vp
		local c = render.GetLightColor(p)
		local l = c.x * 0.3 + c.y * 0.59 + c.z * 0.11
		if S.nuitAuto then
			if l > cfg("NuitSortie") then S.nuitAuto = false end
		elseif l < cfg("NuitSeuil") then
			S.nuitAuto = true
		end
	end
	local nuit = S.nuitForce
	if nuit == nil then nuit = S.nuitAuto == true end
	if nuit ~= S.nuit then S.cransT = t end
	S.nuit = nuit
	S.nuitK = Clamp(S.nuitK + (nuit and dt or -dt) / 0.35, 0, 1)



	local fondu = cfg("FonduContour")
	local H = ScrH()
	local kx = S.kx
	local meilleur, sortie = (H * 0.09) ^ 2, (H * 0.102) ^ 2
	local centre, centreD, garde, gardeD
	for i = #S.cont, 1, -1 do
		local c = S.cont[i]
		local ok = IsValid(c.ent)
		local voit = ok and t - (c.vu or -10) < 0.25
		c.a = Clamp(c.a + (voit and dt or -dt) / fondu, 0, 1)
		if not ok or (c.a <= 0 and not voit) then
			table.remove(S.cont, i)
		elseif voit then

			local e = t - c.t
			local px, py, pz = c.px + c.vx * e, c.py + c.vy * e, c.pz + c.vz * e + 42
			local dx, dy, dz = px - vp.x, py - vp.y, pz - vp.z
			local z = dx * VUE[1] + dy * VUE[5] + dz * VUE[9]
			if z > 1 then
				local ex = (dx * VUE[2] + dy * VUE[6] + dz * VUE[10]) / z * kx
				local ey = (dx * VUE[3] + dy * VUE[7] + dz * VUE[11]) / z * kx
				local d2 = ex * ex + ey * ey
				local dist = sqrt(dx * dx + dy * dy + dz * dz)
				if d2 < meilleur then meilleur, centre, centreD = d2, c.ent, dist end
				if c.ent == S.centre and d2 < sortie then garde, gardeD = c.ent, dist end
			end
		end
	end
	if garde then centre, centreD = garde, gardeD end
	S.centre = centre
	if centre then S.centreM = floor(centreD * U_EN_M + 0.5) end
end


function J.FOV(w, fov)
	S.fovJoueur = fov
	if not S.branche then S.fovActuel = fov return fov end
	majImage()
	local k = forceZoom(progression())
	if k <= 0 then S.fovActuel = fov return fov end
	local base = cfg("FovBase")
	local fz = 2 * deg(atan(tan(rad(base / 2)) / (S.zoom or 4)))
	S.fovActuel = fov + (fz - fov) * k
	return S.fovActuel
end

function J.Sensibilite(w)
	if not S.branche then return end
	local k = forceZoom(progression())
	if k <= 0 or not S.fovJoueur or not S.fovActuel then return end
	return tan(rad(S.fovActuel / 2)) / tan(rad(S.fovJoueur / 2))
end

function J.CalcView(w, ply, pos, ang, fov)
	if not S.branche then return pos, ang, fov end
	majImage()
	local k = forceMasque(progression())
	if k > 0 then
		ang.p = ang.p + S.dp * k
		ang.y = ang.y + S.dy * k
	end
	S.vPos:Set(pos)
	S.vp, S.vy, S.vr = ang.p, ang.y, ang.r
	S.vueImage = FrameNumber()


	repere(S.vp, S.vy, fov)
	return pos, ang, fov
end



local OS = { "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_L_Hand",
	"ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot" }
local osParModele = {}
local trV, trVRes, filtreV = {}, {}, {}
trV.output = trVRes
trV.filter = filtreV
trV.mask = MASK_VISIBLE_AND_NPCS

local function vivante(e)
	if e:IsPlayer() then return e:Alive() end
	return e:Health() > 0
end

local function cachee(e)
	if e:GetNoDraw() or e:GetRenderMode() == RENDERMODE_NONE then return true end
	local _, _, _, a = e:GetColor4Part()
	return a == 0
end

local function sevoit(e, oeil)
	local mdl = e:GetModel() or ""
	local ids = osParModele[mdl]
	if not ids then
		ids = {}
		for _, nom in ipairs(OS) do
			local i = e:LookupBone(nom)
			if i then ids[#ids + 1] = i end
		end
		osParModele[mdl] = ids
	end
	filtreV[1], filtreV[2] = LocalPlayer(), nil
	local vehicule = e.GetVehicle and e:GetVehicle()
	trV.start = oeil
	for k = 1, max(#ids, 1) do
		local p = ids[k] and e:GetBonePosition(ids[k]) or e:WorldSpaceCenter()
		trV.endpos = p
		util.TraceLine(trV)
		local h = trVRes.Entity
		if trVRes.Fraction >= 0.995 or h == e or (IsValid(h) and (h:GetParent() == e or (IsValid(vehicule) and (h == vehicule or h == vehicule:GetParent())))) then
			return true
		end
	end
	return false
end


local function cosmetiques(ply)
	local KC = KvnCosm
	if not (KC and isfunction(KC.Portes) and isfunction(KC.Etat) and istable(KC.Client)) then return nil end
	local ok, portes = pcall(KC.Portes, ply)
	if not ok or not istable(portes) then return nil end
	local l
	for id in pairs(portes) do
		local def = KC.Client[id]
		if istable(def) and isfunction(def.dessiner) then
			l = l or {}
			l[#l + 1] = { def.dessiner, KC.Etat(ply, id) }
		end
	end
	return l
end

local function releve()
	local ply = LocalPlayer()
	if not IsValid(ply) or not KvnTueur.Cibles then return end
	local t = RealTime()
	local oeil = EyePos()
	local fwd = EyeAngles():Forward()
	local W, H = ScrW(), ScrH()
	local demi = atan(tan(rad((S.fovActuel or 75) / 2)) * (W / H) / (4 / 3))
	local portee = cfg("PorteeContour")
	local maxN = cfg("MaxContours")
	for _, e in ipairs(KvnTueur.Cibles()) do
		if e ~= ply and KvnTueur.EstCible(e) and not e:IsDormant() and vivante(e) and not cachee(e) then
			local p = e:GetPos()
			local c = e:WorldSpaceCenter()
			local d = c:Distance(oeil)
			if d <= portee and d > 1 then

				local dir = (c - oeil) / d
				local ang = math.acos(Clamp(dir:Dot(fwd), -1, 1))
				if ang <= demi * 1.05 + atan(40 / d) and sevoit(e, oeil) then
					local slot
					for _, s in ipairs(S.cont) do if s.ent == e then slot = s break end end
					if not slot and #S.cont < maxN then
						slot = { ent = e, a = 0, debut = t }
						S.cont[#S.cont + 1] = slot
					end
					if slot then
						local v = e:GetVelocity()
						slot.vu, slot.t = t, t
						slot.px, slot.py, slot.pz = p.x, p.y, p.z
						slot.vx, slot.vy, slot.vz = v.x, v.y, v.z

						local enf = {}
						for _, ch in ipairs(e:GetChildren()) do
							if IsValid(ch) and not ch:IsWeapon() and not ch:GetNoDraw() then enf[#enf + 1] = ch end
						end
						slot.enfants = enf
						slot.cosm = e:IsPlayer() and cosmetiques(e) or nil
					end
				end
			end
		end
	end
end


local DECALAGES = {}
for i = 0, 11 do
	local a = i / 12 * math.pi * 2
	DECALAGES[#DECALAGES + 1] = { cos(a), sin(a) }
end

local function dessinerEntite(c)
	local e = c.ent
	e:DrawModel()
	if e:IsPlayer() then
		local w = e:GetActiveWeapon()
		if IsValid(w) and not w:GetNoDraw() then
			if isfunction(w.DrawWorldModel) then pcall(w.DrawWorldModel, w) else w:DrawModel() end
		end
		local l = c.cosm
		if l then
			for i = 1, #l do pcall(l[i][1], e, l[i][2]) end
		end
	end
	local enf = c.enfants
	if enf then
		for i = 1, #enf do
			local ch = enf[i]
			if IsValid(ch) then ch:DrawModel() end
		end
	end
end



local function zoneEcran()


	if S.vueImage ~= FrameNumber() then
		local a = EyeAngles()
		S.vPos:Set(EyePos())
		repere(a.p, a.y, S.fovActuel or 75)
	end
	local W, H, kx, vp, t = ScrW(), ScrH(), S.kx, S.vPos, RealTime()
	if not kx then return nil end
	local x0, y0, x1, y1 = W, H, 0, 0
	for i = 1, #S.cont do
		local c = S.cont[i]
		if c.a > 0 and c.px then
			local e = t - c.t
			local bx, by, bz = c.px + c.vx * e, c.py + c.vy * e, c.pz + c.vz * e
			for k = 0, 7 do
				local px = bx + ((k % 2 == 0) and -44 or 44)
				local py = by + ((floor(k / 2) % 2 == 0) and -44 or 44)
				local pz = bz + ((k < 4) and -6 or 86)
				local dx, dy, dz = px - vp.x, py - vp.y, pz - vp.z
				local z = dx * VUE[1] + dy * VUE[5] + dz * VUE[9]
				if z < 2 then return nil end
				local sx = W / 2 - (dx * VUE[2] + dy * VUE[6] + dz * VUE[10]) / z * kx
				local sy = H / 2 - (dx * VUE[3] + dy * VUE[7] + dz * VUE[11]) / z * kx
				x0, y0, x1, y1 = min(x0, sx), min(y0, sy), max(x1, sx), max(y1, sy)
			end
		end
	end
	local m = 24 + (x1 - x0) * 0.15
	x0, y0, x1, y1 = max(0, floor(x0 - m)), max(0, floor(y0 - m)), min(W, ceil(x1 + m)), min(H, ceil(y1 + m))
	if x1 <= x0 or y1 <= y0 then return false end
	return x0, y0, x1, y1
end


local function dilater(rt, rayon, W, H, zone, x0, y0, x1, y1)
	render.PushRenderTarget(rt)
	render.Clear(0, 0, 0, 0)
	if zone then render.SetScissorRect(x0, y0, x1, y1, true) end
	cam.Start2D()
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX)
	surface.SetMaterial(R.matSil)
	surface.SetDrawColor(255, 255, 255, 255)
	for i = 1, #DECALAGES do
		local d = DECALAGES[i]
		surface.DrawTexturedRect(d[1] * rayon, d[2] * rayon, W, H)
	end
	render.OverrideBlend(false)
	cam.End2D()
	if zone then render.SetScissorRect(0, 0, 0, 0, false) end
	render.PopRenderTarget()
end

local function contour(force)
	local col = cfg("CouleurContour") or (KvnTueur.Teinte and KvnTueur.Teinte.Rouge)
	if not col then return end
	local amax, pulse, t = 0, 0, RealTime()
	for i = 1, #S.cont do
		local c = S.cont[i]
		if IsValid(c.ent) then
			if c.a > amax then amax = c.a end

			local p = 1 - (t - (c.debut or -10)) / 0.4
			if p > pulse then pulse = p end
		end
	end
	local a = amax * force
	if a <= 0.01 then return end
	local W, H = ScrW(), ScrH()
	local x0, y0, x1, y1 = zoneEcran()
	if x0 == false then return end
	local zone = x0 ~= nil
	local scene, sil = render.GetScreenEffectTexture(0), render.GetScreenEffectTexture(1)


	render.CopyRenderTargetToTexture(scene)

	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	cam.Start3D()
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	render.SuppressEngineLighting(true)
	for i = 1, #S.cont do
		local c = S.cont[i]
		if IsValid(c.ent) and c.a > 0 then dessinerEntite(c) end
	end
	render.SuppressEngineLighting(false)
	render.OverrideDepthEnable(false, false)
	render.OverrideColorWriteEnable(false, false)
	cam.End3D()

	render.Clear(0, 0, 0, 255, false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	cam.Start2D()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawRect(0, 0, W, H)
	cam.End2D()
	render.SetStencilEnable(false)
	render.CopyRenderTargetToTexture(sil)
	R.copie:SetTexture("$basetexture", scene)
	render.SetMaterial(R.copie)
	render.DrawScreenQuad()


	local ep = max(1, cfg("EpaisseurContour") * H / 1080)
	dilater(R.bord, ep, W, H, zone, x0, y0, x1, y1)
	local kl = cfg("LisereContour")
	if kl > 0 then dilater(R.bord2, ep + max(1, H / 1080), W, H, zone, x0, y0, x1, y1) end


	local kh = cfg("HaloContour") * (1 + 0.9 * pulse)
	if kh > 0 then
		render.PushRenderTarget(R.halo)
		render.Clear(0, 0, 0, 0)
		cam.Start2D()
		surface.SetMaterial(R.matSil)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, 512, 512)
		cam.End2D()
		render.PopRenderTarget()
		render.BlurRenderTarget(R.halo, 1.6, 2.8, 2)
	end


	local cr, cg, cb = col.r, col.g, col.b
	render.SetStencilEnable(true)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	if zone then render.SetScissorRect(x0, y0, x1, y1, true) end
	cam.Start2D()

	if kh > 0 then
		render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
		surface.SetMaterial(R.matHalo)
		local k = a * kh
		surface.SetDrawColor(cr * k, cg * k, cb * k, 255)
		surface.DrawTexturedRect(0, 0, W, H)
	end

	render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
	if kl > 0 then
		surface.SetMaterial(R.matBord2)
		local g = 255 * a * kl
		surface.SetDrawColor(g, g, g, 255)
		surface.DrawTexturedRect(0, 0, W, H)
	end

	surface.SetMaterial(R.matBord)
	local g = 255 * a * 0.96
	surface.SetDrawColor(g, g, g, 255)
	surface.DrawTexturedRect(0, 0, W, H)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
	local k = a * 0.96
	surface.SetDrawColor(cr * k, cg * k, cb * k, 255)
	surface.DrawTexturedRect(0, 0, W, H)
	render.OverrideBlend(false)
	cam.End2D()
	if zone then render.SetScissorRect(0, 0, 0, 0, false) end
	render.SetStencilEnable(false)
end


local CM = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
}
local function couleurs(k)
	local n = S.nuitK * k

	CM["$pp_colour_addr"] = 0
	CM["$pp_colour_addg"] = 0.018 * n
	CM["$pp_colour_addb"] = 0.010 * n
	CM["$pp_colour_brightness"] = -0.01 * k * (1 - n) + 0.01 * n
	CM["$pp_colour_contrast"] = (1 + 0.05 * k) * (1 - n) + 1.28 * n
	CM["$pp_colour_colour"] = (1 + 0.08 * k) * (1 - n) + 0.14 * n
	DrawColorModify(CM)
end



local function grain(k, neutre)
	if k <= 0.01 then return end
	if S.cuitN < NCUISSON then construireMasque() end
	local W, H = ScrW(), ScrH()
	local u, v = math.random(), math.random()
	local tx = 2 * H / 1080
	cam.Start2D()
	surface.SetMaterial(R.matBruit)
	local g = 20 * k
	if neutre then surface.SetDrawColor(g, g, g, 255) else surface.SetDrawColor(g * 0.6, g, g * 0.8, 255) end
	surface.DrawTexturedRectUV(0, 0, W, H, u, v, u + W / (64 * tx), v + H / (64 * tx))
	cam.End2D()
end


local function miseAuPoint()
	local d = cfg("MiseAuPoint")
	local x = 1 - (RealTime() - (S.focusT or -10)) / d
	if x <= 0 then return end
	R.flou:SetFloat("$blur", 4 * x * x)
	R.flou:Recompute()
	render.UpdateScreenEffectTexture()
	render.SetMaterial(R.flou)
	render.DrawScreenQuad()
end

local function infosPhoto()
	local infos = { contrat = 0, distance = S.distM or 0 }
	local e = S.centre
	local lieuPos = S.visePos
	if IsValid(e) then
		infos.distance = S.centreM or infos.distance
		lieuPos = e:GetPos()
		local et = KvnTueur.Derniere and KvnTueur.Derniere.tueur
		for _, c in ipairs(istable(et) and istable(et.contrats) and et.contrats or {}) do
			if istable(c) and c.mien and istable(c.cible) and tonumber(c.cible.ent) == e:EntIndex() then
				infos.contrat = tonumber(c.id) or 0
				infos.cible = isstring(c.cible.nom) and c.cible.nom or nil
				break
			end
		end
		if not infos.cible and e:IsPlayer() then infos.cible = e:Nick() end
	end
	local T = KvnTel
	if lieuPos and T and isfunction(T.LieuPlusProche) then
		local ok, l = pcall(T.LieuPlusProche, lieuPos, 3000)
		if ok and istable(l) and isstring(l.nom) then infos.lieu = l.nom end
	end
	return infos
end


local CM_PLANQUE = {
	["$pp_colour_addr"] = 0.006, ["$pp_colour_addg"] = 0.004, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0.025,
	["$pp_colour_contrast"] = 0.93, ["$pp_colour_colour"] = 0.72, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
}




local function prendrePhoto()
	local W, H = ScrW(), ScrH()
	local h = floor(H * 0.78 / 2) * 2
	local w = floor(min(W * 0.9, h * 1.5) / 2) * 2
	local garde = render.GetScreenEffectTexture(1)
	render.CopyRenderTargetToTexture(garde)
	DrawColorModify(CM_PLANQUE)
	grain(0.55, true)
	local donnees = render.Capture({ format = "jpeg", quality = 88, x = floor((W - w) / 2), y = floor((H - h) / 2), w = w, h = h, alpha = false })
	R.copie:SetTexture("$basetexture", garde)
	render.SetMaterial(R.copie)
	render.DrawScreenQuad()
	if not donnees or #donnees == 0 then

		S.photoEssais = (S.photoEssais or 0) + 1
		if S.photoEssais > 5 then
			S.photo, S.photoMsg, S.photoMsgT = nil, TXT_PHOTO_KO, RealTime()
		end
		return
	end
	S.photo = nil
	local ph = KvnTueur.Photos
	local f = ph and ph.Ajouter and ph.Ajouter(donnees, infosPhoto())
	S.photoMsg, S.photoMsgT = f and TXT_PHOTO or TXT_PHOTO_KO, RealTime()
end

local function demanderPhoto()
	if forceMasque(progression()) < 1 or progression() < 0.98 then return end
	if RealTime() - (S.flashT or -10) < 0.6 then return end
	S.photo, S.photoEssais, S.flashT, S.cransT = true, 0, RealTime(), RealTime()
	local ply = LocalPlayer()
	if IsValid(ply) then ply:EmitSound("npc/scanner/scanner_photo1.wav", 55, 118, 0.32, CHAN_STATIC) end
end


local function effets()
	local f = FrameNumber()
	if S.imageEffets == f then return end
	S.imageEffets = f
	local e = progression()
	local k = forceMasque(e)
	if k <= 0 then return end
	preparerRendu()
	couleurs(k)
	if S.photo then prendrePhoto() end
	contour(k)
	miseAuPoint()
	grain(S.nuitK * k)
end

local CARET = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function vue2D()
	local e = progression()
	local k = forceMasque(e)
	local noir = noirOeilletons(e)
	if k <= 0 and noir <= 0 then return end
	preparerRendu()
	construireMasque()
	polices()
	local T, P = KvnTueur.Teinte, KvnTueur.Polices
	fondMonde, fondClair, fondSombre = P and P.MONDE, P and P.FACADE, P and P.FOND_VERRE
	local W, H = ScrW(), ScrH()
	local s, st = H / 1080, echelleTexte()
	local r, c1, _, cy = J.Geometrie(W, H)
	local cx = floor(W / 2)
	cy = floor(cy)
	local t = RealTime()
	cam.Start2D()

	if k > 0 then
		render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
		surface.SetMaterial(R.matMasque)
		local g = 255 * k
		surface.SetDrawColor(g, g, g, 255)
		surface.DrawTexturedRect(0, 0, W, H)
		render.OverrideBlend(false)
		surface.SetMaterial(R.matReflet)
		local v = cfg("RefletVerre") * k
		surface.SetDrawColor(v, v, v * 1.05, 255)
		surface.DrawTexturedRect(0, 0, W, H)
	end

	if noir > 0 then
		surface.SetDrawColor(teinte(NOIR, noir, fondMonde))
		surface.DrawRect(0, 0, W, H)
	end
	local ui = lisse((e - 0.86) / 0.14)
	if ui > 0 and T then
		local a = 0.894 * ui
		local iv = T.Ivoire
		local gv = T.GrisVerre or T.Gris
		local accroche = IsValid(S.centre)
		local acc = vers(S.acc, accroche and 1 or 0, accroche and 0.12 or 0.16, t)




		local b, l = floor((21 - 3 * acc) * s), floor(9 * s)
		trait(cx - b, cy - b, l, 1, a) trait(cx - b, cy - b, 1, l, a)
		trait(cx + b - l + 1, cy - b, l, 1, a) trait(cx + b, cy - b, 1, l, a)
		trait(cx - b, cy + b, l, 1, a) trait(cx - b, cy + b - l + 1, 1, l, a)
		trait(cx + b - l + 1, cy + b, l, 1, a) trait(cx + b, cy + b - l + 1, 1, l, a)
		trait(cx, cy, 1, 1, a)

		local g1, pas = floor(44 * s), math.Round(15.6 * s)
		local g2 = g1 + pas * 10
		trait(cx - g2, cy, g2 - g1, 1, a * 0.9)
		trait(cx + g1 + 1, cy, g2 - g1, 1, a * 0.9)
		for i = 1, 9 do
			local d = g1 + pas * i
			local lt = math.Round((i % 3 == 0) and 8 * s or 4 * s)
			trait(cx - d, cy + 1, 1, lt, a * 0.75)
			trait(cx + d, cy + 1, 1, lt, a * 0.75)
		end




		local _, hD = mesure(F.distance)
		local _, hU = mesure(F.unite)
		local base = cy + math.Round(0.34 * r) + capitales(F.distance)
		local yU = base - hU * BASE
		if S.distTexte then
			local w = chiffres(S.distTexte, F.distance, cx, base - hD * BASE, 0.5, iv, a)
			local xU = cx + w / 2 + 4 * st
			local wU = texte(TXT_M, F.unite, xU, yU, 0, iv, a * 0.8)
			if acc > 0.004 then


				local aC = acc * ui
				local xP = xU + wU + 14 * st
				point(xP + 2.5 * st, base - 0.3115 * hU / 1.35, 5, T.Rouge, aC, 0.5 * aC, true)
				local xC = xP + 11 * st
				if F.lueur then
					surface.SetFont(F.lueur)
					surface.SetTextColor(teinte(T.Rouge, LUEUR_CIBLE * aC, fondSombre))
					surface.SetTextPos(floor(xC + 0.5), floor(yU + 0.5))
					surface.DrawText(TXT_CIBLE)
				end
				texte(TXT_CIBLE, F.unite, xC, yU, 0, T.Rouge, aC, nil, fondSombre)
			end
		else



			texte(TXT_SANS, F.unite, cx, base - (0.355 * hD - 0.292 * hU) / 1.35 - hU * BASE, 0.5, iv, a * 0.6)
		end



		local cap = (90 - (S.vy or 0)) % 360
		local yC = floor(cy - r * 0.70)
		local plage = 35
		local ppd = 190 * s / plage
		local d0 = ceil((cap - plage) / 5) * 5
		for d = d0, cap + plage, 5 do
			local x = cx + (d - cap) * ppd
			local fa = (1 - abs(d - cap) / plage) ^ 0.5
			local dd = d % 360
			local grand = dd % 15 == 0
			trait(x, yC, 1, math.Round(grand and 10 * s or 5 * s), a * fa)
			local lettre = CARDINAUX[dd] or NOMBRES_CAP[dd]
			if lettre and abs(d - cap) > 5 then
				texte(lettre, F.ruban, x, yC + 13 * s, 0.5, iv, a * min(1, 0.4 + fa))
			end
		end
		local tw = 5 * s
		CARET[1].x, CARET[1].y = cx - tw, yC - 3 * s - tw
		CARET[2].x, CARET[2].y = cx + tw + 1, yC - 3 * s - tw
		CARET[3].x, CARET[3].y = cx + 0.5, yC - 2 * s
		draw.NoTexture()
		surface.SetDrawColor(teinte(iv, a, fondMonde))
		surface.DrawPoly(CARET)
		local _, hC = mesure(F.cap)
		local w = chiffres(CAP[floor(cap + 0.5) % 360], F.cap, cx, yC - 6 * s - tw - hC, 0.5, iv, a)
		texte(TXT_DEG, F.cap, cx + w / 2, yC - 6 * s - tw - hC, 0, iv, a * 0.8)








		local z = zooms()
		local n = #z
		local capT = capitales(F.texte)
		local hP = max(math.Round(28 * s), ceil(capT + 14 * st))
		local mP = math.Round(10 * st)
		local yP = floor(cy + r * 0.66 - 4 * s)
		local ecart = 36 * st
		surface.SetFont(F.texte)
		local w1 = surface.GetTextSize(texteZoom(tonumber(z[1]) or 4))
		local wn = surface.GetTextSize(texteZoom(tonumber(z[n]) or 4))
		local wNuit = surface.GetTextSize(TXT_NUIT)
		local wCrans = w1 / 2 + (n - 1) * ecart + wn / 2
		local nk = lisse(S.nuitK)

		local gNuit = math.Round(28 * st)
		local lP = math.Round(wCrans + (gNuit + wNuit) * nk + 2 * mP)
		local xP0 = math.Round(c1 - lP / 2)
		local cibleDim = t - (S.cransT or -10) < 1.2 and 1 or 0.35
		local dimK = vers(S.dim, cibleDim, cibleDim == 1 and 0.12 or 0.3, t)
		pilule(xP0, yP, lP, hP, 0.42 * a * max(dimK, nk))
		local _, hT = mesure(F.texte)
		local baseP = yP + (hP + capT) / 2
		local yT = baseP - hT * BASE
		local x = xP0 + mP + w1 / 2
		for i = 1, n do
			local actif = i == S.zoomIdx
			texte(texteZoom(tonumber(z[i]) or 4), F.texte, x, yT, 0.5, iv, a * dimK * (actif and 1 or 0.6), 0.6)
			if actif then trait(x - 7 * st, baseP + 3 * st, math.Round(14 * st), 1, a * dimK) end
			x = x + ecart
		end
		if S.nuitK > 0.01 then

			render.SetScissorRect(xP0, yP, xP0 + lP, yP + hP, true)
			texte(TXT_NUIT, F.texte, xP0 + mP + wCrans + gNuit, yT, 0, iv, a * S.nuitK, 0.6)
			render.SetScissorRect(0, 0, 0, 0, false)
		end
		if S.souffle < 0.999 or S.tenu then
			local lw = math.Round(64 * st)
			local lx, ly = math.Round(c1 - lw / 2), yP + hP + math.Round(8 * st)
			surface.SetDrawColor(teinte(NOIR, a * 0.3, fondClair))
			surface.DrawRect(lx - 1, ly - 1, lw + 2, 3)
			surface.SetDrawColor(teinte(iv, a * 0.22, fondMonde))
			surface.DrawRect(lx, ly, lw, 1)
			local court = t < S.reposJusqua
			surface.SetDrawColor(teinte(court and T.Rouge or iv, a * 0.9, court and fondSombre or fondMonde))
			surface.DrawRect(lx + floor(lw * (1 - S.souffle) / 2), ly, floor(lw * S.souffle + 0.5), 1)
		end



		if S.photoMsg and t - S.photoMsgT < 1.2 then
			local dt2 = t - S.photoMsgT
			local fa = lisse(dt2 / 0.12) * (1 - lisse((dt2 - 0.8) / 0.4))
			local ok = S.photoMsg == TXT_PHOTO
			surface.SetFont(F.mini)
			local twM = surface.GetTextSize(S.photoMsg)
			local lM = math.Round(twM + (ok and 12 * st or 0) + 2 * mP)
			local xM, yM = math.Round(c1 - lM / 2), yP - math.Round(8 * st) - hP
			pilule(xM, yM, lM, hP, 0.42 * a * fa)
			local capM = capitales(F.mini)
			local _, hM = mesure(F.mini)
			local baseM = yM + (hP + capM) / 2
			local xt = xM + mP
			if ok then
				local eclat = 1 - lisse(dt2 / 0.5)
				point(xt + 2.5 * st, baseM - 0.3115 * hM / 1.35, 5, T.Glacier, fa * ui, (0.2 + 0.6 * eclat) * fa * ui)
				xt = xt + 12 * st
			end
			texte(S.photoMsg, F.mini, xt, baseM - hM * BASE, 0, ok and iv or gv, a * fa, 0.6)
		end


		if not S.aideDebut then S.aideDebut = t end
		local ta = t - S.aideDebut
		if ta < 6 then
			local fa = ui * (1 - lisse((ta - 4.5) / 1.5))
			local L = largeursAide(st)
			local xa, ya = cx - L.total / 2, floor(H - 38 * s)
			for i = 1, #AIDE do
				texte(AIDE[i][1], F.touche, xa, ya, 0, iv, 0.92 * fa)
				xa = xa + L[i][1] + 8 * st
				texte(AIDE[i][2], F.mini, xa, ya, 0, gv, fa)
				xa = xa + L[i][2] + 28 * st
			end
		end
	end


	local tf = t - (S.flashT or -10)
	if tf < 0.22 then
		if tf < 0.045 then
			surface.SetDrawColor(teinte(NOIR, 150 / 255, fondMonde))
		else
			surface.SetDrawColor(teinte(BLANC, 60 / 255 * (1 - (tf - 0.045) / 0.175), NOIR))
		end
		surface.DrawRect(0, 0, W, H)
	end
	cam.End2D()
end


local branche = false
local VARIABLE_3E = "simple_thirdperson_enabled"

local function eclairageNuit()
	local mode = cfg("NuitEclairage")
	if mode and mode > 0 and S.nuitK > 0.5 and forceMasque(progression()) >= 1 then
		render.SetLightingMode(mode)
		S.eclairage = true
	end
end
local function eclairageNormal()
	if S.eclairage then
		render.SetLightingMode(0)
		S.eclairage = false
	end
end

local function touche(ply, bind, presse)
	local w = enMain(ply)
	if not (w and w:GetVise()) then return end
	if string.find(bind, "invprev", 1, true) then
		if presse then J.Zoom(1) end
		return true
	end
	if string.find(bind, "invnext", 1, true) then
		if presse then J.Zoom(-1) end
		return true
	end
	if bind == "+attack" then
		if presse then demanderPhoto() end
		return true
	end
	if bind == "+reload" then
		if presse then
			S.nuitForce = not S.nuit
			if IsValid(ply) then ply:EmitSound("items/flashlight1.wav", 45, S.nuitForce and 135 or 110, 0.25, CHAN_STATIC) end
		end
		return true
	end
end


local function oublierMesures()
	S.distM, S.distTexte, S.teleRef, S.teleLisse, S.teleCand = nil, nil, nil, nil, nil
	S.acc.v, S.acc.v0, S.acc.cible = 0, 0, 0
end

local function debrancher()
	if not branche then return end
	branche = false
	S.branche = false
	hook.Remove("PostDrawEffects", "KvnTueur_Jumelles")
	hook.Remove("PostDrawHUD", "KvnTueur_Jumelles")
	hook.Remove("HUDShouldDraw", "KvnTueur_Jumelles")
	hook.Remove("PlayerBindPress", "KvnTueur_Jumelles")
	hook.Remove("PreRender", "KvnTueur_Jumelles")
	hook.Remove("PostRender", "KvnTueur_Jumelles")
	hook.Remove("PreDrawHUD", "KvnTueur_Jumelles")
	timer.Remove("KvnTueur_Jumelles")
	eclairageNormal()
	prep.vite = false
	S.cont = {}
	S.centre, S.photo, S.nuitForce, S.nuitAuto, S.nuitK, S.focusT = nil, nil, nil, nil, 0, nil
	oublierMesures()
	S.masquer, S.auxYeux = false, false
	if S.rendre3e then
		S.rendre3e = false
		RunConsoleCommand(VARIABLE_3E, "1")
	end
end

function J.Brancher()
	if branche then return end
	branche = true
	S.branche = true
	S.t = RealTime()
	S.focusT = nil
	hook.Add("PostDrawEffects", "KvnTueur_Jumelles", function() effets() end)
	hook.Add("PostDrawHUD", "KvnTueur_Jumelles", function() vue2D() end)


	hook.Add("HUDShouldDraw", "KvnTueur_Jumelles", function(nom)
		if S.masquer and nom ~= "CHudGMod" and nom ~= "CHudChat" then return false end
	end)
	hook.Add("PlayerBindPress", "KvnTueur_Jumelles", touche)
	hook.Add("PreRender", "KvnTueur_Jumelles", function() eclairageNuit() end)
	hook.Add("PreDrawHUD", "KvnTueur_Jumelles", function() eclairageNormal() end)
	hook.Add("PostRender", "KvnTueur_Jumelles", function() eclairageNormal() end)
	timer.Create("KvnTueur_Jumelles", 0.1, 0, function()
		local ply = LocalPlayer()
		local w = enMain(ply)
		local e = progression()
		local flashFini = RealTime() - (S.flashT or -10) > 0.3
		if not w or (not w:GetVise() and e <= 0 and flashFini) then debrancher() return end
		S.masquer = forceMasque(e) > 0.3

		local cv = GetConVar(VARIABLE_3E)
		if cv and w:GetVise() and cv:GetBool() then
			S.rendre3e = true
			RunConsoleCommand(VARIABLE_3E, "0")
		end
		if forceMasque(e) > 0 then releve() end
	end)


	if S.cuitN < NCUISSON then
		prep.vite = true
		J.Preparation()
	end
end

function J.Rangement(w)
	debrancher()
end

function J.Active()
	return branche and progression() >= 0.8
end

function J.Zoom(sens)

	S.cransT = RealTime()
	local z = zooms()
	local i = Clamp(S.zoomIdx + sens, 1, #z)
	if i == S.zoomIdx then return end
	S.zoomIdx = i
	S.focusT = RealTime()
	local ply = LocalPlayer()
	if IsValid(ply) then ply:EmitSound("weapons/smg1/switch_single.wav", 45, sens > 0 and 150 or 135, 0.22, CHAN_STATIC) end
end


S.branche = false
for _, nom in ipairs({ "PostDrawEffects", "PostDrawHUD", "HUDShouldDraw", "PlayerBindPress", "PreRender", "PostRender", "PreDrawHUD" }) do
	hook.Remove(nom, "KvnTueur_Jumelles")
end
hook.Remove("PreRender", "KvnTueur_JumellesPrep")
prep.actif, prep.vite = false, false
timer.Remove("KvnTueur_Jumelles")
timer.Remove("KvnTueur_JumellesPlan")
oublierMesures()

