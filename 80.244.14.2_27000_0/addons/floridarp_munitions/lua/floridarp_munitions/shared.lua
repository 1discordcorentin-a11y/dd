-- oink.industries
-- lua source: addons/floridarp_munitions/lua/floridarp_munitions/shared.lua
local A, C = FloridaRPMunitions, FloridaRPMunitions.Config
A.Class = "ent_floridarp_munitions"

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

function A.IsPolice(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local j=RPExtraTeams and RPExtraTeams[ply:Team()]
    if not istable(j) then return false end
    local n,c=normalize(j.name),normalize(j.command)
    return A.CanUse(ply) or excludedNames[n]==true or excludedCommands[c]==true or
        string.find(n,"policemunicipale",1,true)~=nil or string.find(n,"asvp",1,true)~=nil
end

function A.IsM9K(wep)
    if not IsValid(wep) then return false end
    local class=string.lower(wep:GetClass() or "")
    for _,prefix in ipairs(C.WeaponPrefixes) do
        prefix=string.lower(prefix)
        if prefix ~= "" and string.sub(class,1,#prefix)==prefix then return true end
    end
    return false
end


A.GroupLabels = {
    pistol = "Pistolets",
    smg = "Pistolets-mitrailleurs",
    lmg = "Mitrailleuses légères"
}
function A.GroupSlot(group)
    return group=="pistol" and "pistol" or "automatic"
end

local explicit, categories = {}, {}
for group,classes in pairs(C.WeaponGroups) do
    for _,class in ipairs(classes) do explicit[string.lower(class)]=group end
end
for group,labels in pairs(C.WeaponCategories) do
    for _,label in ipairs(labels) do categories[string.lower(string.Trim(label))]=group end
end

function A.WeaponGroup(class)
    if not isstring(class) then return nil end
    class=string.lower(class)
    if string.sub(class,1,4)~="m9k_" or string.find(class,"base",1,true) then return nil end
    local def=weapons.GetStored(class)
    if not istable(def) or def.Spawnable==false or def.AdminOnly==true then return nil end
    local g=explicit[class]
    if g then return g,def end
    local hold=string.lower(tostring(def.HoldType or ""))
    -- Les armes de poing M9K supplémentaires sont reconnues par leur
    -- catégorie précise ou par leur type de tenue spécifique.
    if (hold=="pistol" or hold=="revolver") and
        not string.find(class,"launcher",1,true) and not string.find(class,"grenade",1,true) then
        return "pistol",def
    end
    g=categories[string.lower(string.Trim(tostring(def.Category or "")))]
    if g then
        -- Les armes lourdes rotatives et explosifs ne sont pas proposées.
        for _,token in ipairs({"minigun","launcher","rpg","rocket","grenade","napalm","flame","mortar","cannon","bomb","mine"}) do
            if string.find(class,token,1,true) then return nil end
        end
        return g,def
    end
end

function A.WeaponCatalog()
    local items,seen={},{}
    for _,swep in ipairs(weapons.GetList()) do
        local class=swep.ClassName
        if isstring(class) and not seen[class] then
            local group,def=A.WeaponGroup(class)
            if group then
                seen[class]=true
                items[#items+1]={class=class,group=group,name=string.sub(tostring(def.PrintName or class),1,96)}
            end
        end
    end
    table.sort(items,function(a,b)
        if a.group~=b.group then return a.group<b.group end
        return a.name<b.name
    end)
    while #items>math.min(C.MaxMenuWeapons,200) do table.remove(items) end
    return items
end

