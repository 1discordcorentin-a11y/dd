-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_bow_base.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

if SERVER then
	AddCSLuaFile()
end

SWEP.IsBow = true

DEFINE_BASECLASS("tfa_gun_base")
--primary stats
SWEP.Primary.Spread = 0.001
SWEP.Primary.SpreadShake = 0.05 --when shaking
SWEP.Primary.Velocity = 64 --velocity in m/s
SWEP.Primary.Damage_Charge = {0.2, 1} --velocity/damage multiplier between min and max charge
SWEP.Primary.Shake = true --enable shaking
--options
SWEP.Secondary.Cancel = true --enable cancelling
--bow base shit
SWEP.ChargeRate = 30 / 75 --1 is fully charged
SWEP.ChargeThreshold = 0.75 --minimum charge percent to fire
SWEP.ShakeTime = 5 --minimum time to start shaking
SWEP.Secondary.IronSightsEnabled = false
--tfa ballistics integration
SWEP.UseBallistics = true
SWEP.BulletModel = "models/weapons/w_tfa_arrow.mdl"
SWEP.BulletTracer = ""

--animation
SWEP.BowAnimations = {
	["shake"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "tiredloop",
		["enabled"] = true --Manually force a sequence to be enabled
	},
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "fire_1",
		["enabled"] = true --Manually force a sequence to be enabled
	},
	["cancel"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "cancelarrow",
		["enabled"] = true --Manually force a sequence to be enabled
	},
	["draw"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "drawarrow",
		["enabled"] = true --Manually force a sequence to be enabled
	}
}

--["idle_charged"] = {["type"] = TFA.Enum.ANIMATION_SEQ, ["value"] = "idle_charged", ["enabled"] = true }
function SWEP:SetupDataTables(...)
	BaseClass.SetupDataTables(self, ...)

	local self2 = GetTable(self)
	self2.NetworkVarTFA(self, "Bool", "Shaking")
	self2.NetworkVarTFA(self, "Float", "Charge")
	self2.NetworkVarTFA(self, "Float", "ShakingSpreadIncrement")
end

function SWEP:GetChargeTime()
	local self2 = GetTable(self)
	return self2.GetCharge(self) / self2.ChargeRate
end

function SWEP:ShouldShake()
	local self2 = GetTable(self)
	return self2.GetChargeTime(self) >= self2.ShakeTime
end

function SWEP:Deploy(...)
	local self2 = GetTable(self)
	self2.SetCharge(self, 0)
	self2.SetShaking(self, false)
	self2.SetShakingSpreadIncrement(self, 0)

	return BaseClass.Deploy(self, ...)
end

function SWEP:Charge(t)
	local self2 = GetTable(self)
	self2.SetCharge(self, self2.GetCharge(self) + self2.ChargeRate * t)
end

local sp = game.SinglePlayer()

function SWEP:Think2(...)
	local ft = FrameTime()

	local self2 = GetTable(self)
	if self2.GetStatus(self) == TFA.Enum.STATUS_BOW_CANCEL and self2.GetStatusEnd(self) > CurTime() then
		self2.SetCharge(self, 0)
		self2.SetShaking(self, false)
	end

	if TFA.Enum.ReadyStatus[self2.GetStatus(self)] and self2.CanPrimaryAttack(self) then
		if ENTITY.GetOwner(self):KeyDown(IN_ATTACK2) and self2.GetCharge(self) > self2.ChargeThreshold then
			self2.PlayAnimation(self, self2.BowAnimations.cancel)
			self2.ScheduleStatus(self, TFA.Enum.STATUS_BOW_CANCEL, self2.GetActivityLength(self))
		elseif ENTITY.GetOwner(self):KeyDown(IN_ATTACK) then
			if self2.GetCharge(self) <= 0 then
				self2.PlayAnimation(self, self2.BowAnimations.draw)
				self2.SetCharge(self, 0.01)
				self2.SetShaking(self, false)
			end

			self2.Charge(self, ft)

			if self2.ShouldShake(self) and not self2.GetShaking(self) then
				self2.SetShaking(self, true)
				self2.PlayAnimation(self, self2.BowAnimations.shake)
			end
		else
			local c = self2.GetCharge(self)

			if c > self2.ChargeThreshold then
				self2.Shoot(self)
			elseif c > 0 then
				self2.Charge(self, ft)
			end
		end
	elseif self2.GetCharge(self) > 0 then
		if TFA.Enum.ReadyStatus[self2.GetStatus(self)] then
			if self2.GetCharge(self) > self2.ChargeThreshold then
				self2.PlayAnimation(self, self2.BowAnimations.cancel)
				self2.ScheduleStatus(self, TFA.Enum.STATUS_BOW_CANCEL, self2.GetActivityLength(self))
			else
				self2.Idle_ModeOld = self2.Idle_Mode
				self2.ClearStatCache(self, "Idle_Mode")
				self2.Idle_Mode = TFA.Enum.IDLE_BOTH
				self2.ChooseIdleAnim(self)
				self2.Idle_Mode = self2.Idle_ModeOld
			end
		end

		self2.SetCharge(self, 0)
		self2.SetShaking(self, false)
	end

	BaseClass.Think2(self, ...)
