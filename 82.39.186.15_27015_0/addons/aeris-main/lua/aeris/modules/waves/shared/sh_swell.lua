-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/shared/sh_swell.lua
local Waves = Aeris.Waves
local CONFIG = Waves.Config
local SWELL = CONFIG.Swell

local LONG_WAVES = 4

local cos = math.cos

function Waves.GetTime()
	return CurTime() % CONFIG.Period
end

function Waves.GetStorm(wind, rain)
	return math.Clamp((wind + rain * 0.15 - 0.1) / 0.9, 0, 1)
end

function Waves.GetSwellSlope(x, y, storm)
	local time, amplitude = Waves.GetTime(), Lerp(storm, CONFIG.CalmHeight, CONFIG.StormHeight)
	local slopeX, slopeY = 0, 0
	for i = 1, LONG_WAVES do
		local wave = SWELL[i]
		local phase = wave[3] * (wave[1] * x + wave[2] * y) - wave[5] * time
		local slope = wave[3] * wave[4] * amplitude * cos(phase)
		slopeX, slopeY = slopeX + wave[1] * slope, slopeY + wave[2] * slope
	end

	return slopeX, slopeY
end

