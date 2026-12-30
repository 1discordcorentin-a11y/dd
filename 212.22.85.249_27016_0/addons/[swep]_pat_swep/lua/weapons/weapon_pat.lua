-- oink.industries
-- lua source: addons/[swep]_pat_swep/lua/weapons/weapon_pat.lua
AddCSLuaFile()

SWEP.PrintName = "Pat SWEP"
SWEP.Author = "Don Juan"
SWEP.Purpose   = "Find someone you want to pet!~"

SWEP.Slot    = 0
SWEP.SlotPos = 5

SWEP.Spawnable = true

SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false

SWEP.ViewModel    = Model("models/weapons/pat/c_pat.mdl")
SWEP.WorldModel   = ""
SWEP.ViewModelFOV = 80
SWEP.UseHands     = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = true
SWEP.Secondary.Ammo        = "none"

sound.Add {
	name = "Weapon.Pat",
	channel = CHAN_VOICE,
	volume = 2.5,
	sound = {
		"vo/pat1.wav",
		"vo/pat2.wav",
		"vo/pat3.wav",
		"vo/pat4.wav",
		"vo/pat5.wav",
		"vo/pat6.wav"
	},
	pitch = { 94, 106 }
}

sound.Add {
	name = "Weapon.KnuckleCrack",
	channel = CHAN_VOICE,
	volume = 0.5,
	sound = "physics/knuckle_crack.wav",
	pitch = { 104, 106 }
}

SWEP.ActInfo = {
	[ACT_VM_DRAW] = {
		sound  = Sound("Weapon.KnuckleCrack"),
		length = 0.8
	},
	[ACT_VM_PRIMARYATTACK] = {
		sound  = Sound("Weapon.Pat"),
		length = 1.2
	}
}

SWEP.PatDistance = 48
SWEP.PatTime     = 0.30
SWEP.NextPatTime = 0.68
SWEP.PatDepth    = 0.2
SWEP.PatDamping  = 0.14

SWEP.PatViewDistance = 0
SWEP.PatFOVDecrease  = 0.3
SWEP.CameraViewMult   = 1

SWEP.AnimEaseIn  = 0.2
SWEP.AnimEaseOut = 0.8

SWEP.PatOrigin = Vector(0, -15, 4)
SWEP.PatAngles = Angle(-8, 0, 0)

local PAT_HULL = Vector(8, 8, 8)

local sv_patdamage

if SERVER then
	sv_patdamage = GetConVar("sv_patdamage")

	if not sv_patdamage then
		sv_patdamage = CreateConVar("sv_patdamage", "-10", FCVAR_ARCHIVE, "Damage dealt by the Pating SWEP. Negative values heal.")
	end
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:EmitSoundX(...)
	if SERVER or ( CLIENT and IsFirstTimePredicted() ) then
		return self:EmitSound(...)
	end
end

function SWEP:PlayActivity(act)
	self:SendWeaponAnim(act)

	local info = self.ActInfo[act]
	if not info then
		return false
	end

	if info.length then
		local nextAct = CurTime() + info.length
		self:SetNextPrimaryFire(nextAct)
	end

	if info.sound then
		self._lastSound = info.sound
		self:EmitSoundX(info.sound)
	end

	self:UpdateNextIdle()
end

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "NextPat")
	self:NetworkVar("Float", 1, "NextIdle")

	self:NetworkVar("Entity", 0, "PatVictim")
end

function SWEP:UpdateNextIdle()
	local vm = self.Owner:GetViewModel()
	self:SetNextIdle(CurTime() + (vm:SequenceDuration() / vm:GetPlaybackRate()))
end

local function IsLookingAt(ent, pos)
	if isentity(pos) then
		pos = pos:EyePos()
	end
	local diff = pos - ent:EyePos()
	return ent:EyeAngles():Forward():Dot(diff) / diff:Length() >= 0.25
end

local function GetPatDistance(pater, victim)
	local EP = pater:EyePos()
	EP:Sub(victim:EyePos())
	return EP:Length()
end

function SWEP:CanPat(victim)
	if not IsValid(victim) then
		return false
	end

	local friendEnt = victim:IsNPC()
	if not (friendEnt or victim:IsPlayer()) then
		return false
	end

	if not IsLookingAt(victim, self.Owner) then
		return false
	elseif GetPatDistance(self.Owner, victim) > self.PatDistance then
		return false
	end

	return true
end

function SWEP:PrimaryAttack()
	local CT = CurTime()

	local pos = self.Owner:GetShootPos()
	local dir = self.Owner:GetAimVector()

	dir:Mul(self.PatDistance)

	local tr = util.TraceLine({
		start = pos,
		endpos = pos + dir,
		filter = self.Owner,
		mask = MASK_SHOT_HULL
	})

	if not IsValid(tr.Entity) then
		tr = util.TraceHull({
			start = pos,
			endpos = pos + dir,
			filter = self.Owner,
			mins = PAT_HULL * -1,
			maxs = PAT_HULL *  1,
			mask = MASK_SHOT_HULL
		})
	end

	if not self:CanPat(tr.Entity) then
		return
	end

	self:SetPatVictim(tr.Entity)
	self:SetNextPat(CT + self.PatTime)

	self:PlayActivity(ACT_VM_PRIMARYATTACK)
	self:SetHoldType("fist")
