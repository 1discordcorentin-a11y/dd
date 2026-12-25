-- oink.industries
-- lua source: lua/weapons/weapon_lightsaber.lua
AddCSLuaFile()

SWEP.PrintName = "Lightsaber"
SWEP.Author = "Robotboy655"
SWEP.Category = "Robotboy655's Weapons"
SWEP.Contact = "http://steamcommunity.com/profiles/76561197996891752"
SWEP.Purpose = "To slice off each others limbs and heads."
SWEP.Instructions = "Use the force, Luke."
SWEP.RenderGroup = RENDERGROUP_BOTH

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.Spawnable = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawWeaponInfoBox = false

SWEP.ViewModel = "models/weapons/v_crowbar.mdl"
SWEP.WorldModel = "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl"
SWEP.ViewModelFOV = 55

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

SWEP.IsLightsaber = true

-- --------------------------------------------------------- Helper functions --------------------------------------------------------- --

local function IsPlayerInWater(ply)
	return ply.m_bInSwim
end
local function IsPlayerUnderWater(ply)
	return ply:WaterLevel() > 2
end

function SWEP:PlayWeaponSound(snd, vol)
	if CLIENT then return end
	if IsValid(self:GetOwner()) and IsValid(self:GetOwner():GetActiveWeapon()) and self:GetOwner():GetActiveWeapon() ~= self then return end

	if snd == self:GetOnSound() or snd == self:GetOffSound() then vol = 0.4 end

	local owner = self:GetOwner()
	if not IsValid(owner) then return self:EmitSound(snd, nil, nil, vol) end
	owner:EmitSound(snd, nil, nil, vol)
end

