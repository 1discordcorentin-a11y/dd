-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_melee_base/shared.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

DEFINE_BASECLASS("tfa_bash_base")
SWEP.DrawCrosshair = true
SWEP.SlotPos = 72
SWEP.Slot = 0
SWEP.WeaponLength = 8
SWEP.Secondary.IronSightsEnabled = false
SWEP.Secondary.DisplaySpread = false
SWEP.Primary.Directional = false
SWEP.Primary.Attacks = {}
--[[{
{
["act"] = ACT_VM_HITLEFT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
["len"] = 8 * 4.5, -- Trace distance
["src"] = Vector(20,10,0), -- Trace source; X ( +right, -left ), Y ( +forward, -back ), Z ( +up, -down )
["dir"] = Vector(-40,30,0), -- Trace direction/length; X ( +right, -left ), Y ( +forward, -back ), Z ( +up, -down )
["dmg"] = 60, --Damage
["dmgtype"] = DMG_SLASH, --DMG_SLASH,DMG_CRUSH, etc.
["delay"] = 0.2, --Delay
["spr"] = true, --Allow attack while sprinting?
["snd"] = "Swing.Sound", -- Sound ID
["viewpunch"] = Angle(1,-10,0), --viewpunch angle
["end"] = 1, --time before next attack
["hull"] = 10, --Hullsize
["direction"] = "L", --Swing direction
["combotime"] = 0.2 --If you hold attack down, attack this much earlier
},
{
["act"] = ACT_VM_HITRIGHT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
["len"] = 8 * 4.5, -- Trace distance
["src"] = Vector(-10,10,0), -- Trace source; X ( +right, -left ), Y ( +forward, -back ), Z ( +up, -down )
["dir"] = Vector(40,30,0), -- Trace direction/length; X ( +right, -left ), Y ( +forward, -back ), Z ( +up, -down )
["dmg"] = 60, --Damage
["dmgtype"] = DMG_SLASH, --DMG_SLASH,DMG_CRUSH, etc.
["delay"] = 0.2, --Delay
["spr"] = true, --Allow attack while sprinting?
["snd"] = "Swing.Sound", -- Sound ID
["viewpunch"] = Angle(1,10,0), --viewpunch angle
["end"] = 1, --time before next attack
["hull"] = 10, --Hullsize
["direction"] = "R", --Swing direction
["combotime"] = 0.2 --If you hold attack down, attack this much earlier
}
}

SWEP.Secondary.Attacks = {
{
["act"] = ACT_VM_MISSCENTER, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
["src"] = Vector(0,5,0), -- Trace source; X ( +right, -left ), Y ( +forward, -back ), Z ( +up, -down )
["dir"] = Vector(0,50,0), -- Trace direction/length; X ( +right, -left ), Y ( +forward, -back ), Z ( +up, -down )
["dmg"] = 60, --Damage
["dmgtype"] = DMG_SLASH, --DMG_SLASH,DMG_CRUSH, etc.
["delay"] = 0.2, --Delay
["spr"] = true, --Allow attack while sprinting?
["snd"] = "Swing.Sound", -- Sound ID
["viewpunch"] = Angle(5,0,0), --viewpunch angle
["end"] = 1, --time before next attack
["callback"] = function(tbl,wep,tr) end,
["kickback"] = nil--Recoil if u hit something with this activity
}
}
]]
--
SWEP.IsMelee = true
SWEP.Precision = 9 --Traces to use per attack
SWEP.Primary.MaxCombo = 3 --Max amount of times you'll attack by simply holding down the mouse; -1 to unlimit
SWEP.Secondary.MaxCombo = 3 --Max amount of times you'll attack by simply holding down the mouse; -1 to unlimit
SWEP.CanBlock = false

SWEP.BlockAnimation = {
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_DEPLOY, --Number for act, String/Number for sequence
		["transition"] = true
	},
	--Inward transition
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_IDLE_DEPLOYED, --Number for act, String/Number for sequence
		["is_idle"] = true
	},
	--looping animation
	["hit"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_RELOAD_DEPLOYED, --Number for act, String/Number for sequence
		["is_idle"] = true
	},
	--when you get hit and block it
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_UNDEPLOY, --Number for act, String/Number for sequence
		["transition"] = true
	}
}