end

function SWEP:Pat()
	local victim = self:GetPatVictim()
	if not IsValid(victim) then
		return
	end

	if SERVER then
		local dmg = sv_patdamage and sv_patdamage:GetInt() or 0
		if dmg > 0 then
			local dmginfo = DamageInfo()
			dmginfo:SetDamage(dmg)
			victim:TakeDamageInfo(dmginfo)
		elseif dmg < 0 then
			local hpadd = math.min(victim:Health() - dmg, victim:GetMaxHealth())
			victim:SetHealth(hpadd)
		end
	end

	self:SetHoldType("normal")
end

function SWEP:AbortPat()
	self:SetNextPat(0)
	self:SetPatVictim(nil)

	if self._lastSound then
		self:StopSound(self._lastSound)
	end

	self:PlayActivity(ACT_VM_IDLE)
end

function SWEP:SecondaryAttack()

end

function SWEP:OnDrop()
	self:Remove()
end

function SWEP:Deploy()
	self:PlayActivity(ACT_VM_DRAW)

	if CLIENT then
		local vm = self.Owner:GetViewModel()
		vm:SetPoseParameter("idle_pose", 0)
	end

	return true
end

function SWEP:GetPatInfo()
	local pat = self:GetNextPrimaryFire() > CurTime()
	if pat then
		return true, self:GetPatVictim()
	end
	return false, nil
end

function SWEP:Holster()
	return not self:GetPatInfo()
end

function SWEP:Think()
	local vm = self.Owner:GetViewModel()
	local CT = CurTime()
	local FT = FrameTime()

	local idleTime = self:GetNextIdle()

	if idleTime > 0 and CT > idleTime then
		vm:SendViewModelMatchingSequence(vm:LookupSequence("idle"))
		self:UpdateNextIdle()
	end

	local nextPatTime = self:GetNextPat()
	if nextPatTime > 0 and CT > nextPatTime then
		self:Pat()
		self:SetNextPat(0)
	end

	local pating = self:GetNextPrimaryFire() > CT
	local victim  = self:GetPatVictim()

	if IsValid(victim) and ( not pating or not self:CanPat(victim) ) then
		self:AbortPat()
		pating = false
	elseif not IsValid(victim) then
		pating = false
	end

	if CLIENT then
		if self.PatDamping <= 0 then
			self._patMult = pating and 1 or 0
		else
			self._patMult = Lerp(FT * (1 / self.PatDamping), self._patMult, pating and 1 or 0)
		end
		self.PatMult = math.EaseInOut(self._patMult, self.AnimEaseIn, self.AnimEaseOut)
		if IsValid(victim) and self:ShouldAnimatePat() then
			self.lastPatVictim = victim
		elseif not self:ShouldAnimatePat() then
			self.lastPatVictim = nil
		end
	end
end

