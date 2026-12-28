-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/afk/shared/config.lua
Aeris.Afk.Config = {
	IdleTime = 600,
	EnterDelay = 10,
	RetryDelay = 30,
	ActivityInterval = 20,

	JumpInterval = 6,
	DailyCap = 1500,
	SaveInterval = 60,

	Offers = {
		{id = "xp", cost = 100, amount = 100},
		{id = "money", cost = 100, amount = 50},
		{id = "diamonds", cost = 100, amount = 1}
	},

	ChatCommands = {
		["!afk"] = true,
		["/afk"] = true
	}
}

