-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_fishingrod/shared.lua
SWEP.PrintName = "Canne à pêche"
SWEP.Author = "Atsuko_o"
SWEP.Instructions = "Clique gauche pour pêcher"
SWEP.Category = "Aeris - Fishing"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.UseHands = false
SWEP.ViewModel = "models/aeris/props/canne_a_peche/canne_a_peche.mdl"
SWEP.WorldModel = "models/aeris/props/canne_a_peche/canne_a_peche.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.HoldType = "melee2"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    return true
end
