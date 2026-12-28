-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/shared/sh_main.lua
local Casino = Aeris.Casino
local CFG = Casino.Config

Casino.STATION_BITS = 6
Casino.MONEY_BITS = 16
Casino.CELL_BITS = 6
Casino.CARD_BITS = 6
Casino.HAND_BITS = 5
Casino.STOP_BITS = 5
Casino.PHASE_BITS = 2

local SEAT_SIDE = 60

local stations

function Casino:GetStations()
	if stations then return stations end

	stations = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", CFG.Models) or {}
	for id, station in ipairs(stations) do
		station.id = id
		station.kind = station.model.kind
		station.center = Casino:ToWorld(station, (station.model.mins + station.model.maxs) / 2)
	end

	return stations
end

hook.Add("InitPostEntity", "aeris/casino/read-map", function()
	Casino:GetStations()
end)

function Casino:ToWorld(station, offset)
	return (LocalToWorld(offset, angle_zero, station.pos, station.ang))
end

local function canPlay(ply)
	if not Aeris.Fight.IsTrainerPlayer(ply) or not ply:Alive() then return false end

	return not Aeris.Seats.IsBusy(ply)
end

function Casino:IsInReach(ply, station)
	return canPlay(ply) and ply:GetPos():DistToSqr(station.pos) < CFG.MaxDistance ^ 2
end

local function findFromSeat(ply)
	local anchor = ply:GetNWVector(Aeris.Seats.NW_ANCHOR)
	local nearest, nearestDistance = nil, SEAT_SIDE ^ 2
	for _, station in ipairs(Casino:GetStations()) do
		local pos = WorldToLocal(anchor, angle_zero, station.pos, station.ang)
		local mins, maxs = station.model.mins, station.model.maxs
		local gapX = pos.x - math.Clamp(pos.x, mins.x, maxs.x)
		local gapY = pos.y - math.Clamp(pos.y, mins.y, maxs.y)
		local distance = gapX ^ 2 + gapY ^ 2 + (pos.z > maxs.z and nearestDistance or 0)
		if distance < nearestDistance then
			nearest, nearestDistance = station, distance
		end
	end

	return nearest
end

function Casino:FindAt(pos)
	for _, station in ipairs(self:GetStations()) do
		if station.center:DistToSqr(pos) < CFG.MaxDistance ^ 2 then
			local offset = WorldToLocal(pos, angle_zero, station.pos, station.ang)
			if offset:WithinAABox(station.model.mins, station.model.maxs) then return station end
		end
	end
end

local function findAimed(ply)
	if ply:GetMoveType() ~= MOVETYPE_WALK or not ply:OnGround() then return end

	local eye = ply:EyePos()
	local trace = util.TraceLine({
		start = eye,
		endpos = eye + ply:GetAimVector() * CFG.Reach,
		mask = MASK_SOLID,
		filter = ply
	})

	return trace.HitWorld and Casino:FindAt(trace.HitPos) or nil
end

function Casino:Find(ply)
	if #self:GetStations() == 0 or not canPlay(ply) then return end
	if Aeris.Seats.IsSeated(ply) then return findFromSeat(ply) end

	return findAimed(ply)
end

