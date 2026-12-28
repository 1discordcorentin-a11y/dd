-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_horizon.lua
local CONFIG = AerisArenes.FAR
local VEIL_RADIUS = 27500
local VEIL_SIDES, VEIL_OVERLAP = 48, 0.95

local ETAGE = "models/aeris/etage2/"
local HAZE = Color(170, 208, 232)

local ISLETS = {
	{model = ETAGE .. "rocher_mer_05.mdl", pos = Vector(-30000, -9000, -3190), yaw = 20, size = 5},
	{model = ETAGE .. "rocher_mer_06.mdl", pos = Vector(-32500, -10500, -3150), yaw = 120, size = 4},
	{model = ETAGE .. "rocher_mer_06.mdl", pos = Vector(-27000, 7000, -3150), yaw = 60, size = 5},
	{model = ETAGE .. "rocher_mer_05.mdl", pos = Vector(-41000, 1500, -3250), yaw = 200, size = 8},
	{model = ETAGE .. "rocher_mer_05.mdl", pos = Vector(-12000, -33000, -3190), yaw = 80, size = 6},
	{model = ETAGE .. "rocher_mer_06.mdl", pos = Vector(-15500, -31000, -3150), yaw = 10, size = 4},
	{model = ETAGE .. "rocher_mer_06.mdl", pos = Vector(-1000, -38000, -3200), yaw = 300, size = 7},
	{model = ETAGE .. "rocher_mer_05.mdl", pos = Vector(-29000, -28000, -3220), yaw = 150, size = 7},
	{model = ETAGE .. "phare_du_port.mdl", pos = Vector(-29500, -8500, -2850), yaw = 40, size = 1.4},
}

local SAILS = {
	{
		model = ETAGE .. "voilier_cotier.mdl",
		center = Vector(-23500, -4000, -3034),
		radius = 4200,
		period = 560,
		size = 1.6,
	},
	{
		model = ETAGE .. "voilier_cotier.mdl",
		center = Vector(-9000, -24500, -3034),
		radius = 5200,
		period = 700,
		size = 1.6,
	},
}

local function makeMaterial(name, extra)
	return CreateMaterial("aeris_lointain_mer_" .. name, "UnlitGeneric", table.Merge({
		["$basetexture"] = "color/white",
		["$vertexcolor"] = 1,
		["$nocull"] = 1
	}, extra))
end

