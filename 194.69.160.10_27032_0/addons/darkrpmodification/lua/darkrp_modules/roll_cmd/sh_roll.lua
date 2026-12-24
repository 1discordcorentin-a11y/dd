-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/roll_cmd/sh_roll.lua
-- /roll · config + declaration DarkRP
ROLLCONF = {
	cmd = "roll",
	tchatmsg = " a obtenu un ",
	min = 1,
	max = 100,
	cooldown = 1.5,
}

DarkRP.declareChatCommand({
	command = ROLLCONF.cmd,
	description = "Lance un de (1-100).",
	delay = ROLLCONF.cooldown,
})

