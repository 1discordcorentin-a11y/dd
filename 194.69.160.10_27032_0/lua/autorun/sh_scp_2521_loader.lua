-- oink.industries
-- lua source: lua/autorun/sh_scp_2521_loader.lua
-- Point d'entrée unique de l'addon SCP-2521 : charge les fichiers dans l'ordre config → shared → serveur → client.
SCP_2521 = SCP_2521 or {}

local ROOT = "scp_2521/"

--- Charge un fichier Lua dans le bon realm d'après son préfixe (sv_, cl_, sh_).
-- @param path string : chemin relatif à lua/
-- @return nil
local function LoadFile(path)
    local prefix = string.GetFileFromFilename(path):sub(1, 3)

    if prefix == "sv_" then
        if SERVER then include(path) end
    elseif prefix == "cl_" then
        if SERVER then AddCSLuaFile(path) else include(path) end
    elseif prefix == "sh_" then
        if SERVER then AddCSLuaFile(path) end
        include(path)
    end
end

-- Configuration
LoadFile(ROOT .. "config/sh_config.lua")
LoadFile(ROOT .. "config/sv_config.lua")

-- Partagé
LoadFile(ROOT .. "capture/sh_capture.lua")
LoadFile(ROOT .. "notes/sh_notes.lua")
LoadFile(ROOT .. "settings/sh_settings.lua")

-- Serveur
LoadFile(ROOT .. "core/sv_resources.lua")
LoadFile(ROOT .. "detection/sv_detection.lua")
LoadFile(ROOT .. "detection/sv_languages.lua") -- charge aussi chaque fichier detection/languages/sv_*.lua
LoadFile(ROOT .. "capture/sv_capture.lua")
LoadFile(ROOT .. "capture/sv_witness.lua")
LoadFile(ROOT .. "sources/sv_source_chat.lua")
LoadFile(ROOT .. "sources/sv_source_voice.lua")
LoadFile(ROOT .. "sources/sv_source_hook.lua")
LoadFile(ROOT .. "integrations/sv_darkrp.lua")
LoadFile(ROOT .. "integrations/sv_textscreens.lua")
LoadFile(ROOT .. "notes/sv_notes.lua")
LoadFile(ROOT .. "notes/sv_notes_net.lua")
LoadFile(ROOT .. "settings/sv_settings_net.lua")

-- Client
LoadFile(ROOT .. "core/cl_ui.lua")
LoadFile(ROOT .. "capture/cl_timeline.lua")
LoadFile(ROOT .. "capture/cl_fade.lua")
LoadFile(ROOT .. "capture/cl_screen_effect.lua")
LoadFile(ROOT .. "capture/cl_witness_effect.lua")
LoadFile(ROOT .. "notes/cl_notes.lua")
LoadFile(ROOT .. "settings/cl_settings.lua")