end

function SWEP:CalculateRatios()
	BaseClass.CalculateRatios(self)

	local self2 = GetTable(self)
	local targ = self2.GetShaking(self) and 1 or 0
	local prog = self2.GetShakingSpreadIncrement(self)
	self2.SetShakingSpreadIncrement(self, math.Approach(prog, targ, (targ - prog) * FrameTime() * 5))
end

function SWEP:GetBaseSpread()
	local self2 = GetTable(self)
	return Lerp(self2.GetShakingSpreadIncrement(self), BaseClass.GetBaseSpread(self), self2.GetStatL(self, "Primary.SpreadShake"))
end

function SWEP:Shoot()
	local self2 = GetTable(self)
	self2.PrePrimaryAttack(self)

	if hook.Run("TFA_PrimaryAttack", self) then return end

	if self2.GetStatL(self, "Primary.Sound") and IsFirstTimePredicted()  and not ( sp and CLIENT ) then
		if self2.GetStatL(self, "Primary.SilencedSound") and self2.GetSilenced(self) then
			ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.SilencedSound")   )
		else
			ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound"))
		end
	end
	self2.TakePrimaryAmmo(self, self2.GetStatL(self, "Primary.AmmoConsumption"))
	self2.PlayAnimation(self, self2.BowAnimations.shoot)
	self2.ShootBulletInformation(self)
	self2.SetCharge(self, 0)
	self2.SetShaking(self, false)
	self2.ScheduleStatus(self, TFA.Enum.STATUS_BOW_SHOOT, 0.1)

	self2.PostPrimaryAttack(self)
	hook.Run("TFA_PostPrimaryAttack", self)
end

function SWEP:ChooseIdleAnim(...)
	local self2 = GetTable(self)
	if self2.GetShaking(self) then
		return self2.PlayAnimation(self, self2.BowAnimations.shake)
	elseif self2.GetCharge(self) > 0 and self2.BowAnimations["idle_charged"] then
		return self2.PlayAnimation(self, self2.BowAnimations.idle_charged)
	end

	return BaseClass.ChooseIdleAnim(self, ...)
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

SWEP.MainBullet = {}
SWEP.MainBullet.Spread = Vector()
local ballistics_distcv = GetConVar("sv_tfa_ballistics_mindist")

local function BallisticFirebullet(ply, bul, ovr)
	local wep = ply:GetActiveWeapon()

	if TFA.Ballistics and TFA.Ballistics:ShouldUse(wep) then
		if ballistics_distcv:GetInt() == -1 or ply:GetEyeTrace().HitPos:Distance(ply:GetShootPos()) > (ballistics_distcv:GetFloat() * TFA.Ballistics.UnitScale) then
			bul.SmokeParticle = bul.SmokeParticle or wep.BulletTracer or wep.TracerBallistic or wep.BallisticTracer or wep.BallisticsTracer

			if ovr then
				TFA.Ballistics:FireBullets(wep, bul, angle_zero, true)
			else
				TFA.Ballistics:FireBullets(wep, bul)
			end
		else
			ply:FireBullets(bul)
		end
	else
		ply:FireBullets(bul)
	end
end

--[[
Function Name:  ShootBulletInformation
Syntax: self:ShootBulletInformation().
Returns:   Nothing.
Notes:  Used to generate a self.MainBullet table which is then sent to self:ShootBullet, and also to call shooteffects.
Purpose:  Bullet
]]
--
local cv_dmg_mult = GetConVar("sv_tfa_damage_multiplier")
local cv_dmg_mult_min = GetConVar("sv_tfa_damage_mult_min")
local cv_dmg_mult_max = GetConVar("sv_tfa_damage_mult_max")
local dmg, con, rec

function SWEP:ShootBulletInformation()
	local self2 = GetTable(self)
	self2.UpdateConDamage(self)
	self2.lastbul = nil
	self2.lastbulnoric = false
	self2.ConDamageMultiplier = cv_dmg_mult:GetFloat()
	if not IsFirstTimePredicted() then return end
	con, rec = self2.CalculateConeRecoil(self)
	local tmpranddamage = math.Rand(cv_dmg_mult_min:GetFloat(), cv_dmg_mult_max:GetFloat())
	local basedamage = self2.ConDamageMultiplier * self2.GetStatL(self, "Primary.Damage")
	dmg = basedamage * tmpranddamage
	local ns = self2.GetStatL(self, "Primary.NumShots")
	local clip = (self2.GetStatL(self, "Primary.ClipSize") == -1) and self2.Ammo1(self) or WEAPON.Clip1(self)
	ns = math.Round(ns, math.min(clip / self2.GetStatL(self, "Primary.NumShots"), 1))
	self2.ShootBullet(self, dmg, rec, ns, con)
end

