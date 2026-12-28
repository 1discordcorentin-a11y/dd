-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/shared/functions.lua
Aeris = Aeris or {}
Aeris.Stats = Aeris.Stats or {}

local CFG = Aeris.Stats.Config

function Aeris.Stats:GetStatOrder()
    return CFG.StatOrder
end

function Aeris.Stats:IsValidStat(sStat)
    return isstring(sStat) and CFG.Stats[sStat] ~= nil
end

function Aeris.Stats:IsValidNature(sNature)
    return isstring(sNature) and CFG.Natures[sNature] ~= nil
end

function Aeris.Stats:GetNature(sNature)
    return CFG.Natures[sNature]
end

function Aeris.Stats:GetNatureMultiplier(sNature, sStat)
    local tNature = self:GetNature(sNature)
    if not tNature or not self:IsValidStat(sStat) then return 1 end
    if tNature.up == tNature.down then return 1 end
    if tNature.up == sStat then return 1 + (CFG.NatureBonus or 0.1) end
    if tNature.down == sStat then return 1 - (CFG.NatureMalus or 0.1) end
    return 1
end

function Aeris.Stats:GetTotalEV(tEVs)
    local iTotal = 0
    for _, sStat in ipairs(CFG.StatOrder) do
        iTotal = iTotal + math.max(0, math.floor(tonumber(tEVs and tEVs[sStat]) or 0))
    end
    return iTotal
end

function Aeris.Stats:GetEVForLevel(iLevel)
    local iMaxLevel = Aeris.Leveling.Config.MaxLevel
    iLevel = math.Clamp(math.floor(tonumber(iLevel) or 1), 1, iMaxLevel)
    return math.floor(CFG.EVTotalMax * (iLevel - 1) / (iMaxLevel - 1))
end

function Aeris.Stats:GetRandomNature(sExclude)
    local tKeys = {}
    for sID in pairs(CFG.Natures) do
        if sID ~= sExclude then
            tKeys[#tKeys + 1] = sID
        end
    end

    if #tKeys == 0 then
        return CFG.DefaultNature or "hardi"
    end

    return tKeys[math.random(#tKeys)]
end

function Aeris.Stats:RollRandomIVs()
    local tIVs = {}
    for _, sStat in ipairs(CFG.StatOrder) do
        local iMax = (CFG.Stats[sStat] and CFG.Stats[sStat].iv_max) or 31
        tIVs[sStat] = math.min(iMax, math.floor((iMax + 1) * math.random() ^ (CFG.IVSkew or 2)))
    end
    return tIVs
end

function Aeris.Stats:CreateDefaultState()
    local tStarting = CFG.Starting or {}
    local tIVs, tEVs = {}, {}

    for _, sStat in ipairs(CFG.StatOrder) do
        tIVs[sStat] = 0
        tEVs[sStat] = 0
    end

    return {
        nature = CFG.DefaultNature or "hardi",
        ivs = tIVs,
        evs = tEVs,
        iv_tokens = math.max(0, math.floor(tStarting.iv_tokens or 0)),
        nature_tokens = math.max(0, math.floor(tStarting.nature_tokens or 0)),
        ev_points = math.max(0, math.floor(tStarting.ev_points or 0)),
        loaded = false,
    }
end

