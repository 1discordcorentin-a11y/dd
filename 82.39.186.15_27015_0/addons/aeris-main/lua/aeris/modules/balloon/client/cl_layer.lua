-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/client/cl_layer.lua
local FOLDER = "aeris/weather/"
local GOLDEN_ANGLE = 2.39996
local PUFFS = 120
local SIZE_MIN, SIZE_MAX = 260, 480
local RELIEF = 200
local PICTURES = 3
local BUMP_SIZE, DETAIL_SIZE = 330, 150
local HOLE_LOW, HOLE_HIGH = 0.2, 0.48
local EDGE_START = 0.72
local OPACITY = 0.86
local TURN = 0.012
local BOB = 14
local WISPS = 26
local WISP_TIME = 17
local WISP_RISE = 230
local WISP_OPACITY = 0.34
local RINGS, COLUMNS = 14, 48
local SHEET_EDGE = 0.7
local SORT_DELAY = 0.2
local MAX_DISTANCE = 5200
local EYE_MARGIN = 160
local BEHIND_MARGIN = 500
local BALLOON_CLASS = "ent_aeris_balloon"
local BALLOON_ABOVE = 160
local GAP_NEAR, GAP_FAR = 170, 330
local VALLEY = Vector(0.84, 0.88, 0.95)
local WHITE = Vector(1, 1, 1)

local SHEETS = {
	{lift = -190, size = 1100, alpha = 0.9, shade = 0.55, turn = 0.35, scroll = Vector(0.004, 0.002)},
	{lift = -110, size = 760, alpha = 0.8, shade = 0.74, turn = -0.5, scroll = Vector(-0.005, 0.004)},
	{lift = -40, size = 980, alpha = 0.55, shade = 0.92, turn = 0.8, scroll = Vector(0.007, -0.005)}
}

local tint = Color(255, 255, 255)
local scroll = Matrix()
local turned = Matrix()

local function makeMaterial(name)
	local material = CreateMaterial("aeris_balloon_" .. name, "UnlitGeneric", {
		["$basetexture"] = "color/white",
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$translucent"] = 1,
		["$nocull"] = 1
	})
	local picture = Material(FOLDER .. name .. ".png", "noclamp mips smooth")
	if not picture:IsError() then material:SetTexture("$basetexture", picture:GetTexture("$basetexture")) end

	return material
end

local mist, puffMaterials

function Aeris.Balloon.GetPuffMaterial(index)
	if not puffMaterials then
		puffMaterials = {}
		for picture = 1, PICTURES do puffMaterials[picture] = makeMaterial("nuages_volute_" .. picture) end
	end

	return puffMaterials[index % PICTURES + 1]
end

function Aeris.Balloon.GetCloudColor()
	return AerisArenes.GetCloudColor and AerisArenes.GetCloudColor() or WHITE
end

local function makePuff(crater, index)
	local noise, smoothstep = AerisArenes.Noise, AerisArenes.Smoothstep
	local angle = index * GOLDEN_ANGLE
	local reach = math.sqrt((index - 0.5) / PUFFS) * crater.cloudRadius
	local x, y = math.cos(angle) * reach, math.sin(angle) * reach
	local bump = noise(x / BUMP_SIZE + 7, y / BUMP_SIZE + 3)
	local detail = noise(x / DETAIL_SIZE + 1, y / DETAIL_SIZE + 9)
	local alpha = smoothstep(HOLE_LOW, HOLE_HIGH, bump)
		* (1 - smoothstep(crater.cloudRadius * EDGE_START, crater.cloudRadius, reach))
	local size = Lerp((detail + index * 0.37 % 1) / 2, SIZE_MIN, SIZE_MAX)

	return {
		angle = angle,
		reach = reach,
		lift = (bump - 0.3) * RELIEF + (detail - 0.5) * 60,
		size = size * (0.75 + 0.25 * alpha),
		alpha = alpha * OPACITY,
		shade = LerpVector(math.Clamp(bump * 1.5 - 0.1, 0, 1), VALLEY, WHITE),
		phase = index * 1.7,
		material = Aeris.Balloon.GetPuffMaterial(index),
		pos = Vector()
	}
end

local function makeWisp(crater, index)
	return {
		angle = index * GOLDEN_ANGLE * 1.7,
		reach = math.sqrt((index + 0.5) / WISPS) * crater.cloudRadius * 0.72,
		phase = index * 0.618 % 1,
		shade = WHITE,
		material = Aeris.Balloon.GetPuffMaterial(index),
		isWisp = true,
		pos = Vector()
	}
end

local function addSheetCorner(crater, sheet, ring, column)
	local fraction = ring / RINGS
	local angle = column / COLUMNS * math.pi * 2
	local x = math.cos(angle) * fraction * crater.cloudRadius
	local y = math.sin(angle) * fraction * crater.cloudRadius
	local shade = sheet.shade * 255
	mesh.Position(Vector(x, y, sheet.lift))
	mesh.TexCoord(0, x / sheet.size, y / sheet.size)
	mesh.Color(shade, shade, shade, (1 - AerisArenes.Smoothstep(SHEET_EDGE, 1, fraction)) * sheet.alpha * 255)
	mesh.AdvanceVertex()
