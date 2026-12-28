-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_ville_projecteurs.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local CONFIG = Aeris.Weather.Config.City.Floods
local STENCIL_BITS = 255

local volumes = {}

local function addVolume(building, volume)
	local boxes = {}
	for step = 0, volume.steps - 1 do
		local inset = Vector(volume.inset, volume.inset, 0) * step
		boxes[#boxes + 1] = {mins = volume.mins + inset, maxs = volume.maxs - inset}
	end

	volumes[#volumes + 1] = {
		pos = building.pos,
		ang = Angle(0, building.yaw, 0),
		center = building.pos,
		radius = volume.maxs:Length(),
		boxes = boxes,
		light = volume.light
	}
end

local function readVolumes()
	volumes = {}
	for _, building in ipairs(CITY.Buildings or {}) do
		local flood = CONFIG[building.name]
		for _, volume in ipairs(flood and flood.volumes or {}) do addVolume(building, volume) end
	end
end

local function markBox(volume, box)
	render.ClearStencil()
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	render.SetColorMaterial()
	render.SetStencilZFailOperation(STENCIL_INCR)
	render.CullMode(MATERIAL_CULLMODE_CW)
	render.DrawBox(volume.pos, volume.ang, box.mins, box.maxs, color_white)
	render.SetStencilZFailOperation(STENCIL_DECR)
	render.CullMode(MATERIAL_CULLMODE_CCW)
	render.DrawBox(volume.pos, volume.ang, box.mins, box.maxs, color_white)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideDepthEnable(false, false)
	render.OverrideColorWriteEnable(false, false)
end

local function brighten(light, shown)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
	cam.Start2D()
		surface.SetDrawColor(light.r * shown, light.g * shown, light.b * shown)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
	render.OverrideBlend(false)
end

function Aeris.Weather.DrawCityFloods(shown, isVisible)
	for _, volume in ipairs(volumes) do
		if isVisible(volume) then
			render.SetStencilWriteMask(STENCIL_BITS)
			render.SetStencilTestMask(STENCIL_BITS)
			render.SetStencilReferenceValue(0)
			render.SetStencilPassOperation(STENCIL_KEEP)
			render.SetStencilFailOperation(STENCIL_KEEP)
			render.SetStencilEnable(true)
			for _, box in ipairs(volume.boxes) do
				markBox(volume, box)
				brighten(volume.light, shown)
			end
			render.SetStencilEnable(false)
		end
	end
end

hook.Add("InitPostEntity", "aeris/weather/read-floods", readVolumes)
if IsValid(LocalPlayer()) then timer.Simple(0, readVolumes) end

