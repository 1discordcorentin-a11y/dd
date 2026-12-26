-- oink.industries
-- lua source: addons/lbdh_accueil/lua/autorun/lbdh_accueil.lua
--[[ LBDH Accueil : guide des joueurs qui arrivent pour la première fois.

     - fenêtre d'arrivée (une seule fois), liste « Premiers pas » qui se coche
       toute seule, F4 qui montre où cliquer, conseils au bon moment, guide
       complet (!guide), recrues signalées aux gradés de leur camp ;
     - « nouveau » = DarkRP signale la toute première connexion
       (onPlayerFirstJoined), ou joueur déjà venu avec très peu d'heures de jeu
       (réglage « Rattrapage ») ;
     - tout est réglable en jeu : Réglages LBDH → « Accueil des nouveaux ».

     Ce fichier trie avant limulelib_loader.lua : LimuleLib n'existe pas encore
     ici, elle est lue au moment de s'en servir (sh_config réessaie son
     inscription une fois tous les autoruns passés). ]]

LBDH_Accueil = LBDH_Accueil or {}

local DOSSIER = "lbdh_accueil/"

AddCSLuaFile()
AddCSLuaFile(DOSSIER .. "sh_config.lua")
AddCSLuaFile(DOSSIER .. "sh_core.lua")
AddCSLuaFile(DOSSIER .. "cl_style.lua")
AddCSLuaFile(DOSSIER .. "cl_etat.lua")
AddCSLuaFile(DOSSIER .. "cl_accueil.lua")
AddCSLuaFile(DOSSIER .. "cl_liste.lua")
AddCSLuaFile(DOSSIER .. "cl_conseils.lua")
AddCSLuaFile(DOSSIER .. "cl_guide.lua")
AddCSLuaFile(DOSSIER .. "cl_f4.lua")
AddCSLuaFile(DOSSIER .. "cl_recrues.lua")

include(DOSSIER .. "sh_config.lua")
include(DOSSIER .. "sh_core.lua")

if SERVER then
    include(DOSSIER .. "sv_accueil.lua")
    include(DOSSIER .. "sv_recrues.lua")
else
    include(DOSSIER .. "cl_style.lua")
    include(DOSSIER .. "cl_etat.lua")
    include(DOSSIER .. "cl_accueil.lua")
    include(DOSSIER .. "cl_liste.lua")
    include(DOSSIER .. "cl_conseils.lua")
    include(DOSSIER .. "cl_guide.lua")
    include(DOSSIER .. "cl_f4.lua")
    include(DOSSIER .. "cl_recrues.lua")
end

