-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/functions.lua
function Aeris.CharacterCreator:GetUnlockedSlots(pPlayer)
    if Aeris:IsVIP(pPlayer) or Aeris:IsVIPPlus(pPlayer) then return 3 end
    return 2
end

function Aeris.CharacterCreator:GetDeleteMinMoney()
    return GAMEMODE.Config.startingmoney
end

function Aeris.CharacterCreator:HasDeleteMoney(pPlayer)
    return (pPlayer:getDarkRPVar("money") or 0) >= self:GetDeleteMinMoney()
end

function Aeris.CharacterCreator:GetPlaceholderPokemon()
    local tStarterIds = self:GetStarterPokemonIDs()
    if tStarterIds[1] then
        return self:GetPokemonByID(tStarterIds[1])
    end
end

function Aeris.CharacterCreator:GetPokemonByID(sCharId)
    return Aeris.Config.Pokemons[sCharId]
end

function Aeris.CharacterCreator:IsStarterPokemon(sCharId)
    if not Aeris.Config.Pokemons[sCharId] then return false end

    for _, sId in ipairs(Aeris.CharacterCreator.Config.StarterPokemonIDs) do
        if sId == sCharId then return true end
    end

    return false
end

function Aeris.CharacterCreator:GetStarterPokemonIDs()
    local tIds = {}

    for _, sId in ipairs(Aeris.CharacterCreator.Config.StarterPokemonIDs) do
        if Aeris.Config.Pokemons[sId] then
            tIds[#tIds + 1] = sId
        end
    end

    return tIds
end

function Aeris.CharacterCreator:GetDefaultTrainerDraft(tCfg)
    tCfg = tCfg or self.Config.Trainer or {}

    return {
        firstName = "",
        lastName = "",
        age = tCfg.DefaultAge or 18,
        height = tCfg.DefaultHeight or 181,
        gender = "male",
    }
end

function Aeris.CharacterCreator:GetSortedPokemonIDs()
    local tIds = {}
    for sId in pairs(Aeris.Config.Pokemons or {}) do
        tIds[#tIds + 1] = sId
    end
    table.sort(tIds)
    return tIds
end

