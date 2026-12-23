-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/21-dessin.lua



































local C = KAVEN.Charte

KAVEN.Dessin = KAVEN.Dessin or {}
local D = KAVEN.Dessin

local MAT_GRADIENT = Material("gui/gradient")
local MAT_BLUR = Material("pp/blurscreen")





local MAT_UNI = CreateMaterial("kaven_uni", "UnlitGeneric", {
	["$basetexture"] = "vgui/white",
	["$vertexcolor"] = "1",
	["$vertexalpha"] = "1",
	["$translucent"] = "1",
	["$ignorez"]     = "1",
	["$nolod"]       = "1",
})

local LISSAGE = CreateClientConVar("kaven_hud_lissage", "1", true, false,
	"Anticrenelage du HUD par surechantillonnage. 0 pour le couper.")






local function horaire(p)
	local a, b, c = p[1], p[2], p[3]
	if not c then return p end
	if (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) < 0 then
		local r = {}
		for i = #p, 1, -1 do r[#r + 1] = p[i] end
		return r
	end
	return p
end











local function contour(x, y, l, h, r, segments)
	local hg, hd, bd, bg
	if istable(r) then hg, hd, bd, bg = r[1], r[2], r[3], r[4]
	else hg, hd, bd, bg = r, r, r, r end

	local borne = math.min(l / 2, h / 2)
	hg = math.Clamp(hg, 0, borne) ; hd = math.Clamp(hd, 0, borne)
	bd = math.Clamp(bd, 0, borne) ; bg = math.Clamp(bg, 0, borne)

	local p = {}

	local coins = {
		{ x + l - hd, y + hd,     -1, hd },
		{ x + l - bd, y + h - bd,  0, bd },
		{ x + bg,     y + h - bg,  1, bg },
		{ x + hg,     y + hg,      2, hg },
	}

	for _, coin in ipairs(coins) do
		local cx, cy, quart, rayon = coin[1], coin[2], coin[3], coin[4]








		local n = segments or math.Clamp(math.ceil(rayon / 2), 1, 16)
		if rayon <= 0 and not segments then n = 1 end
		for i = 0, n do
			local a = math.rad(quart * 90 + (i / n) * 90)
			p[#p + 1] = { x = cx + math.cos(a) * rayon, y = cy + math.sin(a) * rayon }
		end
	end

	return horaire(p)
end

D.Contour = contour









local TRIGO = {}
local function trigo(segments)
	local cle = segments == segments and segments or "nan"
	local t = TRIGO[cle]
	if t then return t end
	t = { c = {}, s = {}, n = 0 }
	for quart = -1, 2 do
		for i = 0, segments do
			local a = math.rad(quart * 90 + (i / segments) * 90)
			t.n = t.n + 1
			t.c[t.n], t.s[t.n] = math.cos(a), math.sin(a)
		end
	end
	TRIGO[cle] = t
	return t
end

local TAMPONS = {}
local function tampon(role, segments)
	local parRole = TAMPONS[role]
	if not parRole then parRole = {} TAMPONS[role] = parRole end
	local cle = segments == segments and segments or "nan"
	local p = parRole[cle]
	if p then return p end
	p = {}
	for i = 1, trigo(segments).n do p[i] = { x = 0, y = 0 } end
	parRole[cle] = p
	return p
end


local function contourDans(p, x, y, l, h, r, segments)
	local hg, hd, bd, bg
	if istable(r) then hg, hd, bd, bg = r[1], r[2], r[3], r[4]
	else hg, hd, bd, bg = r, r, r, r end

	local borne = math.min(l / 2, h / 2)
	hg = math.Clamp(hg, 0, borne) ; hd = math.Clamp(hd, 0, borne)
	bd = math.Clamp(bd, 0, borne) ; bg = math.Clamp(bg, 0, borne)

	local t = trigo(segments)
	local co, si = t.c, t.s
	local k = 0

	for coin = 1, 4 do
		local cx, cy, rayon
		if coin == 1 then cx, cy, rayon = x + l - hd, y + hd, hd
		elseif coin == 2 then cx, cy, rayon = x + l - bd, y + h - bd, bd
		elseif coin == 3 then cx, cy, rayon = x + bg, y + h - bg, bg
		else cx, cy, rayon = x + hg, y + hg, hg end
		for _ = 0, segments do
			k = k + 1
			local q = p[k]
			q.x, q.y = cx + co[k] * rayon, cy + si[k] * rayon
		end
	end


	local a, b, c = p[1], p[2], p[3]
	if not c then return p end
	if (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) < 0 then
		local n = #p
		for i = 1, math.floor(n / 2) do p[i], p[n + 1 - i] = p[n + 1 - i], p[i] end
	end
	return p
end


function D.Forme(points, couleur, alpha)
	if #points < 3 then return end
	draw.NoTexture()
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, alpha or couleur.a or 255)
	surface.DrawPoly(points)
end

































local LISERE = 1.4



