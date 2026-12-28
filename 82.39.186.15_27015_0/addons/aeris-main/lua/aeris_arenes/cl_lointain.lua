-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_lointain.lua
if game.GetMap() ~= AerisArenes.MAP then return end

local CONFIG = AerisArenes.FAR
local SCALE = 1 / 16
local NEAR, FAR = 1, 28800
local SUN = Vector(0.45, -0.3, 0.84)
local AMBIENT, DIFFUSE = 0.55, 0.5
local BLUR_SAMPLES = 8
local BLUR_NEAR, BLUR_GROWTH, BLUR_MAX = 500, 0.12, 4000
local TRACE_INSET, TRACE_STEP = 90, 200
local SINK = 30
local BACKDROP_DROP = 1500

local clamp, floor = math.Clamp, math.floor
local min, max, abs = math.min, math.max, math.abs

local function smoothstep(low, high, value)
	local fraction = clamp((value - low) / (high - low), 0, 1)

	return fraction * fraction * (3 - 2 * fraction)
end

AerisArenes.Smoothstep = smoothstep

local function hash(x, y)
	local value = math.sin(x * 127.1 + y * 311.7) * 43758.5453

	return value - floor(value)
end

local function noise(x, y)
	local cellX, cellY = floor(x), floor(y)
	local fx, fy = smoothstep(0, 1, x - cellX), smoothstep(0, 1, y - cellY)
	local low = Lerp(fx, hash(cellX, cellY), hash(cellX + 1, cellY))
	local high = Lerp(fx, hash(cellX, cellY + 1), hash(cellX + 1, cellY + 1))

	return Lerp(fy, low, high)
end

AerisArenes.Noise = noise

local function ridge(x, y)
	return 1 - abs(noise(x, y) * 2 - 1)
end

local SHAPES = {
	hills = function(x, y)
		return noise(x, y) * 0.7 + noise(x * 2.3, y * 2.3) * 0.3
	end,
	peaks = function(x, y)
		local height = ridge(x, y) * 0.6 + ridge(x * 2.1 + 7, y * 2.1) * 0.27 + ridge(x * 4.3, y * 4.3 + 3) * 0.13

		return height * height * 1.25
	end,
	mesas = function(x, y)
		local value = noise(x, y) * 0.75 + noise(x * 2.7, y * 2.7) * 0.25

		return smoothstep(0.42, 0.48, value) * 0.45 + smoothstep(0.58, 0.63, value) * 0.4
			+ noise(x * 5, y * 5) * 0.08
	end,
	dunes = function(x, y)
		local bend = noise(x * 0.6, y * 0.6) * 5

		return ridge(x * 0.8 + bend, y * 0.35) * 0.6 + noise(x, y) * 0.4
	end
}

local function squarePoint(column, half)
	local side = column / CONFIG.Columns * 4
	local along = (side % 1) * 2 - 1
	local index = floor(side) % 4
	if index == 0 then return half, along * half end
	if index == 1 then return -along * half, half end
	if index == 2 then return -half, -along * half end

	return along * half, -half
end

local function biomeWeights(level, x, y, distance)
	local grid = AerisArenes[level.grid]
	local radius = min(BLUR_NEAR + distance * BLUR_GROWTH, BLUR_MAX)
	local weights = {}
	for index = 1, BLUR_SAMPLES do
		local angle = index / BLUR_SAMPLES * math.pi * 2
		local reach = radius * (index % 2 == 0 and 1 or 0.45)
		local column = floor((x + math.cos(angle) * reach - grid.origin) / grid.cell) + 1
		local row = floor((y + math.sin(angle) * reach - grid.origin) / grid.cell) + 1
		column, row = clamp(column, 1, grid.size), clamp(row, 1, grid.size)
		local letter = grid.rows[row]:sub(column, column)
		weights[letter] = (weights[letter] or 0) + 1 / BLUR_SAMPLES
	end

	return weights
end

local function mapHeight(level, column, distance)
	local x, y = squarePoint(column, CONFIG.Border + min(distance, -TRACE_INSET))
	local bottom = Vector(x, y, level.base - BACKDROP_DROP)
	for z = level.top, level.base, -TRACE_STEP do
		local trace = util.TraceLine({start = Vector(x, y, z), endpos = bottom, mask = MASK_SOLID_BRUSHONLY})
		if trace.StartSolid == false and trace.DispFlags ~= 0 then return trace.HitPos.z - SINK end
	end

	return level.base
end

