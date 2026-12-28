-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/seats/shared/sh_main.lua
local CFG = Aeris.Seats.Config

local NW_POSE = "Aeris.Seats.Pose"
local NW_YAW = "Aeris.Seats.Yaw"
local NW_ANCHOR = "Aeris.Seats.Anchor"

local UP = Vector(0, 0, 1)
local AIM_LIFT = UP * CFG.AimHeight
local SAME_PLACE = 6 ^ 2
local MAX_WATER_LEVEL = 1
local PROP_TEXTURE = "**studio**"

Aeris.Seats.NW_POSE = NW_POSE
Aeris.Seats.NW_YAW = NW_YAW
Aeris.Seats.NW_ANCHOR = NW_ANCHOR

function Aeris.Seats.GetPose(ply)
	return CFG.Poses[ply:GetNWInt(NW_POSE)]
end

function Aeris.Seats.IsSeated(ply)
	return Aeris.Seats.GetPose(ply) ~= nil
end

function Aeris.Seats.GetSitPos(place, pose)
	local forward = math.max(pose.back, place.depth - pose.calf)

	return place.anchor + Angle(0, place.yaw, 0):Forward() * forward - UP * (pose.height or CFG.SitHeight)
end

local function addRow(places, model, pos, ang, yaw, entity)
	local localYaw = Angle(0, yaw, 0)
	local depth = model.front - model.back
	local _, worldAngle = LocalToWorld(vector_origin, localYaw, pos, ang)
	for _, side in ipairs(model.places) do
		local offset = Vector(model.back, side, model.height)
		offset:Rotate(localYaw)
		local anchor = LocalToWorld(offset, angle_zero, pos, ang)
		places[#places + 1] = {
			anchor = anchor,
			yaw = worldAngle.y,
			depth = depth,
			aim = anchor + worldAngle:Forward() * depth / 2 + AIM_LIFT,
			entity = entity
		}
	end
end

local function addPlaces(places, model, pos, ang, entity)
	if ang:Up().z < CFG.MinUp then return end

	for _, yaw in ipairs(model.yaws or {model.yaw or 0}) do
		addRow(places, model, pos, ang, yaw, entity)
	end
end

local mapPlaces

local function getMapPlaces()
	if mapPlaces then return mapPlaces end

	mapPlaces = {}
	local props = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", CFG.Models)
	if not props then
		print("[Aeris Seats] Chaises de la map illisibles :", game.GetMap())

		return mapPlaces
	end

	for _, prop in ipairs(props) do
		addPlaces(mapPlaces, prop.model, prop.pos, prop.ang)
	end

	return mapPlaces
end

hook.Add("InitPostEntity", "aeris/seats/read-map", function()
	getMapPlaces()
end)

local function isFurniture(entity)
	return entity:GetClass() == CFG.FurnitureClass and not entity:GetCarried()
end

local function getFurniturePlaces(pos, radius)
	local places = {}
	for _, entity in ipairs(ents.FindInSphere(pos, radius)) do
		local model = CFG.Models[entity:GetModel()]
		if model and isFurniture(entity) then
			addPlaces(places, model, entity:GetPos(), entity:GetAngles(), entity)
		end
	end

	return places
end

function Aeris.Seats.IsTaken(place)
	for _, ply in player.Iterator() do
		if Aeris.Seats.IsSeated(ply) and ply:GetNWVector(NW_ANCHOR):DistToSqr(place.anchor) < SAME_PLACE then
			return true
		end
	end

	return false
end

function Aeris.Seats.GetPlacesNear(pos, radius)
	local places = getFurniturePlaces(pos, radius)
	for _, place in ipairs(getMapPlaces()) do
		if place.aim:DistToSqr(pos) < radius ^ 2 then places[#places + 1] = place end
	end

	return places
end

local function findNearest(places, pos, nearest, nearestDistance)
	for _, place in ipairs(places) do
		local distance = place.aim:DistToSqr(pos)
		if distance < nearestDistance and not Aeris.Seats.IsTaken(place) then
			nearest, nearestDistance = place, distance
		end
	end

	return nearest, nearestDistance
end

local function isBehindWall(ply, trace, place)
	local sight = util.TraceLine({
		start = trace.HitPos + trace.HitNormal,
		endpos = place.aim,
		mask = MASK_SOLID,
		filter = ply
	})

	return sight.HitWorld and sight.HitTexture ~= PROP_TEXTURE
end

function Aeris.Seats.IsBusy(ply)
	if ply:InVehicle() or ply:IsFlagSet(FL_FROZEN) or ply:InPVP() then return true end
	if ply:GetNW2Bool("Aeris:Carried") or ply:GetNW2Bool("Aeris:Carrying") then return true end
	if IsValid(ply:GetNWEntity("Aeris:Dragging")) then return true end
	if Aeris.Interaction.IsCuffed(ply) or Aeris.PoliceStun.IsParalyzed(ply) then return true end
	if Aeris.Rollers:IsActive(ply) or Aeris.Montures:GetPokemon(ply) then return true end

	return Aeris.Epreuve.IsInTrial(ply)
end

function Aeris.Seats.CanSit(ply)
	if not Aeris.Fight.IsTrainerPlayer(ply) or not ply:Alive() or Aeris.Seats.IsSeated(ply) then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK or not ply:OnGround() or ply:Crouching() then return false end
	if ply:WaterLevel() > MAX_WATER_LEVEL or Aeris.Seats.IsBusy(ply) then return false end

	return ply:LookupSequence(CFG.Poses[1].sequence) >= 0
end

function Aeris.Seats.FindPlace(ply)
	if not Aeris.Seats.CanSit(ply) then return end

	local eye = ply:EyePos()
	local trace = util.TraceLine({
		start = eye,
		endpos = eye + ply:GetAimVector() * CFG.Reach,
		mask = MASK_SOLID,
		filter = ply
	})
	if not trace.Hit or IsValid(trace.Entity) and not isFurniture(trace.Entity) then return end

	local pos = trace.HitPos
	if Aeris.Casino:FindAt(pos) then return end

	local place, distance = findNearest(getMapPlaces(), pos, nil, CFG.AimRadius ^ 2)
	place = findNearest(getFurniturePlaces(pos, CFG.AimRadius), pos, place, distance)
	if not place or isBehindWall(ply, trace, place) then return end

	return place
end

