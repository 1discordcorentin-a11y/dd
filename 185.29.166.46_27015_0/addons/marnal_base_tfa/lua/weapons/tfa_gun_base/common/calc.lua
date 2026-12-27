-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/weapons/tfa_gun_base/common/calc.lua
-- Server: this code runs for every weapon on every tick, and no two weapon tables look the same to LuaJIT. It compiled one
-- version after another until its code cache (shared with all the other addons) was full, dropped everything and started
-- again, several times a second: that alone cost more than the code itself. Interpreted, the cost is lower and never moves.
if SERVER then jit.off(true, true) end

TFA.GUESS_NPC_WALKSPEED = 160

local GetTable = FindMetaTable("Entity").GetTable
local ReadStat = TFA.ReadStat
local GetOwner = FindMetaTable("Entity").GetOwner
local EntityIsValid = FindMetaTable("Entity").IsValid

local function l_Lerp(t, a, b) return a + (b - a) * t end
local function l_mathMin(a, b) return (a < b) and a or b end
local function l_mathMax(a, b) return (a > b) and a or b end
local function l_ABS(a) return (a < 0) and -a or a end
local function l_mathClamp(t, a, b)
	if a > b then return b end

	if t > b then
		return b
	end

	if t < a then
		return a
	end

	return t
end

local function l_mathApproach(a, b, delta)
	local result

	if a < b then
		result = l_mathMin(a + l_ABS(delta), b)
	else
		result = l_mathMax(a - l_ABS(delta), b)
	end

	-- The step gets smaller along with the distance: the target was never reached, and the last invisible fractions kept
	-- being computed and networked, for minutes. One ten-thousandth away is there. Same code on both sides: still predicted.
	if l_ABS(b - result) < 0.0001 then return b end

	return result
end

local tickInterval = engine.TickInterval()

--[[
Function Name:  GetPunchBuild
Syntax: self:GetPunchBuild().
Returns:  How much recoil has built up, right now.
Notes:  It loses the same share of itself on every tick. That takes eight seconds to fade away after a single shot, during which
	the weapon was sent again to every player around on every tick. The value and the time of the last shot are enough.
Purpose:  Recoil
]]
function SWEP:GetPunchBuild()
	local self2 = GetTable(self)
	local build = self2.GetViewPunchBuild(self)

	if build == 0 then return 0 end

	local time = CurTime()
	local ticks = math.floor((time - self2.GetViewPunchTime(self)) / tickInterval + 0.5)

	-- this tick does not count until Think has run
	if self2.LastRatiosTime ~= time then ticks = ticks - 1 end

	return build * (1 - tickInterval) ^ l_mathMax(0, ticks)
end

function SWEP:SetPunchBuild(value)
	local self2 = GetTable(self)
	local time = CurTime()

	self2.SetViewPunchBuild(self, value)
	-- faded once more later in this same tick, when the shot comes before Think
	self2.SetViewPunchTime(self, self2.LastRatiosTime == time and time or time - tickInterval)
end

local sprint_cv = GetConVar("sv_tfa_sprint_enabled")
local sv_tfa_weapon_weight = GetConVar("sv_tfa_weapon_weight")

