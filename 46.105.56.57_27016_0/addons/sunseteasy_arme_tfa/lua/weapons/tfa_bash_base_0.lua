-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_bash_base.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

if SERVER then
	AddCSLuaFile()
end

DEFINE_BASECLASS("tfa_gun_base")
SWEP.Secondary.BashDamage = 25
SWEP.Secondary.BashSound = Sound("TFA.Bash")
SWEP.Secondary.BashHitSound = Sound("TFA.BashWall")
SWEP.Secondary.BashHitSound_Flesh = Sound("TFA.BashFlesh")
SWEP.Secondary.BashLength = 54
SWEP.Secondary.BashDelay = 0.2
SWEP.Secondary.BashDamageType = DMG_SLASH
SWEP.Secondary.BashEnd = nil --Override bash sequence length easier
SWEP.Secondary.BashInterrupt = false --Do you need to be in a "ready" status to bash?
SWEP.BashBase = true

function SWEP:BashForce(ent, force, pos, now)
	if not IsValid(ent) or not ent.GetPhysicsObjectNum then return end

	if now then
		if ent.GetRagdollEntity then
			ent = ent:GetRagdollEntity() or ent
		end

		local phys = ent:GetPhysicsObjectNum(0)

		if IsValid(phys) then
			if ent:IsPlayer() or ent:IsNPC() then
				ent:SetVelocity( force * 0.1)
				phys:SetVelocity(phys:GetVelocity() + force * 0.1)
			else
				phys:ApplyForceOffset(force, pos)
			end
		end
	else
		timer.Simple(0, function()
			if IsValid(self) and self:OwnerIsValid() and IsValid(ent) then
				self:BashForce(ent, force, pos, true)
			end
		end)
	end
end

local cv_doordestruction = GetConVar("sv_tfa_melee_doordestruction")

function SWEP:HandleDoor(slashtrace)
	if CLIENT or not IsValid(slashtrace.Entity) then return end

	if not cv_doordestruction:GetBool() then return end

	if slashtrace.Entity:GetClass() == "func_door_rotating" or slashtrace.Entity:GetClass() == "prop_door_rotating" then
		slashtrace.Entity:EmitSound("ambient/materials/door_hit1.wav", 100, math.random(80, 120))

		local newname = "TFABash" .. ENTITY.EntIndex(self)
		self.PreBashName = ENTITY.GetName(self)
		ENTITY.SetName(self, newname)

		slashtrace.Entity:SetKeyValue("Speed", "500")
		slashtrace.Entity:SetKeyValue("Open Direction", "Both directions")
		slashtrace.Entity:SetKeyValue("opendir", "0")
		slashtrace.Entity:Fire("unlock", "", .01)
		slashtrace.Entity:Fire("openawayfrom", newname, .01)

		timer.Simple(0.02, function()
			if not IsValid(self) or self:GetName() ~= newname then return end

			self:SetName(self.PreBashName)
		end)

		timer.Simple(0.3, function()
			if IsValid(slashtrace.Entity) then
				slashtrace.Entity:SetKeyValue("Speed", "100")
			end
		end)
	end
end

local l_CT = CurTime
local sp = game.SinglePlayer()

function SWEP:AltAttack()
	local time = l_CT()

	local self2 = GetTable(self)
	if
		self2.GetStatL(self, "Secondary.CanBash") == false or
		not self2.OwnerIsValid(self) or
		time < WEAPON.GetNextSecondaryFire(self)
	then return end

	local stat = self2.GetStatus(self)
	if not TFA.Enum.ReadyStatus[stat] and not self2.GetStatL(self, "Secondary.BashInterrupt") or
		stat == TFA.Enum.STATUS_BASHING and self2.GetStatL(self, "Secondary.BashInterrupt") then return end

	if self2.IsSafety(self) or self2.GetHolding(self) then return end

	local retVal = hook.Run("TFA_CanBash", self)
	if retVal == false then return end

	local enabled, tanim, ttype = self2.ChooseBashAnim(self)
	if not enabled then return end

	hook.Run("TFA_Bash", self)

	if ENTITY.GetOwner(self).Vox and IsFirstTimePredicted() then
		ENTITY.GetOwner(self):Vox("bash", 0)
	end

	self2.BashAnim(self)
	if sp and SERVER then WEAPON.CallOnClient(self, "BashAnim", "") end

	local bashend = self2.GetStatL(self, "Secondary.BashEnd")
	local nextTime = time + (bashend or self2.GetActivityLength(self, tanim, false, ttype))

	WEAPON.SetNextPrimaryFire(self, nextTime)
	WEAPON.SetNextSecondaryFire(self, nextTime)

	self2.EmitSoundNet(self, self2.GetStatL(self, "Secondary.BashSound"))

	self2.ScheduleStatus(self, TFA.Enum.STATUS_BASHING, self2.GetStatL(self, "Secondary.BashDelay"))

	hook.Run("TFA_PostBash", self)
