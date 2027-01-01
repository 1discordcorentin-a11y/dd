-- oink.industries
-- lua source: addons/lp_redemarrage/lua/autorun/lp_redemarrage_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_redemarrage — redémarrages automatiques (05/11/2026)
    - 2 redémarrages par jour : 6 h et 19 h (heure de Paris, Config.Horaires), jamais moins d'1 h après un démarrage ;
    - préavis 30, 20, 15, 10, 5, 2, 1 min et 30 s (bandeau, chat, son) puis compte à rebours des 10 dernières secondes ;
    - braquages / go-fast / convoyeur fermés 20 min avant (seul le lancement est refusé) ;
    - fin propre : joueurs déconnectés avec un message (sauvegardes de déconnexion), 5 s d'attente, puis _restart ;
    - commandes (console / superadmin) : lp_redemarrage_info, lp_redemarrage_dans <min> [raison], lp_redemarrage_annuler,
      lp_redemarrage_frequentation.
    - console serveur uniquement : lp_redemarrage_panel [minutes] [motif], puis redémarrage depuis le panel.
    Remplace l'ancien addon « reboot_notifier » s'il est encore installé (à retirer : deux planifications sinon).
    Dépendances : aucune (facultatives : lp_hud pour le style, lp_core pour le journal).
---------------------------------------------------------------------------]]
LPReboot = LPReboot or {}
LPReboot.Version = "1.1.0"

local base = "lp_redemarrage/"
if SERVER then
    AddCSLuaFile(base .. "sh_config.lua")
    AddCSLuaFile(base .. "cl_redemarrage.lua")
end
include(base .. "sh_config.lua")
if SERVER then
    include(base .. "sv_redemarrage.lua")
    include(base .. "sv_blocages.lua")
    include(base .. "sv_frequentation.lua")
else
    include(base .. "cl_redemarrage.lua")
end

