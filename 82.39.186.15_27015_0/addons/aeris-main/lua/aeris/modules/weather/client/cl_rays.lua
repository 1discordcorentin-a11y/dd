-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_rays.lua
local REFRESH_DELAY = 1

local rays = {}

for path, color in pairs(Aeris.Weather.Config.Rays) do
	local material = Material(path)
	if not material:IsError() then rays[material] = color end
end

timer.Create("Aeris.Weather.Rays", REFRESH_DELAY, 0, function()
	local daylight = Aeris.Weather.GetDaylight()

	for material, color in pairs(rays) do
		material:SetVector("$color2", color * daylight)
	end
end)