function SWEP:TFAFinishMove(ply, velocity, movedata)
	local ft = FrameTime()
	local self2 = GetTable(self)
	local isply = ply:IsPlayer()

	if CLIENT then
		self2.LastUnpredictedVelocity = velocity
	end

	local stamp = self2.GradualStamp
	local jr_targ = math.min(math.abs(velocity.z) / 500, 1)
	-- here and below: a value that has reached its target stays there, there is nothing to compute nor to store
	local jumpratio = self2.GetJumpRatio(self)

	if jumpratio ~= jr_targ then
		self2.SetJumpRatio(self, l_mathApproach(jumpratio, jr_targ, (jr_targ - jumpratio) * ft * 20))
		jumpratio = self2.GetJumpRatio(self)
	end

	self2.JumpRatio = jumpratio

	local crouchratio, crouch_targ = self2.GetCrouchingRatio(self), self2.IsOwnerCrouching(self) and 1 or 0

	if crouchratio ~= crouch_targ then
		self2.SetCrouchingRatio(self, l_mathApproach(crouchratio, crouch_targ, ft / self2.ToCrouchTime))
		crouchratio = self2.GetCrouchingRatio(self)
	end

	self2.CrouchingRatio = crouchratio

	local status = self2.GetStatus(self)
	local oldsprinting, oldwalking = self2.GetSprinting(self), self2.GetWalking(self)
	local vellen = velocity:Length2D()

	--if TFA.Enum.ReloadStatus[status] then
	--  self:SetSprinting(false)
	--elseif sprint_cv:GetBool() and not self:GetStatL("AllowSprintAttack", false) and movedata then
	if sprint_cv:GetBool() and not ReadStat(self, self2, "AllowSprintAttack", false) and movedata then
		-- all operands are booleans: test the key/ground bits before the speed multiplier (2 GetStatL per tick)
		local sprinting = false

		if vellen > 0 and movedata:KeyDown(IN_SPEED) and ply:OnGround() then
			local speedmult = Lerp(self2.GetIronSightsProgress(self), sv_tfa_weapon_weight:GetBool() and ReadStat(self, self2, "RegularMoveSpeedMultiplier") or 1, ReadStat(self, self2, "AimingDownSightsSpeedMultiplier"))
			sprinting = vellen > ply:GetRunSpeed() * 0.6 * speedmult
		end

		self2.SetSprinting(self, sprinting)
	else
		self2.SetSprinting(self, false)
	end

	self2.SetWalking(self, vellen > 0 and ply:GetNW2Bool("TFA_IsWalking") and ply:OnGround() and not self2.GetSprinting(self) and not self2.GetCustomizing(self) and vellen > ((isply and ply:GetWalkSpeed() or TFA.GUESS_NPC_WALKSPEED) * (sv_tfa_weapon_weight:GetBool() and ReadStat(self, self2, "RegularMoveSpeedMultiplier", 1) or 1) * .75))

	local spr = self2.GetSprinting(self)
	local walk = self2.GetWalking(self)

	self2.walking_updated = oldwalking ~= walk
	self2.sprinting_updated = oldsprinting ~= spr

	if self2.GetCustomizing(self) and (self2.GetIronSights(self) or self2.GetSprinting(self) or not TFA.Enum.ReadyStatus[status]) then
		self2.ToggleCustomize(self)
		spr = self2.GetSprinting(self)
		walk = self2.GetWalking(self)
	end

	local sprt = spr and 1 or 0
	local walkt = walk and 1 or 0
	local adstransitionspeed = (spr or walk) and 7.5 or 12.5

	local sprintprogress = self2.GetSprintProgress(self)
	local walkprogress = self2.GetWalkProgress(self)

	if sprintprogress ~= sprt then
		self2.SetSprintProgress(self, l_mathApproach(sprintprogress, sprt, (sprt - sprintprogress) * ft * adstransitionspeed))
	end

	if walkprogress ~= walkt then
		self2.SetWalkProgress(self, l_mathApproach(walkprogress, walkt, (walkt - walkprogress) * ft * adstransitionspeed))
	end

	self2.SetLastVelocity(self, vellen)

	self2.PaceGliding = self2.GradualStamp ~= stamp
end

local sp = game.SinglePlayer()
local sv_tfa_recoil_legacy = GetConVar("sv_tfa_recoil_legacy")

