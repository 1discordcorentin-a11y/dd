-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_rocket_crate/cl_init.lua
include("shared.lua")

local Parachute = include("cl_parachute.lua")

local ROPE_LENGTH = 210
local AXIS_PITCH, AXIS_ROLL = Vector(0, 1, 0), Vector(1, 0, 0)
local SWAY_ANGLE = 9
local SWAY_SPEED = 1.5
local BRAKE = 1.35
local COLLAPSE_TIME = 1.6
local COLLAPSE_DRIFT = Vector(130, 60, 0)
local BADGE_RED = Color(214, 28, 48)
local BADGE_WHITE = Color(245, 242, 240)
local BADGE_SCALE = 0.1
local BADGE_SIZE = 330
local BADGE_LIFT = 5
local BODY_COLOR = Color(74, 62, 72)
local FLARE_DELAY = 0.07
local FLARE_DISTANCE = 9000
local FLARE_SMOKE = "particle/smokesprites_0007"
local COIN_COLOR = Color(255, 205, 70)
local COIN_COUNT = 70
local RING_LIFT = 6
local PULSE_SPEED = 4
local LAND_SOUND = "physics/metal/metal_large_debris2.wav"
local WIND_SOUND = "ambient/wind/wind_hit1.wav"

function ENT:Initialize()
	self:SetRenderBounds(Vector(-300, -300, -80), Vector(300, 300, 700))
	self:SetColor(BODY_COLOR)
	self.flTop = self:GetTop()
end

function ENT:GetTop()
	local tTrace = util.TraceLine({
		start = self:GetNetworkOrigin() + Vector(0, 0, 60),
		endpos = self:GetNetworkOrigin() + Vector(0, 0, self:GetKind().FallHeight),
		mask = MASK_SOLID_BRUSHONLY,
	})

	return tTrace.HitPos.z - self:GetNetworkOrigin().z
end

function ENT:GetDrop()
	local flLeft = (self:GetLandAt() - CurTime()) / self:GetKind().FallTime

	return self.flTop * math.Clamp(flLeft, 0, 1) ^ BRAKE
end

function ENT:GetSway()
	local flAir = math.Clamp((self:GetLandAt() - CurTime()) / 1.2, 0, 1)
	local flTime = CurTime() * SWAY_SPEED

	return Angle(math.sin(flTime) * SWAY_ANGLE * flAir, 0, math.cos(flTime * 0.8) * SWAY_ANGLE * flAir)
end

