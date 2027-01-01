-- oink.industries
-- lua source: addons/lp_illegal/lua/autorun/lp_illegal_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : activités illégales (v1.4.0)
    Pont entre nos métiers et les addons illégaux, SANS modifier leurs fichiers.
    - Zero's Methlab 2 (zmlab2, addon payant, 1.4.0) : métier Chimiste, fournée ≈ 10 min, 3 variétés dont 1 VIP,
      vente au PNJ 50 % chimiste / 100 % dealer, témoin, réglages Config.Meth.
    - Zero's GrowOP 2 (zgo2, addon payant) : « parcours simplifié » (cycle ≈ 8 min, boutique réduite,
      un seul arrosage, PNJ toutes les 2 min), vente PNJ 50 % producteur / 100 % dealer, avantages VIP,
      variété VIP, guide en jeu, journal des ventes. Réglages : lp_illegal/sh_config.lua.
    Dépend de lp_core (journal), lp_hud (guide), lp_personnages (statut VIP).
    - 1.6.0 : DEAL DE RUE (sh_deal, sv_deal, cl_deal, lp_deal_client, lp_deal_fournisseur, lp_deal_telephone) : le Dealer
      vend au détail à des clients PNJ (≈ 130 %), le PNJ fixe devient grossiste (50 %). Voir conception_deal_rue.md.
    Métiers : TEAM_PRODUCTEUR / TEAM_CHIMISTE / TEAM_DEALER (darkrp_customthings/jobs.lua).
    Ordre : sh_config → sh_zgo2 → (serveur) sv_zgo2, sv_zmlab2 → sh_zmlab2 · (client) cl_guide
---------------------------------------------------------------------------]]
LPIllegal = LPIllegal or {}
LPIllegal.Version = "1.12.1"   -- 28/12 : 1.12.1 fouille de police : pochons et colis réels du sac, plus d'ancien stock en grammes ni de bocaux sans sac à dos ; 21/12 : 1.12.0 guide du dealer réécrit, le dealer ne revend plus aux PNJ grossistes ; 1.11.1 erreur de couleur du repère du fournisseur corrigée ; 1.11.0 le téléphone localise le fournisseur (repère à l'écran) ; 1.10.0 échange retravaillé : vrai pochon Meshy dans la main (corrigé), objets qui passent de main en main, caméra, sons ; 1.9.3 four ouvert dès 2 policiers en ville (3 avant) ; 1.9.2 ancien stock en grammes et « Conditionner » retirés (stock restant racheté) ; 1.9.1 le fournisseur PNJ vend les colis à conditionner (4 produits) ; 1.9.0 le four vend les pochons faits à la main (lp_dealer), vrai modèle du pochon dans la main ; 1.8.0 : vol de marchandise (meth, weed) revendue à un receleur PNJ (Config.Vol, lp_receleur_poser)

local d = "lp_illegal/"
AddCSLuaFile(d .. "sh_config.lua")
AddCSLuaFile(d .. "sh_zgo2.lua")
AddCSLuaFile(d .. "sh_zmlab2.lua")
AddCSLuaFile(d .. "cl_guide.lua")
AddCSLuaFile(d .. "sh_deal.lua")
AddCSLuaFile(d .. "cl_deal.lua")
AddCSLuaFile(d .. "cl_deal_objets.lua")
include(d .. "sh_config.lua")
include(d .. "sh_zgo2.lua")
include(d .. "sh_deal.lua")            -- 1.6.0 : deal de rue (partagé)
if SERVER then
    include(d .. "sv_zgo2.lua")
    include(d .. "sv_zmlab2.lua")      -- avant sh_zmlab2 : LPIllegal.InstallerMethServeur doit exister
    include(d .. "sv_deal.lua")        -- 1.6.0 : deal de rue (après sv_zgo2 : LPIllegal.Signaler)
    include(d .. "sv_vol.lua")         -- 1.8.0 : vol de marchandise et receleur
end
include(d .. "sh_zmlab2.lua")
if CLIENT then
    include(d .. "cl_guide.lua")
    include(d .. "cl_deal.lua")
    include(d .. "cl_deal_objets.lua")   -- 1.7.2 : sachet et billets construits par le script
end

