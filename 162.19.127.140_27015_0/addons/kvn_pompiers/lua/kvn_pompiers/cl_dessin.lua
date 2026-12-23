-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_dessin.lua














KvnPompiers.Dessin = KvnPompiers.Dessin or {}
local D = KvnPompiers.Dessin



D.Mat = D.Mat or {}
local MAT = D.Mat

function D.ChargerImages()
	if not KVN_POMP_IMAGES then return end
	file.CreateDir("kvn_pompiers")
	for nom, b64 in pairs(KVN_POMP_IMAGES) do
		local chemin = "kvn_pompiers/" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth mips")
	end
	KVN_POMP_IMAGES = nil
end

D.Tranches = KVN_POMP_TRANCHES or D.Tranches or {}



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

D.FOND = Color(20, 12, 13)

local alphas = setmetatable({}, { __mode = "k" })

function D.AlphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	f = f or D.FOND
	local parC = alphas[c]
	if not parC then parC = {} alphas[c] = parC end
	local parF = parC[f]
	if not parF then parF = {} parC[f] = parF end
	local cle = math.floor(a * 1000 + 0.5)
	local v = parF[cle]
	if v then return v end
	local num, den = 0, 0
	for _, k in ipairs({ { c.r, f.r, 0.2126 }, { c.g, f.g, 0.7152 }, { c.b, f.b, 0.0722 } }) do
		local lc, lf = LIN[k[1]], LIN[k[2]]
		local lr = decS(a * k[1] + (1 - a) * k[2])
		if math.abs(lc - lf) > 1e-5 then
			num = num + k[3] * (lr - lf)
			den = den + k[3] * (lc - lf)
		end
	end
	v = den ~= 0 and math.Clamp(num / den, 0, 1) or a
	parF[cle] = v
	return v
end



D.Fondu = 1
function D.Couleur(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetDrawColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
end

function D.CouleurTexte(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetTextColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
end


function D.Teinte(c, a, f)
	D.Couleur(c, a, f)
end



D.k = math.min(ScrW() / 1920, ScrH() / 1080)
hook.Add("OnScreenSizeChanged", "KvnPompiers_Dessin", function()
	D.k = math.min(ScrW() / 1920, ScrH() / 1080)
	D.Polices = {}
	if D.ViderLargeurs then D.ViderLargeurs() end
end)





local cible = {}
local XS, YS, US = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }
function D.Neuf(nom, x, y, w, h, alpha)
	local m = MAT[nom]
	local t = D.Tranches[nom]
	if not m or not t then return end
	local k = D.k
	local o = t.ombre * k
	local c = t.coin * k
	x, y, w, h = x - o, y - o, w + 2 * o, h + 2 * o




	local u = (t.coin * 2) / (t.coin * 4 + 8)
	local a = math.Clamp((alpha or 1) * D.Fondu * 255, 0, 255)
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, a)

	local xs, ys, us = XS, YS, US
	xs[1], xs[2], xs[3], xs[4] = x, x + c, x + w - c, x + w
	ys[1], ys[2], ys[3], ys[4] = y, y + c, y + h - c, y + h
	us[2], us[3] = u, 1 - u
	for i = 1, 3 do
		for j = 1, 3 do
			local x0, x1, y0, y1 = xs[i], xs[i + 1], ys[j], ys[j + 1]
			if x1 > x0 and y1 > y0 then
				surface.DrawTexturedRectUV(math.floor(x0 + 0.5), math.floor(y0 + 0.5), math.floor(x1 + 0.5) - math.floor(x0 + 0.5),
					math.floor(y1 + 0.5) - math.floor(y0 + 0.5), us[i], us[j], us[i + 1], us[j + 1])
			end
		end
	end
end


function D.Barre(nom, x, y, w, h, alpha)
	local m = MAT[nom]
	if not m or w <= 0 then return end
	local bout = math.min(h / 2, w / 2)
	local a = math.Clamp((alpha or 1) * D.Fondu * 255, 0, 255)
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, a)
	local u = 1 / 6
	surface.DrawTexturedRectUV(x, y, bout, h, 0, 0, u, 1)
	if w > 2 * bout then surface.DrawTexturedRectUV(x + bout, y, w - 2 * bout, h, u, 0, 1 - u, 1) end
	surface.DrawTexturedRectUV(x + w - bout, y, bout, h, 1 - u, 0, 1, 1)
end


