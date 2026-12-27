-- oink.industries
-- lua source: addons/floridarp_soins_police/lua/floridarp_soins_police/shared.lua
local A, C = FloridaRPSoinsPolice, FloridaRPSoinsPolice.Config
A.Class = "ent_floridarp_soins_police"

-- Neutralise accents, casse, espaces, ponctuation et suffixes VIP.
local function normalize(value)
    local s = string.lower(tostring(value or ""))
    for from,to in pairs({
        ["é"]="e", ["è"]="e", ["ê"]="e", ["ë"]="e", ["É"]="e",
        ["à"]="a", ["â"]="a", ["À"]="a", ["ç"]="c", ["Ç"]="c",
        ["î"]="i", ["ï"]="i", ["ô"]="o", ["ù"]="u", ["û"]="u",
    }) do
        s = string.gsub(s, from, to)
    end
    s = string.gsub(s, "%(vip%)", "")
    return (string.gsub(s, "[^%w]", ""))
end
A.Normalize = normalize

local function index(entries)
    local out={}
    for key,value in pairs(entries) do
        if value == true then out[normalize(key)] = true end
    end
    return out
end
local allowedNames, allowedCommands = index(C.AllowedNames), index(C.AllowedCommands)
local excludedNames, excludedCommands = index(C.ExcludedNames), index(C.ExcludedCommands)

function A.CanUse(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local j = RPExtraTeams and RPExtraTeams[ply:Team()]
    if not istable(j) then return false end
    local name, cmd = normalize(j.name), normalize(j.command)
    if excludedNames[name] or excludedCommands[cmd] or
        string.find(name,"policemunicipale",1,true) or string.find(name,"asvp",1,true) then
        return false
    end
    return allowedNames[name] == true or allowedCommands[cmd] == true
end