function D.Adoucir(points, couleur, alpha)
	local n = #points
	if n < 3 then return end

	alpha = alpha or couleur.a or 255
	if alpha <= 0 then return end




	local nx, ny = {}, {}
	for i = 1, n do
		local a, b = points[i], points[i % n + 1]
		local dx, dy = b.x - a.x, b.y - a.y
		local d = math.sqrt(dx * dx + dy * dy)
		if d < 0.0001 then
			nx[i], ny[i] = 0, 0
		else
			nx[i], ny[i] = dy / d, -dx / d
		end
	end













	local ix, iy = {}, {}
	local ox, oy = {}, {}
	for i = 1, n do
		local p = (i - 2) % n + 1
		local mx, my = nx[p] + nx[i], ny[p] + ny[i]
		local d = math.sqrt(mx * mx + my * my)
		if d < 0.0001 then
			ix[i], iy[i] = points[i].x, points[i].y
			ox[i], oy[i] = points[i].x, points[i].y
		else



			local k = LISERE / (d * d)
			ix[i], iy[i] = points[i].x - mx * k, points[i].y - my * k
			ox[i], oy[i] = points[i].x + mx * k, points[i].y + my * k
		end
	end

	surface.SetMaterial(MAT_GRADIENT)
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, alpha)

	for i = 1, n do
		local j = i % n + 1








		local a, b = points[i], points[j]
		if math.abs(a.x - b.x) > 0.02 and math.abs(a.y - b.y) > 0.02 then
			surface.DrawPoly({
				{ x = ix[i], y = iy[i], u = 0, v = 0 },
				{ x = ix[j], y = iy[j], u = 0, v = 1 },
				{ x = ox[j], y = oy[j], u = 1, v = 1 },
				{ x = ox[i], y = oy[i], u = 1, v = 0 },
			})
		end
	end
end



function D.FormeLisse(points, couleur, alpha)
	D.Forme(points, couleur, alpha)
	D.Adoucir(points, couleur, alpha)
end
















local function ducote(p, ax, ay, bx, by)

	return (bx - ax) * (p.y - ay) - (by - ay) * (p.x - ax) >= 0
end

local function traverse(p, q, ax, ay, bx, by)
	local dp = (bx - ax) * (p.y - ay) - (by - ay) * (p.x - ax)
	local dq = (bx - ax) * (q.y - ay) - (by - ay) * (q.x - ax)
	local t = dp / (dp - dq)
	local n = { x = p.x + (q.x - p.x) * t, y = p.y + (q.y - p.y) * t }
	if p.u then n.u = p.u + (q.u - p.u) * t end
	if p.v then n.v = p.v + (q.v - p.v) * t end
	return n
end

