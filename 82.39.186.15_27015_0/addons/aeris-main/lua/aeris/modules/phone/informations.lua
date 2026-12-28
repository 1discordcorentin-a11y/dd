-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/informations.lua
local tModule = {}

tModule["Name"] = "Téléphone Motisma"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/sh_main.lua", realm = "sh"},
	{path = "server/sv_main.lua", realm = "sv"},
	{path = "client/cl_main.lua", realm = "cl"},
	{path = "client/cl_screen.lua", realm = "cl"},
	{path = "client/cl_widgets.lua", realm = "cl"},
}

Aeris.Phone = Aeris.Phone or {}

return tModule

