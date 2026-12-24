-- oink.industries
-- lua source: addons/ld_site_ai/lua/weapons/weapon_ld_scp079.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_ld_site_ai"
SWEP.PrintName = "SCP-079 · Relais"
SWEP.Category = "LockDown"
SWEP.Spawnable = false
SWEP.LDSCPWeapon = true

-- Le relais est un pouvoir du métier, sans butin de carte d'accès.
function SWEP:ShouldDropOnDie()
    return false
end

-- Retire un relais abandonné (aucun retour).
function SWEP:OnDrop()
    if SERVER then self:Remove() end
end