function D.Couper(sujet, decoupeur)
	local sortie = sujet
	local n = #decoupeur

	for i = 1, n do
		local a, b = decoupeur[i], decoupeur[i % n + 1]
		local entree = sortie
		local m = #entree
		if m == 0 then return entree end

		sortie = {}
		for j = 1, m do
			local p, q = entree[j], entree[j % m + 1]
			local dp = ducote(p, a.x, a.y, b.x, b.y)
			local dq = ducote(q, a.x, a.y, b.x, b.y)
			if dp then sortie[#sortie + 1] = p end
			if dp ~= dq then
				sortie[#sortie + 1] = traverse(p, q, a.x, a.y, b.x, b.y)
			end
		end
	end

	return sortie
end
















function D.DecouperDebut(x, y, l, h, rayon)
	render.ClearStencil()
	render.SetStencilEnable(true)

	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)

	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(contour(x, y, l, h, rayon))
	render.OverrideColorWriteEnable(false, false)

	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end

function D.DecouperFin()
	render.SetStencilEnable(false)
end











local pile = {}

function D.Tourner(cx, cy, degres)
	local a = math.rad(degres)
	local c, s = math.cos(a), math.sin(a)

	local m = Matrix()
	m:SetField(1, 1, c)  m:SetField(1, 2, -s)
	m:SetField(2, 1, s)  m:SetField(2, 2, c)
	m:SetField(1, 4, cx - c * cx + s * cy)
	m:SetField(2, 4, cy - s * cx - c * cy)

	cam.PushModelMatrix(m)
	pile[#pile + 1] = m
end

function D.FinTourner()
	pile[#pile] = nil
	cam.PopModelMatrix()
end


function D.SansRotation(f)
	local n = #pile
	for _ = 1, n do cam.PopModelMatrix() end
	f()
	for i = 1, n do cam.PushModelMatrix(pile[i]) end
end












local FACTEUR = 4

local MATS = {}












local function materiau(rt)
	local nom = rt:GetName()
	local m = MATS[nom]
	if not m then
		m = CreateMaterial("kaven_lissage_" .. nom, "UnlitGeneric", {
			["$basetexture"] = nom,
			["$translucent"] = "1",
			["$vertexcolor"] = "1",
			["$vertexalpha"] = "1",
			["$ignorez"]     = "1",
			["$nolod"]       = "1",
		})
		MATS[nom] = m
	end
	return m
end























local DRAPEAUX = bit.bor(4, 8, 256, 512)

local function cible(nom, L, H)
	L = math.ceil(L / 128) * 128
	H = math.ceil(H / 64) * 64
	if L > 4096 or H > 2048 then return nil end

	local rt = GetRenderTargetEx("kaven_" .. nom .. "_" .. L .. "x" .. H, L, H,
		RT_SIZE_OFFSCREEN, MATERIAL_RT_DEPTH_SEPARATE,
		DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)

	if not rt then return nil end
	return rt, rt:Width(), rt:Height()
end















local epreuve = nil

local function lire(x, y)
	render.CapturePixels()
	local r, g, b, a = render.ReadPixel(x, y)
	return { r or -1, g or -1, b or -1, a or -1 }
end

local function txt(p)
	return string.format("(%d,%d,%d,%d)", p[1], p[2], p[3], p[4])
end

local function rouge(p) return p[1] > 200 and p[2] < 70 and p[4] > 200 end

local function eprouver()
	if not GetRenderTargetEx then return false, "GetRenderTargetEx absent" end
	if not render.OverrideBlend then return false, "render.OverrideBlend absent" end

	local a, la, ha = cible("epreuve_a", 128, 64)
	local b, lb, hb = cible("epreuve_b", 64, 64)
	local c, lc, hc = cible("epreuve_c", 128, 64)
	if not a or not b or not c then return false, "texture refusee" end

	local dedans, dehors, reduit, pose, fond


	render.PushRenderTarget(a)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0)
		cam.Start2D()
			render.OverrideBlend(true,
				BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
				BLEND_ONE,       BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
			draw.NoTexture()
			surface.SetDrawColor(255, 0, 0, 255)
			surface.DrawPoly({ { x = 0, y = 0 }, { x = 40, y = 0 },
			                   { x = 40, y = 40 }, { x = 0, y = 40 } })
			render.OverrideBlend(false)
			dedans, dehors = lire(20, 20), lire(100, 50)
		cam.End2D()
		render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()


	render.PushRenderTarget(b)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0)
		cam.Start2D()
			render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD,
			                           BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
			surface.SetMaterial(materiau(a))
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRectUV(0, 0, 64, 32, 0, 0, 128 / la, 64 / ha)
			render.OverrideBlend(false)
			reduit = lire(10, 10)
		cam.End2D()
		render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()


	render.PushRenderTarget(c)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 255, 255)
		cam.Start2D()
			surface.SetMaterial(materiau(b))
			surface.SetDrawColor(255, 255, 255, 255)
			render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA,
				BLENDFUNC_ADD)
			surface.DrawTexturedRectUV(0, 0, 128, 64, 0, 0, 64 / lb, 32 / hb)
			render.OverrideBlend(false)
			pose, fond = lire(20, 20), lire(110, 55)
		cam.End2D()
		render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()

	local detail = string.format(
		"tailles %dx%d %dx%d %dx%d | peint %s vide %s | reduit %s | pose %s fond %s",
		la, ha, lb, hb, lc, hc,
		txt(dedans), txt(dehors), txt(reduit), txt(pose), txt(fond))

	if not rouge(dedans) then
		return false, "la peinture n'arrive pas dans la texture — " .. detail
	end
	if dehors[4] > 60 then
		return false, "le vide de la texture n'est pas vide — " .. detail
	end
	if not rouge(reduit) then
		return false, "la reduction perd l'image — " .. detail
	end
	if pose[1] < 180 or pose[3] > 90 then
		return false, "la repose ne rend pas l'image — " .. detail
	end
	if fond[3] < 180 then
		return false, "la repose deborde sur le fond — " .. detail
	end

	return true, detail
end


local function utilisable()
	if LISSAGE:GetInt() <= 0 then return false end
	if epreuve == nil then
		local ok, detail = eprouver()
		epreuve = ok
		KAVEN.Dessin.Epreuve = detail
		if not ok then
			MsgC(C.Etincelle, "[KAVEN] lissage du HUD coupe : " .. detail .. "\n")
			MsgC(C.Etincelle, "        le HUD reste juste, mais ses bords seront crenelés.\n")
		end
	end
	return epreuve
end

KAVEN.Dessin.Utilisable = utilisable











local memoire = {}








