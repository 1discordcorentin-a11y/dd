-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/current/shared/sh_flow.lua
local Current = Aeris.Current
local CONFIG = Current.Config
local RIVER = CONFIG.Rivers[game.GetMap()]
local SURFACE_MARGIN = 20
local MAX_FRICTION_STEP = 0.9
local SWIM_SPEED_FACTOR = 0.8

local friction = GetConVar("sv_friction")
local segments = {}

local function getTangent(path, index)
	local before, after = path[math.max(index - 1, 1)], path[math.min(index + 1, #path)]
	local tangent = Vector(after.x - before.x, after.y - before.y, 0)
	tangent:Normalize()

	return tangent
end

local function buildSegments(path)
	for i = 1, #path - 1 do
		local from, to = path[i], path[i + 1]
		local dx, dy = to.x - from.x, to.y - from.y
		segments[i] = {
			from = from, to = to, dx = dx, dy = dy, lengthSqr = dx * dx + dy * dy,
			startFlow = getTangent(path, i), endFlow = getTangent(path, i + 1),
		}
	end
end

if RIVER then buildSegments(RIVER.path) end

local function getNearest(x, y)
	local nearest, part, nearestSqr = nil, 0, math.huge
	for _, segment in ipairs(segments) do
		local fromX, fromY = x - segment.from.x, y - segment.from.y
		local along = math.Clamp((fromX * segment.dx + fromY * segment.dy) / segment.lengthSqr, 0, 1)
		local offX, offY = fromX - segment.dx * along, fromY - segment.dy * along
		local distSqr = offX * offX + offY * offY
		if distSqr < nearestSqr then nearest, part, nearestSqr = segment, along, distSqr end
	end

	return nearest, part, nearestSqr
end

function Current:GetFlow(x, y, z)
	if not RIVER or z > RIVER.level + SURFACE_MARGIN or z < RIVER.level - RIVER.depth then return end

	local segment, part, distSqr = getNearest(x, y)
	local width = Lerp(part, segment.from.width, segment.to.width)
	local strength = 1 - distSqr / (width * width)
	if strength <= 0 then return end

	local speed = Lerp(part, segment.from.speed, segment.to.speed) * strength
	local startX, startY = segment.startFlow:Unpack()
	local endX, endY = segment.endFlow:Unpack()

	return Lerp(part, startX, endX) * speed, Lerp(part, startY, endY) * speed
end

function Current:GetVelocity(pos)
	local x, y = Current:GetFlow(pos:Unpack())
	if not x then return end

	return Vector(x, y, 0)
end

function Current:GetRiver()
	return RIVER
end

local function isCarried(ply)
	return ply:WaterLevel() >= CONFIG.SwimLevel and ply:GetMoveType() == MOVETYPE_WALK
		and ply:Alive() and ply:InVehicle() == false and ply:GetIsFlying() == false
		and not Aeris.Montures:GetRiddenMount(ply)
end

local function raiseSpeedLimit(mv, flow)
	local angles = Angle(0, mv:GetMoveAngles().y, 0)
	local wish = angles:Forward() * mv:GetForwardSpeed() + angles:Right() * mv:GetSideSpeed()
	wish:Normalize()

	local gain = math.max(flow:Dot(wish), 0) / SWIM_SPEED_FACTOR
	mv:SetMaxSpeed(mv:GetMaxSpeed() + gain)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() + gain)
end

hook.Add("Move", "aeris/current/carry-swimmer", function(ply, mv)
	if not RIVER or isCarried(ply) == false then return end

	local flow = Current:GetVelocity(mv:GetOrigin())
	if not flow then return end

	raiseSpeedLimit(mv, flow)
	flow:Mul(math.min(friction:GetFloat() * engine.TickInterval(), MAX_FRICTION_STEP))
	mv:SetVelocity(mv:GetVelocity() + flow)
end)