--Outward transition
SWEP.BlockDamageTypes = {DMG_SLASH, DMG_CLUB}
SWEP.BlockCone = 135 --Think of the player's view direction as being the middle of a sector, with the sector's angle being this
SWEP.BlockDamageMaximum = 0.1 --Multiply damage by this for a maximumly effective block
SWEP.BlockDamageMinimum = 0.4 --Multiply damage by this for a minimumly effective block
SWEP.BlockTimeWindow = 0.5 --Time to absorb maximum damage
SWEP.BlockTimeFade = 1 --Time for blocking to do minimum damage.  Does not include block window
SWEP.BlockDamageCap = 100
SWEP.BlockSound = ""
SWEP.BlockFadeOut = nil --Override the length of the ["out"] block animation easily
SWEP.BlockFadeOutEnd = 0.2 --In absense of BlockFadeOut, shave this length off of the animation time
SWEP.BlockHoldType = "magic"
SWEP.BlockCanDeflect = true --Can "bounce" bullets off a perfect parry?
SWEP.Secondary.Directional = true
SWEP.Primary.Automatic = true
SWEP.Secondary.Automatic = true
SWEP.ImpactDecal = "ManhackCut"
SWEP.Secondary.CanBash = false
SWEP.Secondary.PrimaryFallback = true
SWEP.DefaultComboTime = 0.2
SWEP.AllowSprintAttack = true
SWEP.Primary.SplitDamage = true
SWEP.Secondary.SplitDamage = true

--[[ START OF BASE CODE ]]
--
SWEP.Primary.ClipSize = -1
SWEP.Primary.AmmoConsumption = 0
SWEP.Secondary.AmmoConsumption = 0
SWEP.Primary.Ammo = ""
SWEP.Seed = 0
SWEP.AttackSoundTime = -1
SWEP.VoxSoundTime = -1

SWEP.Primary.DisplayFalloff = false

SWEP.CrosshairConeRecoilOverride = .05

function SWEP:SetupDataTables()
	BaseClass.SetupDataTables(self)

	local self2 = GetTable(self)
	self2.NetworkVarTFA(self, "Bool", "VP")
	self2.NetworkVarTFA(self, "Bool", "BashImpulse")

	self2.NetworkVarTFA(self, "Float", "VPTime")
	self2.NetworkVarTFA(self, "Float", "VPPitch")
	self2.NetworkVarTFA(self, "Float", "VPYaw")
	self2.NetworkVarTFA(self, "Float", "VPRoll")

	self2.NetworkVarTFA(self, "Int", "ComboCount")
	self2.NetworkVarTFA(self, "Int", "MelAttackID")

	self2.SetMelAttackID(self, 1)
	self2.SetVP(self, false)
	self2.SetVPPitch(self, 0)
	self2.SetVPYaw(self, 0)
	self2.SetVPRoll(self, 0)
	self2.SetVPTime(self, -1)
	self2.SetComboCount(self, 0)
end

function SWEP:Deploy()
	local self2 = GetTable(self)
	self2.SetMelAttackID(self, 1)
	self2.SetVP(self, false)
	self2.SetVPPitch(self, 0)
	self2.SetVPYaw(self, 0)
	self2.SetVPRoll(self, 0)
	self2.SetVPTime(self, -1)
	self2.up_hat = false
	self2.SetComboCount(self, 0)
	self2.AddNZAnimations(self)

	return BaseClass.Deploy(self)
end

function SWEP:AddNZAnimations()
	local self2 = GetTable(self)
	if self2.Primary.Attacks then
		for _, v in pairs(self2.Primary.Attacks) do
			if v.act then
				self2.DTapActivities[v.act] = true
			end
		end
	end

	if self2.Secondary.Attacks then
		for _, v in pairs(self2.Secondary.Attacks) do
			if v.act then
				self2.DTapActivities[v.act] = true
			end
		end
	end
end

function SWEP:CanInterruptShooting()
	return false
end

local att = {}
local tr = {}
local traceres = {}
local pos, ang, mdl, ski, prop
local fwd, eang, scl, dirv
local strikedir = Vector()
SWEP.hpf = false
SWEP.hpw = false
local lim_up_vec = Vector(1, 1, 0.05)

function SWEP:ApplyForce(ent, force, posv)
	if not IsValid(ent) or not ent.GetPhysicsObjectNum then return end
	if hook.Run("TFAMeleeApplyForce", ent) ~= false then return end

	if ent.GetRagdollEntity and IsValid(ent:GetRagdollEntity()) and ent ~= ent:GetRagdollEntity() then
		ent = ent:GetRagdollEntity()

		timer.Simple(0, function()
			if IsValid(self) and self:OwnerIsValid() and IsValid(ent) then
				self:ApplyForce(ent, force, posv, false)
			end
		end)

		return
	end

	if not IsValid(ent) then return end

	if ent:IsPlayer() or ent:IsNPC() then
		ent:SetVelocity(force * 0.1 * lim_up_vec)
	end

	if ent:GetPhysicsObjectCount() > 1 then
		for i = 0, ent:GetPhysicsObjectCount() - 1 do
			local phys = ent:GetPhysicsObjectNum(i)

			if IsValid(phys) then
				phys:ApplyForceOffset(force / ent:GetPhysicsObjectCount(), posv)
			end
		end
	else
		local phys = ent:GetPhysicsObjectNum(0)

		if IsValid(phys) then
			phys:ApplyForceOffset(force, posv)
		end
	end
end

