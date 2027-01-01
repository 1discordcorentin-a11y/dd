-- oink.industries
-- lua source: addons/lp_gofast/lua/autorun/lp_gofast_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_gofast (go-fast, activité illégale en équipe)

    v3 (23/10) : le Contact (PNJ caché, qui change de cachette) → mise → une palette de 6 BLOCS au point de récupération →
    l'équipe les charge un par un (E sur la palette, E sur la voiture) dans UN véhicule → départ → il faut garder le
    véhicule 8 min en mouvement (immobile 30 s ou véhicule perdu = raté) → gain proportionnel aux blocs, partagé.
    Police : appel anonyme, traceur (position floue toutes les 30 s), caméras, repérage avec suivi, saisies.
    Voir README.md et la doc du projet (conception_gofast.md).

    Dépendances : DarkRP, Glide, lp_core (base, journal), lp_hud (interface).
    Facultatives (mais prévues) : lp_telephone ≥ 1.4.4 (SMS du Contact, appel anonyme),
    lp_police ≥ 1.7.4 (agents, carte Situation), lp_moderation (logs), lp_reddition.
    Ordre de chargement : « lp_gofast » passe AVANT « lp_hud » (ordre alphabétique des fichiers autorun) :
    l'interface (client) est donc chargée au hook Initialize, quand tous les addons sont là.
---------------------------------------------------------------------------]]
LPGoFast = LPGoFast or {}
LPGoFast.Version = "3.1.0"   -- 17/12 : chrono 5 min, livraison à un acheteur (blocs sortis du coffre et remis), fouille police avec la drogue visible

local base = "lp_gofast/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_gofast.lua")
AddCSLuaFile(base .. "cl_contrat.lua")
AddCSLuaFile(base .. "cl_hud.lua")
AddCSLuaFile(base .. "cl_fouille.lua")

include(base .. "sh_config.lua")
include(base .. "sh_gofast.lua")

if SERVER then
    if not LPCore or not LPCore.DB then
        ErrorNoHalt("[lp_gofast] lp_core est introuvable : le go-fast est désactivé.\n")
        return
    end
    include(base .. "sv_points.lua")
    include(base .. "sv_contrat.lua")
    include(base .. "sv_cargaison.lua")
    include(base .. "sv_police.lua")
else
    hook.Add("Initialize", "LPGoFast.Interface", function()
        include(base .. "cl_contrat.lua")
        include(base .. "cl_hud.lua")
        include(base .. "cl_fouille.lua")
    end)
end

