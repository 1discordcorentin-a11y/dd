-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_particles.lua
local State = Aeris.Weather.State

local RAIN_MATERIAL = CreateMaterial("AerisWeatherRain", "UnlitGeneric", {
	["$basetexture"] = "particle/water/waterdrop_001a",
	["$translucent"] = 1,
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1
})
local SNOW_MATERIAL = "particle/snow"
local SPLASH_MATERIAL = CreateMaterial("AerisWeatherSplash", "UnlitGeneric", {
	["$basetexture"] = "particle/water/watersplash_001a",
	["$translucent"] = 1,
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1
})
local MIST_MATERIALS = {
	"particle/smokesprites_0001",
	"particle/smokesprites_0002",
	"particle/smokesprites_0003",
	"particle/smokesprites_0004"
}

local RAIN_RATE = 700
local SNOW_RATE = 260
local RAIN_SPEED = 1100
local RAIN_WIND = 350
local SNOW_WIND = 220
local SPLASH_CHANCE = 0.35
local SNOW_LINGER = 2
local MIST_INTERVAL = 0.25
local MIST_RADIUS = 700
local MIST_MIN_FOG = 0.3
local BREATH_INTERVAL = 2.5
local BREATH_RANGE = 600
local BREATH_TEMPERATURE = 3

local emitter
local nextMist = 0
local nextBreath = 0

local function OnRainCollide(particle, hitPos, hitNormal)
	particle:SetDieTime(0)
	if math.random() > SPLASH_CHANCE then return end

	local splash = emitter:Add(SPLASH_MATERIAL, hitPos + hitNormal)
	if not splash then return end

	splash:SetDieTime(0.25)
	splash:SetStartAlpha(110)
	splash:SetEndAlpha(0)
	splash:SetStartSize(1)
	splash:SetEndSize(7)
	splash:SetRoll(math.Rand(0, 360))
end

local function OnSnowCollide(particle)
	particle:SetVelocity(vector_origin)
	particle:SetGravity(vector_origin)
	particle:SetEndAlpha(0)
	particle:SetRollDelta(0)
	particle:SetLifeTime(0)
	particle:SetDieTime(SNOW_LINGER)
end

local function EmitRain(pos)
	local particle = emitter:Add(RAIN_MATERIAL, pos)
	if not particle then return end

	particle:SetVelocity(State.windVector * RAIN_WIND - Vector(0, 0, RAIN_SPEED))
	particle:SetDieTime(2)
	particle:SetStartAlpha(90)
	particle:SetEndAlpha(90)
	particle:SetStartSize(0.8)
	particle:SetEndSize(0.8)
	particle:SetStartLength(45)
	particle:SetEndLength(45)
	particle:SetCollide(true)
	particle:SetCollideCallback(OnRainCollide)
end

local function EmitSnow(pos)
	local particle = emitter:Add(SNOW_MATERIAL, pos)
	if not particle then return end

	local size = math.Rand(1.5, 3.5)
	local drift = Vector(math.Rand(-40, 40), math.Rand(-40, 40), -110)

	particle:SetVelocity(State.windVector * SNOW_WIND + drift)
	particle:SetDieTime(8)
	particle:SetStartAlpha(230)
	particle:SetEndAlpha(230)
	particle:SetStartSize(size)
	particle:SetEndSize(size)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetRollDelta(math.Rand(-1, 1))
	particle:SetCollide(true)
	particle:SetCollideCallback(OnSnowCollide)
end

local function Emit(rate, fn)
	local columns = State.columns
	if rate <= 0 or #columns == 0 then return end

	local count = math.floor(rate * FrameTime() + math.random())

	for _ = 1, count do
		local column = columns[math.random(#columns)]
		fn(column + Vector(math.Rand(-20, 20), math.Rand(-20, 20), 0))
	end
end

local function EmitMist(eye)
	if State.fog < MIST_MIN_FOG or CurTime() < nextMist then return end

	nextMist = CurTime() + MIST_INTERVAL

	local start = eye + Vector(math.Rand(-MIST_RADIUS, MIST_RADIUS), math.Rand(-MIST_RADIUS, MIST_RADIUS), 0)
	local tr = util.TraceLine({
		start = start,
		endpos = start - Vector(0, 0, 1000),
		mask = MASK_SOLID_BRUSHONLY
	})
	if not tr.Hit or tr.StartSolid then return end

	local particle = emitter:Add(MIST_MATERIALS[math.random(#MIST_MATERIALS)], tr.HitPos + Vector(0, 0, 40))
	if not particle then return end

	local shade = 90 + 140 * State.daylight

	particle:SetVelocity(State.windVector * 30)
	particle:SetDieTime(10)
	particle:SetStartAlpha(0)
	particle:SetEndAlpha(0)
	particle:SetStartSize(math.Rand(150, 250))
	particle:SetEndSize(math.Rand(250, 350))
	particle:SetColor(shade, shade, shade)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetRollDelta(math.Rand(-0.1, 0.1))
	particle:SetNextThink(CurTime())
	particle:SetThinkFunction(function(part)
		local life = part:GetLifeTime() / part:GetDieTime()
		local alpha = math.sin(life * math.pi) * 35 * State.fog

		part:SetStartAlpha(alpha)
		part:SetEndAlpha(alpha)
		part:SetNextThink(CurTime() + 0.1)
	end)
end

local function EmitBreath(ply)
	local forward = ply:EyeAngles():Forward()
	local mouth = ply:EyePos() + forward * 8 - Vector(0, 0, 4)
	local particle = emitter:Add(MIST_MATERIALS[math.random(#MIST_MATERIALS)], mouth)
	if not particle then return end

	particle:SetVelocity(forward * 25 + ply:GetVelocity() * 0.8)
	particle:SetDieTime(1.5)
	particle:SetStartAlpha(45)
	particle:SetEndAlpha(0)
	particle:SetStartSize(2)
	particle:SetEndSize(12)
	particle:SetColor(240, 240, 245)
	particle:SetAirResistance(60)
end

local function UpdateBreath(eye)
	if CurTime() < nextBreath then return end

	nextBreath = CurTime() + BREATH_INTERVAL

	local localPlayer = LocalPlayer()

	for _, ply in player.Iterator() do
		if not ply:Alive() or ply:EyePos():DistToSqr(eye) > BREATH_RANGE * BREATH_RANGE then continue end
		if ply == localPlayer and not ply:ShouldDrawLocalPlayer() then continue end
		if Aeris.Weather.GetTemperature(ply:GetPos()) > BREATH_TEMPERATURE then continue end

		timer.Simple(math.Rand(0, BREATH_INTERVAL), function()
			if IsValid(ply) and emitter then EmitBreath(ply) end
		end)
	end
end

hook.Add("Think", "Aeris.Weather.Particles", function()
	local eye = State.eye
	if not eye then return end

	emitter = emitter or ParticleEmitter(eye)
	emitter:SetPos(eye)

	Emit(State.rain * RAIN_RATE, EmitRain)
	Emit(State.snow * SNOW_RATE, EmitSnow)
	EmitMist(eye)
	UpdateBreath(eye)
end)

