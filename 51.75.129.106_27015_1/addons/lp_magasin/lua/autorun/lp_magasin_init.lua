-- oink.industries
-- lua source: addons/lp_magasin/lua/autorun/lp_magasin_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_magasin — vendeur général (supérette) et braquage (28/10/2026)
    Remplace l'addon « NPC Store/Rob System » (GModStore) : son code n'est PAS utilisé (failles relevées à l'analyse :
    achat sans contrôle de distance, braquage déclenchable à distance, argent créé à chaque braquage, alerte globale).
    Seul le modèle du sac d'argent peut venir de son contenu Workshop (915891086, à vérifier) ; sinon modèle de secours.

    Boutique : PNJ posés par le staff (lp_magasin_poser [nom]), E → fenêtre ; paiement liquide ou carte (lp_economie).
    Braquage : métier Citoyen / Citoyen VIP, arme à feu en main (règle de lp_reddition), 2ᵉ appui sur E pour confirmer ;
    butin = caisse du magasin (fond qui se reconstitue + part des ventes), sac d'argent au comptoir ; appel 17 (lp_telephone).

    Dépendances : DarkRP, lp_core, lp_hud ; facultatives : lp_economie (carte), lp_police (policiers en service),
    lp_telephone (appel 17), lp_reddition (arme en main), lp_moderation (logs argent).
---------------------------------------------------------------------------]]
LPMagasin = LPMagasin or {}
LPMagasin.Version = "1.0.9"   -- 28/12 : mortier d'artifice 1 500 € (800 avant) et un achat toutes les 5 min par joueur (champ « delai » du catalogue)

local base = "lp_magasin/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_magasin.lua")
AddCSLuaFile(base .. "cl_boutique.lua")
AddCSLuaFile(base .. "cl_braquage.lua")
include(base .. "sh_config.lua")
include(base .. "sh_magasin.lua")

if SERVER then
    local function chargerServeur()
        if LPMagasin.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_magasin] lp_core est introuvable : les magasins sont désactivés.\n")
            return
        end
        LPMagasin.ServeurCharge = true
        include(base .. "sv_magasin.lua")
        include(base .. "sv_braquage.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPMagasin.Serveur", function() chargerServeur() end) end
else
    include(base .. "cl_boutique.lua")
    include(base .. "cl_braquage.lua")
end

