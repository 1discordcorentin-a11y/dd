-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_tornado.lua
local Biomes = Aeris.Biomes

local HEIGHT = 1000
local FOOT_RADIUS, TOP_RADIUS, FLARE = 32, 240, 1.75
local BASE_FLARE, BASE_FALL = 26, 16
local RIDGE_TURNS, RIDGE_CURVE, RIDGE_DEPTH = 3.2, 0.62, 0.09
local BEND, BEND_CURVE, BEND_TURN = 90, 1.3, 4.6
local LEAN = 0.13
local SIDES, RINGS = 28, 26
local CORE_WIDTH = 0.74
local SKIRT_IN, SKIRT_OUT, SKIRT_HEIGHT = 24, 290, 110
local SPIN, TEXTURE_SPIN = 1.7, 0.5
local SKIRT_SPIN, RIBBON_SPIN = 1.5, 3.4
local RIBBONS, RIBBON_STEPS = 9, 22
local DEBRIS_GROUPS = {
	{count = 16, low = 20, high = 150, near = 70, far = 170, size = 6, spin = 2.6, bob = 14},
	{count = 14, low = 120, high = 420, near = 95, far = 190, size = 7.5, spin = 1.9, bob = 26},
	{count = 10, low = 350, high = 760, near = 150, far = 260, size = 9, spin = 1.4, bob = 34},
}
local NEAR_FADE, NEAR_ALPHA = 170, 0.12
local AMBIENT_LIGHT, SUN_LIGHT = 0.7, 0.55
local SKIRT_COLOR, RIBBON_COLOR = Vector(1, 0.94, 0.86), Vector(1, 0.9, 0.7)
local DAY_COLOR, NIGHT_COLOR = Vector(1, 1, 1), Vector(0.78, 0.94, 1.3)
local LIT_GAMMA, FLAT_GAMMA = 1.5, 0.7
local TAU = math.pi * 2

local FACES = {
	[BOX_FRONT] = Vector(1, 0, 0),
	[BOX_BACK] = Vector(-1, 0, 0),
	[BOX_RIGHT] = Vector(0, -1, 0),
	[BOX_LEFT] = Vector(0, 1, 0),
	[BOX_TOP] = Vector(0, 0, 1),
	[BOX_BOTTOM] = Vector(0, 0, -1),
}

local sin, cos, min, max = math.sin, math.cos, math.min, math.max
local Rand, Clamp, Remap = math.Rand, math.Clamp, math.Remap

local function createSand(name, shader)
	return CreateMaterial("aeris_biomes_tornado_" .. name, shader, {
		["$basetexture"] = "color/white",
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$translucent"] = 1,
	})
end

local CORE, VEIL = createSand("coeur", "VertexLitGeneric"), createSand("voile", "VertexLitGeneric")
local SKIRT, RIBBON = createSand("jupe", "UnlitGeneric"), createSand("ruban", "UnlitGeneric")
local DEBRIS = CreateMaterial("aeris_biomes_tornado_debris", "VertexLitGeneric", {
	["$basetexture"] = "color/white",
	["$color2"] = "[0.6 0.38 0.22]",
})

local meshes
local modelMatrix, scrollMatrix, scrollShift, tinted, shadeColor = Matrix(), Matrix(), Vector(), Vector(), Vector()

local function smoothstep(low, high, value)
	local part = Clamp((value - low) / (high - low), 0, 1)

	return part * part * (3 - 2 * part)
end

local function getRadius(height)
	return FOOT_RADIUS + (TOP_RADIUS - FOOT_RADIUS) * height ^ FLARE + BASE_FLARE * math.exp(-height * BASE_FALL)
end

local function getRidge(part, height)
	return RIDGE_TURNS * height ^ RIDGE_CURVE + part
end

local function getBend(height)
	local reach, turn = BEND * height ^ BEND_CURVE, -height * BEND_TURN

	return cos(turn) * reach, sin(turn) * reach
end

local function getFunnelPoint(part, height, width)
	local radius = getRadius(height) * width * (1 + RIDGE_DEPTH * cos(getRidge(part, height) * TAU))
	local bendX, bendY = getBend(height)
	local angle = part * TAU

	return Vector(bendX + cos(angle) * radius, bendY + sin(angle) * radius, height * HEIGHT)
end

local function getNormal(getPoint, part, height)
	local step = 0.01
	local along = getPoint(part + step, height) - getPoint(part - step, height)
	local up = getPoint(part, min(height + step, 1)) - getPoint(part, max(height - step, 0))

	return along:Cross(up):GetNormalized()
end

local function addVertex(position, normal, u, v, alpha)
	mesh.Position(position)
	mesh.Normal(normal)
	mesh.TexCoord(0, u, v)
	mesh.Color(255, 255, 255, 255 * alpha)
	mesh.AdvanceVertex()
end

