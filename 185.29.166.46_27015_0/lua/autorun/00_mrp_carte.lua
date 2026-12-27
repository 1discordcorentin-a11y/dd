-- oink.industries
-- lua source: lua/autorun/00_mrp_carte.lua
-- Nom commun des versions de la carte Highland.
-- rp_highland_marnalrp, rp_highland_marnalrp_v2, _v3... partagent les mêmes réglages enregistrés
-- (FOB, zones, PNJ, garages, concessionnaires, portes...). Toute autre carte garde son vrai nom.
-- Chargé avant les addons et le gamemode : le nom de ce fichier doit rester en tête de lua/autorun.
-- Pour ouvrir un fichier de la carte ou afficher son nom, utiliser game.GetMap(), pas MapKey.
if SERVER then AddCSLuaFile() end

ParadoxMRP = ParadoxMRP or {}

local BASE = "rp_highland_marnalrp"

function ParadoxMRP.MapKey(name)
    name = name or game.GetMap()

    if string.match(string.lower(name), "^" .. BASE .. "_v%d+$") then return BASE end

    return name
end

-- Page Workshop de chaque version, par vrai nom de carte. Une ligne à ajouter par nouvelle version.
ParadoxMRP.MapWorkshop = {
    rp_highland_marnalrp = "3854071372",
    rp_highland_marnalrp_v2 = "3861758718",
    rp_highland_marnalrp_v3 = "3862200818",
    rp_highland_marnalrp_v4 = "3863611655",
}

