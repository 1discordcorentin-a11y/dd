-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/wardrobe/informations.lua
local tModule = {}

tModule["Name"] = "Garde-robe"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Wardrobe = Aeris.Wardrobe or {}

return tModule

