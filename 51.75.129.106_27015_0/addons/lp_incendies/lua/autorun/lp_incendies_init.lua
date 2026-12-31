-- oink.industries
-- lua source: addons/lp_incendies/lua/autorun/lp_incendies_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_incendies — sapeurs-pompiers et incendies (27/10/2026)
    Extension de « DarkRP Fire System » 2.7.5 + « Weapons DLC » 1.4.8 (Crap-Head, GModStore) :
    leurs fichiers ne sont PAS modifiés ; on remplace à l'exécution ce qui coûte cher ou ne
    convient pas, et on ajoute nos systèmes.
      - performances : feux transmis seulement aux joueurs proches, traitement serveur ralenti
        et sans calcul inutile, effets client à émetteur unique et niveau de détail, lance à
        incendie sans parcours de toute la carte, plafonds de feux ;
      - départs de feu (sv_departs) : seulement s'il y a des pompiers en service ; aucun appel
        automatique, ce sont les joueurs qui préviennent le 18 (lp_telephone) ;
      - pompiers = catégorie DarkRP « Sapeurs-pompiers » ; métier Pyromane (incendies volontaires) ;
      - véhicules lp_glide qui explosent : chance de prendre feu ;
      - prime d'intervention à la banque ; journal ; commandes du staff (allumer / éteindre).

    Dépendances : DarkRP, DarkRP Fire System (+ Weapons DLC conseillé), lp_core.
    Facultatives : lp_economie (banque), lp_telephone (appels 18), lp_glide v176 (feux de véhicules).
---------------------------------------------------------------------------]]
LPInc = LPInc or {}
LPInc.Version = "1.2.2"   -- 08/12 : lance à incendie utilisable près du FPTL

local base = "lp_incendies/"
AddCSLuaFile(base .. "sh_interventions.lua")
AddCSLuaFile(base .. "cl_interventions.lua")
for _, f in ipairs({ "sh_config.lua", "sh_base.lua", "sh_lance.lua", "sh_darkrp.lua", "sh_traduction.lua", "cl_feu.lua" }) do
    AddCSLuaFile(base .. f)
end
include(base .. "sh_config.lua")
include(base .. "sh_base.lua")
include(base .. "sh_lance.lua")
include(base .. "sh_darkrp.lua")
include(base .. "sh_traduction.lua")
include(base .. "sh_interventions.lua")

if SERVER then
    local function chargerServeur()
        if LPInc.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_incendies] lp_core est introuvable : incendies désactivés.\n")
            return
        end
        LPInc.ServeurCharge = true
        include(base .. "sv_compat.lua")
        include(base .. "sv_departs.lua")
        include(base .. "sv_lieux.lua")
        include(base .. "sv_staff.lua")
        include(base .. "sv_interventions.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPInc.Serveur", function() chargerServeur() end) end
else
    include(base .. "cl_feu.lua")
    include(base .. "cl_interventions.lua")
end

