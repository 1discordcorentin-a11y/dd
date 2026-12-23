-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/tfa_nmrimelee_base/shared.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

DEFINE_BASECLASS("tfa_bash_base")

SWEP.Type = "Melee"

SWEP.LuaShellEject = false

SWEP.Primary.Blunt = false
SWEP.Primary.Damage = 60
SWEP.Primary.Reach = 75
SWEP.Primary.RPM = 60
SWEP.Primary.SoundDelay = 0.2
SWEP.Primary.Delay = 0.35
SWEP.Primary.Window = 0.3

SWEP.Secondary.Blunt = false
SWEP.Secondary.RPM = 45 -- Delay = 60/RPM, this is only AFTER you release your heavy attack
SWEP.Secondary.Damage = 120
SWEP.Secondary.Reach = 70
SWEP.Secondary.SoundDelay = 0.05
SWEP.Secondary.Delay = 0.25

SWEP.Secondary.BashDamage = 25
SWEP.Secondary.BashDelay = 0.2
SWEP.Secondary.BashLength = 65
SWEP.Secondary.BashDamageType = DMG_CLUB

SWEP.DisableChambering = true
SWEP.Primary.Motorized = false
SWEP.Primary.Motorized_ToggleBuffer = 0.1 --Blend time to idle when toggling
SWEP.Primary.Motorized_ToggleTime = 1.5 --Time until we turn on/off, independent of the above
SWEP.Primary.Motorized_IdleSound = Sound("Weapon_Chainsaw.IdleLoop") --Idle sound, when on
SWEP.Primary.Motorized_SawSound = Sound("Weapon_Chainsaw.SawLoop") --Rev sound, when on
SWEP.Primary.Motorized_AmmoConsumption_Idle = 100/120 --Ammo units to consume while idle
SWEP.Primary.Motorized_AmmoConsumption_Saw = 100/15 --Ammo units to consume while sawing
SWEP.Primary.Motorized_RPM = 600
SWEP.Primary.Motorized_Damage = 100 --DPS
SWEP.Primary.Motorized_Reach = 60 --DPS

SWEP.Slot = 0
SWEP.DrawCrosshair = false

SWEP.AnimSequences = {
	attack_quick = "Attack_Quick",
	--attack_quick2 = "Attack_Quick2",
	charge_begin = "Attack_Charge_Begin",
	charge_loop = "Attack_Charge_Idle",
	charge_end = "Attack_Charge_End",
	turn_on = "TurnOn",
	turn_off = "TurnOff",
	idle_on = "IdleOn",
	attack_enter = "Idle_To_Attack",
	attack_loop = "Attack_On",
	attack_exit = "Attack_To_Idle"
}

SWEP.Primary.Ammo = ""
SWEP.Primary.ClipSize = -1
SWEP.Primary.Sound = Sound("Weapon_Melee.FireaxeLight")
SWEP.Primary.HitSound_Flesh = {
	sharp = "Weapon_Melee_Sharp.Impact_Light",
	blunt = "Weapon_Melee_Blunt.Impact_Light"
}
SWEP.Primary.HitSound = {
	sharp = {
		[MAT_CONCRETE] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_DIRT] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_GRASS] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SNOW] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SAND] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_METAL] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_VENT] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_CLIP] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_COMPUTER] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_WOOD] = Sound("Weapon_Melee.Impact_Wood"),
		[MAT_WARPSHIELD] = "",
		[MAT_DEFAULT] = ""
	},
	blunt = {
		[MAT_CONCRETE] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_DIRT] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_GRASS] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SNOW] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SAND] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_METAL] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_VENT] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_CLIP] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_COMPUTER] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_WOOD] = Sound("Weapon_Melee.Impact_Wood"),
		[MAT_WARPSHIELD] = "",
		[MAT_DEFAULT] = ""
	}
}

