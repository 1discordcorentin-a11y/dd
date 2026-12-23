-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_kvn_dessin.lua















local FW = ForestWorks

FW.D = FW.D or {}
local D = FW.D




local function decS(x)
	x = x / 255
	return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
end

local LUT, LIN = {}, {}
for i = 0, 255 do
	LUT[i] = math.Clamp(math.Round(255 * decS(i) ^ (1 / 2.2)), 0, 255)
	LIN[i] = decS(i)
end
D.LUT = LUT


D.FOND = Color(10, 31, 38)

local alphas = setmetatable({}, { __mode = "k" })
local COMPOSANTES = { { "r", 0.2126 }, { "g", 0.7152 }, { "b", 0.0722 } }


function D.AlphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end

	f = f or D.FOND

	local parC = alphas[c]
	if not parC then parC = {} alphas[c] = parC end

	local parF = parC[f]
	if not parF then parF = {} parC[f] = parF end

	local cle = math.floor(a * 255 + 0.5)
	local v = parF[cle]
	if v then return v end

	local num, den = 0, 0

	for _, k in ipairs(COMPOSANTES) do
		local vc = math.Clamp(math.floor((c[k[1]] or 0) + 0.5), 0, 255)
		local vf = math.Clamp(math.floor((f[k[1]] or 0) + 0.5), 0, 255)
		local lc, lf = LIN[vc], LIN[vf]
		local lr = decS(a * vc + (1 - a) * vf)

		if math.abs(lc - lf) > 1e-5 then
			num = num + k[2] * (lr - lf)
			den = den + k[2] * (lc - lf)
		end
	end

	v = den ~= 0 and math.Clamp(num / den, 0, 1) or a
	parF[cle] = v

	return v
end


D.Fondu = 1



local function L(v)
	return LUT[v] or LUT[math.Clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 255)]
end


function D.Couleur(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetDrawColor(L(c.r), L(c.g), L(c.b), al * 255)
end

function D.CouleurTexte(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetTextColor(L(c.r), L(c.g), L(c.b), al * 255)
end




D.NUIT = Color(11, 26, 32)
D.ENCRE = Color(15, 42, 51)
D.ENCRE0 = Color(6, 24, 30)
D.PROFOND = Color(10, 31, 38)
D.ARDOISE = Color(22, 60, 72)
D.PISTE = Color(27, 61, 72)
D.CRAIE = Color(244, 247, 243)
D.SARCELLE = Color(34, 201, 190)
D.MENTHE = Color(127, 232, 220)
D.OR = Color(255, 209, 102)
D.CORAIL = Color(240, 106, 90)
D.VALIDE = Color(155, 225, 93)
D.ATTENTE = Color(255, 159, 67)
D.AZUR = Color(78, 168, 240)

D.AUBIER = Color(226, 176, 118)
D.BLANC = Color(255, 255, 255)


D.T1, D.T2, D.T3 = 255, 176, 140




function D.Echelle()
	D.k = math.min(ScrW() / 1920, ScrH() / 1080)
end

D.Echelle()




local MAT = {}

function D.Mat(nom)
	local m = MAT[nom]
	if m == nil then
		m = Material("forestworks/kvn/" .. nom .. ".png", "smooth")
		if not m or m:IsError() then m = false end
		MAT[nom] = m
	end

	return m
end




local floor = math.floor

local function px(v) return floor(v + 0.5) end


local XS, YS, US, VS = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }


local function neuf(m, x, y, w, h, c, u)
	surface.SetMaterial(m)

	XS[1], XS[2], XS[3], XS[4] = px(x), px(x + c), px(x + w - c), px(x + w)
	YS[1], YS[2], YS[3], YS[4] = px(y), px(y + c), px(y + h - c), px(y + h)
	US[2], US[3] = u, 1 - u
	VS[2], VS[3] = u, 1 - u

	for i = 1, 3 do
		local x0, x1 = XS[i], XS[i + 1]

		if x1 > x0 then
			for j = 1, 3 do
				local y0, y1 = YS[j], YS[j + 1]

				if y1 > y0 then surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, US[i], VS[j], US[i + 1], VS[j + 1]) end
			end
		end
	end
end

local REPLI = Color(0, 0, 0)


