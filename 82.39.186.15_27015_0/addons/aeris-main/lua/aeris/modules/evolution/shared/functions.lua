-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/shared/functions.lua
Aeris = Aeris or {}
Aeris.Evolution = Aeris.Evolution or {}

local tFamilyOf = {}
local tMembersOf = {}
local bBuilt = false

local function findRoot(sId, tParent)
    local sCur = sId
    while tParent[sCur] and tParent[sCur] ~= sCur do
        sCur = tParent[sCur]
    end

    local sWalk = sId
    while tParent[sWalk] and tParent[sWalk] ~= sWalk do
        local sNext = tParent[sWalk]
        tParent[sWalk] = sCur
        sWalk = sNext
    end

    return sCur
end

local function rebuildFamilies()
    tFamilyOf = {}
    tMembersOf = {}
    bBuilt = true

    local tEvolutions = Aeris.Evolution.Config and Aeris.Evolution.Config.Evolutions
    if not tEvolutions then return end

    local tParent = {}

    local function ensure(sId)
        if not tParent[sId] then
            tParent[sId] = sId
        end
    end

    for sFrom, tList in pairs(tEvolutions) do
        ensure(sFrom)
        for _, tEvo in ipairs(tList or {}) do
            local sTo = tEvo.to
            if isstring(sTo) and sTo ~= "" then
                ensure(sTo)
                local sRootA = findRoot(sFrom, tParent)
                local sRootB = findRoot(sTo, tParent)
                if sRootA ~= sRootB then
                    tParent[sRootB] = sRootA
                end
            end
        end
    end

    for sId in pairs(tParent) do
        local sRoot = findRoot(sId, tParent)
        tFamilyOf[sId] = sRoot
        tMembersOf[sRoot] = tMembersOf[sRoot] or {}
        tMembersOf[sRoot][#tMembersOf[sRoot] + 1] = sId
    end
end

local function ensureBuilt()
    if bBuilt == true then return end
    rebuildFamilies()
end

function Aeris.Evolution.InvalidateFamilies()
    bBuilt = false
    tFamilyOf = {}
    tMembersOf = {}
end

function Aeris.Evolution.GetFamilyId(sPokemonId)
    if not isstring(sPokemonId) or sPokemonId == "" then return end
    ensureBuilt()

    return tFamilyOf[sPokemonId] or sPokemonId
end

function Aeris.Evolution.GetFamilyMembers(sPokemonId)
    if not isstring(sPokemonId) or sPokemonId == "" then return {sPokemonId} end
    ensureBuilt()

    local sRoot = tFamilyOf[sPokemonId]
    if not sRoot then return {sPokemonId} end

    return tMembersOf[sRoot] or {sPokemonId}
end

function Aeris.Evolution.AreSameFamily(sA, sB)
    if not isstring(sA) or not isstring(sB) then return false end
    if sA == sB then return true end

    return Aeris.Evolution.GetFamilyId(sA) == Aeris.Evolution.GetFamilyId(sB)
end

