-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/client/cl_render.lua
local Waves = Aeris.Waves
local CONFIG = Waves.Config

local CHUNK = 1536
local LEVELS = {32, 64, 128}
local LEVEL_DISTANCES = {CONFIG.NearDistance, CONFIG.MiddleDistance, math.huge}
local BUILD_BUDGET = 0.0015
local LAND_MARGIN = -45
local TEXTURE_FOAM, TEXTURE_RING, TEXTURE_WAKE = 512, 256, 1024
local WAKE_SIZE = 4096
local FLAG_NO_DRAW, FLAG_TRANSLUCENT = 4, 2097152
local FADE_FAR = 26
local CULL_RADIUS = CHUNK * 0.75
local UNDERWATER_FOG = 1300
local FAR_SHORE, FAR_DEPTH = 9000, 520
local FAST_TRIES, FAST_REFRESH, SLOW_REFRESH = 10, 0.3, 15

Waves.IsReady = false

local cvEnabled = CreateClientConVar("aeris_vagues", "1", true, false, "Vagues sur la mer (0 ou 1)", 0, 1)
local prefix = "aeris_" .. Waves.ShaderVersion .. "_"
local path = "aeris_vagues_" .. Waves.ShaderVersion .. ".gma"

file.Write(path, util.Base64Decode(Waves.ShaderData))
game.MountGMA("data/" .. path)

local function makeMaterial(name, pixel, vertex, extra)
	local values = {
		["$pixshader"] = prefix .. pixel,
		["$vertexshader"] = prefix .. vertex,
		["$basetexture"] = "_rt_FullFrameFB",
		["$texture1"] = "dev/water_normal",
		["$texture2"] = "color/white",
		["$texture3"] = "color/black",
		["$linearwrite"] = 1,
		["$linearread_basetexture"] = 1,
		["$linearread_texture1"] = 1,
		["$linearread_texture2"] = 1,
		["$linearread_texture3"] = 1,
		["$vertextransform"] = 1,
		["$copyalpha"] = 0,
		["$cull"] = 0,
	}

	return CreateMaterial("aeris_waves_" .. name .. "2" .. Waves.ShaderVersion, "screenspace_general",
		table.Merge(values, extra))
end

local WATER = makeMaterial("water", "water_ps30", "water_vs30", {
	["$vertexnormal"] = 1,
	["$alpha_blend"] = 1,
	["$depthtest"] = 1,
	["$ignorez"] = 0,
})
local FOAM = makeMaterial("foam", "foam_ps30", "quad_vs30", {["$ignorez"] = 1, ["$copyalpha"] = 0, ["$writealpha"] = 1})
local RING = makeMaterial("ring", "ring_ps30", "quad_vs30", {["$ignorez"] = 1})

local TEXTURE_FLAGS = bit.bor(16, 256, 512)
local foamTarget = GetRenderTargetEx("aeris_waves_foam4", TEXTURE_FOAM, TEXTURE_FOAM, RT_SIZE_LITERAL,
	MATERIAL_RT_DEPTH_NONE, 0, CREATERENDERTARGETFLAGS_AUTOMIPMAP, IMAGE_FORMAT_BGRA8888)
local ringTarget = GetRenderTargetEx("aeris_waves_ring3", TEXTURE_RING, TEXTURE_RING, RT_SIZE_LITERAL,
	MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_BGRA8888)
local wakeTarget = GetRenderTargetEx("aeris_waves_wake3", TEXTURE_WAKE, TEXTURE_WAKE, RT_SIZE_LITERAL,
	MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_BGRA8888)
local STAMP = CreateMaterial("aeris_waves_stamp" .. Waves.ShaderVersion, "UnlitGeneric", {
	["$basetexture"] = ringTarget:GetName(),
	["$vertexcolor"] = 1,
	["$additive"] = 1,
	["$ignorez"] = 1,
})

local function generate(target, material)
	render.PushRenderTarget(target)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	surface.SetMaterial(material)
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(0, 0, target:Width(), target:Height())
	cam.End2D()
	render.PopRenderTarget()
end

