-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_ville_arbres.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local CONFIG = Aeris.Weather.Config.City.Trees
local GROUP_SIZE = 10
local MIN_LIGHT = 0.02

local groups, materials = {}, {}
local amount = Vector()

local function getMaterial(path)
	if not materials[path] then
		materials[path] = CreateMaterial("AerisWeatherTree" .. string.GetFileFromFilename(path), "UnlitGeneric", {
			["$basetexture"] = path,
			["$vertexcolor"] = 1,
			["$translucent"] = 1,
			["$additive"] = 1,
			["$nocull"] = 1
		})
	end

	return materials[path]
end

local function findLights(tree, lamps)
	local lights = {}
	for _, lamp in ipairs(lamps) do
		for _, pos in ipairs(lamp.lights) do
			if pos:Distance2D(tree.pos) < CONFIG.Reach * 1.5 then lights[#lights + 1] = pos end
		end
	end

	return lights
end

local function getLight(pos, lights)
	local light = 0
	for _, source in ipairs(lights) do
		light = light + math.max(1 - pos:Distance(source) / CONFIG.Reach, 0) ^ CONFIG.Falloff
	end

	return math.min(light, 1)
end

local function addTree(group, tree, parts, lights)
	for _, part in ipairs(parts) do
		local path = string.lower(part.material)
		local vertices = group.parts[path] or {}
		group.parts[path] = vertices
		for index = 1, #part.triangles, 3 do
			local corners, brightest = {}, 0
			for step = 0, 2 do
				local vertex = part.triangles[index + step]
				local pos = LocalToWorld(vertex.pos, angle_zero, tree.pos, tree.ang)
				local light = getLight(pos, lights)
				brightest = math.max(brightest, light)
				local color = Color(CONFIG.Color.r * light, CONFIG.Color.g * light, CONFIG.Color.b * light)
				corners[step + 1] = {pos = pos, u = vertex.u, v = vertex.v, color = color}
			end
			if brightest > MIN_LIGHT then table.Add(vertices, corners) end
		end
	end
end

local function finish(group)
	group.center = group.sum / group.count
	group.meshes = {}
	for path, vertices in pairs(group.parts) do
		if #vertices > 0 then
			local built = Mesh()
			built:BuildFromTriangles(vertices)
			group.meshes[#group.meshes + 1] = {mesh = built, material = getMaterial(path)}
		end
		coroutine.yield()
	end
	group.parts = nil
	for _, pos in ipairs(group.places) do
		group.radius = math.max(group.radius, pos:Distance(group.center) + CONFIG.Size)
	end
	groups[#groups + 1] = group
end

local function sortByPlace(a, b)
	local first, second = math.floor(a.pos.x / CONFIG.Cell), math.floor(b.pos.x / CONFIG.Cell)
	if first ~= second then return first < second end

	return a.pos.y < b.pos.y
end

function Aeris.Weather.PlantCityTrees(trees, lamps)
	groups = {}
	local models, group = {}, nil
	table.sort(trees, sortByPlace)
	for _, tree in ipairs(trees) do
		local path, lights = tree.model.path, findLights(tree, lamps)
		if #lights > 0 then
			models[path] = models[path] or util.GetModelMeshes(path) or {}
			group = group or {parts = {}, places = {}, sum = Vector(), count = 0, radius = 0}
			addTree(group, tree, models[path], lights)
			group.places[#group.places + 1] = tree.pos
			group.sum:Add(tree.pos)
			group.count = group.count + 1
			if group.count == GROUP_SIZE then
				finish(group)
				group = nil
			end
			coroutine.yield()
		end
	end
	if group then finish(group) end
end

function Aeris.Weather.DrawCityTrees(shown, isVisible)
	local strength = shown * CONFIG.Strength
	amount:SetUnpacked(strength, strength, strength)
	for _, material in pairs(materials) do material:SetVector("$color2", amount) end
	for _, group in ipairs(groups) do
		if isVisible(group) then
			for _, part in ipairs(group.meshes) do
				render.SetMaterial(part.material)
				part.mesh:Draw()
			end
		end
	end
end