function SWEP:CalculateRatios()
	local owent = GetOwner(self)
	--if not IsValid(owent) or not owent:IsPlayer() then return end
	if not EntityIsValid(owent) then return end

	local self2 = GetTable(self)

	if self2.ratios_calc == nil then
		self2.ratios_calc = true
	end

	local ft = FrameTime()
	local time = CurTime()

	if ft <= 0 then return end

	self2.LastRatiosTime = time

	local stamp = self2.GradualStamp
	local is = self2.GetIronSights(self)
	local spr = self2.GetSprinting(self)
	local walk = self2.GetWalking(self)

	local ist = is and 1 or 0
	local sprt = spr and 1 or 0

	local adstransitionspeed
	if is then
		adstransitionspeed = 12.5 / (ReadStat(self, self2, "IronSightTime") / 0.3)
	elseif spr or walk then
		adstransitionspeed = 7.5
	else
		adstransitionspeed = 12.5
	end
	adstransitionspeed = math.min(adstransitionspeed, 1000)

	if not owent:IsPlayer() then
		self2.TFAFinishMove(self, owent, owent:GetVelocity())
	end

	local lastshoottime = self2.GetLastGunFire(self, -1)
	local finals = self2.StatFinalL -- same answers as GetStatL, which fills it

	local recovering = lastshoottime < 0 or time >= (lastshoottime + (finals["Primary.SpreadRecoveryDelay"] or ReadStat(self, self2, "Primary.SpreadRecoveryDelay")))

	if recovering then
		self2.SetSpreadRatio(self, l_mathClamp(self2.GetSpreadRatio(self) - (finals["Primary.SpreadRecovery"] or ReadStat(self, self2, "Primary.SpreadRecovery")) * ft, 1, finals["Primary.SpreadMultiplierMax"] or ReadStat(self, self2, "Primary.SpreadMultiplierMax")))
	end

	local ironprogress = self2.GetIronSightsProgress(self)
	local inspectprogress = self2.GetInspectingProgress(self)
	local inspt = self2.GetCustomizing(self) and 1 or 0

	local sprintprogress = self2.GetSprintProgress(self)
	local holsterprogress = self2.GetProceduralHolsterProgress(self)

	if ironprogress ~= ist then
		self2.SetIronSightsProgress(self, l_mathApproach(ironprogress, ist, (ist - ironprogress) * ft * adstransitionspeed))
		ironprogress = self2.GetIronSightsProgress(self)
	end

	if holsterprogress ~= sprt then
		self2.SetProceduralHolsterProgress(self, l_mathApproach(holsterprogress, sprt, (sprt - sprintprogress) * ft * self2.ProceduralHolsterTime * 15))
		holsterprogress = self2.GetProceduralHolsterProgress(self)
	end

	if inspectprogress ~= inspt then
		self2.SetInspectingProgress(self, l_mathApproach(inspectprogress, inspt, (inspt - inspectprogress) * ft * 10))
		inspectprogress = self2.GetInspectingProgress(self)
	end

	if self2.GetRecoilThink(self) then
		if self2.GetRecoilLoop(self) then
			-- loop or after loop

			if self2.GetRecoilLoopWait(self) < time then
				self2.SetRecoilOutProgress(self, l_mathMin(1, self2.GetRecoilOutProgress(self) + ft / self2.Primary_TFA.RecoilLUT["out"].cooldown_speed))

				if self2.GetRecoilOutProgress(self) == 1 then
					self2.SetRecoilThink(self, false)
					self2.SetRecoilLoop(self, false)
					self2.SetRecoilLoopProgress(self, 0)
					self2.SetRecoilInProgress(self, 0)
					self2.SetRecoilOutProgress(self, 0)
				end
			end
		else
			-- IN only

			if self2.GetRecoilInWait(self) < time then
				self2.SetRecoilInProgress(self, l_mathMax(0, self2.GetRecoilInProgress(self) - ft / self2.Primary_TFA.RecoilLUT["in"].cooldown_speed))

				if self2.GetRecoilInProgress(self) == 0 then
					self2.SetRecoilThink(self, false)
				end
			end
		end
	end

	if not sv_tfa_recoil_legacy:GetBool() then
		ft = l_mathClamp(ft, 0, 1)

		local punchp, punchy = self2.GetViewPunchP(self), self2.GetViewPunchY(self)

		if punchp ~= 0 or punchy ~= 0 then
			local build = l_mathMax(0, 4.5 - self2.GetPunchBuild(self))
			ft = ft * build * build

			punchp, punchy = punchp - punchp * ft, punchy - punchy * ft

			-- one thousandth of a degree: over
			self2.SetViewPunchP(self, l_ABS(punchp) < 0.001 and 0 or punchp)
			self2.SetViewPunchY(self, l_ABS(punchy) < 0.001 and 0 or punchy)
		end
	end

	self2.SpreadRatio = self2.GetSpreadRatio(self)
	self2.IronSightsProgress = ironprogress
	self2.SprintProgress = sprintprogress
	self2.WalkProgress = self2.GetWalkProgress(self)
	self2.ProceduralHolsterProgress = holsterprogress
	self2.InspectingProgress = inspectprogress

	if sp and CLIENT then
		self2.Inspecting = self2.GetCustomizing(self) --compatibility
	end

	self2.CLIronSightsProgress = ironprogress --compatibility

	-- still moving, or something will start moving again by itself
	self2.RatiosGliding = self2.GradualStamp ~= stamp or not recovering or self2.GetRecoilThink(self)
end

SWEP.Primary.IronRecoilMultiplier = 0.5 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchRecoilMultiplier = 0.65 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.JumpRecoilMultiplier = 1.3 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.WallRecoilMultiplier = 1.1 --Multiply recoil by this factor when we're changing state e.g. not completely ironsighted.  This is proportional, not inversely.
SWEP.ChangeStateRecoilMultiplier = 1.3 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.5 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
SWEP.ChangeStateAccuracyMultiplier = 1.5 --Less is more.  A change of state is when we're in the progress of doing something, like crouching or ironsighting.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.JumpAccuracyMultiplier = 2 --Less is more.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.WalkAccuracyMultiplier = 1.35 --Less is more.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.ToCrouchTime = 0.25

