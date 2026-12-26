-- oink.industries
-- lua source: addons/lbdh_setspawn_batch/lua/autorun/lbdh_setspawn_batch_init.lua
--[[---------------------------------------------------------------------------
    LBDH - Set Spawn en masse (batch)

    DarkRP ne sait poser un spawn que job par job : /setspawn <commande>. Avec
    ~160 jobs c'est interminable, et le chat GMod tronque de toute facon les
    messages longs (~126 caracteres) : coller une liste entiere dans le chat ne
    marche pas.

    Cet addon ajoute :
        - un menu (!setspawns, ou console : lbdh_setspawns) avec une zone ou on
          COLLE la liste des jobs -- une commande par ligne, ou toute une serie
          de "/setspawn xxx" recopiees telles quelles : tout est nettoye ;
        - les jokers : "specialite_*" applique a tous les jobs dont la commande
          commence par specialite_ ;
        - trois modes : remplacer (= /setspawn), ajouter (= /addspawn) et
          supprimer (= /removespawn) ;
        - la position : la tienne, ou le point que tu vises ;
        - les commandes chat /setspawns, /addspawns, /removespawns (courtes
          listes uniquement, limite du chat) -- sans argument elles ouvrent le
          menu.

    Meme privilege que le /setspawn d'origine : DarkRP_AdminCommands (CAMI),
    verifie cote serveur a chaque application.

    Ordre de chargement (sh_parse.lua d'abord : il pose LBDH_SetSpawnBatch,
    l'analyse du texte colle et la resolution des jobs, utilisees des deux
    cotes) :

        sh_parse.lua    Constantes, nettoyage du texte colle, jokers, resolution
        sv_apply.lua    Verif. privilege, ecriture des spawns, commandes chat
        cl_menu.lua     Menu en composants LimuleLib v3 (zone de collage, liste des jobs, rapport)
-----------------------------------------------------------------------------]]

LBDH_SetSpawnBatch = LBDH_SetSpawnBatch or {}

local BASE = "lbdh_setspawn_batch/"

if SERVER then
    -- Ce fichier s'envoie LUI-MEME au client : sans ca, un demarrage a froid ne
    -- pousse jamais le chargeur au client et tout le cote client disparait.
    AddCSLuaFile()

    AddCSLuaFile(BASE .. "sh_parse.lua")
    AddCSLuaFile(BASE .. "cl_menu.lua")

    include(BASE .. "sh_parse.lua")
    include(BASE .. "sv_apply.lua")
else
    include(BASE .. "sh_parse.lua")
    include(BASE .. "cl_menu.lua")
end

