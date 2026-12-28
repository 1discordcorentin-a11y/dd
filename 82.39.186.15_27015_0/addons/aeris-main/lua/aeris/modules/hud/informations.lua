-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/informations.lua
local tModule = {}

tModule["Name"] = "HUD"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{ path = "client/visibility.lua", realm = "cl" },
}

Aeris.HUD = Aeris.HUD or {}

return tModule
