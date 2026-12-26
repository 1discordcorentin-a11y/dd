-- oink.industries
-- lua source: addons/lbdh_reco/lua/autorun/lbdh_reco_init.lua
--[[---------------------------------------------------------------------------
    LBDH - Reconnaissance (marquage aux jumelles)

    Les jobs de reconnaissance (Recon US / Aufklärung ALL) peuvent, en visant
    aux jumelles, marquer une cible ennemie. Le marquage apparaît chez tous les
    alliés du repéreur : en jeu (repère 3D façon Call of Duty) et sur la carte
    "M" du serveur, pendant une durée limitée qui dépend du type de cible
    (infanterie ~1 min, véhicule/char ~2 min).

    Ordre de chargement (sh_config.lua d'abord : il définit LBDH_Reco.Config,
    lu au scope des autres fichiers) :

        sh_config.lua     Configuration (durées, jobs autorisés, portée...)
        sh_util.lua       Camps, éligibilité, détection des véhicules
        sv_marks.lua      Trace de marquage, stockage et réseau
        cl_marks.lua      Réception, repères 3D en jeu, HUD des jumelles
        cl_minimap.lua    Greffe des repères sur la carte "M" (mg_capture_the_flag)

    Les SWEPs vivent dans lua/weapons/weapon_lbdh_reco_* : ce sont des copies
    des jumelles de `military_stuff` avec le système de marquage en plus.
-----------------------------------------------------------------------------]]

LBDH_Reco = LBDH_Reco or {}

local BASE = "lbdh_reco/"

if SERVER then
    -- Ce fichier s'envoie LUI-MÊME au client. Sans cette ligne, le client ne
    -- reçoit jamais le chargeur : il n'inclut donc rien, et tout le côté client
    -- de l'addon n'existe pas. Un fichier de lua/autorun/ n'est PAS transmis
    -- d'office -- seul le rechargement à chaud d'un déploiement le pousse aux
    -- clients connectés, ce qui masque le bug jusqu'au prochain démarrage à
    -- froid, où tout disparaît.
    AddCSLuaFile()

    AddCSLuaFile(BASE .. "sh_config.lua")
    AddCSLuaFile(BASE .. "sh_util.lua")
    AddCSLuaFile(BASE .. "cl_marks.lua")
    AddCSLuaFile(BASE .. "cl_minimap.lua")

    include(BASE .. "sh_config.lua")
    include(BASE .. "sh_util.lua")
    include(BASE .. "sv_marks.lua")
else
    include(BASE .. "sh_config.lua")
    include(BASE .. "sh_util.lua")
    include(BASE .. "cl_marks.lua")
    include(BASE .. "cl_minimap.lua")
end

