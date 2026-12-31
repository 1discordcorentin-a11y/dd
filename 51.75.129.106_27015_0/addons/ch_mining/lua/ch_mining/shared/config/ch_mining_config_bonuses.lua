-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/config/ch_mining_config_bonuses.lua
CH_Mining.Bonuses = CH_Mining.Bonuses or {}

--[[
	READ THIS ARTICLE HOW TO EDIT THIS FILE
	
	https://www.gmodstore.com/help/addon/mining/configuration-16/topics/bonuses
--]]

CH_Mining.Bonuses["bonus_minerals"] = {
	Name = "Double Minerals",
	RequiredLevel = 20,
	BonusFunction = function( ply, mineral, amount, xp )
		CH_Mining.AddMineral( ply, mineral, amount, true )
	end,
}

CH_Mining.Bonuses["bonus_xp"] = {
	Name = "Double XP",
	RequiredLevel = 4,
	BonusFunction = function( ply, mineral, amount, xp )
		CH_Mining.AddXP( ply, xp )
	end,
}

CH_Mining.Bonuses["bonus_money"] = {
	Name = "$5,000 DarkRP Money",
	RequiredLevel = 5,
	BonusFunction = function( ply, mineral, amount, xp )
		ply:addMoney( 5000 )
	end,
}

CH_Mining.Bonuses["bonus_skill_point"] = {
	Name = "Skill Point",
	RequiredLevel = 10,
	BonusFunction = function( ply, mineral, amount, xp )
		CH_Mining.AddSkill( ply, "Points" )
	end,
}
