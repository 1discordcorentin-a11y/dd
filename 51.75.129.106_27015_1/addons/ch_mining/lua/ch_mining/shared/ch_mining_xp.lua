-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/ch_mining_xp.lua
local PMETA = FindMetaTable( "Player" )

function PMETA:CH_Mining_GetXP()
	return self.CH_Mining_Experience and self.CH_Mining_Experience["xp"] or 0
end

function PMETA:CH_Mining_GetLevel()
	return self.CH_Mining_Experience and self.CH_Mining_Experience["level"] or 1
end

function PMETA:CH_Mining_GetXPMultiplier()
	return CH_Mining.Config.RankXPMultiplier[ self:GetUserGroup() ] or 1
end

function PMETA:CH_Mining_XPRequiredForLevel()
	local default = CH_Mining.Config.XPRequiredForLevelDefault
	local percent_increase = default / 100 * CH_Mining.Config.PercentIncreasePerLevel
	
	local cur_level = self:CH_Mining_GetLevel() + 1

	-- Return the default amount + ( their percentage increasement multiplied by their current level )
	return default + ( percent_increase * cur_level )
end
