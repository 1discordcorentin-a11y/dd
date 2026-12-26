-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/autorun/cl_artillery_init.lua
--[[ Calculateur d'Artillerie — chargeur.
     Ordre imposé : config -> balistique partagée -> socle (lib v3, palette, notifications, primitives)
     -> instruments -> vue aérienne -> carte -> console -> touches -> rappel à l'écran.
     10/11 : cl_controls.lua (adaptateurs des boutons de l'ancienne lib) retiré, la console crée les
     composants de LimuleLib v3 elle-même. ]]

local SHARED = {
    "artillery_computer/shared/sh_config.lua",
    "artillery_computer/shared/sh_ballistics.lua",
}

local CLIENT_FILES = {
    "artillery_computer/client/cl_style.lua",
    "artillery_computer/client/cl_widgets.lua",
    "artillery_computer/client/cl_aerial.lua",
    "artillery_computer/client/cl_map_panel.lua",
    "artillery_computer/client/cl_ui.lua",
    "artillery_computer/client/cl_keys.lua",
    "artillery_computer/client/cl_hud.lua",
}

if SERVER then
    -- Le chargeur s'envoie lui-même : lua/autorun/ n'est pas transmis d'office,
    -- donc sans ça un serveur qui a l'addon seul côté serveur ne charge rien
    -- chez le client.
    AddCSLuaFile()

    for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
    for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
end

for _, f in ipairs(SHARED) do include(f) end

if SERVER then
    include("artillery_computer/server/sv_artillery_security.lua")
    return
end

for _, f in ipairs(CLIENT_FILES) do include(f) end

print("[Artillery Computer] Loaded.")

