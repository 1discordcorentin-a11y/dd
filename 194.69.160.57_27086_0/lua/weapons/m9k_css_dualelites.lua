-- oink.industries
-- lua source: lua/weapons/m9k_css_dualelites.lua
-- Variables that are used on both client and server
SWEP.Gun = "m9k_css_dualelites" -- must be the name of your swep but NO CAPITALS!

SWEP.Category               = "CS:S Weapons"
SWEP.Author                 = ""
SWEP.Contact                = ""
SWEP.Purpose                = ""
SWEP.Instructions           = ""
SWEP.MuzzleAttachment       = "1" -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment   = "2" -- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName              = "Dual Elites" -- Weapon name (Shown on HUD)
SWEP.Slot                   = 1 -- Slot in the weapon selection menu
SWEP.SlotPos                = 38 -- Position in the slot
SWEP.DrawAmmo               = true -- Should draw the default HL2 ammo counter
SWEP.DrawCrosshair          = true -- set false if you want no crosshair
SWEP.Weight                 = 30 -- rank relative to other weapons. bigger is better
SWEP.AutoSwitchTo           = true -- Auto switch to if we pick it up
SWEP.AutoSwitchFrom         = true -- Auto switch from if you pick up a better weapon
SWEP.HoldType               = "duel" -- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV           = 70
SWEP.ViewModelFlip          = false
SWEP.ViewModel              = "models/weapons/2_pist_elite.mdl" -- Weapon view model
SWEP.WorldModel             = "models/weapons/w_pist_elite.mdl" -- Weapon world model
SWEP.Base                   = "bobs_gun_base"
SWEP.Spawnable              = true
SWEP.AdminSpawnable         = true
SWEP.FiresUnderwater        = false

SWEP.Primary.Sound          = "Weapon_ELITE.1" -- Script that calls the primary fire sound
SWEP.Primary.RPM            = 400 -- This is in Rounds Per Minute
SWEP.Primary.ClipSize       = 30 -- Size of a clip
SWEP.Primary.DefaultClip    = 60 -- Bullets you start with
SWEP.Primary.KickUp         = .3 -- Maximum up recoil (rise)
SWEP.Primary.KickDown       = .3 -- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal = .3 -- Maximum up recoil (stock)
SWEP.Primary.Automatic      = false -- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo           = "pistol" -- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal piercing shotgun pellets

SWEP.Secondary.IronFOV      = 0 -- How much you 'zoom' in. Less is more!

SWEP.data                   = {} --The starting firemode
SWEP.data.ironsights        = 1

SWEP.Primary.NumShots       = 1 -- How many bullets to shoot per trigger pull
SWEP.Primary.Damage         = 17 -- Base damage per bullet
SWEP.Primary.SpreadHip         = .025 -- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.SpreadIronSights   = .025 -- Ironsight accuracy, should be the same for shotguns

SWEP.NextShoot	= "right"

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(0, 0, 0)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(0, 0, 2.131)
SWEP.RunSightsAng = Vector(-13.771, 0, 0)

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()

	if not self:CanPrimaryAttack() then return end
	if not owner:KeyDown(IN_SPEED) and not owner:KeyDown(IN_RELOAD) then

		self:SendWeaponAnim(ACT_VM_IDLE)

		self:ShootBulletInformation()
		self:TakePrimaryAmmo(1)
		self:EmitSound(self.Primary.Sound)
		
		vm = owner:GetViewModel()
		vm:SetSequence(vm:LookupSequence("shoot_left1"))
		vm:SetPlaybackRate(1.15)

		local fx = EffectData()
		fx:SetEntity(self)
		fx:SetOrigin(owner:M9K_GetShootPos())
		fx:SetNormal(owner:GetAimVector())
		fx:SetAttachment(self.MuzzleAttachment)
		
		owner:SetAnimation(PLAYER_ATTACK1)
		owner:MuzzleFlash()
		
		self:SetNextPrimaryFire(CurTime() + 1 / (self.Primary.RPM / 60))
		self:CheckWeaponsAndAmmo()
		self.RicochetCoin = (math.random(1, 4))
	end
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()

	if not self:CanPrimaryAttack() then return end
	if not owner:KeyDown(IN_SPEED) and not owner:KeyDown(IN_RELOAD) then

		self:SendWeaponAnim(ACT_VM_IDLE)

		self:ShootBulletInformation()
		self:TakePrimaryAmmo(1)
		self:EmitSound(self.Primary.Sound)

		vm = owner:GetViewModel()
		self:SetPlaybackRate(2)
		vm:SetSequence(vm:LookupSequence("shoot_right1"))
		vm:SetPlaybackRate(1.15)

		local fx = EffectData()
		fx:SetEntity(self)
		fx:SetOrigin(owner:M9K_GetShootPos())
		fx:SetNormal(owner:GetAimVector())
		fx:SetAttachment(self.MuzzleAttachment)

		owner:SetAnimation(PLAYER_ATTACK1)
		owner:MuzzleFlash()
		self:SetNextPrimaryFire(CurTime() + 1 / (self.Primary.RPM / 60))
		self:CheckWeaponsAndAmmo()
		self.RicochetCoin = (math.random(1, 4))
	end
end

function SWEP:IronSight()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if self.ResetSights and CurTime() >= self.ResetSights then
		self.ResetSights = nil
		self:SendWeaponAnim(ACT_VM_IDLE)
	end

	local pressingE = owner:KeyDown(IN_USE)
	local pressingM2 = owner:KeyDown(IN_ATTACK2)

	-- Set run effect
	if owner:KeyPressed(IN_SPEED) and not self:GetReloading() then
		if self:GetNextPrimaryFire() <= (CurTime() + self.IronSightTime) then
			self:SetNextPrimaryFire(CurTime() + self.IronSightTime)
		end
		self.IronSightsPos = self.RunSightsPos
		self.IronSightsAng = self.RunSightsAng
		self:SetIronsights(true)
		owner:SetFOV(0, self.IronSightTime)
		self.DrawCrosshair = false
	end

	-- Unset run effect
	if owner:KeyReleased(IN_SPEED) then
		self:SetIronsights(false)
		owner:SetFOV(0, self.IronSightTime)
		self.DrawCrosshair = self.OrigCrossHair
	end

	if pressingM2 and not pressingE and not owner:KeyDown(IN_SPEED) then
		self.SwayScale = 0.05
		self.BobScale  = 0.05
	else
		self.SwayScale = 1.0
		self.BobScale  = 1.0
	end

	if (not CLIENT) or (not IsFirstTimePredicted()) then return end
	self.bIron = self:GetIronsightsActive()
	self.fIronTime = self:GetIronsightsTime()
	self.CurrentTime = CurTime()
	self.CurrentSysTime = SysTime()
end
