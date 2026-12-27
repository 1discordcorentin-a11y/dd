-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_knife_base.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

if SERVER then
	AddCSLuaFile()
end

DEFINE_BASECLASS("tfa_gun_base")
SWEP.DrawCrosshair = true
SWEP.Primary.Automatic = true
SWEP.Secondary.Automatic = true
SWEP.Primary.RPM = 120 --Primary Slashs per minute
SWEP.Secondary.RPM = 60 --Secondary stabs per minute
SWEP.Primary.Delay = 0.15 --Delay for hull (primary)
SWEP.Secondary.Delay = 0.33 --Delay for hull (secondary)
SWEP.Primary.Length = 32
SWEP.Secondary.Length = 48
SWEP.Primary.Sound = Sound("Weapon_Knife.Slash") --Sounds
SWEP.KnifeShink = "Weapon_Knife.HitWall" --Sounds
SWEP.KnifeSlash = "Weapon_Knife.Hit" --Sounds
SWEP.KnifeStab = "Weapon_Knife.Slash" --Sounds
SWEP.SlashTable = {"midslash1", "midslash2"} --Table of possible hull sequences
SWEP.StabTable = {"stab"} --Table of possible hull sequences
SWEP.StabMissTable = {"stab_miss"} --Table of possible hull sequences
SWEP.DisableIdleAnimations = false --Enable idles
--[[ Don't Edit Below ]]
--
SWEP.DamageType = DMG_SLASH
SWEP.MuzzleFlashEffect = "" --No muzzle
SWEP.DoMuzzleFlash = false --No muzzle
SWEP.WeaponLength = 1 --No nearwall
SWEP.Primary.Ammo = "" -- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.Primary.ClipSize = 1 -- Size of a clip
SWEP.Primary.DefaultClip = 1 -- Bullets you start with
SWEP.Primary.AmmoConsumption = 0
SWEP.Secondary.AmmoConsumption = 0
SWEP.data = {} --No ironsights
SWEP.Secondary.IronSightsEnabled = false --No ironsights
SWEP.Secondary.DisplaySpread = false
SWEP.IsMelee = true

SWEP.CrosshairConeRecoilOverride = .05

SWEP.HullData = {
	hullMin = Vector(-16, -16, -16),
	hullMax = Vector(16, 16, 16)
}

SWEP.Primary.DisplayFalloff = false

SWEP.SlashCounter = 1
SWEP.StabCounter = 1

function SWEP:Deploy()
	return BaseClass.Deploy(self)
end

local lim_up_vec = Vector(1,1,0.1)

function SWEP:ApplyForce(ent, force, posv, now)
	if not IsValid(ent) or not ent.GetPhysicsObjectNum then return end

	if now then
		if ent.GetRagdollEntity then
			ent = ent:GetRagdollEntity() or ent
		end

		if not IsValid(ent) then return end
		local phys = ent:GetPhysicsObjectNum(0)

		if IsValid(phys) then
			if ent:IsPlayer() or ent:IsNPC() then
				ent:SetVelocity( force * 0.1 * lim_up_vec )
				phys:SetVelocity(phys:GetVelocity() + force * 0.1 * lim_up_vec )
			else
				phys:ApplyForceOffset(force, posv)
			end
		end
	else
		timer.Simple(0, function()
			if IsValid(self) and self:OwnerIsValid() and IsValid(ent) then
				self:ApplyForce(ent, force, posv, true)
			end
		end)
	end
end

function SWEP:SlashSound(tr)
	local self2 = GetTable(self)
	if IsFirstTimePredicted() then
		if tr.Hit then
			if tr.MatType == MAT_FLESH or tr.MatType == MAT_ALIENFLESH then
				ENTITY.EmitSound(self, self2.KnifeSlash)
			else
				ENTITY.EmitSound(self, self2.KnifeShink)
			end
		else
			ENTITY.EmitSound(self, self2.Primary_TFA.Sound)
		end
	end
end

local sp = game.SinglePlayer()

function SWEP:GetSlashTrace(tbl, fwd)
	local ow = ENTITY.GetOwner(self)

	if not sp and ow:IsPlayer() then
		ow:LagCompensation(true)
	end

	local traceRes = util.TraceLine(tbl)

	local self2 = GetTable(self)
	if (not traceRes.Hit) then
		if not self2.HullData.Radius then
			self2.HullData.Radius = self2.HullData.hullMin:Distance(self2.HullData.hullMax) / 2
		end

		local hd = self2.HullData
		tbl.mins = -hd.hullMin
		tbl.maxs = hd.hullMax
		tbl.endpos = tbl.endpos - fwd * hd.Radius
		traceRes = util.TraceHull(tbl)
	end

	if not sp and ow:IsPlayer() then
		ow:LagCompensation(false)
	end

	return traceRes
end

function SWEP:SmackDamage(tr, fwd, primary)
	if not tr.Entity:IsValid() then return end
	local dmg, force

	local self2 = GetTable(self)
	if primary then
		dmg = self2.GetStatL(self, "Primary.Damage")
	else
		dmg = self2.GetStatL(self, "Secondary.Damage")
	end

	force = dmg * 25
	local dmginfo = DamageInfo()
	dmginfo:SetAttacker(ENTITY.GetOwner(self))
	dmginfo:SetInflictor(self)
	dmginfo:SetDamage(dmg)
	dmginfo:SetDamageType(self2.DamageType)
	dmginfo:SetDamagePosition(tr.HitPos)
	dmginfo:SetReportedPosition(tr.StartPos)
	dmginfo:SetDamageForce(fwd * force)
	tr.Entity:DispatchTraceAttack(dmginfo, tr, fwd)
	self2.ApplyForce(self,  tr.Entity, dmginfo:GetDamageForce(), tr.HitPos )
end

function SWEP:SmackEffect(tr)
	local vSrc = tr.StartPos
	local bFirstTimePredicted = IsFirstTimePredicted()
	local bHitWater = bit.band(util.PointContents(vSrc), MASK_WATER) ~= 0
	local bEndNotWater = bit.band(util.PointContents(tr.HitPos), MASK_WATER) == 0

	local trSplash = bHitWater and bEndNotWater and util.TraceLine({
		start = tr.HitPos,
		endpos = vSrc,
		mask = MASK_WATER
	}) or not (bHitWater or bEndNotWater) and util.TraceLine({
		start = vSrc,
		endpos = tr.HitPos,
		mask = MASK_WATER
	})

	if (trSplash and bFirstTimePredicted) then
		local data = EffectData()
		data:SetOrigin(trSplash.HitPos)
		data:SetScale(1)

		if (bit.band(util.PointContents(trSplash.HitPos), CONTENTS_SLIME) ~= 0) then
			data:SetFlags(1) --FX_WATER_IN_SLIME
		end

		util.Effect("watersplash", data)
	end

	local self2 = GetTable(self)
	self2.DoImpactEffect(self, tr, self2.DamageType)

	if (tr.Hit and bFirstTimePredicted and not trSplash) then
		local data = EffectData()
		data:SetOrigin(tr.HitPos)
		data:SetStart(vSrc)
		data:SetSurfaceProp(tr.SurfaceProps)
		data:SetDamageType(self2.DamageType)
		data:SetHitBox(tr.HitBox)
		data:SetEntity(tr.Entity)
		util.Effect("Impact", data)
	end
end

local tracedata = {}

function SWEP:Slash(bPrimary)
	local ow, gsp, ea, fw, tr, rpm, delay

	if bPrimary == nil then
		bPrimary = true
	end

	ow = ENTITY.GetOwner(self)
	gsp = ow:GetShootPos()
	ea = ow:EyeAngles()
	fw = ea:Forward()
	tracedata.start = gsp
	local self2 = GetTable(self)
	tracedata.endpos = gsp + fw * (bPrimary and self2.Primary_TFA.Length or self2.Secondary_TFA.Length)
	tracedata.filter = ow

	tr = self2.GetSlashTrace(self, tracedata, fw)
	rpm = self2.GetStatL(self, "Primary.RPM")
	delay = self2.GetStatL(self, "Primary.Delay")
	self2.SlashSound(self, tr)
	self2.SmackDamage(self, tr, fw, bPrimary)
	self2.SmackEffect(self, tr, fw, bPrimary)
	self2.ScheduleStatus(self, TFA.Enum.STATUS_SHOOTING, 60 / rpm - delay)
end

function SWEP:CanAttack()
	return self:CanPrimaryAttack() -- UNUSED, kept for backwards compatibility
end

function SWEP:PrimaryAttack()
	local ply = ENTITY.GetOwner(self)
	if not ply:IsPlayer() or ENTITY.GetOwner(self):KeyDown(IN_RELOAD) then return end

	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	if not self2.CanPrimaryAttack(self) then return end

	self2.PrePrimaryAttack(self)

	if hook.Run("TFA_PrimaryAttack", self) then return end

	self2.SlashCounter = self2.SlashCounter + 1

	if self2.SlashCounter > #self2.SlashTable then
		self2.SlashCounter = 1
	end

	self2.SendViewModelSeq(self, self2.SlashTable[self2.SlashCounter])

	ENTITY.GetOwner(self):SetAnimation(PLAYER_ATTACK1)
	WEAPON.SetNextPrimaryFire(self, CurTime() + 1 / (self2.Primary_TFA.RPM / 60))
	WEAPON.SetNextSecondaryFire(self, WEAPON.GetNextPrimaryFire(self))
	self2.ScheduleStatus(self, TFA.Enum.STATUS_KNIFE_SLASH, self2.Primary_TFA.Delay)

	self2.PostPrimaryAttack(self)
	hook.Run("TFA_PostPrimaryAttack", self)
end

function SWEP:SecondaryAttack()
	local ply = ENTITY.GetOwner(self)
	if not ply:IsPlayer() or ENTITY.GetOwner(self):KeyDown(IN_RELOAD) then return end

	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	if not self2.CanSecondaryAttack(self) then return end

	self2.PreSecondaryAttack(self)

	if hook.Run("TFA_SecondaryAttack", self) then return end

	local ow, gsp, ea, fw, tr

	ow = ENTITY.GetOwner(self)
	gsp = ow:GetShootPos()
	ea = ow:EyeAngles()
	fw = ea:Forward()
	tracedata.start = gsp
	tracedata.endpos = gsp + fw * self2.Secondary_TFA.Length
	tracedata.filter = ow

	tr = self2.GetSlashTrace(self, tracedata, fw)

	if tr.Hit then
		self2.StabIndex = self2.StabIndex or 0
		self2.StabIndex = self2.StabIndex + 1

		if self2.StabIndex > #self2.StabTable then
			self2.StabIndex = 1
		end

		self2.SendViewModelSeq(self, self2.StabTable[self2.StabIndex])
	else
		self2.StabMiss = self2.StabMiss or 0
		self2.StabMiss = self2.StabMiss + 1

		if self2.StabMiss > #self2.StabMissTable then
			self2.StabMiss = 1
		end

		self2.SendViewModelSeq(self, self2.StabMissTable[self2.StabMiss])
	end

	ENTITY.GetOwner(self):SetAnimation(PLAYER_ATTACK1)
	WEAPON.SetNextPrimaryFire(self, CurTime() + 60 / self2.Secondary_TFA.RPM)
	WEAPON.SetNextSecondaryFire(self, WEAPON.GetNextPrimaryFire(self))
	self2.ScheduleStatus(self, TFA.Enum.STATUS_KNIFE_STAB, self2.Secondary_TFA.Delay)

	self2.PostSecondaryAttack(self)
	hook.Run("TFA_PostSecondaryAttack", self)
end

function SWEP:ThrowKnife()
	if not IsFirstTimePredicted() then return end
	local self2 = GetTable(self)
	ENTITY.EmitSound(self, self2.Primary_TFA.Sound)

	if SERVER then
		local ent = ents.Create("tfa_thrown_blade")

		if ent:IsValid() then
			ent:SetPos(ENTITY.GetOwner(self):GetShootPos())
			ent:SetAngles(ENTITY.GetOwner(self):EyeAngles())
			ent:SetModel(self2.Primary_TFA.ProjectileModel or self2.WorldModel)
			ent:SetOwner(ENTITY.GetOwner(self))
			ent:SetPhysicsAttacker(ENTITY.GetOwner(self))
			ent:Spawn()
			ent:Activate()
			ent:SetNW2String("ClassName", ENTITY.GetClass(self))
			local phys = ent:GetPhysicsObject()

			if IsValid(phys) then
				phys:SetVelocity(ENTITY.GetOwner(self):GetAimVector() * 1250)
				phys:AddAngleVelocity(Vector(0, 480, 0))
			end

			ENTITY.GetOwner(self):SetAnimation(PLAYER_ATTACK1)
			ENTITY.GetOwner(self):StripWeapon(ENTITY.GetClass(self))
		end
	end
end

function SWEP:Reload()
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) and ENTITY.GetOwner(self):KeyDown(IN_RELOAD) then return end
	self2.ThrowKnife(self)
end

function SWEP:Think2(...)
	local self2 = GetTable(self)
	if self2.GetStatus(self) == TFA.Enum.STATUS_KNIFE_STAB and CurTime() > self2.GetStatusEnd(self) then
		self2.Slash(self, false)
	elseif self2.GetStatus(self) == TFA.Enum.STATUS_KNIFE_SLASH and CurTime() > self2.GetStatusEnd(self) then
		self2.Slash(self, true)
	end

	BaseClass.Think2(self, ...)
end

SWEP.IsKnife = true
SWEP.WeaponLength = 8

TFA.FillMissingMetaValues(SWEP)