local function biomeHeight(level, name, x, y, distance)
	local biome = CONFIG.Biomes[name]
	if biome.shape == "sea" then return CONFIG.SeaZ + CONFIG.SeaBed - max(distance, 0) * CONFIG.SeaBedSlope end

	local rise = smoothstep(-2000, CONFIG.Rise, distance)

	return level.base + SHAPES[biome.shape](x / biome.size, y / biome.size) * biome.height * rise
end

local function buildPoints(level)
	local rows = {}
	for ring, distance in ipairs(CONFIG.Rings) do
		local row = {}
		local join = smoothstep(0, CONFIG.Join, distance)
		for column = 0, CONFIG.Columns - 1 do
			local x, y = squarePoint(column, CONFIG.Border + distance)
			local weights = biomeWeights(level, x, y, max(distance, 0))
			local height = 0
			for _, name in ipairs(level.biomes) do
				local weight = weights[CONFIG.Biomes[name].letter] or 0
				if weight > 0 then height = height + weight * biomeHeight(level, name, x, y, distance) end
			end
			local edge = distance <= 0 and mapHeight(level, column, distance) or rows[ring - 1][column].edge
			row[column] = {pos = Vector(x, y, Lerp(join, edge, height)), edge = edge, weights = weights}
		end
		row[CONFIG.Columns] = row[0]
		rows[ring] = row
	end

	return rows
end

