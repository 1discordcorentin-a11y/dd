-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/za_sheet.lua
Aeris.ZA.Sheet = Aeris.ZA.Sheet or {}

local Sheet = Aeris.ZA.Sheet
local CONFIG = Aeris.ZA.Config
local MAX_BYTES = 16384
local MAX_JSON_BYTES = 65536
local SIZE_MIN, SIZE_MAX, OFFSET_MAX = 1, 16, 6
local WHITE = {255, 255, 255}

local function pack(color)
	return {color.r, color.g, color.b}
end

local function byList(list, key)
	local map = {}
	for _, entry in ipairs(list) do map[entry[key]] = entry end

	return map
end

Aeris.ZA.ANCHOR_BY_KEY = byList(Aeris.ZA.ANCHORS, "key")
Aeris.ZA.MOTIF_BY_KEY = byList(Aeris.ZA.MOTIFS, "key")
Aeris.ZA.ITEM_BY_ID = {}
for slot, data in pairs(Aeris.ZA.SLOTS) do
	for index, item in ipairs(data.items) do
		item.slot, item.index = slot, index
		Aeris.ZA.ITEM_BY_ID[item.id] = item
	end
end

function Sheet.New(sex)
	local palettes = Aeris.ZA.PALETTES
	local isWoman = sex == "f"

	return {
		sexe = isWoman and "f" or "m",
		taille = CONFIG.HeightDefault,
		visage = isWoman and 1 or 0,
		peau = pack(palettes.peau[3]),
		formes = {},
		oeil_g = pack(palettes.yeux[isWoman and 6 or 2]),
		oeil_d = pack(palettes.yeux[isWoman and 6 or 2]),
		iris = 0,
		sourcils = 2,
		sourcils_couleur = pack(palettes.cheveux[2]),
		cils = isWoman and 2 or 1,
		levres = {couleur = pack(palettes.levres[1]), force = isWoman and 0.5 or 0},
		fard = {couleur = pack(palettes.fard[1]), force = 0},
		joues = {couleur = pack(palettes.fard[1]), force = 0},
		cernes = 0,
		rousseur = 0,
		grains = {},
		cheveux = pack(palettes.cheveux[2]),
		meches = pack(palettes.cheveux[2]),
		frange = isWoman and 2 or 1,
		tatouages = {},
		objets = {
			haut = isWoman and "upb0003_00" or "upb0017_00",
			bas = isWoman and "lwb0008_00" or "lwb0000_00",
			chaussures = isWoman and "p0_ftw0017_00" or "p0_ftw0010_00",
			jambes = isWoman and "p0_lgw0004_00" or "p0_lgw0000_00",
			coiffure = isWoman and "p0_hrs0009_00" or "p0_hrs0001_00",
			gants = "p0_glv0000_00"
		},
		teintes = {}
	}
end

local function readNumber(value, min, max, default)
	value = tonumber(value)
	if not value or value ~= value then return default end

	return math.Clamp(value, min, max)
end

local function readIndex(value, min, max, default)
	return math.floor(readNumber(value, min, max, default))
end

local function readColor(value, default)
	if not istable(value) then return default end

	local color = {}
	for i = 1, 3 do color[i] = readIndex(value[i], 0, 255, default[i]) end

	return color
end

local function toSkinTone(color)
	local nearest, best = nil, math.huge
	for _, tone in ipairs(Aeris.ZA.PALETTES.peau) do
		local gap = (color[1] - tone.r) ^ 2 + (color[2] - tone.g) ^ 2 + (color[3] - tone.b) ^ 2
		if gap < best then nearest, best = tone, gap end
	end

	return pack(nearest)
end

local function readPaint(value, default)
	value = istable(value) and value or {}

	return {couleur = readColor(value.couleur, default.couleur), force = readNumber(value.force, 0, 1, default.force)}
end

local function readShapes(value)
	local shapes = {}
	if not istable(value) then return shapes end

	for _, shape in ipairs(Aeris.ZA.SHAPES) do
		local weight = readNumber(value[shape.key], -1, 1, 0)
		if math.abs(weight) > 0.004 then shapes[shape.key] = math.Round(weight, 2) end
	end

	return shapes
end

function Sheet.ReadTattoo(value)
	if not istable(value) then return end
	if not Aeris.ZA.MOTIF_BY_KEY[value.motif] or not Aeris.ZA.ANCHOR_BY_KEY[value.ancre] then return end

	return {
		motif = value.motif,
		ancre = value.ancre,
		taille = readNumber(value.taille, SIZE_MIN, SIZE_MAX, 4),
		angle = readNumber(value.angle, -180, 180, 0),
		x = readNumber(value.x, -OFFSET_MAX, OFFSET_MAX, 0),
		y = readNumber(value.y, -OFFSET_MAX, OFFSET_MAX, 0),
		couleur = readColor(value.couleur, pack(Aeris.ZA.PALETTES.encre[1])),
		force = readNumber(value.force, 0.1, 1, 0.9)
	}
end

