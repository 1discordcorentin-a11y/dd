-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/seats.lua
durak = durak or {}

durak.Seats = 4
durak.SeatDist = 45
durak.AvatarJoinTimeout = 2.5
durak.AvatarPrecacheDelay = 0.35
durak.StartCountdown = 3

function durak.VotesNeeded(seated)
    if seated < 2 then return 0 end
    return seated - 1
end

function durak.SeatAngle(ang, i)
    return ang.y + (i - 1) * (360 / durak.Seats)
end

function durak.SeatPos(pos, ang, i)
    local yaw = durak.SeatAngle(ang, i)
    local dir = Angle(0, yaw, 0):Forward()
    return pos + dir * durak.SeatDist, Angle(0, yaw + 180, 0)
end

function durak.SeatScreen(tbl, i)
    local pos = durak.SeatPos(tbl:GetPos(), tbl:GetAngles(), i)
    local scr = pos:ToScreen()
    if not scr.visible then return nil end

    return scr.x, scr.y
end

function durak.ForceNWEntity(ent, key, val)
    ent:SetNWEntity(key, NULL)
    ent:SetNWEntity(key, val or NULL)
end

function durak.ForceNWInt(ent, key, val)
    ent:SetNWInt(key, -1)
    ent:SetNWInt(key, val)
end

if CLIENT then
    function durak.MyTable()
        local ply = LocalPlayer()
        return IsValid(ply) and ply:GetNWEntity("DurakTable", NULL)
    end

    function durak.MySeat()
        local ply = LocalPlayer()
        if not IsValid(ply) then return nil end
        local seat = ply:GetNWInt("DurakSeat", 0)
        return seat > 0 and seat or nil
    end
end

