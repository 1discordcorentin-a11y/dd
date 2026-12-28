-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/informations.lua
local tModule = {}

tModule["Name"] = "Accessoires"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{ path = "shared/config.lua", realm = "sh" },
	{ path = "shared/utils.lua", realm = "sh" },
	{ path = "shared/bone_names.lua", realm = "sh" },
	{ path = "shared/items.lua", realm = "sh" },
	{ path = "server/main.lua", realm = "sv" },
	{ path = "client/utils.lua", realm = "cl" },
	{ path = "client/interface.lua", realm = "cl" },
	{ path = "client/main.lua", realm = "cl" },
}

Aeris.ACC = Aeris.ACC or {}

return tModule

