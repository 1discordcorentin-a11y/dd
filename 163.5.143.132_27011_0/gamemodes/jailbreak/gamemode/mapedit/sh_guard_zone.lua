-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/mapedit/sh_guard_zone.lua
-- Zones the guards cannot enter (user 2026-12-27), placed with !jbedit, type "gzone".
-- For a guard the box is a wall: he stops and slides along it. Prisoners, escaped, bullets and objects go through.
--
-- Done in the movement hooks, not with a solid entity and a ShouldCollide hook: that hook is also asked for
-- bullets (see gameplay/sh_collisions.lua). These hooks run the same on the server and in the guard's own
-- prediction, so he does not shake against the wall.
--
-- The top is a floor for him (user 2026-12-27: a zone over a hole must keep him from falling in): he walks,
-- jumps and steps on it like on the ground. To close a hole, put the top of the box level with the floor around.
--
-- Not stopped: noclip, the edit mode, staff on duty (spectator team). A guard who is already inside
-- (team change, teleport, zone saved on top of him) walks out freely and is stopped from then on.
JailBreak.GuardZones = JailBreak.GuardZones or {} -- jb_guardzone entities, sorted by index: same order on both sides

local GAP = 0.03    -- distance kept from the wall
local SKIN = 2      -- less deep than this = touching the wall, not inside
local STEP = 18     -- same step height as the engine: a lower box is walked on, not a wall
local MASK = MASK_PLAYERSOLID

