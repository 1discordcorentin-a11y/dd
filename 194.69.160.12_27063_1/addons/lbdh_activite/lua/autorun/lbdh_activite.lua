-- oink.industries
-- lua source: addons/lbdh_activite/lua/autorun/lbdh_activite.lua
--[[ LBDH Activité du front : actif automatique par vote commun.
     Remplace actif_passif_disabled (cycle lancé à la main avec !activite).

     Aucune dépendance dure : le cycle et le vote tournent sans aucune lib.
     - Affichages (cadre de la phase, panneau de vote) : LimuleLib v3 (Limule.UI),
       avec un repli minimal sans elle (cl_front.lua, cl_vote.lua).
     - Réglages en jeu (sh_config) : encore enregistrés par l'ancienne lib
       (LimuleLib.ServerConfig, page « Réglages LBDH »), seul point de contact
       restant avec elle. Ce fichier trie avant limulelib_loader.lua : sh_config
       réessaie son inscription une fois tous les autoruns passés. ]]

LBDH_Activite = LBDH_Activite or {}

local DOSSIER = "lbdh_activite/"

AddCSLuaFile(DOSSIER .. "sh_config.lua")
AddCSLuaFile(DOSSIER .. "cl_activite.lua")
AddCSLuaFile(DOSSIER .. "cl_vote.lua")
AddCSLuaFile(DOSSIER .. "cl_front.lua")
AddCSLuaFile(DOSSIER .. "cl_aerien.lua")

include(DOSSIER .. "sh_config.lua")

if SERVER then
    include(DOSSIER .. "sv_activite.lua")
    include(DOSSIER .. "sv_discord.lua")
    include(DOSSIER .. "sv_bilan.lua")
    include(DOSSIER .. "sv_soiree.lua")
    include(DOSSIER .. "sv_regles.lua")
else
    include(DOSSIER .. "cl_activite.lua")
    include(DOSSIER .. "cl_vote.lua")
    include(DOSSIER .. "cl_front.lua")
    include(DOSSIER .. "cl_aerien.lua")
end

