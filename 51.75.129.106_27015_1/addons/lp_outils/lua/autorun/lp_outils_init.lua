-- oink.industries
-- lua source: addons/lp_outils/lua/autorun/lp_outils_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_outils (taser et mégaphone de la police et du RAID)

    - lp_taser : 1 cartouche (munition « lp_taser_cartouche »), portée ≈ 7 m, la cible tombe au sol
      6 s (état « tasé » de lp_reddition) et peut être menottée ; clic droit : arc d'avertissement.
    - lp_megaphone : tenu en main, la voix porte 3 fois plus loin ; clic gauche : sirène.
    Distribution : dotation lp_police (Config.Dotation). Modèles et sons : pack « Liberty Paris - Outils police ».
    Outil superadmin : lp_outils_reglage (position du modèle en main, vue et monde).
---------------------------------------------------------------------------]]
LPOutils = LPOutils or {}
LPOutils.Version = "1.1.1"

game.AddAmmoType({ name = "lp_taser_cartouche", dmgtype = DMG_SHOCK, tracer = TRACER_NONE, maxcarry = 12 })
if CLIENT then language.Add("lp_taser_cartouche_ammo", "Cartouches de taser") end

AddCSLuaFile("lp_outils/sh_config.lua")
AddCSLuaFile("lp_outils/sh_outils.lua")
AddCSLuaFile("lp_outils/cl_outils.lua")
include("lp_outils/sh_config.lua")
include("lp_outils/sh_outils.lua")
if SERVER then
    include("lp_outils/sv_outils.lua")
else
    include("lp_outils/cl_outils.lua")
end

