-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_lights.lua
local CONFIG = Aeris.Weather.Config.Lights
local COLOR = CONFIG.Color

local CELL_SIZE = 1024
local FLOOR_HEIGHT = 4096
local REFRESH_DELAY = 0.25
local FLAG_TRANSLUCENT = 2097152
local LIGHT_PULL = 0.997
local PANE_PULL = 0.998
local MIN_FACING = 0.1
local MAX_SLOPE = 0.7
local SAME_PLANE = 10
local MERGE_GAP = 14
local SAME_NORMAL = 0.95
local GROUND_STEPS = 10
local LAMP_STEPS = 16
local LAMP_LIFT = 4
local GROUND_LIFT = 1.5
local GROUND_GAP = 30
local WALL_STEPS = 8
local WALL_LIFT = 2.5
local WALL_PROBE = 16
local LAMP_TRACE_HEIGHT = 70
local LAMP_FOOT = 24
local LAMP_FOOT_RANGE = 130
local GROUND_DEPTH = 160
local MIN_LIGHT = 0.01
local HALO_OFFSET = 10
local HALO_FADE_SPEED = 3
local VISIBILITY_RADIUS = 6
local LAMP_RADIUS = 30
local FADE_STEPS = 8

local lightMaterials = {}

for step = 1, FADE_STEPS do
	lightMaterials[step] = CreateMaterial("AerisWeatherLight" .. step, "UnlitGeneric", {
		["$basetexture"] = "color/white",
		["$vertexcolor"] = 1,
		["$additive"] = 1,
		["$nocull"] = 1
	})
end

local HALO_MATERIAL = CreateMaterial("AerisWeatherHalo", "UnlitGeneric", {
	["$basetexture"] = "particle/particle_glow_04",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1,
	["$nofog"] = 1
})

local LAMP_HALO_MATERIAL = CreateMaterial("AerisWeatherLampHalo", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow02",
	["$vertexcolor"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1,
	["$nofog"] = 1
})

local WHITE = Color(255, 255, 255)

local groups = {}
local cells = {}
local nearCells = {}
local activeHalos = {}
local worker
local nextRefresh = 0
local viewOrigin = Vector()

local function CreatePane(name)
	return CreateMaterial("AerisWeatherPane" .. name, "UnlitGeneric", {
		["$basetexture"] = "color/white",
		["$additive"] = 1,
		["$nocull"] = 1
	})
end

for index, group in ipairs(Aeris.Weather.Config.Windows) do
	local material = CreatePane(index)
	local glow = Material("aeris/weather/fenetre_" .. group.glow .. ".png", "noclamp mips smooth")

	for _, path in ipairs(group.materials) do
		groups[path] = {
			material = material,
			texture = glow:GetTexture("$basetexture"),
			zones = group.zones,
			color = WHITE,
			strength = group.strength
		}
	end
end

groups[CONFIG.LampGlass.material] = {
	material = CreatePane("Lamp"),
	texture = Material(CONFIG.LampGlass.material):GetTexture("$basetexture"),
	color = COLOR,
	strength = CONFIG.LampGlass.strength
}

local function IsInZones(zones, a, b, c)
	if not zones then return true end

	local u, v = (a.u + b.u + c.u) / 3 % 1, (a.v + b.v + c.v) / 3 % 1
	for _, zone in ipairs(zones) do
		if u >= zone[1] and v >= zone[2] and u <= zone[3] and v <= zone[4] then return true end
	end

	return false
end

local function GetWindowTriangle(a, b, c, modelCenter)
	local normal = (c.pos - a.pos):Cross(b.pos - a.pos)
	local area = normal:Length()
	if area < 1 then return end

	normal:Div(area)
	if math.abs(normal.z) > MAX_SLOPE then return end

	normal.z = 0
	normal:Normalize()
	local center = (a.pos + b.pos + c.pos) / 3
	local away = center - modelCenter
	away.z = 0
	away:Normalize()
	if normal:Dot(away) < MIN_FACING then return end

	local right = Vector(-normal.y, normal.x, 0)
	local window = {normal = normal, right = right, depth = center:Dot(normal)}
	for _, vertex in ipairs({a, b, c}) do
		local x, z = vertex.pos:Dot(right), vertex.pos.z
		window.minX, window.maxX = math.min(window.minX or x, x), math.max(window.maxX or x, x)
		window.minZ, window.maxZ = math.min(window.minZ or z, z), math.max(window.maxZ or z, z)
	end

	return window
