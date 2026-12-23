-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_dessin.lua







local I = KvnImpact
local C = I.Config
local CO = C.Couleurs
local R = I.R

I.D = I.D or {}
local D = I.D




local POLICES = {
	{ "KvnImp.Chiffre", "Kaven Titre", 15, 1.145 },
	{ "KvnImp.ChiffreG", "Kaven Titre", 17, 1.145 },
	{ "KvnImp.Menu", "Kaven Texte Fort", 16, 1.251 },
	{ "KvnImp.MenuPetit", "Kaven Texte Moyen", 13, 1.251 },
	{ "KvnImp.MenuTitre", "Kaven Titre", 24, 1.145 },
}

D.s = 1
function D.Polices()
	D.s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * D.s)), weight = 400,
			antialias = true, extended = true })
	end
end
D.Polices()
hook.Add("OnScreenSizeChanged", "kvn_impact", function() D.Polices() end)



function D.Sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end




function D.TexteCerne(t, police, x, y, c, a, ax, ay, e, ac)
	surface.SetFont(police)
	local w, h = surface.GetTextSize(t)
	x = math.Round(x - w * (ax or 0))
	y = math.Round(y - h * (ay or 0))
	local en = CO.encreProfond
	surface.SetTextColor(en.r, en.g, en.b, math.Clamp(ac or a, 0, 255))
	surface.SetTextPos(x - e, y - e) surface.DrawText(t)
	surface.SetTextPos(x + e, y - e) surface.DrawText(t)
	surface.SetTextPos(x - e, y + e) surface.DrawText(t)
	surface.SetTextPos(x + e, y + e) surface.DrawText(t)
	surface.SetTextColor(c.r, c.g, c.b, math.Clamp(a, 0, 255))
	surface.SetTextPos(x, y)
	surface.DrawText(t)
	return w, h
end

function D.Taille(t, police)
	surface.SetFont(police)
	return surface.GetTextSize(t)
end



local V4 = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }



local function quad(x1, y1, x2, y2, x3, y3, x4, y4)
	local aire = (x1 * y2 - x2 * y1) + (x2 * y3 - x3 * y2) + (x3 * y4 - x4 * y3) + (x4 * y1 - x1 * y4)
	if aire < 0 then x2, y2, x4, y4 = x4, y4, x2, y2 end
	V4[1].x, V4[1].y, V4[2].x, V4[2].y = x1, y1, x2, y2
	V4[3].x, V4[3].y, V4[4].x, V4[4].y = x3, y3, x4, y4
	surface.DrawPoly(V4)
end


function D.Trait(x1, y1, x2, y2, ep)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l < 0.01 then return end
	local nx, ny = -dy / l * ep / 2, dx / l * ep / 2
	quad(x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny)
end


function D.Rayon(cx, cy, angle, de, a, ep)
	local r = math.rad(angle)
	local c, s = math.cos(r), math.sin(r)
	D.Trait(cx + c * de, cy + s * de, cx + c * a, cy + s * a, ep)
end


local PAS = 48
local COS, SIN = {}, {}
for i = 0, PAS do
	local a = (i / PAS) * math.pi * 2
	COS[i], SIN[i] = math.cos(a), math.sin(a)
end


function D.Anneau(cx, cy, r, ep)
	local saut = r > 30 and 1 or (r > 12 and 2 or (r > 6 and 4 or 6))
	local ri, re = r - ep / 2, r + ep / 2
	if ri < 0 then ri = 0 end
	for i = 0, PAS - saut, saut do
		local j, k = i % PAS, (i + saut) % PAS
		quad(cx + COS[j] * re, cy + SIN[j] * re, cx + COS[k] * re, cy + SIN[k] * re,
			cx + COS[k] * ri, cy + SIN[k] * ri, cx + COS[j] * ri, cy + SIN[j] * ri)
	end
end






local band, bor, bxor, rshift, lshift = bit.band, bit.bor, bit.bxor, bit.rshift, bit.lshift

local CRC = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		if band(c, 1) == 1 then c = bxor(rshift(c, 1), 0xEDB88320) else c = rshift(c, 1) end
	end
	CRC[i] = c
end
local function crc32(s)
	local c = 0xFFFFFFFF
	for i = 1, #s do c = bxor(CRC[band(bxor(c, string.byte(s, i)), 0xFF)], rshift(c, 8)) end
	return bxor(c, 0xFFFFFFFF)
end
local function u32(x)
	return string.char(band(rshift(x, 24), 255), band(rshift(x, 16), 255), band(rshift(x, 8), 255), band(x, 255))
