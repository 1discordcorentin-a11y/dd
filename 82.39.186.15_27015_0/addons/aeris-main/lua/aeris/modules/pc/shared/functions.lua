-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pc/shared/functions.lua
function Aeris.PC.PlayerHasUnlockedPokemon(pPlayer, sPokemon)
    if not isstring(sPokemon) or sPokemon == "" then return false end

    if SERVER then
        if not IsValid(pPlayer) then return false end
        return Aeris.PC:FindPokemonUidBySpecies(pPlayer, sPokemon) ~= nil
    end

    local tUnlocked = Aeris.PC.UnlockedPokemons
    if not tUnlocked then return false end
    return tUnlocked[sPokemon] ~= nil
end

function Aeris.PC.GetPokemonRequiredLevel(sPokemonId)
    local tLevels = Aeris.PC.Config and Aeris.PC.Config.UnlockLevels
    if not tLevels then return nil end

    for iLevel, tLevel in ipairs(tLevels) do
        for _, sPkmId in ipairs(tLevel.pokemons or {}) do
            if sPkmId == sPokemonId then
                return iLevel
            end
        end
    end

    return nil
end

function Aeris.PC.GetSortedUnlockedPokemons()
    local tList = {}
    local tSeen = {}
    local tLevels = Aeris.PC.Config and Aeris.PC.Config.UnlockLevels
    local tUnlocked = CLIENT and Aeris.PC.UnlockedPokemons or {}

    if tLevels then
        for _, tLevel in ipairs(tLevels) do
            for _, sPokemonId in ipairs(tLevel.pokemons or {}) do
                if not tSeen[sPokemonId] and tUnlocked[sPokemonId] then
                    tList[#tList + 1] = sPokemonId
                    tSeen[sPokemonId] = true
                end
            end
        end
    end

    for sPokemonId in pairs(tUnlocked) do
        if not tSeen[sPokemonId] then
            tList[#tList + 1] = sPokemonId
            tSeen[sPokemonId] = true
        end
    end

    return tList
end

function Aeris.PC.GetPokemonUid(sPokemonId)
    if not CLIENT then return end
    local tUnlocked = Aeris.PC.UnlockedPokemons
    if not tUnlocked then return end
    return tonumber(tUnlocked[sPokemonId])
end