local function shadePoints(rows)
	for ring, row in ipairs(rows) do
		local inner, outer = rows[max(ring - 1, 1)], rows[min(ring + 1, #rows)]
		for column = 0, CONFIG.Columns - 1 do
			local along = row[(column + 1) % CONFIG.Columns].pos - row[(column - 1) % CONFIG.Columns].pos
			local normal = (outer[column].pos - inner[column].pos):Cross(along)
			normal:Normalize()
			local point = row[column]
			point.slope = 1 - normal.z
			point.light = AMBIENT + DIFFUSE * max(normal:Dot(SUN), 0)
		end
	end
end

local function vertex(point, column, distance, alpha, isCliff)
	local shade = min(point.light, 1) * 255
	local pos = point.pos
	mesh.Position(pos * SCALE)
	if isCliff then
		mesh.TexCoord(0, column / CONFIG.Columns * 128, -pos.z / CONFIG.TextureSize)
	else
		mesh.TexCoord(0, pos.x / CONFIG.TextureSize, pos.y / CONFIG.TextureSize)
	end
	mesh.Color(shade, shade, shade, alpha * 255 * (1 - smoothstep(CONFIG.FadeStart, CONFIG.FadeEnd, distance)))
	mesh.AdvanceVertex()
end

local function buildLayer(rows, material, isCliff, alphaAt, first, last)
	local cells = {}
	for ring = last, first, -1 do
		for column = 0, CONFIG.Columns - 1 do
			local a, b = rows[ring][column], rows[ring + 1][column]
			local c, d = rows[ring + 1][column + 1], rows[ring][column + 1]
			if max(alphaAt(a), alphaAt(b), alphaAt(c), alphaAt(d)) > 0 then cells[#cells + 1] = {ring, column} end
		end
	end
	if #cells == 0 then return end

	local built = Mesh(material)
	mesh.Begin(built, MATERIAL_QUADS, #cells)
	for _, cell in ipairs(cells) do
		local ring, column = cell[1], cell[2]
		for corner = 0, 3 do
			local outer = (corner == 1 or corner == 2) and 1 or 0
			local side = corner >= 2 and 1 or 0
			local point = rows[ring + outer][column + side]
			vertex(point, column + side, CONFIG.Rings[ring + outer], alphaAt(point), isCliff)
		end
	end
	mesh.End()

	return built
end

local function makeMaterial(texture)
	return CreateMaterial("aeris_lointain_" .. texture:gsub("/", "_"), "UnlitGeneric", {
		["$basetexture"] = texture,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$translucent"] = 1,
		["$nocull"] = 1
	})
end

local function buildTerrain(level, rows, first, last)
	local layers, covered = {}, {}
	local function addLayer(texture, isCliff, alphaAt)
		local material = makeMaterial(texture)
		local built = buildLayer(rows, material, isCliff, alphaAt, first, last)
		if built then layers[#layers + 1] = {mesh = built, material = material} end
	end

	for _, name in ipairs(level.biomes) do
		local biome = CONFIG.Biomes[name]
		if not biome.ground then continue end

		local letters = table.Copy(covered)
		covered[#covered + 1] = biome.letter
		addLayer(biome.ground, false, function(point)
			local weight = point.weights[biome.letter] or 0
			if weight <= 0 then return 0 end

			local total = weight
			for _, letter in ipairs(letters) do total = total + (point.weights[letter] or 0) end

			return weight / total
		end)
	end
	for _, name in ipairs(level.biomes) do
		local biome = CONFIG.Biomes[name]
		if not biome.cliff then continue end

		addLayer(biome.cliff, true, function(point)
			return (point.weights[biome.letter] or 0) * smoothstep(biome.slope[1], biome.slope[2], point.slope)
		end)
	end

	return layers
end

local terrains = {}
local viewOrigin = Vector()
hook.Add("RenderScene", "aeris/arenes/view-origin", function(origin) viewOrigin = origin end)

local tint, shade = Vector(), Vector()

local function updateShade(state)
	local lighting = Aeris.Weather.Config.Lighting
	local light = lighting.Enabled and Lerp(state.daylight, lighting.NightLevel / lighting.DayLevel, 1) or 1
	local night, color = Aeris.Weather.GetNight(), Aeris.Weather.Config.Night.Tint
	tint:SetUnpacked(Lerp(night, 1, color.r / 255), Lerp(night, 1, color.g / 255), Lerp(night, 1, color.b / 255))
	local moon = Aeris.Weather.Config.Moon
	local moonlight = Aeris.Weather.GetMoonlight() * moon.FarLight / 255
	tint:Mul(Vector(1 + moon.Light.r * moonlight, 1 + moon.Light.g * moonlight, 1 + moon.Light.b * moonlight))
	shade:Set(tint * light)
end

local function setFog(fog)
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(0)
	render.FogEnd(fog[1] * SCALE)
	render.FogMaxDensity(fog[2])
	render.FogColor(fog[3] * tint.x, fog[4] * tint.y, fog[5] * tint.z)
end

local function drawLayers(layers)
	for _, layer in ipairs(layers) do
		layer.material:SetVector("$color", shade)
		render.SetMaterial(layer.material)
		layer.mesh:Draw()
	end
end

local function buildBackdrop(level)
	local built = Mesh()
	local color, half = level.backdrop, CONFIG.Border * 1.5
	mesh.Begin(built, MATERIAL_QUADS, 1)
	for corner = 0, 3 do
		local x = (corner == 1 or corner == 2) and half or -half
		local y = corner >= 2 and half or -half
		mesh.Position(Vector(x, y, level.base - BACKDROP_DROP) * SCALE)
		mesh.TexCoord(0, 0, 0)
		mesh.Color(color.r, color.g, color.b, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()

	return {mesh = built, material = makeMaterial("color/white")}
end

local function buildFloor(level)
	local rows = buildPoints(level)
	shadePoints(rows)
	local edge = table.KeyFromValue(CONFIG.Rings, 0) - 1

	local outside = buildTerrain(level, rows, edge, #rows - 1)
	if level.backdrop then table.insert(outside, 1, buildBackdrop(level)) end

	return {inside = buildTerrain(level, rows, 1, edge - 1), outside = outside}
end

local function drawTerrain(number, forward)
	terrains[number] = terrains[number] or buildFloor(CONFIG.Floors[number])
	drawLayers(terrains[number].outside)

	local limit = forward:Dot(viewOrigin) + CONFIG.MapView
	local wasClipping = render.EnableClipping(true)
	render.PushCustomClipPlane(forward, limit * SCALE)
	drawLayers(terrains[number].inside)
	render.PopCustomClipPlane()
	render.EnableClipping(wasClipping)
end

function AerisArenes.DrawFar()
	local number, fog = AerisArenes.OutdoorFloor, AerisArenes.OutdoorFog
	local level = CONFIG.Floors[number]
	if not level or not fog then return end

	updateShade(Aeris.Weather.State)
	local view = render.GetViewSetup(true)
	render.OverrideDepthEnable(true, true)
	cam.Start3D(viewOrigin * SCALE, view.angles, view.fov, 0, 0, ScrW(), ScrH(), NEAR, FAR)
		setFog(fog)
		drawTerrain(number, view.angles:Forward())
		if level.sea then
			AerisArenes.DrawIslets(shade, SCALE)
			AerisArenes.DrawFarSea(viewOrigin, shade, tint, SCALE, NEAR, FAR)
		end
		render.FogMode(MATERIAL_FOG_NONE)
	cam.End3D()
	render.OverrideDepthEnable(false, false)
	render.ClearDepth()
end

