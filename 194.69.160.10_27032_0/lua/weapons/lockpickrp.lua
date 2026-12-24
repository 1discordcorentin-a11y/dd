-- oink.industries
-- lua source: lua/weapons/lockpickrp.lua
SWEP.Base = "weapon_base"

SWEP.PrintName = "Lockpick"
SWEP.Author = "Klekisk"
SWEP.Instructions = "DarkRP swep"
SWEP.Spawnable = true

SWEP.Primary.Automatic = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Automatic = false
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"

SWEP.ViewModel			= "models/LockpickRP.mdl"
SWEP.WorldModel = Model( "models/w_lockpickRP.mdl" )
SWEP.UseHands			= true

//local locpick = Sound( "sounds/name.wav" )

function SWEP:Deploy()
	self:SetHoldType( "normal" )
    self:SendWeaponAnim(ACT_VM_DEPLOY)
    return true
end

function SWEP:PrimaryAttack()
    if not IsValid(self.Owner) then return end

    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
//    self:EmitSound( ScanSound )

    self:SetNextPrimaryFire(CurTime() + 1)
end

function SWEP:SecondaryAttack()

	    if not IsValid(self.Owner) then return end
//
//   self:SendWeaponAnim(ACT_VM_HOLSTER)
//
//    self:SetNextPrimaryFire(CurTime() + 1)
end