end

local function buildSheet(crater, sheet)
	local built = Mesh()
	mesh.Begin(built, MATERIAL_QUADS, RINGS * COLUMNS)
	for ring = 1, RINGS do
		for column = 1, COLUMNS do
			addSheetCorner(crater, sheet, ring - 1, column - 1)
			addSheetCorner(crater, sheet, ring, column - 1)
			addSheetCorner(crater, sheet, ring, column)
			addSheetCorner(crater, sheet, ring - 1, column)
		end
	end
	mesh.End()

	return built
end

local function getLayer(crater)
	if crater.layer then return crater.layer end

	local layer = {
		center = Vector(crater.center.x, crater.center.y, crater.layerZ),
		puffs = {},
		sheets = {},
		nextSort = 0
	}
	for index = 1, PUFFS do
		local puff = makePuff(crater, index)
		if puff.alpha > 0.02 then layer.puffs[#layer.puffs + 1] = puff end
	end
	for index = 1, WISPS do layer.puffs[#layer.puffs + 1] = makeWisp(crater, index) end
	for index, sheet in ipairs(SHEETS) do layer.sheets[index] = buildSheet(crater, sheet) end
	crater.layer = layer

	return layer
end

local function drawSheets(layer, color, time)
	mist = mist or makeMaterial("nuages_brume")
	mist:SetVector("$color", color)
	for index, sheet in ipairs(SHEETS) do
		scroll:Identity()
		scroll:Translate(sheet.scroll * time)
		mist:SetMatrix("$basetexturetransform", scroll)
		turned:Identity()
		turned:Translate(layer.center)
		turned:SetAngles(Angle(0, time * sheet.turn % 360, 0))
		render.SetMaterial(mist)
		cam.PushModelMatrix(turned)
			layer.sheets[index]:Draw()
		cam.PopModelMatrix()
	end
end

local function movePuff(layer, puff, time)
	local angle = puff.angle + time * TURN
	local lift = puff.lift
	if puff.isWisp then
		local life = (puff.phase + time / WISP_TIME) % 1
		lift = 30 + life * WISP_RISE
		puff.size = 150 + 190 * life
		puff.alpha = math.sin(life * math.pi) * WISP_OPACITY
	else
		lift = lift + math.sin(time * 0.25 + puff.phase) * BOB
	end
	puff.pos:SetUnpacked(
		layer.center.x + math.cos(angle) * puff.reach,
		layer.center.y + math.sin(angle) * puff.reach,
		layer.center.z + lift
	)
end

local function sortPuffs(layer, eye)
	if layer.nextSort > RealTime() then return end

	layer.nextSort = RealTime() + SORT_DELAY
	for _, puff in ipairs(layer.puffs) do puff.distance = puff.pos:DistToSqr(eye) end
	table.sort(layer.puffs, function(a, b) return a.distance > b.distance end)
end

local function getDiver(crater)
	for _, balloon in ipairs(Aeris.GetByClass(BALLOON_CLASS)) do
		local pos = IsValid(balloon) and balloon:GetPos()
		local isDiving = pos and pos.z < crater.layerZ + BALLOON_ABOVE and pos.z > crater.bottomZ
		if isDiving and pos:Distance2DSqr(crater.center) < crater.radius ^ 2 then return pos end
	end
end

local function getAlpha(puff, diver)
	if not diver then return puff.alpha end

	return puff.alpha * AerisArenes.Smoothstep(GAP_NEAR, GAP_FAR, puff.pos:Distance2D(diver))
end

local function isVisible(crater, layer, eye)
	if eye.z < crater.layerZ - EYE_MARGIN then return false end

	local offset = layer.center - eye
	if offset:LengthSqr() > MAX_DISTANCE ^ 2 then return false end

	return offset:Dot(EyeAngles():Forward()) > -crater.cloudRadius - BEHIND_MARGIN
end

function Aeris.Balloon.DrawLayer(crater, eye)
	local layer = getLayer(crater)
	if not isVisible(crater, layer, eye) then return end

	local time, color, diver = CurTime(), Aeris.Balloon.GetCloudColor(), getDiver(crater)
	drawSheets(layer, color, time)
	for _, puff in ipairs(layer.puffs) do movePuff(layer, puff, time) end
	sortPuffs(layer, eye)
	for _, puff in ipairs(layer.puffs) do
		local shade = puff.shade
		tint:SetUnpacked(
			color.x * shade.x * 255, color.y * shade.y * 255, color.z * shade.z * 255, getAlpha(puff, diver) * 255
		)
		render.SetMaterial(puff.material)
		render.DrawSprite(puff.pos, puff.size, puff.size, tint)
	end
end

