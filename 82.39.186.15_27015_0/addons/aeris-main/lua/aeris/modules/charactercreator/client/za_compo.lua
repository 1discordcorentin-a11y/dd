-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/za_compo.lua
Aeris.ZA.Compo = Aeris.ZA.Compo or {slots = {}}

local Compo = Aeris.ZA.Compo
local PATH = Aeris.ZA.PATH
local METER = Aeris.ZA.METER
local RT_AUTO_MIPMAP = 2
local SHEETS = {
	visage = {w = 1024, h = 1024, base = "peau_visage", exponent = 14},
	haut = {w = 512, h = 1024, base = "peau_haut", exponent = 14},
	bas = {w = 512, h = 1024, base = "peau_bas", exponent = 14},
	cheveux = {w = 512, h = 512, exponent = 14},
	frange = {w = 512, h = 512, base = "frange", exponent = 14},
	oeil_g = {w = 256, h = 256, base = "oeil", exponent = 40},
	oeil_d = {w = 256, h = 256, base = "oeil", exponent = 40}
}
local BLUSH = {{0.655, 0.60}, {0.345, 0.60}}
local BLUSH_W, BLUSH_H = 0.17, 0.12
local SHADOW = {{0.635, 0.462}, {0.365, 0.462}}
local SHADOW_W, SHADOW_H = 0.22, 0.09
local MOLE_SIZE = 0.011
local MOLE_COLOR = {70, 42, 34}
local FRECKLE_COLOR = {150, 82, 58}
local FRECKLE_BOX = {0.25, 0.508, 0.5, 0.125}
local DARK_CIRCLES_TINT = {0.62, 0.45, 0.55}
local IRIS_LIGHT = {1, 1.45, 1.75}
local MIN_FORCE = 0.02
local FULL_SLOTS = Aeris.ZA.Config.PreviewSlots + Aeris.ZA.Config.SkinSlots
local SMALL_SCALE = 0.25

local sources = {}

local function getSource(name)
	local material = sources[name]
	if not material then
		material = Material(PATH .. "compo/" .. name)
		sources[name] = material
	end

	return material
end

local function getFlat(name, isStrand)
	local key = name .. (isStrand and "#meches" or "#plat")
	if sources[key] then return sources[key] end

	local material = CreateMaterial("aeris_za_src_" .. string.gsub(key, "#", "_"), "UnlitGeneric", {
		["$basetexture"] = PATH .. name,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = isStrand and 1 or 0,
		["$translucent"] = isStrand and 1 or 0
	})
	sources[key] = material

	return material
end

local function createSheet(kind, slot)
	local info = SHEETS[kind]
	local id = kind .. "_" .. slot
	local scale = slot > FULL_SLOTS and SMALL_SCALE or 1
	local w, h = info.w * scale, info.h * scale
	local target = GetRenderTargetEx("aeris_za_rt_" .. id, w, h, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, 0, RT_AUTO_MIPMAP, IMAGE_FORMAT_BGRA8888)
	local isEye = info.base == "oeil"
	local material = CreateMaterial("aeris_za_mat_" .. id, "VertexLitGeneric", {
		["$basetexture"] = PATH .. (info.base or "frange"),
		["$bumpmap"] = isEye and "dev/dev_normal" or PATH .. (info.base or "frange") .. "_n",
		["$lightwarptexture"] = PATH .. "degrade",
		["$model"] = 1,
		["$halflambert"] = 1,
		["$nocull"] = (kind == "cheveux" or kind == "frange") and 1 or 0,
		["$phong"] = 1,
		["$phongexponent"] = info.exponent,
		["$phongboost"] = isEye and 0.5 or 0.6,
		["$phongfresnelranges"] = "[0.1 0.4 1]",
		["$rimlight"] = isEye and 0 or 1,
		["$rimlightexponent"] = 5,
		["$rimlightboost"] = 0.35
	})
	material:SetTexture("$basetexture", target)

	return {target = target, material = material, name = "!aeris_za_mat_" .. id, w = w, h = h}
end