SWEP.Secondary.Sound = Sound("Weapon_Melee.FireaxeHeavy")
SWEP.Secondary.HitSound_Flesh = {
	sharp = "Weapon_Melee_Sharp.Impact_Heavy",
	blunt = "Weapon_Melee_Blunt.Impact_Heavy"
}
SWEP.Secondary.HitSound = {
	sharp = {
		[MAT_CONCRETE] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_DIRT] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_GRASS] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SNOW] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SAND] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_METAL] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_VENT] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_CLIP] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_COMPUTER] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_WOOD] = Sound("Weapon_Melee.Impact_Wood"),
		[MAT_WARPSHIELD] = "",
		[MAT_DEFAULT] = ""
	},
	blunt = {
		[MAT_CONCRETE] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_DIRT] = Sound("Weapon_Melee.Impact_Concrete"),
		[MAT_GRASS] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SNOW] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_SAND] = Sound("Weapon_Melee.Impact_Generic"),
		[MAT_METAL] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_VENT] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_CLIP] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_COMPUTER] = Sound("Weapon_Melee.Impact_Metal"),
		[MAT_WOOD] = Sound("Weapon_Melee.Impact_Wood"),
		[MAT_WARPSHIELD] = "",
		[MAT_DEFAULT] = ""
	}
}


SWEP.InspectPos = Vector(4.84, 1.424, -3.131)
SWEP.InspectAng = Vector(17.086, 3.938, 14.836)

SWEP.IronSightsPos = Vector()
SWEP.IronSightsAng = Vector()

SWEP.Secondary.IronFOV = 90

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, Hybrid = stop mdl animation, Lua = hybrid but continue idle
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, Hybrid = ani + lua, Lua = lua only
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH

SWEP.RunSightsPos = Vector(0,0,0)
SWEP.RunSightsAng = Vector(0,0,0)

SWEP.data = {}
SWEP.data.ironsights = 0

SWEP.IsKnife = true

DEFINE_BASECLASS("tfa_bash_base")

SWEP.TFA_NMRIH_MELEE = true

SWEP.UseHands = true



SWEP.NextSwingSoundTime = -1
SWEP.NextSwingTime = -1

local stat

function SWEP:Deploy()
	BaseClass.Deploy(self)
	if not self:OwnerIsValid() then return true end
	self.Owner.LastNMRIMSwing = nil
	self.Owner.HasTFANMRIMSwing = false
	return true
end

function SWEP:Holster( ... )
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return true end
	self.Owner.LastNMRIMSwing = nil
	self.Owner.HasTFANMRIMSwing = false
	ENTITY.StopSound(self,  self2.Primary.Motorized_SawSound )
	ENTITY.StopSound(self,  self2.Primary.Motorized_IdleSound )
	return BaseClass.Holster( self, ... )
end