local function readTattoos(value)
	local tattoos = {}
	if not istable(value) then return tattoos end

	for i = 1, CONFIG.MaxTattoos do
		local tattoo = Sheet.ReadTattoo(value[i])
		if tattoo then tattoos[#tattoos + 1] = tattoo end
	end

	return tattoos
end

local function readItems(value, default)
	local items = {}
	value = istable(value) and value or {}
	for slot, data in pairs(Aeris.ZA.SLOTS) do
		local item = isstring(value[slot]) and Aeris.ZA.ITEM_BY_ID[value[slot]]
		if item and item.slot == slot then
			items[slot] = item.id
		elseif not data.optional then
			items[slot] = default[slot]
		end
	end

	return items
end

local function readMoles(value)
	local moles = {}
	if not istable(value) then return moles end

	for i = 1, #Aeris.ZA.MOLES do
		if value[i] == true then moles[i] = true else moles[i] = false end
	end

	return moles
end

local function readTints(value)
	local tints = {}
	if not istable(value) then return tints end

	for slot in pairs(Aeris.ZA.SLOTS) do
		if istable(value[slot]) then tints[slot] = readColor(value[slot], WHITE) end
	end

	return tints
end

function Sheet.Clean(value)
	if not istable(value) then return end

	local default = Sheet.New(value.sexe)

	return {
		sexe = default.sexe,
		taille = readNumber(value.taille, CONFIG.HeightMin, CONFIG.HeightMax, default.taille),
		visage = readIndex(value.visage, 0, #Aeris.ZA.EYE_SHAPES - 1, default.visage),
		peau = toSkinTone(readColor(value.peau, default.peau)),
		formes = readShapes(value.formes),
		oeil_g = readColor(value.oeil_g, default.oeil_g),
		oeil_d = readColor(value.oeil_d, default.oeil_d),
		iris = readIndex(value.iris, 0, #Aeris.ZA.IRIS - 1, 0),
		sourcils = readIndex(value.sourcils, 1, #Aeris.ZA.BROWS, default.sourcils),
		sourcils_couleur = readColor(value.sourcils_couleur, default.sourcils_couleur),
		cils = readIndex(value.cils, 1, #Aeris.ZA.LASHES, default.cils),
		levres = readPaint(value.levres, default.levres),
		fard = readPaint(value.fard, default.fard),
		joues = readPaint(value.joues, default.joues),
		cernes = readNumber(value.cernes, 0, 1, 0),
		rousseur = readIndex(value.rousseur, 0, #Aeris.ZA.FRECKLES - 1, 0),
		grains = readMoles(value.grains),
		cheveux = readColor(value.cheveux, default.cheveux),
		meches = readColor(value.meches, default.meches),
		frange = readIndex(value.frange, 0, #Aeris.ZA.BANGS - 1, default.frange),
		tatouages = readTattoos(value.tatouages),
		objets = readItems(value.objets, default.objets),
		teintes = readTints(value.teintes)
	}
end

function Sheet.FromLegacy(draft)
	local sheet = Sheet.New(draft.gender == "female" and "f" or "m")
	local face = Aeris.CharacterCreator.Config.Trainer.Face
	local hair = face.HairColors[draft.hairColor or 1] or face.HairColors[1]
	sheet.peau = toSkinTone(pack(face.SkinTones[draft.skin or 1] or face.SkinTones[1]))
	sheet.cheveux, sheet.meches, sheet.sourcils_couleur = pack(hair), pack(hair), pack(hair)
	if draft.height then
		sheet.taille = math.Clamp(draft.height / Aeris.ZA.CM_PER_SCALE, CONFIG.HeightMin, CONFIG.HeightMax)
	end

	return sheet
end

function Sheet.Copy(sheet)
	return Sheet.Clean(table.Copy(sheet))
end

function Sheet.IsFree(id)
	return Aeris.ZA.ITEM_BY_ID[id].source == nil
end

function Sheet.StripReserved(sheet, current)
	local default = Sheet.New(sheet.sexe).objets
	for slot, id in pairs(sheet.objets) do
		if not Sheet.IsFree(id) and current.objets[slot] ~= id then sheet.objets[slot] = default[slot] end
	end

	return sheet
end

function Sheet.GetHeight(sheet)
	return math.Round(sheet.taille * Aeris.ZA.CM_PER_SCALE)
end

local packed = setmetatable({}, {__mode = "k"})

function Sheet.Write(sheet)
	local data = packed[sheet]
	if not data then
		data = util.Compress(util.TableToJSON(sheet))
		packed[sheet] = data
	end
	net.WriteUInt(#data, 16)
	net.WriteData(data, #data)
end

function Sheet.Read()
	local size = net.ReadUInt(16)
	if size == 0 or size > MAX_BYTES then return end

	local json = util.Decompress(net.ReadData(size), MAX_JSON_BYTES)

	return json and Sheet.Clean(util.JSONToTable(json))
end

function Sheet.GetHeadModel(sheet)
	return Aeris.ZA.MODELS .. "tete_" .. sheet.sexe .. sheet.visage .. ".mdl"
end

