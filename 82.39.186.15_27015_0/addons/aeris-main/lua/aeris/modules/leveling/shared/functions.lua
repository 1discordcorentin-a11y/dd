-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/leveling/shared/functions.lua
Aeris = Aeris or {}
Aeris.Leveling = Aeris.Leveling or {}

local CFG = Aeris.Leveling.Config

function Aeris.Leveling:GetXPRequired(iLevel, sKind)
    iLevel = math.max(1, math.floor(tonumber(iLevel) or 1))

    if iLevel >= CFG.MaxLevel then
        return 0
    end

    local tCurve = CFG.Curves[sKind] or CFG.Curves.global

    return math.floor(tCurve.BaseXP * (iLevel ^ tCurve.XPExponent))
end

function Aeris.Leveling:CalcXPProgress(iLevel, iXP, sKind)
    iLevel = math.max(1, math.floor(tonumber(iLevel) or 1))
    iXP = math.max(0, math.floor(tonumber(iXP) or 0))

    if iLevel >= CFG.MaxLevel then
        return 1, 0, 0
    end

    local iRequired = self:GetXPRequired(iLevel, sKind)
    if iRequired <= 0 then
        return 1, iXP, 0
    end

    return math.Clamp(iXP / iRequired, 0, 1), iXP, iRequired
end

function Aeris.Leveling:GetLevel(ply)
    if not IsValid(ply) then return 1 end
    return ply:GetAerisLevel()
end

function Aeris.Leveling:GetXP(ply)
    if not IsValid(ply) then return 0 end
    return ply:GetAerisXP()
end

function Aeris.Leveling:GetXPProgress(ply)
    if not IsValid(ply) then return 0, 0, 0 end
    return ply:GetAerisXPProgress()
end

function Aeris.Leveling:GetPokemonLevel(ply)
    if not IsValid(ply) then return 1 end
    return ply:GetAerisPokemonLevel()
end

function Aeris.Leveling:GetPokemonXP(ply)
    if not IsValid(ply) then return 0 end
    return ply:GetAerisPokemonXP()
end

function Aeris.Leveling:GetPokemonXPProgress(ply)
    if not IsValid(ply) then return 0, 0, 0 end
    return ply:GetAerisPokemonXPProgress()
end

function Aeris.Leveling:GetActivityReward(ply, tActivity, tConfig)
    local bPokemon = ply:GetCharacterType() == "pokemon"
    local iLevel = bPokemon and ply:GetAerisPokemonLevel() or ply:GetAerisLevel()
    if iLevel >= CFG.MaxLevel then return 0, tConfig.MaxLevelMoney end

    local iRequired = self:GetXPRequired(iLevel, bPokemon and "pokemon" or "global")

    return math.max(tConfig.MinXP, math.floor(iRequired * tActivity.xpLevels)), tActivity.money or 0
end

function Aeris.Leveling:FormatReward(iXP, iMoney)
    local tParts = {}
    if iXP > 0 then tParts[1] = iXP .. " XP" end
    if iMoney > 0 then tParts[#tParts + 1] = DarkRP.formatMoney(iMoney) end

    return table.concat(tParts, " et ")
end