local IdleStatus = {
	[ TFA.GetStatus("NMRIH_MELEE_CHARGE_LOOP") ] = true,
	[ TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP") ] = true,
	[ TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") ] = true
}

local OnStatus = {
	[ TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP") ] = true,
	[ TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") ] = true
}

local TYPE_PRIMARY = 0
local TYPE_SECONDARY = 1
local TYPE_MOTORIZED = 2

SWEP.AmmoDrainDelta = 0

function SWEP:Think2()
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end
	stat = self2.GetStatus(self)
	if self2.Primary.Motorized then
		--[[
		if stat == TFA.GetStatus("bashing") and self.GetBashing and self:GetBashing() and CurTime() >= self:GetStatusEnd() and self.reqon then
			stat = TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP")
			self:SetStatus( stat )
			self:SetStatusEnd( math.huge )
			self:ChooseIdleAnim()
			self:PlayIdleSound( false )
			self:CompleteReload()
		end
		]]--
		if OnStatus[stat] then
			if SERVER then
				self2.AmmoDrainDelta = self2.AmmoDrainDelta + ( self.Owner:KeyDown(IN_ATTACK) and self2.Primary.Motorized_AmmoConsumption_Saw or self2.Primary.Motorized_AmmoConsumption_Idle ) * TFA.FrameTime()
				while self2.AmmoDrainDelta > 0 do
					self2.AmmoDrainDelta = self2.AmmoDrainDelta - 1
					self2.TakePrimaryAmmo(self, 1)
				end
			end
			if WEAPON.Clip1(self) <= 0 then
				self2.TurnOff(self)
			elseif stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") and CurTime() > WEAPON.GetNextPrimaryFire(self) then
				local ft = 60 / self2.Primary.Motorized_RPM
				self2.HitThing(self,  self2.Primary.Motorized_Damage * ft, self2.Primary.Motorized_Damage * 0.2 * ft, self2.Primary.Motorized_Reach, false, TYPE_MOTORIZED )
				WEAPON.SetNextPrimaryFire(self,  CurTime() + ft )
			end
		end
		if stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_START") and CurTime() > self2.GetStatusEnd(self) then
			stat = TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP")
			self2.SetStatus(self,  stat )
			self2.SetStatusEnd(self,  math.huge )
			self2.ChooseIdleAnim(self)
			self2.PlayIdleSound(self,  false )
			self2.CompleteReload(self)
		elseif stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP") and self.Owner:KeyDown(IN_ATTACK) then
			stat = TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK")
			self2.SetStatus(self,  stat )
			self2.SetStatusEnd(self,  math.huge )
			self2.SendViewModelSeq(self, self2.AnimSequences.attack_enter)
			ENTITY.StopSound(self, self2.Primary.Motorized_IdleSound)
			self2.HasPlayedSound[ "idle" ] = false
		elseif stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") and not self.Owner:KeyDown(IN_ATTACK) then
			stat = TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP")
			self2.SetStatus(self,  stat )
			self2.SetStatusEnd(self,  math.huge )
			self2.SendViewModelSeq(self, self2.AnimSequences.attack_exit)
			ENTITY.StopSound(self, self2.Primary.Motorized_SawSound)
			self2.HasPlayedSound[ "saw" ] = false
		end
	end
	if stat == TFA.GetStatus("NMRIH_MELEE_CHARGE_START") and CurTime() > self2.GetStatusEnd(self) then
		stat = TFA.GetStatus("NMRIH_MELEE_CHARGE_LOOP")
		self2.SetStatus(self,  stat )
		self2.SetStatusEnd(self,  math.huge )
		self2.ChooseIdleAnim(self)
	end
	if stat == TFA.GetStatus("NMRIH_MELEE_CHARGE_LOOP") and not self.Owner:KeyDown(IN_ATTACK) then
		stat = TFA.GetStatus("NMRIH_MELEE_CHARGE_END")
		self2.SwingThirdPerson(self)
		self2.SendViewModelSeq(self, self2.AnimSequences.charge_end)
		self2.SetStatus(self,  stat )
		self2.SetStatusEnd(self,  CurTime() + self2.OwnerViewModel:SequenceDuration() - 0.3 )
		self.Owner.HasTFANMRIMSwing = false
		self.Owner.LastNMRIMSwing = nil
	end
	BaseClass.Think2(self)
	if game.SinglePlayer() and CLIENT then return end
	self2.HandleDelayedAttack(self,  stat )
	if IdleStatus[stat] and CurTime() > self2.GetNextIdleAnim(self) then
		self2.ChooseIdleAnim(self)
	end
end

function SWEP:Reload()
	local self2 = GetTable(self)
	if not self2.Primary.Motorized then return end
	if not self.Owner:KeyPressed(IN_RELOAD) then return end
	stat = self2.GetStatus(self)
	if stat == TFA.GetStatus("IDLE") and ( WEAPON.Clip1(self) > 0 or self2.Ammo1(self) > 0 ) then
		self2.reqon = true
		self2.SendViewModelSeq(self, self2.AnimSequences.turn_on)
		self2.SetStatus(self,  TFA.GetStatus("NMRIH_MELEE_MOTOR_START") )
		self2.SetStatusEnd(self,  CurTime() + self2.OwnerViewModel:SequenceDuration() - 0.1 )
	elseif stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP") then
		self2.TurnOff(self)
	end
end

function SWEP:TurnOff()
	local self2 = GetTable(self)
	self2.SendViewModelSeq(self, self2.AnimSequences.turn_off)
	self2.SetStatus(self,  TFA.GetStatus("NMRIH_MELEE_MOTOR_END") )
	self2.SetStatusEnd(self,  CurTime() + self2.OwnerViewModel:SequenceDuration() - 0.1 )
	ENTITY.StopSound(self,  self2.Primary.Motorized_SawSound )
	ENTITY.StopSound(self,  self2.Primary.Motorized_IdleSound )
	self2.reqon = false
end

SWEP.wassw_old = false
SWEP.wassw_hard_old = false

function SWEP:HandleDelayedAttack( statv )
	stat = statv
	local self2 = GetTable(self)
	if stat == TFA.GetStatus("NMRIH_MELEE_SWING") then
		if self2.wassw_old == false then
			self2.NextSwingTime = CurTime() + self2.Primary.Delay
			self2.NextSwingSoundTime = CurTime() + self2.Primary.SoundDelay
		end
		if self2.NextSwingTime > 0 and CurTime() > self2.NextSwingTime then
			self2.HitThing(self,  self2.Primary.Damage, self2.Primary.Damage * 0.2, self2.Primary.Reach, self2.Primary.Blunt, TYPE_PRIMARY )
			self2.NextSwingTime = -1
		end
		if self2.NextSwingSoundTime > 0 and CurTime() > self2.NextSwingSoundTime then
			ENTITY.EmitSound(self, self2.Primary.Sound)
			self2.NextSwingSoundTime = -1
		end
		self2.wassw_old = true
	else
		self2.wassw_old = false
	end


	if stat == TFA.GetStatus("NMRIH_MELEE_CHARGE_END") then
		if self2.wassw_hard_old == false then
			self2.NextSwingTime_Hard = CurTime() + self2.Secondary.Delay
			self2.NextSwingSoundTime_Hard = CurTime() + self2.Secondary.SoundDelay
		end
		if self2.NextSwingTime_Hard > 0 and CurTime() > self2.NextSwingTime_Hard then
			self2.HitThing(self,  self2.Secondary.Damage, self2.Secondary.Damage * 0.2, self2.Secondary.Reach, self2.Secondary.Blunt, TYPE_SECONDARY )
			self2.NextSwingTime_Hard = -1
		end
		if self2.NextSwingSoundTime_Hard > 0 and CurTime() > self2.NextSwingSoundTime_Hard then
			ENTITY.EmitSound(self, self2.Secondary.Sound)

			if self.Owner.Vox then
				self.Owner:Vox("bash", 4)
			end

			self2.NextSwingSoundTime_Hard = -1
		end
		self2.wassw_hard_old = true
	else
		self2.wassw_hard_old = false
	end
end

function SWEP:PrimaryAttack( release, docharge )
	local self2 = GetTable(self)
	self2.VMIV(self)
	if release then
		if not docharge then
			self2.Swing(self)
		else
			self2.StartCharge(self)
		end
	end
end

function SWEP:Swing()
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	-- SUNSET 22/12/2026 : meme tirage chez le serveur et chez le joueur, sans toucher au hasard de TOUT le serveur (avant :
	-- math.randomseed avec l'heure du serveur : casino, drops... redevenaient previsibles a chaque coup de batte)
	if self2.AnimSequences.attack_quick2 and util.SharedRandom("SunsetCoupBatte", 0, 1) < 0.5 then
		self2.SendViewModelSeq(self, self2.AnimSequences.attack_quick2)
	else
		self2.SendViewModelSeq(self, self2.AnimSequences.attack_quick)
	end
	self2.SwingThirdPerson(self)
	self2.SetStatus(self,  TFA.GetStatus("NMRIH_MELEE_SWING") )
	self2.SetStatusEnd(self,  CurTime() + 60 / self2.Primary.RPM )
	self2.NeedsHit = true
end

function SWEP:StartCharge()
	local self2 = GetTable(self)
	self2.SendViewModelSeq(self, self2.AnimSequences.charge_begin)
	self2.SetStatus(self,  TFA.GetStatus("NMRIH_MELEE_CHARGE_START") )
	self2.SetStatusEnd(self,  CurTime() + self2.OwnerViewModel:SequenceDuration() - 0.1 )
end

local pos,ang,hull
hull = {}

function SWEP:HitThing( damage, force, reach, blunt, sndtype )
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end
	pos = self.Owner:GetShootPos()
	ang = self.Owner:GetAimVector()

	local secondary = false
	if sndtype == TYPE_SECONDARY then
		secondary = true
	end

	self.Owner:LagCompensation(true)

	hull.start = pos
	hull.endpos = pos + (ang * reach)
	hull.filter = self.Owner
	hull.mins = Vector(-5, -5, 0)
	hull.maxs = Vector(5, 5, 5)
	local slashtrace = util.TraceHull(hull)

	self.Owner:LagCompensation(false)

	if slashtrace.Hit then
		if slashtrace.Entity == nil then return end

		if game.GetTimeScale() > 0.99 then
			local srctbl = secondary and self2.Secondary or self2.Primary
			if sndtype == TYPE_MOTORIZED then srctbl = nil end
			self.Owner:FireBullets({
				Attacker = self.Owner,
				Inflictor = self,
				Damage = damage,
				Force = force,
				Distance = reach + 10,
				HullSize = 12.5,
				Tracer = 0,
				Src = self.Owner:GetShootPos(),
				Dir = slashtrace.Normal,
				Callback = function(a, b, c)
					if c then
						if sndtype == TYPE_MOTORIZED then
							c:SetDamageType( bit.bor( DMG_SLASH,DMG_ALWAYSGIB) )
						else
							c:SetDamageType( blunt and DMG_CLUB or DMG_SLASH )
						end
					end
					if srctbl then
						if b.MatType == MAT_FLESH or b.MatType == MAT_ALIENFLESH then
							self:EmitSound( srctbl.HitSound_Flesh["sharp"] or srctbl.HitSound_Flesh["blunt"] )
						else
							local sndtbl = srctbl.HitSound[ blunt and "blunt" or "sharp" ]
							local snd = sndtbl[ b.MatType ] or sndtbl[ MAT_DIRT ]
							self:EmitSound( snd )
						end
					end
				end
			})
		else
			local dmg = DamageInfo()
			dmg:SetAttacker(self.Owner)
			dmg:SetInflictor(self)
			dmg:SetDamagePosition(self.Owner:GetShootPos())
			dmg:SetDamageForce(self.Owner:GetAimVector() * (damage * 0.25))
			dmg:SetDamage(damage)
			if sndtype == TYPE_MOTORIZED then
				dmg:SetDamageType( bit.bor( DMG_SLASH,DMG_ALWAYSGIB) )
			else
				dmg:SetDamageType( blunt and DMG_CLUB or DMG_SLASH )
			end
			slashtrace.Entity:TakeDamageInfo(dmg)
		end

		targ = slashtrace.Entity

		local srctbl = secondary and self2.Secondary or self2.Primary
		if sndtype == TYPE_MOTORIZED then sndtbl = nil end
		if srctbl and game.GetTimeScale() < 0.99 then
			if slashtrace.MatType == MAT_FLESH or slashtrace.MatType == MAT_ALIENFLESH then
				ENTITY.EmitSound(self,  srctbl.HitSound_Flesh["sharp"] or srctbl.HitSound_Flesh["blunt"] )
			else
				local sndtbl = srctbl.HitSound[ blunt and "blunt" or "sharp" ]
				local snd = sndtbl[ slashtrace.MatType ] or sndtbl[ MAT_DIRT ]
				ENTITY.EmitSound(self,  snd )
			end
		end
	end
end

function SWEP:ChooseIdleAnim()
	local self2 = GetTable(self)
	stat = self2.GetStatus(self)
	if self2.Primary.Motorized then
		if stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_LOOP") then
			self2.SendViewModelSeq(self, self2.AnimSequences.idle_on)
			self2.PlayIdleSound(self,  false )
		elseif stat == TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") then
			self2.SendViewModelSeq(self, self2.AnimSequences.attack_loop)
			self2.PlayIdleSound(self,  true )
		end
		return
	end
	if stat == TFA.GetStatus("NMRIH_MELEE_CHARGE_LOOP") then
		self2.SendViewModelSeq(self, self2.AnimSequences.charge_loop)
	else
		BaseClass.ChooseIdleAnim(self)
	end
end

SWEP.HasPlayedSound = {
	["idle"] = false,
	["saw"] = false
}

function SWEP:PlayIdleSound( sawing )
	if game.SinglePlayer() and CLIENT then return end
	local sndid = sawing and "saw" or "idle"
	local self2 = GetTable(self)
	if sawing and self2.HasPlayedSound[ "idle" ] then
		ENTITY.StopSound(self, self2.Primary.Motorized_IdleSound)
		self2.HasPlayedSound[ "idle" ] = false
	elseif self2.HasPlayedSound[ "saw" ] and not sawing then
		ENTITY.StopSound(self, self2.Primary.Motorized_SawSound)
		self2.HasPlayedSound[ "saw" ] = false
	end
	if not self2.HasPlayedSound[ sndid ] then
		self2.HasPlayedSound[ sndid ] = true
		ENTITY.EmitSound(self,  sawing and self2.Primary.Motorized_SawSound or self2.Primary.Motorized_IdleSound)
	end
end

function SWEP:DoImpactEffect(tr, dmgtype)
	if not IsValid(self) then return end
	local self2 = GetTable(self)
	stat = self2.GetStatus(self)
	if stat == TFA.GetStatus("NMRIH_MELEE_SWING")  then
		dmgtype = self2.Primary.Blunt and DMG_CLUB or DMG_SLASH
	elseif stat == TFA.GetStatus("NMRIH_MELEE_CHARGE_END")  then
		dmgtype = self2.Secondary.Blunt and DMG_CLUB or DMG_SLASH
	elseif self2.Primary.Motorized and not ( self2.GetBashing and self2.GetBashing(self) ) then
		dmgtype = DMG_SLASH
	end
	if tr.MatType ~= MAT_FLESH and tr.MatType ~= MAT_ALIENFLESH then
		self2.ImpactEffectFunc(self,  tr.HitPos, tr.HitNormal, tr.MatType )
		if tr.HitSky then return true end
		if bit.band(dmgtype,DMG_SLASH) == DMG_SLASH then
			util.Decal("ManhackCut", tr.HitPos + tr.HitNormal * 4, tr.HitPos - tr.HitNormal)
			return true
		else
			return false
		end
	end
	return false
end

function SWEP:SwingThirdPerson()
	local self2 = GetTable(self)
	if self2.HoldType == "melee" or self2.HoldType == "melee2" then
		self.Owner:SetAnimation(PLAYER_ATTACK1)
	else
		self.Owner:AnimRestartGesture(0, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true)
	end
end

function SWEP:ProcessHoldType( ... )
	local self2 = GetTable(self)
	if self2.Primary.Motorized and self2.GetStatus(self) == TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") then
		WEAPON.SetHoldType(self,  "ar2" )
	else
		BaseClass.ProcessHoldType(self, ...)
	end
end

function SWEP:AltAttack()
	return BaseClass.AltAttack(self)
end

local l_CT = CurTime

function SWEP:AltAttack()
	BaseClass.AltAttack(self)
end
