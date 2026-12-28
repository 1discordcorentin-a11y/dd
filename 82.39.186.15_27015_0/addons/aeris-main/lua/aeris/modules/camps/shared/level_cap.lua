-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/shared/level_cap.lua
function Aeris.Camps:GetLevelCap(iMaxLevel)
	return iMaxLevel + self.Config.LevelGap.MaxLevelsAbove
end

function Aeris.Camps:IsAboveCap(pPlayer, iCap)
	return iCap > 0 and Aeris.Fight.IsPokemonPlayer(pPlayer) and Aeris.Leveling:GetPokemonLevel(pPlayer) > iCap
end

function Aeris.Camps:IsOutleveled(pPlayer, eWild)
	if not Aeris.Fight.IsWildPokemon(eWild) or not eWild.GetLevelCap then return false end

	return self:IsAboveCap(pPlayer, eWild:GetLevelCap())
end

function Aeris.Camps:GetBiomeName(sPreset)
	local tNames = Aeris.Weather.Config.BiomeNames

	return tNames[string.match(sPreset, "^%a+")] or tNames.iles
end

