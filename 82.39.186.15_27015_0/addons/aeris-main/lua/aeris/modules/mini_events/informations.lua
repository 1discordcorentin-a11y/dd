-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/informations.lua
local tModule = {}

tModule["Name"] = "MiniEvents"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "server/sv_main.lua", realm = "sv"},
}

Aeris.MiniEvents = Aeris.MiniEvents or {}
Aeris.MiniEvents.Handlers = Aeris.MiniEvents.Handlers or {}

return tModule