function D.Image(nom, x, y, w, h, c, alpha, rot)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	if c then
		D.Couleur(c, (alpha or 1) * 255)
	else
		surface.SetDrawColor(255, 255, 255, math.Clamp((alpha or 1) * D.Fondu * 255, 0, 255))
	end
	if rot then
		surface.DrawTexturedRectRotated(x + w / 2, y + h / 2, w, h, rot)
	else
		surface.DrawTexturedRect(x, y, w, h)
	end
end


function D.Rect(x, y, w, h, c, a)
	D.Couleur(c, a)
	surface.DrawRect(x, y, w, h)
end



function D.Degrade(x, y, w, h, c, a, vertical, inverse)
	local m = MAT[vertical and "degrade_v" or "degrade_h"]
	if not m or w <= 0 or h <= 0 then return end
	surface.SetMaterial(m)
	D.Couleur(c, a)
	if inverse then
		if vertical then surface.DrawTexturedRectUV(x, y, w, h, 0, 1, 1, 0) else surface.DrawTexturedRectUV(x, y, w, h, 1, 0, 0, 1) end
	else
		surface.DrawTexturedRect(x, y, w, h)
	end
end



local poly = {}
for i = 1, 4 * 9 do poly[i] = { x = 0, y = 0 } end
local COS, SIN = {}, {}
for i = 0, 8 do COS[i] = math.cos(math.rad(i * 90 / 8)) SIN[i] = math.sin(math.rad(i * 90 / 8)) end
local function arrondi(x, y, w, h, r)
	r = math.min(r, w / 2, h / 2)

	local coins = { { x + w - r, y + r, 0, -1, 1, 0 }, { x + w - r, y + h - r, 1, 0, 0, 1 },
		{ x + r, y + h - r, 0, 1, -1, 0 }, { x + r, y + r, -1, 0, 0, -1 } }
	local n = 0
	for _, c in ipairs(coins) do
		for i = 0, 8 do
			n = n + 1
			local p = poly[n]

			p.x = c[1] + r * (c[3] * COS[i] + c[5] * SIN[i])
			p.y = c[2] + r * (c[4] * COS[i] + c[6] * SIN[i])
		end
	end
	return poly
end

function D.Masque(x, y, w, h, r)
	render.ClearStencil()
	render.SetStencilEnable(true)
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
	surface.DrawPoly(arrondi(x, y, w, h, r))
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end

function D.FinMasque()
	render.SetStencilEnable(false)
end



function D.LargeurTouche(texte, css, h, grande)
	local min = grande and 62 or (h >= 28 and 32 or (h >= 24 and 30 or 24))
	local pad = grande and 16 or (h >= 24 and 8 or 6)
	return math.max(min * D.k, D.Largeur(texte, "titre", css) + 2 * pad * D.k)
end

function D.Touche(texte, x, y, css, h, grande, alpha)
	local k = D.k
	local w = D.LargeurTouche(texte, css, h, grande)
	local bas = grande and 5 or (h >= 28 and 3 or 2)
	D.Neuf(grande and "touche_grande" or "touche", x, y, w, (h + bas) * k, alpha)

	D.Texte(texte, "titre", css, x + w / 2, y + (h / 2 + css * 0.3975) * k, D.ENCRE, 1, (alpha or 1) * 255)
	return w
end





local FAMILLES = {
	titre = { "Kaven Titre", 1.145, 0.970, 0.175 },
	moyen = { "Kaven Texte Moyen", 1.251, 0.974, 0.236 },
	fort = { "Kaven Texte Fort", 1.251, 0.974, 0.236 },
	gras = { "Kaven Texte Gras", 1.251, 0.974, 0.236 },
}
D.Polices = D.Polices or {}


function D.Police(famille, css)
	local f = FAMILLES[famille] or FAMILLES.fort
	local px = math.max(6, math.Round(css * f[2] * D.k))
	local nom = "KvnPomp." .. famille .. "." .. px
	if not D.Polices[nom] then
		surface.CreateFont(nom, { font = f[1], size = px, weight = 400, antialias = true, extended = true })
		D.Polices[nom] = true
	end
	return nom
end




local CHAUFFE = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 éèêëàâäçùûüîïôöœÉÈÊÀÂÇÙÛÎÔŒ%$€.,;:!?'’«»()[]-/+×·…°#&"


