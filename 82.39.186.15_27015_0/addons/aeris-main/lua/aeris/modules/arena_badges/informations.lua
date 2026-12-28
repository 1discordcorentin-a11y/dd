-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/arena_badges/informations.lua
local tModule = {}

tModule["Name"] = "Arena Badges"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.ArenaBadges = Aeris.ArenaBadges or {}

return tModule

