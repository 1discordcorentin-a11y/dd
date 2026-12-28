-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/shared/player.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:GetAerisIVTokens()
    if CLIENT then
        local tData = Aeris.Stats.Data
        if tData then return tData.iv_tokens or 0 end
    end
    return self:GetNWInt("AerisIVTokens", 0)
end

function PLAYER:GetAerisNatureTokens()
    if CLIENT then
        local tData = Aeris.Stats.Data
        if tData then return tData.nature_tokens or 0 end
    end
    return self:GetNWInt("AerisNatureTokens", 0)
end

function PLAYER:GetAerisEVPoints()
    if CLIENT then
        local tData = Aeris.Stats.Data
        if tData then return tData.ev_points or 0 end
    end
    return self:GetNWInt("AerisEVPoints", 0)
end

function PLAYER:GetAerisNature()
    if SERVER then
        local tState = self.AerisStats
        return tState and tState.nature or (Aeris.Stats.Config.DefaultNature or "hardi")
    end

    local tData = Aeris.Stats.Data
    return tData and tData.nature or (Aeris.Stats.Config.DefaultNature or "hardi")
end

function PLAYER:GetAerisIV(sStat)
    if not Aeris.Stats:IsValidStat(sStat) then return 0 end

    if SERVER then
        local tState = self.AerisStats
        return tState and tState.ivs and tState.ivs[sStat] or 0
    end

    local tData = Aeris.Stats.Data
    return tData and tData.ivs and tData.ivs[sStat] or 0
end

function PLAYER:GetAerisEV(sStat)
    if not Aeris.Stats:IsValidStat(sStat) then return 0 end

    if SERVER then
        local tState = self.AerisStats
        return tState and tState.evs and tState.evs[sStat] or 0
    end

    local tData = Aeris.Stats.Data
    return tData and tData.evs and tData.evs[sStat] or 0
end

