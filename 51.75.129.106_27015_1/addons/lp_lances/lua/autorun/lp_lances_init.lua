-- oink.industries
-- lua source: addons/lp_lances/lua/autorun/lp_lances_init.lua
--[[---------------------------------------------------------------------------
    Liberty Paris — lp_lances 1.2.0

    Branche le matériel de l'addon « bspp_lance » (lances, pompe, bornes, extincteurs : écrit par le dev)
    sur les engins de la caserne de lp_glide.

    bspp_lance n'est PAS modifié. Il lit une table de points d'accroche par modèle de véhicule
    (BsppLance.PointsParDefaut, voir bspp_lance/sh_camions.lua) : on y ajoute nos modèles, rien d'autre.
    Les réglages faits en jeu avec son outil « Lances incendie BSPP » priment toujours sur les nôtres.

    1.1.0 (01/01) : tableau et raccords replacés sur le FPTL, le FA et le CCF, à plat sur les surfaces des
    modèles (positions relevées sur les modèles 3D). Commande lp_lances_defaut.

    1.2.0 (01/01) : lances, tuyaux, pompe, bornes et extincteurs réservés aux métiers de pompier, personne d'autre
    (lp_lances/sh_acces.lua) : ni les superadmins dans un autre métier, ni l'extincteur posé que tout joueur pouvait
    ramasser. Toujours sans toucher aux fichiers de bspp_lance.
-----------------------------------------------------------------------------]]
LPLances = LPLances or {}
LPLances.Version = "1.2.0"

if SERVER then
    AddCSLuaFile("lp_lances/sh_acces.lua")
    AddCSLuaFile("lp_lances/sh_engins.lua")
end
include("lp_lances/sh_acces.lua")
include("lp_lances/sh_engins.lua")

