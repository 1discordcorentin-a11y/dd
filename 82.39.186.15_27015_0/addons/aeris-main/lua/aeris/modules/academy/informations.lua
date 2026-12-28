-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/informations.lua
local tModule = {}

tModule["Name"] = "Académie"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/codec.lua", realm = "sh"},
	{path = "server/storage.lua", realm = "sv"},
	{path = "server/boards.lua", realm = "sv"},
	{path = "client/strokes.lua", realm = "cl"},
	{path = "client/canvas.lua", realm = "cl"},
	{path = "client/ui.lua", realm = "cl"},
	{path = "client/pen.lua", realm = "cl"},
}

Aeris.Academy = Aeris.Academy or {}

return tModule

