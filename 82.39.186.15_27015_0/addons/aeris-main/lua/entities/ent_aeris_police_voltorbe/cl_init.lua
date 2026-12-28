-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_police_voltorbe/cl_init.lua
include("shared.lua")

local CFG = Aeris.PoliceStun.Config

local RENDER_BOUNDS = Vector(900, 900, 900)
local SPIN_SPEED = 900
local HOP_HEIGHT = 30
local HOP_TIME = 0.35
local HOVER_AMPLITUDE = 1.5
local RECALL_TIME = 0.45
local BALL_SCALE = 1.35
local BURST_TIME = 0.55
local LINK_TIME = 0.6
local SPARKS, SPARK_LENGTH = 6, 20
local TRAIL_LENGTH, TRAIL_WIDTH = 0.12, 7
local TRAIL_SEGMENTS = 8
local LIGHT_SIZE, LIGHT_BRIGHTNESS = 240, 0.8

local FIRST_PERSON_HAND = Vector(30, -12, -14)

local MAT_TRAIL = Material("trails/laser")
local MAT_GLOW = Material("sprites/light_glow02_add")
local COLOR_ELEC = Color(255, 222, 70)
local COLOR_RECALL = Color(120, 200, 255)

function ENT:Initialize()
	self:SetRenderBounds(-RENDER_BOUNDS, RENDER_BOUNDS)
end

function ENT:Think()
	local tLight = DynamicLight(self:EntIndex())
	if not tLight then return end

	tLight.pos = self:GetPos()
	tLight.r, tLight.g, tLight.b = COLOR_ELEC.r, COLOR_ELEC.g, COLOR_ELEC.b
	tLight.brightness = LIGHT_BRIGHTNESS
	tLight.size = LIGHT_SIZE
	tLight.decay = 1000
	tLight.dietime = CurTime() + 0.1
end

function ENT:DrawFlight()
	local vPos, flProgress = self:GetFlightPos()
	local flTrail = TRAIL_LENGTH / self:GetArcDuration()
	local vStart, vEnd, flHeight = self:GetArcStart(), self:GetArcEnd(), self:GetArcHeight()

	render.SetMaterial(MAT_TRAIL)
	render.StartBeam(TRAIL_SEGMENTS + 1)
	for i = 0, TRAIL_SEGMENTS do
		local flAt = math.max(flProgress - flTrail * (1 - i / TRAIL_SEGMENTS), 0)
		local vPoint = Aeris.PoliceStun.GetArcPos(vStart, vEnd, flHeight, flAt)
		render.AddBeam(vPoint, TRAIL_WIDTH * i / TRAIL_SEGMENTS, i / TRAIL_SEGMENTS, COLOR_ELEC)
	end
	render.EndBeam()

	local aSpin = (vEnd - vStart):Angle()
	aSpin:RotateAroundAxis(aSpin:Right(), -(CurTime() - self:GetLaunchTime()) * SPIN_SPEED)
	Aeris.PoliceStun.DrawBall(vPos, aSpin, BALL_SCALE)
	self:DrawSparks(vPos, 0.6)
end

function ENT:DrawSparks(vPos, flPower)
	for _ = 1, math.ceil(SPARKS * flPower) do
		Aeris.PoliceStun.DrawBolt(vPos, vPos + VectorRand() * SPARK_LENGTH, 2 * flPower, 0.25)
	end
end

local function getFacing(self, vPos)
	local pTarget = self:GetStunTarget()
	local vLook = IsValid(pTarget) and pTarget:GetPos() - vPos or self:GetArcEnd() - self:GetArcStart()

	return Angle(0, vLook:Angle().y, 0)
end

local function getRecallPos(pOfficer)
	if pOfficer ~= LocalPlayer() or pOfficer:ShouldDrawLocalPlayer() then return pOfficer:WorldSpaceCenter() end

	return LocalToWorld(FIRST_PERSON_HAND, angle_zero, EyePos(), EyeAngles())
end

function ENT:DrawRecall(vPos, flRecall)
	local pOfficer = self:GetOwner()
	if not IsValid(pOfficer) then return end

	render.SetMaterial(MAT_TRAIL)
	render.DrawBeam(vPos, getRecallPos(pOfficer), 8 * (1 - flRecall), 0, 1, COLOR_RECALL)
	render.SetMaterial(MAT_GLOW)
	render.DrawSprite(vPos, 50 * (1 - flRecall), 50 * (1 - flRecall), COLOR_RECALL)
end

function ENT:DrawImpact()
	local flElapsed = CurTime() - self:GetImpactTime()
	local flHop = math.ease.OutBack(math.Clamp(flElapsed / HOP_TIME, 0, 1))
	local flRecall = math.Clamp((flElapsed - CFG.ImpactLifetime + RECALL_TIME) / RECALL_TIME, 0, 1)
	local flHover = math.sin(flElapsed * 14) * HOVER_AMPLITUDE
	local vPos = self:GetImpactPos() + Vector(0, 0, HOP_HEIGHT * flHop + flHover)

	if flRecall > 0 then
		self:DrawRecall(vPos, flRecall)
	else
		self:DrawSparks(vPos, 1)
	end

	if flRecall < 1 then
		Aeris.PoliceStun.DrawBall(vPos, getFacing(self, vPos), BALL_SCALE * (1 - flRecall))
	end

	if flElapsed < BURST_TIME then
		Aeris.PoliceStun.DrawBurst(self:GetImpactPos(), flElapsed / BURST_TIME)
	end

	local pTarget = self:GetStunTarget()
	if IsValid(pTarget) and flElapsed < LINK_TIME then
		Aeris.PoliceStun.DrawBolt(vPos, pTarget:WorldSpaceCenter(), 9 * (1 - flElapsed / LINK_TIME), 0.12)
		Aeris.PoliceStun.DrawBolt(vPos, pTarget:WorldSpaceCenter(), 5 * (1 - flElapsed / LINK_TIME), 0.2)
	end
end

function ENT:DrawTranslucent()
	if self:GetLaunchTime() == 0 then return end

	if self:GetImpactTime() > 0 then
		self:DrawImpact()
	else
		self:DrawFlight()
	end
end

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

