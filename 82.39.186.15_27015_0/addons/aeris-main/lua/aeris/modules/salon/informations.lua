-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/salon/informations.lua
local tModule = {}

tModule["Name"] = "Salon"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "server/sv_path.lua", realm = "sv"}
}

Aeris.Salon = Aeris.Salon or {}

return tModule

