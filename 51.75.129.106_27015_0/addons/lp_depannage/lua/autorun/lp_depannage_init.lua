-- oink.industries
-- lua source: addons/lp_depannage/lua/autorun/lp_depannage_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_depannage — métier de dépanneur / garagiste (lot 1, 23/10/2026)
    Lot 1 : caisse à outils (diagnostic, réparation sur place avec pièces détachées, pneus), factures client.
    Appels : appli Urgences du téléphone, service « Dépannage · 16 » (lp_telephone 1.5.0).
    Véhicule de service : dépanneuse (lp_garage 1.5.0, garage de service « depannage » ; lp_glide v168).
    Lot 2 (1.1.0) : atelier — ponts élévateurs (lp_depannage_poser pont), réparation à 100 %.
    Lot 3 (1.2.0) : plateau + treuil de la dépanneuse (caisse à outils, touche R).
    Lot 4 (1.3.0) : fourrière (police : touche G sur le véhicule ; zone posée par le staff ; frais au garage, prime).
    1.4.0 (05/11) : garagiste PNJ (lp_depannage_poser garagiste), seulement quand aucun dépanneur n'est en ville.
    2.0.0 (09/12) : refonte, lot 1 — plateau BASCULANT animé (recul + bascule), treuil avec câble et crochet, montée
          réaliste sur la rampe, sangles ; réglage en jeu lp_depannage_bascule / lp_depannage_bascule_test.

    Dépendances : DarkRP, Glide, lp_core ; lp_hud (interface) ; facultatives : lp_economie 2.1.0 (banque),
    lp_carburant (carburant au diagnostic), lp_hud / lp_reconnaissance (noms).
    Chargement : si lp_core n'est pas encore chargé (ordre des addons), la partie serveur attend Initialize.
---------------------------------------------------------------------------]]
LPDep = LPDep or {}
LPDep.Version = "2.0.1"   -- 19/12 : fourrière retirée pour la police (Config.Fourriere.Police = false) ; 2.0.0

local base = "lp_depannage/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_depannage.lua")
AddCSLuaFile(base .. "sh_fourriere.lua")
AddCSLuaFile(base .. "sh_plateau.lua")
AddCSLuaFile(base .. "cl_factures.lua")
AddCSLuaFile(base .. "cl_plateau.lua")
AddCSLuaFile(base .. "cl_garagiste.lua")
include(base .. "sh_config.lua")
include(base .. "sh_depannage.lua")
include(base .. "sh_fourriere.lua")
include(base .. "sh_plateau.lua")

-- pièces détachées : type de munition (avant le chargement des armes, des deux côtés)
game.AddAmmoType({ name = LPDep.Config.Pieces.Munition, dmgtype = DMG_GENERIC, maxcarry = LPDep.Config.Pieces.Max })
if CLIENT then language.Add(LPDep.Config.Pieces.Munition .. "_ammo", LPDep.Config.Pieces.Nom) end

if SERVER then
    local function chargerServeur()
        if LPDep.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_depannage] lp_core est introuvable : le dépannage est désactivé.\n")
            return
        end
        LPDep.ServeurCharge = true
        include(base .. "sv_reparation.lua")
        include(base .. "sv_factures.lua")
        include(base .. "sv_atelier.lua")
        include(base .. "sv_plateau.lua")
        include(base .. "sv_diag.lua")
        include(base .. "sv_fourriere.lua")
        include(base .. "sv_garagiste.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPDep.Serveur", function() chargerServeur() end) end
else
    include(base .. "cl_factures.lua")
    include(base .. "cl_plateau.lua")
    include(base .. "cl_garagiste.lua")
end