function SWEP:SelectTargets(num)
	local dist = 384
	local owner = self:GetOwner()
	local center = owner:GetPos() + owner:GetAimVector() * dist
	local shootPos = owner:GetShootPos()
	local world = game.GetWorld()

	local p = {}
	for _, ent in ipairs(ents.FindInSphere(center, dist)) do
		if ent == owner or ent:EntIndex() <= 0 or ent:Health() < 1 then goto skip end

		local entPos = ent:GetPos()
		if center:Distance(entPos) > dist then goto skip end

		local mdl = ent:GetModel()
		if not mdl or mdl == "" then goto skip end
		if string.StartsWith(mdl, "models/gibs/") or string.find(mdl, "chunk", 1, true)
			or string.find(mdl, "_shard", 1, true) or string.find(mdl, "_splinters", 1, true) then goto skip end

		do
			local tr = util.TraceLine({
				start = shootPos,
				endpos = ent.GetShootPos and ent:GetShootPos() or entPos,
				filter = owner,
			})
			if tr.Entity ~= ent and IsValid(tr.Entity) or tr.Entity == world then goto skip end

			p[#p + 1] = {ent = ent, dist = tr.HitPos:Distance(entPos)}
		end
		::skip::
	end

	table.sort(p, function(a, b) return a.dist < b.dist end)

	local t = {}
	for i = 1, math.min(num, #p) do t[i] = p[i].ent end
	return t
end

-- --------------------------------------------------------- Force Powers --------------------------------------------------------- --

function SWEP:GetActiveForcePowers()
	return rb655_GetForcePowers()
end

function SWEP:GetActiveForcePowerType(id)
	local ForcePowers = self:GetActiveForcePowers()
	return ForcePowers[id]
end

function SWEP:SetNextAttack(delay)
	self:SetNextPrimaryFire(CurTime() + delay)
	self:SetNextSecondaryFire(CurTime() + delay)
end

function SWEP:ForceJumpAnim()
	local owner = self:GetOwner()
	owner.m_bJumping = true

	owner.m_bFirstJumpFrame = true
	owner.m_flJumpStartTime = CurTime()

	owner:AnimRestartMainSequence()
end

-- --------------------------------------------------------- Initialize --------------------------------------------------------- --

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "LengthAnimation")
	self:NetworkVar("Float", 1, "MaxLength")
	self:NetworkVar("Float", 2, "BladeWidth")
	self:NetworkVar("Float", 3, "Force")

	self:NetworkVar("Bool", 0, "DarkInner")
	self:NetworkVar("Bool", 1, "Enabled")
	self:NetworkVar("Bool", 2, "WorksUnderwater")
	self:NetworkVar("Int", 0, "ForceType")
	self:NetworkVar("Int", 1, "IncorrectPlayerModel")
	self:NetworkVar("Int", 2, "MaxForce")

	self:NetworkVar("Vector", 0, "CrystalColor")
	self:NetworkVar("String", 0, "WorldModel")
	self:NetworkVar("String", 1, "OnSound")
	self:NetworkVar("String", 2, "OffSound")

	if SERVER then
		self:SetLengthAnimation(0)
		self:SetBladeWidth(2)
		self:SetMaxLength(42)
		self:SetDarkInner(false)
		self:SetWorksUnderwater(true)
		self:SetEnabled(false)

		self:SetForceType(1)
		self:SetMaxForce(100)
		self:SetForce(self:GetMaxForce())
		self:SetOnSound("lightsaber/saber_on" .. math.random(1, 4) .. ".wav")
		self:SetOffSound("lightsaber/saber_off" .. math.random(1, 4) .. ".wav")
		self:SetCrystalColor(Vector(math.random(0, 255), math.random(0, 255), math.random(0, 255)))

		local _, k = table.Random(list.Get("LightsaberModels"))
		self:SetWorldModel(k or "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl")

		self:NetworkVarNotify("Force", self.OnForceChanged)
		self:NetworkVarNotify("Enabled", self.OnEnabledOrDisabled)
		self:NetworkVarNotify("ForceType", self.OnForceTypeChanged)
	end
end

function SWEP:GetBladeLength()
	return self:GetLengthAnimation() * self:GetMaxLength()
end

function SWEP:LoadToolValues(ply)
	local maxLen = ply:GetInfoNum("rb655_lightsaber_bladel", 42)
	local bldWidth = ply:GetInfoNum("rb655_lightsaber_bladew", 2)

	maxLen = math.Clamp(maxLen, 32, 64)
	bldWidth = math.Clamp(bldWidth, 2, 4)

	local mdl = ply:GetInfo("rb655_lightsaber_model")
	local humSnd = ply:GetInfo("rb655_lightsaber_humsound")
	local onSnd = ply:GetInfo("rb655_lightsaber_onsound")
	local offSnd = ply:GetInfo("rb655_lightsaber_offsound")
	local swingSnd = ply:GetInfo("rb655_lightsaber_swingsound")

	self:SetWorldModel(mdl)
	self.LoopSound = humSnd
	self.SwingSound = swingSnd
	self:SetOnSound(onSnd)
	self:SetOffSound(offSnd)

	self:SetMaxLength(maxLen)
	self:SetBladeWidth(bldWidth)
	self:SetCrystalColor(Vector(ply:GetInfo("rb655_lightsaber_red"), ply:GetInfo("rb655_lightsaber_green"), ply:GetInfo("rb655_lightsaber_blue")))
	self:SetDarkInner(ply:GetInfo("rb655_lightsaber_dark") == "1")
	self:SetModel(self:GetWorldModel())
	self.WorldModel = self:GetWorldModel()

	self.WeaponSynched = true

	local owner = self:GetOwner()
	if not IsValid(owner) or owner:IsPlayer() then
		timer.Simple(0, function() if not IsValid(self) then return end self:SetEnabled(true) end)
	end
end

function SWEP:Initialize()
	self.LoopSound = self.LoopSound or ("lightsaber/saber_loop" .. math.random(1, 8) .. ".wav")
	self.SwingSound = self.SwingSound or ("lightsaber/saber_swing" .. math.random(1, 2) .. ".wav")

	self:SetWeaponHoldType(self:GetTargetHoldType())

	if CLIENT then rb655_TrackSaber(self, true) end
end

-- --------------------------------------------------------- Attacks --------------------------------------------------------- --

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	self:SetNextAttack(0.5)

	if self:GetEnabled() then
		owner:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
		owner:SetAnimation(PLAYER_ATTACK1)
	end
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or not self:GetActiveForcePowerType(self:GetForceType()) then return end
	if game.SinglePlayer() and SERVER then self:CallOnClient("SecondaryAttack", "") end

	local selectedForcePower = self:GetActiveForcePowerType(self:GetForceType())
	if not selectedForcePower then return end

	if selectedForcePower.action then
		selectedForcePower.action(self, owner)
	end
end

function SWEP:Reload()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end
	if IsPlayerUnderWater(owner) and not self:GetWorksUnderwater() and not self:GetEnabled() then return end

	self:SetEnabled(not self:GetEnabled())
end

-- --------------------------------------------------------- Hold Types --------------------------------------------------------- --

function SWEP:GetTargetHoldType()
	if self:GetWorldModel() == "models/weapons/starwars/w_maul_saber_staff_hilt.mdl" then return "knife" end
	if self:LookupAttachment("blade2") and self:LookupAttachment("blade2") > 0 then return "knife" end

	return "melee2"
end

-- --------------------------------------------------------- Drop / Deploy / Holster / Enable / Disable --------------------------------------------------------- --

function SWEP:OnEnabled(bDeploy)
	local owner = self:GetOwner()
	if (not self:GetEnabled() or bDeploy) and IsValid(owner) then self:PlayWeaponSound(self:GetOnSound()) end

	if CLIENT or (self:GetEnabled() and not bDeploy) then return end

	self:SetHoldType(self:GetTargetHoldType())
	timer.Remove("rb655_ls_ht" .. self:EntIndex())

	if not IsValid(owner) or self.SoundLoop then return end

	self.rb655_SoundVolumes = {}

	self.SoundLoop = CreateSound(owner, Sound(self.LoopSound))
	if self.SoundLoop then self.SoundLoop:Play() self.SoundLoop:ChangeVolume(0, 0) end

	self.SoundSwing = CreateSound(owner, Sound(self.SwingSound))
	if self.SoundSwing then self.SoundSwing:Play() self.SoundSwing:ChangeVolume(0, 0) end

	self.SoundHit = CreateSound(owner, Sound(self.HitSound or "lightsaber/saber_hit.wav"))
	if self.SoundHit then self.SoundHit:Play() self.SoundHit:ChangeVolume(0, 0) end
end

function SWEP:OnDisabled(bRemoved)
	if CLIENT then
		if bRemoved then rb655_SaberClean(self:EntIndex()) end
		return true
	end

	if self.SoundLoop then self.SoundLoop:Stop() self.SoundLoop = nil end
	if self.SoundSwing then self.SoundSwing:Stop() self.SoundSwing = nil end
	if self.SoundHit then self.SoundHit:Stop() self.SoundHit = nil end

	return true
end

function SWEP:OnEnabledOrDisabled(name, old, new)
	if old == new then return end

	if new then
		self:OnEnabled()
	else
		self:PlayWeaponSound(self:GetOffSound())

		timer.Create("rb655_ls_ht" .. self:EntIndex(), 0.4, 1, function() if IsValid(self) then self:SetHoldType("normal") end end)

		self:OnDisabled()
	end
end

function SWEP:OnDrop()
	if self:GetEnabled() then self:PlayWeaponSound(self:GetOffSound()) end
	self:OnDisabled(true)
end

function SWEP:OnRemove(fullUpdate)
	if self:GetEnabled() and IsValid(self:GetOwner()) then self:PlayWeaponSound(self:GetOffSound()) end
	self:OnDisabled(true)

	if CLIENT and not fullUpdate then rb655_TrackSaber(self, false) end
	if SERVER then rb655_SetActiveAbsorb(self, false) end
end

function SWEP:Deploy()

	local ply = self:GetOwner()

	if ply:IsPlayer() and not ply:IsBot() and not self.WeaponSynched and SERVER and GAMEMODE.IsSandboxDerived then
		self:LoadToolValues(ply)

		if GAMEMODE.Name == "Sandbox" then
			ply:SendLua([[GAMEMODE:AddHint( "LightsaberCustomizationHint", 7 )]])
		end
	end

	if self:GetEnabled() then self:OnEnabled(true) else self:SetHoldType("normal") end

	if CLIENT then return end

	if ply:IsPlayer() and ply:FlashlightIsOn() then ply:Flashlight(false) end

	self:SetLengthAnimation(0)

	self.rb655_Deployed = true
	self:OnForceTypeChanged()

	return true
end

function SWEP:Holster()
	if self:GetEnabled() then self:PlayWeaponSound(self:GetOffSound()) end

	self:SetLengthAnimation(0)

	self.rb655_Deployed = false
	self:OnForceTypeChanged()

	return self:OnDisabled(true)
end

-- --------------------------------------------------------- Think --------------------------------------------------------- --

local OFFSET_UP36 = Vector(0, 0, 36)
local OFFSET_UP18 = Vector(0, 0, 18)

local function GetHandBone(owner)
	local mdl = owner:GetModel()
	if owner.rb655_HandBoneModel ~= mdl or not owner.rb655_HandBone then
		owner.rb655_HandBoneModel = mdl
		owner.rb655_HandBone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	end
	return owner.rb655_HandBone
end

function SWEP:GetCachedAttachment(num, quillon)
	local mdl = self:GetModel()
	local cache = self.rb655_AttIDs
	if not cache or cache.model ~= mdl then
		cache = {model = mdl, blade = {}, quillon = {}}
		self.rb655_AttIDs = cache
	end

	local list = quillon and cache.quillon or cache.blade
	local id = list[num]
	if id == nil then
		id = self:LookupAttachment((quillon and "quillon" or "blade") .. num) or 0
		list[num] = id
	end
	return id
end

function SWEP:GetSaberPosAng(num, side)
	num = num or 1

	local incorrect = 0
	local pos, dir

	local owner = self:GetOwner()
	if IsValid(owner) then
		local bone = GetHandBone(owner)
		local attachment = self:GetCachedAttachment(num, side)

		if not bone then incorrect = 1 end

		if attachment > 0 then
			local PosAng = self:GetAttachment(attachment)

			if not bone and SERVER then
				PosAng.Pos = PosAng.Pos + OFFSET_UP36
				if owner:IsPlayer() and owner:Crouching() then PosAng.Pos = PosAng.Pos - OFFSET_UP18 end
				PosAng.Ang.p = 0
			end

			pos, dir = PosAng.Pos, PosAng.Ang:Forward()
		elseif bone then
			local bpos, ang = owner:GetBonePosition(bone)
			if bpos == owner:GetPos() then
				local matrix = owner:GetBoneMatrix(bone)
				if matrix then
					bpos = matrix:GetTranslation()
					ang = matrix:GetAngles()
				else
					incorrect = 1
				end
			end

			ang:RotateAroundAxis(ang:Forward(), 180)
			ang:RotateAroundAxis(ang:Up(), 30)
			ang:RotateAroundAxis(ang:Forward(), -5.7)
			ang:RotateAroundAxis(ang:Right(), 92)

			pos, dir = bpos + ang:Up() * -3.3 + ang:Right() * 0.8 + ang:Forward() * 5.6, ang:Forward()
		else
			incorrect = 1
		end
	else
		incorrect = 2
	end

	if (SERVER or incorrect ~= 0) and self:GetIncorrectPlayerModel() ~= incorrect then
		self:SetIncorrectPlayerModel(incorrect)
	end

	if pos then return pos, dir end

	local defAng = self:GetAngles()
	defAng.p = 0

	local defPos = self:GetPos() + defAng:Right() * 0.6 - defAng:Up() * 0.2 + defAng:Forward() * 0.8
	if SERVER then defPos = defPos + OFFSET_UP36 end
	if SERVER and IsValid(owner) and owner:Crouching() then defPos = defPos - OFFSET_UP18 end

	return defPos, -defAng:Forward()
end

function SWEP:OnForceChanged(name, old, new)
	if old > new then
		self.NextForce = CurTime() + 4
	end
end

local bladeTrace = {filter = {}}

local function TraceBlade(self, owner, pos, dir, len)
	local tip = pos + dir * len
	bladeTrace.filter[1] = self
	bladeTrace.filter[2] = owner

	bladeTrace.start = pos
	bladeTrace.endpos = tip
	local trace = util.TraceLine(bladeTrace)

	bladeTrace.start = tip
	bladeTrace.endpos = pos
	local traceBack = util.TraceLine(bladeTrace)

	if trace.HitSky or (trace.StartSolid and trace.HitWorld) then trace.Hit = false end
	if traceBack.HitSky or (traceBack.StartSolid and traceBack.HitWorld) then traceBack.Hit = false end

	self:DrawHitEffects(trace, traceBack)
	local hit = trace.Hit or traceBack.Hit

	if traceBack.Entity == trace.Entity and IsValid(trace.Entity) then traceBack.Hit = false end

	if trace.Hit then rb655_LS_DoDamage(trace, self) end
	if traceBack.Hit then rb655_LS_DoDamage(traceBack, self) end

	return hit
end

local function SetSoundVolume(self, key, snd, vol)
	local volumes = self.rb655_SoundVolumes
	if not volumes then volumes = {} self.rb655_SoundVolumes = volumes end

	local last = volumes[key]
	if last == vol or (last and vol ~= 0 and math.abs(last - vol) < 0.01) then return end

	volumes[key] = vol
	snd:ChangeVolume(vol, 0)
end

function SWEP:OnForceTypeChanged(name, old, new)
	if CLIENT then return end

	local power = self:GetActiveForcePowerType(new or self:GetForceType())
	rb655_SetActiveAbsorb(self, self.rb655_Deployed == true and power ~= nil and power.name == "Force Absorb")
end

function SWEP:Think()
	self.WorldModel = self:GetWorldModel()
	if not self:GetModel() or self:GetModel() ~= self:GetWorldModel() then
		self:SetModel(self:GetWorldModel())
	end

	local owner = self:GetOwner()
	local selectedForcePower = self:GetActiveForcePowerType(self:GetForceType())
	if selectedForcePower and selectedForcePower.think and not owner:KeyDown(IN_USE) then
		selectedForcePower.think(self)
	end

	if CLIENT then self:ClientThink() return true end

	if (self.NextForce or 0) < CurTime() then
		local force, maxForce = self:GetForce(), self:GetMaxForce()
		if force ~= maxForce then
			self:SetForce(math.min(force + 0.5, maxForce))
		end
	end

	if not self:GetEnabled() and self:GetLengthAnimation() ~= 0 then
		self:SetLengthAnimation(math.Approach(self:GetLengthAnimation(), 0, FrameTime() * 3))
	elseif self:GetEnabled() and self:GetLengthAnimation() ~= 1 then
		self:SetLengthAnimation(math.Approach(self:GetLengthAnimation(), 1, FrameTime() * 10))
	end

	if self:GetEnabled() and not self:GetWorksUnderwater() and IsPlayerUnderWater(owner) then
		self:SetEnabled(false)
	end

	local len = self:GetBladeLength()
	if len <= 0 then return end

	-- ------------------------------------------------- DAMAGE ------------------------------------------------- --

	local pos, ang = self:GetSaberPosAng()
	local isHit = TraceBlade(self, owner, pos, ang, len)

	if self:GetCachedAttachment(2) > 0 then
		local pos2, dir2 = self:GetSaberPosAng(2)
		if TraceBlade(self, owner, pos2, dir2, len) then isHit = true end
	end

	if self.SoundHit then
		SetSoundVolume(self, "hit", self.SoundHit, isHit and 0.1 or 0)
	end

	-- ------------------------------------------------- SOUNDS ------------------------------------------------- --

	local soundMask = 1
	if len < self:GetMaxLength() then soundMask = 0 end

	if self.SoundSwing then

		if self.LastAng ~= ang then
			self.LastAng = self.LastAng or ang

			SetSoundVolume(self, "swing", self.SoundSwing, math.Clamp(ang:Distance(self.LastAng) / 2, 0, soundMask))
		end

		self.LastAng = ang
	end

	if self.SoundLoop then
		pos = pos + ang * len

		if self.LastPos ~= pos then
			self.LastPos = self.LastPos or pos

			SetSoundVolume(self, "loop", self.SoundLoop, 0.1 + math.Clamp(pos:Distance(self.LastPos) / 128, 0, soundMask * 0.9))
		end
		self.LastPos = pos
	end
end

function SWEP:DrawHitEffects(trace, traceBack)
	if self:GetBladeLength() <= 0 then return end

	local now = CurTime()
	if now < (self.rb655_NextHitFx or 0) and self.rb655_HitFxTime ~= now then return end

	local drew = false

	if trace.Hit and not trace.StartSolid then
		rb655_DrawHit(trace)
		drew = true
	end

	if traceBack and traceBack.Hit and not traceBack.StartSolid then
		rb655_DrawHit(traceBack)
		drew = true
	end

	if drew and self.rb655_HitFxTime ~= now then
		self.rb655_HitFxTime = now
		self.rb655_NextHitFx = now + 0.05
	end
end

-- ------------------------------------------------------------- Fluid holdtype changes ----------------------------------------------------------------- --

local index = ACT_HL2MP_IDLE_KNIFE
local KnifeHoldType = {}
KnifeHoldType[ACT_MP_STAND_IDLE] = index
KnifeHoldType[ACT_MP_WALK] = index + 1
KnifeHoldType[ACT_MP_RUN] = index + 2
KnifeHoldType[ACT_MP_CROUCH_IDLE] = index + 3
KnifeHoldType[ACT_MP_CROUCHWALK] = index + 4
KnifeHoldType[ACT_MP_ATTACK_STAND_PRIMARYFIRE] = index + 5
KnifeHoldType[ACT_MP_ATTACK_CROUCH_PRIMARYFIRE] = index + 5
KnifeHoldType[ACT_MP_RELOAD_STAND] = index + 6
KnifeHoldType[ACT_MP_RELOAD_CROUCH] = index + 6
KnifeHoldType[ACT_MP_JUMP] = index + 7
KnifeHoldType[ACT_RANGE_ATTACK1] = index + 8
KnifeHoldType[ACT_MP_SWIM] = index + 9

local CROUCH_CHECK_UP = Vector(0, 0, 20)
local crouchTrace = {}

function SWEP:TranslateActivity(act)

	local owner = self:GetOwner()

	if owner:Crouching() then
		local now = CurTime()
		local ceilingHit = owner.rb655_CrouchCeilingHit
		if owner.rb655_CrouchCeilingTime ~= now then
			local shootPos = owner:GetShootPos()
			crouchTrace.start = shootPos
			crouchTrace.endpos = shootPos + CROUCH_CHECK_UP
			crouchTrace.mins = owner:OBBMins()
			crouchTrace.maxs = owner:OBBMaxs()
			crouchTrace.filter = owner
			ceilingHit = util.TraceHull(crouchTrace).Hit

			owner.rb655_CrouchCeilingHit = ceilingHit
			owner.rb655_CrouchCeilingTime = now
		end

		local enabled = self:GetEnabled()
		local holstered = not enabled and self:GetHoldType() == "normal"

		if enabled and ceilingHit and act == ACT_MP_ATTACK_CROUCH_PRIMARYFIRE then return ACT_HL2MP_IDLE_KNIFE + 5 end

		if (holstered or (enabled and ceilingHit)) and act == ACT_MP_CROUCH_IDLE then return ACT_HL2MP_IDLE_KNIFE + 3 end
		if (holstered or (enabled and ceilingHit)) and act == ACT_MP_CROUCHWALK then return ACT_HL2MP_IDLE_KNIFE + 4 end

	end

	if IsPlayerInWater(self:GetOwner()) and self:GetEnabled() then
		return KnifeHoldType[act]
	end

	if self.ActivityTranslate[act] ~= nil then return self.ActivityTranslate[act] end
	return -1
end

-- ------------------------------------------------------------- Clientside stuff ----------------------------------------------------------------- --

if SERVER then return end

killicon.Add("weapon_lightsaber", "lightsaber/lightsaber_killicon", color_white)

local WepSelectIcon = Material("lightsaber/selection.png")
local Size = 96

function SWEP:DrawWeaponSelection(x, y, w, h, a)
	surface.SetDrawColor(255, 255, 255, a)
	surface.SetMaterial(WepSelectIcon)

	render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	render.PushFilterMin(TEXFILTER.ANISOTROPIC)

	surface.DrawTexturedRect(x + ((w - Size) / 2), y + ((h - Size) / 2.5), Size, Size)

	render.PopFilterMag()
	render.PopFilterMin()
end

local function SyncWorldModel(self)
	local wm = self:GetWorldModel()
	self.WorldModel = wm
	if self:GetModel() ~= wm then
		self:SetModel(wm)
	end
end

function SWEP:DrawWorldModel()
	SyncWorldModel(self)
	self:DrawModel()
end

local function BuildBladeList(wep)
	local out = {hasBlade = false}
	for _, t in ipairs(wep:GetAttachments() or {}) do
		local bladeNum = string.match(t.name, "blade(%d+)")
		local quillonNum = string.match(t.name, "quillon(%d+)")

		if bladeNum and wep:LookupAttachment("blade" .. bladeNum) > 0 then
			out[#out + 1] = {num = bladeNum, quillon = false}
			out.hasBlade = true
		end
		if quillonNum and wep:LookupAttachment("quillon" .. quillonNum) > 0 then
			out[#out + 1] = {num = quillonNum, quillon = true}
		end
	end
	return out
end

function SWEP:DrawWorldModelTranslucent()
	SyncWorldModel(self)

	if not IsValid(self:GetOwner()) or halo.RenderedEntity() == self then return end

	local cv = self:GetCrystalColor()
	local clr = self.rb655_CrystalColor
	if not clr or self.rb655_CrystalVec ~= cv then
		self.rb655_CrystalVec = cv
		clr = Color(cv.x, cv.y, cv.z)
		self.rb655_CrystalColor = clr
	end

	local mdl = self:GetModel()
	if self.rb655_BladeModel ~= mdl then
		self.rb655_BladeModel = mdl
		self.rb655_Blades = BuildBladeList(self)
	end
	local blades = self.rb655_Blades

	local len, maxLen, width = self:GetBladeLength(), self:GetMaxLength(), self:GetBladeWidth()
	local dark, eid = self:GetDarkInner(), self:EntIndex()
	local underwater = IsPlayerUnderWater(self:GetOwner())

	for i, b in ipairs(blades) do
		local pos, dir = self:GetSaberPosAng(b.num, b.quillon)
		rb655_RenderBlade(pos, dir, len, maxLen, width, clr, dark, eid, underwater, b.quillon, i, 2)
	end

	if not blades.hasBlade then
		local pos, dir = self:GetSaberPosAng()
		rb655_RenderBlade(pos, dir, len, maxLen, width, clr, dark, eid, underwater, false, 1, 2)
	end
end

-- --------------------------------------------------------- HUD --------------------------------------------------------- --

surface.CreateFont("SelectedForceType", {
	font	= "Roboto Cn",
	size	= ScreenScale(16),
	weight	= 600
})

surface.CreateFont("SelectedForceHUD", {
	font	= "Roboto Cn",
	size	= ScreenScale(6)
})

-- --------------------------------------------------------- 3rd Person Camera --------------------------------------------------------- --

local CALCVIEW_ID = "111!!!_rb655_lightsaber_3rdperson"
local BINDPRESS_ID = "rb655_sabers_force"
local isCalcViewFuckedUp2 = true
local ForceSelectEnabled = false
local viewHooksOn = false

local function RemoveViewHooks()
	viewHooksOn = false
	ForceSelectEnabled = false
	hook.Remove("CalcView", CALCVIEW_ID)
	hook.Remove("PlayerBindPress", BINDPRESS_ID)
end

local function HoldingSaber(ply)
	local wep = ply:GetActiveWeapon()
	return IsValid(wep) and wep.IsLightsaber
end

local camTrace = {filter = {}, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4)}

local function LightsaberCalcView(ply, pos, ang)
	if not IsValid(ply) then return end
	if not HoldingSaber(ply) then RemoveViewHooks() return end
	if not ply:Alive() or ply:InVehicle() or ply:GetViewEntity() ~= ply then return end

	isCalcViewFuckedUp2 = false

	local camPos = pos - ang:Forward() * 100
	camTrace.start = pos
	camTrace.endpos = camPos
	camTrace.filter[1] = ply:GetActiveWeapon()
	camTrace.filter[2] = ply
	local trace = util.TraceHull(camTrace)

	if trace.Hit then pos = trace.HitPos else pos = camPos end

	return {
		origin = pos,
		angles = ang,
		drawviewer = true
	}
end

local function LightsaberBindPress(ply, bind, pressed)
	if ply ~= LocalPlayer() then return end
	if not HoldingSaber(ply) then RemoveViewHooks() return end
	if ply:InVehicle() or not ply:Alive() then ForceSelectEnabled = false return end

	if bind == "impulse 100" and pressed then
		ForceSelectEnabled = not ForceSelectEnabled
		return true
	end

	if not ForceSelectEnabled then return end

	if bind:StartWith("slot") then
		RunConsoleCommand("rb655_select_force", bind:sub(5))
		return true
	end

	if bind == "invprev" and pressed then
		RunConsoleCommand("rb655_select_next", "-1")
		return true
	end
	if bind == "invnext" and pressed then
		RunConsoleCommand("rb655_select_next", "1")
		return true
	end
end

function SWEP:ClientThink()
	if viewHooksOn then return end
	viewHooksOn = true
	hook.Add("CalcView", CALCVIEW_ID, LightsaberCalcView)
	hook.Add("PlayerBindPress", BINDPRESS_ID, LightsaberBindPress)
end

local rb655_lightsaber_hud_blur = CreateClientConVar("rb655_lightsaber_hud_blur", "0")

local grad = Material("gui/gradient_up")
local matBlurScreen = Material("pp/blurscreen")
matBlurScreen:SetFloat("$blur", 5)
matBlurScreen:Recompute()
local blurCopyFrame = -1
local function DrawHUDBox(x, y, w, h, b)

	x = math.floor(x)
	y = math.floor(y)
	w = math.floor(w)
	h = math.floor(h)

	if rb655_lightsaber_hud_blur:GetBool() then
		local frame = FrameNumber()
		if blurCopyFrame ~= frame then
			blurCopyFrame = frame
			render.UpdateScreenEffectTexture()
		end

		surface.SetMaterial(matBlurScreen)
		surface.SetDrawColor(255, 255, 255, 255)

		render.SetScissorRect(x, y, w + x, h + y, true)
			surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
		render.SetScissorRect(0, 0, 0, 0, false)

		surface.SetDrawColor(0, 0, 0, 128)
	else
		surface.SetDrawColor(0, 0, 0, 192)
	end

	surface.DrawRect(x, y, w, h)

	if b then
		surface.SetMaterial(grad)
		surface.SetDrawColor(0, 128, 255, 4)
		surface.DrawTexturedRect(x, y, w, h)
	end

end

local isCalcViewFuckedUp = true
function SWEP:ViewModelDrawn()
	isCalcViewFuckedUp = true
end

local targetMarker = {{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}}

function SWEP:DrawHUDTargetSelection()
	local selectedForcePower = self:GetActiveForcePowerType(self:GetForceType())
	if not selectedForcePower then return end

	local isTarget = selectedForcePower.target
	if not isTarget then return end

	local now = RealTime()
	if now >= (self.rb655_NextTargetScan or 0) or self.rb655_TargetScanType ~= isTarget then
		self.rb655_TargetCache = self:SelectTargets(isTarget)
		self.rb655_NextTargetScan = now + 0.1
		self.rb655_TargetScanType = isTarget
	end

	local size = 16
	surface.SetDrawColor(255, 0, 0, 255)
	draw.NoTexture()

	for id, ent in ipairs(self.rb655_TargetCache) do
		if not IsValid(ent) then goto skip end

		do
			local p = ent:GetPos()
			p.z = p.z + ent:OBBMaxs().z

			local pos = p:ToScreen()
			local x, y = pos.x, pos.y

			targetMarker[1].x, targetMarker[1].y = x - size, y - size
			targetMarker[2].x, targetMarker[2].y = x + size, y - size
			targetMarker[3].x, targetMarker[3].y = x, y
			surface.DrawPoly(targetMarker)
		end
		::skip::
	end
end

local patched = {}
local function patchCalcViewHook(str)
	if not isstring(str) or patched[str] or str == "111!!!_rb655_lightsaber_3rdperson" then return end
	patched[str] = true

	local originalFunc = hook.GetTable()["CalcView"][str]

	hook.Add("CalcView", str, function(ply, ...)
		if IsValid(ply) then
			local wep = ply:GetActiveWeapon()
			if IsValid(wep) and wep.IsLightsaber then return end
		end
		return originalFunc(ply, ...)
	end)
end

local REPORT_INTERVAL = 2
local nextBindCheck, bindReport = 0, nil
local nextCalcViewReport, calcViewReport = 0, nil

local COLOR_REPORT_TITLE = Color(255, 230, 230)
local COLOR_REPORT_OK = Color(255, 255, 128)
local COLOR_REPORT_BAD = Color(255, 128, 128)
local COLOR_MODEL_ERROR = Color(255, 200, 200)

local function BuildHookReport(event, title, isBad)
	local report = {title = title, lines = {}}
	local txt = title

	for name, func in pairs(hook.GetTable()[event] or {}) do
		txt = txt .. "\n" .. tostring(name)

		local display = isstring(name) and name or tostring(name)
		if display == "" then display = "<empty string hook>" end

		report.lines[#report.lines + 1] = {text = display, color = isBad(name, func) and COLOR_REPORT_BAD or COLOR_REPORT_OK}
	end

	report.fullText = txt
	return report
end

local function DrawHookReport(report, x, y, gap)
	local tW, tH = surface.GetTextSize(report.fullText)
	y = y - tH - gap

	DrawHUDBox(x - tW / 2 - 5, y, tW + 10, tH)
	draw.SimpleText(report.title, "SelectedForceHUD", x, y, COLOR_REPORT_TITLE, 1)

	for id, line in ipairs(report.lines) do
		local _, lineH = surface.GetTextSize(line.text)
		draw.SimpleText(line.text, "SelectedForceHUD", x, y + id * lineH, line.color, 1)
	end

	return y
end

local function IsBadBindHook(name, func)
	local ply = LocalPlayer()
	if isstring(name) then return func(ply, "this_bind_doesnt_exist", true) == true end
	return func(name, ply, "this_bind_doesnt_exist", true) == true
end

local function IsBadCalcViewHook(name, func)
	local ply = LocalPlayer()
	local bad
	if isstring(name) then
		bad = func(ply, EyePos(), EyeAngles(), 90, 4, 16000) ~= nil
	else
		bad = func(name, ply, EyePos(), EyeAngles(), 90, 4, 16000) ~= nil
	end
	if bad then patchCalcViewHook(name) end
	return bad
end

function SWEP:DrawHUD_FuckedUpHooks(y)
	if ForceSelectEnabled then return end

	local x = ScrW() / 2
	local gap = 5
	local now = RealTime()

	----------------------------------- PlayerBindPress ERROR

	if now >= nextBindCheck then
		nextBindCheck = now + REPORT_INTERVAL
		bindReport = nil
		if hook.Call("PlayerBindPress", nil, LocalPlayer(), "this_bind_doesnt_exist", true) == true then
			bindReport = BuildHookReport("PlayerBindPress", "Some addon is breaking the PlayerBindPress hook!", IsBadBindHook)
		end
	end
	if bindReport then y = DrawHookReport(bindReport, x, y, gap) end

	----------------------------------- CalcView ERROR

	if isCalcViewFuckedUp or isCalcViewFuckedUp2 then
		if not calcViewReport or now >= nextCalcViewReport then
			nextCalcViewReport = now + REPORT_INTERVAL
			calcViewReport = BuildHookReport("CalcView", "Some addon is breaking the CalcView hook! See the hook names in red.", IsBadCalcViewHook)
		end
		y = DrawHookReport(calcViewReport, x, y, gap)

		isCalcViewFuckedUp = false
	else
		calcViewReport = nil
	end

	if not isCalcViewFuckedUp2 then
		isCalcViewFuckedUp2 = true
	end

	----------------------------------- PLAYERMODEL ERROR

	if self:GetIncorrectPlayerModel() ~= 0 then
		local owner = self:GetOwner()
		local txt = "Server is missing the player model files!\nPlayer model: " .. owner:GetModel()
		if self:GetIncorrectPlayerModel() == 2 then txt = "The weapon is somehow missing owner!\nPlayer model: " .. owner:GetModel() end
		local tW, tH = surface.GetTextSize(txt)

		y = y - tH - gap

		DrawHUDBox(x - tW / 2 - 5, y, tW + 10, tH)
		for id, str in pairs(string.Explode("\n", txt)) do
			local _, lineH = surface.GetTextSize(str)
			draw.SimpleText(str, "SelectedForceHUD", x, y + (id - 1) * lineH, COLOR_MODEL_ERROR, 1)
		end
	end
end

local Color_White = Color(255, 255, 255)

local bindNameCache, nextBindNameRefresh = {}, 0
local slotCommands = {}
local function GetBindName(cmd)
	local now = RealTime()
	if now >= nextBindNameRefresh then
		nextBindNameRefresh = now + 1
		for k in pairs(bindNameCache) do bindNameCache[k] = nil end
	end

	local name = bindNameCache[cmd]
	if not name then
		name = (input.LookupBinding(cmd) or "<NOT BOUND>"):upper()
		bindNameCache[cmd] = name
	end
	return name
end
local Color_BLU = Color(0, 128, 255)
local ForceBar = 100
local function DrawForceSelectionHUD(ForceSelectionEnabled, Force, MaxForce, SelectedPower, ForcePowers)

	local icon = 52
	local gap = 5

	local bar = 4
	local bar2 = 16

	if ForceSelectionEnabled then
		icon = 128
		bar = 8
		bar2 = 24
	end

	----------------------------------- Force Bar -----------------------------------

	ForceBar = math.min(MaxForce, Lerp(0.1, ForceBar, math.floor(Force)))

	local w = #ForcePowers * icon + (#ForcePowers - 1) * gap
	local h = bar2
	local x = math.floor(ScrW() / 2 - w / 2)
	local y = ScrH() - gap - bar2

	DrawHUDBox(x, y, w, h)

	local barW = math.ceil(w * (ForceBar / MaxForce))
	if Force <= 1 and barW <= 1 then barW = 0 end
	draw.RoundedBox(0, x, y, barW, h, Color_BLU)

	draw.SimpleText(math.floor(Force / MaxForce * 100) .. "%", "SelectedForceHUD", x + w / 2, y + h / 2, Color_White, 1, 1)

	----------------------------------- Force Icons -----------------------------------

	local y = y - icon - gap
	local h = icon

	for id, t in ipairs(ForcePowers) do
		local x = x + (id - 1) * (h + gap)
		local x2 = math.floor(x + icon / 2)

		DrawHUDBox(x, y, h, h, SelectedPower == id)

		if t.material then
			if isstring(t.material) then t.material = Material(t.material) end

			surface.SetMaterial(t.material)
			surface.SetDrawColor(Color_White)

			render.PushFilterMag(TEXFILTER.ANISOTROPIC)
			render.PushFilterMin(TEXFILTER.ANISOTROPIC)
				surface.DrawTexturedRect(x, y, h, h)
			render.PopFilterMag()
			render.PopFilterMin()
		end

		if t.icon then
			draw.SimpleText(t.icon or "", "SelectedForceType", x2, math.floor(y + icon / 2), Color_White, 1, 1)
		end

		if ForceSelectionEnabled then
			local slotCmd = slotCommands[id]
			if not slotCmd then slotCmd = "slot" .. id slotCommands[id] = slotCmd end
			draw.SimpleText(GetBindName(slotCmd), "SelectedForceHUD", x + gap, y + gap, Color_White)
		end
		if SelectedPower == id then
			local y = y + (icon - bar)
			surface.SetDrawColor(Color_BLU)
			draw.NoTexture()
			surface.DrawPoly({
				{x = x2 - bar, y = y},
				{x = x2, y = y - bar},
				{x = x2 + bar, y = y}
			})

			surface.DrawRect(x, y, h, bar)
		end
	end

	----------------------------------- Force Title & Description -----------------------------------

	local selectedForcePower = ForcePowers[SelectedPower]

	if selectedForcePower and ForceSelectionEnabled then

		surface.SetFont("SelectedForceHUD")
		local tW, tH = surface.GetTextSize(selectedForcePower.description or "")

		local x2 = ScrW() / 2 + gap / 2
		local y2 = y - tH - gap * 3

		DrawHUDBox(x2, y2, tW + gap * 2, tH + gap * 2)

		local desc = selectedForcePower.description or ""
		if selectedForcePower._descSource ~= desc then
			selectedForcePower._descSource = desc
			selectedForcePower._descLines = string.Explode("\n", desc)
		end

		for id, txt in ipairs(selectedForcePower._descLines) do
			draw.SimpleText(txt, "SelectedForceHUD", x2 + gap, y2 + (id - 1) * ScreenScale(6) + gap, Color_White)
		end

		surface.SetFont("SelectedForceType")
		local txt = selectedForcePower.name or ""
		local tW2, tH2 = surface.GetTextSize(txt)

		local x = x + w / 2 - tW2 - gap * 2.5
		local y = y + gap - tH2 - gap * 2

		DrawHUDBox(x, y, tW2 + 10, tH2)
		draw.SimpleText(txt, "SelectedForceType", x + gap, y, Color_White)

	end

	----------------------------------- Press F to Select -----------------------------------

	if not ForceSelectionEnabled then
		surface.SetFont("SelectedForceHUD")
		local txt = "Press " .. GetBindName("impulse 100") .. " to toggle Force selection"
		local tW, tH = surface.GetTextSize(txt)

		local x = x + w / 2
		local y = y - tH - gap

		DrawHUDBox(x - tW / 2 - 5, y, tW + 10, tH)
		draw.SimpleText(txt, "SelectedForceHUD", x, y, Color_White, 1)

	end

	return y

end

function SWEP:DrawHUD()

	local owner = self:GetOwner()
	if not IsValid(owner) or owner:GetViewEntity() ~= owner or owner:InVehicle() then return end

	local ForcePowers = self:GetActiveForcePowers()
	if #ForcePowers < 1 then self:DrawHUDTargetSelection() return end

	local y = DrawForceSelectionHUD(ForceSelectEnabled, self:GetForce(), self:GetMaxForce(), self:GetForceType(), ForcePowers)

	self:DrawHUD_FuckedUpHooks(y)

	----------------------------------- Force Target -----------------------------------

	self:DrawHUDTargetSelection()

end