local nextTextures, textureTries = 0, 0
local function generateTextures()
	textureTries = textureTries + 1
	nextTextures = RealTime() + (textureTries < FAST_TRIES and FAST_REFRESH or SLOW_REFRESH)
	generate(foamTarget, FOAM)
	generate(ringTarget, RING)
	WATER:SetTexture("$texture2", foamTarget)
	WATER:SetTexture("$texture3", wakeTarget)
end

Waves.HiddenFlags = Waves.HiddenFlags or {}
local hidden = Waves.HiddenFlags
function Waves.SetHidden(material, isHidden)
	local name = material:GetName()
	local flags = hidden[name] or material:GetInt("$flags")
	hidden[name] = flags
	material:SetInt("$flags", isHidden and bit.bor(flags, FLAG_NO_DRAW, FLAG_TRANSLUCENT) or flags)
end

local function hideWater(isHidden)
	for name in pairs(Waves.Materials) do
		local top = Material(name)
		local bottom = Material(top:GetString("$bottommaterial") or name)
		Waves.SetHidden(top, isHidden)
		Waves.SetHidden(bottom, isHidden)
	end
	for _, name in ipairs(CONFIG.SeaMaterials) do
		local material = Material(name)
		Waves.SetHidden(material, isHidden)
	end
	for x = 0, CONFIG.SeaModelColumns, 2 do
		for y = 0, CONFIG.SeaModelRows, 2 do
			local material = Material(string.format(CONFIG.SeaModelMaterial, x, y))
			if material:IsError() == false then Waves.SetHidden(material, isHidden) end
		end
	end
end

local chunks
local function listChunks(field)
	chunks = {}
	for x = field.x, field.maxX - 1, CHUNK do
		for y = field.y, field.maxY - 1, CHUNK do
			local isSea = false
			for sampleX = x, x + CHUNK, 128 do
				for sampleY = y, y + CHUNK, 128 do
					isSea = isSea or field.DepthAt(sampleX, sampleY) > LAND_MARGIN
				end
			end
			if isSea then
				chunks[#chunks + 1] = {
					x = x, y = y, centerX = x + CHUNK * 0.5, centerY = y + CHUNK * 0.5, meshes = {}, used = {},
				}
			end
		end
	end
end