--[[
Function Name:  ShootBullet
Syntax: self:ShootBullet(damage, recoil, number of bullets, spray cone, disable ricochet, override the generated self.MainBullet table with this value if you send it).
Returns:   Nothing.
Notes:  Used to shoot a self.MainBullet.
Purpose:  Bullet
]]
--
local cv_forcemult = GetConVar("sv_tfa_force_multiplier")

local AttachArrowModel = function(a, b, c, wep)
	c:SetDamageType(bit.bor(DMG_NEVERGIB, DMG_CLUB))
	if CLIENT then return end
	if not IsValid(wep) then return end

	if b.HitWorld and not (IsValid(b.Entity) and not b.Entity:IsWorld()) then
		local arrowstuck = ents.Create("tfbow_arrow_stuck")
		arrowstuck:SetModel(wep:GetStatL("BulletModel"))
		arrowstuck.gun = wep:GetClass()
		arrowstuck:SetPos(b.HitPos)
		arrowstuck:SetAngles(b.Normal:Angle())
		arrowstuck:Spawn()
	else
		local arrowstuck = ents.Create("tfbow_arrow_stuck_clientside")
		arrowstuck:SetModel(wep:GetStatL("BulletModel"))
		arrowstuck:SetModel(wep:GetStatL("BulletModel"))
		arrowstuck.gun = wep:GetClass()
		arrowstuck:SetPos(b.HitPos)
		arrowstuck:SetAngles(b.Normal:Angle())
		arrowstuck.targent = b.Entity
		arrowstuck.targphysbone = b.PhysicsBone or -1
		arrowstuck.targbone = b.HitBoxBone
		arrowstuck:Spawn()
	end
end

function SWEP:AutoDetectForce()
	local self2 = GetTable(self)
	if self2.GetStatRawL(self, "Primary.Force") == -1 or not self2.GetStatRawL(self, "Primary.Force") then
		self2.SetStatRawL(self, "Primary.Force", self2.GetStatRawL(self, "Force") or self2.GetStatRawL(self, "Primary.Damage") / 6 * math.sqrt(self2.GetStatRawL(self, "Primary.KickUp") + self2.GetStatRawL(self, "Primary.KickDown") + self2.GetStatRawL(self, "Primary.KickHorizontal")))
	end
end

function SWEP:ShootBullet(damage, recoil, num_bullets, aimcone, disablericochet, bulletoverride)
	if not IsFirstTimePredicted() and not game.SinglePlayer() then return end
	local self2 = GetTable(self)
	local chargeTable = self2.GetStatL(self, "Primary.Damage_Charge")
	local mult = Lerp(math.Clamp(self2.GetCharge(self) - self2.ChargeThreshold, 0, 1 - self2.ChargeThreshold) / (1 - self2.ChargeThreshold), chargeTable[1], chargeTable[2])
	local unitScale = TFA.Ballistics.UnitScale or TFA.UnitScale or 40
	num_bullets = num_bullets or 1
	aimcone = aimcone or 0
	self2.MainBullet.Attacker = ENTITY.GetOwner(self)
	self2.MainBullet.Inflictor = self
	self2.MainBullet.Num = num_bullets
	self2.MainBullet.Src = ENTITY.GetOwner(self):GetShootPos()
	self2.MainBullet.Dir = ENTITY.GetOwner(self):EyeAngles():Forward()
	self2.MainBullet.HullSize = 0
	self2.MainBullet.Spread.x = aimcone
	self2.MainBullet.Spread.y = aimcone

	if self2.TracerPCF then
		self2.MainBullet.Tracer = 0
	else
		self2.MainBullet.Tracer = self2.GetStatL(self, "TracerCount") or 3
	end

	self2.MainBullet.PenetrationCount = 0
	self2.MainBullet.AmmoType = WEAPON.GetPrimaryAmmoType(self)
	self2.MainBullet.Force = self2.GetStatL(self, "Primary.Force") * cv_forcemult:GetFloat() * self2.GetAmmoForceMultiplier(self) * mult
	self2.MainBullet.Damage = damage * mult
	self2.MainBullet.HasAppliedRange = false
	self2.MainBullet.Velocity = self2.GetStatL(self, "Primary.Velocity") * mult * unitScale

	self2.MainBullet.Callback = function(a, b, c)
		if IsValid(self) then
			c:SetInflictor(self)
		end

		if self.MainBullet.Callback2 then
			self.MainBullet.Callback2(a, b, c)
		end

		self:CallAttFunc("CustomBulletCallback", a, b, c)

		if SERVER and IsValid(a) and a:IsPlayer() and IsValid(b.Entity) and (b.Entity:IsPlayer() or b.Entity:IsNPC() or type(b.Entity) == "NextBot") then
			self:SendHitMarker(a, b, c)
		end

		AttachArrowModel(a, b, c, self)
	end

	BallisticFirebullet(ENTITY.GetOwner(self), self2.MainBullet)
end

TFA.FillMissingMetaValues(SWEP)

