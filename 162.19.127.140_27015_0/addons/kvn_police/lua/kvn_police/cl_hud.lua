-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_hud.lua














if SERVER then return end

KvnPolice = KvnPolice or {}
KvnPolice.Hud = KvnPolice.Hud or {}
local K = KvnPolice
local H = K.Hud

H.Apercu = KVN_POLICE_APERCU == true



local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end
H.Hex = hex

H.C = {
	contour = hex("07111B"),
	fondHaut = hex("1B4553"), fondBas = hex("153A46"),
	craie = hex("F4F7F3"),
	bleu = hex("3D8BFF"), bleuClair = hex("8CC8FF"), bleuPale = hex("B8DDFF"),
	piste = hex("05141B"),
	corail = hex("F06A5A"), corailClair = hex("FF9F8F"), corailPale = hex("FFE3DF"),
	jaune = hex("FFD166"),
	lagon = hex("7FE8DC"),
	orange = hex("FF9F43"),
	vert = hex("9BE15D"),
	objet = hex("0B2229"),
	encreTouche = hex("0F2A33"), ombreTouche = hex("8FA3A6"),
	ombreDouce = Color(6, 24, 30, 255),
}


local teintes = {}
function H.A(c, a)
	a = math.floor(math.Clamp(a, 0, 255) + 0.5)
	local t = teintes[c]
	if not t then t = {} teintes[c] = t end
	local r = t[a]
	if not r then r = Color(c.r, c.g, c.b, a) t[a] = r end
	return r
end


local hexMemo = {}
function H.Couleur(s)
	local c = hexMemo[s]
	if not c then c = hex(s) hexMemo[s] = c end
	return c
end



H.k, H.W, H.Hh = 1, 1920, 1080
local function mesurerEcran()
	H.W, H.Hh = ScrW(), ScrH()
	H.k = math.min(H.W / 1920, H.Hh / 1080)
end
mesurerEcran()




local tampons, inverses = {}, {}
local function tampon(n)
	local b = tampons[n]
	if not b then
		b = {}
		for i = 1, n do b[i] = { x = 0, y = 0 } end
		tampons[n] = b
	end
	return b
end


local function poser(b, n, c)
	local a = 0
	for i = 1, n do
		local p, q = b[i], b[i % n + 1]
		a = a + (p.x * q.y - q.x * p.y)
	end
	if a < 0 then
		local r = inverses[n]
		if not r then
			r = {}
			for i = 1, n do r[i] = { x = 0, y = 0 } end
			inverses[n] = r
		end
		for i = 1, n do
			local s = b[n - i + 1]
			r[i].x, r[i].y = s.x, s.y
		end
		b = r
	end
	surface.SetDrawColor(c.r, c.g, c.b, c.a)
	draw.NoTexture()
	surface.DrawPoly(b)
end
H.PoserPoly = poser


function H.PolyPlat(plat, ox, oy, sx, sy, c)
	local n = #plat / 2
	local b = tampon(n)
	for i = 1, n do
		b[i].x = ox + plat[i * 2 - 1] * sx
		b[i].y = oy + plat[i * 2] * sy
	end
	poser(b, n, c)
end


function H.TrianglesPlat(plat, ox, oy, sx, sy, c)
	local b = tampon(3)
	for i = 1, #plat, 6 do
		b[1].x, b[1].y = ox + plat[i] * sx, oy + plat[i + 1] * sy
		b[2].x, b[2].y = ox + plat[i + 2] * sx, oy + plat[i + 3] * sy
		b[3].x, b[3].y = ox + plat[i + 4] * sx, oy + plat[i + 5] * sy
		poser(b, 3, c)
	end
end


local anneaux = {}
local function anneau(n)
	local a = anneaux[n]
	if not a then
		a = {}
		for i = 0, n - 1 do
			local t = i / n * math.pi * 2
			a[i + 1] = { math.cos(t), math.sin(t) }
		end
		anneaux[n] = a
	end
	return a
end

function H.Cercle(cx, cy, r, c)
	if r <= 0 then return end
	local n = math.Clamp(math.ceil(r * 1.2), 16, 96)
	local a = anneau(n)
	local b = tampon(n)
	for i = 1, n do
		b[i].x, b[i].y = cx + a[i][1] * r, cy + a[i][2] * r
	end
	poser(b, n, c)
