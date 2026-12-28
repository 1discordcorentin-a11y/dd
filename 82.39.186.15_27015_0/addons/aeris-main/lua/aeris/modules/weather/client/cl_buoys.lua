-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_buoys.lua
local CONFIG = Aeris.Weather.Config.Buoys
local COLOR = Aeris.Weather.Config.Lights.Color

local BODY_PULL = 0.998
local VISIBILITY_RADIUS = 8
local LAMP_RADIUS = 26
local MIN_LIGHT = 0.01
local SAME_PLACE = 16
local SINGLE_SCALE = Vector(1, 1, 1)
local MERGED_SCALE = Vector(1.15, 1.15, 1.15)
local MERGED_OFFSET = Vector(0, 8.6, 0)

local HALO_MATERIAL = CreateMaterial("AerisWeatherBuoyHalo", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow02",
	["$vertexcolor"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1,
	["$nofog"] = 1
})

local REFLECTION_MATERIAL = CreateMaterial("AerisWeatherBuoyReflection", "UnlitGeneric", {
	["$basetexture"] = "particle/particle_glow_04",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1,
	["$nofog"] = 1
})

local buoys = {}
local bodyParts = {}

local function BuildBody()
	bodyParts = {}
	for _, part in ipairs(util.GetModelMeshes(CONFIG.Model) or {}) do
		local path = string.lower(part.material)
		if not CONFIG.Body.Materials[path] then continue end

		local built = Mesh()
		built:BuildFromTriangles(part.triangles)
		bodyParts[#bodyParts + 1] = {
			mesh = built,
			texture = Material(path):GetTexture("$basetexture"),
			material = CreateMaterial("AerisWeatherBuoy" .. #bodyParts, "UnlitGeneric", {
				["$basetexture"] = "color/white",
				["$additive"] = 1
			})
		}
	end
end

local function IsKnown(pos)
	for _, buoy in ipairs(buoys) do
		if buoy.origin:DistToSqr(pos) < SAME_PLACE ^ 2 then return true end
	end

	return false
end

local function AddBuoy(origin, ang, scale)
	local isInWater = bit.band(util.PointContents(origin), CONTENTS_WATER) ~= 0
	if not isInWater or IsKnown(origin) then return end

	local matrix = Matrix()
	matrix:SetTranslation(origin)
	matrix:SetAngles(ang)
	matrix:Scale(scale)
	buoys[#buoys + 1] = {
		origin = origin,
		pos = LocalToWorld(CONFIG.Lamp, angle_zero, origin, ang),
		matrix = matrix,
		handle = util.GetPixelVisibleHandle()
	}
end

function Aeris.Weather.SetBuoys(props)
	buoys = {}
	for _, prop in ipairs(props) do
		AddBuoy(prop.pos, prop.ang, SINGLE_SCALE)
	end
	for _, center in ipairs(CONFIG.MergedInMap) do
		AddBuoy(center + MERGED_OFFSET, angle_zero, MERGED_SCALE)
	end
	if #buoys > 0 then BuildBody() end
end

local function GetFade(distance, finish, start)
	return 1 - math.Clamp((distance - start) / (finish - start), 0, 1)
end

local tint = Vector()

local function DrawBodies(view, night, near)
	local amount = night * CONFIG.Body.Strength / 255
	tint:SetUnpacked(COLOR.r * amount, COLOR.g * amount, COLOR.b * amount)

	Aeris.Weather.PushPull(view.origin, BODY_PULL)
	for _, part in ipairs(bodyParts) do
		part.material:SetTexture("$basetexture", part.texture)
		part.material:SetVector("$color2", tint)
		render.SetMaterial(part.material)
		for _, buoy in ipairs(near) do
			cam.PushModelMatrix(buoy.matrix, true)
			part.mesh:Draw()
			cam.PopModelMatrix()
		end
	end
	cam.PopModelMatrix()
end

local lightColor = Color(0, 0, 0)

local function SetLight(light)
	lightColor:SetUnpacked(COLOR.r * light, COLOR.g * light, COLOR.b * light, 255)

	return lightColor
end

local function GetWater(pos)
	local field = Aeris.Waves.Field
	if not field then return pos.z - CONFIG.Lamp.z, 0, 0 end

	local height, slopeX, slopeY = Aeris.Waves.GetPlane(pos.x, pos.y, field.level)

	return field.level + height, slopeX, slopeY
end

local function DrawReflection(pos, water, slopeX, slopeY, eye, light)
	local config = CONFIG.Reflection
	local toEye = eye - pos
	toEye.z = 0
	toEye:Normalize()
	local side = Vector(-toEye.y, toEye.x, 0) * config.Width / 2
	local center = Vector(pos.x, pos.y, water)

	local function OnWater(offset)
		offset.z = offset.x * slopeX + offset.y * slopeY

		return center + offset
	end

	local back, front = toEye * -config.Width / 2, toEye * (config.Length - config.Width / 2)
	render.SetMaterial(REFLECTION_MATERIAL)
	render.DrawQuad(OnWater(back - side), OnWater(back + side), OnWater(front + side), OnWater(front - side),
		SetLight(light * config.Strength))
end

local function DrawBuoy(buoy, view, night)
	local pos, toEye = buoy.pos, view.origin - buoy.pos
	local distance = buoy.distance
	local visible = util.PixelVisible(pos + toEye * (LAMP_RADIUS / distance), VISIBILITY_RADIUS, buoy.handle)
	local light = visible * night * CONFIG.Strength * GetFade(distance, CONFIG.Distance, CONFIG.FadeDistance)
	if light < MIN_LIGHT then return end

	local reflection = CONFIG.Reflection
	if distance < reflection.Distance then
		local water, slopeX, slopeY = GetWater(pos)
		local fade = GetFade(distance, reflection.Distance, reflection.Distance / 2)
		DrawReflection(pos, water, slopeX, slopeY, view.origin, light * fade)
	end

	local size = math.max(CONFIG.Halo, distance * CONFIG.FarScale)
	render.SetMaterial(HALO_MATERIAL)
	render.DrawSprite(pos, size, size, SetLight(light))
end

local function FollowWaves(buoy)
	if not Aeris.Waves.Field then return end

	if buoy.floater == nil then buoy.floater = Aeris.Waves.FindFloater(buoy.origin) or false end
	if buoy.floater == false or not IsValid(buoy.floater.entity) then return end

	buoy.pos = buoy.floater.entity:LocalToWorld(CONFIG.Lamp)
	buoy.matrix = buoy.floater.entity:GetWorldTransformMatrix()
end

function Aeris.Weather.DrawBuoys(view, night, forward)
	local shown, near = {}, {}
	for _, buoy in ipairs(buoys) do
		FollowWaves(buoy)
		buoy.distance = buoy.pos:Distance(view.origin)
		local isAhead = (buoy.pos - view.origin):Dot(forward) > -CONFIG.Halo
		if isAhead and buoy.distance < CONFIG.Distance then
			shown[#shown + 1] = buoy
			if buoy.distance < CONFIG.Body.Distance then near[#near + 1] = buoy end
		end
	end

	DrawBodies(view, night, near)
	for _, buoy in ipairs(shown) do
		DrawBuoy(buoy, view, night)
	end
end