end

function SWEP:BashAnim()
	if not IsFirstTimePredicted() then return end
	local self2 = GetTable(self)
	local ht = self2.DefaultHoldType or self2.HoldType
	local altanim = false

	if ht == "ar2" or ht == "shotgun" or ht == "crossbow" or ht == "physgun" then
		altanim = true
	end

	ENTITY.GetOwner(self):AnimRestartGesture(0, altanim and ACT_GMOD_GESTURE_MELEE_SHOVE_2HAND or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true)
end

local ttime = -1

function SWEP:HandleBashAttack()
	local ply = ENTITY.GetOwner(self)
	local pos = ply:GetShootPos()
	local av = ply:GetAimVector()

	local slash = {}
	slash.start = pos
	local self2 = GetTable(self)
	slash.endpos = pos + (av * self2.GetStatL(self, "Secondary.BashLength"))
	slash.filter = ply
	slash.mins = Vector(-10, -5, 0)
	slash.maxs = Vector(10, 5, 5)
	local slashtrace = util.TraceHull(slash)

	local pain = self2.GetStatL(self, "Secondary.BashDamage")

	if not slashtrace.Hit then return end
	self2.HandleDoor(self, slashtrace)

	if not (sp and CLIENT) then
		ENTITY.EmitSound(self, 
			(slashtrace.MatType == MAT_FLESH or slashtrace.MatType == MAT_ALIENFLESH) and
			self2.GetStatL(self, "Secondary.BashHitSound_Flesh") or
			self2.GetStatL(self, "Secondary.BashHitSound"))
	end

	if CLIENT then return end

	local dmg = DamageInfo()
	dmg:SetAttacker(ply)
	dmg:SetInflictor(self)
	dmg:SetDamagePosition(pos)
	dmg:SetDamageForce(av * pain)
	dmg:SetDamage(pain)
	dmg:SetDamageType(self2.GetStatL(self, "Secondary.BashDamageType"))

	if IsValid(slashtrace.Entity) and slashtrace.Entity.TakeDamageInfo then
		slashtrace.Entity:TakeDamageInfo(dmg)
	end

	local ent = slashtrace.Entity
	if not IsValid(ent) or not ent.GetPhysicsObject then return end

	local phys

	if ent:IsRagdoll() then
		phys = ent:GetPhysicsObjectNum(slashtrace.PhysicsBone or 0)
	else
		phys = ent:GetPhysicsObject()
	end

	if IsValid(phys) then
		if ent:IsPlayer() or ent:IsNPC() then
			ent:SetVelocity(av * self2.GetStatL(self, "Secondary.BashDamage") * 0.5)
			phys:SetVelocity(phys:GetVelocity() + av * self2.GetStatL(self, "Secondary.BashDamage") * 0.5)
		else
			phys:ApplyForceOffset(av * self2.GetStatL(self, "Secondary.BashDamage") * 0.5, slashtrace.HitPos)
		end
	end
end

function SWEP:Think2(...)
	local self2 = GetTable(self)
	if self2.GetStatus(self) == TFA.Enum.STATUS_BASHING and self2.GetStatusEnd(self) < l_CT() then
		self2.SetStatus(self, TFA.Enum.STATUS_BASHING_WAIT, WEAPON.GetNextSecondaryFire(self))

		if IsFirstTimePredicted() then
			self2.HandleBashAttack(self)
		end
	end

	BaseClass.Think2(self, ...)
end

function SWEP:SecondaryAttack()
	local self2 = GetTable(self)
	if not self2.GetStatL(self, "Secondary.IronSightsEnabled", false) then
		self2.AltAttack(self)
		return
	end

	BaseClass.SecondaryAttack(self)
end

function SWEP:GetBashing()
	local self2 = GetTable(self)
	local stat = self2.GetStatus(self)

	if not self2.VMIV(self) then
		return stat == TFA.Enum.STATUS_BASHING or stat == TFA.Enum.STATUS_BASHING_WAIT
	end

	return (stat == TFA.Enum.STATUS_BASHING or stat == TFA.Enum.STATUS_BASHING_WAIT) and self2.OwnerViewModel:GetCycle() > 0 and self2.OwnerViewModel:GetCycle() < 0.65
end

function SWEP:GetBashingStrict()
	local stat = self:GetStatus()
	return stat == TFA.Enum.STATUS_BASHING or stat == TFA.Enum.STATUS_BASHING_WAIT
end

TFA.FillMissingMetaValues(SWEP)

