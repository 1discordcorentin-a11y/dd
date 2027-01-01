-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/ch_mining_skills.lua
local PMETA = FindMetaTable( "Player" )

function PMETA:CH_Mining_IsSkillMaxed( skill )
	return self.CH_Mining_Skills[ skill ] >= #CH_Mining.Skills[ skill].Levels
end

function PMETA:CH_Mining_CanAffordSkill()
	return self.CH_Mining_Skills[ "Points" ] >= 1
end

function PMETA:CH_Mining_GetSkillPoints( skill )
	return self.CH_Mining_Skills[ skill ]
end

function PMETA:CH_Mining_GetSkillPointsTotal()
	return self.CH_Mining_Skills[ "Points" ]
end
