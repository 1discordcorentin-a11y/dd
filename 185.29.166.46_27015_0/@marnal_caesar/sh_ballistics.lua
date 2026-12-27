-- oink.industries
-- lua source: @marnal_caesar/sh_ballistics.lua
local M = MarnalCaesar
local C = M.Config

function M.MaxRange()
return GetGlobal2Float("MarnalCaesar.MaxRange", C.MaxRange)
end


function M.ConsoleSector(vehicle)
local heading = vehicle:GetAngles().y + (vehicle.ConsoleSectorOffset or 0)
local limit = M.MaxRange()
if vehicle.ConsoleMaxMeters then limit = math.min(limit, vehicle.ConsoleMaxMeters / C.MetersPerUnit) end
return heading, vehicle.ConsoleHalfArc or C.MaxTraverse, limit
end

function M.IsSoftGround(trace)
if not trace.HitWorld or trace.HitSky or trace.HitNormal.z <= .48 then return false end
local surface = trace.MatType
local texture = (trace.HitTexture or ""):lower()
local name = texture:match("[^/]+$") or texture
return surface == MAT_DIRT or surface == MAT_GRASS or surface == MAT_SAND or surface == MAT_SNOW
or name:find("grass", 1, true) ~= nil or name:find("dirt", 1, true) ~= nil
or texture == "**displacement**"
end
local hull = Vector(C.HullRadius, C.HullRadius, C.HullRadius)
local function excludeEntities() return false end
local impactTolerance = C.Radius * C.ImpactToleranceRatio




function M.HorizontalRange(vehicle, target)
return (target - vehicle:GetPos()):Length2D()
end

local function rangeBlock(distance, maximum)
maximum = maximum or M.MaxRange()
if maximum < C.MinRange then return "CARTE TROP PETITE" end
if distance < C.MinRange then return "CIBLE TROP PROCHE" end
if distance > maximum then return "HORS PORTÉE" end
end

function M.MapTargetBlock(vehicle, target)
if not target then return "CIBLE HORS CARTE" end
local heading, halfArc, maximum = M.ConsoleSector(vehicle)
local reason = rangeBlock(M.HorizontalRange(vehicle, target), maximum)
if reason then return reason end
local relative = target - vehicle:GetPos()
if math.abs(math.AngleDifference(relative:Angle().y, heading)) > halfArc + .0001 then
return "HORS SECTEUR"
end
end

function M.TraceMapGround(point, height, depth)
local hit = M.TraceMapSurface(point+Vector(0,0,height),point-Vector(0,0,depth))
if hit and hit.HitNormal.z > .15 then return hit end
end

function M.TraceTerrain(startPos, endPos)
return util.TraceLine({
start = startPos, endpos = endPos,
mask = MASK_SOLID_BRUSHONLY, filter = excludeEntities
})
end


function M.TraceMapSurface(startPos,endPos)
local origin=startPos
local direction=(endPos-startPos):GetNormalized()
for i=1,24 do
local tr=M.TraceTerrain(origin,endPos)
if not tr.Hit or tr.HitSky or tr.StartSolid or tr.AllSolid then return nil end
local texture=(tr.HitTexture or ""):lower()
local hidden=tr.HitNoDraw or texture:find("tools/",1,true) or texture:find("clip",1,true)
if not hidden then return tr end
origin=tr.HitPos+direction*8
if (endPos-origin):Dot(direction)<=0 then return nil end
end
end
function M.Position(origin, velocity, gravity, time)
return origin + velocity * time + gravity * (0.5 * time * time)
end

function M.DampedMotion(position, velocity, wanted, dt, damping)
local decay = math.exp(-damping * dt)
return position + wanted * dt + (velocity - wanted) * ((1 - decay) / damping), wanted + (velocity - wanted) * decay
end

function M.FiniteVector(v)
return isvector(v) and v.x == v.x and v.y == v.y and v.z == v.z and math.abs(v.x) < 32768 and math.abs(v.y) < 32768 and math.abs(v.z) < 32768
end