end


local coins = {}
local function coin(n)
	local t = coins[n]
	if not t then
		t = {}
		for j = 0, n do
			local ang = j / n * math.pi / 2
			t[j + 1] = { math.cos(ang), math.sin(ang) }
		end
		coins[n] = t
	end
	return t
end

function H.Boite(x, y, w, h, r, c)
	if w <= 0 or h <= 0 then return end
	r = math.max(0, math.min(r, w / 2, h / 2))
	if r < 0.5 then
		local b = tampon(4)
		b[1].x, b[1].y = x, y
		b[2].x, b[2].y = x + w, y
		b[3].x, b[3].y = x + w, y + h
		b[4].x, b[4].y = x, y + h
		poser(b, 4, c)
		return
	end
	local seg = math.Clamp(math.ceil(r / 2.5), 3, 16)
	local t = coin(seg)
	local n = 4 * (seg + 1)
	local b = tampon(n)
	local i = 0

	for j = 1, seg + 1 do i = i + 1 b[i].x, b[i].y = x + w - r + t[j][2] * r, y + r - t[j][1] * r end
	for j = 1, seg + 1 do i = i + 1 b[i].x, b[i].y = x + w - r + t[j][1] * r, y + h - r + t[j][2] * r end
	for j = 1, seg + 1 do i = i + 1 b[i].x, b[i].y = x + r - t[j][2] * r, y + h - r + t[j][1] * r end
	for j = 1, seg + 1 do i = i + 1 b[i].x, b[i].y = x + r - t[j][1] * r, y + r - t[j][2] * r end
	poser(b, n, c)
end


function H.BoiteHaut(x, y, w, h, r, c)
	r = math.max(0, math.min(r, w / 2, h))
	local seg = math.Clamp(math.ceil(r / 2.5), 3, 16)
	local t = coin(seg)
	local n = 2 * (seg + 1) + 2
	local b = tampon(n)
	local i = 0
	for j = 1, seg + 1 do i = i + 1 b[i].x, b[i].y = x + w - r + t[j][2] * r, y + r - t[j][1] * r end
	i = i + 1 b[i].x, b[i].y = x + w, y + h
	i = i + 1 b[i].x, b[i].y = x, y + h
	for j = 1, seg + 1 do i = i + 1 b[i].x, b[i].y = x + r - t[j][1] * r, y + r - t[j][2] * r end
	poser(b, n, c)
end



function H.BoiteDegrade(x, y, w, h, r, c1, c2)
	if w <= 0 or h <= 0 then return end
	if H.Apercu and FAUX and FAUX.degrade then FAUX.degrade(x, y, w, h, r, c1, c2) return end
	x, y, w, h = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5)
	r = math.max(0, math.min(r, w / 2, h / 2))
	draw.NoTexture()
	local yy = 0
	while yy < h do
		local haut, bas = yy + 0.5, h - yy - 0.5
		local pas, retrait = 1, 0
		if haut < r then
			local d = r - haut
			retrait = r - math.sqrt(math.max(0, r * r - d * d))
		elseif bas < r then
			local d = r - bas
			retrait = r - math.sqrt(math.max(0, r * r - d * d))
		else
			pas = math.max(1, math.min(4, math.floor(h - r - yy)))
		end
		local t = (yy + pas / 2) / h
		surface.SetDrawColor(Lerp(t, c1.r, c2.r), Lerp(t, c1.g, c2.g), Lerp(t, c1.b, c2.b), Lerp(t, c1.a, c2.a))
		local rx = math.floor(retrait + 0.5)
		surface.DrawRect(x + rx, y + yy, w - rx * 2, pas)
		yy = yy + pas
	end
end


function H.RectDegrade(x, y, w, h, c1, c2)
	if w <= 0 or h <= 0 then return end
	if H.Apercu and FAUX and FAUX.degrade then FAUX.degrade(x, y, w, h, 0, c1, c2) return end
	x, y, w, h = math.floor(x + 0.5), math.floor(y + 0.5), math.max(1, math.floor(w + 0.5)), math.floor(h + 0.5)
	draw.NoTexture()
	for yy = 0, h - 1 do
		local t = (yy + 0.5) / h
		surface.SetDrawColor(Lerp(t, c1.r, c2.r), Lerp(t, c1.g, c2.g), Lerp(t, c1.b, c2.b), Lerp(t, c1.a, c2.a))
		surface.DrawRect(x, y + yy, w, 1)
	end
