-- oink.industries
-- lua source: addons/lbdh_specialites/lua/autorun/lbdh_specialites_loader.lua
--[[---------------------------------------------------------------------------
    LBDH - Maîtrise des Spécialités
    Chargeur principal.

    Système de progression PAR SPÉCIALITÉ (Anti-Tank, Engineer, Recon,
    Artillery, Service de Santé, Flamethrower... côté US comme ALL), totalement
    indépendant du système de niveau général du serveur.

    Chaque spécialité a son XP, son niveau et son temps de jeu propres, conservés
    définitivement. Changer de job ne remet jamais rien à zéro.

    Ordre de chargement (les fichiers `sh_` doivent précéder tout le reste :
    ils définissent LBDH_SPEC.Config, lu au scope des autres fichiers) :

        sh_config.lua        Configuration (formule d'XP, timers, permissions...)
        sh_specialities.lua  Déduction des spécialités depuis les jobs DarkRP
        sh_reglement.lua     Règlement par spécialité (affiché dans le F4)
        sv_config.lua        Identifiants BDD (jamais envoyé au client)
        sv_database.lua      Abstraction MySQL / SQLite
        sv_save.lua          Chargement / sauvegarde / réseau
        sv_level.lua         Tick d'XP, montées de niveau
        sv_rewards.lua       Paliers, déblocage, verrou des jobs
        sv_compat.lua        Cohabitation avec le système de niveau général
        sv_admin.lua         Commandes SAM d'administration
        sv_tuning.lua        Réglage en jeu de la courbe d'XP
        cl_hud.lua           Données client & notifications (pilules LimuleLib v3)
        cl_menu.lua          Menu (!specialites), composants LimuleLib v3
-----------------------------------------------------------------------------]]

LBDH_SPEC = LBDH_SPEC or {}

local BASE = "lbdh_specialites/"

if SERVER then
    -- Fichiers envoyés au client. sv_config.lua en est volontairement absent :
    -- il contient les identifiants de base de données.
    AddCSLuaFile(BASE .. "sh_config.lua")
    AddCSLuaFile(BASE .. "sh_specialities.lua")
    AddCSLuaFile(BASE .. "sh_reglement.lua")
    AddCSLuaFile(BASE .. "cl_hud.lua")
    AddCSLuaFile(BASE .. "cl_menu.lua")

    include(BASE .. "sh_config.lua")
    include(BASE .. "sh_specialities.lua")
    include(BASE .. "sh_reglement.lua")

    include(BASE .. "sv_config.lua")
    include(BASE .. "sv_database.lua")
    include(BASE .. "sv_save.lua")
    include(BASE .. "sv_level.lua")
    include(BASE .. "sv_rewards.lua")
    include(BASE .. "sv_compat.lua")
    include(BASE .. "sv_admin.lua")
    include(BASE .. "sv_tuning.lua")   -- après sv_admin : utilise CanAdmin

    print("[LBDH Spécialités] Addon chargé (serveur).")
else
    include(BASE .. "sh_config.lua")
    include(BASE .. "sh_specialities.lua")
    include(BASE .. "sh_reglement.lua")
    include(BASE .. "cl_hud.lua")
    include(BASE .. "cl_menu.lua")

    print("[LBDH Spécialités] Addon chargé (client).")
end