if CLIENT then
	local _vec = Vector(0, 0, 0)
	local _ang = Angle(0, 0, 0)

	SWEP._patMult = 0
	SWEP.PatMult = 0
	SWEP.VMOrigin = Vector(0, 0, 0)

	local npc_attachment_lookup = {
		{ attachment = "mouth",                origin = Vector(0, 0, 0),  angles = Angle(0, 0, 0) },
		{ attachment = "anim_attachment_head", origin = Vector(0, 8, 0),  angles = Angle(-90, 0, -90) },
		{ attachment = "eyes",                 origin = Vector(0, 0, -2), angles = Angle(0, 0, 0) }
	}

	local found_bones = {}

	local function FindHeadBone(ent)
		local name = ent:GetClass()
		if isnumber(found_bones[name]) then
			return found_bones[name]
		elseif found_bones[name] == false then
			return nil
		end
		for i = 0, ent:GetBoneCount() - 1 do
			local boneName = ent:GetBoneName(i)
			if boneName and boneName:lower():match("head") then
				found_bones[name] = i
				return i
			end
		end
		found_bones[name] = false
	end

	function SWEP:GetPatPos()
		local victim = self.lastPatVictim
		local EP, EA = self.Owner:EyePos(), self.Owner:EyeAngles()

		if IsValid(victim) and self:ShouldAnimatePat() then
			local attID, pos, ang
			local pos, ang

			for i = 1, #npc_attachment_lookup do
				local tbl = npc_attachment_lookup[i]
				attID = victim:LookupAttachment(tbl.attachment)
				if attID and attID >= 0 then
					local att = victim:GetAttachment(attID)
					if att then
						pos, ang  = att.Pos, att.Ang

						ang:RotateAroundAxis( ang:Right(),   tbl.angles.p )
						ang:RotateAroundAxis( ang:Up(),      tbl.angles.y )
						ang:RotateAroundAxis( ang:Forward(), tbl.angles.r )

						pos = pos + ( tbl.origin.x ) * ang:Right()
						pos = pos + ( tbl.origin.y ) * ang:Forward()
						pos = pos + ( tbl.origin.z ) * ang:Up()
						break
					end
				end
			end

			if not pos or not ang then
				local boneID = FindHeadBone(victim)

				if boneID then
					pos = victim:GetBonePosition(boneID)
				else
					pos = victim:EyePos() - Vector(0, 0, 8)
				end

				ang = ( EP - pos ):Angle()
			end

			ang:RotateAroundAxis(ang:Up(), 180)

			pos = pos + ( self.PatOrigin.x ) * ang:Right()
			pos = pos + ( self.PatOrigin.y ) * ang:Forward()
			pos = pos + ( self.PatOrigin.z ) * ang:Up()

			ang:RotateAroundAxis( ang:Right(),   self.PatAngles.p )
			ang:RotateAroundAxis( ang:Up(),      self.PatAngles.y )
			ang:RotateAroundAxis( ang:Forward(), self.PatAngles.r )

			return pos, ang
		end

		return EP, EA
	end

	SWEP._walkPose = 0

	function SWEP:ShouldDrawViewModel()
		return true
	end

	local idle_pose = 0

	function SWEP:PreDrawViewModel(vm, wep, ply)
		local CT, FT = CurTime(), FrameTime()

		local attID = vm:LookupAttachment("camera")
		local act   = vm:GetSequenceActivity( vm:GetSequence() )

		if attID and attID >= 0 and ply:GetInternalVariable("m_bInZoom") ~= true then -- very nice
			local vm_origin = vm:GetPos()
			local vm_angles = vm:GetAngles()

			-- vm:SetPos(vector_origin)
			vm:SetAngles(angle_zero)
			vm:InvalidateBoneCache()
			self.AttData = vm:GetAttachment(attID) and vm:GetAttachment(attID)
			-- vm:SetPos(vm_origin)
			vm:SetAngles(vm_angles)

			local attpos = self.AttData.Pos
			local attang = self.AttData.Ang

			attpos:Sub(vm_origin)
			-- attpos:Rotate(vm_angles)

			attang:RotateAroundAxis(attang:Up(), -90)
			-- attang:Sub(vm_angles)
			attang:Normalize()

			-- print(attpos, attang)

			local mult = (self.ViewModelFOV / ply:GetFOV()) * self.CameraViewMult

			attpos:Mul(mult)
			attang:Mul(mult)
			attang:Normalize()
		elseif self.AttData then
			self.AttData = nil
		end

		local anim_idle = not self.ActInfo[act] and ply:GetMoveType() == MOVETYPE_WALK

		local vel = ply:GetVelocity()
		local speed = vel:Length()

		local pose_to = anim_idle and math.Clamp(speed / ply:GetRunSpeed(), 0, 1) or 0
		idle_pose = Lerp(FT * 4, idle_pose, pose_to)

		local pose = math.EaseInOut(idle_pose, self.AnimEaseIn, self.AnimEaseOut)
		vm:SetPoseParameter("idle_pose", pose)
		vm:InvalidateBoneCache()

		render.SetBlend(0)
	end

	function SWEP:PostDrawViewModel(vm, wep, ply)
		local vm_depth = ( self.ViewModelFOV / ply:GetFOV() ) -- * ( 1 - self.PatDepth * self.PatMult )

		render.SetBlend(1)
		render.DepthRange(0, vm_depth)

		local hands = ply:GetHands()
		hands:DrawModel()

		render.DepthRange(0, 1)
	end

	function SWEP:CalcViewModelView(vm, origin, angles, vm_origin, vm_angles)
		if self:ShouldAnimatePat() then
			local pos, ang = self:GetPatPos()
			vm_origin = LerpVector(self.PatMult, vm_origin, pos)
			vm_angles = LerpAngle(self.PatMult,  vm_angles, ang)
		end
		return vm_origin, vm_angles
	end

	function SWEP:ShouldAnimatePat()
		return math.Round(self.PatMult, 2) > 0
	end

	function SWEP:CalcView(ply, origin, angles, fov)
		if ply:GetViewEntity() ~= ply then
			return
		end

		if self:ShouldAnimatePat() then
			local pos, ang = self:GetPatPos()

			origin = LerpVector(self.PatMult, origin, pos)
			angles = LerpAngle(self.PatMult,  angles, ang)

			fov = fov - ( self.PatMult * fov * self.PatFOVDecrease )
		end

		local att = self.AttData
		if att then
			origin:Add(att.Pos)
			angles:Add(att.Ang)
		end

		return origin, angles, fov
	end
end