function D.Lisser(nom, cle, x, y, l, h, marge, degres, f)
	local direct = function()
		D.Tourner(x + l / 2, y + h / 2, degres)
		f()
		D.FinTourner()
	end

	if not utilisable() then return direct() end

	local S = FACTEUR
	local lp, hp = l + marge * 2, h + marge * 2

	local L1 = math.ceil(lp * S / 2) * 2
	local H1 = math.ceil(hp * S / 2) * 2

	local rt2, A2, B2 = cible("l2_" .. nom, L1 / 2, H1 / 2)



	if not rt2 or A2 < L1 / 2 or B2 < H1 / 2 then return direct() end

	local m = memoire[nom]
	if not m or m.cle ~= cle or m.rt ~= rt2 then
		local rt1, A1, B1 = cible("l4", L1, H1)
		if not rt1 or A1 < L1 or B1 < H1 then return direct() end







		render.PushRenderTarget(rt1)
			render.OverrideAlphaWriteEnable(true, true)
			render.Clear(0, 0, 0, 0)
			cam.Start2D()
				render.OverrideBlend(true,
					BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
					BLEND_ONE,       BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)

				local mat = Matrix()
				mat:SetField(1, 1, S)  mat:SetField(2, 2, S)
				mat:SetField(1, 4, (marge - x) * S)
				mat:SetField(2, 4, (marge - y) * S)
				cam.PushModelMatrix(mat)
				f()
				cam.PopModelMatrix()

				render.OverrideBlend(false)
			cam.End2D()
			render.OverrideAlphaWriteEnable(false, false)
		render.PopRenderTarget()


		render.PushRenderTarget(rt2)
			render.OverrideAlphaWriteEnable(true, true)
			render.Clear(0, 0, 0, 0)
			cam.Start2D()
				render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD,
				                           BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
				surface.SetMaterial(materiau(rt1))
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRectUV(0, 0, L1 / 2, H1 / 2, 0, 0, L1 / A1, H1 / B1)
				render.OverrideBlend(false)
			cam.End2D()
			render.OverrideAlphaWriteEnable(false, false)
		render.PopRenderTarget()

		m = { cle = cle, rt = rt2, u = (L1 / 2) / A2, v = (H1 / 2) / B2,
		      l = L1 / S, h = H1 / S }
		memoire[nom] = m
	end




	surface.SetMaterial(materiau(m.rt))
	surface.SetDrawColor(255, 255, 255, 255)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)

	D.Tourner(x + l / 2, y + h / 2, degres)
	surface.DrawTexturedRectUV(x - marge, y - marge, m.l, m.h, 0, 0, m.u, m.v)
	D.FinTourner()

	render.OverrideBlend(false)
end


hook.Add("OnScreenSizeChanged", "kaven_lissage", function() memoire = {} end)

cvars.AddChangeCallback("kaven_hud_lissage", function()
	memoire = {}
	epreuve = nil
end, "kaven")

concommand.Add("kaven_hud", function()
	local etat, detail
	if LISSAGE:GetInt() <= 0 then
		etat, detail = "COUPE a la main", "kaven_hud_lissage 0"
	elseif epreuve == nil then
		etat, detail = "PAS ENCORE EPROUVE", "le HUD n'a pas encore ete dessine"
	elseif epreuve then
		etat, detail = "ACTIF", tostring(D.Epreuve)
	else
		etat, detail = "COUPE PAR L'EPREUVE", tostring(D.Epreuve)
	end

	MsgN("")
	MsgC(epreuve and C.Turquoise or C.Etincelle,
		"  Lissage du HUD : " .. etat)
	MsgN("")
	MsgN("  " .. detail)
	MsgN(string.format("  %d texture(s) en memoire.", table.Count(memoire)))
	MsgN("")
end)





























local MASQUES = {}
local MASQUES_ORDRE = {}
local MASQUES_MAX = 24



local function masque(l, h, rayon, bordure)
	l, h = math.ceil(l), math.ceil(h)
	if l < 1 or h < 1 then return nil end

	local cle = string.format("%d:%d:%s:%d", l, h,
		istable(rayon) and table.concat(rayon, ",") or tostring(math.Round(rayon)),
		math.Round(bordure or 0))

	local m = MASQUES[cle]
	if m ~= nil then return m or nil end




	local S = 4
	while S > 1 and (l * S > 4000 or h * S > 2000) do S = S / 2 end

	local rt = cible("masque_" .. cle, l * S, h * S)
	if not rt then
		MASQUES[cle] = false
		return nil
	end

	local A, B = rt:Width(), rt:Height()
	if A < l * S or B < h * S then
		MASQUES[cle] = false
		return nil
	end

	local function echelle(v)
		if istable(v) then
			local r = {}
			for i = 1, 4 do r[i] = v[i] * S end
			return r
		end
		return v * S
	end

	render.PushRenderTarget(rt)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0)
		cam.Start2D()


			render.OverrideBlend(true,
				BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
				BLEND_ONE,       BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)

			local seg = math.Clamp(math.ceil((istable(rayon) and rayon[1]
				or rayon) * S / 2), 4, 32)

			if bordure and bordure > 0 then

				local e = bordure * S
				D.Forme(contour(0, 0, l * S, h * S, echelle(rayon), seg), color_white)
				render.OverrideBlend(true, BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD,
					BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD)
				local ri = rayon
				if istable(rayon) then
					ri = {}
					for i = 1, 4 do ri[i] = math.max(0, rayon[i] - bordure) * S end
				else
					ri = math.max(0, rayon - bordure) * S
				end
				D.Forme(contour(e, e, l * S - e * 2, h * S - e * 2, ri, seg),
					color_white)
			else
				D.Forme(contour(0, 0, l * S, h * S, echelle(rayon), seg), color_white)
			end

			render.OverrideBlend(false)
		cam.End2D()
		render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()

	m = { rt = rt, u = l * S / A, v = h * S / B, l = l, h = h }
	MASQUES[cle] = m
	MASQUES_ORDRE[#MASQUES_ORDRE + 1] = cle

	while #MASQUES_ORDRE > MASQUES_MAX do
		MASQUES[table.remove(MASQUES_ORDRE, 1)] = nil
	end

	return m
end

local function oublierMasques()
	MASQUES, MASQUES_ORDRE = {}, {}
end





function D.Boite(x, y, l, h, rayon, couleur, alpha)
	local m = masque(l, h, rayon)
	if not m then return false end

	alpha = alpha or couleur.a or 255
	if alpha <= 0 then return true end




	surface.SetMaterial(materiau(m.rt))
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, alpha)
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA,
		BLENDFUNC_ADD)
	surface.DrawTexturedRectUV(x, y, m.l, m.h, 0, 0, m.u, m.v)
	render.OverrideBlend(false)

	return true
