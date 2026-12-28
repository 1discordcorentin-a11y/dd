-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ice_trail/client/cl_effects.lua
local IceTrail = Aeris.IceTrail
local CONFIG = IceTrail.Config
local LIFT = CONFIG.SurfaceLift
local PLAYER_BITS = 8
local COORD_BITS = 16

local FROST = "particle/particle_smokegrenade"
local SPARK = "effects/yellowflare"
local SHARDS = {"effects/fleck_glass1", "effects/fleck_glass2", "effects/fleck_glass3"}
local FORM_SOUNDS = {
	"physics/glass/glass_impact_soft1.wav",
	"physics/glass/glass_impact_soft2.wav",
	"physics/glass/glass_impact_soft3.wav",
}
local MELT_SOUNDS = {
	"physics/glass/glass_strain1.wav",
	"physics/glass/glass_strain2.wav",
	"physics/glass/glass_strain3.wav",
	"physics/glass/glass_strain4.wav",
}
local BREAK_SOUND = "physics/glass/glass_sheet_break%d.wav"
local BREAK_SOUND_COUNT = 3
local FORM_INTERVAL, FORM_LEVEL, FORM_VOLUME = 0.22, 60, 0.16
local MELT_INTERVAL, MELT_LEVEL, MELT_VOLUME = 0.7, 58, 0.1
local BREAK_LEVEL, BREAK_VOLUME = 68, 0.35
local EFFECT_DISTANCE_SQR = 2200 * 2200
local FROST_CHANCE, SPARK_CHANCE = 0.55, 0.6
local SHARDS_PER_MELT, SHARDS_PER_BREAK = 2, 7
local SHARD_GRAVITY = Vector(0, 0, -500)
local FROST_COLOR = Color(214, 236, 248)

local emitter
local nextForm, nextMelt = 0, 0

local function isNear(cell)
	return EyePos():DistToSqr(Vector(cell.x, cell.y, cell.z)) < EFFECT_DISTANCE_SQR
end

local function getEmitter(pos)
	if IsValid(emitter) == false then emitter = ParticleEmitter(pos) end

	emitter:SetPos(pos)

	return emitter
end

local function playSound(path, pos, level, volume)
	sound.Play(path, pos, level, math.random(95, 125), volume)
end

local function getPoint(cell)
	local reach = CONFIG.CellSize * 0.4

	local x, y = cell.x + math.Rand(-reach, reach), cell.y + math.Rand(-reach, reach)
	local lift = Aeris.Waves and Aeris.Waves.GetPlane(x, y, cell.z) or 0

	return Vector(x, y, cell.z + LIFT + lift)
end

local function addFrost(cell, alpha)
	local pos = getPoint(cell)
	local puff = getEmitter(pos):Add(FROST, pos)
	if not puff then return end

	puff:SetVelocity(Vector(math.Rand(-14, 14), math.Rand(-14, 14), math.Rand(4, 16)))
	puff:SetDieTime(math.Rand(0.8, 1.6))
	puff:SetStartAlpha(alpha)
	puff:SetEndAlpha(0)
	puff:SetStartSize(math.Rand(6, 11))
	puff:SetEndSize(math.Rand(24, 38))
	puff:SetRoll(math.Rand(0, 360))
	puff:SetRollDelta(math.Rand(-0.4, 0.4))
	puff:SetColor(FROST_COLOR.r, FROST_COLOR.g, FROST_COLOR.b)
	puff:SetAirResistance(40)
	puff:SetLighting(true)
end

local function addSpark(cell)
	local pos = getPoint(cell)
	local spark = getEmitter(pos):Add(SPARK, pos)
	if not spark then return end

	spark:SetVelocity(Vector(math.Rand(-18, 18), math.Rand(-18, 18), math.Rand(18, 55)))
	spark:SetGravity(Vector(0, 0, -40))
	spark:SetDieTime(math.Rand(0.5, 1.1))
	spark:SetStartAlpha(220)
	spark:SetEndAlpha(0)
	spark:SetStartSize(math.Rand(1.2, 2.6))
	spark:SetEndSize(0)
	spark:SetColor(200, 235, 255)
end

local function addShards(cell, count, force)
	for _ = 1, count do
		local pos = getPoint(cell)
		local shard = getEmitter(pos):Add(SHARDS[math.random(#SHARDS)], pos)
		if not shard then return end

		shard:SetVelocity(Vector(math.Rand(-force, force), math.Rand(-force, force), math.Rand(force * 0.5, force * 1.6)))
		shard:SetGravity(SHARD_GRAVITY)
		shard:SetDieTime(math.Rand(0.35, 0.7))
		shard:SetStartAlpha(230)
		shard:SetEndAlpha(0)
		shard:SetStartSize(math.Rand(1.2, 3))
		shard:SetEndSize(0.5)
		shard:SetRoll(math.Rand(0, 360))
		shard:SetRollDelta(math.Rand(-8, 8))
		shard:SetColor(215, 240, 255)
	end
end

function IceTrail:OnCellAppeared(cell)
	if isNear(cell) == false then return end
	if math.random() < FROST_CHANCE then addFrost(cell, 90) end
	if math.random() < SPARK_CHANCE then addSpark(cell) end
	if nextForm > RealTime() then return end

	nextForm = RealTime() + FORM_INTERVAL
	playSound(FORM_SOUNDS[math.random(#FORM_SOUNDS)], cell.origin, FORM_LEVEL, FORM_VOLUME)
end

function IceTrail:OnCellMelting(cell)
	if isNear(cell) == false then return end

	addShards(cell, SHARDS_PER_MELT, 22)
	if math.random() < FROST_CHANCE then addFrost(cell, 55) end
	if nextMelt > RealTime() then return end

	nextMelt = RealTime() + MELT_INTERVAL
	playSound(MELT_SOUNDS[math.random(#MELT_SOUNDS)], cell.origin, MELT_LEVEL, MELT_VOLUME)
end

function IceTrail:OnCellBroken(cell)
	cell.fade = UnPredictedCurTime() - CONFIG.MeltTime
	if isNear(cell) then addShards(cell, SHARDS_PER_BREAK, 90) end
end

function IceTrail:PlayBreak(x, y, z)
	playSound(BREAK_SOUND:format(math.random(BREAK_SOUND_COUNT)), Vector(x, y, z), BREAK_LEVEL, BREAK_VOLUME)
end

net.Receive("aeris/ice-trail/patch", function()
	local owner = Entity(net.ReadUInt(PLAYER_BITS))
	local x, y = net.ReadInt(COORD_BITS), net.ReadInt(COORD_BITS)
	local z, isBroken = net.ReadFloat(), net.ReadBool()
	if isBroken then
		IceTrail:Break(x, y, z)
	elseif IsValid(owner) then
		IceTrail:Freeze(owner, x, y, z)
	end
end)

