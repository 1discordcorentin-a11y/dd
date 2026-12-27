-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/rust_throwable_melee_base/shared.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

SWEP.Base = "tfa_melee_base"




SWEP.SoundMats = {
	[MAT_DEFAULT]		= Sound("darky_rust.bone-knife-strike"),
	[MAT_WOOD]			= Sound("darky_rust.hammer_impact_wood"),
	[MAT_ALIENFLESH]	= Sound("darky_rust.bone-knife-strike-soft"),
	[MAT_BLOODYFLESH]	= Sound("darky_rust.bone-knife-strike-soft"),
	[MAT_FLESH]			= Sound("darky_rust.bone-knife-strike-soft"),
}

DEFINE_BASECLASS(SWEP.Base)

SWEP.SecondaryAttack = function(self) end
SWEP.AltAttack = false

function SWEP:SmackEffect(trace, dmg)
	local self2 = GetTable(self)
	if self2.GetStat(self, "SwingHitAnimation") then
		self2.PlaySwing(self, self2.GetStat(self, "SwingHitAnimation"))
	end

	local atk = dmg:GetAttacker()
	local hitent = trace.Entity

	self2.EmitSoundNet(self, self2.SoundMats[trace.MatType] or self2.SoundMats[MAT_DEFAULT])

	return BaseClass.SmackEffect(self, trace, dmg)
end



SWEP.Primary.Projectile = "rust_throwable"


SWEP.SelectiveFire = false

SWEP.Primary.ClipSize = -1 
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Ammo = "none"
SWEP.Primary.AmmoConsumption = 1

SWEP.Secondary.ClipSize = 1
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.AmmoConsumption = 1
SWEP.Secondary.Automatic = true
SWEP.Secondary.IronFOV = 70
SWEP.IronViewModelFOV = 70
SWEP.DisableChambering = true

SWEP.IronSightsPos = Vector(0, 0, 0) -- Change this, using SWEP Creation Kit preferably
SWEP.IronSightsAng = Vector(0, 0, 0) -- Change this, using SWEP Creation Kit preferably



SWEP.data = {}
SWEP.data.ironsights = 0

SWEP.Primary.MaxCombo = -1
SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation

SWEP.ThrowGesture = ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE
SWEP.DMGMultiplier = 1
SWEP.ProjectileMass = 1
SWEP.ProjectileGravityMultiplier = 0.75

DEFINE_BASECLASS(SWEP.Base)

local PullIdleSnd = "darky_rust.compound-bow-held-stress-loop"

function SWEP:Initialize()
	hook.Add("KeyRelease", self, self.ReleaseHook)
	BaseClass.Initialize(self)
end

function SWEP:PlaySwing(...) -- slowdown
	local owner = self.Owner

	if not owner.RustSlowDown2 and not owner.RustSlowDown then
		owner.RustSlowDown2 = true
		owner.RustWalkSpeed = owner:GetWalkSpeed()
		owner.RustRunSpeed = owner:GetRunSpeed()
		owner:SetWalkSpeed(owner.RustWalkSpeed*0.5)
		owner:SetRunSpeed(owner.RustWalkSpeed*0.5)
	end
	
	timer.Simple(0.7, function()
		if IsValid(owner) and owner.RustSlowDown2 then
			owner:SetWalkSpeed(owner.RustWalkSpeed)
			owner:SetRunSpeed(owner.RustRunSpeed)
			owner.RustSlowDown2 = nil
		end
	end)


	BaseClass.PlaySwing(self, ...)
end


function SWEP:SetupDataTables(...)
	BaseClass.SetupDataTables(self, ...)

	local self2 = GetTable(self)
	self2.NetworkVarTFA(self, "Bool", "Pull")
	self2.NetworkVarTFA(self, "Float", "PullTime")
end


function SWEP.ReleaseHook(ent, ply, key)
	if not ent:IsValid() then return end
	
	if ent:GetOwner() == ply and key == IN_ATTACK2 then
		ent:ResetPull()
		ent.Keydown = false
	end	
end

function SWEP:ResetPull()
	if not IsFirstTimePredicted() then return end
	
	local self2 = GetTable(self)
	self2.PullStarted = false
	if PullIdleSnd then ENTITY.StopSound(self, PullIdleSnd) end

	if self2.GetPull(self) then
		self2.SetPull(self, false)
		self2.SendViewModelSeq(self, self2.IronAnimation["out"].value)
		WEAPON.SetHoldType(self, self2.HoldType)
		
		WEAPON.SetNextPrimaryFire(self, CurTime() + 0.5)
	end

	self2.SetIronSightsRaw(self, false)
	self2.SetLastIronSightsPressed(self, CurTime())
end

function SWEP:Think()
	local self2 = GetTable(self)
	if not self2.Keydown and self2.GetPull(self) or self2.GetSprintProgress(self) > 0.1 then
		self2.ResetPull(self)
	end
	
	BaseClass.Think(self)
end

function SWEP:PrimaryAttack()
	local self2 = GetTable(self)
	if self2.GetPull(self) then
		self2.Throw(self)
		WEAPON.SetNextPrimaryFire(self, CurTime() + self2.IronAnimation["shoot"].delay_after_shoot)
	else
		if not self2.Keydown then
			BaseClass.PrimaryAttack(self)

			if self.Owner:IsPlayer() then
				self.Owner:DoAnimationEvent(self2.ThrowGesture)
			end
		end
	end
