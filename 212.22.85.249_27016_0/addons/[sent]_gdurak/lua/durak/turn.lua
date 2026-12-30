-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/turn.lua
durak = durak or {}

function durak.HasPending(r)
    for _, pair in ipairs(r.table) do
        if not pair.d then return true end
    end
    return false
end

function durak.IsDefender(r, seat)
    return r ~= nil and seat ~= nil and r.defender == seat
end

function durak.RoundCanAttack(r, seat)
    if not r or r.sub ~= "attack" or not seat then return false end
    if durak.IsDefender(r, seat) then return false end
    return r.unlocked[seat] == true
end

function durak.CanTake(r, seat)
    if not r or r.sub ~= "attack" or not seat then return false end
    if not durak.IsDefender(r, seat) then return false end
    if #r.table == 0 then return false end
    return durak.HasPending(r)
end

function durak.CanPass(r, seat)
    if not durak.RoundCanAttack(r, seat) then return false end
    if r.passed[seat] then return false end
    if #r.table == 0 or durak.HasPending(r) then return false end
    return true
end

function durak.AllPassed(r)
    for s in pairs(r.unlocked) do
        if not r.passed[s] then return false end
    end
    return true
end

function durak.PostTakeCanThrow(r, seat)
    if not r or r.sub ~= "postTake" or not seat then return false end
    return r.unlocked[seat] == true and not r.passed[seat]
end

function durak.PostTakeCanPass(r, seat)
    return durak.PostTakeCanThrow(r, seat)
end

function durak.SeatAction(r, seat)
    if r and r.sub == "postTake" then
        return durak.PostTakeCanPass(r, seat) and "pass" or nil
    end

    if durak.CanTake(r, seat) then return "take" end
    if durak.CanPass(r, seat) then return "pass" end
    return nil
end

function durak.MarkDefender(r, seat)
    r.unlocked[seat] = nil
    r.passed[seat] = nil
end

function durak.ActingSeats(r)
    local out = {}
    if not r then return out end

    if r.sub == "postTake" then
        for seat in pairs(r.unlocked) do
            if not r.passed[seat] then out[seat] = "attack" end
        end
        return out
    end

    if r.sub ~= "attack" then return out end

    if r.defender then out[r.defender] = "defend" end

    for seat in pairs(r.unlocked) do
        if durak.RoundCanAttack(r, seat) and not r.passed[seat] then out[seat] = "attack" end
    end

    return out
end

function durak.CurrentSeat(r)
    if not r then return nil end

    if r.sub == "postTake" then
        local best
        for seat in pairs(r.unlocked) do
            if not r.passed[seat] and (not best or seat < best) then best = seat end
        end
        return best
    end

    if r.sub ~= "attack" then return nil end
    if r.defender and durak.HasPending(r) then return r.defender end

    local best
    for seat in pairs(r.unlocked) do
        if durak.RoundCanAttack(r, seat) and not r.passed[seat] and (not best or seat < best) then best = seat end
    end

    return best
end

