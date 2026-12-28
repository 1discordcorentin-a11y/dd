-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surnom/shared/config.lua
Aeris.Surnom.Config = Aeris.Surnom.Config or {}

local CFG = Aeris.Surnom.Config

CFG.MaxLength = 12
CFG.ChangeDelay = 600

CFG.Commands = {
	["/surnom"] = true,
	["!surnom"] = true
}