function D.Boite(x, y, w, h, r, c, a, f)
	if w <= 0 or h <= 0 then return end

	r = math.min(r or 0, w / 2, h / 2)
	D.Couleur(c, a, f)

	local m = D.Mat("disque")

	if r < 1 or not m then
		if r >= 1 then

			local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
			REPLI.r, REPLI.g, REPLI.b, REPLI.a = L(c.r), L(c.g), L(c.b), al * 255
			draw.RoundedBox(px(r), px(x), px(y), px(w), px(h), REPLI)
			return
		end

		surface.DrawRect(px(x), px(y), px(x + w) - px(x), px(y + h) - px(y))
		return
	end

	neuf(m, x, y, w, h, r, 0.5)
end

local FILETS = { 12, 16, 22 }



function D.Filet(x, y, w, h, r, c, a, f)
	if w <= 0 or h <= 0 then return end

	local voulu = r / math.max(0.01, D.k)
	local best = 12
	for _, v in ipairs(FILETS) do
		if math.abs(v - voulu) < math.abs(best - voulu) then best = v end
	end

	local m = D.Mat("filet_" .. best)
	if not m then return end

	D.Couleur(c, a, f)


	neuf(m, x, y, w, h, math.min(r, w / 2, h / 2), best * 2 / 128)
end


local OMBRES = {
	carte = { "ombre_carte", 34, 128, 18, 4 },
	fenetre = { "ombre_fenetre", 66, 256, 44, 14 },
}

function D.Ombre(x, y, w, h, genre, a)
	local o = OMBRES[genre] or OMBRES.carte
	local m = D.Mat(o[1])
	if not m then return end

	local k = D.k
	local marge, coin = o[4] * k, o[2] * k

	surface.SetDrawColor(LUT[D.ENCRE0.r], LUT[D.ENCRE0.g], LUT[D.ENCRE0.b], math.Clamp((a or 160) * D.Fondu, 0, 255))
	neuf(m, x - marge, y - marge + o[5] * k, w + marge * 2, h + marge * 2, coin, o[2] / o[3])
end


function D.Lumiere(cx, cy, rx, ry, c, a)
	local m = D.Mat("lumiere")
	if not m then return end

	D.Couleur(c, a)
	surface.SetMaterial(m)
	surface.DrawTexturedRect(px(cx - rx), px(cy - ry), px(rx * 2), px(ry * 2))
end


function D.Degrade(x, y, w, h, c, a, inverse)
	local m = D.Mat("degrade")
	if not m or w <= 0 or h <= 0 then return end

	D.Couleur(c, a)
	surface.SetMaterial(m)

	if inverse then
		surface.DrawTexturedRectUV(px(x), px(y), px(w), px(h), 0, 1, 1, 0)
	else
		surface.DrawTexturedRect(px(x), px(y), px(w), px(h))
	end
end

function D.Rect(x, y, w, h, c, a)
	D.Couleur(c, a)
	surface.DrawRect(px(x), px(y), px(x + w) - px(x), px(y + h) - px(y))
end


function D.Image(m, x, y, w, h, c, a)
	if not m then return end

	if c then
		D.Couleur(c, a)
	else
		surface.SetDrawColor(255, 255, 255, math.Clamp((a or 255) * D.Fondu, 0, 255))
	end

	surface.SetMaterial(m)
	surface.DrawTexturedRect(px(x), px(y), px(w), px(h))
end







function D.Barre(x, y, w, h, part, c, a, piste, aPiste)
	if piste then
		D.Boite(x, y, w, h, h / 2, piste, aPiste or 22)
	else
		D.Boite(x, y, w, h, h / 2, D.ENCRE0, 170)
		if h >= 4 then D.Boite(x, y + h * 0.5, w, h * 0.5, h / 4, D.CRAIE, 12) end
	end

	part = math.Clamp(part or 0, 0, 1)

	if part <= 0 then
		D.Boite(x, y, h, h, h / 2, c or D.SARCELLE, (a or 255) * 0.45)
		return
	end

	D.Boite(x, y, math.max(h, w * part), h, h / 2, c or D.SARCELLE, a)
end


local poly = {}
for i = 1, 4 * 9 do poly[i] = { x = 0, y = 0 } end
local COS, SIN = {}, {}
for i = 0, 8 do COS[i] = math.cos(math.rad(i * 90 / 8)) SIN[i] = math.sin(math.rad(i * 90 / 8)) end


local COINS = { { 1, 0, 0, -1, 1, 0 }, { 1, 1, 1, 0, 0, 1 }, { 0, 1, 0, 1, -1, 0 }, { 0, 0, -1, 0, 0, -1 } }

