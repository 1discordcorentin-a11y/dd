-- oink.industries
-- lua source: addons/lbdh_chien_police/lua/autorun/lbdh_chien_police.lua
--[[----------------------------------------------------------------------------
    Chien de police militaire (07/11)

    Deux jobs VIP (Premium) : « Sentry Dog » du 2nd Military Police Platoon
    et « Diensthund » de la Feldgendarmerie-Kompanie 17, un par camp.
    RP passif : pas d'arme, aucun dégât infligé, ni véhicule, ni achat, ni
    capture de point ; il peut mourir comme un joueur (pas de mise à terre).

    Modèle : berger allemand (CoD WW2, Workshop 1460857913), recompilé avec
    ses propres séquences (Desktop\Claude code\chien-police) :
    models/lbdh/chien/berger_allemand.mdl, livré par le pack de contenu.
------------------------------------------------------------------------------]]

LBDH_Chien = LBDH_Chien or {}

local DOSSIER = "lbdh_chien/"

if SERVER then
    AddCSLuaFile(DOSSIER .. "sh_chien.lua")
    AddCSLuaFile(DOSSIER .. "cl_chien.lua")
end

include(DOSSIER .. "sh_chien.lua")

if SERVER then
    include(DOSSIER .. "sv_chien.lua")
else
    include(DOSSIER .. "cl_chien.lua")
end