end


function H.OmbreDouce(x, y, w, h, r, dy, flou, alpha)
	local couches = 6
	local a = 1 - (1 - alpha) ^ (1 / couches)
	local c = H.A(H.C.ombreDouce, 255 * a)
	for i = couches, 1, -1 do
		local e = flou * (i / couches) - flou / 2
		H.Boite(x - e, y + dy - e, w + 2 * e, h + 2 * e, math.max(0, r + e), c)
	end
end



function H.FondCarte(x, y, w, h, u, st)
	local r = (st.r or 16) * u
	local b = (st.contour or 3) * u
	x, y, w, h = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5)
	if st.douceA and st.douceA > 0 then
		H.OmbreDouce(x, y, w, h, r, (st.douceY or 12) * u, (st.douceFlou or 26) * u, st.douceA)
	end
	if st.ombre and st.ombre > 0 then
		H.Boite(x, y + st.ombre * u, w, h, r, H.C.contour)
	end
	H.Boite(x, y, w, h, r, st.bord or H.C.contour)
	H.BoiteDegrade(x + b, y + b, w - 2 * b, h - 2 * b, math.max(0, r - b), st.haut or H.C.fondHaut, st.bas or H.C.fondBas)
end





function H.Icone(nom, x, y, w, h, couleur, rot)
	local f = H.Icones and H.Icones[nom]
	if not f then return end
	local s = math.min(w / f.w, h / f.h)
	local ox, oy = x + (w - f.w * s) / 2, y + (h - f.h * s) / 2
	if rot and rot ~= 0 then

		local cx, cy = x + w / 2, y + h / 2
		local ca, sa = math.cos(math.rad(rot)), math.sin(math.rad(rot))
		for _, calque in ipairs(f) do
			local c = calque.c and H.Couleur(calque.c) or couleur
			if couleur and couleur.a < 255 and calque.c then c = H.A(c, couleur.a) end
			local src = calque.p or calque.t
			local n = #src / 2
			local plat = H.TamponPlat(n * 2)
			for i = 1, n do
				local px, py = ox + src[i * 2 - 1] * s - cx, oy + src[i * 2] * s - cy
				plat[i * 2 - 1], plat[i * 2] = cx + px * ca - py * sa, cy + px * sa + py * ca
			end
			if calque.p then H.PolyPlat(plat, 0, 0, 1, 1, c) else H.TrianglesPlat(plat, 0, 0, 1, 1, c) end
		end
		return
	end
	for _, calque in ipairs(f) do
		local c = calque.c and H.Couleur(calque.c) or couleur
		if couleur and couleur.a < 255 and calque.c then c = H.A(c, couleur.a) end
		if calque.p then H.PolyPlat(calque.p, ox, oy, s, s, c) else H.TrianglesPlat(calque.t, ox, oy, s, s, c) end
	end
end

local plats = {}
function H.TamponPlat(n)
	local t = plats[n]
	if not t then t = {} for i = 1, n do t[i] = 0 end plats[n] = t end
	return t
end


function H.Epaulette(g, x, y, w, h, trait, alpha)
	local E = H.Epaulettes
	if not E then return end
	local s = math.min(w / E.w, h / E.h)
	local ox, oy = x + (w - E.w * s) / 2, y + (h - E.h * s) / 2
	local corps = E.corps[trait or 30] or E.corps[30]
	local a = alpha and alpha < 1 and 255 * alpha or nil
	local function col(hx) local c = H.Couleur(hx) return a and H.A(c, a) or c end
	H.PolyPlat(corps.ext, ox, oy, s, s, col(E.contour))
	H.PolyPlat(corps.int, ox, oy, s, s, col(E.fond))
	for _, calque in ipairs(E.grades[g] or E.grades[1]) do
		local c = col(calque.c or "F4F7F3")
		if calque.p then H.PolyPlat(calque.p, ox, oy, s, s, c) else H.TrianglesPlat(calque.t, ox, oy, s, s, c) end
	end
