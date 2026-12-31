-- oink.industries
-- lua source: addons/lp_secours/lua/autorun/lp_secours_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_secours — secours à personne (27/10/2026)
    Extension de « Advanced Medic Mod » 2.4.2 (GModStore) : ses fichiers ne sont PAS modifiés ;
    on règle, corrige et branche à l'exécution.
      - soignants = tous les pompiers en service (même matériel pour tous) ;
      - coma : réapparition possible après 30 s sans pompier en service, 2 min s'il y en a ;
      - sac de mort (lp_inventaire) seulement à la vraie mort, jamais pendant le coma ;
      - 1.1.0 : 20 à 50 % de l'argent liquide tombe aussi à la vraie mort (sv_argent.lua) ;
      - 1.2.0 : réapparition en maintenant R 1,5 s (Coma.Touche / Maintien), plus au clic ;
      - pas d'appel automatique : un témoin qui voit un blessé est invité à composer le 18 ;
      - gardés : PNJ hôpital (soin payant), seringue de poison (illégal) ;
        retirés : chimie (fioles, médicaments), radio / scanner, terminal ;
      - corrections : duplication d'armes à la réanimation, téléportation et achats à distance ;
      - performances : plus de recherche de tous les corps à chaque image, terminal dessiné de près seulement ;
      - Glide : brancard dans le VSAV et l'AR ; français partout ; interface Liberty Paris.
    Dépendances : DarkRP, Advanced Medic Mod (Workshop 1112537374 pour les modèles), lp_hud.
    Facultatives : lp_pompiers, lp_inventaire 1.5, lp_police, lp_core (journal).
---------------------------------------------------------------------------]]
LPSecours = LPSecours or {}
LPSecours.Version = "1.2.1"   -- 29/12 : 1.2.1 coma de 5 min (au lieu de 2) quand un pompier est en service ; 10/12 : réapparition en maintenant R (plus au clic) ; 1.1.0 : argent à la mort

local base = "lp_secours/"
for _, f in ipairs({ "sh_config.lua", "sh_base.lua", "sh_darkrp.lua", "sh_actions.lua", "cl_secours.lua" }) do AddCSLuaFile(base .. f) end
include(base .. "sh_config.lua")
include(base .. "sh_base.lua")
include(base .. "sh_darkrp.lua")
include(base .. "sh_actions.lua")
if SERVER then
    for _, f in ipairs({ "sv_adaptation.lua", "sv_securite.lua", "sv_coma.lua", "sv_argent.lua", "sv_ambulances.lua" }) do include(base .. f) end
else
    include(base .. "cl_secours.lua")
end

