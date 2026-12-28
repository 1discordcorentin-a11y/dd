-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/epreuve/informations.lua
local tModule = {}

tModule["Name"] = "Epreuve"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Epreuve = Aeris.Epreuve or {}

return tModule

