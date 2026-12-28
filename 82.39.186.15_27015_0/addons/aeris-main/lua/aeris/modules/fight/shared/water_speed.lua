-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/water_speed.lua
local SPEED_MULTIPLIER = Aeris.Fight.Config.WaterTypeSpeedMultiplier

local function isWaterPokemon(ply)
	local pokemon = ply:GetCharacterPokemon()
	if not pokemon then return false end

	local types = pokemon.type
	if istable(types) then return table.HasValue(types, "water") end

	return types == "water"
end

hook.Add("SetupMove", "Aeris.Fight:WaterTypeSpeed", function(ply, mv)
	if ply:WaterLevel() == 0 or not isWaterPokemon(ply) then return end

	mv:SetMaxSpeed(mv:GetMaxSpeed() * SPEED_MULTIPLIER)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * SPEED_MULTIPLIER)
end)