end

local function IsSameWindow(a, b)
	return a.normal:Dot(b.normal) > SAME_NORMAL and math.abs(a.depth - b.depth) < SAME_PLANE
		and a.minX < b.maxX + MERGE_GAP and b.minX < a.maxX + MERGE_GAP
		and a.minZ < b.maxZ + MERGE_GAP and b.minZ < a.maxZ + MERGE_GAP
end

local function AddWindow(windows, added)
	for i = #windows, 1, -1 do
		local window = windows[i]
		if IsSameWindow(window, added) then
			added.minX, added.maxX = math.min(window.minX, added.minX), math.max(window.maxX, added.maxX)
			added.minZ, added.maxZ = math.min(window.minZ, added.minZ), math.max(window.maxZ, added.maxZ)
			table.remove(windows, i)
		end
	end

	windows[#windows + 1] = added
end

local function GetModelCenter(meshes)
	local mins, maxs = Vector(math.huge, math.huge, 0), Vector(-math.huge, -math.huge, 0)
	for _, part in ipairs(meshes) do
		for _, vertex in ipairs(part.triangles) do
			mins.x, mins.y = math.min(mins.x, vertex.pos.x), math.min(mins.y, vertex.pos.y)
			maxs.x, maxs.y = math.max(maxs.x, vertex.pos.x), math.max(maxs.y, vertex.pos.y)
		end
	end

	return (mins + maxs) / 2
end

local function ReadModel(path)
	local meshes = util.GetModelMeshes(path)
	local model = {windows = {}, panes = {}}
	if not meshes then return model end

	local center = GetModelCenter(meshes)
	for _, part in ipairs(meshes) do
		local group = groups[string.lower(part.material)]
		if not group then continue end

		local isOpaque = bit.band(Material(part.material):GetInt("$flags"), FLAG_TRANSLUCENT) == 0
		local pane = {group = group, vertices = {}}
		for i = 1, #part.triangles, 3 do
			local a, b, c = part.triangles[i], part.triangles[i + 1], part.triangles[i + 2]
			if IsInZones(group.zones, a, b, c) then
				local window = GetWindowTriangle(a, b, c, center)
				if window then AddWindow(model.windows, window) end
				if isOpaque then table.Add(pane.vertices, {a, b, c}) end
			end
		end
		if #pane.vertices > 0 then model.panes[#model.panes + 1] = pane end
	end

	return model
end

local function GetCell(pos)
	local x, y = math.floor(pos.x / CELL_SIZE), math.floor(pos.y / CELL_SIZE)
	local key = x .. ":" .. y .. ":" .. math.floor(pos.z / FLOOR_HEIGHT)
	local cell = cells[key]
	if not cell then
		cell = {
			center = Vector((x + 0.5) * CELL_SIZE, (y + 0.5) * CELL_SIZE, pos.z),
			windows = {}, lamps = {}, panes = {}, halos = {}
		}
		cells[key] = cell
	end

	return cell
end

local function PlaceWindows(prop, model)
	local cell = GetCell(prop.pos)
	for _, window in ipairs(model.windows) do
		local middle = window.normal * window.depth + window.right * (window.minX + window.maxX) / 2
		middle.z = (window.minZ + window.maxZ) / 2
		local normal = Vector(window.normal)
		normal:Rotate(prop.ang)
		local right = Vector(window.right)
		right:Rotate(prop.ang)
		local placed = {
			pos = LocalToWorld(middle, angle_zero, prop.pos, prop.ang),
			normal = normal,
			right = right,
			width = window.maxX - window.minX,
			height = window.maxZ - window.minZ
		}
		cell.windows[#cell.windows + 1] = placed
		cell.halos[#cell.halos + 1] = {
			pos = placed.pos + normal * HALO_OFFSET,
			normal = normal,
			width = placed.width * CONFIG.Halo.Scale,
			height = placed.height * CONFIG.Halo.Scale,
			strength = CONFIG.Halo.Strength,
			material = HALO_MATERIAL,
			handle = util.GetPixelVisibleHandle(),
			fade = 0
		}
	end
end

local function PlacePanes(prop, model)
	local cell = GetCell(prop.pos)
	for _, pane in ipairs(model.panes) do
		local target = cell.panes[pane.group] or {}
		cell.panes[pane.group] = target
		for _, vertex in ipairs(pane.vertices) do
			target[#target + 1] = {
				pos = LocalToWorld(vertex.pos, angle_zero, prop.pos, prop.ang),
				u = vertex.u,
				v = vertex.v
			}
		end
	end
end

local function PlaceLamp(prop, lamp)
	local cell = GetCell(prop.pos)
	local pos = LocalToWorld(lamp.offset, angle_zero, prop.pos, prop.ang)
	cell.lamps[#cell.lamps + 1] = {pos = pos, base = prop.pos.z, lamp = lamp}
	if not lamp.halo then return end

	cell.halos[#cell.halos + 1] = {
		pos = pos,
		width = lamp.halo,
		height = lamp.halo,
		strength = CONFIG.Halo.LampStrength,
		material = LAMP_HALO_MATERIAL,
		handle = util.GetPixelVisibleHandle(),
		fade = 0
	}
end

local function AddGrid(vertices, points, columns, rows)
	local stride = columns + 1
	for row = 0, rows - 1 do
		for column = 0, columns - 1 do
			local index = row * stride + column + 1
			local a, b = points[index], points[index + 1]
			local c, d = points[index + stride + 1], points[index + stride]
			if not (a and b and c and d) then continue end
			if math.max(a.light, b.light, c.light, d.light) < MIN_LIGHT then continue end

			for _, point in ipairs({a, b, c, a, c, d}) do
				vertices[#vertices + 1] = point
			end
		end
	end
end

local function MakePoint(pos, light)
	light = math.Clamp(light, 0, 1)

	return {pos = pos, light = light, color = Color(COLOR.r * light, COLOR.g * light, COLOR.b * light), u = 0, v = 0}
end

local function TraceGround(x, y, top, depth)
	local tr = util.TraceLine({
		start = Vector(x, y, top),
		endpos = Vector(x, y, top - depth),
		mask = MASK_SOLID_BRUSHONLY
	})
	if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.5 then return end

	return tr.HitPos, tr.HitNormal
end

local function IsCliff(points, index, stride)
	local point = points[index]
	for _, offset in ipairs({-1, 1, -stride, stride}) do
		local other = points[index + offset]
		if not other or math.abs(other.pos.z - point.pos.z) > GROUND_GAP then return true end
	end

	return false
end

local function DropCliffs(points, stride)
	local kept = {}
	for index, point in pairs(points) do
		kept[index] = IsCliff(points, index, stride) and MakePoint(point.pos, 0) or point
	end

	return kept
end

local function IsReached(from, to)
	return util.TraceLine({start = from, endpos = to, mask = MASK_SOLID_BRUSHONLY}).Fraction > 0.97
end

local function AddWindowGround(vertices, window)
	local ground = CONFIG.Ground
	local floor = TraceGround(window.pos.x + window.normal.x * 40, window.pos.y + window.normal.y * 40,
		window.pos.z, ground.MaxHeight)
	if not floor then return end

	local source = window.pos + window.normal * WALL_PROBE * 2
	local height = math.max(source.z - floor.z, 1)
	local area = math.Clamp(window.width * window.height / (height * height), 0.3, 2)
	local points = {}
	for row = 0, GROUND_STEPS do
		for column = 0, GROUND_STEPS do
			local ahead = row / GROUND_STEPS * ground.Range
			local side = (column / GROUND_STEPS * 2 - 1) * (ground.Range + window.width / 2)
			local spot = window.pos + window.normal * (ahead + 6) + window.right * side
			local hit, normal = TraceGround(spot.x, spot.y, source.z, ground.MaxHeight + GROUND_DEPTH)
			if hit then
				local outside = math.max(math.abs(side) - window.width / 2, 0)
				local reach = math.max(1 - (outside ^ 2 + ahead ^ 2) / ground.Range ^ 2, 0)
				local ray = hit - source
				ray:Add(window.right * (outside * (side < 0 and 1 or -1)))
				local distance = math.max(ray:Length(), 1)
				local light = -ray:Dot(normal) / distance * (0.35 + 0.65 * ahead / distance)
				light = light * area * (height / distance) * reach * ground.Strength
				if light > MIN_LIGHT and not IsReached(source, hit + normal * 4) then light = 0 end
				points[row * (GROUND_STEPS + 1) + column + 1] = MakePoint(hit + normal * GROUND_LIFT, light)
			end
		end
		coroutine.yield()
	end

	AddGrid(vertices, DropCliffs(points, GROUND_STEPS + 1), GROUND_STEPS, GROUND_STEPS)
end

local function AddWindowWall(vertices, window)
	local wall = CONFIG.Wall
	local halfWidth, halfHeight = window.width / 2 + wall.Spread, window.height / 2 + wall.Spread
	local points = {}
	for row = 0, WALL_STEPS do
		for column = 0, WALL_STEPS do
			local side = (column / WALL_STEPS * 2 - 1) * halfWidth
			local up = (row / WALL_STEPS * 2 - 1) * halfHeight
			local pos = window.pos + window.right * side
			pos.z = pos.z + up
			local gapX = math.max(math.abs(side) - window.width / 2, 0)
			local gapZ = math.max(math.abs(up) - window.height / 2, 0)
			local light = math.max(1 - math.sqrt(gapX ^ 2 + gapZ ^ 2) / wall.Spread, 0) ^ 2 * wall.Strength
			if light > MIN_LIGHT then
				local tr = util.TraceLine({
					start = pos + window.normal * WALL_PROBE,
					endpos = pos - window.normal * WALL_PROBE,
					mask = MASK_SOLID_BRUSHONLY
				})
				if not tr.Hit or tr.StartSolid then light = 0 else pos = tr.HitPos end
			end
			points[row * (WALL_STEPS + 1) + column + 1] = MakePoint(pos + window.normal * WALL_LIFT, light)
		end
	end
	coroutine.yield()

	AddGrid(vertices, points, WALL_STEPS, WALL_STEPS)
end

local function TraceLampGround(source, x, y)
	local pos, top = source.pos, source.base + LAMP_TRACE_HEIGHT
	local flat = Vector(pos.x + x, pos.y + y, source.base)
	local tr = util.TraceLine({
		start = Vector(flat.x, flat.y, top),
		endpos = Vector(flat.x, flat.y, top - GROUND_DEPTH),
		mask = MASK_SOLID_BRUSHONLY
	})
	if tr.StartSolid then return flat, vector_up end

	local isGround = tr.Hit and tr.HitNormal.z >= 0.5
	local isNear = x * x + y * y < LAMP_FOOT_RANGE ^ 2
	local isInFoot = isNear and tr.DispFlags == 0 and (not isGround or tr.HitPos.z > source.base + LAMP_FOOT)
	if isInFoot then return flat, vector_up end
	if isGround then return tr.HitPos, tr.HitNormal end
end

local function AddLampGround(vertices, source)
	local lamp = source.lamp
	local points = {}
	for row = 0, LAMP_STEPS do
		for column = 0, LAMP_STEPS do
			local x = (column / LAMP_STEPS * 2 - 1) * lamp.range
			local y = (row / LAMP_STEPS * 2 - 1) * lamp.range
			local hit, normal = TraceLampGround(source, x, y)
			if hit then
				local ray = hit - source.pos
				local distance = math.max(ray:Length(), 1)
				local reach = math.max(1 - (x * x + y * y) / lamp.range ^ 2, 0)
				local height = lamp.offset.z
				local light = -ray:Dot(normal) / distance * math.min(height / distance, 1) * reach * lamp.strength
				points[row * (LAMP_STEPS + 1) + column + 1] = MakePoint(hit + normal * LAMP_LIFT, light)
			end
		end
		coroutine.yield()
	end

	AddGrid(vertices, DropCliffs(points, LAMP_STEPS + 1), LAMP_STEPS, LAMP_STEPS)
end

local function BuildMesh(vertices)
	if #vertices == 0 then return end

	local built = Mesh()
	built:BuildFromTriangles(vertices)

	return built
end

local function BuildCell(cell)
	local vertices = {}
	for _, window in ipairs(cell.windows) do
		AddWindowGround(vertices, window)
		AddWindowWall(vertices, window)
	end
	for _, lamp in ipairs(cell.lamps) do
		AddLampGround(vertices, lamp)
	end

	cell.pool = BuildMesh(vertices)
	cell.glows = {}
	for group, paneVertices in pairs(cell.panes) do
		cell.glows[#cell.glows + 1] = {group = group, mesh = BuildMesh(paneVertices)}
	end
	cell.panes, cell.windows, cell.lamps = nil, nil, nil
	cell.isBuilt = true
end

local function ReadMap()
	local wanted = {}
	for path, lamp in pairs(CONFIG.Lamps) do
		wanted[path] = {path = path, lamp = lamp}
	end
	for _, path in ipairs(CONFIG.Buildings) do
		wanted[path] = {path = path}
	end
	wanted[Aeris.Weather.Config.Buoys.Model] = {isBuoy = true}
	wanted[Aeris.Weather.Config.Buoys.FloatingModel] = {isBuoy = true}

	local models, buoys = {}, {}
	local props = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", wanted)
	for _, prop in ipairs(props or {}) do
		if prop.model.isBuoy then
			buoys[#buoys + 1] = prop
			continue
		end

		local path = prop.model.path
		if not models[path] then
			models[path] = ReadModel(path)
			coroutine.yield()
		end
		PlacePanes(prop, models[path])
		if prop.model.lamp then
			PlaceLamp(prop, prop.model.lamp)
		else
			PlaceWindows(prop, models[path])
		end
	end
	for _, lamp in ipairs(AerisArenes.CITY and AerisArenes.CITY.Lamps or {}) do
		PlaceLamp({pos = lamp.pos, ang = angle_zero}, CONFIG.CityLamp)
	end
	Aeris.Weather.SetBuoys(buoys)
end

function Aeris.Weather.PrepareLights()
	cells, nearCells, activeHalos = {}, {}, {}
	worker = coroutine.create(ReadMap)
end

local function Work()
	if not worker then
		for _, cell in ipairs(nearCells) do
			if not cell.isBuilt then
				worker = coroutine.create(BuildCell)
				coroutine.resume(worker, cell)

				return
			end
		end

		return
	end

	local limit = SysTime() + CONFIG.BuildBudget
	while SysTime() < limit do
		local isFine, message = coroutine.resume(worker)
		if not isFine then ErrorNoHalt("[Aeris Weather] " .. message .. "\n") end
		if coroutine.status(worker) == "dead" then
			worker = nil

			return
		end
	end
end

local function CollectHalos(eye)
	local config = CONFIG.Halo
	local found = {}
	for _, cell in ipairs(nearCells) do
		if cell.distance > config.Distance + CELL_SIZE then break end

		for _, halo in ipairs(cell.halos) do
			halo.distance = halo.pos:Distance(eye)
			if halo.distance < config.Distance then found[#found + 1] = halo end
		end
	end

	table.sort(found, function(a, b) return a.distance < b.distance end)
	for i = #found, config.Max + 1, -1 do
		found[i] = nil
	end

	return found
end

local function RefreshNear(eye)
	local near = {}
	for _, cell in pairs(cells) do
		cell.distance = cell.center:Distance(eye)
		if cell.distance < CONFIG.Distance then near[#near + 1] = cell end
	end
	table.sort(near, function(a, b) return a.distance < b.distance end)
	nearCells = near

	for _, halo in pairs(activeHalos) do
		halo.isNear = false
	end
	for _, halo in ipairs(CollectHalos(eye)) do
		halo.isNear = true
		activeHalos[halo] = halo
	end
end

hook.Add("Think", "Aeris.Weather.Lights", function()
	local night = Aeris.Weather.GetNight()
	if worker or night > 0 then Work() end
	if night <= 0 then return end

	if RealTime() < nextRefresh then return end

	nextRefresh = RealTime() + REFRESH_DELAY
	RefreshNear(viewOrigin)
end)

local function GetFade(distance, start, finish)
	return 1 - math.Clamp((distance - start) / (finish - start), 0, 1)
end

local function IsBehind(cell, view, forward)
	return (cell.center - view.origin):Dot(forward) < -CELL_SIZE
end

local tint = Vector()

local function SetTint(material, amount, color)
	tint:SetUnpacked(amount * color.r / 255, amount * color.g / 255, amount * color.b / 255)
	material:SetVector("$color2", tint)
end

local function DrawPoolMeshes(view, forward)
	for _, cell in ipairs(nearCells) do
		local step = math.ceil(GetFade(cell.distance, CONFIG.FadeDistance, CONFIG.Distance) * FADE_STEPS)
		if cell.pool and step > 0 and not IsBehind(cell, view, forward) then
			render.SetMaterial(lightMaterials[step])
			cell.pool:Draw()
		end
	end
end

local function DrawPools(view, night, forward)
	for step, material in ipairs(lightMaterials) do
		SetTint(material, night * step / FADE_STEPS, WHITE)
	end

	Aeris.Weather.PushPull(view.origin, LIGHT_PULL)
	DrawPoolMeshes(view, forward)
	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
	DrawPoolMeshes(view, forward)
	render.OverrideBlend(false)
	cam.PopModelMatrix()
end

local function DrawPanes(view, night, forward)
	for _, group in pairs(groups) do
		group.material:SetTexture("$basetexture", group.texture)
		SetTint(group.material, night * CONFIG.Panes * group.strength, group.color)
	end

	Aeris.Weather.PushPull(view.origin, PANE_PULL)
	for _, cell in ipairs(nearCells) do
		if cell.glows and not IsBehind(cell, view, forward) then
			for _, glow in ipairs(cell.glows) do
				render.SetMaterial(glow.group.material)
				glow.mesh:Draw()
			end
		end
	end
	cam.PopModelMatrix()
end

local function GetHaloLight(halo, view, night)
	halo.fade = math.Approach(halo.fade, halo.isNear and 1 or 0, FrameTime() * HALO_FADE_SPEED)
	if halo.fade == 0 then
		if not halo.isNear then activeHalos[halo] = nil end

		return 0
	end

	local toEye = view.origin - halo.pos
	local distance = toEye:Length()
	local facing = halo.normal and math.Clamp(toEye:Dot(halo.normal) / distance * 2, 0, 1) or 1
	if facing == 0 then return 0 end

	local probe = halo.normal and halo.pos or halo.pos + toEye * (LAMP_RADIUS / distance)
	local visible = util.PixelVisible(probe, VISIBILITY_RADIUS, halo.handle)
	local fade = GetFade(distance, CONFIG.Halo.FadeDistance, CONFIG.Halo.Distance)

	return halo.fade * facing * visible * fade * night * halo.strength
end

local haloColor = Color(0, 0, 0)

local function DrawHalos(view, night)
	for _, halo in pairs(activeHalos) do
		local light = GetHaloLight(halo, view, night)
		if light > MIN_LIGHT then
			haloColor:SetUnpacked(COLOR.r * light, COLOR.g * light, COLOR.b * light, 255)
			render.SetMaterial(halo.material)
			render.DrawSprite(halo.pos, halo.width, halo.height, haloColor)
		end
	end
end

function Aeris.Weather.DrawGlows(view, night)
	local forward = view.angles:Forward()
	viewOrigin = view.origin

	Aeris.Weather.SkipInteriors()
	DrawPools(view, night, forward)
	render.SetStencilEnable(false)
	DrawPanes(view, night, forward)
	DrawHalos(view, night)
	Aeris.Weather.DrawBuoys(view, night, forward)
	if AerisArenes.CITY then Aeris.Weather.DrawCity(view, night, forward) end
end