local corner, normal = Vector(), Vector()
local function buildChunk(field, chunk, step)
	local count = CHUNK / step
	local depths, distances, cells = {}, {}, {}
	for iy = 0, count do
		for ix = 0, count do
			local x, y = math.min(chunk.x + ix * step, field.maxX), math.min(chunk.y + iy * step, field.maxY)
			local index = iy * (count + 1) + ix
			depths[index], distances[index] = field.DepthAt(x, y), field.DistanceAt(x, y)
		end
		if iy % 6 == 0 then coroutine.yield() end
	end
	for iy = 0, count - 1 do
		for ix = 0, count - 1 do
			local i = iy * (count + 1) + ix
			if math.max(depths[i], depths[i + 1], depths[i + count + 1], depths[i + count + 2]) > LAND_MARGIN
				and chunk.x + ix * step < field.maxX and chunk.y + iy * step < field.maxY then
				cells[#cells + 1] = i
			end
		end
	end
	if #cells == 0 then return false end

	local directions = {}
	for _, i in ipairs(cells) do
		for _, index in ipairs({i, i + 1, i + count + 2, i + count + 1}) do
			if directions[index] then continue end

			local ix, iy = index % (count + 1), math.floor(index / (count + 1))
			directions[index] = {field.DirectionAt(chunk.x + ix * step, chunk.y + iy * step)}
		end
	end
	coroutine.yield()

	local built = Mesh(WATER)
	mesh.Begin(built, MATERIAL_QUADS, #cells)
	for _, i in ipairs(cells) do
		for corners = 1, 4 do
			local index = corners == 1 and i or corners == 2 and i + 1 or corners == 3 and i + count + 2 or i + count + 1
			local ix, iy = index % (count + 1), math.floor(index / (count + 1))
			local x, y = math.min(chunk.x + ix * step, field.maxX), math.min(chunk.y + iy * step, field.maxY)
			local direction = directions[index]
			corner:SetUnpacked(x, y, field.CalmAt(x, y))
			normal:SetUnpacked(distances[index], direction[1], direction[2])
			mesh.Position(corner)
			mesh.Normal(normal)
			mesh.TexCoord(0, depths[index], Waves.GetOpenness(field, x, y, distances[index]))
			mesh.AdvanceVertex()
		end
	end
	mesh.End()
	Waves.Quads = (Waves.Quads or 0) + #cells

	return built
end

local builder, building
local function buildNext()
	if not builder then return end

	local limit = SysTime() + BUILD_BUDGET
	while SysTime() < limit do
		local isFine, message = coroutine.resume(builder)
		if isFine == false then ErrorNoHalt("[Aeris:Waves] " .. message .. "\n") end
		if coroutine.status(builder) == "dead" then
			builder, building = nil, nil

			return
		end
	end
end

local function requestChunk(field, chunk, level, distance)
	if builder or building and building.distance <= distance then return end

	building = {chunk = chunk, level = level, distance = distance}
end

local function startBuilder(field)
	if builder or not building then return end

	local request = building
	builder = coroutine.create(function()
		request.chunk.meshes[request.level] = buildChunk(field, request.chunk, LEVELS[request.level])
		request.chunk.used[request.level] = RealTime()
	end)
end

local function dropOld(chunk, now)
	for level = 1, 2 do
		if chunk.meshes[level] and now - chunk.used[level] > CONFIG.DropDelay then
			chunk.meshes[level]:Destroy()
			chunk.meshes[level] = nil
		end
	end
end

local function pickMesh(field, chunk, distance, now)
	local wanted = 1
	while distance > LEVEL_DISTANCES[wanted] do wanted = wanted + 1 end

	if chunk.meshes[wanted] == nil then requestChunk(field, chunk, wanted, distance) end
	for level = wanted, #LEVELS do
		if chunk.meshes[level] then
			chunk.used[level] = now

			return chunk.meshes[level]
		end
	end
	for level = wanted - 1, 1, -1 do
		if chunk.meshes[level] then return chunk.meshes[level] end
	end
	requestChunk(field, chunk, #LEVELS, 0)
end

local basis, extra, params = Matrix(), Matrix(), Matrix()
local sunColor, zenith, horizon = Vector(), Vector(), Vector()

local function linear(value)
	return (value / 255) ^ 2
end

local function updateLight()
	local state = Aeris.Weather.State
	local day, dusk = state.daylight, state.dusk
	local cover = math.Clamp(state.clouds * 0.55 + state.dark * 0.6, 0, 0.97)
	local light = Lerp(day, 0.07, 1) * (1 - state.dark * 0.45)
	local sun = Aeris.Weather.GetSunDirection()
	local power = (1 - cover) * day
	sunColor:SetUnpacked(1, Lerp(dusk, 0.93, 0.55), Lerp(dusk, 0.8, 0.27))
	if day < 0.5 then
		sun = Aeris.Weather.GetMoonDirection()
		power = Aeris.Weather.GetClearNight() * Aeris.Weather.Config.Moon.SeaStrength
		sunColor:SetUnpacked(0.72, 0.85, 1)
	end
	zenith:SetUnpacked(linear(state.zenith.r), linear(state.zenith.g), linear(state.zenith.b))
	horizon:SetUnpacked(linear(state.horizon.r), linear(state.horizon.g), linear(state.horizon.b))
	WATER:SetFloat("$c0_x", sun.x)
	WATER:SetFloat("$c0_y", sun.y)
	WATER:SetFloat("$c0_z", math.max(sun.z, 0.02))
	WATER:SetFloat("$c0_w", power)
	WATER:SetFloat("$c1_x", sunColor.x)
	WATER:SetFloat("$c1_y", sunColor.y)
	WATER:SetFloat("$c1_z", sunColor.z)
	WATER:SetFloat("$c2_x", zenith.x)
	WATER:SetFloat("$c2_y", zenith.y)
	WATER:SetFloat("$c2_z", zenith.z)
	WATER:SetFloat("$c2_w", light)
	WATER:SetFloat("$c3_x", horizon.x)
	WATER:SetFloat("$c3_y", horizon.y)
	WATER:SetFloat("$c3_z", horizon.z)
	WATER:SetFloat("$c3_w", state.rain)
end

local function updateView(eye, isUnder, near, far)
	local view = render.GetViewSetup(true)
	local angles = view.angles
	local tangentX = math.tan(math.rad(view.fov) * 0.5)
	local tangentY = tangentX * view.height / view.width
	local forward, right, up = angles:Forward(), angles:Right() / tangentX, angles:Up() / tangentY
	local fogStart, fogEnd = render.GetFogDistances()
	local fogRed, fogGreen, fogBlue = render.GetFogColor()
	local density = render.GetFogMode() == MATERIAL_FOG_NONE and 0 or 1
	if isUnder then
		fogStart, fogEnd, density = 0, UNDERWATER_FOG, 1
	elseif AerisArenes.OutdoorFog then
		fogEnd, density, fogRed, fogGreen, fogBlue = unpack(AerisArenes.OutdoorFog)
	end

	basis:SetUnpacked(
		right.x, right.y, right.z, 0,
		up.x, up.y, up.z, 0,
		forward.x, forward.y, forward.z, 0,
		fogRed / 255, fogGreen / 255, fogBlue / 255, density
	)
	extra:SetUnpacked(
		eye.x, eye.y, eye.z, isUnder and 1 or 0,
		Waves.GetTime(), Waves.Amplitude, Waves.ShoreAmplitude, Waves.Storm,
		Waves.WakeX or 0, Waves.WakeY or 0, 1 / WAKE_SIZE, 0,
		fogStart, 1 / math.max(fogEnd - fogStart, 1), 0, tangentY * 2 / view.height * 6
	)
	WATER:SetMatrix("$viewprojmat", basis)
	WATER:SetMatrix("$invviewprojmat", extra)
	near, far = near or view.znear, far or view.zfar
	local depth = far - near
	params:SetUnpacked(
		Waves.GetTime(), Waves.Amplitude, Waves.ShoreAmplitude, Waves.Field.level,
		1 / FADE_FAR, far / depth, -far * near / depth, 0,
		0, 0, 0, 0,
		0, 0, 0, 1
	)

	return forward, angles:Right(), tangentX
end

function Waves.IsActive()
	return cvEnabled:GetBool() and Waves.Field ~= nil and WATER:IsError() == false
end

local function isNearSea(eye)
	local field = Waves.Field

	return AerisArenes.FloorAt(eye) == 2 and eye.z < field.level + CONFIG.DrawHeight
		and eye.x < field.maxX + CONFIG.SideMargin and eye.y < field.maxY + CONFIG.SideMargin
end

local function updateStrength()
	local target = Waves.Override or Waves.GetStorm(Aeris.Weather.State.wind, Aeris.Weather.State.rain)
	Waves.Storm = Waves.Override or math.Approach(Waves.Storm, target, CONFIG.BlendSpeed * RealFrameTime())
	Waves.Amplitude = Lerp(Waves.Storm, CONFIG.CalmHeight, CONFIG.StormHeight)
	Waves.ShoreAmplitude = Lerp(Waves.Storm, CONFIG.CalmShore, CONFIG.StormShore)
end

local preparing = 0
local function prepareChunks(field)
	if not chunks then listChunks(field) end
	if not builder then
		preparing = preparing + 1
		if preparing > #chunks then
			Waves.IsReady = true

			return
		end

		building = {chunk = chunks[preparing], level = #LEVELS, distance = 0}
		startBuilder(field)
	end
	buildNext()
end

local wasActive = false
hook.Add("PreRender", "aeris/waves/prepare", function()
	if Waves.Field and Waves.IsReady ~= true then prepareChunks(Waves.Field) end

	local isActive = Waves.IsReady == true and Waves.IsActive() and isNearSea(EyePos())
	if isActive ~= wasActive then
		wasActive = isActive
		Waves.IsRunning = isActive
		if Waves.Field then
			hideWater(isActive)
			Waves.ShowFloaters(isActive)
		end
	end
	if isActive == false then return end
	if RealTime() > nextTextures then generateTextures() end

	updateStrength()
	Waves.MoveFloaters()
	startBuilder(Waves.Field)
	buildNext()
	for _, chunk in ipairs(chunks) do dropOld(chunk, RealTime()) end
end)

local function drawChunks(field, eye, forward, right, tangent)
	local now = RealTime()
	local slope = math.sqrt(1 + tangent * tangent)
	local forwardLength = math.sqrt(forward.x * forward.x + forward.y * forward.y)
	local drawn = 0
	for _, chunk in ipairs(chunks) do
		local dx, dy = chunk.centerX - eye.x, chunk.centerY - eye.y
		local dz = field.level - eye.z
		local ahead = dx * forward.x + dy * forward.y + dz * forward.z
		local side = math.abs(dx * right.x + dy * right.y)
		if ahead < -CULL_RADIUS or side > math.max(ahead, 0) * tangent + CULL_RADIUS * slope then continue end

		local distance = math.max(math.sqrt(dx * dx + dy * dy) - CHUNK * 0.5, 0)
		local target = pickMesh(field, chunk, distance, now)
		if target then
			target:Draw()
			drawn = drawn + 1
		end
	end
	Waves.Drawn = drawn
end

hook.Add("PostDrawOpaqueRenderables", "aeris/waves/draw", function(isDepth, isSkybox, isSkybox3D)
	if isDepth or isSkybox or isSkybox3D or not chunks or wasActive == false then return end

	local eye = EyePos()
	local before = SysTime()
	local field = Waves.Field
	building = nil
	local isUnder = eye.z < field.level + Waves.GetHeight(eye.x, eye.y)
		and field.DepthAt(eye.x, eye.y) > 0 and eye.z > field.level - 520
	updateLight()
	local forward, right, tangent = updateView(eye, isUnder)
	render.UpdateScreenEffectTexture()
	render.SetMaterial(WATER)
	render.OverrideDepthEnable(true, true)
	cam.PushModelMatrix(params)
	drawChunks(field, eye, forward, right, tangent)
	cam.PopModelMatrix()
	render.OverrideDepthEnable(false, false)
	Waves.Cost = SysTime() - before
end)

local farSea

local function farVertex(half, column)
	local side = column % 4
	local signX, signY = (side == 0 or side == 3) and 1 or -1, side < 2 and 1 or -1
	corner:SetUnpacked(signX * half, signY * half, 1)
	normal:SetUnpacked(FAR_SHORE, 1, 0)
	mesh.Position(corner)
	mesh.Normal(normal)
	mesh.TexCoord(0, FAR_DEPTH, 0)
	mesh.AdvanceVertex()
end

local function buildFarSea(rings)
	local built = Mesh(WATER)
	mesh.Begin(built, MATERIAL_QUADS, (#rings - 1) * 4)
	for ring = 1, #rings - 1 do
		for column = 0, 3 do
			farVertex(rings[ring], column)
			farVertex(rings[ring + 1], column)
			farVertex(rings[ring + 1], column + 1)
			farVertex(rings[ring], column + 1)
		end
	end
	mesh.End()

	return built
end

function Waves.DrawFar(eye, near, far, rings)
	if wasActive == false then return false end

	farSea = farSea or buildFarSea(rings)
	updateLight()
	local view = render.GetViewSetup(true)
	cam.Start3D(eye, view.angles, view.fov, 0, 0, ScrW(), ScrH(), near, far)
		updateView(eye, false, near, far)
		render.SetMaterial(WATER)
		cam.PushModelMatrix(params)
			farSea:Draw()
		cam.PopModelMatrix()
	cam.End3D()

	return true
end

Waves.RenderTargets = {foam = foamTarget, ring = ringTarget, wake = wakeTarget}
Waves.Stamp, Waves.WakeSize, Waves.WakeTexels = STAMP, WAKE_SIZE, TEXTURE_WAKE

