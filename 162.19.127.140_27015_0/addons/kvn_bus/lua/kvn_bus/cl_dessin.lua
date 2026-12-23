-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/cl_dessin.lua







KvnBus.Mat = KvnBus.Mat or {}
local MAT = KvnBus.Mat



local function rt(nom, w, h, repete)
	return GetRenderTargetEx(nom, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		repete and bit.bor(256, 512) or bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
end

local function peindre(cible, w, h, f)
	render.PushRenderTarget(cible)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	draw.NoTexture()
	local ok, err = pcall(f, w, h)
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
	if not ok then ErrorNoHalt("[Kaven Bus] texture : " .. tostring(err) .. "\n") end
end

local function materiau(nom, tex, additif)

	local m = CreateMaterial(nom, "UnlitGeneric", {
		["$basetexture"] = tex:GetName(), ["$translucent"] = additif and "0" or "1", ["$additive"] = additif and "1" or "0",
		["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1", ["$nolod"] = "1",
	})
	m:SetTexture("$basetexture", tex)
	return m
end



local function ruban(w, h)

	for x = 0, w - 1 do
		local u = math.abs((x + 0.5) / w - 0.5) * 2
		local a = u < 0.56 and 1 or math.max(0, 1 - (u - 0.56) / 0.44)
		surface.SetDrawColor(255, 255, 255, math.floor(a * a * 150))
		surface.DrawRect(x, 0, 1, h)
	end

	surface.SetDrawColor(255, 255, 255, 220)
	surface.DrawRect(math.floor(w * 0.16), 0, 3, h)
	surface.DrawRect(math.floor(w * 0.84) - 3, 0, 3, h)

	local cx, e = w / 2, 15
	local haut, pointe = h * 0.24, h * 0.62
	local demi = w * 0.25
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly({ { x = cx - demi, y = haut }, { x = cx, y = pointe - e }, { x = cx, y = pointe + e * 0.35 }, { x = cx - demi, y = haut + e * 1.35 } })
	surface.DrawPoly({ { x = cx + demi, y = haut + e * 1.35 }, { x = cx, y = pointe + e * 0.35 }, { x = cx, y = pointe - e }, { x = cx + demi, y = haut } })
end

local function colonne(w, h)
	for y = 0, h - 1 do
		local f = y / (h - 1)
		local a = (f ^ 2.2) * 255
		surface.SetDrawColor(255, 255, 255, math.floor(a))

		for x = 0, w - 1 do
			local u = math.abs((x + 0.5) / w - 0.5) * 2
			local b = math.max(0, 1 - u ^ 2)
			if b > 0 then
				surface.SetDrawColor(255, 255, 255, math.floor(a * b))
				surface.DrawRect(x, y, 1, 1)
			end
		end
	end
end

local function halo(w, h)
	local cx, cy = w / 2, h / 2
	for r = math.floor(w / 2), 1, -1 do
		local f = r / (w / 2)
		local a = (1 - f) ^ 1.8
		surface.SetDrawColor(255, 255, 255, math.floor(a * 40))
		local p = {}
		for i = 0, 23 do
			local an = i / 24 * math.pi * 2
			p[#p + 1] = { x = cx + math.cos(an) * r, y = cy + math.sin(an) * r }
		end
		surface.DrawPoly(p)
	end
end


local function contour(x, y, w, h, r)
	local p = {}
	local coins = { { x + w - r, y + r, -90 }, { x + w - r, y + h - r, 0 }, { x + r, y + h - r, 90 }, { x + r, y + r, 180 } }
	for _, c in ipairs(coins) do
		for i = 0, 6 do
			local a = math.rad(c[3] + i * 15)
			p[#p + 1] = { x = c[1] + math.cos(a) * r, y = c[2] + math.sin(a) * r }
		end
	end
	return p
end
KvnBus.ContourArrondi = contour


local function zone(w, h)
	local m, ep, r = 8, 10, 30
	local ext = contour(m, m, w - 2 * m, h - 2 * m, r)
	local int = contour(m + ep, m + ep, w - 2 * (m + ep), h - 2 * (m + ep), r - ep)
	surface.SetDrawColor(255, 255, 255, 46)
	surface.DrawPoly(int)
	surface.SetDrawColor(255, 255, 255, 255)
	for i = 1, #ext do
		local j = i % #ext + 1
		surface.DrawPoly({ ext[i], ext[j], int[j], int[i] })
	end
end

local fait = false


local function peindreTout()
	hook.Remove("HUDPaint", "KvnBus_Matieres")
	local t
	t = rt("kvn_bus_ruban_r", 128, 128, true) peindre(t, 128, 128, ruban) MAT.ruban = materiau("kvn_bus_ruban_mat", t)
	t = rt("kvn_bus_colonne", 32, 256) peindre(t, 32, 256, colonne) MAT.colonne = materiau("kvn_bus_colonne_mat", t, true)
	t = rt("kvn_bus_halo", 128, 128) peindre(t, 128, 128, halo) MAT.halo = materiau("kvn_bus_halo_mat", t, true)
	t = rt("kvn_bus_zone", 512, 128) peindre(t, 512, 128, zone) MAT.zone = materiau("kvn_bus_zone_mat", t)
end

function KvnBus.PreparerMatieres()
	if fait then return end
	fait = true
	hook.Add("HUDPaint", "KvnBus_Matieres", peindreTout)
end


hook.Add("OnScreenSizeChanged", "KvnBus_Matieres", function() fait = false end)








KvnBus.Img = KvnBus.Img or {}
local IMG = KvnBus.Img
KvnBus.Tranches = KVN_BUS_TRANCHES or KvnBus.Tranches or {}
KvnBus.PlanCadre = KVN_BUS_PLAN or KvnBus.PlanCadre

local function chargerImages()
	if not KVN_BUS_IMAGES then return end
	file.CreateDir("kvn_bus")
	for nom, b64 in pairs(KVN_BUS_IMAGES) do
		local chemin = "kvn_bus/" .. nom
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		local cle = string.StripExtension(nom)
		IMG[cle] = Material("data/" .. chemin, "smooth")
	end
	KVN_BUS_IMAGES = nil
end
chargerImages()

local S = 2



function KvnBus.Neuf(nom, x, y, w, h, k, a)
	local m, t = IMG[nom], KvnBus.Tranches[nom]
	if not m or not t then return end
	local o = t.ombre * k
	x, y, w, h = x - o, y - o, w + 2 * o, h + 2 * o
	local c = math.min(t.coin * k, w / 2, h / 2)
	local uc = t.coin * S / t.cote

	local ucx = uc * math.min(1, (w / 2) / (t.coin * k))
	local ucy = uc * math.min(1, (h / 2) / (t.coin * k))
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, math.Clamp((a or 1) * 255, 0, 255))
	local X = { x, x + c, x + w - c, x + w }
	local Y = { y, y + c, y + h - c, y + h }
	local U = { 0, ucx, 1 - ucx, 1 }
	local V = { 0, ucy, 1 - ucy, 1 }
	for i = 1, 3 do
		for j = 1, 3 do
			local x0, x1, y0, y1 = X[i], X[i + 1], Y[j], Y[j + 1]
			if x1 > x0 and y1 > y0 then
				surface.DrawTexturedRectUV(math.floor(x0 + 0.5), math.floor(y0 + 0.5), math.floor(x1 + 0.5) - math.floor(x0 + 0.5),
					math.floor(y1 + 0.5) - math.floor(y0 + 0.5), U[i], V[j], U[i + 1], V[j + 1])
			end
		end
	end
end


function KvnBus.Image(nom, x, y, w, h, c, a)
	local m = IMG[nom]
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, math.Clamp((a or 1) * (c.a or 255), 0, 255))
	surface.DrawTexturedRect(x, y, w, h)
end


function KvnBus.Icone(nom, cx, cy, s, c, a)
	KvnBus.Image("ic_" .. nom, cx - s / 2, cy - s / 2, s, s, c, a)
end


function KvnBus.Point(cx, cy, r, c, a)
	KvnBus.Image("point", cx - r, cy - r, r * 2, r * 2, c, a)
end


function KvnBus.Anneau(cx, cy, r, c, a)
	KvnBus.Image("anneau", cx - r, cy - r, r * 2, r * 2, c, a)
end


function KvnBus.Lueur(cx, cy, r, c, a)
	KvnBus.Image("lueur", cx - r, cy - r, r * 2, r * 2, c, a)
end


function KvnBus.Trait(x1, y1, x2, y2, e, c, a)
	local m = IMG.trait
	if not m then return end
	local dx, dy = x2 - x1, y2 - y1
	local L = math.sqrt(dx * dx + dy * dy)
	if L < 0.5 then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, math.Clamp((a or 1) * (c.a or 255), 0, 255))

	surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, L + e * 0.5, e / 0.82, -math.deg(math.atan2(dy, dx)))
end

