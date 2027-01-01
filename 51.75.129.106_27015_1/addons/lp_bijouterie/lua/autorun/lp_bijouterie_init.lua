-- oink.industries
-- lua source: addons/lp_bijouterie/lua/autorun/lp_bijouterie_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_bijouterie — adaptation de « Advanced Jewelry Robbery » + « Advanced Robbery » (GModStore, NON modifiés)
    (28/10/2026)
    - braqueurs : métiers Citoyen et Citoyen VIP ; police = agents en service (lp_police) ; 2 policiers minimum ;
    - butin revalorisé (sac plein ≈ 8 000 à 10 000 €), noms français, alarme → appel 17 (lp_telephone) ;
    - receleur : contact « Receleur de bijoux » présent dans tous les téléphones (lp_telephone 1.6.0) ; l'appeler avec le sac
      fait venir le PNJ de l'addon et envoie sa position par SMS ; le téléphone de l'addon ne sert plus ;
    - sécurité : messages réseau de l'addon remplacés (identité du joueur fournie par le client, ramassage et vente sans
      contrôle de distance, vrai receleur non vérifié, données non bornées) ; récompense de la police corrigée ;
    - mort avec le sac : le sac tombe au sol avec son contenu (avant : bijoux gardés « en mémoire » et récupérés au sac suivant).
    Dépendances : DarkRP, les deux addons (+ Workshop 1621662468), lp_police ; facultatives : lp_telephone 1.6.0, lp_core, lp_hud.
---------------------------------------------------------------------------]]
LPBij = LPBij or {}
LPBij.Version = "1.0.10"  -- 30/12 : erreur de l'outil de placement advrobbery (liste d'aperçus absente) évitée ; 1.0.9 : marteau de bijouterie sans tir

local base = "lp_bijouterie/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_bijouterie.lua")
AddCSLuaFile(base .. "cl_bijouterie.lua")
include(base .. "sh_config.lua")
include(base .. "sh_bijouterie.lua")
if SERVER then include(base .. "sv_bijouterie.lua") include(base .. "sv_vider.lua") else include(base .. "cl_bijouterie.lua") end