local mult_cvar = GetConVar("sv_tfa_spread_multiplier")
local rec_cvar = GetConVar("sv_tfa_recoil_multiplier")
local dynacc_cvar = GetConVar("sv_tfa_dynamicaccuracy")
local ccon, crec

SWEP.JumpRatio = 0

function SWEP:GetBaseSpread()
	local self2 = GetTable(self)
	return ReadStat(self, self2, "Primary.Spread") or ReadStat(self, self2, "Primary.Accuracy")
end

function SWEP:GetBaseRecoil()
	local self2 = GetTable(self)
	return ReadStat(self, self2, "Primary.Recoil")
end

function SWEP:CalculateConeRecoil()
	local dynacc = false
	local self2 = GetTable(self)
	local isr = self2.GetIronSightsProgress(self)

	if dynacc_cvar:GetBool() and (ReadStat(self, self2, "Primary.NumShots") <= 1) then
		dynacc = true
	end

	local isr_1 = l_mathClamp(isr * 2, 0, 1)
	local isr_2 = l_mathClamp((isr - 0.5) * 2, 0, 1)
	local acv = self2.GetBaseSpread(self)
	local recv = self2.GetBaseRecoil(self) * 5

	if dynacc then
		ccon = l_Lerp(isr_2, l_Lerp(isr_1, acv, acv * ReadStat(self, self2, "ChangeStateAccuracyMultiplier")), ReadStat(self, self2, "Primary.IronAccuracy"))
		crec = l_Lerp(isr_2, l_Lerp(isr_1, recv, recv * ReadStat(self, self2, "ChangeStateRecoilMultiplier")), recv * ReadStat(self, self2, "Primary.IronRecoilMultiplier"))
	else
		ccon = l_Lerp(isr, acv, ReadStat(self, self2, "Primary.IronAccuracy"))
		crec = l_Lerp(isr, recv, recv * ReadStat(self, self2, "Primary.IronRecoilMultiplier"))
	end

	local crc_1 = l_mathClamp(self2.GetCrouchingRatio(self) * 2, 0, 1)
	local crc_2 = l_mathClamp((self2.GetCrouchingRatio(self) - 0.5) * 2, 0, 1)

	if dynacc then
		ccon = l_Lerp(crc_2, l_Lerp(crc_1, ccon, ccon * ReadStat(self, self2, "ChangeStateAccuracyMultiplier")), ccon * ReadStat(self, self2, "CrouchAccuracyMultiplier"))
		crec = l_Lerp(crc_2, l_Lerp(crc_1, crec, ReadStat(self, self2, "Primary.Recoil") * ReadStat(self, self2, "ChangeStateRecoilMultiplier")), crec * ReadStat(self, self2, "CrouchRecoilMultiplier"))
	end

	local owner = GetOwner(self)
	local isply = owner:IsPlayer()
	local ovel

	if IsValid(owner) then
		if owner:IsPlayer() then
			ovel = self2.GetLastVelocity(self)
		else
			ovel = owner:GetVelocity():Length2D()
		end
	else
		ovel = 0
	end

	local vfc_1 = l_mathClamp(ovel / (isply and owner:GetWalkSpeed() or TFA.GUESS_NPC_WALKSPEED), 0, 2)

	if dynacc then
		ccon = l_Lerp(vfc_1, ccon, ccon * ReadStat(self, self2, "WalkAccuracyMultiplier"))
		crec = l_Lerp(vfc_1, crec, crec * ReadStat(self, self2, "WallRecoilMultiplier"))
	end

	local jr = self2.GetJumpRatio(self)

	if dynacc then
		ccon = l_Lerp(jr, ccon, ccon * ReadStat(self, self2, "JumpAccuracyMultiplier"))
		crec = l_Lerp(jr, crec, crec * ReadStat(self, self2, "JumpRecoilMultiplier"))
	end

	ccon = ccon * self2.GetSpreadRatio(self)

	ccon = ccon * mult_cvar:GetFloat()
	crec = crec * rec_cvar:GetFloat()

	if not isply and IsValid(owner) then
		local prof = owner:GetCurrentWeaponProficiency()

		if prof == WEAPON_PROFICIENCY_POOR then
			ccon = ccon * 8
		elseif prof == WEAPON_PROFICIENCY_AVERAGE then
			ccon = ccon * 5
		elseif prof == WEAPON_PROFICIENCY_GOOD then
			ccon = ccon * 3
		elseif prof == WEAPON_PROFICIENCY_VERY_GOOD then
			ccon = ccon * 2
		elseif prof == WEAPON_PROFICIENCY_PERFECT then
			ccon = ccon * 1.5
		end
	end

	return ccon, crec
end

