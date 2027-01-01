-- oink.industries
-- lua source: addons/lp_armes/lua/weapons/lp_fas_m1911_metier.lua
--[[-------------------------------------------------------------------------
    lp_armes 1.1.0 : M1911 (métier)
    Arme de service (métier) : même arme que fas2_m1911 (FA:S 2.0), mais classe distincte pour qu'elle reste une arme de
    service (donnée par le métier / la dotation, retirée au changement de métier). Remplace l'ancien Beretta M9 du métier (TFA).
    Dégâts : lp_armes/sh_config.lua ; munitions, accessoires retirés : lp_armes/sh_fas.lua.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.Base           = "fas2_m1911"
SWEP.PrintName      = "M1911 (métier)"
SWEP.Category       = "Liberty Paris - Armes de service"
SWEP.Spawnable      = false
SWEP.AdminSpawnable = true