function JailBreak:RegisterGuardZone(ent)
    local list = {}
    for _, e in ipairs(self.GuardZones) do if IsValid(e) and e ~= ent then list[#list + 1] = e end end
    list[#list + 1] = ent
    table.sort(list, function(a, b) return a:EntIndex() < b:EntIndex() end)
    self.GuardZones = list
end

-- Move from -> to of a player (feet position) against one box.
-- Returns nil when nothing stops him, or the corrected end position and the direction the wall faces.
-- The box is grown by the player's hull, so the player becomes a point.
function JailBreak.ClipGuardZone(pos, size, yaw, from, to, half, tall)
    local rad = math.rad(yaw)
    local c, s = math.cos(rad), math.sin(rad)
    local grow = half * (math.abs(c) + math.abs(s)) -- the hull never turns, the box does
    local ex, ey = size.x / 2 + grow, size.y / 2 + grow

    local ax, ay, az = from.x - pos.x, from.y - pos.y, from.z - pos.z
    local bx, by, bz = to.x - pos.x, to.y - pos.y, to.z - pos.z
    local a = { ax * c + ay * s, ay * c - ax * s, az }
    local b = { bx * c + by * s, by * c - bx * s, bz }
    local lo, hi = { -ex, -ey, -tall }, { ex, ey, size.z }

    local axis, side
    local depth, inside = math.huge, true
    for i = 1, 3 do
        local dLo, dHi = a[i] - lo[i], hi[i] - a[i]
        if dLo <= 0 or dHi <= 0 then inside = false break end
        if dLo < depth then depth, axis, side = dLo, i, -1 end
        if dHi < depth then depth, axis, side = dHi, i, 1 end
    end

    if inside then
        if depth > SKIN then return end                       -- really inside: free to leave
        if (b[axis] - a[axis]) * side >= 0 then return end    -- not going deeper
    else
        local enter, leave = -math.huge, 1
        axis = nil
        for i = 1, 3 do
            local d = b[i] - a[i]
            if d == 0 then
                if a[i] <= lo[i] or a[i] >= hi[i] then return end
            else
                local t1, t2 = (lo[i] - a[i]) / d, (hi[i] - a[i]) / d
                if t1 > t2 then t1, t2 = t2, t1 end
                if t1 > enter then enter, axis, side = t1, i, d > 0 and -1 or 1 end
                if t2 < leave then leave = t2 end
            end
        end
        if not axis or enter < 0 or enter >= leave then return end
    end

    b[axis] = side > 0 and hi[axis] + GAP or lo[axis] - GAP
    local out = Vector(pos.x + b[1] * c - b[2] * s, pos.y + b[1] * s + b[2] * c, pos.z + b[3])
    local normal
    if axis == 1 then normal = Vector(c * side, s * side, 0)
    elseif axis == 2 then normal = Vector(-s * side, c * side, 0)
    else normal = Vector(0, 0, side) end
    return out, normal
end

-- Is this position over (or in) the box, seen from above? Same grown box as ClipGuardZone.
local function Over(pos, size, yaw, at, half)
    local rad = math.rad(yaw)
    local c, s = math.cos(rad), math.sin(rad)
    local grow = half * (math.abs(c) + math.abs(s))
    local x, y = at.x - pos.x, at.y - pos.y
    return math.abs(x * c + y * s) < size.x / 2 + grow and math.abs(y * c - x * s) < size.y / 2 + grow
end

local function Blocked(ply, at)
    local mins, maxs = ply:GetHull()
    if ply:Crouching() then mins, maxs = ply:GetHullDuck() end
    return util.TraceHull({ start = at, endpos = at, mins = mins, maxs = maxs, mask = MASK, filter = ply,
        collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT }).StartSolid
end

-- The box as a floor: returns the position on top of it, or nil when he is not standing on it
local function FloorOf(ply, pos, size, yaw, from, to, vel, half)
    local top = pos.z + size.z
    if vel.z > 0 or to.z > top + GAP + 0.02 or not Over(pos, size, yaw, to, half) then return end
    local below = top - from.z -- how far under the top his feet were
    if below > STEP then return end
    local out = Vector(to.x, to.y, top + GAP)
    if below > SKIN then -- stepping up on it from the ground, or already in it just under the top
        if not ply:OnGround() and not Over(pos, size, yaw, from, half) then return end
        if Blocked(ply, out) then return end
    end
    return out
end

local function Stopped(ply)
    return ply:Team() == TEAM_GUARD and ply:Alive() and ply:GetMoveType() ~= MOVETYPE_NOCLIP
        and ply:GetMoveType() ~= MOVETYPE_OBSERVER and not ply:GetNW2Bool("jb_editing")
end

JailBreak.AddHook("Move", function(self, ply, mv)
    if #self.GuardZones == 0 then return end
    ply.JBZoneFrom = mv:GetOrigin() -- before the engine moves him
end, "GuardZone_Before")

JailBreak.AddHook("FinishMove", function(self, ply, mv)
    local from = ply.JBZoneFrom
    ply.JBZoneFrom = nil
    if not from or not Stopped(ply) then return end
    local to, vel = mv:GetOrigin(), mv:GetVelocity()
    local _, maxs = ply:GetHull() -- standing hull even when crouched: nobody gets his head in by standing up
    local half, tall = maxs.x, maxs.z

    local hit, again, floor = false, true, false
    local fall = vel.z
    for pass = 1, 4 do -- a corner between two zones needs more than one pass
        again = false
        for _, zone in ipairs(self.GuardZones) do
            if IsValid(zone) then
                local pos, size = zone:GetZonePos(), zone:GetZoneSize()
                local stand = size.z > 0 and FloorOf(ply, pos, size, zone:GetZoneYaw(), from, to, vel, half)
                if stand then
                    floor = true
                    if stand.z ~= to.z then hit, to = true, stand end
                    vel = Vector(vel.x, vel.y, 0)
                elseif size.z > 0 then
                    local out, normal = self.ClipGuardZone(pos, size, zone:GetZoneYaw(), from, to, half, tall)
                    if out then
                        hit, again, to = true, true, out
                        local into = vel:Dot(normal)
                        if into < 0 then vel = vel - normal * into end
                    end
                end
            end
        end
        if not again then break end
    end

    -- Told to the engine, he walks and jumps as on any ground (friction, steps, full speed). Not on the very tick he
    -- lands: the engine would keep his falling speed and hurt him later, when he reaches the real ground.
    if floor and fall > -50 and not ply:OnGround() then ply:SetGroundEntity(game.GetWorld()) end
    if not hit then return end

    -- Sliding must not push him into the map: then he just stays where he was
    if not again then again = Blocked(ply, to) end
    if again then to, vel = from, Vector(0, 0, 0) end
    mv:SetOrigin(to)
    mv:SetVelocity(vel)
end, "GuardZone_Stop")

