-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/bito.lua
durak = durak or {}

local bitos = {}

function durak.Bitos()
    return bitos
end

net.Receive("durak_bito_fx", function()
    local tbl = net.ReadEntity()
    local count = net.ReadUInt(8)

    if not IsValid(tbl) then return end

    for i = 1, count do
        bitos[#bitos + 1] = {
            tbl = tbl,
            suit = net.ReadString(),
            rank = net.ReadString(),
            x = net.ReadFloat(),
            y = net.ReadFloat(),
            rot = net.ReadFloat(),
            jx = math.Rand(-tbl.BitoJitter, tbl.BitoJitter),
            jy = math.Rand(-tbl.BitoJitter, tbl.BitoJitter),
            jrot = math.Rand(-25, 25),
            start = CurTime(),
            dur = tbl.BitoDur,
        }
    end
end)

hook.Add("Think", "durak_bito", function()
    for i = #bitos, 1, -1 do
        local b = bitos[i]
        if not IsValid(b.tbl) or CurTime() - b.start > b.dur then
            table.remove(bitos, i)
        end
    end
end)