local VEIL = makeMaterial("brume", {["$nofog"] = 1, ["$ignorez"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1})

local function buildVeil(scale)
	local built = Mesh()
	local finish = CONFIG.SeaHazeEnd * scale
	local bands = {{CONFIG.SeaHazeStart * scale, finish}, {finish * VEIL_OVERLAP, VEIL_RADIUS}}
	mesh.Begin(built, MATERIAL_QUADS, #bands * VEIL_SIDES)
	for index, band in ipairs(bands) do
		for side = 0, VEIL_SIDES - 1 do
			for corner = 0, 3 do
				local isOuter = corner == 1 or corner == 2
				local radius = isOuter and band[2] or band[1]
				local yaw = (corner >= 2 and side + 1 or side) / VEIL_SIDES * math.pi * 2
				mesh.Position(Vector(math.cos(yaw) * radius, math.sin(yaw) * radius, 0))
				mesh.TexCoord(0, 0, 0)
				mesh.Color(255, 255, 255, (index > 1 or isOuter) and 255 or 0)
				mesh.AdvanceVertex()
			end
		end
	end
	mesh.End()

	return built
end

local CORNERS = {{1, 1}, {-1, 1}, {-1, -1}, {1, -1}, {1, 1}}

local function buildSea(scale, size, fade)
	local built = Mesh()
	local rings = CONFIG.SeaRings
	mesh.Begin(built, MATERIAL_QUADS, (#rings - 1) * 4)
	for ring = 1, #rings - 1 do
		for side = 1, 4 do
			for corner = 0, 3 do
				local half = rings[(corner == 1 or corner == 2) and ring + 1 or ring]
				local shine = fade and math.min(fade / half, 1) ^ 2 * 255 or 255
				local sign = CORNERS[corner >= 2 and side + 1 or side]
				local x, y = sign[1] * half, sign[2] * half
				mesh.Position(Vector(x, y, CONFIG.SeaZ) * scale)
				mesh.TexCoord(0, x / size, -y / size)
				mesh.Color(shine, shine, shine, 255)
				mesh.AdvanceVertex()
			end
		end
	end
	mesh.End()

	return built
end

local function buildSeaLayers(scale)
	local color = CONFIG.SeaColor
	local layers = {{
		mesh = buildSea(scale, 1),
		material = makeMaterial("eau", {}),
		color = Vector(color.r, color.g, color.b) / 255
	}}
	for index, cells in ipairs(CONFIG.SeaCells) do
		layers[#layers + 1] = {
			mesh = buildSea(scale, cells.size, CONFIG.SeaCellsFade),
			color = cells.color,
			material = makeMaterial("mailles" .. index, {
				["$basetexture"] = "pokemon/eau/cells",
				["$additive"] = 1,
				Proxies = {
					TextureScroll = {
						texturescrollvar = "$basetexturetransform",
						texturescrollrate = cells.rate,
						texturescrollangle = cells.angle
					}
				}
			})
		}
	end

	return layers
end

local seaLayers, veil
local models = {}

local function drawModel(key, data, pos, yaw, scale)
	local entity = models[key]
	if not IsValid(entity) then
		entity = ClientsideModel(data.model, RENDERGROUP_OTHER)
		if not IsValid(entity) then return end

		entity:SetNoDraw(true)
		entity:SetModelScale(data.size * scale)
		models[key] = entity
	end

	entity:SetRenderOrigin(pos * scale)
	entity:SetRenderAngles(Angle(0, yaw, 0))
	entity:SetupBones()
	entity:DrawModel()
end

function AerisArenes.DrawIslets(shade, scale)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.75, 0.82, 0.9)
	render.SetColorModulation(HAZE.r / 255 * shade.x, HAZE.g / 255 * shade.y, HAZE.b / 255 * shade.z)
	for index, islet in ipairs(ISLETS) do
		drawModel(index, islet, islet.pos, islet.yaw, scale)
	end

	for index, sail in ipairs(SAILS) do
		local angle = CurTime() / sail.period * 360
		local offset = Angle(0, angle, 0):Forward() * sail.radius
		drawModel("sail" .. index, sail, sail.center + offset, angle + 90, scale)
	end

	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)
end

local function drawSeaLayers(shade, scale)
	seaLayers = seaLayers or buildSeaLayers(scale)
	for _, layer in ipairs(seaLayers) do
		layer.material:SetVector("$color", layer.color * shade)
		render.SetMaterial(layer.material)
		layer.mesh:Draw()
	end
end

local function mixTint(color, tint)
	return Lerp(tint.a / 255, color.x, tint.r / 255), Lerp(tint.a / 255, color.y, tint.g / 255),
		Lerp(tint.a / 255, color.z, tint.b / 255)
end

local haze = Vector()

local function drawVeil(eye, scale)
	veil = veil or buildVeil(scale)
	local color = CONFIG.SeaHaze
	haze:SetUnpacked(color.r / 255, color.g / 255, color.b / 255)
	for _, tint in ipairs(Aeris.Weather.State.skyTints) do
		haze:SetUnpacked(mixTint(haze, tint))
	end

	local center = Matrix()
	center:SetTranslation(Vector(eye.x, eye.y, CONFIG.SeaZ) * scale)
	VEIL:SetVector("$color", haze)
	render.SetMaterial(VEIL)
	cam.PushModelMatrix(center)
		veil:Draw()
	cam.PopModelMatrix()
end

local function multiplySea(tint)
	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
	cam.Start2D()
		surface.SetDrawColor(tint.x * 255, tint.y * 255, tint.z * 255)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
	render.OverrideBlend(false)
end

local function startMask()
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
end

function AerisArenes.DrawFarSea(eye, shade, tint, scale, near, far)
	startMask()
	local isWavy = Aeris.Waves.DrawFar(eye, near / scale, far / scale, CONFIG.SeaRings)
	if not isWavy then drawSeaLayers(shade, scale) end

	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	if isWavy and tint.x < 1 then multiplySea(tint) end
	render.OverrideDepthEnable(false, false)
	drawVeil(eye, scale)
	render.SetStencilEnable(false)
end