end


function D.BoiteContour(x, y, l, h, rayon, epaisseur, couleur, alpha)
	local m = masque(l, h, rayon, epaisseur)
	if not m then return false end

	alpha = alpha or couleur.a or 255
	if alpha <= 0 then return true end

	surface.SetMaterial(materiau(m.rt))
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, alpha)
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA,
		BLENDFUNC_ADD)
	surface.DrawTexturedRectUV(x, y, m.l, m.h, 0, 0, m.u, m.v)
	render.OverrideBlend(false)

	return true
end



















function D.OmbreDouce(rayon, x, y, l, h, decalageY, etalement, opacite)













	D.Lueur(x, y + decalageY, l, h, rayon, etalement, Color(0, 0, 0), opacite)
end

function D.OmbreDure(rayon, x, y, l, h, decalageY, couleur)
	D.Forme(contour(x, y + decalageY, l, h, rayon), couleur)
end













local function direction(angleCss)
	local a = math.rad(angleCss)
	return math.sin(a), -math.cos(a)
end



local function axe(x, y, l, h, angleCss)
	local dx, dy = direction(angleCss)
	local L = math.abs(l * dx) + math.abs(h * dy)
	if L <= 0 then return nil end

	local cx, cy = x + l / 2, y + h / 2
	return {
		sx = cx - dx * L / 2, sy = cy - dy * L / 2,
		dx = dx, dy = dy, L = L,
		px = -dy, py = dx,
		R = math.sqrt(l * l + h * h) / 2,
	}
end




local function quad(a, t0, t1)
	local ax, ay = a.sx + a.dx * t0 * a.L, a.sy + a.dy * t0 * a.L
	local bx, by = a.sx + a.dx * t1 * a.L, a.sy + a.dy * t1 * a.L
	local px, py, R = a.px, a.py, a.R

	return horaire({
		{ x = ax - px * R, y = ay - py * R, u = 0, v = 0 },
		{ x = bx - px * R, y = by - py * R, u = 1, v = 0 },
		{ x = bx + px * R, y = by + py * R, u = 1, v = 1 },
		{ x = ax + px * R, y = ay + py * R, u = 0, v = 1 },
	})
end



local function passe(forme, x, y, l, h, angleCss, t0, t1, couleur, alpha)
	local a = axe(x, y, l, h, angleCss)
	if not a then return end

	local morceau = D.Couper(quad(a, t0, t1), forme)
	if #morceau < 3 then return end

	surface.SetMaterial(MAT_GRADIENT)
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, alpha or 255)
	surface.DrawPoly(morceau)
end

D.Passe = passe



















