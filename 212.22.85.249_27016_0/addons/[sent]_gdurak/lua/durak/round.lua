-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/round.lua
durak = durak or {}

local function readRound()
    local attacker = net.ReadUInt(8)
    local defender = net.ReadUInt(8)
    local sub = net.ReadString()
    local deadline = net.ReadFloat()
    local transferAllowed = net.ReadBool()
    local transferCount = net.ReadUInt(8)

    local ucount = net.ReadUInt(8)
    local unlocked = {}
    for i = 1, ucount do
        unlocked[net.ReadUInt(8)] = true
    end

    local pcount = net.ReadUInt(8)
    local passed = {}
    for i = 1, pcount do
        passed[net.ReadUInt(8)] = true
    end

    local count = net.ReadUInt(8)
    local pairs_ = {}

    for i = 1, count do
        local a = { suit = net.ReadString(), rank = net.ReadString() }
        local hasD = net.ReadBool()
        local d = hasD and { suit = net.ReadString(), rank = net.ReadString() } or nil
        pairs_[i] = { a = a, d = d }
    end

    return {
        attacker = attacker,
        defender = defender,
        sub = sub,
        deadline = deadline,
        transferAllowed = transferAllowed,
        transferCount = transferCount,
        unlocked = unlocked,
        passed = passed,
        table = pairs_,
    }
end

net.Receive("durak_round_state", function()
    local tbl = net.ReadEntity()
    local round = readRound()
    if IsValid(tbl) then tbl.round = round end
end)

net.Receive("durak_round_result", function()
    local tbl = net.ReadEntity()
    local kind = net.ReadString()
    local seat = net.ReadUInt(8)
    if IsValid(tbl) then tbl.result = { kind = kind, seat = seat, at = CurTime() } end
end)

