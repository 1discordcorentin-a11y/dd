-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zones_popups/shared/functions.lua
Aeris = Aeris or {}
Aeris.ZonesPopups = Aeris.ZonesPopups or {}

function Aeris.ZonesPopups.AABBFromPoints(a, b)
    if not isvector(a) or not isvector(b) then return nil, nil end

    return Vector(
        math.min(a.x, b.x),
        math.min(a.y, b.y),
        math.min(a.z, b.z)
    ), Vector(
        math.max(a.x, b.x),
        math.max(a.y, b.y),
        math.max(a.z, b.z)
    )
end

local boundsByTargets = setmetatable({}, { __mode = "k" })

function Aeris.ZonesPopups.GetZoneAABB(zone)
    if not istable(zone) then return nil, nil end

    local targets = zone.targets
    if not istable(targets) then return nil, nil end

    local bounds = boundsByTargets[targets]
    if not bounds then
        bounds = { Aeris.ZonesPopups.AABBFromPoints(targets[1], targets[2]) }
        boundsByTargets[targets] = bounds
    end

    return bounds[1], bounds[2]
end

function Aeris.ZonesPopups.GetZoneDirection(zone)
    if not istable(zone) or not isvector(zone.direction) then return nil end
    if zone.direction:LengthSqr() < 0.0001 then return nil end

    return zone.direction:GetNormalized()
end

function Aeris.ZonesPopups.IsInsideAABB(pos, mins, maxs)
    if not isvector(pos) or not isvector(mins) or not isvector(maxs) then return false end

    return pos:WithinAABox(mins, maxs)
end

function Aeris.ZonesPopups.IsInsideZone(zone, pos, mins, maxs)
    if not Aeris.ZonesPopups.IsInsideAABB(pos, mins, maxs) then return false end

    local sector = zone.sector
    if not sector then return true end

    local distance = pos:Length2D()
    local angle = (math.deg(math.atan2(pos.y, pos.x)) - sector.from) % 360

    return distance >= sector.inner and distance < sector.outer and angle < sector.size
end

local AXES = { "x", "y", "z" }

function Aeris.ZonesPopups.SegmentIntersectsAABB(p1, p2, mins, maxs)
    if not isvector(p1) or not isvector(p2) or not isvector(mins) or not isvector(maxs) then
        return false
    end

    local delta = p2 - p1
    local tMin, tMax = 0, 1

    for i = 1, 3 do
        local axis = AXES[i]
        local d = delta[axis]

        if math.abs(d) < 1e-8 then
            if p1[axis] < mins[axis] or p1[axis] > maxs[axis] then
                return false
            end
        else
            local inv = 1 / d
            local t1 = (mins[axis] - p1[axis]) * inv
            local t2 = (maxs[axis] - p1[axis]) * inv
            if t1 > t2 then
                t1, t2 = t2, t1
            end

            tMin = math.max(tMin, t1)
            tMax = math.min(tMax, t2)
            if tMin > tMax then
                return false
            end
        end
    end

    return true
end

function Aeris.ZonesPopups.DidEnterVolume(wasInside, isInside, prevPos, pos, mins, maxs)
    if wasInside then return false end
    if isInside then return true end

    return Aeris.ZonesPopups.SegmentIntersectsAABB(prevPos, pos, mins, maxs)
end

function Aeris.ZonesPopups.IsInwardMovement(prevPos, pos, direction, fallbackVel)
    if not isvector(direction) or direction:LengthSqr() < 0.0001 then
        return true
    end

    local move = pos - prevPos
    if move:LengthSqr() < 1 and isvector(fallbackVel) then
        move = fallbackVel
    end

    if move:LengthSqr() < 1 then return false end

    return move:GetNormalized():Dot(direction:GetNormalized()) > 0
end

function Aeris.ZonesPopups.FormatZoneConfig(name, point1, point2, direction)
    name = tostring(name or "Zone")
    direction = direction:GetNormalized()

    return string.format(
        "    {\n        name = %q,\n        targets = {Vector(%.0f, %.0f, %.0f), Vector(%.0f, %.0f, %.0f)},\n        direction = Vector(%.3f, %.3f, %.3f),\n    },",
        name,
        point1.x, point1.y, point1.z,
        point2.x, point2.y, point2.z,
        direction.x, direction.y, direction.z
    )
end

