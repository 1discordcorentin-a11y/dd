-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/spawnpoint/shared/config.lua
Aeris.Spawnpoint.Config = {
	Pos = Vector(-8373.986328, -3667.919434, -7865.843750),
	Angle = Angle(0, 0, 0),
	Delay = 0.1,
	Spacing = 50,
	MaxRings = 10,
	HeightTolerance = 72
}

local city = AerisArenes.CITY
if city then
	Aeris.Spawnpoint.Config.Pos = city.Spawn.pos
	Aeris.Spawnpoint.Config.Angle = city.Spawn.angles
	Aeris.Spawnpoint.Config.MaxRings = city.Spawn.rings
end

