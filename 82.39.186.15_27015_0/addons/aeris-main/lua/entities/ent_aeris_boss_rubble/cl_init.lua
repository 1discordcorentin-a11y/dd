-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_boss_rubble/cl_init.lua
include("shared.lua")

local DUST_COUNT = 46
local DUST_SPRITE = "particle/particle_smokegrenade"
local CHIP_COUNT = 60
local CHIP_SPRITE = "effects/fleck_cement1"
local CHIP_GRAVITY = Vector(0, 0, -600)
local SPREAD = Vector(90, 200, 200)
local DEFAULT_DUST = Color(120, 110, 100)

local function randomSpot(vCenter)
	return vCenter + Vector(math.Rand(-1, 1) * SPREAD.x, math.Rand(-1, 1) * SPREAD.y, math.Rand(-1, 1) * SPREAD.z)
end

local function addDust(tEmitter, vCenter, cDust)
	local tDust = tEmitter:Add(DUST_SPRITE, randomSpot(vCenter))
	if not tDust then return end

	tDust:SetVelocity(VectorRand() * 170)
	tDust:SetAirResistance(70)
	tDust:SetDieTime(math.Rand(1.6, 3.4))
	tDust:SetStartAlpha(120)
	tDust:SetEndAlpha(0)
	tDust:SetStartSize(math.Rand(50, 90))
	tDust:SetEndSize(math.Rand(170, 280))
	tDust:SetRoll(math.Rand(0, 360))
	tDust:SetColor(cDust.r, cDust.g, cDust.b)
end

local function addChip(tEmitter, vCenter, cDust)
	local tChip = tEmitter:Add(CHIP_SPRITE, randomSpot(vCenter))
	if not tChip then return end

	tChip:SetVelocity(VectorRand() * 320 + Vector(0, 0, 160))
	tChip:SetGravity(CHIP_GRAVITY)
	tChip:SetDieTime(math.Rand(1.2, 2.2))
	tChip:SetStartAlpha(255)
	tChip:SetEndAlpha(0)
	tChip:SetStartSize(math.Rand(3, 8))
	tChip:SetEndSize(2)
	tChip:SetRoll(math.Rand(0, 360))
	tChip:SetRollDelta(math.Rand(-8, 8))
	tChip:SetColor(cDust.r, cDust.g, cDust.b)
	tChip:SetCollide(true)
	tChip:SetBounce(0.3)
end

function ENT:OnOpen(_, _, fOpenAt)
	if fOpenAt <= 0 then return end

	local tDungeon = Aeris.Bosses:GetDungeon(self:GetBossID())
	local cDust = tDungeon and tDungeon.dust or DEFAULT_DUST
	local vCenter = self:GetPos() + Vector(0, 0, SPREAD.z)
	local tEmitter = ParticleEmitter(vCenter)
	if not tEmitter then return end

	for _ = 1, DUST_COUNT do
		addDust(tEmitter, vCenter, cDust)
	end
	for _ = 1, CHIP_COUNT do
		addChip(tEmitter, vCenter, cDust)
	end
	tEmitter:Finish()
end

function ENT:Draw()
	self:DrawModel()
end

