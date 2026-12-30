-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/deal.lua
durak = durak or {}

local flights = {}
local hand = {}
local handTable

function durak.MyHand()
    return hand
end

function durak.Flights()
    return flights
end

net.Receive("durak_hand", function()
    local tbl = net.ReadEntity()
    local count = net.ReadUInt(8)
    local cards = {}

    for i = 1, count do
        cards[i] = { suit = net.ReadString(), rank = net.ReadString() }
    end

    handTable = tbl
    hand = cards
end)

net.Receive("durak_deal_fx", function()
    local tbl = net.ReadEntity()
    local seat = net.ReadUInt(8)
    local left = net.ReadUInt(8)

    if not IsValid(tbl) then return end

    if tbl.state then tbl.state.left = left end

    flights[#flights + 1] = {
        tbl = tbl,
        seat = seat,
        start = CurTime(),
        dur = tbl.FlightDur,
    }

    surface.PlaySound("durak/deal.wav")
end)

hook.Add("Think", "durak_deal", function()
    local tbl = durak.MyTable()

    if tbl ~= handTable then
        handTable = tbl
        hand = {}
    end

    for i = #flights, 1, -1 do
        local f = flights[i]
        if not IsValid(f.tbl) or CurTime() - f.start > f.dur then
            table.remove(flights, i)
        end
    end
end)