function Compo.GetSheet(slot, kind)
	local sheets = Compo.slots[slot]
	if not sheets then
		sheets = {}
		Compo.slots[slot] = sheets
	end
	if not sheets[kind] then sheets[kind] = createSheet(kind, slot) end

	return sheets[kind]
end

local function drawFull(material, color, alpha, sheet)
	surface.SetMaterial(material)
	surface.SetDrawColor(color[1], color[2], color[3], alpha * 255)
	surface.DrawTexturedRect(0, 0, sheet.w, sheet.h)
end

local function drawBox(material, color, alpha, sheet, u, v, w, h)
	surface.SetMaterial(material)
	surface.SetDrawColor(color[1], color[2], color[3], alpha * 255)
	surface.DrawTexturedRect((u - w / 2) * sheet.w, (v - h / 2) * sheet.h, w * sheet.w, h * sheet.h)
end

local CORNERS = {{-0.5, 0.5, 0, 0}, {0.5, 0.5, 1, 0}, {0.5, -0.5, 1, 1}, {-0.5, -0.5, 0, 1}}

local function drawTattoo(tattoo, sheet, kind)
	local anchor = Aeris.ZA.ANCHOR_BY_KEY[tattoo.ancre]
	if anchor.sheet ~= kind then return end

	local size = tattoo.taille / 100
	local sin, cos = math.sin(math.rad(tattoo.angle)), math.cos(math.rad(tattoo.angle))
	local shiftX, shiftY = tattoo.x / 100, tattoo.y / 100
	local poly = {}
	for i, corner in ipairs(CORNERS) do
		local x = shiftX + (corner[1] * cos + corner[2] * sin) * size
		local y = shiftY + (corner[2] * cos - corner[1] * sin) * size
		poly[i] = {
			x = (anchor.u + anchor.right[1] * x + anchor.up[1] * y) * sheet.w,
			y = (anchor.v + anchor.right[2] * x + anchor.up[2] * y) * sheet.h,
			u = corner[3],
			v = corner[4]
		}
	end
	surface.SetMaterial(getSource("motif_" .. tattoo.motif))
	surface.SetDrawColor(tattoo.couleur[1], tattoo.couleur[2], tattoo.couleur[3], tattoo.force * 255)
	surface.DrawPoly(poly)
end

local function paintFace(fiche, sheet)
	drawFull(getFlat("peau_visage"), fiche.peau, 1, sheet)
	if fiche.cernes > MIN_FORCE then
		local color = {}
		for channel = 1, 3 do color[channel] = fiche.peau[channel] * DARK_CIRCLES_TINT[channel] end
		drawFull(getSource("cernes"), color, fiche.cernes, sheet)
	end
	if fiche.joues.force > MIN_FORCE then
		for _, spot in ipairs(BLUSH) do
			drawBox(getSource("motif_fard"), fiche.joues.couleur, fiche.joues.force * 0.7, sheet, spot[1], spot[2], BLUSH_W,
				BLUSH_H)
		end
	end
	if fiche.fard.force > MIN_FORCE then
		for _, spot in ipairs(SHADOW) do
			drawBox(getSource("motif_fard"), fiche.fard.couleur, fiche.fard.force, sheet, spot[1], spot[2], SHADOW_W, SHADOW_H)
		end
	end
	if fiche.levres.force > MIN_FORCE then
		drawFull(getSource("levres"), fiche.levres.couleur, fiche.levres.force * 0.85, sheet)
	end
	if fiche.rousseur > 0 then
		local box = FRECKLE_BOX
		drawBox(getSource("rousseur_" .. fiche.rousseur), FRECKLE_COLOR, 0.8, sheet, box[1] + box[3] / 2,
			box[2] + box[4] / 2, box[3], box[4])
	end
	for i, mole in ipairs(Aeris.ZA.MOLES) do
		if fiche.grains[i] then
			drawBox(getSource("motif_point"), MOLE_COLOR, 0.95, sheet, mole[1], mole[2], MOLE_SIZE, MOLE_SIZE)
		end
	end
end

local function paintSkin(name)
	return function(fiche, sheet)
		drawFull(getFlat(name), fiche.peau, 1, sheet)
	end
end

