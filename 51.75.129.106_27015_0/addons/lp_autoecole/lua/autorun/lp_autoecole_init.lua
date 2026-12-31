-- oink.industries
-- lua source: addons/lp_autoecole/lua/autorun/lp_autoecole_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_autoecole — passage du permis de conduire (27/10/2026)
    Pas de métier : système automatique.
      1. Code de la route sur un PC de l'auto-école (10 questions, 8 bonnes réponses, 150 €).
      2. Examen de conduite automatique avec la voiture de l'auto-école sur un parcours balisé (500 €).
    Réussite → permis B (12 points) délivré par lp_police (LPPolice.Permis.Delivrer).
    Dépendances : DarkRP, Glide, lp_core, lp_police 1.10.0 (permis), lp_hud (polices, couleurs) ; facultatives :
    lp_economie (paiement par la banque), lp_moderation (logs « argent »).
---------------------------------------------------------------------------]]
LPAutoEcole = LPAutoEcole or {}
LPAutoEcole.Version = "1.3.0"   -- 28/12 : plusieurs candidats à la fois (départ libéré dès que la voiture est partie, poste utilisable debout), 2 erreurs Lua corrigées

local base = "lp_autoecole/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "cl_autoecole.lua")
include(base .. "sh_config.lua")

if SERVER then
    local function chargerServeur()
        if LPAutoEcole.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_autoecole] lp_core est introuvable : l'auto-école est désactivée.\n")
            return
        end
        LPAutoEcole.ServeurCharge = true
        include(base .. "sv_questions.lua")
        include(base .. "sv_base.lua")
        include(base .. "sv_code.lua")
        include(base .. "sv_conduite.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPAE.Serveur", function() chargerServeur() end) end
else
    include(base .. "cl_autoecole.lua")
end

