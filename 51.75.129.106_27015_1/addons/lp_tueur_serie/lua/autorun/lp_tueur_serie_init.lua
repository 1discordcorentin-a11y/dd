-- oink.industries
-- lua source: addons/lp_tueur_serie/lua/autorun/lp_tueur_serie_init.lua
-- lp_tueur_serie : adaptation de l'addon payant « dex » (DSK, Dex: Serial Killer's Addon) au serveur Liberty Paris.
-- Cet addon ne contient AUCUN fichier de « dex » et n'en modifie aucun : il règle sa configuration et encadre ses
-- fonctions une fois chargées. Sans « dex » installé, il ne fait rien (un message dans la console).
-- SERVEUR + CLIENT.

LPSerie = LPSerie or {}
LPSerie.Version = "1.0.0"

if SERVER then
    AddCSLuaFile("lp_tueur_serie/sh_config.lua")
    AddCSLuaFile("lp_tueur_serie/sh_adaptation.lua")
end

include("lp_tueur_serie/sh_config.lua")
include("lp_tueur_serie/sh_adaptation.lua")

if SERVER then
    include("lp_tueur_serie/sv_garde.lua")
end

