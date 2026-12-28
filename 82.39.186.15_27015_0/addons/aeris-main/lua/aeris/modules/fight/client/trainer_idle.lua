-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/trainer_idle.lua
local FIRST_DELAY = {12, 22}
local NEXT_DELAY = {18, 40}
local INTERRUPTION_TIME = 0.2
local SKY_DISTANCE = 4000
local WARM_TEMPERATURE = 25
local FREE_WEAPON = "keys"
local RESTS = {"za_rest1", "za_rest2", "za_rest3"}
local COMBAT_REST = "za_btl_idle"
local SHELTER = "za_weather3"
local WARM_HANDS = "za_weather2"
local SUN = "za_weather1"
local WEATHER_FIDGETS = {
	bruine = SHELTER, pluie = SHELTER, orage = SHELTER, neige = WARM_HANDS, blizzard = WARM_HANDS
}

local function isOutdoor(ply)
	local start = ply:EyePos()
	local trace = util.TraceLine({
		start = start, endpos = start + Vector(0, 0, SKY_DISTANCE), mask = MASK_SOLID_BRUSHONLY
	})

	return trace.HitSky or not trace.Hit
end

local function getWeatherFidget(ply)
	if not isOutdoor(ply) then return end

	local position = ply:GetPos()
	local weather = Aeris.Weather.Get(Aeris.Weather.GetBiome(position))
	if WEATHER_FIDGETS[weather] then return WEATHER_FIDGETS[weather] end

	local isSunny = weather == "clair" and not Aeris.Weather.IsNight()

	return isSunny and Aeris.Weather.GetTemperature(position) >= WARM_TEMPERATURE and SUN or nil
end

local function pickFidget(ply)
	if ply:InPVP() then return COMBAT_REST end

	return getWeatherFidget(ply) or RESTS[math.random(#RESTS)]
end

local function hasEmptyHands(ply)
	local weapon = ply:GetActiveWeapon()

	return not IsValid(weapon) or weapon:GetClass() == FREE_WEAPON
end

function Aeris.Fight.GetTrainerFidget(ply, plyTable)
	local now = UnPredictedCurTime()
	local idle = plyTable.AerisIdle
	if not idle or now - idle.seen > INTERRUPTION_TIME or idle.isInCombat ~= ply:InPVP() then
		idle = {next = now + math.Rand(FIRST_DELAY[1], FIRST_DELAY[2]), stop = 0, isInCombat = ply:InPVP()}
		plyTable.AerisIdle = idle
	end
	idle.seen = now
	if not hasEmptyHands(ply) then return end
	if now < idle.stop then return idle.name end
	if now < idle.next then return end

	idle.name = pickFidget(ply)
	idle.stop = now + ply:SequenceDuration(ply:LookupSequence(idle.name))
	idle.next = idle.stop + math.Rand(NEXT_DELAY[1], NEXT_DELAY[2])

	return idle.name
end

