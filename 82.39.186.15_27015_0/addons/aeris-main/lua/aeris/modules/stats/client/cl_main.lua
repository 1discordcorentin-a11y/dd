-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/client/cl_main.lua
Aeris = Aeris or {}
Aeris.Stats = Aeris.Stats or {}
Aeris.Stats.Data = Aeris.Stats.Data or {
    loaded = false,
    nature = "hardi",
    ivs = {},
    evs = {},
    iv_tokens = 0,
    nature_tokens = 0,
    ev_points = 0,
    pokemon_uid = 0,
}

local CFG = Aeris.Stats.Config

net.Receive("Aeris.Stats:Sync", function()
    local tData = {
        loaded = net.ReadBool(),
        nature = net.ReadString(),
        iv_tokens = net.ReadUInt(16),
        nature_tokens = net.ReadUInt(16),
        ev_points = net.ReadUInt(16),
        pokemon_uid = net.ReadUInt(32),
        ivs = {},
        evs = {},
    }

    for _, sStat in ipairs(CFG.StatOrder) do
        tData.ivs[sStat] = net.ReadUInt(8)
        tData.evs[sStat] = net.ReadUInt(16)
    end

    if not Aeris.Stats:IsValidNature(tData.nature) then
        tData.nature = CFG.DefaultNature or "hardi"
    end

    Aeris.Stats.Data = tData

    if isfunction(Aeris.Stats._UIRefresh) then
        Aeris.Stats._UIRefresh()
    end

    hook.Run("Aeris.Stats:Updated", tData)
end)

