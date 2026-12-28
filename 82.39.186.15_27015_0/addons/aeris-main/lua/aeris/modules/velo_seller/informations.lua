-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/informations.lua
local tModule = {}

tModule["Name"] = "Vendeur de vélos"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.VeloSeller = Aeris.VeloSeller or {}

return tModule

