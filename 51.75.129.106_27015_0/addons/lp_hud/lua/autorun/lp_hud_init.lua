-- oink.industries
-- lua source: addons/lp_hud/lua/autorun/lp_hud_init.lua
--[[-------------------------------------------------------------------------
    LP HUD (Liberty Paris) : chargement
    HUD « Capsule », alertes, notifications, menus F4 / TAB / C, sélecteur d'armes, actions (G), 3e personne.
    Polices et icônes : pack Workshop « Liberty Paris - Polices » (lp_polices).
---------------------------------------------------------------------------]]

LPHud = LPHud or {}
LPHud.Version = "3.4.0"   -- 29/12 : 3.4.0 TAB sans le métier des autres joueurs (staff excepté) + effectifs Police / Pompiers ; 28/12 : 3.3.1 plus de points de joueurs sur la minimap ni sur la grande carte

local base = "lp_hud/"
local client = { "cl_base.lua", "cl_dialogues.lua", "cl_disposition.lua", "cl_capsule.lua", "cl_notifs.lua", "cl_f4_data.lua", "cl_logo_donnees1.lua", "cl_logo_donnees2.lua", "cl_logo.lua", "cl_reglement.lua", "cl_f4.lua",
                 "cl_tab.lua", "cl_menu_c.lua", "cl_raccourcis.lua", "cl_actions.lua", "cl_3e.lua", "cl_chat_options.lua", "cl_chat.lua", "cl_chat_commandes.lua", "cl_selecteur.lua",
                 "cl_carte_donnees1.lua", "cl_carte_donnees2.lua", "cl_carte_donnees3.lua", "cl_carte_donnees4.lua",
                 "cl_carte_donnees5.lua", "cl_carte_donnees6.lua", "cl_carte_donnees7.lua", "cl_carte_donnees8.lua", "cl_routes_donnees.lua", "cl_marqueurs_donnees1.lua", "cl_marqueurs_donnees2.lua", "cl_gps.lua", "cl_lieux.lua", "cl_minimap.lua", "cl_carte.lua" }
local partage = { "sh_config.lua", "sh_actions.lua", "sh_retraits.lua" }
local serveur = { "sv_actions.lua", "sv_menu.lua", "sv_chat.lua" }

if SERVER then
    -- logo du F4 (tour + « LIBERTY PARIS ») : téléchargé par les joueurs s'il n'est pas dans le pack Workshop
    for _, f in ipairs({ "embleme", "embleme_eclat", "embleme_halo", "embleme_or", "embleme_or_halo", "texte", "texte_eclat" }) do
        resource.AddSingleFile("materials/lp_hud/" .. f .. ".png")
    end
    for _, f in ipairs(partage) do AddCSLuaFile(base .. f) end
    for _, f in ipairs(client) do AddCSLuaFile(base .. f) end
    for _, f in ipairs(partage) do include(base .. f) end
    for _, f in ipairs(serveur) do include(base .. f) end
else
    for _, f in ipairs(partage) do include(base .. f) end
    for _, f in ipairs(client) do include(base .. f) end
end

