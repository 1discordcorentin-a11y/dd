-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_quest_fish/cl_init.lua
include("shared.lua")

local FX = Aeris.Quests.FX

local GOLD = Color(255, 205, 80)
local SMOOTH, TURN_SMOOTH = 12, 9
local SINK = 17
local LEAP_HEIGHT = 74
local WIGGLE = {[0] = {7, 12}, [1] = {17, 20}, [2] = {4, 22}}
local TIRED_ROLL = 24
local SPRAY_INTERVAL = {[0] = 0.12, [1] = 0.022, [2] = 0.09}
local TWINKLE_DELAY, TWINKLE_TIME, TWINKLE_SIZE = 1.1, 0.4, 70
local BODY = 24
local SPLASH_SOUNDS = {"ambient/water/water_splash1.wav", "ambient/water/water_splash2.wav"}
local FADE_DISTANCE = 6000

function ENT:Initialize()
	Aeris.Shiny:Apply(self, "shiny")
	self:SetRenderBounds(Vector(-90, -90, -60), Vector(90, 90, 160))
	self.vShown, self.flYaw = self:GetNetworkOrigin(), self:GetNetworkAngles().y
end

function ENT:IsMine()
	return self:GetRunner() == LocalPlayer()
end

function ENT:UpdatePose()
	if self.iFrame == FrameNumber() then return end

	self.iFrame = FrameNumber()
	local flBlend = 1 - math.exp(-SMOOTH * RealFrameTime())
	self.vShown = LerpVector(flBlend, self.vShown, self:GetNetworkOrigin())
	local flTurn = math.AngleDifference(self:GetNetworkAngles().y, self.flYaw)
	self.flYaw = self.flYaw + flTurn * (1 - math.exp(-TURN_SMOOTH * RealFrameTime()))

	local flLeap = math.Clamp((CurTime() - self:GetLeapAt()) / self.LEAP_TIME, 0, 1)
	local flArc = math.sin(flLeap * math.pi)
	local flWave = Aeris.Waves.GetPlane(self.vShown.x, self.vShown.y, Aeris.Surf:GetSeaLevel())
	local tWiggle = WIGGLE[self:GetMood()]
	local flWag = math.sin(CurTime() * tWiggle[2]) * tWiggle[1]
	local bTired = self:GetMood() == self.TIRED
	self.vDrawn = self.vShown + Vector(0, 0, flWave - SINK + flArc * LEAP_HEIGHT)
	self.aDrawn = Angle(-math.cos(flLeap * math.pi) * flArc * 95, self.flYaw + flWag, bTired and
		math.sin(CurTime() * 5) * TIRED_ROLL or flTurn * 0.35)
	self.flSurface = self.vShown.z + flWave
	self:PlayLeap(flLeap)
end

function ENT:PlayLeap(flLeap)
	local bOut = flLeap > 0 and flLeap < 1
	if bOut == self.bOut then return end

	self.bOut = bOut
	local vSurface = Vector(self.vShown.x, self.vShown.y, self.flSurface)
	FX.Splash(vSurface, 26, 190)
	sound.Play(SPLASH_SOUNDS[math.random(#SPLASH_SOUNDS)], vSurface, 75, math.random(105, 125), 0.5)
end

function ENT:Draw()
	if not self:IsMine() then return end

	self:UpdatePose()
	self:SetRenderOrigin(self.vDrawn)
	self:SetRenderAngles(self.aDrawn)
	self:SetupBones()
	self:DrawModel()
	self:SetRenderOrigin()
	self:SetRenderAngles()
end

function ENT:DrawTranslucent()
	if not self:IsMine() or not self.vDrawn then return end

	local vGlow = self.vDrawn + Vector(0, 0, BODY)
	FX.DrawGlow(vGlow, 110 + math.sin(CurTime() * 4) * 12, GOLD, 0.35)
	local flTwinkle = CurTime() % TWINKLE_DELAY / TWINKLE_TIME
	if flTwinkle >= 1 then return end

	local flSeed = math.floor(CurTime() / TWINKLE_DELAY)
	local flX = util.SharedRandom("aeris/quests/x", -18, 18, flSeed)
	local vOffset = Vector(flX, util.SharedRandom("aeris/quests/y", -18, 18, flSeed), 6)
	FX.DrawStar(vGlow + vOffset, TWINKLE_SIZE * math.sin(flTwinkle * math.pi), GOLD)
end

function ENT:Think()
	if not self:IsMine() or not self.flSurface or CurTime() < (self.flNextSpray or 0) then return end
	if self.vShown:DistToSqr(EyePos()) > FADE_DISTANCE ^ 2 or self.bOut then return end

	self.flNextSpray = CurTime() + SPRAY_INTERVAL[self:GetMood()]
	local vForward = Angle(0, self.flYaw, 0):Forward()
	local vTail = Vector(self.vShown.x, self.vShown.y, self.flSurface) - vForward * 20
	local bFlee = self:GetMood() == self.FLEE
	FX.Splash(vTail, bFlee and 2 or 1, bFlee and 130 or 45)
	if math.random() > 0.35 then return end

	local vSpark = self.vDrawn + VectorRand(-20, 20)
	local oSpark = FX.Spawn("particle/particle_glow_04", vSpark, 0.9, 255, math.Rand(3, 6), 0)
	if not oSpark then return end

	oSpark:SetVelocity(Vector(0, 0, math.Rand(10, 50)))
	oSpark:SetColor(GOLD.r, GOLD.g, GOLD.b)
end

