-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tattoo/informations.lua
local tModule = {}

tModule["Name"] = "Tatoueur"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Tattoo = Aeris.Tattoo or {}

return tModule