local aChauffer, rtChauffe = {}, nil
local function chauffe()
	local n = table.remove(aChauffer, 1)
	if not n then hook.Remove("PostRenderVGUI", "KvnPompiers_Chauffe") return end
	rtChauffe = rtChauffe or GetRenderTargetEx("kvn_pompiers_chauffe", 1024, 64, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 256, 0, IMAGE_FORMAT_BGRA8888)
	render.PushRenderTarget(rtChauffe)
	cam.Start2D()
	if isstring(n) then
		surface.SetFont(n)
		surface.SetTextColor(255, 255, 255, 255)
		surface.SetTextPos(0, 0)
		surface.DrawText(CHAUFFE)
	else
		surface.SetMaterial(n)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, 16, 16)
	end
	cam.End2D()
	render.PopRenderTarget()
end
function D.Chauffer(nom)
	if not isstring(nom) then return end
	aChauffer[#aChauffer + 1] = nom
	hook.Add("PostRenderVGUI", "KvnPompiers_Chauffe", chauffe)
end
function D.ChaufferImages()
	local vues = {}
	for _, m in pairs(MAT) do
		if not vues[m] then vues[m] = true aChauffer[#aChauffer + 1] = m end
	end
	hook.Add("PostRenderVGUI", "KvnPompiers_Chauffe", chauffe)
end



local NBSP = "\194\160"
local sansNbsp, nSans = {}, 0
local function titre(texte)
	local r = sansNbsp[texte]
	if r then return r end
	r = string.gsub(texte, NBSP, " ")
	nSans = nSans + 1
	if nSans > 2000 then sansNbsp, nSans = {}, 1 end
	sansNbsp[texte] = r
	return r
end



local largeurs, nLargeurs = {}, 0
function D.Texte(texte, famille, css, x, base, c, align, a, f)
	if texte == nil or texte == "" then return 0 end
	if famille == "titre" then texte = titre(texte) end
	local nom = D.Police(famille, css)
	local fam = FAMILLES[famille] or FAMILLES.fort
	surface.SetFont(nom)
	local w = surface.GetTextSize(texte)
	if align == 1 then x = x - w / 2 elseif align == 2 then x = x - w end
	local cellule = css * fam[2] * D.k

	local asc = (famille == "titre" and 0.970 or 0.999) * css * D.k
	D.CouleurTexte(c, a, f)
	surface.SetTextPos(math.floor(x + 0.5), math.floor(base - asc + 0.5))
	surface.DrawText(texte)
	return w
end

function D.Largeur(texte, famille, css)

	if famille == "titre" and texte then texte = titre(texte) end
	local nom = D.Police(famille, css)
	local cle = nom .. "\1" .. texte
	local w = largeurs[cle]
	if w then return w end
	surface.SetFont(nom)
	w = surface.GetTextSize(texte)

	nLargeurs = nLargeurs + 1
	if nLargeurs > 2000 then largeurs, nLargeurs = {}, 1 end
	largeurs[cle] = w
	return w
end

function D.ViderLargeurs() largeurs, nLargeurs = {}, 0 end


local lettres = {}
function D.Capitales(texte, css, x, base, c, em, align, a)
	local l = lettres[texte]
	if not l then
		l = {}
		for ch in string.gmatch(KvnPompiers.Majuscules(texte), "[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = ch end
		lettres[texte] = l
	end
	local nom = D.Police("titre", css)
	surface.SetFont(nom)
	local esp = (em or 0.06) * css * D.k
	local total = 0
	for i, ch in ipairs(l) do total = total + surface.GetTextSize(ch) + (i < #l and esp or 0) end
	if align == 1 then x = x - total / 2 elseif align == 2 then x = x - total end
	local asc = 0.970 * css * D.k
	D.CouleurTexte(c, a)
	local y = math.floor(base - asc + 0.5)
	for _, ch in ipairs(l) do
		surface.SetTextPos(math.floor(x + 0.5), y)
		surface.DrawText(ch)
		x = x + surface.GetTextSize(ch) + esp
	end
	return total
end




function D.Sortie(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t * t end
function D.Entree(t) t = math.Clamp(t, 0, 1) return t * t * t end
function D.Vers(actuel, cible, vitesse, dt) return actuel + (cible - actuel) * (1 - math.exp(-vitesse * dt)) end



D.CRAIE = Color(244, 247, 243)
D.ROUGE = Color(239, 65, 54)
D.VIF = Color(255, 90, 63)
D.CLAIR = Color(255, 154, 139)
D.PALE = Color(255, 201, 190)
D.EAU = Color(98, 214, 232)
D.ENCRE = Color(15, 42, 51)
D.CONTOUR = Color(7, 17, 27)
D.TOUCHE_OMBRE = Color(143, 163, 166)

D.ChargerImages()

