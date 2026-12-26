-- oink.industries
-- lua source: addons/lbdh_propinfo/lua/autorun/lbdh_propinfo_init.lua
--[[---------------------------------------------------------------------------
    LBDH - Prop Info (auteur + compteur de props, réservé au mode admin)

    Quand un membre du staff est EN MODE ADMIN (commande !admin de l'Improved
    Admin System), viser un prop affiche un petit panneau HUD indiquant :
        - l'auteur du prop (propriétaire FPP/CPPI, càd le joueur qui l'a spawn) ;
        - le nombre de constructions que ce joueur possède actuellement sur la
          map (et le total d'entités possédées, à titre indicatif).

    Rien ne s'affiche tant qu'on n'est pas en mode admin. ATTENTION : !admin
    vient de l'addon improved_admin_system, PAS de SAM -- l'état se lit via
    ply:AdminStatus() (nwvar IPR "State"), cf. LBDH_PropInfo.IsAdminMode. La
    v1 testait la nwvar SAM "cloaked" (posée uniquement par !cloak) et ne
    s'affichait donc jamais.

    Le comptage est calculé côté SERVEUR (autoritatif) sur requête throttlée,
    car le client ne connaît pas forcément la propriété de tous les props.

    Ordre de chargement (sh_config.lua d'abord : il pose LBDH_PropInfo.Config,
    IsProp et IsAdminMode, lus au scope des autres fichiers) :

        sh_config.lua   Configuration (classes props/constructions) + helpers
        sv_query.lua    Réception des requêtes, comptage CPPI, réponse réseau
        cl_hud.lua      Trace visée, requête throttlée, dessin du panneau, diag

    Dépendances : improved_admin_system (mode admin) et FPP/CPPI du gamemode
    DarkRP (CPPIGetOwner). Les deux sont présents sur le serveur.
-----------------------------------------------------------------------------]]

LBDH_PropInfo = LBDH_PropInfo or {}

local BASE = "lbdh_propinfo/"

if SERVER then
    -- Ce fichier s'envoie LUI-MÊME au client : sans ça, un démarrage à froid ne
    -- pousse jamais le chargeur au client et tout le côté client disparaît
    -- (cf. lbdh_reco). AddCSLuaFile() sans argument = ce fichier.
    AddCSLuaFile()

    AddCSLuaFile(BASE .. "sh_config.lua")
    AddCSLuaFile(BASE .. "cl_hud.lua")

    include(BASE .. "sh_config.lua")
    include(BASE .. "sv_query.lua")
else
    include(BASE .. "sh_config.lua")
    include(BASE .. "cl_hud.lua")
end