end


function SWEP:SecondaryAttack()
	local self2 = GetTable(self)
	self2.Keydown = true
	local owner = self.Owner
	local CT = CurTime()
	if not TFA.Enum.ReadyStatus[self2.GetStatus(self)] then return end
	if WEAPON.GetNextPrimaryFire(self) > CT then return end
	if self2.GetSprintProgress(self) > 0.1 then return end
	if self2.Primary.Ammo != "none" and not (owner:GetAmmoCount(self2.Primary.Ammo) + WEAPON.Clip1(self) > 0) then return end
	if self2.GetPull(self) then return end

	self2.PullStarted = true 
	self2.SetIronSightsRaw(self, true)
	self2.SetLastIronSightsPressed(self, CT)

	WEAPON.SetHoldType(self, self2.IronSightHoldTypeOverride)
	self2.SendViewModelSeq(self, self2.IronAnimation["in"].value, nil, nil, -CT)

	timer.Simple(self2.IronAnimation["in"].delay_to_shoot, function()
		if not self:IsValid() then return end
		if not self.PullStarted then return end

		CT = CurTime()

		if self.IronAnimation["reset"] then
			self:SendViewModelSeq(self.IronAnimation["reset"].value, nil, nil, -CT)
			
			timer.Simple(self.IronAnimation["in"].idle_in, function()
				if not self:IsValid() then return end
				if not self.PullStarted then return end
				self:EmitSound(PullIdleSnd)
			end)
		end

		self:SetPullTime(CT)
		self:SetPull(true)

		if self:Clip1() == 0 then
			owner:RemoveAmmo(1, self.Primary.Ammo)
			self:SetClip1(1)
		end
	end)

	WEAPON.SetNextPrimaryFire(self, CurTime() + self2.IronAnimation["in"].delay_to_shoot+0.2)
end


function SWEP:Throw() 
	if not IsFirstTimePredicted() then return end
	local self2 = GetTable(self)
	self2.SendViewModelSeq(self, self2.IronAnimation["shoot"].value, nil, nil, -CurTime())
	self2.SetPull(self, false)
	self2.PullStarted = false

	if PullIdleSnd then ENTITY.StopSound(self, PullIdleSnd) end

	self2.SetStatus(self, TFA.Enum.STATUS_SHOOTING)
	self2.SetStatusEnd(self, CurTime() + self2.IronAnimation["shoot"].delay_to_shoot)
	if self2.Primary.Sound then ENTITY.EmitSound(self, self2.Primary.Sound) end

	if self.Owner:IsPlayer() then
		self.Owner:DoAnimationEvent(self2.ThrowGesture)
	end

	if SERVER then
		timer.Simple(self2.IronAnimation["shoot"].delay_to_shoot, function()
			if not self:IsValid() then return end
			

			local ent = ents.Create(self:GetStat("Primary.Projectile"))
			local ang = self:GetOwner():EyeAngles()

			ang:RotateAroundAxis(ang:Right(), math.Rand(0, 0.5) - 0.25)
			ang:RotateAroundAxis(ang:Up(), math.Rand(0, 0.5) - 0.25)

			local dir = ang:Forward()

			if ent:IsValid() then
				ent:SetPos(self:GetOwner():GetShootPos())
				ent:SetAngles(self:GetOwner():EyeAngles()+Angle(self:GetStat("Primary.ProjectileStartAng"),0,0))
				ent:SetModel(self:GetStat("Primary.ProjectileModel"))
				ent:SetPhysicsAttacker(self:GetOwner())
				ent:SetOwner(self:GetOwner())
				ent.damage = self:GetStat("Primary.Damage")*self.DMGMultiplier
				ent.spinny = self:GetStat("Primary.ProjectileSpin")
				ent.StickType = self:GetStat("Primary.ProjectileStickType")
				ent.ProjMass = self.ProjectileMass
				ent.GravityMultiplier = self.ProjectileGravityMultiplier
				ent:Spawn()


				local phys = ent:GetPhysicsObject()
				local vel = self:GetStat("Primary.ProjectileVelocity")*self.DMGMultiplier

				if IsValid(phys) then
					phys:SetVelocity(dir * vel)
				end
				
				self:GetOwner():SetAnimation(PLAYER_ATTACK1)
				ent:SetLocalAngularVelocity(Angle(100,200,50))
				self:TakePrimaryAmmo(1)

				if self.Primary.Ammo == "none" then
					self:GetOwner():StripWeapon(self:GetClass())
					ent:SetNW2String("ClassName", self:GetClass())
				else
					ent:SetNW2String("ClassName", self:GetPrimaryAmmoType())
					if self.Primary.Ammo == "XBowBolt" and self.Attachments[1].sel == 1 then
						ParticleEffectAttach("rust_fire", PATTACH_POINT_FOLLOW, ent, 1)
					end
				end
				if vel >= 2000 then
					ent.trail = util.SpriteTrail(ent, 0, Color(255, 255, 255), false, 12, 0, 0.15, 1/12 * 0.5, "trails/laser")
				else
					self:EmitSound("darky_rust.throw-item-small")
				end
			end
		end)
	end
end

function SWEP:ToggleInspect()
	if not self.Keydown then
		BaseClass.ToggleInspect(self)
	end
end

function SWEP:ProcessHoldType(...)
	if not self.Keydown then
		return BaseClass.ProcessHoldType(self, ...)
	end
end


