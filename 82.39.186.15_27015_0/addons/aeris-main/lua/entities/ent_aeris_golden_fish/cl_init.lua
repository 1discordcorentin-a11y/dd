-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_golden_fish/cl_init.lua
include("shared.lua")

local GOLD = Color(255, 200, 60)
local GOLD_TINT = {1.2, 1.05, 0.7}
local HOP_HEIGHT, HOP_TIME, HOP_REST = 46, 0.62, 0.35
local OVERHEAD_LIFT = Vector(0, 0, 34)
local BOB_HEIGHT, BOB_SPEED = 5, 3
local WRIGGLE_ANGLE, WRIGGLE_SPEED = 16, 11
local SPARK_DELAY = 0.045
local SPARK_DISTANCE = 4500
local PILLAR_HEIGHT, PILLAR_WIDTH = 1500, 70
local LIGHT_SIZE = 260
local TWINKLE_DELAY, TWINKLE_TIME, TWINKLE_SIZE = 1.4, 0.35, 90
local WIN_COINS = 80
local SPLASH_SOUND = "ambient/water/water_splash1.wav"

function ENT:Initialize()
	self:SetRenderBounds(Vector(-120, -120, -60), Vector(120, 120, PILLAR_HEIGHT))
end

function ENT:GetShownPos()
	local ply = self:GetCarrier()
	if IsValid(ply) and not ply:IsDormant() then
		local flBob = math.sin(CurTime() * BOB_SPEED) * BOB_HEIGHT

		return Aeris.Bones:GetDisplayOverheadPos(ply) + OVERHEAD_LIFT + Vector(0, 0, flBob)
	end

	return self:GetNetworkOrigin()
end

function ENT:GetHop()
	local flCycle = (CurTime() + self:EntIndex()) % (HOP_TIME + HOP_REST)

	return math.Clamp(flCycle / HOP_TIME, 0, 1), math.floor((CurTime() + self:EntIndex()) / (HOP_TIME + HOP_REST))
end

function ENT:GetPose()
	local vPos = self:GetShownPos()
	if self:IsCarried() then
		local flWriggle = math.sin(CurTime() * WRIGGLE_SPEED) * WRIGGLE_ANGLE

		return vPos, Angle(flWriggle * 0.5, CurTime() * 50 % 360, flWriggle)
	end

	local flPart, iHop = self:GetHop()
	local flRise = math.sin(flPart * math.pi)
	local flYaw = util.SharedRandom("aeris/mini_events/hop", 0, 360, iHop)
	vPos.z = vPos.z + flRise * HOP_HEIGHT + 8

	return vPos, Angle(math.sin(flPart * math.pi * 2) * 40, flYaw + flPart * 90, 82 * (1 - flRise))
end

function ENT:Draw()
	if self:GetWonAt() > 0 then return end

	self:SetupBones()
	render.SetColorModulation(GOLD_TINT[1], GOLD_TINT[2], GOLD_TINT[3])
	self:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

function ENT:DrawTranslucent()
	if not self.vShown or self:GetWonAt() > 0 then return end

	local FX = Aeris.MiniEvents.FX
	local flPulse = 0.8 + 0.2 * math.sin(CurTime() * 5)
	FX.DrawPillar(self.vShown, PILLAR_HEIGHT, PILLAR_WIDTH, GOLD, 0.6 * flPulse)
	FX.DrawGlow(self.vShown, 150 * flPulse, GOLD, 0.5)
	local flTwinkle = CurTime() % TWINKLE_DELAY / TWINKLE_TIME
	if flTwinkle < 1 then
		FX.DrawStar(self.vShown + Vector(0, 0, 14), TWINKLE_SIZE * math.sin(flTwinkle * math.pi), GOLD)
	end
end

function ENT:Think()
	local FX = Aeris.MiniEvents.FX
	if self:GetWonAt() > 0 then
		if self.bWinShown then return end

		self.bWinShown = true
		FX.Coins(self:GetShownPos(), WIN_COINS)
		FX.Shockwave(self:GetShownPos(), 360, GOLD, 0)

		return
	end

	local vPos, aPose = self:GetPose()
	self:SetRenderOrigin(vPos)
	self:SetRenderAngles(aPose)
	self.vShown = vPos
	if EyePos():DistToSqr(vPos) > SPARK_DISTANCE ^ 2 then return end

	FX.Light(self:EntIndex(), vPos, GOLD, LIGHT_SIZE, 0.5)
	self:PlayHop(vPos)
	if CurTime() < (self.flNextSpark or 0) then return end

	self.flNextSpark = CurTime() + SPARK_DELAY
	local vSpark = vPos + VectorRand(-20, 20)
	local oSpark = FX.Spawn("particle/particle_glow_04", vSpark, math.Rand(0.6, 1.4), 255, math.Rand(3, 7), 0)
	if not oSpark then return end

	oSpark:SetVelocity(VectorRand(-20, 20))
	oSpark:SetGravity(Vector(0, 0, -70))
	oSpark:SetColor(255, math.random(180, 230), math.random(60, 130))
end

function ENT:PlayHop(vPos)
	local _, iHop = self:GetHop()
	if self:IsCarried() or self.iLastHop == iHop then return end

	self.iLastHop = iHop
	sound.Play(SPLASH_SOUND, vPos, 65, math.random(130, 150), 0.25)
end

