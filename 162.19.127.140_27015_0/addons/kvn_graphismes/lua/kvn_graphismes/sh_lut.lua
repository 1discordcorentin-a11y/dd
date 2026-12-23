-- oink.industries
-- lua source: addons/kvn_graphismes/lua/kvn_graphismes/sh_lut.lua















KvnGraphismes = KvnGraphismes or {}

local LUT = {}
KvnGraphismes.LUT = LUT

LUT.TAILLE = 32
LUT.VERSION = 1

local sqrt, atan2, cos, sin, exp, abs, floor, min, max = math.sqrt, math.atan2 or math.atan, math.cos, math.sin, math.exp, math.abs, math.floor, math.min, math.max
local pi = math.pi


local function versLineaire(c)
	if c <= 0.04045 then return c / 12.92 end
	return ((c + 0.055) / 1.055) ^ 2.4
end
local function versSRGB(l)
	if l <= 0.0031308 then return 12.92 * l end
	return 1.055 * l ^ (1 / 2.4) - 0.055
end
LUT.versLineaire, LUT.versSRGB = versLineaire, versSRGB

local function racineCubique(x)
	if x <= 0 then return 0 end
	return x ^ (1 / 3)
end


local function versOKLab(r, g, b)
	local l = racineCubique(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
	local m = racineCubique(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
	local s = racineCubique(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
	return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
end


local function depuisOKLab(L, a, b)
	local l = L + 0.3963377774 * a + 0.2158037573 * b
	local m = L - 0.1055613458 * a - 0.0638541728 * b
	local s = L - 0.0894841775 * a - 1.2914855480 * b
	l, m, s = l * l * l, m * m * m, s * s * s
	return 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
		-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
		-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
end
LUT.versOKLab, LUT.depuisOKLab = versOKLab, depuisOKLab

local EPS = 1e-6
local function dansGamut(r, g, b)
	return r >= -EPS and g >= -EPS and b >= -EPS and r <= 1 + EPS and g <= 1 + EPS and b <= 1 + EPS
end


local function chromaMax(L, ca, sa)
	local bas, haut = 0, 0.5
	for _ = 1, 14 do
		local mi = (bas + haut) * 0.5
		local r, g, b = depuisOKLab(L, mi * ca, mi * sa)
		if dansGamut(r, g, b) then bas = mi else haut = mi end
	end
	return bas
end

local function lisse(a, b, x)
	if x <= a then return 0 end
	if x >= b then return 1 end
	local t = (x - a) / (b - a)
	return t * t * (3 - 2 * t)
end


local function ecartAngle(h, centre)
	local d = h - centre
	d = (d + pi) % (2 * pi) - pi
	return d
end


local function cloche(h, centre, largeur)
	local d = abs(ecartAngle(h, centre))
	if d >= largeur then return 0 end
	return 0.5 + 0.5 * cos(pi * d / largeur)
end


local function courbeS(x, force, pivot)
	if force == 0 then return x end
	local k = 6
	local s0 = 1 / (1 + exp(k * pivot))
	local s1 = 1 / (1 + exp(-k * (1 - pivot)))
	local s = 1 / (1 + exp(-k * (x - pivot)))
	local y = (s - s0) / (s1 - s0)
	return x + force * (y - x)
end

local rad = pi / 180


function LUT.Transformer(p, r, g, b)
	local L, a, bb = versOKLab(versLineaire(r), versLineaire(g), versLineaire(b))
	local C = sqrt(a * a + bb * bb)
	local h = C > 1e-9 and atan2(bb, a) or 0


	local L2 = courbeS(L, p.contraste or 0, p.pivot or 0.55)
	local lum = p.luminosite or 0
	if lum ~= 0 then L2 = L2 + lum * 4 * L2 * (1 - L2) end
	local ombres = p.ombres or 0
	if ombres ~= 0 then L2 = L2 + ombres * L2 * (1 - L2) * (1 - L2) * 6.75 end
	if L2 < 0 then L2 = 0 elseif L2 > 1 then L2 = 1 end


	local C2 = C
	if C > 1e-9 then
		local cRef = p.chromaRef or 0.26
		local terne = 1 - min(C / cRef, 1)
		local renfort = (p.saturation or 0) + (p.vibrance or 0) * terne * terne

		renfort = renfort * lisse(p.neutresBas or 0, p.neutres or 0.02, C)

		local cl = p.clairs
		if cl then
			local w = lisse(cl.depuis or 0.8, cl.jusqua or 0.95, L) * (1 - lisse(cl.chroma or 0.03, (cl.chroma or 0.03) + 0.05, C))
			renfort = renfort * (1 - (cl.force or 1) * w)
		end

		local peau = p.peau or 1
		if peau ~= 1 then
			local wPeau = cloche(h, (p.peauTeinte or 58) * rad, (p.peauLargeur or 28) * rad) * lisse(0.02, 0.05, C) * (1 - lisse(0.14, 0.2, C))
			renfort = renfort * (1 - (1 - peau) * wPeau)
		end

		renfort = renfort * lisse(p.noirSeuil or 0.08, (p.noirSeuil or 0.08) + 0.17, L2) * (1 - lisse(0.93, 1.0, L2))
		C2 = C * (1 + renfort)
	end


	local h2 = h
	if C > 1e-9 and p.virages then
		for i = 1, #p.virages do
			local v = p.virages[i]
			h2 = h2 + v.decalage * rad * cloche(h, v.centre * rad, v.largeur * rad) * lisse(0.01, 0.04, C)
		end
	end

	local ca, sa = cos(h2), sin(h2)
	local a2, b2 = C2 * ca, C2 * sa


	if p.teinteOmbres then
		local w = (1 - lisse(0.0, p.teinteOmbres.jusqua or 0.55, L2)) * lisse(0.0, 0.12, L2)
		if p.teinteOmbres.surCouleurs then w = w * lisse(0.01, 0.045, C) end
		a2, b2 = a2 + p.teinteOmbres.a * w, b2 + p.teinteOmbres.b * w
	end
	if p.teinteLumieres then
		local t = p.teinteLumieres
		local depuis, fin = t.depuis or 0.6, t.fin or 0.97
		local w = lisse(depuis, depuis + 0.15, L2) * (1 - lisse(fin - 0.12, fin, L2))

		if t.surCouleurs then w = w * lisse(t.couleurDe or 0.01, t.couleurA or 0.045, C) end
		a2, b2 = a2 + t.a * w, b2 + t.b * w
	end
	C2 = sqrt(a2 * a2 + b2 * b2)
	if C2 > 1e-9 then ca, sa = a2 / C2, b2 / C2 end



	local R, G, B = depuisOKLab(L2, a2, b2)
	local genou = p.genou or 0.82
	if C2 > 1e-9 and (C2 > C or not dansGamut(R, G, B)) then
		local cMax = chromaMax(L2, ca, sa)
		local seuil = cMax * genou
		local cFin = C2
		if C2 > seuil then
			local reste = cMax - seuil
			if reste > 1e-9 then
				local x = (C2 - seuil) / reste

				cFin = seuil + reste * (1 - 2 / (exp(2 * x) + 1))
			else
				cFin = seuil
			end
			cFin = max(cFin, min(C, cMax))
		end
		if cFin > cMax then cFin = cMax end
		R, G, B = depuisOKLab(L2, cFin * ca, cFin * sa)
	end

	R = versSRGB(R < 0 and 0 or (R > 1 and 1 or R))
	G = versSRGB(G < 0 and 0 or (G > 1 and 1 or G))
	B = versSRGB(B < 0 and 0 or (B > 1 and 1 or B))


	local k = p.intensite or 1
	if k ~= 1 then
		R, G, B = r + k * (R - r), g + k * (G - g), b + k * (B - b)
	end
	return R, G, B
end


function LUT.Fabriquer(p, transformer)
	transformer = transformer or LUT.Transformer
	local N = LUT.TAILLE
	local char = string.char
	local morceaux = {}
	local n = 0
	for bi = 0, N - 1 do
		local b = bi / (N - 1)
		for gi = 0, N - 1 do
			local g = gi / (N - 1)
			local ligne = {}
			for ri = 0, N - 1 do
				local R, G, B = transformer(p, ri / (N - 1), g, b)
				R = floor(R * 255 + 0.5)
				G = floor(G * 255 + 0.5)
				B = floor(B * 255 + 0.5)
				ligne[ri + 1] = char(R < 0 and 0 or (R > 255 and 255 or R), G < 0 and 0 or (G > 255 and 255 or G), B < 0 and 0 or (B > 255 and 255 or B))
			end
			n = n + 1
			morceaux[n] = table.concat(ligne)
		end
	end
	return table.concat(morceaux)
end


LUT.Tests = {
	identite = function(_, r, g, b) return r, g, b end,
	echange = function(_, r, g, b) return b, g, r end,
	gris = function(_, r, g, b) local y = 0.2126 * r + 0.7152 * g + 0.0722 * b return y, y, y end,
}


function LUT.Empreinte(p)
	local cles = {}
	for k in pairs(p) do cles[#cles + 1] = k end
	table.sort(cles)
	local morceaux = { "v" .. LUT.VERSION }
	local function valeur(v)
		if type(v) == "table" then
			local sous = {}
			local ks = {}
			for k in pairs(v) do ks[#ks + 1] = k end
			table.sort(ks, function(x, y) return tostring(x) < tostring(y) end)
			for _, k in ipairs(ks) do sous[#sous + 1] = tostring(k) .. "=" .. valeur(v[k]) end
			return "{" .. table.concat(sous, ",") .. "}"
		end
		if type(v) == "number" then return string.format("%.6g", v) end
		return tostring(v)
	end
	for _, k in ipairs(cles) do morceaux[#morceaux + 1] = k .. "=" .. valeur(p[k]) end
	return table.concat(morceaux, ";")
end

return LUT

