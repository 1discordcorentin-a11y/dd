-- oink.industries
-- lua source: addons/lp_boucliers/lua/autorun/lp_boucliers_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_boucliers (apparence et réglages des boucliers)

    Complète l'addon payant « Ballistic Shields » (D3G) sans modifier ses fichiers :
      - bouclier anti-émeute transparent (CRS) : bande « POLICE » + logo CRS ;
      - boucliers balistique et déployable (RAID) : noirs, sans inscription ;
      - interface de l'addon en français, noms des armes en français ;
      - coup de bouclier anti-émeute à 10 ; balles arrêtées par les boucliers blindés (sv_boucliers.lua).
    Qui reçoit quel bouclier : dotation de lp_police (Config.Dotation).
    Contenu : materials/lp_boucliers/crs_bande.vmt/.vtf (pack Workshop « Liberty Paris - Boucliers »).
---------------------------------------------------------------------------]]
LPBoucliers = LPBoucliers or {}
LPBoucliers.Version = "1.1.1"   -- 30/12 : 1.1.1 le hook InitPostEntity ne renvoie plus de valeur (il coupait le démarrage des autres addons)

AddCSLuaFile("lp_boucliers/sh_config.lua")
AddCSLuaFile("lp_boucliers/sh_boucliers.lua")
AddCSLuaFile("lp_boucliers/cl_boucliers.lua")
include("lp_boucliers/sh_config.lua")
include("lp_boucliers/sh_boucliers.lua")
if SERVER then include("lp_boucliers/sv_boucliers.lua") end
if CLIENT then include("lp_boucliers/cl_boucliers.lua") end

