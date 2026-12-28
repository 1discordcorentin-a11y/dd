-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/farm/client/effects.lua
local HIT_CHIPS = 9
local BREAK_CHIPS = 26
local HIT_DUST = 2
local BREAK_DUST = 7
local CHIP_SPEED = 95
local BREAK_SPEED = 150
local CHIP_GRAVITY = Vector(0, 0, -520)
local DUST_SPRITE = "particle/particle_smokegrenade"
local DUST_COLOR = Color(150, 140, 128)
local MAX_DISTANCE = 1500 ^ 2
local ORE_CHIP_RATIO = 0.65
local INDEX_BITS = 5

local function addChip(emitter, pos, normal, ore, speed)
	local isOre = math.random() < ORE_CHIP_RATIO
	local style = Aeris.Farm.Rocks.Materials[isOre and ore.material or "pierre"]
	local color = isOre and ore.color or DUST_COLOR
	local chip = emitter:Add(style.particle, pos + VectorRand() * 4)
	if not chip then return end

	local size = math.Rand(0.8, 2.2)
	chip:SetVelocity((normal + VectorRand() * 0.75) * speed * math.Rand(0.5, 1.2))
	chip:SetGravity(CHIP_GRAVITY)
	chip:SetDieTime(math.Rand(0.6, 1.3))
	chip:SetStartAlpha(255)
	chip:SetEndAlpha(0)
	chip:SetStartSize(size)
	chip:SetEndSize(size * 0.6)
	chip:SetRoll(math.Rand(0, 360))
	chip:SetRollDelta(math.Rand(-9, 9))
	chip:SetColor(color.r, color.g, color.b)
	chip:SetCollide(true)
	chip:SetBounce(0.35)
end

local function addDust(emitter, pos, normal, broken)
	local dust = emitter:Add(DUST_SPRITE, pos + VectorRand() * (broken and 14 or 3))
	if not dust then return end

	dust:SetVelocity(normal * 22 + VectorRand() * 14)
	dust:SetAirResistance(60)
	dust:SetDieTime(math.Rand(0.5, 1))
	dust:SetStartAlpha(broken and 70 or 45)
	dust:SetEndAlpha(0)
	dust:SetStartSize(broken and 12 or 5)
	dust:SetEndSize(broken and 34 or 15)
	dust:SetRoll(math.Rand(0, 360))
	dust:SetColor(DUST_COLOR.r, DUST_COLOR.g, DUST_COLOR.b)
end

net.Receive("Aeris.Farm:RockImpact", function()
	local ore = Aeris.Farm.Rocks.Ores[Aeris.Farm.Rocks.OreKeys[net.ReadUInt(INDEX_BITS)]]
	local pos = net.ReadVector()
	local normal = net.ReadNormal()
	local broken = net.ReadBool()
	if not ore or EyePos():DistToSqr(pos) > MAX_DISTANCE then return end

	local emitter = ParticleEmitter(pos)
	if not emitter then return end

	for _ = 1, broken and BREAK_CHIPS or HIT_CHIPS do
		addChip(emitter, pos, normal, ore, broken and BREAK_SPEED or CHIP_SPEED)
	end
	for _ = 1, broken and BREAK_DUST or HIT_DUST do
		addDust(emitter, pos, normal, broken)
	end
	emitter:Finish()
end)

