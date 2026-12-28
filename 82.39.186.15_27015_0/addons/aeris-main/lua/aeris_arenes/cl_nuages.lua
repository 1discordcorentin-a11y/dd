-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_nuages.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local CONFIG = CITY.Clouds
local SCALE = 1 / 16
local NEAR, FAR = 1, 28800
local SUN = Vector(0.3, -0.2, 0.93)
local AMBIENT, DIFFUSE = 0.5, 0.52
local VALLEY = Vector(0.74, 0.82, 0.94)
local SLOPE_STEP = 120
local MIST_RADIUS = 50
local OVERCAST = 0.45
local DUSK_SHARE = 0.6
local WHITE = Vector(1, 1, 1)
local HAZE = Vector(0.78, 0.87, 1)
local HAZE_END = 90000
local PICTURES = 2

local noise, smoothstep = AerisArenes.Noise, AerisArenes.Smoothstep
local cvEnabled = CreateClientConVar("aeris_nuages", "1", true, false, "Mer de nuages autour de la ville (0 ou 1)", 0, 1)

local layers
local viewOrigin = Vector()
local color = Vector()
local mistColor = Color(255, 255, 255)

hook.Add("RenderScene", "aeris/arenes/clouds-view-origin", function(origin) viewOrigin = origin end)

local function billow(x, y)
	return math.abs(noise(x, y) * 2 - 1)
end

local function cloudHeight(x, y)
	local u, v = x / CONFIG.Size, y / CONFIG.Size
	local puffs = billow(u, v) * 0.6 + billow(u * 2.3 + 5, v * 2.3) * 0.28 + billow(u * 5.1, v * 5.1 + 9) * 0.12

	return puffs * CONFIG.Height, puffs
end

local function makePoint(ring, column)
	local distance = CONFIG.Near * CONFIG.Growth ^ (ring - 1)
	local yaw = column / CONFIG.Columns * math.pi * 2
	local x, y = math.cos(yaw) * distance, math.sin(yaw) * distance
	local height, puffs = cloudHeight(x, y)
	local step = math.max(SLOPE_STEP, distance * 0.02)
	local normal = Vector(height - cloudHeight(x + step, y), height - cloudHeight(x, y + step), step)
	normal:Normalize()
	local light = AMBIENT + DIFFUSE * math.max(normal:Dot(SUN), 0)
	local shade = LerpVector(math.min(puffs * 1.8, 1), VALLEY, WHITE) * math.min(light, 1)

	return {x = x, y = y, z = CONFIG.Z + height, shade = shade, distance = distance}
end

local function makePoints()
	local rows = {}
	for ring = 1, CONFIG.Rings do
		local row = {}
		for column = 0, CONFIG.Columns - 1 do row[column] = makePoint(ring, column) end
		row[CONFIG.Columns] = row[0]
		rows[ring] = row
	end

	return rows
end

local function getAlpha(distance)
	return 255 * (1 - smoothstep(CONFIG.FadeStart, CONFIG.FadeEnd, distance))
end

local function buildSheet()
	local rows = makePoints()
	local built = Mesh()
	mesh.Begin(built, MATERIAL_QUADS, (CONFIG.Rings - 1) * CONFIG.Columns)
	for ring = CONFIG.Rings - 1, 1, -1 do
		for column = 0, CONFIG.Columns - 1 do
			for corner = 0, 3 do
				local outer = (corner == 1 or corner == 2) and 1 or 0
				local point = rows[ring + outer][column + (corner >= 2 and 1 or 0)]
				local shade = point.shade * 255
				mesh.Position(Vector(point.x, point.y, point.z) * SCALE)
				mesh.TexCoord(0, point.x / CONFIG.TextureSize, point.y / CONFIG.TextureSize)
				mesh.Color(shade.x, shade.y, shade.z, getAlpha(point.distance))
				mesh.AdvanceVertex()
			end
		end
	end
	mesh.End()

	return built
end

local function addHeap(row, index)
	local config = CONFIG.Heaps
	local seed = row * 31 + index
	local spread = util.SharedRandom("nuages_ecart", -0.5, 0.5, seed)
	local yaw = (index + row * 0.5 + spread) / config.PerRow * math.pi * 2
	local distance = config.Near * config.Growth ^ (row - 1) * util.SharedRandom("nuages_distance", 0.92, 1.08, seed)
	local width = distance * config.Width * util.SharedRandom("nuages_taille", 0.6, 1.25, seed)
	local picture = math.floor(util.SharedRandom("nuages_image", 0, PICTURES * PICTURES, seed))
	local left, top = picture % PICTURES, math.floor(picture / PICTURES)
	local isFlipped = util.SharedRandom("nuages_sens", 0, 1, seed) > 0.5
	local center = Vector(math.cos(yaw), math.sin(yaw), 0) * distance
	center.z = CONFIG.Z + CONFIG.Height * 0.5 - width * config.Sink
	local side = Vector(-math.sin(yaw), math.cos(yaw), 0) * width / 2

	local shade = LerpVector(math.min(distance / HAZE_END, 1), WHITE, HAZE) * 255

	for corner = 0, 3 do
		local isRight, isTop = corner == 1 or corner == 2, corner >= 2
		local pos = center + side * (isRight and 1 or -1)
		if isTop then pos.z = pos.z + width / 2 end
		local across = isRight ~= isFlipped and 1 or 0
		mesh.Position(pos * SCALE)
		mesh.TexCoord(0, (left + across) / PICTURES, (top + (isTop and 0 or 1)) / PICTURES)
		mesh.Color(shade.x, shade.y, shade.z, getAlpha(distance))
		mesh.AdvanceVertex()
	end
