-- oink.industries
-- lua source: addons/lp_imprimantes/lua/autorun/lp_imprimantes_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_imprimantes — adaptation de « Elegant Printers » (GModStore, NON modifié) (28/10/2026)
    - 3 imprimantes au F4 (catégorie « Imprimantes ») : Imprimante (Citoyen), Imprimante VIP (VIP), Imprimante VIP+ (VIP+),
      réservées aux métiers Citoyen et Citoyen VIP ; argent liquide à des montants recalés sur l'économie (provisoires) ;
    - limites : 1 par joueur, 30 sur le serveur ; retirées si le propriétaire quitte ces métiers ;
    - performances : calcul serveur 1×/s (au lieu de chaque tick), écran dessiné seulement de près, sans les écrans
      de rendu de l'addon (créés à chaque imprimante et jamais libérés) ni l'étiquette au vrai nom du propriétaire ;
    - français ; police : action G « Saisir l'imprimante » ; témoin (appel 17) de temps en temps ; une imprimante qui
      explose peut mettre le feu (lp_incendies).
    Dépendances : DarkRP, Elegant Printers (+ Workshop 1472719548) ; facultatives : lp_core (journal), lp_hud (actions G,
    styles), lp_police, lp_telephone, lp_incendies, lp_personnages 5.2.3 (niveau VIP « LP_VIP_Niveau »).
---------------------------------------------------------------------------]]
LPImp = LPImp or {}
LPImp.Version = "1.2.2"   -- 21/12 : minuterie en pause au coffre d'un véhicule (plus de remise à zéro ni d'impression / encre à la sortie) ; 1.2.1, 10/12 : plus d'appel 17 « Imprimante » sur la tablette police ; 1.2.0, 20/11 : tous les métiers sauf la police ; 18/11 (1.1.0) : 950 / 1 200 / 1 500 € par 5 min, cartouche = 10 impressions, VIP refroidies, témoin 15 %

local base = "lp_imprimantes/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_imprimantes.lua")
AddCSLuaFile(base .. "cl_imprimantes.lua")
include(base .. "sh_config.lua")
include(base .. "sh_imprimantes.lua")
if SERVER then include(base .. "sv_imprimantes.lua") else include(base .. "cl_imprimantes.lua") end

