-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/take.lua
durak = durak or {}

local takes = {}

function durak.Takes()
    return takes
end

net.Receive("durak_take_fx", function()
    local tbl = net.ReadEntity()
    local seat = net.ReadUInt(8)
    local count = net.ReadUInt(8)

    if not IsValid(tbl) then return end

    for i = 1, count do
        takes[#takes + 1] = {
            tbl = tbl,
            seat = seat,
            suit = net.ReadString(),
            rank = net.ReadString(),
            x = net.ReadFloat(),
            y = net.ReadFloat(),
            rot = net.ReadFloat(),
            start = CurTime(),
            dur = tbl.TakeDur,
        }
    end

    surface.PlaySound("durak/card.wav")
end)

hook.Add("Think", "durak_take", function()
    for i = #takes, 1, -1 do
        local t = takes[i]
        if not IsValid(t.tbl) or CurTime() - t.start > t.dur then
            table.remove(takes, i)
        end
    end
end)

