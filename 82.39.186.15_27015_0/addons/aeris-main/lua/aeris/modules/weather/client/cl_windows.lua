-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_windows.lua
local BLEND_ADDITIVE_GLOW = 5
local REFRESH_DELAY = 0.1
local INDOOR_STEP = 0.25

local windows = {}
local indoors = 0

for _, group in ipairs(Aeris.Weather.Config.Windows) do
	local glow = Material("aeris/weather/fenetre_" .. group.glow .. ".png", "noclamp mips smooth")

	for _, path in ipairs(group.materials) do
		local material = Material(path)
		if material:IsError() then continue end

		windows[#windows + 1] = {
			material = material,
			glow = glow,
			strength = group.strength,
			isClear = group.isClear
		}
	end
end

local function Prepare(window)
	local material = window.material

	material:SetTexture("$detail", window.glow:GetTexture("$basetexture"))
	material:SetFloat("$detailscale", 1)
	material:SetVector("$detailtint", Vector(1, 1, 1))
	material:SetInt("$detailblendmode", BLEND_ADDITIVE_GLOW)
	material:SetFloat("$detailblendfactor", 0)
	material:Recompute()
end

local function Refresh(window, night)
	local isReady = window.material:GetInt("$detailblendmode") == BLEND_ADDITIVE_GLOW
	if isReady and window.night == night then return end

	if not isReady then Prepare(window) end

	window.material:SetFloat("$detailblendfactor", night * window.strength)
	window.night = night
end

timer.Create("Aeris.Weather.Windows", REFRESH_DELAY, 0, function()
	local night = math.Round(1 - Aeris.Weather.GetDaylight(), 2)
	local eye = Aeris.Weather.State.eye
	indoors = math.Approach(indoors, eye and Aeris.Weather.IsIndoors(eye) and 1 or 0, INDOOR_STEP)

	for _, window in ipairs(windows) do
		Refresh(window, window.isClear and night * (1 - indoors) or night)
	end
end)

