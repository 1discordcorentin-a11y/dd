-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/type_chart.lua
Aeris = Aeris or {}
Aeris.Fight = Aeris.Fight or {}



local CHART = {
    neutral = {
        rock = 0.5,
        ghost = 0,
        steel = 0.5,
    },
    fire = {
        fire = 0.5,
        water = 0.5,
        plant = 2,
        ice = 2,
        insect = 2,
        rock = 0.5,
        dragon = 0.5,
        steel = 2,
    },
    water = {
        fire = 2,
        water = 0.5,
        plant = 0.5,
        ground = 2,
        rock = 2,
        dragon = 0.5,
    },
    electrik = {
        water = 2,
        electrik = 0.5,
        plant = 0.5,
        ground = 0,
        air = 2,
        dragon = 0.5,
    },
    plant = {
        fire = 0.5,
        water = 2,
        plant = 0.5,
        poison = 0.5,
        ground = 2,
        air = 0.5,
        insect = 0.5,
        rock = 2,
        dragon = 0.5,
        steel = 0.5,
    },
    ice = {
        fire = 0.5,
        water = 0.5,
        plant = 2,
        ice = 0.5,
        ground = 2,
        air = 2,
        dragon = 2,
        steel = 0.5,
    },
    fight = {
        neutral = 2,
        ice = 2,
        poison = 0.5,
        air = 0.5,
        psychic = 0.5,
        insect = 0.5,
        rock = 2,
        ghost = 0,
        dark = 2,
        steel = 2,
        fairy = 0.5,
    },
    poison = {
        plant = 2,
        poison = 0.5,
        ground = 0.5,
        rock = 0.5,
        ghost = 0.5,
        steel = 0,
        fairy = 2,
    },
    ground = {
        fire = 2,
        electrik = 2,
        plant = 0.5,
        poison = 2,
        air = 0,
        insect = 0.5,
        rock = 2,
        steel = 2,
    },
    air = {
        electrik = 0.5,
        plant = 2,
        fight = 2,
        insect = 2,
        rock = 0.5,
        steel = 0.5,
    },
    psychic = {
        fight = 2,
        poison = 2,
        psychic = 0.5,
        dark = 0,
        steel = 0.5,
    },
    insect = {
        fire = 0.5,
        plant = 2,
        fight = 0.5,
        poison = 0.5,
        air = 0.5,
        psychic = 2,
        ghost = 0.5,
        dark = 2,
        steel = 0.5,
        fairy = 0.5,
    },
    rock = {
        fire = 2,
        ice = 2,
        fight = 0.5,
        ground = 0.5,
        air = 2,
        insect = 2,
        steel = 0.5,
    },
    ghost = {
        neutral = 0,
        psychic = 2,
        ghost = 2,
        dark = 0.5,
    },
    dragon = {
        dragon = 2,
        steel = 0.5,
        fairy = 0,
    },
    dark = {
        fight = 0.5,
        psychic = 2,
        ghost = 2,
        dark = 0.5,
        fairy = 0.5,
    },
    steel = {
        fire = 0.5,
        water = 0.5,
        electrik = 0.5,
        ice = 2,
        rock = 2,
        steel = 0.5,
        fairy = 2,
    },
    fairy = {
        fire = 0.5,
        fight = 2,
        poison = 0.5,
        dragon = 2,
        dark = 2,
        steel = 0.5,
    },
}

Aeris.Fight.TypeChart = CHART

local function normalizeDefenderTypes(xTypes)
    if xTypes == nil then return {} end
    if isstring(xTypes) then
        return { xTypes }
    end
    if istable(xTypes) then
        local tOut = {}
        for _, sType in ipairs(xTypes) do
            if isstring(sType) and sType ~= "" then
                tOut[#tOut + 1] = sType
            end
        end
        return tOut
    end
    return {}
end

function Aeris.Fight:GetTypeEffectiveness(sAttackType, xDefenderTypes)
    if not isstring(sAttackType) or sAttackType == "" then return 1 end

    local tRow = CHART[sAttackType]
    local tDefs = normalizeDefenderTypes(xDefenderTypes)
    if #tDefs == 0 then return 1 end

    local fMult = 1
    for _, sDef in ipairs(tDefs) do
        local fPart = 1
        if tRow and tRow[sDef] ~= nil then
            fPart = tRow[sDef]
        end
        fMult = fMult * fPart
    end

    return fMult
end

function Aeris.Fight.IsImmuneToPsychicEffects(pPlayer)
	if not Aeris.Fight.IsTarget(pPlayer) then return false end

	local tPokemon = pPlayer:GetCharacterPokemon()
	if not tPokemon then return false end

	return Aeris.Fight:GetTypeEffectiveness("psychic", tPokemon.type) == 0
end

