-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/emote_fx.lua
durak = durak or {}

local active = {}
local mats = {}

local function mat(name)
    mats[name] = mats[name] or Material(durak.EmotePath(name), "noclamp smooth")
    return mats[name]
end

local function findSeat(tbl, ply)
    for i = 1, durak.Seats do
        if tbl:GetNWEntity("Seat" .. i, NULL) == ply then return i end
    end
end

net.Receive("durak_emote_fx", function()
    local tbl = net.ReadEntity()
    local ply = net.ReadEntity()
    local id = net.ReadUInt(8)

    if not IsValid(tbl) or not IsValid(ply) then return end
    if ply == LocalPlayer() then return end

    local name = durak.Emotes[id]
    if not name then return end

    local seat = findSeat(tbl, ply)
    if not seat then return end

    active[tbl] = active[tbl] or {}
    active[tbl][seat] = { mat = mat(name), start = CurTime() }
end)

hook.Add("EntityRemoved", "durak_emote_fx", function(ent)
    active[ent] = nil
end)

local function progress(age)
    local total = durak.EmoteGrow + durak.EmoteHold + durak.EmoteFade
    if age >= total then return nil, nil end

    if age < durak.EmoteGrow then
        local t = age / durak.EmoteGrow
        return 0.2 + 0.8 * t, 255 * t
    end

    if age < durak.EmoteGrow + durak.EmoteHold then
        return 1, 255
    end

    local t = (age - durak.EmoteGrow - durak.EmoteHold) / durak.EmoteFade
    return 1, 255 * (1 - t)
end

hook.Add("PostRenderVGUI", "durak_emote_fx", function()
    for tbl, seats in pairs(active) do
        if IsValid(tbl) then
            for seat, fx in pairs(seats) do
                local scale, alpha = progress(CurTime() - fx.start)

                if not scale then
                    seats[seat] = nil
                else
                    local x, y = durak.SeatScreen(tbl, seat)

                    if x then
                        local size = 64 * scale

                        surface.SetDrawColor(255, 255, 255, alpha)
                        surface.SetMaterial(fx.mat)
                        surface.DrawTexturedRect(x - size / 2, y - size / 2, size, size)
                    end
                end
            end
        else
            active[tbl] = nil
        end
    end
end)