function SWEP:ApplyDamage(trace, dmginfo, attk)
	local dam, force = dmginfo:GetBaseDamage(), dmginfo:GetDamageForce()
	dmginfo:SetDamagePosition(trace.HitPos)
	dmginfo:SetReportedPosition(trace.StartPos)
	trace.Entity:DispatchTraceAttack(dmginfo, trace, fwd)
	dmginfo:SetDamage(dam)
	dmginfo:SetDamageForce(force)
	-- dmginfo:SetAttacker( self:GetOwner() )
	self:ApplyForce(trace.Entity, dmginfo:GetDamageForce(), trace.HitPos)
	dmginfo:SetDamage(dam)
	dmginfo:SetDamageForce(force)
	-- dmginfo:SetAttacker( self:GetOwner() )
end

function SWEP:SmackEffect(trace, dmg)
	local vSrc = trace.StartPos
	local bFirstTimePredicted = IsFirstTimePredicted()
	local bHitWater = bit.band(util.PointContents(vSrc), MASK_WATER) ~= 0
	local bEndNotWater = bit.band(util.PointContents(trace.HitPos), MASK_WATER) == 0

	local trSplash = bHitWater and bEndNotWater and util.TraceLine({
		start = trace.HitPos,
		endpos = vSrc,
		mask = MASK_WATER
	}) or not (bHitWater or bEndNotWater) and util.TraceLine({
		start = vSrc,
		endpos = trace.HitPos,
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

	local dam, force, dt = dmg:GetBaseDamage(), dmg:GetDamageForce(), dmg:GetDamageType()

	if (trace.Hit and bFirstTimePredicted and (not trSplash) and self:DoImpactEffect(trace, dt) ~= true) then
		local data = EffectData()
		data:SetOrigin(trace.HitPos)
		data:SetStart(vSrc)
		data:SetSurfaceProp(trace.SurfaceProps)
		data:SetDamageType(dt)
		data:SetHitBox(trace.HitBox)
		data:SetEntity(trace.Entity)
		util.Effect("Impact", data)
	end

	dmg:SetDamage(dam)
	dmg:SetDamageForce(force)
	-- dmg:SetAttacker( self:GetOwner() )
end

local defaultdoorhealth = 250
local cv_doorres = GetConVar("sv_tfa_door_respawn")

function SWEP:MakeDoor(ent, dmginfo)
	pos = ent:GetPos()
	ang = ent:GetAngles()
	mdl = ent:GetModel()
	ski = ent:GetSkin()
	ent:SetNotSolid(true)
	ent:SetNoDraw(true)
	prop = ents.Create("prop_physics")
	prop:SetPos(pos)
	prop:SetAngles(ang)
	prop:SetModel(mdl)
	prop:SetSkin(ski or 0)
	prop:Spawn()
	prop:SetVelocity(dmginfo:GetDamageForce() * 48)
	prop:GetPhysicsObject():ApplyForceOffset(dmginfo:GetDamageForce() * 48, dmginfo:GetDamagePosition())
	if IsValid(dmginfo:GetAttacker()) then
		prop:SetPhysicsAttacker(dmginfo:GetAttacker())
	end
	prop:EmitSound("physics/wood/wood_furniture_break" .. tostring(math.random(1, 2)) .. ".wav", 110, math.random(90, 110))

	if cv_doorres and cv_doorres:GetInt() ~= -1 then
		timer.Create("TFA_DoorRespawner_" .. ent:EntIndex(), cv_doorres:GetFloat(), 1, function()
			if IsValid(prop) then
				prop:Remove()
			end

			if IsValid(ent) then
				ent.TFADoorHealth = defaultdoorhealth
				ent:SetNotSolid(false)
				ent:SetNoDraw(false)
			end
		end)
	end
end

local cv_doordestruction = GetConVar("sv_tfa_melee_doordestruction")

function SWEP:BurstDoor(ent, dmginfo)
	if not ents.Create then return end

	if not cv_doordestruction:GetBool() then return end

	if dmginfo:GetDamage() > 60 and (dmginfo:IsDamageType(DMG_CRUSH) or dmginfo:IsDamageType(DMG_CLUB)) and (ent:GetClass() == "func_door_rotating" or ent:GetClass() == "prop_door_rotating") then
		if dmginfo:GetDamage() > 150 then
			local ply = ENTITY.GetOwner(self)
			self:MakeDoor(ent, dmginfo)
			ply:EmitSound("ambient/materials/door_hit1.wav", 100, math.random(90, 110))
		else
			local ply = ENTITY.GetOwner(self)
			ply:EmitSound("ambient/materials/door_hit1.wav", 100, math.random(90, 110))
			ply.oldname = ply:GetName()
			ply:SetName("bashingpl" .. ply:EntIndex())
			ent:SetKeyValue("Speed", "500")
			ent:SetKeyValue("Open Direction", "Both directions")
			ent:SetKeyValue("opendir", "0")
			ent:Fire("unlock", "", .01)
			ent:Fire("openawayfrom", "bashingpl" .. ply:EntIndex(), .01)

			timer.Simple(0.02, function()
				if IsValid(ply) then
					ply:SetName(ply.oldname)
				end
			end)

			timer.Simple(0.3, function()
				if IsValid(ent) then
					ent:SetKeyValue("Speed", "100")
				end
			end)
		end
	end
end

function SWEP:ThinkNPC()
	local ow = ENTITY.GetOwner(self)
	if ow:IsCurrentSchedule(SCHED_CHASE_ENEMY) then return end
	if ow:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then return end
	local self2 = GetTable(self)
	if not self2.Range then
		local _, t = self2.ChoosePrimaryAttack(self)
		if t and t.range then
			self2.Range = t.src:Length() + t.dir:Length()
		else
			self2.Range = 80
		end
	end
	local en = ow:GetEnemy()
	if IsValid(en) and en:GetPos():Distance(ENTITY.GetPos(self)) <= self2.Range and CurTime() > WEAPON.GetNextPrimaryFire(self) then
		self2.PrimaryAttack(self)
	else
		ENTITY.GetOwner(self):SetSchedule( SCHED_CHASE_ENEMY )
	end
end

function SWEP:Think2(...)
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end

	if (not ENTITY.GetOwner(self):KeyDown(IN_ATTACK)) and (not ENTITY.GetOwner(self):KeyDown(IN_ATTACK2)) then
		self2.SetComboCount(self, 0)
	end

	if self2.GetVP(self) and CurTime() > self2.GetVPTime(self) then
		self2.SetVP(self, false)
		self2.SetVPTime(self, -1)
		ENTITY.GetOwner(self):ViewPunch(Angle(self2.GetVPPitch(self), self2.GetVPYaw(self), self2.GetVPRoll(self)))
	end

	if self2.CanBlock then
		local stat = self2.GetStatus(self)

		if self2.GetBashImpulse(self) and TFA.Enum.ReadyStatus[stat] and not ENTITY.GetOwner(self):KeyDown(IN_USE) then
			self2.SetStatus(self, TFA.Enum.STATUS_BLOCKING, math.huge)

			if self2.BlockAnimation["in"] then
				self2.PlayAnimation(self, self2.BlockAnimation["in"])
			elseif self2.BlockAnimation["loop"] then
				self2.PlayAnimation(self, self2.BlockAnimation["loop"])
			end

			self2.BlockStart = CurTime()
		elseif stat == TFA.Enum.STATUS_BLOCKING and not self2.GetBashImpulse(self) then
			local _, tanim, ttype

			if self2.BlockAnimation["out"] then
				_, tanim, ttype = self2.PlayAnimation(self, self2.BlockAnimation["out"])
			else
				_, tanim, ttype = self2.ChooseIdleAnim(self)
			end

			self2.ScheduleStatus(self, TFA.Enum.STATUS_BLOCKING_END, self2.BlockFadeOut or (self2.GetActivityLength(self, tanim, false, ttype) - self2.BlockFadeOutEnd))
		elseif stat == TFA.Enum.STATUS_BLOCKING and CurTime() > self2.GetNextIdleAnim(self) then
			self2.ChooseIdleAnim(self)
		end
	end

	self2.StrikeThink(self)
	BaseClass.Think2(self, ...)
end

function SWEP:ProcessHoldType(...)
	local self2 = GetTable(self)
	if self2.GetStatus(self) == TFA.Enum.STATUS_BLOCKING then
		WEAPON.SetHoldType(self, self2.BlockHoldType or "magic")

		return self2.BlockHoldType or "magic"
	else
		return BaseClass.ProcessHoldType(self, ...)
	end
end

function SWEP:GetBlockStart()
	return self.BlockStart or -1
end

function SWEP:ChooseBlockAnimation()
	local self2 = GetTable(self)
	if self2.BlockAnimation["hit"] then
		self2.PlayAnimation(self, self2.BlockAnimation["hit"])
	elseif self2.BlockAnimation["in"] then
		self2.PlayAnimation(self, self2.BlockAnimation["in"])
	end
end

function SWEP:ChooseIdleAnim(...)
	local self2 = GetTable(self)
	if self2.CanBlock and self2.GetStatus(self) == TFA.Enum.STATUS_BLOCKING and self2.BlockAnimation["loop"] then
		return self2.PlayAnimation(self, self2.BlockAnimation["loop"])
	else
		return BaseClass.ChooseIdleAnim(self, ...)
	end
end

function SWEP:StrikeThink()
	local self2 = GetTable(self)
	if self2.GetSprinting(self) and not self2.GetStatL(self, "AllowSprintAttack", false) then
		self2.SetComboCount(self, 0)
		--return
	end

	if self2.IsSafety(self) then
		self2.SetComboCount(self, 0)

		return
	end

	if not IsFirstTimePredicted() then return end
	if self2.GetStatus(self) ~= TFA.Enum.STATUS_SHOOTING then return end
	if self2.up_hat then return end

	local ind = self2.GetMelAttackID(self) or 1
	local srctbl = ind >= 0 and "Primary" or "Secondary"
	local attackstbl = self2.GetStatL(self, srctbl .. ".Attacks")
	local attack = attackstbl[math.abs(ind)]

	if self2.AttackSoundTime ~= -1 and CurTime() > self2.AttackSoundTime then
		ENTITY.EmitSound(self, attack.snd)

		if ENTITY.GetOwner(self).Vox then
			ENTITY.GetOwner(self):Vox("bash", 4)
		end

		self2.AttackSoundTime = -1
	end

	if ENTITY.GetOwner(self).Vox and self2.VoxSoundTime ~= -1 and CurTime() > self2.VoxSoundTime - ENTITY.GetOwner(self):Ping() * 0.001 then
		if ENTITY.GetOwner(self).Vox then
			ENTITY.GetOwner(self):Vox("bash", 4)
		end

		self2.VoxSoundTime = -1
	end

	if CurTime() > self2.GetStatusEnd(self) then
		self2.DamageType = attack.dmgtype
		--Just attacked, so don't do it again
		self2.up_hat = true
		self2.SetStatus(self, TFA.Enum.STATUS_IDLE, math.huge)

		if self2.GetComboCount(self) > 0 then
			WEAPON.SetNextPrimaryFire(self, WEAPON.GetNextPrimaryFire(self) - (attack.combotime or 0))
			WEAPON.SetNextSecondaryFire(self, WEAPON.GetNextSecondaryFire(self) - (attack.combotime or 0))
		end

		self2.Strike(self, attack, self2.Precision)
	end
end

local function TraceHitFlesh(b)
	return b.MatType == MAT_FLESH or b.MatType == MAT_ALIENFLESH or (IsValid(b.Entity) and b.Entity.IsNPC and (b.Entity:IsNPC() or b.Entity:IsPlayer() or b.Entity:IsRagdoll()))
end

local cv_dmg_mult = GetConVar("sv_tfa_damage_multiplier")
local cv_dmg_mult_npc = GetConVar("sv_tfa_damage_multiplier_npc")
local cv_dmg_mult_min = GetConVar("sv_tfa_damage_mult_min")
local cv_dmg_mult_max = GetConVar("sv_tfa_damage_mult_max")

function SWEP:Strike(attk, precision)
	local hitWorld, hitNonWorld, hitFlesh, needsCB
	local distance, direction, maxhull
	local ow = ENTITY.GetOwner(self)
	if not IsValid(ow) then return end
	distance = attk.len
	direction = attk.dir
	maxhull = attk.hull
	eang = ow:EyeAngles()
	fwd = ow:EyeAngles():Forward()
	tr.start = ow:GetShootPos()
	scl = direction:Length() / precision / 2
	tr.maxs = Vector(scl, scl, scl)
	tr.mins = -tr.maxs
	tr.mask = MASK_SHOT
	tr.filter = {self, ow}

	hitWorld = false
	hitNonWorld = false
	hitFlesh = false

	if attk.callback then
		needsCB = true
	else
		needsCB = false
	end

	if maxhull then
		tr.maxs.x = math.min(tr.maxs.x, maxhull / 2)
		tr.maxs.y = math.min(tr.maxs.y, maxhull / 2)
		tr.maxs.z = math.min(tr.maxs.z, maxhull / 2)
		tr.mins = -tr.maxs
	end

	strikedir:Zero()
	strikedir:Add(direction.x * eang:Right())
	strikedir:Add(direction.y * eang:Forward())
	strikedir:Add(direction.z * eang:Up())
	local strikedirfull = strikedir * 1

	if ow:IsPlayer() and ow:IsAdmin() and GetConVarNumber("developer") > 0 then
		local spos, epos = tr.start + Vector(0, 0, -1) + fwd * distance / 2 - strikedirfull / 2, tr.start + Vector(0, 0, -1) + fwd * distance / 2 + strikedirfull / 2
		debugoverlay.Line(spos, epos, 5, Color(255, 0, 0))
		debugoverlay.Cross(spos, 8, 5, Color(0, 255, 0), true)
		debugoverlay.Cross(epos, 4, 5, Color(0, 255, 255), true)
	end

	if SERVER and not game.SinglePlayer() and ow:IsPlayer() then
		ow:LagCompensation(true)
	end

	local totalResults = {}
	for i = 1, precision do
		dirv = LerpVector((i - 0.5) / precision, -direction / 2, direction / 2)
		strikedir:Zero()
		strikedir:Add(dirv.x * eang:Right())
		strikedir:Add(dirv.y * eang:Forward())
		strikedir:Add(dirv.z * eang:Up())
		tr.endpos = tr.start + distance * fwd + strikedir
		traceres = util.TraceLine(tr)
		table.insert(totalResults, traceres)
	end

	if SERVER and not game.SinglePlayer() and ow:IsPlayer() then
		ow:LagCompensation(false)
	end

	local basedmg = attk.dmg

	local self2 = GetTable(self)
	local ind = self2.GetMelAttackID(self) or 1
	local srctbl = ind >= 0 and "Primary" or "Secondary"
	if not self2.GetStatL(self, srctbl .. ".SplitDamage") or not basedmg then
		basedmg = self2.GetStatL(self, srctbl .. ".Damage")
	end

	local dmg = basedmg * util.SharedRandom("TFA_Melee_RandomDamageMult" .. CurTime(), cv_dmg_mult_min:GetFloat(), cv_dmg_mult_max:GetFloat(), ENTITY.EntIndex(self))
	if ow:IsNPC() then
		dmg = dmg * cv_dmg_mult_npc:GetFloat()
	else
		dmg = dmg * cv_dmg_mult:GetFloat()
	end

	local forcevec = strikedirfull:GetNormalized() * (attk.force or basedmg / 4) * 128
	local damage = DamageInfo()
	damage:SetAttacker(ENTITY.GetOwner(self))
	damage:SetInflictor(self)
	damage:SetDamage(dmg)
	damage:SetDamageType(attk.dmgtype or DMG_SLASH)
	damage:SetDamageForce(forcevec)
	local fleshHits = 0

	--Handle flesh
	for _, v in ipairs(totalResults) do
		if v.Hit and IsValid(v.Entity) and TraceHitFlesh(v) and (not v.Entity.TFA_HasMeleeHit) then
			self2.ApplyDamage(self, v, damage, attk)
			self2.SmackEffect(self, v, damage)
			v.Entity.TFA_HasMeleeHit = true
			fleshHits = fleshHits + 1
			if fleshHits >= (attk.maxhits or 3) then break end

			if attk.hitflesh and not hitFlesh then
				self2.EmitSoundNet(self, attk.hitflesh)
			end

			if attk.callback and needsCB then
				attk.callback(attk, self, v)
				needsCB = false
			end

			hitFlesh = true
		end
		--debugoverlay.Sphere( v.HitPos, 5, 5, color_white )
	end

	--Handle non-world
	for _, v in ipairs(totalResults) do
		if v.Hit and (not TraceHitFlesh(v)) and (not v.Entity.TFA_HasMeleeHit) then
			self2.ApplyDamage(self, v, damage, attk)
			v.Entity.TFA_HasMeleeHit = true

			if not hitNonWorld then
				self2.SmackEffect(self, v, damage)

				if attk.hitworld and not hitFlesh then
					self2.EmitSoundNet(self, attk.hitworld)
				end

				if attk.callback and needsCB then
					attk.callback(attk, self, v)
					needsCB = false
				end

				self2.BurstDoor(self, v.Entity, damage)
				hitNonWorld = true
			end
		end
	end

	-- Handle world
	if not hitNonWorld and not hitFlesh then
		for _, v in ipairs(totalResults) do
			if v.Hit and v.HitWorld and not hitWorld then
				hitWorld = true

				if attk.hitworld then
					self2.EmitSoundNet(self, attk.hitworld)
				end

				self2.SmackEffect(self, v, damage)

				if attk.callback and needsCB then
					attk.callback(attk, self, v)
					needsCB = false
				end
			end
		end
	end

	--Handle empty + cleanup
	for _, v in ipairs(totalResults) do
		if needsCB then
			attk.callback(attk, self, v)
			needsCB = false
		end

		if IsValid(v.Entity) then
			v.Entity.TFA_HasMeleeHit = false
		end
	end

	if attk.kickback and (hitFlesh or hitNonWorld or hitWorld) then
		self2.SendViewModelAnim(self, attk.kickback)
	end
end

function SWEP:PlaySwing(act)
	self:SendViewModelAnim(act)

	return true, act
end

local lvec = Vector(0, 0, 0)
function SWEP:ChooseAttack(tblName)
	local self2 = GetTable(self)
	local attacks = self2.GetStatL(self, tblName .. ".Attacks")
	if not attacks or #attacks <= 0 then return -1 end

	local keys = table.GetKeys(attacks)
	table.RemoveByValue(keys, "BaseClass")
	if #keys <= 0 then return -1 end

	local ply = ENTITY.GetOwner(self)
	local isdir = self2.GetStatL(self, tblName .. ".Directional") and IsValid(ply) and ply:IsPlayer()
	local founddir = false
	local foundkeys = {}

	if isdir then
		lvec.x = 0
		lvec.y = 0

		if ply:KeyDown(IN_MOVERIGHT) then
			lvec.y = lvec.y - 1
		end

		if ply:KeyDown(IN_MOVELEFT) then
			lvec.y = lvec.y + 1
		end

		if ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_JUMP) then
			lvec.x = lvec.x + 1
		end

		if ply:KeyDown(IN_BACK) or ply:KeyDown(IN_DUCK) then
			lvec.x = lvec.x - 1
		end

		local targ = ""
		if lvec.y > 0.3 then
			targ = "L"
		elseif lvec.y < -0.3 then
			targ = "R"
		elseif lvec.x > 0.5 then
			targ = "F"
		elseif lvec.x < -0.1 then
			targ = "B"
		end

		for k, v in pairs(attacks) do
			if (not self2.GetSprinting(self) or v.spr) and v.direction and string.find(v.direction, targ) then
				founddir = true

				table.insert(foundkeys, k)
			end
		end
	end

	if not isdir or #foundkeys <= 0 or not founddir then
		for k, v in pairs(attacks) do
			if (not self2.GetSprinting(self) or v.spr) and v.dmg then
				table.insert(foundkeys, k)
			end
		end
	end

	if #foundkeys <= 0 then return 0 end
	local key = foundkeys[self2.SharedRandom(self, 1, #foundkeys, tblName .. "Attack")]
	if not key then return 0 end

	return key, attacks[key]
end

function SWEP:ChoosePrimaryAttack()
	return self:ChooseAttack("Primary")
end

function SWEP:ChooseSecondaryAttack()
	return self:ChooseAttack("Secondary")
end

function SWEP:PrimaryAttack()
	local ow = ENTITY.GetOwner(self)

	local self2 = GetTable(self)
	if IsValid(ow) and ow:IsNPC() then
		local _, attk = self2.ChoosePrimaryAttack(self)
		if not attk then return end
		local owv = ENTITY.GetOwner(self)

		timer.Simple(0.5, function()
			if IsValid(self) and IsValid(owv) and owv:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
				self:Strike(attk, 5)
			end
		end)

		WEAPON.SetNextPrimaryFire(self, CurTime() + attk["end"] or 1)
		WEAPON.SetNextSecondaryFire(self, WEAPON.GetNextPrimaryFire(self))

		timer.Simple(WEAPON.GetNextPrimaryFire(self) - CurTime(), function()
			if IsValid(owv) then
				owv:ClearSchedule()
			end
		end)

		ENTITY.GetOwner(self):SetSchedule(SCHED_MELEE_ATTACK1)
		return
	end

	if not self2.VMIV(self) then return end
	if CurTime() <= WEAPON.GetNextPrimaryFire(self) then return end
	if not self2.CanPrimaryAttack(self) then return end

	self2.PrePrimaryAttack(self)

	if hook.Run("TFA_PrimaryAttack", self) then return end

	local maxcombo = self2.GetStatL(self, "Primary.MaxCombo", 0)
	if maxcombo > 0 and self2.GetComboCount(self) >= maxcombo then return end

	local ind, attack = self2.ChoosePrimaryAttack(self)
	if not attack then return end

	--We have attack isolated, begin attack logic
	self2.PlaySwing(self, attack.act)

	if not attack.snd_delay or attack.snd_delay <= 0 then
		if IsFirstTimePredicted() then
			ENTITY.EmitSound(self, attack.snd)

			if ENTITY.GetOwner(self).Vox then
				ENTITY.GetOwner(self):Vox("bash", 4)
			end
		end

		ENTITY.GetOwner(self):ViewPunch(attack.viewpunch)
	elseif attack.snd_delay then
		if IsFirstTimePredicted() then
			self2.AttackSoundTime = CurTime() + attack.snd_delay / self2.GetAnimationRate(self, attack.act)
			self2.VoxSoundTime = CurTime() + attack.snd_delay / self2.GetAnimationRate(self, attack.act)
		end

		--[[
		timer.Simple(attack.snd_delay, function()
			if IsValid(self) and self:IsValid() and SERVER then
				self:EmitSound(attack.snd)

				if self:OwnerIsValid() and self:GetOwner().Vox then
					self:GetOwner():Vox("bash", 4)
				end
			end
		end)
		]]
		--
		self2.SetVP(self, true)
		self2.SetVPPitch(self, attack.viewpunch.p)
		self2.SetVPYaw(self, attack.viewpunch.y)
		self2.SetVPRoll(self, attack.viewpunch.r)
		self2.SetVPTime(self, CurTime() + attack.snd_delay / self2.GetAnimationRate(self, attack.act))
		ENTITY.GetOwner(self):ViewPunch(-Angle(attack.viewpunch.p / 2, attack.viewpunch.y / 2, attack.viewpunch.r / 2))
	end

	self2.up_hat = false
	self2.ScheduleStatus(self, TFA.Enum.STATUS_SHOOTING, attack.delay / self2.GetAnimationRate(self, attack.act))
	self2.SetMelAttackID(self, ind)
	WEAPON.SetNextPrimaryFire(self, CurTime() + attack["end"] / self2.GetAnimationRate(self, attack.act))
	WEAPON.SetNextSecondaryFire(self, WEAPON.GetNextPrimaryFire(self))
	ENTITY.GetOwner(self):SetAnimation(PLAYER_ATTACK1)
	self2.SetComboCount(self, self2.GetComboCount(self) + 1)

	self2.PostPrimaryAttack(self)
	hook.Run("TFA_PostPrimaryAttack", self)
end

function SWEP:SecondaryAttack()
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	if not self2.CanSecondaryAttack(self) then return end
	self2.PreSecondaryAttack(self)

	if hook.Run("TFA_SecondaryAttack", self) then return end

	local maxcombo = self2.GetStatL(self, "Secondary.MaxCombo", 0)
	if maxcombo > 0 and self2.GetComboCount(self) >= maxcombo then return end

	local ind, attack = self2.ChooseSecondaryAttack(self)
	if attack then
		ind = -ind
	elseif ind < 0 and self2.GetStatL(self, "Secondary.PrimaryFallback") then
		ind, attack = self2.ChoosePrimaryAttack(self)
	end
	if not attack then return end

	--We have attack isolated, begin attack logic
	self2.PlaySwing(self, attack.act)

	if not attack.snd_delay or attack.snd_delay <= 0 then
		if IsFirstTimePredicted() then
			ENTITY.EmitSound(self, attack.snd)

			if ENTITY.GetOwner(self).Vox then
				ENTITY.GetOwner(self):Vox("bash", 4)
			end
		end

		ENTITY.GetOwner(self):ViewPunch(attack.viewpunch)
	elseif attack.snd_delay then
		if IsFirstTimePredicted() then
			self2.AttackSoundTime = CurTime() + attack.snd_delay / self2.GetAnimationRate(self, attack.act)
			self2.VoxSoundTime = CurTime() + attack.snd_delay / self2.GetAnimationRate(self, attack.act)
		end

		--[[
		timer.Simple(attack.snd_delay, function()
			if IsValid(self) and self:IsValid() and SERVER then
				self:EmitSound(attack.snd)

				if self:OwnerIsValid() and self:GetOwner().Vox then
					self:GetOwner():Vox("bash", 4)
				end
			end
		end)
		]]
		--
		self2.SetVP(self, true)
		self2.SetVPPitch(self, attack.viewpunch.p)
		self2.SetVPYaw(self, attack.viewpunch.y)
		self2.SetVPRoll(self, attack.viewpunch.r)
		self2.SetVPTime(self, CurTime() + attack.snd_delay / self2.GetAnimationRate(self, attack.act))
		ENTITY.GetOwner(self):ViewPunch(-Angle(attack.viewpunch.p / 2, attack.viewpunch.y / 2, attack.viewpunch.r / 2))
	end

	self2.up_hat = false
	self2.ScheduleStatus(self, TFA.Enum.STATUS_SHOOTING, attack.delay / self2.GetAnimationRate(self, attack.act))
	self2.SetMelAttackID(self, ind)
	WEAPON.SetNextPrimaryFire(self, CurTime() + attack["end"] / self2.GetAnimationRate(self, attack.act))
	WEAPON.SetNextSecondaryFire(self, WEAPON.GetNextPrimaryFire(self))
	ENTITY.GetOwner(self):SetAnimation(PLAYER_ATTACK1)
	self2.SetComboCount(self, self2.GetComboCount(self) + 1)

	self2.PostSecondaryAttack(self)
	hook.Run("TFA_PostSecondaryAttack", self)
end

function SWEP:AltAttack()
	local self2 = GetTable(self)
	if self2.CanBlock then
		if self2.GetStatL(self, "Secondary.CanBash") and self2.CanBlock and ENTITY.GetOwner(self):KeyDown(IN_USE) then
			BaseClass.AltAttack(self)

			return
		end
	else
		if not self2.VMIV(self) then return end
		if not TFA.Enum.ReadyStatus[self2.GetStatus(self)] then return end
		if not self2.GetStatL(self, "Secondary.CanBash") then return end
		if self2.IsSafety(self) then return end

		return BaseClass.AltAttack(self)
	end
end

function SWEP:Reload(released, ovr, ...)
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	if ovr then return BaseClass.Reload(self, released, ...) end

	if ENTITY.GetOwner(self).GetInfoNum and ENTITY.GetOwner(self):GetInfoNum("cl_tfa_keys_inspect", 0) > 0 then
		return
	end

	if (self2.SequenceEnabled[ACT_VM_FIDGET] or self2.InspectionActions) and self2.GetStatus(self) == TFA.Enum.STATUS_IDLE then
		local _, tanim, ttype = self2.ChooseInspectAnim(self)
		self2.ScheduleStatus(self, TFA.Enum.STATUS_FIDGET, self2.GetActivityLength(self, tanim, false, ttype))
	end
end

function SWEP:CycleSafety()
end

TFA.FillMissingMetaValues(SWEP)