end
local function morceau(genre, donnees)
	return u32(#donnees) .. genre .. donnees .. u32(crc32(genre .. donnees))
end


function D.PNG(w, h, pixel)
	local lignes = {}
	for y = 0, h - 1 do
		local l = { "\0" }
		for x = 0, w - 1 do
			local r, g, b, a = pixel(x, y)
			l[#l + 1] = string.char(r, g, b, a)
		end
		lignes[#lignes + 1] = table.concat(l)
	end
	local brut = table.concat(lignes)

	local z, i, n = { "\120\1" }, 1, #brut
	repeat
		local taille = math.min(65535, n - i + 1)
		local dernier = (i + taille > n) and 1 or 0
		z[#z + 1] = string.char(dernier, band(taille, 255), rshift(taille, 8), band(bxor(taille, 0xFFFF), 255),
			rshift(bxor(taille, 0xFFFF), 8))
		z[#z + 1] = string.sub(brut, i, i + taille - 1)
		i = i + taille
	until i > n
	local a, b = 1, 0
	for k = 1, n do
		a = (a + string.byte(brut, k)) % 65521
		b = (b + a) % 65521
	end
	z[#z + 1] = u32(bor(lshift(b, 16), a))
	return "\137PNG\r\n\26\n" .. morceau("IHDR", u32(w) .. u32(h) .. "\8\6\0\0\0") .. morceau("IDAT", table.concat(z))
		.. morceau("IEND", "")
end

local images = {}

function D.ImageDouce(nom, w, h, alpha)
	local m = images[nom]
	if m ~= nil then return m or nil end
	local ok, mat = pcall(function()
		file.CreateDir("kvn_impact")
		local chemin = "kvn_impact/" .. nom .. ".png"
		if not file.Exists(chemin, "DATA") then
			file.Write(chemin, D.PNG(w, h, function(x, y) return 255, 255, 255, math.Clamp(math.Round(alpha(x, y) * 255), 0, 255) end))
		end
		local mt = Material("../data/" .. chemin, "smooth")
		if not mt or mt:IsError() then mt = Material("data/" .. chemin, "smooth") end
		if not mt or mt:IsError() then return nil end
		return mt
	end)
	images[nom] = (ok and mat) or false
	return images[nom] or nil
end



local function matTrait()
	return D.ImageDouce("trait_v2", 32, 16, function(x, y)
		local dy = math.abs(y + 0.5 - 8)
		local dx = math.min(x + 0.5, 32 - (x + 0.5))
		return math.Clamp((7.5 - dy) / 3.5, 0, 1) * math.Clamp((dx - 0.5) / 1.5, 0, 1)
	end)
end


function D.Precharger()
	matTrait()
	if I.PrechargerReticule then I.PrechargerReticule() end
end
hook.Add("InitPostEntity", "kvn_impact_images", function() timer.Simple(3, D.Precharger) end)


function D.RayonDoux(cx, cy, angle, de, a, ep)
	local m = matTrait()
	if not m then
		draw.NoTexture()
		return D.Rayon(cx, cy, angle, de, a, ep)
	end
	local r = math.rad(angle)
	local mi = (de + a) / 2
	surface.SetMaterial(m)
	surface.DrawTexturedRectRotated(cx + math.cos(r) * mi, cy + math.sin(r) * mi, (a - de) + ep * 0.5, ep * 2, -angle)
end



function D.AnneauDoux(r, ep)
	local cote = 2 * math.ceil(r + ep / 2 + 2)
	local nom = string.format("anneau_%d_%d_v1", math.Round(r * 10), math.Round(ep * 10))
	local m = D.ImageDouce(nom, cote, cote, function(x, y)

		local n = 0
		for i = 0, 3 do
			for j = 0, 3 do
				local d = math.sqrt((x + (i + 0.5) / 4 - cote / 2) ^ 2 + (y + (j + 0.5) / 4 - cote / 2) ^ 2)
				if math.abs(d - r) <= ep / 2 then n = n + 1 end
			end
		end
		return n / 16
	end)
	if not m then return nil end
	return cote, m
end



local M = Matrix()
local VT, VE = Vector(), Vector()
local pileE, hautE = {}, 0

function D.Echelle(cx, cy, k)
	hautE = hautE + 1
	D.profondeur = hautE
	if math.abs(k - 1) < 0.002 then pileE[hautE] = false return end
	pileE[hautE] = true
	M:Identity()
	VT:SetUnpacked(cx, cy, 0)
	M:Translate(VT)
	VE:SetUnpacked(k, k, 1)
	M:Scale(VE)
	VT:SetUnpacked(-cx, -cy, 0)
	M:Translate(VT)
	cam.PushModelMatrix(M, true)
	render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	render.PushFilterMin(TEXFILTER.ANISOTROPIC)
end
function D.FinEchelle()
	if hautE <= 0 then return end
	local pose = pileE[hautE]
	hautE = hautE - 1
	D.profondeur = hautE
	if not pose then return end
	render.PopFilterMin()
	render.PopFilterMag()
	cam.PopModelMatrix()
end



I.Couches = I.Couches or {}
local couches = I.Couches
local erreurs = {}


function I.Couche(nom, ordre, f)
	for i = #couches, 1, -1 do
		if couches[i].nom == nom then table.remove(couches, i) end
	end
	couches[#couches + 1] = { nom = nom, ordre = ordre, f = f }
	table.sort(couches, function(a, b) return a.ordre < b.ordre end)
end


hook.Add("HUDPaint", "kvn_impact", function()
	if not R.actif then return end
	D.s = ScrH() / 1080
	for i = 1, #couches do
		local c = couches[i]
		local ok, err = pcall(c.f)

		while (D.profondeur or 0) > 0 do D.FinEchelle() end
		if not ok and not erreurs[c.nom] then
			erreurs[c.nom] = true
			ErrorNoHalt("[kvn_impact] dessin " .. c.nom .. " : " .. tostring(err) .. "\n")
		end
	end
end)

