-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/animation-wheel/informations.lua
local tModule = {}

tModule["Name"] = "AnimationWheel"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/menu_animations.lua", realm = "sh"},
	{path = "shared/wheel_themes.lua", realm = "sh"}
}

Aeris.AnimationWheel = {}

return tModule
