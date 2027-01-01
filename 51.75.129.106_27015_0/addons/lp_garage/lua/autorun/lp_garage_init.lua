-- oink.industries
-- lua source: addons/lp_garage/lua/autorun/lp_garage_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_garage (véhicules des joueurs) — lots 1 et 3 : propriété, concessions, garage personnel,
    clés (outil « Clés » DarkRP étendu aux véhicules Glide, doubles) et coffre (inventaire maison)

    Concession unique « Liberty Motors » (PNJ, classée Voitures / Deux-roues / Utilitaires, prix croissants) → achat (liquide ou banque), teinte →
    garage personnel par personnage (sortir, ranger, revendre 50 %), 1 véhicule sorti à la fois,
    véhicule détruit = retour au garage sans frais, rangement automatique (abandon 20 min,
    déconnexion, changement de personnage). Voir README.md et conception_vehicules.md.
    Garages de service (lot 2) : police (spécialités CMP / BAC) et RAID, gratuits, 1 véhicule par agent.
    Lot 4 : kit anti-crevaison (arme lp_kit_crevaison) ; la herse est dans lp_police.

    Dépendances : DarkRP, Glide, lp_core (base, journal), lp_personnages (véhicules par personnage),
    lp_hud (interface), lp_glide (véhicules lp_gl_civil_*).
    Facultatives : lp_economie (paiement par la banque), lp_moderation (logs « achat »).
    Coffre : lp_inventaire (obligatoire pour le coffre), lp_police (fouille des véhicules verrouillés).
    Ordre de chargement : « lp_garage » passe AVANT « lp_hud » : l'interface est chargée au hook Initialize.
---------------------------------------------------------------------------]]
LPGarage = LPGarage or {}
LPGarage.Version = "1.11.7"   -- 30/12 : 1.11.7 garage personnel : 8 emplacements pour les VIP et VIP+ (6 pour tous) ; 1.11.6 un véhicule personnel rangé accidenté ressort dans le même état (sv_etat.lua) ; 29/12 : 1.11.5 garage de la police : véhicules et rubrique CRS retirés (spécialité supprimée, lp_police 1.22.0) ; 26/12 : 1.11.4 garage de la caserne : BEA Scania P360 (addon bspp_bea) ; 25/12 : 1.11.3 concession : BMW M2 Coupé (42 000 €, lp_glide v215) ; 24/12 : 1.11.2 concession : Dodge Challenger SRT8 392 (55 000 €) ; 21/12 : 1.11.1 garage du dépannage : Renault D14 et Master (addon feu_vert) ; 1.11.0 : garage de service : couleur au choix pour les véhicules de la BAC (nuancier sous l'aperçu, « teintes » dans la config) ; 1.10.8, 17/12 : hook LPGarage_OuvrirCoffre (fouille du go-fast par la police au coffre) ; 1.10.7, 17/12 : coffre des véhicules : aperçu 3D des objets (lp_inventaire ≥ 1.9.0) ; 1.10.6, 17/12 : Renault Trafic (ex-« Maintien de l'ordre ») ouvert à tous les agents ; 1.10.5, 16/12 : Renault Trafic CRS et Trafic Maintien de l'ordre (CRS), Clio IV banalisée (BAC) ; 1.10.4 (16/12) : Touran Préfecture réservé aux officiers PN (rubrique « Officiers »), véhicules BAC ouverts à la PJ ; 1.10.3, 09/12 : R derrière le véhicule : raison affichée si l'objet visé est refusé ; 1.10.2, 09/12 : R derrière le véhicule en tenant / visant un objet → rangé directement dans le coffre ; diagnostic lp_garage_coffre_diag ; 1.10.1 (08/12) : coffre fermé à tous quand le véhicule est verrouillé ; 1.10.0 : objets posés au sol rangés directement dans le coffre (imprimantes, sacs de butin) ; 1.9.14 : armes TFA des coffres de véhicule converties en FA:S

local base = "lp_garage/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_garage.lua")
AddCSLuaFile(base .. "cl_ui.lua")
AddCSLuaFile(base .. "cl_apercu.lua")
AddCSLuaFile(base .. "cl_palette.lua")
AddCSLuaFile(base .. "cl_concession.lua")
AddCSLuaFile(base .. "cl_garage.lua")
AddCSLuaFile(base .. "cl_vehicule.lua")
AddCSLuaFile(base .. "cl_service.lua")

include(base .. "sh_config.lua")
include(base .. "sh_garage.lua")

if SERVER then
    if not LPCore or not LPCore.DB then
        ErrorNoHalt("[lp_garage] lp_core est introuvable : le garage est désactivé.\n")
        return
    end
    include(base .. "sv_base.lua")
    include(base .. "sv_points.lua")
    include(base .. "sv_garage.lua")
    include(base .. "sv_concession.lua")
    include(base .. "sv_service.lua")
    include(base .. "sv_cles.lua")
    include(base .. "sv_coffre.lua")
    include(base .. "sv_etat.lua")
else
    hook.Add("Initialize", "LPGarage.Interface", function()
        include(base .. "cl_ui.lua")
        include(base .. "cl_apercu.lua")
        include(base .. "cl_palette.lua")
        include(base .. "cl_concession.lua")
        include(base .. "cl_garage.lua")
        include(base .. "cl_vehicule.lua")
        include(base .. "cl_service.lua")
    end)
end

