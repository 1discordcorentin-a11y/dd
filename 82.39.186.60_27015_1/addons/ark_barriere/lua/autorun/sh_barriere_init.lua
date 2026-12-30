-- oink.industries
-- lua source: addons/ark_barriere/lua/autorun/sh_barriere_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Chargeur manifeste ark_barriere — pas de file.Find, ordre explicite.
-- Alerte de barriere de village : quand un joueur d'un village ENNEMI entre dans la
-- zone d'un village dont l'alerte est armee, les membres jonin+ de ce village
-- recoivent une notification a l'ecran. Le nom de l'intrus n'est jamais divulgue.
--
-- Zones      : ARK_COORDS.BarrierZones (ark_core/sh_ark_coordinates.lua)
-- Commande   : sam « barriere » / « barriere_statut » (lua/sam/modules)
-- Etat arme  : persiste dans data/ark_barriere_alertes.json

local function includeShared(path)
    if SERVER then AddCSLuaFile(path) end
    include(path)
end

local function includeServer(path)
    if SERVER then include(path) end
end

-- Le fichier partage est aussi envoye au client : le menu SAM y lit la liste des
-- villages qui ont une barriere pour remplir son dropdown.
includeShared("ark_barriere/sh_barriere_config.lua")
includeServer("ark_barriere/sv_barriere_logs.lua")
includeServer("ark_barriere/sv_barriere.lua")
includeServer("ark_barriere/sv_barriere_office.lua")

if SERVER then
    print("[BARRIERE] Systeme d'alerte de barriere charge.")
end

