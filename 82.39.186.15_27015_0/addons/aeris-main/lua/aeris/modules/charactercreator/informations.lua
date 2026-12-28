-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/informations.lua
local tModule = {}

tModule["Name"] = "Character Creator"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/za_config.lua", realm = "sh" },
    { path = "shared/za_anchors.lua", realm = "sh" },
    { path = "shared/za_sheet.lua", realm = "sh" },
    { path = "client/za_colors.lua", realm = "cl" },
    { path = "client/za_compo.lua", realm = "cl" },
    { path = "client/za_body.lua", realm = "cl" },
    { path = "client/za_ui.lua", realm = "cl" },
    { path = "client/za_scene.lua", realm = "cl" },
    { path = "client/za_creator.lua", realm = "cl" },
    { path = "client/trainer_load.lua", realm = "cl" },
}

Aeris.CharacterCreator = {}

return tModule
