-- oink.industries
-- lua source: addons/soldbuch/lua/autorun/ww2_soldbuch_loader.lua
--[[ ============================================================================
    PAPIERS MILITAIRES (ex-« Soldbuch ») — autorun/ww2_soldbuch_loader.lua
    Charge l'addon dans le bon ordre. Le fichier PARTAGÉ (sh) est inclus des
    deux côtés AVANT tout le reste, car client et serveur en dépendent.
    Refonte 30/11/2026 : plus de menu radial, de verrous de champ, d'emblèmes ni de fiche des armes ;
    le livret est dessiné par cl_papiers.lua (3 onglets : Identité / Service / Contrôles).
============================================================================ ]]

local CLIENT_FILES = {
    "ww2_soldbuch/cl_render.lua",          -- polices et petits outils de dessin
    "ww2_soldbuch/cl_soldbuch_ui.lua",     -- outils communs des fenêtres (LimuleLib v3)
    "ww2_soldbuch/cl_soldbuch_forms.lua",  -- brouillons et reprises de formulaire
    "ww2_soldbuch/cl_soldbuch.lua",        -- fenêtres papier (popups, photo, formations)
    "ww2_soldbuch/cl_soldbuch_outils.lua", -- signatures, tampons, formulaires (limite 64 Ko)
    "ww2_soldbuch/cl_papiers.lua",         -- le livret lui-même, la fenêtre des persos, le contrôle
}

if SERVER then
    AddCSLuaFile("ww2_soldbuch/sh_medals_catalog.lua")   -- catalogue médailles (avant sh : sh construit l'index)
    AddCSLuaFile("ww2_soldbuch/sh_soldbuch.lua")
    for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end

    include("ww2_soldbuch/sh_medals_catalog.lua")
    include("ww2_soldbuch/sh_soldbuch.lua")
    include("ww2_soldbuch/sv_soldbuch.lua")
else
    include("ww2_soldbuch/sh_medals_catalog.lua")
    include("ww2_soldbuch/sh_soldbuch.lua")
    for _, f in ipairs(CLIENT_FILES) do include(f) end
end