local function arrondi(x, y, w, h, r)
	r = math.min(r, w / 2, h / 2)

	local n = 0

	for _, c in ipairs(COINS) do
		local cx = c[1] == 1 and x + w - r or x + r
		local cy = c[2] == 1 and y + h - r or y + r

		for i = 0, 8 do
			n = n + 1
			local p = poly[n]
			p.x = cx + r * (c[3] * COS[i] + c[5] * SIN[i])
			p.y = cy + r * (c[4] * COS[i] + c[6] * SIN[i])
		end
	end

	return poly
end

local function pochoir()
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
end

local function finPochoir()
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end


function D.Masque(x, y, w, h, r)
	render.ClearStencil()
	render.SetStencilEnable(true)
	pochoir()
	surface.DrawPoly(arrondi(x, y, w, h, r))
	finPochoir()
end

function D.FinMasque()
	render.SetStencilEnable(false)
end


local tri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }


function D.Anneau(cx, cy, r, part, c, a, piste, aPiste)
	local m = D.Mat("anneau")
	if not m then return end

	D.Image(m, cx - r, cy - r, r * 2, r * 2, piste or D.CRAIE, aPiste or 26)

	part = math.Clamp(part or 0, 0, 1)
	if part <= 0 then return end

	if part >= 0.999 then
		D.Image(m, cx - r, cy - r, r * 2, r * 2, c or D.SARCELLE, a)
		return
	end

	local n = math.max(3, math.ceil(48 * part))
	local R = r + 2

	render.ClearStencil()
	render.SetStencilEnable(true)
	pochoir()

	tri[1].x, tri[1].y = cx, cy

	local ang = -math.pi / 2
	local x0, y0 = cx + math.cos(ang) * R, cy + math.sin(ang) * R

	for i = 1, n do
		ang = -math.pi / 2 + (i / n) * part * math.pi * 2
		local x1, y1 = cx + math.cos(ang) * R, cy + math.sin(ang) * R
		tri[2].x, tri[2].y, tri[3].x, tri[3].y = x0, y0, x1, y1
		surface.DrawPoly(tri)
		x0, y0 = x1, y1
	end

	finPochoir()
	D.Image(m, cx - r, cy - r, r * 2, r * 2, c or D.SARCELLE, a)
	render.SetStencilEnable(false)
end






local VERRE = "ForestWorks.Verre"
local vuImage = -1
local flou = { w = 0, h = 0 }
local vuPos, vuAng = Vector(), Angle()

local function texture()
	local w, h = math.ceil(ScrW() / 4), math.ceil(ScrH() / 4)

	if flou.w ~= w or flou.h ~= h then
		local nom = "fw_kvn_verre_" .. w .. "x" .. h
		flou.w, flou.h, flou.pret = w, h, false
		flou.rt = GetRenderTargetEx(nom, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGB888)
		flou.mat = CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = flou.rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	end

	return flou.rt
end

local function retirer()

	hook.Remove("PreDrawViewModels", VERRE)
	hook.Remove("PostDrawTranslucentRenderables", VERRE)
	hook.Remove("PreDrawHUD", VERRE)
	hook.Remove("Think", VERRE)
	hook.Remove("OnPauseMenuShow", "ForestWorks.Fenetre")
	hook.Remove("HUDShouldDraw", "ForestWorks.Fenetre")
	flou.pret = false
end



local function suivre()
	if not (D.VerreOuvert and D.VerreOuvert()) then return retirer() end

	local tab = KAVEN and KAVEN.Tab and KAVEN.Tab.Visible == true
	local fenetres = FW.UI and FW.UI.Fenetres
	if not fenetres then return end

	for f in pairs(fenetres) do
		if IsValid(f) then
			if tab and f:IsVisible() then
				f.FWCacheeTab = true
				f:SetVisible(false)
			elseif not tab and f.FWCacheeTab then
				f.FWCacheeTab = nil
				f:SetVisible(true)
			end
		end
	end
end

local function capturer()
	if vuImage == FrameNumber() then return end
	vuImage = FrameNumber()

	if not (D.VerreOuvert and D.VerreOuvert()) then return retirer() end


	local pos, ang = EyePos(), EyeAngles()
	if flou.pret and pos:DistToSqr(vuPos) < 1 and math.abs(math.AngleDifference(ang.y, vuAng.y)) < 0.2 and math.abs(ang.p - vuAng.p) < 0.2 then return end

	vuPos:Set(pos)
	vuAng:Set(ang)

	local rt = texture()
	render.UpdateScreenEffectTexture()
	render.PushRenderTarget(rt)
	cam.Start2D()
	render.DrawTextureToScreen(render.GetScreenEffectTexture())
	cam.End2D()
	render.BlurRenderTarget(rt, 5, 5, 2)
	render.PopRenderTarget()
	flou.pret = true
