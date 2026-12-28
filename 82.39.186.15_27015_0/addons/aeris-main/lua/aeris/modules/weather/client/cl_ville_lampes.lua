-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_ville_lampes.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local CONFIG = Aeris.Weather.Config.City
local CONE_MATERIAL = Material("aeris/weather/ville_cone")
local HALO_MATERIAL = CreateMaterial("AerisWeatherCityHalo", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow02",
	["$vertexcolor"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1
})

local MIN_LIGHT = 0.01
local PHASE_STEP = 2.4
local BREATH_RATE, BREATH = 0.35, 0.15

local searchlights, floods = {}, {}
local color = Color(0, 0, 0)
local foot, spot = Vector(), Vector()

local function setColor(tint, light)
	color:SetUnpacked(tint.r * light, tint.g * light, tint.b * light, 255)
end

local function getFade(distance, start, finish)
	return 1 - math.Clamp((distance - start) / (finish - start), 0, 1)
end

local function drawHalos(near, view, night)
	local halo = CONFIG.Halo
	render.SetMaterial(HALO_MATERIAL)
	for _, entry in ipairs(near) do
		local size = entry.lamp.lamp.halo
		local light = night * halo.Strength * getFade(entry.distance, CONFIG.LampFade, CONFIG.LampDistance)
		if size and light > MIN_LIGHT then
			setColor(CONFIG.LampColor, light)
			for _, pos in ipairs(entry.lamp.lights) do
				spot:Set(view.origin)
				spot:Sub(pos)
				spot:Normalize()
				spot:Mul(halo.Pull)
				spot:Add(pos)
				render.DrawSprite(spot, size, size, color)
			end
		end
	end
end

local function drawCones(near, night)
	local cones = CONFIG.Cones
	render.SetMaterial(CONE_MATERIAL)
	for _, entry in ipairs(near) do
		local width = entry.lamp.lamp.cone
		local light = night * cones.Strength * getFade(entry.distance, cones.Fade, cones.Distance)
		if width and light > MIN_LIGHT then
			setColor(CONFIG.LampColor, light)
			for _, pos in ipairs(entry.lamp.lights) do
				foot:SetUnpacked(pos.x, pos.y, entry.lamp.pos.z + cones.Lift)
				render.DrawBeam(pos, foot, width, 0, 1, color)
			end
		end
	end
end

local function readSearchlights()
	searchlights, floods = {}, {}
	for _, building in ipairs(CITY.Buildings or {}) do
		local config = CONFIG.Searchlights[building.name]
		for _, offset in ipairs(config and config.lights or {}) do
			searchlights[#searchlights + 1] = {
				pos = LocalToWorld(offset, angle_zero, building.pos, Angle(0, building.yaw, 0)),
				config = config,
				phase = #searchlights * PHASE_STEP
			}
		end
		local flood = CONFIG.Floods[building.name]
		for _, beam in ipairs(flood and flood.beams or {}) do
			floods[#floods + 1] = {
				from = LocalToWorld(beam[1], angle_zero, building.pos, Angle(0, building.yaw, 0)),
				to = LocalToWorld(beam[2], angle_zero, building.pos, Angle(0, building.yaw, 0)),
				config = flood
			}
		end
	end
end

local function drawFloods(night, origin)
	for _, flood in ipairs(floods) do
		local config = flood.config
		local light = night * getFade(flood.from:Distance(origin), CONFIG.LampFade, CONFIG.LampDistance)
		if light > MIN_LIGHT then
			render.SetMaterial(HALO_MATERIAL)
			setColor(config.color, light)
			render.DrawSprite(flood.from, config.halo, config.halo, color)
			render.SetMaterial(CONE_MATERIAL)
			setColor(config.color, light * config.haze)
			render.DrawBeam(flood.from, flood.to, config.width, 0, 1, color)
		end
	end
end

local function drawSearchlights(night)
	local sweep, time = CONFIG.Sweep, CurTime()
	render.SetMaterial(HALO_MATERIAL)
	for _, light in ipairs(searchlights) do
		setColor(light.config.color, night)
		render.DrawSprite(light.pos, sweep.Halo, sweep.Halo, color)
	end
	render.SetMaterial(CONE_MATERIAL)
	for _, light in ipairs(searchlights) do
		local config = light.config
		local yaw = math.deg(time * sweep.Turn + light.phase)
		local lean = sweep.Lean + math.sin(time * sweep.Turn * 1.7 + light.phase) * sweep.Sway
		local direction = Angle(lean - 90, yaw, 0):Forward()
		setColor(config.color, night * config.strength)
		render.DrawBeam(light.pos, light.pos + direction * config.length, config.width, 0, 1, color)
	end

	local crater = CONFIG.Crater
	setColor(crater.color, night * crater.strength * (1 + BREATH * math.sin(time * BREATH_RATE)))
	render.DrawBeam(crater.pos, crater.pos + vector_up * crater.length, crater.width, 0, 1, color)
end

function Aeris.Weather.DrawCityLamps(visible, view, night, isCourt)
	local near = {}
	for _, sector in ipairs(visible) do
		for _, lamp in ipairs(sector.lamps) do
			local distance = lamp.pos:Distance(view.origin)
			if distance < CONFIG.LampDistance then near[#near + 1] = {lamp = lamp, distance = distance} end
		end
	end

	drawCones(near, night)
	if not isCourt then
		drawSearchlights(night)
		drawFloods(night, view.origin)
	end
	drawHalos(near, view, night)
end

hook.Add("InitPostEntity", "aeris/weather/read-searchlights", readSearchlights)
if IsValid(LocalPlayer()) then timer.Simple(0, readSearchlights) end

