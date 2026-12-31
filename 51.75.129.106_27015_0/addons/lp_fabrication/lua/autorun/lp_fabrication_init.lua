-- oink.industries
-- lua source: addons/lp_fabrication/lua/autorun/lp_fabrication_init.lua
--[[-------------------------------------------------------------------------
    lp_fabrication : fabrication d'armes à l'établi, avec les matériaux de la mine et du bûcheron.
    Dépendances facultatives (lues à Initialize, jamais au chargement) :
      - ch_mining (Mining, Crap-Head)            : minerais
      - realistic-woodcutter (Kobralost)          : planches
      - lp_core, lp_personnages, lp_inventaire    : base de données, personnages, numéros de série, coffres
    Les deux addons tiers ne sont PAS modifiés : tout passe par leurs fonctions publiques et leurs réglages.
---------------------------------------------------------------------------]]
LPFab = LPFab or {}
LPFab.Version = "0.1.21"  -- 30/12/2026 : 0.1.21 minerais rachetés 4 fois moins cher par le PNJ (pierre 5, fer 7, rare 25 ; mineur au maximum ≈ 15 000 €/h au lieu de 50 000 à 70 000) ; 29/12/2026 : 0.1.20 ménage du bûcheron allégé (il gelait le serveur 30 à 125 ms à chaque apparition, départ et changement de métier) ; 0.1.19 armes 5 fois plus chères en minerais et en planches (AK-47 ≈ 30 min pour un mineur au maximum), établi agrandi, compte des armes fabriquées par joueur ; 28/12/2026 : 0.1.18 marteau-piqueur retiré du serveur ; 0.1.17 le marteau-piqueur refroidit aussi quand il est rangé ; 26/12/2026 : 0.1.16 mine moins longue (coups plus rapides et plus souvent réussis, marteau-piqueur 1,8 s), commande lp_fabrication_rendement (débit réel des mineurs) ; 25/12 : 0.1.15 prix des plans d'armes validés (15 000 à 250 000 €) ; 24/12 : 0.1.14 plans d'armes à acheter avant de fabriquer (sv_plans.lua) ; compétences, bonus et marteau-piqueur de la mine bornés ; 0.1.13 prix de rachat × 3 environ (pierre 20, fer 28, rare 100, planche 50, bûche fendue 35) ; 0.1.12 bois : planche 17 €, bûche fendue 12 € ; 0.1.11 prix de rachat relevés (minerais, planches, bûches fendues) et bornés autour de la base ; 0.1.10 bois reposé au sol : propriétaire rendu (vente au PNJ), PNJ du bois en français ; 0.1.9 bois posé au clic : plus de dégâts aux joueurs, dépôt devant l'obstacle ; 0.1.8 modèle 3D de l'établi compilé (pack lp_fabrication_contenu), arme et planches placées selon ce modèle ; 0.1.7 boutons « Donner », « Vendre », « Tout vendre » du menu de la mine ; 0.1.6 pioche, hache, bûches et planches nommées en français ; 0.1.5 descriptions des compétences de Mining en français ; 0.1.4 seuls les minerais utiles sont affichés (écran, inventaire et tableau de bord de la mine), prix à 2 décimales ; 0.1.3 démarrage de Mining et du bûcheron rattrapé (InitPostEntity bloqué), métier « Mineur », affichages de Mining déplacés ; 0.1.2 erreur du hook client du bûcheron contournée, coûts lisibles dans la fenêtre ; 0.1.1 établi à 2 000 € ; 0.1.0 première version (établi, recettes, liaison mine / bois), NON testée en jeu

local base = "lp_fabrication/"
local partage = { "sh_config.lua", "sh_fabrication.lua", "sh_recolte.lua" }
local serveur = { "sv_plans.lua", "sv_etabli.lua", "sv_recolte.lua", "sv_bois.lua" }
local client  = { "cl_etabli.lua", "cl_recolte.lua" }

if SERVER then
    for _, f in ipairs(partage) do AddCSLuaFile(base .. f) end
    for _, f in ipairs(client) do AddCSLuaFile(base .. f) end
    for _, f in ipairs(partage) do include(base .. f) end
    for _, f in ipairs(serveur) do include(base .. f) end
else
    for _, f in ipairs(partage) do include(base .. f) end
    for _, f in ipairs(client) do include(base .. f) end
end

