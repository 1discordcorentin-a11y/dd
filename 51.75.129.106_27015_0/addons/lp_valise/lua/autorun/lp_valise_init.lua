-- oink.industries
-- lua source: addons/lp_valise/lua/autorun/lp_valise_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_valise 1.1.0 (11/11/2026) — valise piégée posée par le staff, désamorcée par le RAID
    - Le staff pose une valise (vraie bombe ou fausse alerte) avec un compte à rebours ; appel 17 « Colis suspect » automatique.
    - La valise bipe de plus en plus vite. Seul le RAID (Opérateur, Chef) peut l'ouvrir (E) : mini-jeu en 2 étapes :
        1. dévisser les 4 vis du couvercle (clic maintenu 1,5 s sur chaque vis, sans en sortir) ;
        2. 6 fils dont un fil piège à 0,0 V : mesurer chaque fil (clic droit maintenu 1 s, valeur donnée par le serveur),
           puis couper dans l'ordre de la consigne (tirée pour chaque valise : du plus haut au plus bas, ou l'inverse).
           Mauvais fil = 45 s en moins ; 3e erreur ou fil piège = explosion.
      Fausse alerte : une fois le couvercle ouvert, la valise est vide.
    - Compte à rebours à zéro : explosion avec dégâts autour (coma possible). Tout est vérifié par le serveur.
    Commandes (accès ULX « lp_valise », superadmin par défaut) : lp_valise_poser [minutes] [fausse 0|1], lp_valise_retirer,
    lp_valise_liste. Dépendances : DarkRP, lp_hud (fenêtre) ; facultatives : lp_telephone (appel 17), lp_core (journal), ULib.
    Page « Valises » du panneau staff F6 (lp_moderation) : poser devant soi, liste, aller voir, retirer (1.1.0).
    Modèle : pack Workshop « Liberty Paris - Valise » (« Suitcase » par Moon_Studio, Sketchfab, CC BY 4.0) ;
    sans le pack, valise du jeu de base (HL2).
---------------------------------------------------------------------------]]
LPValise = LPValise or {}
LPValise.Version = "1.4.0"   -- 08/12 : explosion ≈ 21 m + grand effet (flash, champignon, feux) ; Simon 6 voyants, 4 manches, plus rapide ; 1.3.0 : épreuves aléatoires (séquence, interrupteurs, fréquence) avant les fils ; disparition 5 s après ; 1.2.0 : grosse explosion (≈ 14 m, mortelle à 4-5 m, effets et sifflement)

AddCSLuaFile("lp_valise/sh_config.lua")
AddCSLuaFile("lp_valise/cl_valise.lua")
AddCSLuaFile("lp_valise/cl_staff.lua")
include("lp_valise/sh_config.lua")

if SERVER then
    include("lp_valise/sv_valise.lua")
else
    include("lp_valise/cl_valise.lua")
    include("lp_valise/cl_staff.lua")
end

