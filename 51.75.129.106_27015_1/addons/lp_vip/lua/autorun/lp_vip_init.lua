-- oink.industries
-- lua source: addons/lp_vip/lua/autorun/lp_vip_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_vip — boutique VIP / VIP+ (Prometheus et Tebex)
    - 1.2.3 : prise en charge des packs DEV 18 et 19 et des packs 10 et 13
    - livraison automatique des abonnements Tebex (commandes lp_boutique_achat / _renouveler / _fin, console seulement) ;
    - annonce en jeu (nom RP) + remerciement de l'acheteur + message Discord (webhook « boutique » de lp_moderation) ;
    - 1.1.0 : packs d'argent en jeu (lp_boutique_argent, table lp_boutique_credits) ;
    - !boutique ouvre la boutique (lp_hud Config.F4.BoutiqueURL).
    Dépendances : lp_core, lp_personnages (table lp_vip, LPPerso.DefinirVIP) ; facultatives : lp_hud, lp_moderation.
    Plugin Tebex Garry's Mod (addons/tebexgmod) : exécute les commandes des paquets.
---------------------------------------------------------------------------]]
LPBoutique = LPBoutique or {}
-- dossier « lp_vip » : chargé après lp_core et lp_personnages (ordre alphabétique des fichiers autorun)
LPBoutique.Version = "1.2.3"

local base = "lp_vip/"
if SERVER then
    AddCSLuaFile(base .. "sh_config.lua")
    AddCSLuaFile(base .. "cl_boutique.lua")
end
include(base .. "sh_config.lua")
if SERVER then
    if not LPCore or not LPCore.DB then
        ErrorNoHalt("[lp_vip] lp_core est introuvable : les achats ne seront pas livrés.\n")
        return
    end
    include(base .. "sv_boutique.lua")
    include(base .. "sv_prometheus.lua")
    include(base .. "sv_argent.lua")
else
    include(base .. "cl_boutique.lua")
end

