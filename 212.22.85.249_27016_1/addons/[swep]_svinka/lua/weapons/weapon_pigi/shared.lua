-- oink.industries
-- lua source: addons/[swep]_svinka/lua/weapons/weapon_pigi/shared.lua
AddCSLuaFile()

SWEP.PrintName          = "Pig"

SWEP.DrawCrosshair          = false

SWEP.Author             = "Don Juan"
SWEP.Contact            = ""
SWEP.Purpose            = ""
SWEP.Instructions       = ""
SWEP.Category			= "Other"
 
SWEP.Slot				= 1
SWEP.SlotPos				= 0

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.ViewModel = Model("models/Weapons/w_pigi.mdl")
SWEP.UseHands = true
SWEP.WorldModel = Model("models/Weapons/v_pigi.mdl")
SWEP.SetHoldType = pistol

SWEP.Primary.Clipsize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Clipsize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType( "pistol" )
	util.PrecacheSound("pigi/pig2.wav")
end

function SWEP:Think()
end

function SWEP:Reload()
	self.Owner:EmitSound("pigi/pig2.wav")
end

function SWEP:Deploy()
end

function SWEP:PrimaryAttack()
	self.Owner:EmitSound("pigi/pig1.wav")
end

function SWEP:SecondaryAttack()
	self.Owner:EmitSound("pigi/pig2.wav")
end