local function paintHair(name)
	return function(fiche, sheet)
		drawFull(getFlat(name), fiche.cheveux, 1, sheet)
		drawFull(getFlat(name, true), fiche.meches, 1, sheet)
	end
end

local WHITE = {255, 255, 255}

local function paintEye(side)
	return function(fiche, sheet)
		drawFull(getSource("oeil_fond"), WHITE, 1, sheet)
		if fiche.iris > 0 then
			drawFull(getSource("oeil_motif" .. fiche.iris), WHITE, 1, sheet)
		else
			local color = fiche[side]
			for i, light in ipairs(IRIS_LIGHT) do
				local tint = {}
				for channel = 1, 3 do tint[channel] = math.min(255, color[channel] * light + (i - 1) * 14) end
				drawFull(getSource("oeil_iris" .. i), tint, 1, sheet)
			end
		end
		drawFull(getSource("oeil_reflet"), WHITE, 1, sheet)
	end
end

local IRIS_BOX = {0.27, 0.15, 0.73, 0.9}

local function drawIrisLayer(name, color, w, h)
	local height = h * 0.8
	local width = height * (IRIS_BOX[3] - IRIS_BOX[1]) / (IRIS_BOX[4] - IRIS_BOX[2])
	surface.SetMaterial(getSource(name))
	surface.SetDrawColor(color[1], color[2], color[3])
	surface.DrawTexturedRectUV((w - width) / 2, (h - height) / 2, width, height, unpack(IRIS_BOX))
end

function Compo.DrawIris(iris, color, w, h)
	if iris > 0 then return drawIrisLayer("oeil_motif" .. iris, WHITE, w, h) end

	for i, light in ipairs(IRIS_LIGHT) do
		drawIrisLayer("oeil_iris" .. i, {
			math.min(255, color[1] * light), math.min(255, color[2] * light), math.min(255, color[3] * light)
		}, w, h)
	end
	drawIrisLayer("oeil_reflet", WHITE, w, h)
end

local PAINTERS = {
	visage = paintFace,
	haut = paintSkin("peau_haut"),
	bas = paintSkin("peau_bas"),
	oeil_g = paintEye("oeil_g"),
	oeil_d = paintEye("oeil_d"),
	frange = paintHair("frange")
}

local function getHairTexture(fiche)
	return string.sub(fiche.objets.coiffure, 4) .. "_cheveux"
end

function Compo.GetToken(fiche, kind)
	if kind == "cheveux" then return util.TableToJSON({fiche.cheveux, fiche.meches, fiche.objets.coiffure}) end
	if kind == "frange" then return util.TableToJSON({fiche.cheveux, fiche.meches}) end
	if kind == "oeil_g" or kind == "oeil_d" then return util.TableToJSON({fiche[kind], fiche.iris}) end

	local parts = {fiche.peau}
	for _, tattoo in ipairs(fiche.tatouages) do
		if Aeris.ZA.ANCHOR_BY_KEY[tattoo.ancre].sheet == kind then parts[#parts + 1] = tattoo end
	end
	if kind == "visage" then
		table.Add(parts, {
			fiche.cernes, fiche.joues, fiche.fard, fiche.levres, fiche.rousseur, fiche.grains
		})
	end

	return util.TableToJSON(parts)
end

function Compo.Paint(slot, kind, fiche)
	local sheet = Compo.GetSheet(slot, kind)
	local token = Compo.GetToken(fiche, kind)
	if sheet.token == token then return sheet end

	sheet.token = token
	local painter = PAINTERS[kind]
	if kind == "cheveux" then
		local texture = getHairTexture(fiche)
		painter = paintHair(texture)
		local bump = Material(PATH .. texture):GetTexture("$bumpmap")
		if bump then sheet.material:SetTexture("$bumpmap", bump) end
	end

	render.PushRenderTarget(sheet.target)
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
		painter(fiche, sheet)
		if kind == "visage" or kind == "haut" or kind == "bas" then
			for _, tattoo in ipairs(fiche.tatouages) do drawTattoo(tattoo, sheet, kind) end
		end
	cam.End2D()
	render.PopRenderTarget()

	return sheet
end



