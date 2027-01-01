-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/config/ch_mining_config_skills.lua
CH_Mining.Skills = CH_Mining.Skills or {}

--[[
	READ THIS ARTICLE HOW TO MODIFY SKILLS
	
	YOU CANNOT ADD NEW SKILLS - ONLY MODIFY EXISTING ONES!
	
	https://www.gmodstore.com/help/addon/mining/configuration-16/topics/skills
--]]

CH_Mining.Skills["Capacity"] = {
	Name = "Capacity",
	Icon = Material( "materials/craphead_scripts/mining/gui/skills/capacity.png", "noclamp smooth" ),
	Description = "Increase your mining inventory capacity.",
	Levels = {
		[0] = 200,
		[1] = 300,
		[2] = 500,
		[3] = 750,
		[4] = 1000,
		[5] = 1250,
		[6] = 1500,
		[7] = 2000,
		[8] = 2500,
		[9] = 3000,
		[10] = 4000,
	},
}

CH_Mining.Skills["Extraction"] = {
	Name = "Extraction",
	Icon = Material( "materials/craphead_scripts/mining/gui/skills/extraction.png", "noclamp smooth" ),
	Description = "Increase your mineral quantity per hit.",
	Levels = {
		[0] = { 1, 1 },
		[1] = { 1, 2 },
		[2] = { 3, 4 },
		[3] = { 5, 6 },
		[4] = { 7, 8 },
		[5] = { 9, 10 },
	},
}

CH_Mining.Skills["Experience"] = {
	Name = "Experience",
	Icon = Material( "materials/craphead_scripts/mining/gui/skills/experience.png", "noclamp smooth" ),
	Description = "Increase your experience gain per hit.",
	Levels = {
		[0] = { 2, 5 },
		[1] = { 5, 7 },
		[2] = { 7, 10 },
		[3] = { 10, 15 },
		[4] = { 15, 20 },
		[5] = { 20, 30 },
	},
}

CH_Mining.Skills["Speed"] = {
	Name = "Speed",
	Icon = Material( "materials/craphead_scripts/mining/gui/skills/speed.png", "noclamp smooth" ),
	Description = "Make your pickaxe swing faster.",
	Levels = {
		[0] = 2.5,
		[1] = 2.3,
		[2] = 2.1,
		[3] = 2,
		[4] = 1.5,
		[5] = 1,
	},
}

CH_Mining.Skills["Payout"] = {
	Name = "Payout",
	Icon = Material( "materials/craphead_scripts/mining/gui/skills/payout.png", "noclamp smooth" ),
	Description = "Increases how much the NPC pays you for minerals.", -- percentage increase
	Levels = {
		[0] = 0,
		[1] = 10,
		[2] = 20,
		[3] = 30,
		[4] = 40,
		[5] = 50,
	},
}

CH_Mining.Skills["Chance"] = {
	Name = "Chance",
	Icon = Material( "materials/craphead_scripts/mining/gui/skills/chance.png", "noclamp smooth" ),
	Description = "Increases the chance of a successful hit.", -- default chance is 50/50 then it increases
	Levels = {
		[0] = 40,
		[1] = 50,
		[2] = 60,
		[3] = 70,
		[4] = 80,
		[5] = 90,
	},
}