local function drawBadge(vPos, aFace)
	local RNDX = Argon.RNDX
	cam.Start3D2D(vPos, aFace, BADGE_SCALE)
		RNDX.DrawCircle(0, 0, BADGE_SIZE, BADGE_WHITE)
		RNDX.DrawCircle(0, 0, BADGE_SIZE * 0.9, BADGE_RED)
		draw.SimpleText("R", Aeris:Font(280, "ExtraBold"), 0, 0, BADGE_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:Place()
	local vPos = self:GetNetworkOrigin() + Vector(0, 0, self:GetDrop())
	local aSway = self:GetSway()
	local aCrate = self:GetNetworkAngles()
	aCrate:RotateAroundAxis(AXIS_PITCH, aSway.p)
	aCrate:RotateAroundAxis(AXIS_ROLL, aSway.r)
	self:SetRenderOrigin(vPos)
	self:SetRenderAngles(aCrate)
	self.vCrate, self.aCrate = vPos, aCrate
end

function ENT:Draw()
	if not self.vCrate then return end

	self:SetupBones()
	self:DrawModel()

	local flLanded = CurTime() - self:GetLandAt()
	if flLanded > COLLAPSE_TIME then return end

	local flCollapse = math.Clamp(flLanded / COLLAPSE_TIME, 0, 1)
	local aSway = self:GetSway()
	local vHook = self.vCrate + self.aCrate:Up() * self:OBBMaxs().z
	local vUp = Angle(aSway.p, 0, aSway.r):Up()
	local vChute = vHook + vUp * ROPE_LENGTH * (1 - flCollapse ^ 2) + COLLAPSE_DRIFT * flCollapse
	Parachute.Draw(vHook, vChute, Angle(aSway.p + flCollapse * 35, 0, aSway.r), flCollapse)
end

function ENT:DrawBadges()
	if not Argon.RNDX or EyePos():DistToSqr(self:GetNetworkOrigin()) > FLARE_DISTANCE ^ 2 then return end

	local vMins, vMaxs = self:OBBMins(), self:OBBMaxs()
	local vCenter = (vMins + vMaxs) / 2
	for iSide = 0, 1 do
		local iSign = iSide == 0 and 1 or -1
		local vFace = LocalToWorld(
			Vector(iSign * (vMaxs.x - vMins.x) * 0.5 + vCenter.x + iSign * 0.8, vCenter.y, vCenter.z + BADGE_LIFT), angle_zero,
			self.vCrate, self.aCrate
		)
		local _, aFace = LocalToWorld(vector_origin, Angle(0, iSide * 180 + 90, 90), vector_origin, self.aCrate)
		drawBadge(vFace, aFace)
	end
end

function ENT:DrawTranslucent()
	if not self.vCrate then return end

	self:DrawBadges()
	if not self:HasLanded() or self:GetOpenedAt() > 0 then return self:DrawTreasure() end

	local FX = Aeris.MiniEvents.FX
	local tKind = self:GetKind()
	self.tRing = self.tRing or FX.BuildGroundRing(self:GetNetworkOrigin(), tKind.ZoneRadius, RING_LIFT)
	local bHeld = IsValid(self:GetHolder())
	local flPulse = 0.65 + 0.35 * math.sin(CurTime() * PULSE_SPEED)
	FX.DrawGroundRing(self.tRing, 26, tKind.color, bHeld and 1 or flPulse * 0.6, 1)
	if bHeld then FX.DrawGroundRing(self.tRing, 44, COIN_COLOR, 1, self:GetElapsedTime() / tKind.OpenTime) end
end

function ENT:DrawTreasure()
	if self:GetOpenedAt() == 0 then return end

	local FX = Aeris.MiniEvents.FX
	local flAge = CurTime() - self:GetOpenedAt()
	local flPower = math.Clamp(flAge * 3, 0, 1) * math.Clamp((5 - flAge) / 2, 0, 1)
	FX.DrawPillar(self:WorldSpaceCenter(), 620, 90, COIN_COLOR, flPower * 0.55)
	FX.DrawGlow(self:WorldSpaceCenter() + Vector(0, 0, 45), 170 * flPower, COIN_COLOR, flPower * 0.6)
end

function ENT:EmitFlare(FX)
	if CurTime() < (self.flNextFlare or 0) then return end
	if EyePos():DistToSqr(self:GetNetworkOrigin()) > FLARE_DISTANCE ^ 2 then return end

	self.flNextFlare = CurTime() + FLARE_DELAY
	local vPos = (self.vCrate or self:GetNetworkOrigin()) + Vector(0, 0, 30)
	local oSmoke = FX.Spawn(FLARE_SMOKE, vPos, math.Rand(3, 4.5), 170, 14, math.Rand(90, 140))
	if not oSmoke then return end

	oSmoke:SetVelocity(Vector(math.Rand(6, 26), math.Rand(-10, 14), math.Rand(120, 170)))
	oSmoke:SetRoll(math.Rand(0, 360))
	oSmoke:SetRollDelta(math.Rand(-0.5, 0.5))
	oSmoke:SetColor(math.Rand(190, 225), 26, 42)
end

function ENT:Think()
	self:Place()
	local FX = Aeris.MiniEvents.FX
	local bLanded = self:HasLanded()
	if bLanded and not self.bLandShown then
		self.bLandShown = true
		if CurTime() - self:GetLandAt() < 1 then
			FX.Dust(self:GetNetworkOrigin(), 26, 330)
			sound.Play(LAND_SOUND, self:GetNetworkOrigin(), 95, 80, 1)
			util.ScreenShake(self:GetNetworkOrigin(), 7, 30, 0.7, 1500)
		end
	elseif not bLanded and not self.bWindShown then
		self.bWindShown = true
		sound.Play(WIND_SOUND, self:GetNetworkOrigin(), 90, 90, 0.7)
	end

	if self:GetOpenedAt() == 0 then return self:EmitFlare(FX) end
	if self.bOpenShown then return end

	self.bOpenShown = true
	FX.Coins(self:WorldSpaceCenter(), COIN_COUNT)
	FX.Shockwave(self:GetNetworkOrigin(), 420, COIN_COLOR, 0)
end