function M.Filter(vehicle)
local filter = {vehicle}
for _, e in ipairs(vehicle:GetChildren()) do
filter[#filter + 1] = e
end

if vehicle.GetCrosshairFilterEnts then
for _, e in pairs(vehicle:GetCrosshairFilterEnts()) do
filter[#filter + 1] = e
end
end
return filter
end

function M.TraceArc(origin, velocity, gravity, duration, filter, target, terrainOnly, yieldBudget)
local steps = math.ceil(duration / C.TraceStep)
local previous = origin
for i = 1, steps do
local t = duration * i / steps
local pos = M.Position(origin, velocity, gravity, t)
local tr = util.TraceHull({
start = previous,
endpos = pos,
mins = -hull,
maxs = hull,
mask = terrainOnly and MASK_SOLID_BRUSHONLY or MASK_SHOT_HULL,
filter = terrainOnly and excludeEntities or filter
})

if tr.StartSolid or tr.HitSky then return false, tr, t end
if tr.Hit then
if not target or t <= duration * .9 then return false, tr, t end
local offset = tr.HitPos - target
if not terrainOnly then return offset:LengthSqr() < 64 ^ 2, tr, t end
local normal = tr.HitNormal
if not tr.HitWorld or normal.z <= .15 or offset:Length2DSqr() > impactTolerance ^ 2 then
return false, tr, t
end
local hullLift = C.HullRadius * (math.abs(normal.x) + math.abs(normal.y) + math.abs(normal.z))
local terrainContact = math.abs(offset:Dot(normal) - hullLift) <= 12
if not terrainContact and math.abs(offset.z) <= impactTolerance then

local ground = M.TraceMapGround(tr.HitPos, 16, 32)
local height = ground and tr.HitPos.z-ground.HitPos.z
terrainContact = height and height>=-8 and height<=hullLift/normal.z+8
end
return terrainContact == true, tr, t
end
if yieldBudget then yieldBudget() end
previous = pos
end
return true, nil, duration
end

function M.GunFrame(vehicle)
local angle = vehicle:GetAngles()
return {position = vehicle:GetPos(), forward = angle:Forward(), right = angle:Right(), up = angle:Up()}
end

local function gunAngles(frame, velocity)
local forward, side = velocity:Dot(frame.forward), velocity:Dot(frame.right)
local pitch = math.deg(math.atan2(velocity:Dot(frame.up), math.sqrt(forward * forward + side * side))) - C.RestElevation
local yaw = math.deg(math.atan2(side, forward))
return pitch, yaw
end

function M.GunAngles(frame, velocity)
local pitch, yaw = gunAngles(frame, velocity)
if math.abs(yaw) > C.MaxTraverse + .001 or pitch < -.001 or pitch > C.MaxPitch + .001 then return end
return math.Clamp(pitch, 0, C.MaxPitch), math.Clamp(yaw, -C.MaxTraverse, C.MaxTraverse)
end

local function shotParameters(origin, target, gravity, frame, mapVehicle)
local delta = target - origin
local range = delta:Length2D()
local reason
if mapVehicle then
reason = M.MapTargetBlock(mapVehicle, target)
else
reason = rangeBlock(frame and (target - frame.position):Length2D() or range)
end
if reason then return nil, reason end
if range < 1 then return nil, "CIBLE TROP PROCHE" end
if gravity.z >= -1 or math.abs(gravity.x) + math.abs(gravity.y) > .01 then
return nil, "GRAVITÉ INCOMPATIBLE"
end
return {range = range, height = delta.z, direction = Vector(delta.x, delta.y, 0) / range}
end

local function trajectory(origin, target, gravity, params, degrees, frame)
local tangent = math.tan(math.rad(degrees))
local drop = params.range * tangent - params.height
if drop <= 0 then return nil, "ANGLE OU VITESSE LIMITE" end
local time = math.sqrt(2 * drop / -gravity.z)
local horizontal = params.range / time
local velocity = params.direction * horizontal + Vector(0, 0, horizontal * tangent)
if time > C.MaxFlight or velocity:LengthSqr() > C.MaxSpeed ^ 2 then
return nil, "ANGLE OU VITESSE LIMITE"
end
if frame and not M.GunAngles(frame, velocity) then return nil, "INCLINAISON DU CAMION" end
return {origin = origin, velocity = velocity, gravity = gravity, time = time, target = target, elevation = degrees}
end

local function obstructionReason(trace, fraction)
if trace.HitSky then return "PLAFOND DE LA CARTE" end
if trace.StartSolid and fraction < .025 then return "CANON CONTRE UN OBSTACLE" end
local texture = (trace.HitTexture or ""):lower()
if trace.HitNoDraw or texture:find("tools/", 1, true) or texture:find("clip", 1, true) then
return "BARRIÈRE DE LA CARTE"
end
return trace.HitWorld and "RELIEF OU BÂTIMENT" or "OBSTACLE SUR LA TRAJECTOIRE"
end

local function solvePoint(origin, target, aim, filter, gravity, terrainOnly, yieldBudget, frame, preferred, mapVehicle)
local params, reason = shotParameters(origin, aim, gravity, frame, mapVehicle)
if not params then return nil, reason end
local tried, obstruction, furthest, poseBlocked = {}
local function try(degrees)
if tried[degrees] then return end
tried[degrees] = true
local solution, why = trajectory(origin, aim, gravity, params, degrees, frame)
if not solution then
poseBlocked = poseBlocked or why == "INCLINAISON DU CAMION"
return
end
local clear, hit, stoppedAt = M.TraceArc(origin, solution.velocity, gravity, solution.time, filter, target, terrainOnly, yieldBudget)
if clear then
solution.target,solution.aim=target,aim
return solution
end
local progress = stoppedAt / solution.time
if hit and (not furthest or progress > furthest) then obstruction, furthest = hit, progress end
end

if preferred then
local solution = try(preferred)
if solution then return solution end
end
for _, degrees in ipairs(C.Elevations) do
local solution = try(degrees)
if solution then return solution end
if yieldBudget then yieldBudget() end
end
if frame and terrainOnly then


local minimum = math.max(-88, math.ceil(math.deg(math.atan2(params.height, params.range)) / 2) * 2)
for degrees = 88, minimum, -2 do
local solution = try(degrees)
if solution then return solution end
if yieldBudget then yieldBudget() end
end
end
if obstruction then return nil, obstructionReason(obstruction, furthest) end
return nil, poseBlocked and "INCLINAISON DU CAMION" or "ANGLE OU VITESSE LIMITE"
end


local function validAim(frame, target, aim)
if (aim-target):Length2DSqr()>impactTolerance^2 or math.abs(aim.z-target.z)>impactTolerance then return false end
local offset=aim-frame.position
return not rangeBlock(offset:Length2D()) and
math.abs(math.AngleDifference(offset:Angle().y,frame.forward:Angle().y))<=C.MaxTraverse
end

function M.SolveConsolePoint(vehicle, origin, target)
return solvePoint(origin,target,target,M.Filter(vehicle),physenv.GetGravity(),true,nil,nil,nil,vehicle)
end

function M.Solve(origin, target, filter, gravity, terrainOnly, yieldBudget, frame, preferred, previousAim)
gravity = gravity or physenv.GetGravity()
local params, reason = shotParameters(origin, target, gravity, frame)
if not params then return nil, reason end
local area = frame and terrainOnly
if area and previousAim and previousAim~=target and validAim(frame,target,previousAim) then
local solution=solvePoint(origin,target,previousAim,filter,gravity,terrainOnly,yieldBudget,frame,preferred)
if solution then return solution end
end
local solution
solution,reason=solvePoint(origin,target,target,filter,gravity,terrainOnly,yieldBudget,frame,preferred)
if solution or not area or reason=="CANON CONTRE UN OBSTACLE" then return solution,reason end


local radius=impactTolerance*.78
for step=0,7 do
local angle=step*math.pi/4
local sample=target+Vector(math.cos(angle)*radius,math.sin(angle)*radius,0)
local ground=M.TraceMapGround(sample,impactTolerance,impactTolerance)
local aim=ground and ground.HitPos
if aim and validAim(frame,target,aim) then
solution=solvePoint(origin,target,aim,filter,gravity,terrainOnly,yieldBudget,frame,preferred)
if solution then return solution end
end
if yieldBudget then yieldBudget() end
end
return nil,reason
end

function M.RecheckShot(origin, target, filter, terrainOnly, frame, degrees, aim)
local gravity = physenv.GetGravity()
aim=aim or target
if aim~=target and (not frame or not validAim(frame,target,aim)) then return nil,"CIBLE HORS ZONE" end
local params, reason = shotParameters(origin, aim, gravity, frame)
if not params then return nil, reason end
local solution
solution, reason = trajectory(origin, aim, gravity, params, degrees, frame)
if not solution then return nil, reason end
local clear, hit, stoppedAt = M.TraceArc(origin, solution.velocity, gravity, solution.time, filter, target, terrainOnly)
if clear then
solution.target,solution.aim=target,aim
return solution
end
return nil, obstructionReason(hit, stoppedAt / solution.time)
end

