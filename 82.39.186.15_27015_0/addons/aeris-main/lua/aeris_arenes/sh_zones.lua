-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/sh_zones.lua
local SECOND_FLOOR_Z = -4080
local THIRD_FLOOR_Z = 10100
local FOREST_SLOPE = 0.57735
local FOREST_MIN_Y = 600
local SPECTRE_MIN_X = 1154

function AerisArenes.FloorAt(pos)
	local city = AerisArenes.CITY
	if city and pos.z > city.MinZ and pos.z < city.MaxZ then return city.Floor end
	if pos.z > THIRD_FLOOR_Z then return 3 end

	return pos.z > SECOND_FLOOR_Z and 2 or 1
end

function AerisArenes.ThirdFloorBiome(pos)
	if pos.y > FOREST_SLOPE * math.abs(pos.x) and pos.y > FOREST_MIN_Y then return "foret" end
	if pos.x > SPECTRE_MIN_X and pos.y < FOREST_SLOPE * pos.x then return "spectre" end

	return "marais"
end

function AerisArenes.IsInRoom(pos, name)
	local room = AerisArenes.ROOMS[name]

	return pos:WithinAABox(room.mins, room.maxs)
end

function AerisArenes.ZoneAt(pos)
	for name, room in pairs(AerisArenes.ROOMS) do
		if pos:WithinAABox(room.mins, room.maxs) then return name end
	end
end

