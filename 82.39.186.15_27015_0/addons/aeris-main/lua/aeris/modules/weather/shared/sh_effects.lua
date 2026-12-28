-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/shared/sh_effects.lua
local CONFIG = Aeris.Weather.Config
local GAMEPLAY = CONFIG.Gameplay

local function getType(pos)
	return CONFIG.Types[Aeris.Weather.Get(Aeris.Weather.GetBiome(pos))]
end

function Aeris.Weather.IsRaining(biome)
	return CONFIG.Types[Aeris.Weather.Get(biome)].rain > 0
end

function Aeris.Weather.IsAfterRain(biome)
	return CurTime() < GetGlobalFloat("Aeris.Weather:AfterRain:" .. biome, 0)
end

function Aeris.Weather.GetFishingMultiplier(pos)
	return getType(pos).rain > 0 and GAMEPLAY.RainFishing or 1
end

function Aeris.Weather.GetBurnMultiplier(pos)
	return getType(pos).rain > 0 and GAMEPLAY.RainBurn or 1
end

function Aeris.Weather.GetSpeedMultiplier(pos)
	return getType(pos).snow > 0 and GAMEPLAY.SnowSpeed or 1
end

function Aeris.Weather.GetFlyDrainMultiplier(pos)
	return getType(pos).wind >= GAMEPLAY.StrongWind and GAMEPLAY.WindFlyDrain or 1
end

function Aeris.Weather.GetAttackMultiplier(attackType, pos)
	local boost = GAMEPLAY.AttackTypes[Aeris.Weather.Get(Aeris.Weather.GetBiome(pos))]

	return boost and boost.type == attackType and boost.multiplier or 1
end

function Aeris.Weather.GetBerryMultiplier(pos)
	return Aeris.Weather.IsAfterRain(Aeris.Weather.GetBiome(pos)) and GAMEPLAY.AfterRainBerries or 1
end

hook.Add("SetupMove", "aeris/weather/slow-in-snow", function(ply, mv)
	local active = GetGlobalString("Aeris.Weather:Active", "")
	if active == "" or CONFIG.Types[Aeris.Weather.Get(active)].snow == 0 then return end
	if ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return end

	local multiplier = Aeris.Weather.GetSpeedMultiplier(mv:GetOrigin())
	if multiplier == 1 then return end

	mv:SetMaxSpeed(mv:GetMaxSpeed() * multiplier)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * multiplier)
end)

