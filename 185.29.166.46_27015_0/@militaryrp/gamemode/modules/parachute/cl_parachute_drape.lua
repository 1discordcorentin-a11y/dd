-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_drape.lua


local P = ParadoxMRP.Parachute

local STEP = 24
local CLIMB = 36
local DROP = 40
local SKIN = 1.5
local WALL_GAP = 5
local COLUMNS, ROWS = 8, 3
local MAX_LIFT = 26
local LIFT_PASSES = 3

local traceResult = {}
local traceData = {mask = MASK_SOLID, filter = P.IsGroundEntity, output = traceResult}
local from, to = Vector(), Vector()

local function trace(x1, y1, z1, x2, y2, z2)
from:SetUnpacked(x1, y1, z1)
to:SetUnpacked(x2, y2, z2)
traceData.start, traceData.endpos = from, to
util.TraceLine(traceData)

return traceResult
end


local function unroll(x, y, z, dirX, dirY, length)
while length > 0.5 do
local step = math.min(STEP, length)
local top = z + CLIMB
local ceiling = trace(x, y, z + 1, x, y, top)

if ceiling.Hit then top = ceiling.HitPos.z - 1 end

local wall = trace(x, y, top, x + dirX * step, y + dirY * step, top)

if wall.Hit then

local free = math.max(0, step * wall.Fraction - WALL_GAP)
x, y = x + dirX * free, y + dirY * free
local ground = trace(x, y, top, x, y, z - DROP)

return x, y, ground.Hit and not ground.StartSolid and ground.HitPos.z + SKIN or z
end

local nextX, nextY = x + dirX * step, y + dirY * step
local ground = trace(nextX, nextY, top, nextX, nextY, z - DROP)

if not ground.Hit then
local bottom = trace(nextX, nextY, z, nextX, nextY, z - length)

return nextX, nextY, bottom.Hit and bottom.HitPos.z + SKIN or z - length
end

local nextZ = ground.HitPos.z + SKIN
local rise = nextZ - z
x, y, z = nextX, nextY, nextZ
length = length - math.sqrt(step * step + rise * rise)
end

return x, y, z
end


local function liftEdge(a, b)
local x, y, z = (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, (a.z + b.z) * 0.5
local top = math.max(a.z, b.z) + CLIMB
local ground = trace(x, y, top, x, y, z)

if not ground.Hit or ground.StartSolid then return end

local lift = math.min(ground.HitPos.z + SKIN - z, MAX_LIFT)

if lift > 0 then a.z, b.z = a.z + lift, b.z + lift end
end



function P.DrapeOffsets(origin, yaw, flat)
local cos, sin = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
local points = {}

for name, pos in pairs(flat) do

if string.sub(name, 1, 1) ~= "h" then
local x, y = pos.x * cos - pos.y * sin, pos.x * sin + pos.y * cos
local length = math.sqrt(x * x + y * y)
local point = {flatX = origin.x + x, flatY = origin.y + y}

if length > 1 then
point.x, point.y, point.z = unroll(origin.x, origin.y, origin.z + SKIN, x / length, y / length, length)
else
point.x, point.y, point.z = point.flatX, point.flatY, origin.z + SKIN
end

points[name] = point
end
end

for _ = 1, LIFT_PASSES do
for column = 0, COLUMNS - 1 do
for row = 0, ROWS - 1 do
local point = points["b" .. column .. row]
local right = points["b" .. column + 1 .. row]
local back = points["b" .. column .. row + 1]
local across = points["b" .. column + 1 .. row + 1]

if point and right then liftEdge(point, right) end
if point and back then liftEdge(point, back) end
if point and across then liftEdge(point, across) end
end
end
end

local offsets = {}

for name in pairs(flat) do
local point = points[name] or points["b" .. string.sub(name, 2)]

if point then
offsets[name] = Vector(point.x - point.flatX, point.y - point.flatY, point.z - origin.z - SKIN)
end
end

return offsets
end