end



local E = "\194\160"


function H.Largeur(texte, style, css)
	if style == "titre" then texte = string.gsub(texte, E, " ") end
	surface.SetFont(H.Police(style, css * 4))
	local w = surface.GetTextSize(texte)
	return w / 4
end


function H.LargeurEspacee(texte, style, css, em)
	local l = H.Lettres(texte)
	surface.SetFont(H.Police(style, css * 4))
	local w = 0
	for i, c in ipairs(l) do
		w = w + surface.GetTextSize(c)
	end
	return w / 4 + (#l - 1) * em * css
end


function H.Texte(texte, style, css, x, base, c, align, u)
	if texte == nil or texte == "" then return 0 end
	if style == "titre" then texte = string.gsub(texte, E, " ") end
	local nom = H.Police(style, css * u)
	local m = H.Metrique(nom)
	surface.SetFont(nom)
	local w = surface.GetTextSize(texte)
	if align == 1 then x = x - w / 2 elseif align == 2 then x = x - w end
	surface.SetTextColor(c.r, c.g, c.b, c.a)
	surface.SetTextPos(math.floor(x + 0.5), math.floor(base - m.asc + 0.5))
	surface.DrawText(texte)
	return w
end


function H.TexteEspace(texte, style, css, x, base, c, em, u, align)
	local l = H.Lettres(texte)
	local nom = H.Police(style, css * u)
	local m = H.Metrique(nom)
	surface.SetFont(nom)
	local esp = em * css * u
	if align == 1 or align == 2 then
		local w = 0
		for i, ch in ipairs(l) do w = w + surface.GetTextSize(ch) + (i < #l and esp or 0) end
		x = align == 1 and x - w / 2 or x - w
	end
	surface.SetTextColor(c.r, c.g, c.b, c.a)
	local y = math.floor(base - m.asc + 0.5)
	for _, ch in ipairs(l) do
		surface.SetTextPos(math.floor(x + 0.5), y)
		surface.DrawText(ch)
		x = x + surface.GetTextSize(ch) + esp
	end
end


local coupes, nCoupes = {}, 0
function H.Couper(texte, style, css, largeur)
	local cle = texte .. "\1" .. style .. "\1" .. css .. "\1" .. largeur
	local r = coupes[cle]
	if r then return r end
	r = {}
	local ligne = ""
	for mot in string.gmatch(texte, "[^ ]+") do
		local essai = ligne == "" and mot or (ligne .. " " .. mot)
		if ligne ~= "" and H.Largeur(essai, style, css) > largeur then
			r[#r + 1] = ligne
			ligne = mot
		else
			ligne = essai
		end
	end
	if ligne ~= "" then r[#r + 1] = ligne end
	if #r == 0 then r[1] = "" end
	if nCoupes > 300 then coupes, nCoupes = {}, 0 end
	coupes[cle], nCoupes = r, nCoupes + 1
	return r
end


function H.Tronquer(texte, style, css, largeur)
	if H.Largeur(texte, style, css) <= largeur then return texte end
	local l = H.Lettres(texte)
	for n = #l - 1, 1, -1 do
		local t = string.TrimRight(table.concat(l, "", 1, n)) .. "…"
		if H.Largeur(t, style, css) <= largeur then return t end
	end
	return "…"
end


function H.Limiter(lignes, max, style, css, largeur)
	if #lignes <= max then return lignes end
	local r = {}
	for i = 1, max do r[i] = lignes[i] end
	r[max] = H.Tronquer(r[max] .. " " .. (lignes[max + 1] or ""), style, css, largeur)
	if not string.find(r[max], "…", 1, true) then r[max] = H.Tronquer(r[max] .. "…", style, css, largeur) end
	return r
end


function H.Citation(texte)
	return "«" .. E .. string.Trim(tostring(texte or "")) .. E .. "»"
end




local NOMS_TOUCHES = { MOUSE_LEFT = "Clic gauche", MOUSE_RIGHT = "Clic droit", MOUSE_MIDDLE = "Clic molette",
	MOUSE_4 = "Souris 4", MOUSE_5 = "Souris 5" }
function H.NomTouche(code)
	code = tonumber(code)
	if not code then return "?" end
	for nom, lib in pairs(NOMS_TOUCHES) do
		if _G[nom] == code then return lib end
	end
	local n = input.GetKeyName(code)
	if not n or n == "" then return "?" end
	n = string.upper(n)
	if n == "SPACE" then return "Espace" elseif n == "SHIFT" then return "Maj" elseif n == "CTRL" then return "Ctrl" end
	return n
end


function H.ToucheDe(commande, repli)
	local t = input.LookupBinding(commande, true)
	return t and string.upper(t) or repli
end



function H.LargeurTouche(t, css)
	return math.max(32, H.Largeur(t, "titre", css or 14) + 16)
end
function H.DessinerTouche(t, x, y, u, css, alpha)
	css = css or 14
	local w = H.LargeurTouche(t, css)
	local a = alpha and 255 * alpha or 255
	H.Boite(x, y + 3 * u, w * u, 28 * u, 8 * u, H.A(H.C.ombreTouche, a))
	H.Boite(x, y, w * u, 28 * u, 8 * u, H.A(H.C.craie, a))
	H.Texte(t, "titre", css, x + w * u / 2, y + H.LigneDeBase("titre", css, 28) * u, H.A(H.C.encreTouche, a), 1, u)
	return w
end




local HI = 2048
local rtHi
local cibles, materiaux = {}, {}
local function materiau(rt)
	local nom = rt:GetName()
	local m = materiaux[nom]
	if not m then
		m = CreateMaterial(nom .. "_mat", "UnlitGeneric", {
			["$basetexture"] = nom, ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
			["$ignorez"] = "1", ["$nolod"] = "1" })
		materiaux[nom] = m
	end
	return m
end
local function cible(nom, w, h)
	w, h = math.ceil(w / 64) * 64, math.ceil(h / 64) * 64
	local cle = nom .. "_" .. w .. "x" .. h
	local rt = cibles[cle]
	if not rt then
		rt = GetRenderTargetEx("kvn_police_" .. cle, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
			bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
		cibles[cle] = rt
	end
	return rt
end

local sprites = {}
H.Sprites = sprites

function H.ViderSprites()
	for _, sp in pairs(sprites) do sp.cle = nil end
end

local function rendre(sp)
	local k = H.k
	local mw = sp.lw + sp.mg[1] + sp.mg[3]
	local mh = sp.lh + sp.mg[2] + sp.mg[4]
	local F = 4
	while F > 1 and (mw * k * F > HI or mh * k * F > HI) do F = F / 2 end
	local rw, rh = math.ceil(mw * k * F), math.ceil(mh * k * F)
	local lw, lh = rw, rh
	if F >= 2 then lw, lh = math.ceil(rw / 2), math.ceil(rh / 2) end

	local lo = sp.rt
	if not lo or lo:Width() < lw or lo:Height() < lh then
		lo = cible(sp.nom, math.max(lw, sp.rt and sp.rt:Width() or 0), math.max(lh, sp.rt and sp.rt:Height() or 0))
	end
	rtHi = rtHi or GetRenderTargetEx("kvn_police_hud_hi", HI, HI, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
	local source = F >= 2 and rtHi or lo
	local clip = DisableClipping(true)
	render.PushRenderTarget(source)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	local ok, err = pcall(sp.fn, sp.mg[1] * k * F, sp.mg[2] * k * F, k * F, sp.donnees)
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
	if F >= 2 then
		render.PushRenderTarget(lo)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0)
		cam.Start2D()
		render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		surface.SetMaterial(materiau(rtHi))
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRectUV(0, 0, lw, lh, 0, 0, rw / HI, rh / HI)
		render.OverrideBlend(false)
		cam.End2D()
		render.OverrideAlphaWriteEnable(false, false)
		render.PopRenderTarget()
	end
	DisableClipping(clip)
	sp.rt, sp.mat = lo, materiau(lo)
	sp.pw, sp.ph = rw / F, rh / F
	sp.u1, sp.v1 = lw / lo:Width(), lh / lo:Height()
	sp.ox, sp.oy = sp.mg[1] * k, sp.mg[2] * k
	if not ok then
		sp.erreur = err
		if (H.DerniereErreur or 0) < RealTime() - 10 then
			H.DerniereErreur = RealTime()
			ErrorNoHalt("[Kaven Police] dessin de « " .. tostring(sp.nom) .. " » : " .. tostring(err) .. "\n")
		end
	end
end




function H.Sprite(nom, cle, cle2, lw, lh, mg, fn, donnees)
	local sp = sprites[nom]
	if not sp then
		sp = { nom = nom }
		sprites[nom] = sp
	end
	sp.fn, sp.donnees, sp.lw, sp.lh, sp.mg = fn, donnees, lw, lh, mg
	if H.Apercu then return sp end
	if sp.cle ~= cle or sp.cle2 ~= cle2 or sp.k ~= H.k then
		sp.cle, sp.cle2, sp.k = cle, cle2, H.k
		rendre(sp)
	end
	return sp
end


function H.Poser(sp, x, y, alpha)
	alpha = alpha or 1
	if alpha <= 0.004 then return end
	if H.Apercu then
		surface.SetAlphaMultiplier(alpha)
		sp.fn(x, y, H.k, sp.donnees)
		surface.SetAlphaMultiplier(1)
		return
	end
	if not sp.mat then return end
	local a = math.floor(255 * alpha + 0.5)
	surface.SetMaterial(sp.mat)
	surface.SetDrawColor(a, a, a, a)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	surface.DrawTexturedRectUV(math.floor(x - sp.ox + 0.5), math.floor(y - sp.oy + 0.5), sp.pw, sp.ph, 0, 0, sp.u1, sp.v1)
	render.OverrideBlend(false)
end


local mRot, vRot, aRot = Matrix(), Vector(0, 0, 0), Angle(0, 0, 0)
function H.PoserTourne(sp, x, y, alpha, cx, cy, degres)
	if H.Apercu then

		H.Poser(sp, x, y, alpha)
		return
	end
	mRot:Identity()
	vRot:SetUnpacked(cx, cy, 0)
	mRot:Translate(vRot)
	aRot:SetUnpacked(0, degres, 0)
	mRot:Rotate(aRot)
	vRot:SetUnpacked(-cx, -cy, 0)
	mRot:Translate(vRot)
	cam.PushModelMatrix(mRot, true)
	H.Poser(sp, x, y, alpha)
	cam.PopModelMatrix()
end



function H.Sortie(t) t = math.Clamp(t, 0, 1) t = 1 - t return 1 - t * t * t end
function H.Rebond(t) t = math.Clamp(t, 0, 1) - 1 return 1 + 2.2 * t * t * t + 1.2 * t * t end


function H.Vers(actuel, cible, vitesse, dt)
	return actuel + (cible - actuel) * (1 - math.exp(-vitesse * dt))
end



local cvDrawHud = GetConVar("cl_drawhud")


function H.MenuOuvert()
	if gui.IsGameUIVisible() then return true end
	if K.PageOuverte then
		local ok, v = pcall(K.PageOuverte)
		if ok and v then return true end
	end
	local KV = KAVEN
	if KV then
		if KV.F4 and IsValid(KV.F4.Panel) and KV.F4.Panel:IsVisible() then return true end
		if KV.Tab and KV.Tab.Visible then return true end
		if KV.MenuC and KV.MenuC.Visible then return true end
	end
	if KvnTel and KvnTel.Etat and KvnTel.Etat.leve then return true end
	return false
end

function H.Visible()
	if H.Apercu then return true end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	if cvDrawHud and not cvDrawHud:GetBool() then return false end
	if H.MenuOuvert() then return false end
	local w = p:GetActiveWeapon()
	if IsValid(w) and w:GetClass() == "gmod_camera" then return false end
	if hook.Run("HUDShouldDraw", "KvnPolice") == false then return false end
	return true
end






function H.SeulMenuC()
	if H.Apercu then return false end
	local KV = KAVEN
	if not (KV and KV.MenuC and KV.MenuC.Visible) then return false end
	if gui.IsGameUIVisible() then return false end
	if K.PageOuverte then
		local ok, v = pcall(K.PageOuverte)
		if ok and v then return false end
	end
	if KV.F4 and IsValid(KV.F4.Panel) and KV.F4.Panel:IsVisible() then return false end
	if KV.Tab and KV.Tab.Visible then return false end
	if KvnTel and KvnTel.Etat and KvnTel.Etat.leve then return false end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	if cvDrawHud and not cvDrawHud:GetBool() then return false end
	return true
end

local couches = {}


function H.Couche(nom, ordre, fn, opts)
	for i, c in ipairs(couches) do
		if c.nom == nom then table.remove(couches, i) break end
	end
	couches[#couches + 1] = { nom = nom, ordre = ordre, fn = fn, sousMenuC = istable(opts) and opts.sousMenuC == true }
	table.sort(couches, function(a, b) return a.ordre < b.ordre end)
end

local dernier = RealTime()
local erreurs = {}
function H.Dessiner()
	local maintenant = RealTime()
	local dt = math.Clamp(maintenant - dernier, 0, 0.1)
	dernier = maintenant
	if H.W ~= ScrW() or H.Hh ~= ScrH() then mesurerEcran() end
	H.Maintenant = maintenant
	local visible = H.Visible()
	H.EstVisible = visible
	local menuC = not visible and H.SeulMenuC()
	H.SousMenuC = menuC
	if not visible and not menuC then return end
	if not H.Apercu then
		render.PushFilterMag(TEXFILTER.LINEAR)
		render.PushFilterMin(TEXFILTER.LINEAR)
	end
	for _, c in ipairs(couches) do
		if visible or c.sousMenuC then
			local ok, err = pcall(c.fn, maintenant, dt)
			if not ok and (erreurs[c.nom] or 0) < maintenant - 10 then
				erreurs[c.nom] = maintenant
				ErrorNoHalt("[Kaven Police] HUD (" .. c.nom .. ") : " .. tostring(err) .. "\n")
			end
		end
	end
	if not H.Apercu then
		render.PopFilterMin()
		render.PopFilterMag()
	end
end

hook.Add("HUDPaint", "KvnPolice_HUD", function() H.Dessiner() end)










K.CommandeMenu = "gm_showteam"


function K.ToucheMenuNom()
	local t = input.LookupBinding(K.CommandeMenu, true)
	return t and string.upper(t) or "F2"
end


function K.ToucheMenuCode()
	local t = input.LookupBinding(K.CommandeMenu, true)
	local code = t and input.GetKeyCode and input.GetKeyCode(t)
	if isnumber(code) and code > 0 then return code end
	return KEY_F2
end


function K.EstToucheMenu(bind)
	return isstring(bind) and string.find(string.lower(bind), K.CommandeMenu, 1, true) ~= nil
end



function K.ToucheMenuPourPorte()
	local p = LocalPlayer()
	if not IsValid(p) then return false end
	local tr = p:GetEyeTrace()
	local ent = tr and tr.Entity
	if not IsValid(ent) or ent:IsVehicle() or not ent.isKeysOwnable or not ent:isKeysOwnable() then return false end
	if tr.HitPos:DistToSqr(p:EyePos()) > 40000 then return false end
	if ent:isKeysOwned() then
		return ent:isKeysOwnedBy(p) == true or ent:isKeysAllowedToOwn(p) == true
	end
	if ent:getKeysNonOwnable() or ent:getKeysDoorGroup() then return false end
	local equipes = ent:getKeysDoorTeams()
	if equipes and next(equipes) then return false end
	return true
end


function H.ActionMenu()
	if H.PrendreAppel and H.PrendreAppel() then return true end
	if K.OuvrirMenu then
		local ok, err = pcall(K.OuvrirMenu)
		if not ok then ErrorNoHalt("[Kaven Police] menu : " .. tostring(err) .. "\n") end
	else
		H.Envoyer("F3", {})
	end
	return true
end


hook.Add("PlayerBindPress", "KvnPolice_Menu", function(ply, bind, presse)
	if not presse or not K.EstToucheMenu(bind) then return end
	if not H.EnService or not H.EnService() then return end
	if not IsValid(ply) or not ply:Alive() then return end
	if K.ToucheMenuPourPorte() then return end
	if H.ActionMenu() then return true end
end)