end

local function buildHeaps()
	local config = CONFIG.Heaps
	local built = Mesh()
	mesh.Begin(built, MATERIAL_QUADS, config.Rows * config.PerRow)
	for row = config.Rows, 1, -1 do
		for index = 1, config.PerRow do addHeap(row, index) end
	end
	mesh.End()

	return built
end

local function makeMaterial(name)
	local material = CreateMaterial("aeris_nuages_" .. name, "UnlitGeneric", {
		["$basetexture"] = "color/white",
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$translucent"] = 1,
		["$nocull"] = 1,
		["$nofog"] = 1
	})
	local picture = Material("aeris/weather/" .. name .. ".png", "noclamp mips smooth")
	if picture:IsError() == false then material:SetTexture("$basetexture", picture:GetTexture("$basetexture")) end

	return material
end

local function buildLayers()
	return {
		{mesh = buildSheet(), material = makeMaterial("nuages"), turn = CONFIG.Turn, isSolid = true},
		{mesh = buildHeaps(), material = makeMaterial("nuages_amas"), turn = CONFIG.Heaps.Turn}
	}
end

function AerisArenes.GetCloudColor()
	local state = Aeris.Weather.State
	color:Set(LerpVector(state.daylight, CONFIG.Night, CONFIG.Day))
	color:Set(LerpVector(state.dusk * DUSK_SHARE, color, CONFIG.Dusk))
	color:Mul(1 - OVERCAST * state.dark)
	mistColor:SetUnpacked(color.x * 255, color.y * 255, color.z * 255, 255)

	return color
end

local turned = Matrix()

local function drawLayer(layer)
	turned:Identity()
	turned:SetAngles(Angle(0, CurTime() * layer.turn % 360, 0))
	layer.material:SetVector("$color", color)
	render.SetMaterial(layer.material)
	render.OverrideDepthEnable(layer.isSolid == true, true)
	cam.PushModelMatrix(turned)
		layer.mesh:Draw()
	cam.PopModelMatrix()
end

local function drawMist(view, amount)
	mistColor.a = amount * 255
	render.OverrideDepthEnable(true, false)
	cam.Start3D(vector_origin, view.angles, view.fov, 0, 0, ScrW(), ScrH(), NEAR, MIST_RADIUS * 2)
		render.SetColorMaterial()
		render.CullMode(MATERIAL_CULLMODE_CW)
		render.DrawSphere(vector_origin, MIST_RADIUS, 8, 8, mistColor)
		render.CullMode(MATERIAL_CULLMODE_CCW)
	cam.End3D()
end

local function getMist()
	if viewOrigin:Length2D() < CITY.Radius then return 0 end

	return math.Clamp((CONFIG.Z + CONFIG.MistHeight - viewOrigin.z) / CONFIG.MistHeight, 0, 1)
end

function AerisArenes.BlendCloudFog(finish, density, red, green, blue)
	local amount = cvEnabled:GetBool() and AerisArenes.OutdoorFloor == CITY.Floor and getMist() or 0

	return Lerp(amount, finish, CONFIG.MistEnd), Lerp(amount, density, 1),
		Lerp(amount, red, mistColor.r), Lerp(amount, green, mistColor.g), Lerp(amount, blue, mistColor.b)
end

function AerisArenes.DrawClouds()
	if cvEnabled:GetBool() == false or AerisArenes.OutdoorFloor ~= CITY.Floor then return end

	layers = layers or buildLayers()
	AerisArenes.GetCloudColor()
	local view = render.GetViewSetup(true)
	render.FogMode(MATERIAL_FOG_NONE)
	cam.Start3D(viewOrigin * SCALE, view.angles, view.fov, 0, 0, ScrW(), ScrH(), NEAR, FAR)
		for _, layer in ipairs(layers) do drawLayer(layer) end
	cam.End3D()

	local mist = getMist()
	if mist > 0 then drawMist(view, mist) end
	render.OverrideDepthEnable(false, false)
	render.ClearDepth()
end

