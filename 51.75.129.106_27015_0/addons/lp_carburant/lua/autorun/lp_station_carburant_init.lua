-- oink.industries
-- lua source: addons/lp_carburant/lua/autorun/lp_station_carburant_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_carburant (essence, gazole, stations-service) — 23/10/2026

    - Chaque véhicule Glide (voiture, moto) a un carburant (sans plomb 95 ou gazole), un réservoir et une autonomie
      (minutes de conduite pour un plein), réglés par catégorie et par modèle (sh_config.lua).
    - Il consomme quand son moteur tourne (plus en roulant vite) ; à sec, le moteur s'arrête et ne redémarre plus.
    - Pompes posées par le staff (sans plomb 95 / gazole, modèles maison du pack lp_carburant_contenu) :
      E sur la pompe → le pistolet en main (tuyau jusqu'à la pompe) ; viser le véhicule, maintenir clic gauche → plein
      (moteur coupé, bon carburant) ; l'écran de la pompe affiche montant, litres, prix au litre ;
      E sur la pompe → raccrocher → paiement automatique (banque, puis liquide). Véhicules de service : gratuit.
    - Niveau des véhicules personnels (lp_garage) gardé en base.

    Dépendances : Glide, lp_core (base, journal), lp_hud (interface). Facultatives : lp_garage (catégories,
    véhicules personnels et de service), lp_economie (paiement par la banque), lp_police (agents).
    Ordre de chargement : les fichiers autorun de tous les addons sont lus par ordre ALPHABÉTIQUE. Ce fichier s'appelle
    « lp_station_carburant_init.lua » pour passer APRÈS « lp_core_init.lua » (1.0.0 : « lp_carburant_init.lua » passait
    avant lp_core → addon désactivé, commandes inconnues). L'interface client est chargée au hook Initialize.
---------------------------------------------------------------------------]]
LPCarburant = LPCarburant or {}
LPCarburant.Version = "1.3.5"

local base = "lp_carburant/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_carburant.lua")
AddCSLuaFile(base .. "cl_carburant.lua")

include(base .. "sh_config.lua")
include(base .. "sh_carburant.lua")

if SERVER then
    -- 1.1.1 : si lp_core n'est pas encore chargé (ordre des addons), on attend Initialize au lieu de tout désactiver.
    local function chargerServeur()
        if LPCarburant.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_carburant] lp_core est introuvable : le carburant est désactivé.\n")
            return
        end
        LPCarburant.ServeurCharge = true
        include(base .. "sv_niveau.lua")
        include(base .. "sv_pompes.lua")
        include(base .. "sv_prix.lua")
        include(base .. "sv_plein.lua")
        include(base .. "sv_jerrican.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPCarburant.Serveur", function() chargerServeur() end) end
else
    hook.Add("Initialize", "LPCarburant.Interface", function() include(base .. "cl_carburant.lua") end)
end

