-- oink.industries
-- lua source: addons/lp_dealer/lua/autorun/lp_dealer_init.lua
--[[-------------------------------------------------------------------------
    lp_dealer : refonte du métier Dealer — Liberty Paris
    0.1.0 (21/12/2026) : ÉTAPE 1 — table de conditionnement. Le dealer pose un colis sur sa table et fait chaque
    pochon à la main : préparer le produit, le peser, l'ensacher, le sceller. Modèles : pack « Liberty Paris - Dealer ».
    À venir : commande par téléphone + colis cachés en ville, puis vente des pochons au four (lp_illegal).
    Dépendances : lp_core (journal), lp_inventaire (objets). Chargé avant eux (ordre alphabétique) : rien n'est lu
    dans leurs tables au chargement ; les objets sont déclarés après le démarrage.
---------------------------------------------------------------------------]]
LPDealer = LPDealer or {}
LPDealer.Version = "0.3.0"   -- 21/12 : 0.3.0 table de conditionnement au F4 du Dealer ; 0.2.1 (vidéo de 18 h 13) le brut diminue à chaque coup, pain à la bonne taille, tas et pelle rapprochés, sachet plus transparent, personnage et arme hors de l'image ; 0.2.0 vrai produit en vrac (tas, dose, fragments), sachet vide translucide, pelle doseuse, ensachage animé, zip, personnage masqué ; 0.1.2 scène enfin dessinée (test du ciel faux sur cette carte), caméra rapprochée ; 0.1.1 : objets de la table invisibles (opacité du rendu) et erreur de la lame corrigés

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_dealer/sh_config.lua")
    AddCSLuaFile("lp_dealer/sh_dealer.lua")
    AddCSLuaFile("lp_dealer/cl_anim.lua")
    AddCSLuaFile("lp_dealer/cl_atelier.lua")
end
include("lp_dealer/sh_config.lua")
include("lp_dealer/sh_dealer.lua")
if SERVER then
    include("lp_dealer/sv_dealer.lua")
else
    include("lp_dealer/cl_anim.lua")
    include("lp_dealer/cl_atelier.lua")
end

