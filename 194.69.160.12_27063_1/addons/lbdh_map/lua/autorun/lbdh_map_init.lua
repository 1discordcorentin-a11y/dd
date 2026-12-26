-- oink.industries
-- lua source: addons/lbdh_map/lua/autorun/lbdh_map_init.lua
--[[---------------------------------------------------------------------------
    LBDH - Carte "M"

    Réglages du quadrillage militaire de la carte "M" (colonnes en lettres,
    lignes en chiffres : A1, B3...), pour se donner des coordonnées :

      - sh_config.lua : nombre de colonnes (le côté d'une case en découle) ;
      - cl_minimap.lua : convars archivées du joueur (lbdh_map_grid,
        lbdh_map_capture) et commande lbdh_map_diag.

    Le dessin lui-même n'est plus ici. Depuis le retrait de
    mg_capture_the_flag (24/10), la carte "M" est la « Carte du front » de
    lbdh_capture, qui trace le quadrillage et son interrupteur en lisant ces
    réglages. L'ancienne greffe sur MG_CTF.OpenMiniMap, qui ne pouvait plus
    s'exécuter, a été retirée le 10/11.

    Réglages purement clients (chacun voit ce qu'il veut) : le choix survit à
    la déconnexion.
-----------------------------------------------------------------------------]]

LBDH_Map = LBDH_Map or {}

local BASE = "lbdh_map/"

if SERVER then
    -- Ce fichier s'envoie LUI-MÊME au client. Sans cette ligne, le client ne
    -- reçoit jamais le chargeur : il n'inclut donc rien, et tout le côté client
    -- de l'addon n'existe pas. Un fichier de lua/autorun/ n'est PAS transmis
    -- d'office -- seul le rechargement à chaud d'un déploiement le pousse aux
    -- clients connectés, ce qui masque le bug jusqu'au prochain démarrage à
    -- froid, où tout disparaît.
    AddCSLuaFile()

    AddCSLuaFile(BASE .. "sh_config.lua")
    AddCSLuaFile(BASE .. "cl_minimap.lua")

    include(BASE .. "sh_config.lua")
else
    include(BASE .. "sh_config.lua")
    include(BASE .. "cl_minimap.lua")
end