end


function D.VerreDemarrer(ouvert)
	D.VerreOuvert = ouvert
	flou.pret = false



	hook.Add("PostDrawTranslucentRenderables", VERRE, function(profondeur, ciel)
		if profondeur or ciel or render.GetRenderTarget() ~= nil then return end
		capturer()
	end)
	hook.Add("PreDrawViewModels", VERRE, capturer)
	hook.Add("PreDrawHUD", VERRE, capturer)
	hook.Add("Think", VERRE, suivre)
end


function D.Verre(x, y, w, h, sx, sy)
	if not flou.pret or not flou.mat then return false end

	local W, H = ScrW(), ScrH()

	surface.SetMaterial(flou.mat)
	surface.SetDrawColor(255, 255, 255, 255 * D.Fondu)
	surface.DrawTexturedRectUV(px(x), px(y), px(w), px(h), (sx + x) / W, (sy + y) / H, (sx + x + w) / W, (sy + y + h) / H)

	return true
end





local AVANCES = { [0] = 89, 61, 78, 77, 78, 77, 82, 70, 82, 82 }
local CHEVAUCHE = 14


function D.Chiffres(n, cx, cy, h, a)
	local m = D.Mat("chiffres")
	n = math.floor(math.abs(tonumber(n) or 0))
	local texte = tostring(n)
	local k = h / 128

	if not m then return 0 end

	local total = 0
	for i = 1, #texte do total = total + AVANCES[string.byte(texte, i) - 48] - (i > 1 and CHEVAUCHE or 0) end
	total = total * k

	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, math.Clamp((a or 255) * D.Fondu, 0, 255))

	local x = cx - total / 2

	for i = 1, #texte do
		local d = string.byte(texte, i) - 48
		local av = AVANCES[d]
		if i > 1 then x = x - CHEVAUCHE * k end

		local marge = (100 - av) / 2
		surface.DrawTexturedRectUV(px(x - marge * k), px(cy - h / 2), px(100 * k), px(h), (d * 100) / 1024, 0, (d * 100 + 100) / 1024, 1)
		x = x + av * k
	end

	return total
end





local FAMILLES = {
	titre = { "Kaven Titre", 1.145, 0.970, 0.70 },
	texte = { "Kaven Texte", 1.251, 0.999, 0.70 },
	moyen = { "Kaven Texte Moyen", 1.251, 0.999, 0.70 },
	fort = { "Kaven Texte Fort", 1.251, 0.999, 0.70 },
	gras = { "Kaven Texte Gras", 1.251, 0.999, 0.70 },
}
D.Familles = FAMILLES


D.Metriques = D.Metriques or {}
D.Polices = D.Polices or {}


function D.Police(famille, cssEcran)
	local f = FAMILLES[famille] or FAMILLES.moyen
	local cellule = math.max(12, math.Round(cssEcran * f[2]))
	local nom = "FW.K." .. famille .. "." .. cellule

	if not D.Polices[nom] then
		surface.CreateFont(nom, { font = f[1], size = cellule, weight = 400, antialias = true, extended = true })
		D.Polices[nom] = true
		D.Metriques[nom] = { famille, cellule / f[2] }
	end

	return nom
end


function D.Haut(nom, y, alignY)
	local m = D.Metriques[nom]

	if not m then
		if alignY == TEXT_ALIGN_CENTER then
			surface.SetFont(nom)
			local _, h = surface.GetTextSize("A")
			return y - h / 2
		end

		return y
	end

	local f = FAMILLES[m[1]]
	local css = m[2]

	if alignY == TEXT_ALIGN_CENTER then return y - (f[3] - f[4] / 2) * css end
	if alignY == TEXT_ALIGN_BOTTOM then return y - f[2] * css end
	if alignY == "base" then return y - f[3] * css end

	return y
end


local REMPLACE = { ["\194\160"] = " ", ["\226\128\175"] = " ", ["\226\137\136 "] = "", ["\226\152\133 "] = "" }
local propres, nPropres = {}, 0

function D.Propre(texte)
	local r = propres[texte]
	if r then return r end

	r = texte
	for de, vers in pairs(REMPLACE) do
		if string.find(r, de, 1, true) then r = string.Replace(r, de, vers) end
	end

	nPropres = nPropres + 1
	if nPropres > 3000 then propres, nPropres = {}, 1 end
	propres[texte] = r

	return r
end

