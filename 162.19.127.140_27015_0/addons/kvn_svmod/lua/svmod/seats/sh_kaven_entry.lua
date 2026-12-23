-- oink.industries
-- lua source: addons/kvn_svmod/lua/svmod/seats/sh_kaven_entry.lua





local RANGE = 110
local MINS, MAXS = Vector(-8, -8, -24), Vector(8, 8, 24)
local function vehicle(ent)
    if not IsValid(ent) or not SVMOD:IsVehicle(ent) then return end
    local root = ent:SV_GetDriverSeat()
    if IsValid(root) and root.SV_Data and root.SV_Data.Seats then return root end
end

function SVMOD:KavenEntryTarget(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end
    local start = ply:GetShootPos()
    local trace = {start=start, endpos=start + ply:GetAimVector()*RANGE, filter=ply, mask=MASK_SOLID}
    local hit = util.TraceLine(trace)
    if hit.StartSolid then return end
    if hit.Hit then return vehicle(hit.Entity) end


    trace.mins, trace.maxs = MINS, MAXS
    hit = util.TraceHull(trace)
    if hit.StartSolid then return end
    if hit.Hit then return vehicle(hit.Entity) end
end

function SVMOD:KavenEntrySeat(veh, ply)
    local best, distance = nil, 180*180
    for i, seat in ipairs(veh.SV_Data.Seats) do
        if not seat.Entity then
            local d = ply:GetShootPos():DistToSqr(veh:LocalToWorld(seat.Position))
            if d < distance then best, distance = i, d end
        end
    end
    return best
end

