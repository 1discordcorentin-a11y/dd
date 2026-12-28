-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/postprocess/informations.lua
local tModule = {}

tModule["Name"] = "Post Process"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "client/config.lua", realm = "cl"},
	{path = "client/main.lua", realm = "cl"}
}

Aeris.PostProcess = Aeris.PostProcess or {}

return tModule

