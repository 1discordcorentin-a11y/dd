-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_ice.lua
local Biomes = Aeris.Biomes

local GLINT_RATE = 42
local MIN_ALPHA = 0.01
local CLEAR_CLOUDS = 0.3
local NIGHT_START = 0.35
local GLINT = Biomes.Glow

local Spawn, Push, Count = Biomes.Spawn, Biomes.Push, Biomes.Count
local Rand = math.Rand

local scene = {}
local strength = 0

function scene.Refresh()
	local night = math.Clamp((Biomes.Night - NIGHT_START) / (1 - NIGHT_START), 0, 1)
	local cover = math.Clamp((Aeris.Weather.State.clouds - CLEAR_CLOUDS) / (1 - CLEAR_CLOUDS), 0, 1)
	strength = night * (1 - cover) * (1 - Aeris.Weather.State.fog)
end

function scene.Update()
	if Biomes.IsBusy then return end

	for _ = 1, Count(GLINT_RATE) do
		local column = Biomes.PickColumn()
		if not column then return end

		local particle = Spawn(GLINT, column.x, column.y, column.z - Rand(150, 520), Rand(0.4, 1), 255, 0, Rand(1.5, 4), 0)
		if particle then
			local tone = 0.45 + 0.55 * Biomes.Shade
			Push(particle, Biomes.WindX * 25, Biomes.WindY * 25, -18)
			particle:SetColor(190 * tone, 225 * tone, 255 * tone)
		end
	end
end

function scene.DrawSky()
	local power = strength * Biomes.Fade
	if power >= MIN_ALPHA then Biomes.DrawAurora(power) end
end

function scene.Draw()
	local power = strength * Biomes.Fade
	if power >= MIN_ALPHA then Biomes.DrawAuroraGlow(power) end
end

Biomes.Scenes.glace = scene

