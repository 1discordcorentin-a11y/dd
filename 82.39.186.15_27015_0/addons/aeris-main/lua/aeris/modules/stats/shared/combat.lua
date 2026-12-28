-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/shared/combat.lua
Aeris = Aeris or {}
Aeris.Stats = Aeris.Stats or {}

local CFG = Aeris.Stats.Config

local function getCombat()
    return CFG.Combat or {}
end

function Aeris.Stats:LerpStatMultiplier(iValue, iMax, fMultMax)
    iValue = math.max(0, tonumber(iValue) or 0)
    iMax = math.max(1, tonumber(iMax) or 1)
    fMultMax = tonumber(fMultMax) or 1
    if fMultMax <= 1 then return 1 end
    return 1 + (fMultMax - 1) * math.Clamp(iValue / iMax, 0, 1)
end

function Aeris.Stats:GetIVMultiplier(pPlayer, sStat)
    if not IsValid(pPlayer) or not self:IsValidStat(sStat) then return 1 end

    local tCombat = getCombat()
    local tStat = CFG.Stats[sStat]
    local iMax = (tStat and tStat.iv_max) or 31
    local fMultMax = (tCombat.IVMultMax and tCombat.IVMultMax[sStat]) or 1.5
    return self:LerpStatMultiplier(pPlayer:GetAerisIV(sStat), iMax, fMultMax)
end

function Aeris.Stats:GetEVMultiplier(pPlayer, sStat)
    if not IsValid(pPlayer) or not self:IsValidStat(sStat) then return 1 end

    local tCombat = getCombat()
    local tStat = CFG.Stats[sStat]
    local iMax = (tStat and tStat.ev_max) or 252
    local fMultMax = (tCombat.EVMultMax and tCombat.EVMultMax[sStat]) or 2.0
    return self:LerpStatMultiplier(pPlayer:GetAerisEV(sStat), iMax, fMultMax)
end

function Aeris.Stats:GetStatMultiplier(pPlayer, sStat)
    if not IsValid(pPlayer) or not self:IsValidStat(sStat) then return 1 end

    return self:GetIVMultiplier(pPlayer, sStat)
        * self:GetEVMultiplier(pPlayer, sStat)
        * self:GetNatureMultiplier(pPlayer:GetAerisNature(), sStat)
end

function Aeris.Stats:GetCritChance(pPlayer)
    if not IsValid(pPlayer) then return 0 end

    local tCombat = getCombat()
    local fBase = tonumber(tCombat.CritChanceBase) or 0.05
    local fCap = tonumber(tCombat.CritChanceCap) or 0.5

    local tStat = CFG.Stats["crit"]
    local iIVMax = math.max(1, (tStat and tStat.iv_max) or 31)
    local iEVMax = math.max(1, (tStat and tStat.ev_max) or 252)
    local fIV = math.Clamp(pPlayer:GetAerisIV("crit") / iIVMax, 0, 1)
    local fEV = math.Clamp(pPlayer:GetAerisEV("crit") / iEVMax, 0, 1)
    local fProgress = (fIV * 0.5) + (fEV * 0.5)
    local fNature = self:GetNatureMultiplier(pPlayer:GetAerisNature(), "crit")
    local fT = math.Clamp(fProgress * fNature, 0, 1)

    return Lerp(fT, fBase, fCap)
end

function Aeris.Stats:GetCritDamageMult()
    local tCombat = getCombat()
    return tonumber(tCombat.CritDamageMult) or 1.3
end

function Aeris.Stats:GetPokemonBaseMaxHealth(pPlayer)
    local tCombat = getCombat()
    local fBase = tonumber(tCombat.BaseMaxHealth) or 100
    if not IsValid(pPlayer) or not pPlayer.GetCharacterPokemon then
        return fBase
    end

    local tPokemon = pPlayer:GetCharacterPokemon()
    local fPokemonHp = tPokemon and tonumber(tPokemon.hp)
    if fPokemonHp then
        return fPokemonHp
    end

    return fBase
end

function Aeris.Stats:GetDerivedMaxHealth(pPlayer)
    local fBase = self:GetPokemonBaseMaxHealth(pPlayer)
    if not IsValid(pPlayer) then return fBase end

    return math.max(1, math.floor(fBase * self:GetStatMultiplier(pPlayer, "pv") + 0.5))
end

function Aeris.Stats:GetDerivedWalkSpeed(pPlayer)
    local tCombat = getCombat()
    local fBase = tonumber(tCombat.BaseWalkSpeed) or 200
    if not IsValid(pPlayer) then return fBase end
    return fBase * self:GetStatMultiplier(pPlayer, "speed")
end

function Aeris.Stats:GetDerivedRunSpeed(pPlayer)
    local tCombat = getCombat()
    local fBase = tonumber(tCombat.BaseRunSpeed) or 400
    if not IsValid(pPlayer) then return fBase end
    return fBase * self:GetStatMultiplier(pPlayer, "speed")
end

