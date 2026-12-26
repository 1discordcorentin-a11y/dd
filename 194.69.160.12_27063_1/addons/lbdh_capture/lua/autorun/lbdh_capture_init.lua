-- oink.industries
-- lua source: addons/lbdh_capture/lua/autorun/lbdh_capture_init.lua
--[[---------------------------------------------------------------------------
    LBDH - Points de capture, direction « Front »

    Système de capture complet, sans mg_ctf depuis le 24/10 :
      - moteur (sv_moteur.lua) : mêmes règles que mg_ctf (neutralisation puis
        prise, effectifs minimum, gel quand c'est contesté, touche E au mât) ;
      - points de chaque map dans data/lbdh_capture/points/<map>.json, repris
        une fois de data/mg_ctf/ (sv_points.lua) ;
      - outil des points en main pour les admins (cl_outil.lua, sv_outil.lua) ;
      - drapeau animé de Military Stuff 1 au motif du camp ;
      - habillage : marqueurs monde, objectifs sur la boussole, panneau de
        capture, bannières, fil d'événements, sons courts, carte M, ordre de
        capture par secteurs.
-----------------------------------------------------------------------------]]

LBDH_Capture = LBDH_Capture or {}

local BASE = "lbdh_capture/"

local PARTAGES = { "sh_config.lua", "sh_secteurs.lua", "sh_formes.lua", "sh_reglages.lua", "sh_postes.lua" }
local CLIENT_ = { "cl_etat.lua", "cl_ui.lua", "cl_sons.lua", "cl_aa.lua", "cl_hud.lua", "cl_carte_cavigny.lua", "cl_carte_coutances.lua",
                  "cl_carte.lua", "cl_carte_fenetre.lua", "cl_carte_staff.lua", "cl_postes.lua", "cl_outil.lua", "cl_outil_fiche.lua" }
local SERVEUR = { "sv_points.lua", "sv_moteur.lua", "sv_etat.lua", "sv_carte.lua", "sv_carte_staff.lua", "sv_postes.lua", "sv_manche.lua", "sv_outil.lua" }

if SERVER then
    -- Ce fichier s'envoie lui-même au client (voir lbdh_map : sans cette
    -- ligne, un démarrage à froid ne livre jamais le chargeur).
    AddCSLuaFile()
    for _, f in ipairs(PARTAGES) do AddCSLuaFile(BASE .. f) end
    for _, f in ipairs(CLIENT_) do AddCSLuaFile(BASE .. f) end
    for _, f in ipairs(PARTAGES) do include(BASE .. f) end
    for _, f in ipairs(SERVEUR) do include(BASE .. f) end
else
    for _, f in ipairs(PARTAGES) do include(BASE .. f) end
    for _, f in ipairs(CLIENT_) do include(BASE .. f) end
end