function D.DegradeArrets(forme, x, y, l, h, angleCss, arrets)
	local a = axe(x, y, l, h, angleCss)
	if not a or #arrets == 0 or #forme < 3 then return end

	if #arrets == 1 then return D.Forme(forme, arrets[1][2]) end




	local premier, dernier = arrets[1], arrets[#arrets]

	if premier[1] > 0 then
		local z = D.Couper(forme, quad(a, -1, premier[1]))
		if #z >= 3 then D.Forme(z, premier[2]) end
	end
	if dernier[1] < 1 then
		local z = D.Couper(forme, quad(a, dernier[1], 2))
		if #z >= 3 then D.Forme(z, dernier[2]) end
	end

	for i = 1, #arrets - 1 do
		local t0, c0 = arrets[i][1], arrets[i][2]
		local t1, c1 = arrets[i + 1][1], arrets[i + 1][2]




		local zone = D.Couper(forme, quad(a,
			(i == 1 and premier[1] <= 0) and -1 or t0,
			(i == #arrets - 1 and dernier[1] >= 1) and 2 or t1))

		if #zone >= 3 then
			if t1 <= t0 then

				D.Forme(zone, c1)
			elseif c0.r == c1.r and c0.g == c1.g and c0.b == c1.b then
				if c0.a == c1.a then
					D.Forme(zone, c0)
				elseif c0.a > c1.a then
					passe(zone, x, y, l, h, angleCss,
						t0, t0 + (t1 - t0) * c0.a / (c0.a - c1.a), c0, c0.a)
				else
					passe(zone, x, y, l, h, angleCss,
						t1, t1 + (t0 - t1) * c1.a / (c1.a - c0.a), c1, c1.a)
				end
			elseif c0.a >= 250 and c1.a >= 250 then



				D.Forme(zone, c1)
				passe(zone, x, y, l, h, angleCss, t0, t1, c0, c0.a)
			else















				local ecart = math.max(math.abs(c1.r - c0.r),
					math.abs(c1.g - c0.g), math.abs(c1.b - c0.b))
				local tranches = math.Clamp(math.ceil(ecart / 3), 1, 12)

				for k = 1, tranches do
					local u0 = (k - 1) / tranches
					local u1 = k / tranches
					local um = (u0 + u1) / 2

					local mix = Color(
						c0.r + (c1.r - c0.r) * um,
						c0.g + (c1.g - c0.g) * um,
						c0.b + (c1.b - c0.b) * um)

					local a0 = c0.a + (c1.a - c0.a) * u0
					local a1 = c0.a + (c1.a - c0.a) * u1
					local s0 = t0 + (t1 - t0) * u0
					local s1 = t0 + (t1 - t0) * u1

					local bande = D.Couper(zone, quad(a, s0, s1))
					if #bande >= 3 then
						if math.abs(a0 - a1) < 0.5 then
							D.Forme(bande, mix, math.Round(a0))
						elseif a0 > a1 then
							passe(bande, x, y, l, h, angleCss,
								s0, s0 + (s1 - s0) * a0 / (a0 - a1), mix, a0)
						else
							passe(bande, x, y, l, h, angleCss,
								s1, s1 + (s0 - s1) * a1 / (a1 - a0), mix, a1)
						end
					end
				end
			end
		end
	end
end




function D.Degrade(forme, x, y, l, h, angle, clair, milieu, sombre, alpha, arret)
	D.Forme(forme, milieu, alpha)
	if clair then passe(forme, x, y, l, h, angle, 0, arret or 0.68, clair, alpha) end
	if sombre then passe(forme, x, y, l, h, angle, 1, arret or 0.68, sombre, alpha) end
end




function D.OmbreInterieureBas(forme, x, y, l, h, hauteur, couleur, opacite)
	local t = math.Clamp(1 - hauteur / h, 0, 1)
	passe(forme, x, y, l, h, 180, 1, t, couleur, math.Round(opacite * 255))
end



















local IMAGES = {}




function D.Image(chemin)
	local m = IMAGES[chemin]
	if m == nil then
		m = Material(chemin, "smooth noclamp")
		if not m or m:IsError() then m = false end
		IMAGES[chemin] = m
	end
	return m or nil
end




function D.PoserImage(chemin, x, y, l, h, couleur)
	local m = D.Image(chemin)
	if not m then return false end

	surface.SetMaterial(m)
	if couleur then
		surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	else
		surface.SetDrawColor(255, 255, 255, 255)
	end
	surface.DrawTexturedRect(x, y, l, h)
	return true
end





















function D.Halo(cx, cy, rayon, couleur, opacite, fin)
	local portee = rayon * (fin or 1)
	if portee <= 0 or opacite <= 0 then return end

	local couches = 20
	local avant = 0

	draw.NoTexture()
	local p = tampon("halo", 12)
	for i = couches, 1, -1 do
		local t = i / couches
		local r = portee * t
		local cumul = opacite * (1 - t)
		local a = (cumul - avant) / (1 - avant)
		avant = cumul

		local octets = math.Round(a * 255)
		if octets >= 1 then
			surface.SetDrawColor(couleur.r, couleur.g, couleur.b, octets)
			surface.DrawPoly(contourDans(p, cx - r, cy - r, r * 2, r * 2, r, 12))
		end
	end
end



function D.Lueur(x, y, l, h, rayon, etalement, couleur, opacite)
	if etalement <= 0 or opacite <= 0 then return end





	local couches = math.Clamp(math.ceil(etalement), 6, 24)
	local avant = 0

	draw.NoTexture()
	local p = tampon("lueur", 8)
	for i = couches, 1, -1 do
		local t = i / couches
		local g = etalement * t
		local cumul = opacite * (1 - t)
		local a = (cumul - avant) / (1 - avant)
		avant = cumul

		local octets = math.Round(a * 255)
		if octets >= 1 then
			surface.SetDrawColor(couleur.r, couleur.g, couleur.b, octets)
			surface.DrawPoly(contourDans(p, x - g, y - g, l + g * 2, h + g * 2, rayon + g, 8))
		end
	end
end









function D.Reflet(forme, x, y, l, h, degres, alpha)
	local cx, cy = x + l / 2, y + h / 2
	local a = math.rad(degres)
	local c, s = math.cos(a), math.sin(a)

	local p = {}
	local coins = { { -l / 2, -h / 2 }, { l / 2, -h / 2 },
	                { l / 2, h / 2 },   { -l / 2, h / 2 } }
	for i, k in ipairs(coins) do
		p[i] = { x = cx + k[1] * c - k[2] * s, y = cy + k[1] * s + k[2] * c }
	end

	D.Forme(D.Couper(horaire(p), forme), color_white, alpha)
end









local QUAD = {}
function D.Anneau(x, y, l, h, rayon, epaisseur, couleur, segments)
	local seg = segments or math.Clamp(math.ceil(rayon / 3), 4, 10)
	local a = contourDans(tampon("anneau_a", seg), x, y, l, h, rayon, seg)
	local b = contourDans(tampon("anneau_b", seg), x + epaisseur, y + epaisseur,
		l - epaisseur * 2, h - epaisseur * 2,
		math.max(0, rayon - epaisseur), seg)
	if #a ~= #b then return end

	draw.NoTexture()
	surface.SetDrawColor(couleur)
	local q = QUAD
	for i = 1, #a do
		local j = i % #a + 1

		local p1, p2, p3 = a[i], a[j], b[j]
		if (p2.x - p1.x) * (p3.y - p1.y) - (p2.y - p1.y) * (p3.x - p1.x) < 0 then
			q[1], q[2], q[3], q[4] = b[i], b[j], a[j], a[i]
		else
			q[1], q[2], q[3], q[4] = a[i], a[j], b[j], b[i]
		end
		surface.DrawPoly(q)
	end
end

























function D.Carte(o)
	local x, y, l, h, r = o.x, o.y, o.l, o.h, o.rayon


	if o.ombreDouce then
		D.Tourner(x + l / 2, y + h / 2, o.rotation or 0)
		D.OmbreDouce(r, x, y, l, h, o.ombreDouce[1], o.ombreDouce[2], o.ombreDouce[3])
		D.FinTourner()
	end

	D.Lisser(o.nom, o.cle, x, y, l, h, o.marge or 0, o.rotation or 0, function()
		if o.ombreDure then
			D.OmbreDure(r, x, y, l, h, o.ombreDure[1], o.ombreDure[2])
		end









		local e = o.epaisseur
		local ix, iy, il, ih = x + e, y + e, l - e * 2, h - e * 2
		local ir = math.max(0, r - e)
		local seg = math.Clamp(math.ceil(r / 3), 4, 10)
		local forme = contour(ix, iy, il, ih, ir, seg)

		if o.milieu then
			D.Degrade(forme, ix, iy, il, ih, o.angle or 145,
				o.clair, o.milieu, o.sombre, o.alpha, o.arret)
		end

		if o.reflet then
			local f = o.reflet
			D.Reflet(forme, ix + f[1], iy + f[2], f[3], f[4], f[5], f[6])
		end

		if o.voile then
			D.OmbreInterieureBas(forme, ix, iy, il, ih,
				o.voile[1], o.voile[2], o.voile[3])
		end

		if o.dedans then o.dedans(ix, iy, il, ih, forme) end

		if o.anneau then
			D.Anneau(ix, iy, il, ih, ir, o.anneau[1], o.anneau[2], seg)
		end



		D.Anneau(x, y, l, h, r, e, o.bordure, seg)
	end)
end





function D.BarreRonde(x, y, l, h, part, rail, remplissage, lueur)
	local r = h / 2
	D.Forme(contour(x, y, l, h, r), rail)



	D.Forme(contour(x, y, l, h * 0.55, r), Color(15, 42, 51, 46))

	part = math.Clamp(part, 0, 1)
	if part <= 0 then return end

	local large = math.max(h, l * part)

	if lueur then
		for i = 3, 1, -1 do
			D.Forme(contour(x - i, y - i, large + i * 2, h + i * 2, r + i),
				Color(remplissage.r, remplissage.g, remplissage.b, 20))
		end
	end

	D.Forme(contour(x, y, large, h, r), remplissage)
end










D.ETOILE16 = {
	{ 100.0, 0.0 }, { 127.6, 33.5 }, { 170.7, 29.3 }, { 166.5, 72.4 },
	{ 200.0, 100.0 }, { 166.5, 127.6 }, { 170.7, 170.7 }, { 127.6, 166.5 },
	{ 100.0, 200.0 }, { 72.4, 166.5 }, { 29.3, 170.7 }, { 33.5, 127.6 },
	{ 0.0, 100.0 }, { 33.5, 72.4 }, { 29.3, 29.3 }, { 72.4, 33.5 },
}

D.ETOILE24 = {
	{ 100.0, 0.0 }, { 120.2, 24.7 }, { 150.0, 13.4 }, { 155.2, 44.8 },
	{ 186.6, 50.0 }, { 175.3, 79.8 }, { 200.0, 100.0 }, { 175.3, 120.2 },
	{ 186.6, 150.0 }, { 155.2, 155.2 }, { 150.0, 186.6 }, { 120.2, 175.3 },
	{ 100.0, 200.0 }, { 79.8, 175.3 }, { 50.0, 186.6 }, { 44.8, 155.2 },
	{ 13.4, 150.0 }, { 24.7, 120.2 }, { 0.0, 100.0 }, { 24.7, 79.8 },
	{ 13.4, 50.0 }, { 44.8, 44.8 }, { 50.0, 13.4 }, { 79.8, 24.7 },
}

local function polygoneEtoile(cx, cy, rayon, points, degres)
	local c, s = 1, 0
	if degres and degres ~= 0 then
		local a = math.rad(degres)
		c, s = math.cos(a), math.sin(a)
	end

	local p = {}
	for i, pt in ipairs(points) do
		local dx = (pt[1] - 100) / 100 * rayon
		local dy = (pt[2] - 100) / 100 * rayon
		p[i] = { x = cx + dx * c - dy * s, y = cy + dx * s + dy * c }
	end
	return p
end

D.PolygoneEtoile = polygoneEtoile













function D.Etoile(cx, cy, rayon, remplissage, contourCouleur, demiTrait, points, degres)
	points = points or D.ETOILE16
	draw.NoTexture()

	if contourCouleur and demiTrait and demiTrait > 0 then
		surface.SetDrawColor(contourCouleur)
		for i = 0, 11 do
			local a = math.rad(i * 30)
			surface.DrawPoly(polygoneEtoile(
				cx + math.cos(a) * demiTrait,
				cy + math.sin(a) * demiTrait, rayon, points, degres))
		end
	end

	surface.SetDrawColor(remplissage)
	surface.DrawPoly(polygoneEtoile(cx, cy, rayon, points, degres))
end


































local MAILLE_X, MAILLE_Y = 32, 24

local mailles = {}






local function masqueRadial(u, v, debut)
	local r = math.sqrt(u * u + v * v) / 1.4142135623731
	if r <= debut then return 1 end
	if r >= 1 then return 0 end
	return 1 - (r - debut) / (1 - debut)
end

local function construireMaille(x, y, l, h, debut, couleur)
	if not Mesh then return nil end

	local sw, sh = ScrW(), ScrH()
	local m = Mesh()

	mesh.Begin(m, MATERIAL_TRIANGLES, MAILLE_X * MAILLE_Y * 2)

	for i = 0, MAILLE_X - 1 do
		for j = 0, MAILLE_Y - 1 do
			local s = {}
			local coins = { { i, j }, { i + 1, j }, { i + 1, j + 1 }, { i, j + 1 } }

			for k = 1, 4 do
				local fx = coins[k][1] / MAILLE_X
				local fy = coins[k][2] / MAILLE_Y
				local px, py = x + fx * l, y + fy * h
				s[k] = { px, py, px / sw, py / sh, math.Round(
					couleur.a * masqueRadial(fx * 2 - 1, fy * 2 - 1, debut)) }
			end


			for _, k in ipairs({ 1, 2, 3, 1, 3, 4 }) do
				local p = s[k]
				mesh.Position(Vector(p[1], p[2], 0))
				mesh.TexCoord(0, p[3], p[4])
				mesh.Color(couleur.r, couleur.g, couleur.b, p[5])
				mesh.AdvanceVertex()
			end
		end
	end

	mesh.End()
	return m
end












local MAILLES_MAX = 16
local mailleOrdre = {}

local function maille(cle, x, y, l, h, debut, couleur)
	local m = mailles[cle]
	if m == nil then
		m = construireMaille(x, y, l, h, debut, couleur) or false
		mailles[cle] = m
		mailleOrdre[#mailleOrdre + 1] = cle

		while #mailleOrdre > MAILLES_MAX do
			local vieille = table.remove(mailleOrdre, 1)
			if mailles[vieille] then mailles[vieille]:Destroy() end
			mailles[vieille] = nil
		end
	end
	return m or nil
end

local function oublierMailles()
	for _, m in pairs(mailles) do
		if m then m:Destroy() end
	end
	mailles = {}
	mailleOrdre = {}
end






function D.Depoli(x, y, l, h, force, teinte, debut, passes)
	debut = debut or 0.58
	passes = passes or 2



	local cle = string.format("%.0f:%.0f:%.0f:%.0f:%.3f", x, y, l, h, debut)
	local mFlou = maille("flou " .. cle, x, y, l, h, debut, color_white)
	if not mFlou then return false end

	for i = 1, passes do
		MAT_BLUR:SetFloat("$blur", (i / passes) * force)
		MAT_BLUR:Recompute()
		render.UpdateScreenEffectTexture()
		render.SetMaterial(MAT_BLUR)
		mFlou:Draw()
	end

	if teinte then
		local mTeinte = maille(
			string.format("teinte %s %.0f %.0f %.0f %.0f", cle,
				teinte.r, teinte.g, teinte.b, teinte.a),
			x, y, l, h, debut, teinte)
		if mTeinte then
			render.SetMaterial(MAT_UNI)
			mTeinte:Draw()
		end
	end

	return true
end



hook.Add("OnScreenSizeChanged", "kaven_mailles", oublierMailles)
hook.Add("OnScreenSizeChanged", "kaven_masques", oublierMasques)



function D.Flou(x, y, l, h, rayon, force)
	D.DecouperDebut(x, y, l, h, rayon or 0)

	D.SansRotation(function()
		surface.SetMaterial(MAT_BLUR)
		surface.SetDrawColor(255, 255, 255, 255)
		for i = 1, 2 do
			MAT_BLUR:SetFloat("$blur", (i / 2) * (force or 6))
			MAT_BLUR:Recompute()
			render.UpdateScreenEffectTexture()
			surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
		end
	end)

	D.DecouperFin()
end





function D.Largeur(texte, police)
	surface.SetFont(police)
	local l = surface.GetTextSize(texte)
	return l
end

function D.Taille(texte, police)
	surface.SetFont(police)
	return surface.GetTextSize(texte)
end

