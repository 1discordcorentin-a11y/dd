-- oink.industries
-- lua source: addons/lp_armes/lua/weapons/lp_fas_rem870_police.lua
--[[-------------------------------------------------------------------------
    lp_armes 1.1.0 : Remington 870 (service)
    Arme de service (police) : même arme que fas2_rem870 (FA:S 2.0), mais classe distincte pour qu'elle reste une arme de
    service (donnée par le métier / la dotation, retirée au changement de métier). Remplace l'ancien M590A1 de la police (TFA).
    Dégâts : lp_armes/sh_config.lua ; munitions, accessoires retirés : lp_armes/sh_fas.lua.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.Base           = "fas2_rem870"
SWEP.PrintName      = "Remington 870 (service)"
SWEP.Category       = "Liberty Paris - Armes de service"
SWEP.Spawnable      = false
SWEP.AdminSpawnable = true

