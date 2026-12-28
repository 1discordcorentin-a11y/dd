-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/sh_ville.lua
local MAP = "rp_aeris_v2"

function AerisArenes.IsRemoved(pos)
	for _, zone in ipairs(AerisArenes.CITY and AerisArenes.CITY.Removed or {}) do
		local isAtHeight = pos.z > zone.pos.z - zone.height and pos.z < zone.pos.z + zone.height
		if isAtHeight and pos:Distance2D(zone.pos) < zone.radius then return true end
	end

	return false
end

local function followRelief(entry, pos)
	local key = string.format("%d %d %d", math.Round(pos.x), math.Round(pos.y), math.Round(pos.z))
	local lift = AerisArenes.CITY.Relief[key]
	if not lift then return entry end

	local lifted = pos + Vector(0, 0, lift)
	if isvector(entry) then return lifted end

	local copy = table.Copy(entry)
	copy.pos = lifted

	return copy
end

function AerisArenes.ForMap(entries, added)
	local city = AerisArenes.CITY
	if not city then return entries end

	local kept = {}
	for _, entry in ipairs(entries) do
		local pos = isvector(entry) and entry or entry.pos or entry.entry
		if not pos then
			kept[#kept + 1] = entry
		elseif not AerisArenes.IsRemoved(pos) then
			kept[#kept + 1] = followRelief(entry, pos)
		end
	end

	return table.Add(kept, city[added] or {})
end

if game.GetMap() ~= MAP then return end

AerisArenes.CITY = {
	Name = "Hauteciel",
	FormerMap = "rp_aeris_v1",
	Floor = 4,
	MinZ = 1700,
	MaxZ = 9144,
	GroundZ = 6400,
	Radius = 7050,
	Grid = {origin = -16384, cell = 32768, size = 1, rows = {"C"}, caves = {}, water = {}},
	Spawn = {pos = Vector(0, 1290, 6408), angles = Angle(0, -90, 0), rings = 6},
	Fog = "aeris_brume_ville",
	Quarters = {
		{name = "Quartier des Tilleuls", from = -120},
		{name = "Quartier de l'Azur", from = 24},
		{name = "Quartier des Lilas", from = 96},
		{name = "Quartier des Braises", from = -48},
		{name = "Quartier du Soleil", from = 168}
	},
	QuarterSize = 60,
	SquareRadius = 1700,
	Clouds = {
		Z = 4850,
		Near = 5500,
		Rings = 48,
		Growth = 1.09,
		Columns = 160,
		Height = 520,
		Size = 2600,
		TextureSize = 5200,
		Turn = 0.02,
		Heaps = {
			Turn = 0.03,
			Rows = 13,
			Near = 15000,
			Growth = 1.2,
			PerRow = 13,
			Width = 0.34,
			Sink = 0.1
		},
		FadeStart = 60000,
		FadeEnd = 250000,
		MistHeight = 600,
		MistEnd = 700,
		RescueZ = 5100,
		Day = Vector(1, 1, 1),
		Dusk = Vector(1, 0.72, 0.6),
		Night = Vector(0.24, 0.3, 0.46)
	},
	Music = {
		path = "sound/aeris/music/basique/pokemon-xy-lumiosecity.mp3",
		pause = 180
	}
}

