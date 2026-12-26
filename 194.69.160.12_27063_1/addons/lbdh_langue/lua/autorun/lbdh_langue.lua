-- oink.industries
-- lua source: addons/lbdh_langue/lua/autorun/lbdh_langue.lua
--[[ LBDH Langue — version anglaise des menus et textes du serveur.

     Principe : les addons restent écrits en français. Côté client, un moteur
     (cl_moteur.lua) intercepte le dessin des textes (surface.DrawText,
     Panel:SetText, chat.AddText…) et remplace chaque texte français par son
     anglais s'il est connu du dictionnaire (lbdh_langue/en/*.lua). Un texte
     inconnu reste en français. Rien à changer dans les autres addons.

     Choix du joueur : convar client `lbdh_langue` = auto (suit la langue de
     Garry's Mod), fr ou en ; commandes du chat !english / !francais ;
     ligne « English version » dans le menu Échap. ]]

LBDH_Langue = LBDH_Langue or {}

local D = "lbdh_langue/"
local PARTIES = {
    "en/01_commun.lua",
    "en/02_f4.lua",
    "en/03_jobs.lua",
    "en/04_accueil.lua",
    "en/05_hud.lua",
    "en/06_front.lua",
    "en/07_escouades.lua",
    "en/08_caisses.lua",
    "en/09_courrier.lua",
    "en/10_soldbuch.lua",
    "en/10b_soldbuch_armes.lua",
    "en/10c_soldbuch_formations.lua",
    "en/10d_papiers.lua",
    "en/11_divers.lua",
    "en/12_specialites.lua",
    "en/13_vehicules.lua",
    "en/14_clerge.lua",
    "en/14b_clerge.lua",
    "en/15_artillerie.lua",
    "en/15b_boutique_extras.lua",
    "en/16_limulelib.lua",
    "en/17_darkrp.lua",
    "en/18_armes.lua",
    "en/19_restes.lua",
    "en/20_menus_v3.lua",
}

if SERVER then
    AddCSLuaFile(D .. "cl_moteur.lua")
    AddCSLuaFile(D .. "cl_commandes.lua")
    AddCSLuaFile(D .. "cl_exclusions.lua")
    for _, f in ipairs(PARTIES) do
        if file.Exists(D .. f, "LUA") then AddCSLuaFile(D .. f) end
    end
    include(D .. "sv_langue.lua")
    return
end

include(D .. "cl_moteur.lua")
for _, f in ipairs(PARTIES) do
    if file.Exists(D .. f, "LUA") then
        local ok, err = pcall(include, D .. f)
        if not ok then ErrorNoHalt("[LBDH Langue] " .. f .. " : " .. tostring(err) .. "\n") end
    end
end
include(D .. "cl_commandes.lua")
include(D .. "cl_exclusions.lua")
LBDH_Langue.Installer()

