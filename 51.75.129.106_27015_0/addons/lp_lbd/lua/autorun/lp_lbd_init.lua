-- oink.industries
-- lua source: addons/lp_lbd/lua/autorun/lp_lbd_init.lua
--[[-------------------------------------------------------------------------
    lp_lbd : lanceur de balles de défense (LBD 40) de la police — Liberty Paris
    Arme de service prise à l'armurerie du commissariat (lp_police 1.21.0). Un coup, balle de 40 mm à trajectoire
    courbe, non létale : dégâts légers + cible ralentie et sonnée quelques secondes.
    Modèle : models/lp_lbd/lbd40.mdl (pack Workshop « Liberty Paris - LBD »).
---------------------------------------------------------------------------]]
LPLBD = LPLBD or {}
LPLBD.Version = "1.1.5"   -- 21/12/2026 : 1.1.5 dégâts encore baissés (3 au corps ; objets 2) ; 1.1.4 dégâts fortement baissés (5 au corps au lieu de 15, tête ×1,4, bout portant ×1,6 ; objets 3 au lieu de 8) ; 1.1.3 commande lp_lbd_mains (mesure des mains, aucun changement de comportement) ; 1.1.2 arme avancée et descendue dans la main en 3e personne (1re personne validée en jeu) ; 1.1.1 canon redressé (quart de tour), 3e personne alignée sur le regard ; 1.1.0 : modèle à la bonne taille (23 u) avec viseur holographique, tenue en main refaite (1re et 3e personne), vraie visée ; 1.0.0 : première version

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_lbd/sh_config.lua")
    AddCSLuaFile("lp_lbd/sh_lbd.lua")
    AddCSLuaFile("lp_lbd/cl_lbd.lua")
    AddCSLuaFile("lp_lbd/cl_reglage.lua")
end
include("lp_lbd/sh_config.lua")
include("lp_lbd/sh_lbd.lua")
if SERVER then
    include("lp_lbd/sv_lbd.lua")
else
    include("lp_lbd/cl_lbd.lua")
    include("lp_lbd/cl_reglage.lua")
end

