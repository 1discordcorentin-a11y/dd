-- oink.industries
-- lua source: addons/aradio/lua/weapons/aradio/shared.lua
SWEP.PrintName = "Radio"
SWEP.Author = "Akulla"
SWEP.Category = "ARadio"
SWEP.SlotPos = 1
SWEP.Spawnable = true

SWEP.ViewModel = Model( "models/sterling/akulla_c_walkietalkie.mdl" ) -- just change the model 
SWEP.WorldModel = ( "models/sterling/akulla_w_walkietalkie.mdl" )
SWEP.ViewModelFOV = 85
SWEP.UseHands = true

SWEP.HoldType = "pistol"

SWEP.Primary.Ammo = "none"
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )
    return true
end

function SWEP:SecondaryAttack()
	self.Weapon:SendWeaponAnim( ACT_VM_HAULBACK )
end

