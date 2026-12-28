-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/shared/sh_main.lua
local FLOOR_LETTERS = {
	G = "glace",
	R = "roche",
	P = "plaine",
	V = "volcan",
	D = "desert",
	O = "iles",
	C = "ville"
}

local function GridBiome(grid, pos)
	local column = math.Clamp(math.floor((pos.x - grid.origin) / grid.cell) + 1, 1, grid.size)
	local row = math.Clamp(math.floor((pos.y - grid.origin) / grid.cell) + 1, 1, grid.size)

	return FLOOR_LETTERS[grid.rows[row]:sub(column, column)]
end

function Aeris.Weather.GetElapsed()
	local cfg = Aeris.Weather.Config

	return CurTime() + GetGlobalFloat("Aeris.Weather:TimeOffset", cfg.StartHour / 24 * cfg.DayLength)
end

function Aeris.Weather.GetHour()
	return Aeris.Weather.GetElapsed() / Aeris.Weather.Config.DayLength % 1 * 24
end

function Aeris.Weather.GetDay()
	return math.floor(Aeris.Weather.GetElapsed() / Aeris.Weather.Config.DayLength)
end

function Aeris.Weather.GetMoonPhase()
	return Aeris.Weather.GetDay() % Aeris.Weather.Config.MoonPhases
end

function Aeris.Weather.GetDaylight(hour)
	local cfg = Aeris.Weather.Config
	hour = hour or Aeris.Weather.GetHour()

	local sinceDawn = (hour - cfg.DawnHour) / cfg.TwilightHours
	local untilDusk = (cfg.DuskHour - hour) / cfg.TwilightHours

	return math.Clamp(math.min(sinceDawn, untilDusk), 0, 1)
end

function Aeris.Weather.IsNight()
	return Aeris.Weather.GetDaylight() < 0.5
end

function Aeris.Weather.GetTemperature(pos)
	local biome = Aeris.Weather.GetBiome(pos)
	local info = Aeris.Weather.Config.Biomes[biome]
	local def = Aeris.Weather.Config.Types[Aeris.Weather.Get(biome)]
	local base = Lerp(Aeris.Weather.GetDaylight(), info.night, info.day)

	return math.Round(base + def.temp)
end

function Aeris.Weather.GetBiome(pos)
	local arenes = AerisArenes
	if not arenes or not arenes.BIOMES or not arenes.FloorAt then return Aeris.Weather.Config.DefaultBiome end

	local room = arenes.ROOMS[arenes.ZoneAt(pos)]
	if room and room.biome then return room.biome end

	local floor = arenes.FloorAt(pos)
	local grid = floor == 1 and arenes.BIOMES or floor == 2 and arenes.BIOMES_UPPER
	if arenes.CITY and floor == arenes.CITY.Floor then grid = arenes.CITY.Grid end
	if not grid then return Aeris.Weather.Config.DefaultBiome end

	return GridBiome(grid, pos) or Aeris.Weather.Config.DefaultBiome
end

function Aeris.Weather.Get(biome)
	return GetGlobalString("Aeris.Weather:" .. biome, "clair")
end

local function ArcDirection(progress, tilt, yaw)
	local angle = progress * math.pi
	local dir = Vector(math.cos(angle), tilt, math.sin(angle))
	dir:Normalize()
	dir:Rotate(Angle(0, yaw, 0))

	return dir
end

local function GetSunTimes()
	local cfg = Aeris.Weather.Config
	local half = cfg.TwilightHours * 0.5

	return cfg.DawnHour + half, cfg.DuskHour - half
end

function Aeris.Weather.GetSunDirection(hour)
	hour = hour or Aeris.Weather.GetHour()

	local cfg = Aeris.Weather.Config
	local rise, set = GetSunTimes()

	return ArcDirection((hour - rise) / (set - rise), cfg.SunTilt, cfg.SunYaw)
end

function Aeris.Weather.GetMoonDirection(hour)
	hour = hour or Aeris.Weather.GetHour()

	local rise, set = GetSunTimes()
	local nightLength = 24 - (set - rise)
	local moon = Aeris.Weather.Config.Moon

	return ArcDirection((hour - set) % 24 / nightLength, moon.Tilt, moon.Yaw)
end

