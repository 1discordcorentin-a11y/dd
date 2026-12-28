-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/shared/sh_tables.lua
local CFG = Aeris.Restaurant.Config

local SAME_SEAT = 6 ^ 2
local SEAT_LIFT = Vector(0, 0, 25)

local tables

local function getNearest(points, pos, ang, target)
	local nearest, nearestDistance
	for _, point in ipairs(points) do
		local world = LocalToWorld(point, angle_zero, pos, ang)
		local distance = world:DistToSqr(target)
		if not nearest or distance < nearestDistance then nearest, nearestDistance = world, distance end
	end

	return nearest
end

local function buildTables()
	tables = {}
	local props = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", CFG.Tables)
	for _, prop in ipairs(props or {}) do
		local group = {pos = prop.pos, seats = {}}
		for _, place in ipairs(Aeris.Seats.GetPlacesNear(prop.pos + SEAT_LIFT, CFG.SeatRadius)) do
			local spot = getNearest(prop.model.spots, prop.pos, prop.ang, place.aim)
			group.seats[#group.seats + 1] = {
				anchor = place.anchor,
				spot = spot,
				yaw = place.yaw,
				stand = getNearest(prop.model.stands, prop.pos, prop.ang, spot),
				group = group
			}
		end
		tables[#tables + 1] = group
	end
end

function Aeris.Restaurant.GetTables()
	if not tables then buildTables() end

	return tables
end

function Aeris.Restaurant.GetSeat(ply)
	if not Aeris.Seats.IsSeated(ply) then return end

	local anchor = ply:GetNWVector(Aeris.Seats.NW_ANCHOR)
	for _, group in ipairs(Aeris.Restaurant.GetTables()) do
		for _, seat in ipairs(group.seats) do
			if seat.anchor:DistToSqr(anchor) < SAME_SEAT then return seat end
		end
	end
end

local function canReach(ply, seat, dish)
	if dish:GetBites() <= 0 then return false end

	local spot = dish:GetPos()
	if not seat then
		return dish:IsShared() and ply:GetPos():DistToSqr(spot) < CFG.PokemonReach ^ 2
	end
	if spot:DistToSqr(seat.spot) < SAME_SEAT then return true end

	return dish:IsShared() and spot:DistToSqr(seat.group.pos) < CFG.SeatRadius ^ 2
end

function Aeris.Restaurant.GetEatKey(ply)
	return Aeris.Fight.IsPokemonPlayer(ply) and IN_USE or IN_ATTACK
end

function Aeris.Restaurant.CanEat(ply, dish)
	if not IsValid(dish) or not ply:Alive() or ply:InPVP() then return false end

	local seat = Aeris.Restaurant.GetSeat(ply)
	if not seat and not Aeris.Fight.IsPokemonPlayer(ply) then return false end

	local weapon = ply:GetActiveWeapon()
	if seat and (not IsValid(weapon) or weapon:GetClass() ~= "keys") then return false end

	return canReach(ply, seat, dish)
end

function Aeris.Restaurant.FindDish(ply)
	local pos = ply:GetPos()
	local nearest, nearestDistance
	for _, dish in ipairs(ents.FindByClass(CFG.DishClass)) do
		local distance = dish:GetPos():DistToSqr(pos)
		if (not nearest or distance < nearestDistance) and Aeris.Restaurant.CanEat(ply, dish) then
			nearest, nearestDistance = dish, distance
		end
	end

	return nearest
end