local function buildCorners(surface)
	local corners = {}
	for row = 0, surface.rows do
		for column = 0, surface.columns do
			local part, height = column / surface.columns, row / surface.rows
			local u, v = surface.getCoords(part, height)
			local alpha = surface.getAlpha and surface.getAlpha(part, height) or 1
			corners[#corners + 1] = {surface.getPoint(part, height), getNormal(surface.getPoint, part, height), u, v, alpha}
		end
	end

	return corners
end

local function addSurface(surface)
	local corners, stride = buildCorners(surface), surface.columns + 1
	for row = 0, surface.rows - 1 do
		for column = 1, surface.columns do
			local first = row * stride + column
			addVertex(unpack(corners[first]))
			addVertex(unpack(corners[first + stride]))
			addVertex(unpack(corners[first + stride + 1]))
			addVertex(unpack(corners[first + 1]))
		end
	end
end

local function buildSurface(material, surfaces)
	local built, quads = Mesh(material), 0
	for _, surface in ipairs(surfaces) do
		quads = quads + surface.columns * surface.rows
	end

	mesh.Begin(built, MATERIAL_QUADS, quads)
	for _, surface in ipairs(surfaces) do
		addSurface(surface)
	end
	mesh.End()

	return built
end

local function buildFunnel(material, width)
	return buildSurface(material, {{
		columns = SIDES,
		rows = RINGS,
		getPoint = function(part, height) return getFunnelPoint(part, height, width) end,
		getCoords = function(part, height) return part, 1 - height * 0.99 end,
	}})
end

local function buildSkirt()
	return buildSurface(SKIRT, {{
		columns = SIDES,
		rows = 8,
		getPoint = function(part, height)
			local reach = 1 - height
			local lump = 1 + 0.22 * cos(part * TAU * 5 + reach * 5) + 0.12 * cos(part * TAU * 3 - reach * 3)
			local radius = Lerp(reach, SKIRT_IN, SKIRT_OUT) * (0.9 + 0.1 * lump)

			return Vector(cos(part * TAU) * radius, sin(part * TAU) * radius,
				6 + SKIRT_HEIGHT * (1 - reach) ^ 1.8 * lump)
		end,
		getCoords = function(part, height) return part, 0.45 + height * 0.45 end,
		getAlpha = function(_, height) return smoothstep(0, 0.45, height) end,
	}})
end

local function buildRibbons()
	local surfaces = {}
	for index = 1, RIBBONS do
		local start, low = index * 0.618 % 1, 0.02 + 0.58 * (index - 1) / RIBBONS
		local length, climb = Rand(0.35, 0.6), Rand(0.05, 0.09)
		local width, spread = Rand(5, 9) / HEIGHT, Rand(1.2, 1.45)
		surfaces[index] = {
			columns = RIBBON_STEPS,
			rows = 2,
			getPoint = function(part, height)
				local taper = sin(Clamp(part, 0, 1) * math.pi)
				local level = low + climb * part + (height - 0.5) * width * 2 * taper * (1 + low * 2)
				local radius, angle = getRadius(max(level, 0)) * spread + 12, (start + part * length) * TAU

				return Vector(cos(angle) * radius, sin(angle) * radius, level * HEIGHT)
			end,
			getCoords = function(part, height) return part, height end,
			getAlpha = function(part, height)
				return height == 0.5 and sin(part * math.pi) * (0.4 + 0.6 * part) or 0
			end,
		}
	end

	return buildSurface(RIBBON, surfaces)
end

local function addTriangle(center, first, second, third)
	local normal = (second - first):Cross(third - first):GetNormalized()
	if normal:Dot(first + second + third - center * 3) < 0 then
		first, second, normal = second, first, -normal
	end
	addVertex(first, normal, 0, 0, 1)
	addVertex(third, normal, 0, 0, 1)
	addVertex(second, normal, 0, 0, 1)
end

local function addRock(group)
	local angle, reach = Rand(0, TAU), Rand(group.near, group.far)
	local center = Vector(cos(angle) * reach, sin(angle) * reach, Rand(group.low, group.high))
	local turn, size = AngleRand(), group.size * Rand(0.5, 1.3)
	local tips = {}
	for index, axis in ipairs({Vector(1, 0, 0), Vector(0, 1, 0), Vector(-1, 0, 0), Vector(0, -1, 0),
		Vector(0, 0, 1), Vector(0, 0, -1)}) do
		axis:Mul(size * Rand(0.6, 1.25))
		axis:Rotate(turn)
		tips[index] = center + axis
	end

	for side = 1, 4 do
		addTriangle(center, tips[side], tips[side % 4 + 1], tips[5])
		addTriangle(center, tips[side], tips[side % 4 + 1], tips[6])
	end
end

local function buildDebris(group)
	local built = Mesh(DEBRIS)
	mesh.Begin(built, MATERIAL_TRIANGLES, group.count * 8)
	for _ = 1, group.count do
		addRock(group)
	end
	mesh.End()

	return built
end

local function getTexture(name)
	return Material("aeris/biomes/" .. name .. ".png", "noclamp smooth mips"):GetTexture("$basetexture")
end

function Biomes.BuildTornadoes()
	if meshes then return end

	local sand, veil = getTexture("tornade_sable"), getTexture("tornade_voile")
	if sand:IsError() or veil:IsError() then return end

	CORE:SetTexture("$basetexture", sand)
	VEIL:SetTexture("$basetexture", veil)
	SKIRT:SetTexture("$basetexture", veil)
	meshes = {
		core = buildFunnel(CORE, CORE_WIDTH),
		veil = buildFunnel(VEIL, 1),
		skirt = buildSkirt(),
		ribbons = buildRibbons(),
		debris = {},
	}
	for index, group in ipairs(DEBRIS_GROUPS) do
		meshes.debris[index] = buildDebris(group)
	end
end

local function scroll(material, spin)
	scrollShift.x = -CurTime() * spin % 1
	scrollMatrix:SetTranslation(scrollShift)
	material:SetMatrix("$basetexturetransform", scrollMatrix)
end

local function tint(material, color)
	tinted:SetUnpacked(color.x * shadeColor.x ^ FLAT_GAMMA, color.y * shadeColor.y ^ FLAT_GAMMA,
		color.z * shadeColor.z ^ FLAT_GAMMA)
	material:SetVector("$color", tinted)
end

local function light()
	local sun = Aeris.Weather.GetSunDirection()
	if sun.z < 0 then sun = Aeris.Weather.GetMoonDirection() end

	local red, green, blue = shadeColor.x ^ LIT_GAMMA, shadeColor.y ^ LIT_GAMMA, shadeColor.z ^ LIT_GAMMA
	for face, normal in pairs(FACES) do
		local power = AMBIENT_LIGHT + SUN_LIGHT * normal:Dot(sun)
		render.SetModelLighting(face, power * red, power * green, power * blue)
	end
end

local function place(whirl, yaw, width, height, leanX, leanY, lift)
	local turnX, turnY = cos(yaw) * width, sin(yaw) * width
	modelMatrix:SetUnpacked(
		turnX, -turnY, leanX * height, whirl.x,
		turnY, turnX, leanY * height, whirl.y,
		0, 0, height, whirl.z + (lift or 0),
		0, 0, 0, 1
	)
	cam.PushModelMatrix(modelMatrix)
end

local function draw(material, built, alpha)
	material:SetFloat("$alpha", alpha)
	render.SetMaterial(material)
	built:Draw()
end

local function getNearAlpha(whirl, eye)
	local level = Clamp((eye.z - whirl.z) / HEIGHT, 0, 1)
	local gap = math.sqrt((eye.x - whirl.x) ^ 2 + (eye.y - whirl.y) ^ 2) - getRadius(level)

	return Remap(Clamp(gap, 0, NEAR_FADE), 0, NEAR_FADE, NEAR_ALPHA, 1)
end

local function drawDebris(whirl, now, size)
	for index, group in ipairs(DEBRIS_GROUPS) do
		place(whirl, now * group.spin, size, size, 0, 0, group.bob * sin(now * 1.3 + index * 2))
			draw(DEBRIS, meshes.debris[index], 1)
		cam.PopModelMatrix()
	end
end

function Biomes.BeginTornadoes()
	if not meshes then return false end

	shadeColor:Set(LerpVector(Biomes.Night, DAY_COLOR, NIGHT_COLOR))
	shadeColor:Mul(Biomes.Shade)
	scroll(CORE, TEXTURE_SPIN)
	scroll(VEIL, TEXTURE_SPIN * 1.5)
	tint(SKIRT, SKIRT_COLOR)
	tint(RIBBON, RIBBON_COLOR)
	render.SuppressEngineLighting(true)
	light()

	return true
end

function Biomes.EndTornadoes()
	render.SuppressEngineLighting(false)
end

function Biomes.DrawTornado(whirl, eye)
	local now, power = CurTime() + whirl.offset, smoothstep(0, 1, whirl.power)
	local alpha = power * getNearAlpha(whirl, eye)
	local width, height = Lerp(power, 0.35, 1), Lerp(power, 0.6, 1)
	local leanX, leanY = LEAN * sin(now * 0.43), LEAN * cos(now * 0.31)

	drawDebris(whirl, now, power)
	place(whirl, now * SKIRT_SPIN, width, height, 0, 0)
		draw(SKIRT, meshes.skirt, alpha)
	cam.PopModelMatrix()

	render.CullMode(MATERIAL_CULLMODE_CW)
	place(whirl, now * RIBBON_SPIN, width, height, leanX, leanY)
		draw(RIBBON, meshes.ribbons, alpha)
	cam.PopModelMatrix()
	place(whirl, now * SPIN, width, height, leanX, leanY)
		draw(VEIL, meshes.veil, alpha)
		render.CullMode(MATERIAL_CULLMODE_CCW)
		draw(CORE, meshes.core, alpha)
		draw(VEIL, meshes.veil, alpha)
	cam.PopModelMatrix()
	place(whirl, now * RIBBON_SPIN, width, height, leanX, leanY)
		draw(RIBBON, meshes.ribbons, alpha)
	cam.PopModelMatrix()
end

