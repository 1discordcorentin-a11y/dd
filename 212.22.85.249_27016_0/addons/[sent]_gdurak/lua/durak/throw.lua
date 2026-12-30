-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/throw.lua
durak = durak or {}

local throws = {}

function durak.Throws()
    return throws
end

function durak.IsThrown(tbl, suit, rank)
    for _, t in ipairs(throws) do
        if t.tbl == tbl and t.suit == suit and t.rank == rank then return true end
    end
    return false
end

net.Receive("durak_throw_fx", function()
    local tbl = net.ReadEntity()
    local seat = net.ReadUInt(8)
    local count = net.ReadUInt(8)

    if not IsValid(tbl) then return end

    for i = 1, count do
        throws[#throws + 1] = {
            tbl = tbl,
            seat = seat,
            suit = net.ReadString(),
            rank = net.ReadString(),
            x = net.ReadFloat(),
            y = net.ReadFloat(),
            rot = net.ReadFloat(),
            start = CurTime(),
            dur = tbl.ThrowDur,
        }
    end

    surface.PlaySound("durak/card.wav")
end)

net.Receive("durak_pop_fx", function()
    net.ReadEntity()
    surface.PlaySound("durak/pop.wav")
end)

hook.Add("Think", "durak_throw", function()
    for i = #throws, 1, -1 do
        local t = throws[i]
        if not IsValid(t.tbl) or CurTime() - t.start > t.dur then
            table.remove(throws, i)
        end
    end
end)

