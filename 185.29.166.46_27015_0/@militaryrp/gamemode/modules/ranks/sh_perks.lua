-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/sh_perks.lua


ParadoxMRP.Ranks = ParadoxMRP.Ranks or {}
ParadoxMRP.Ranks.Perks = ParadoxMRP.Ranks.Perks or {}

local Ranks = ParadoxMRP.Ranks

function Ranks.RegisterPerk(id, def)
assert(isstring(id) and id ~= "", "Identifiant de perk MRBS requis")
assert(istable(def), "Définition de perk MRBS invalide : " .. tostring(id))
def.id = id
def.label = def.label or id
def.defaults = def.defaults or {}
Ranks.Perks[id] = def
return def
end

local function matchesModelFilter(ply, filter)
if not isstring(filter) or string.Trim(filter) == "" then return true end
local current = string.lower(ply:GetModel() or "")
for token in string.gmatch(filter, "[^;]+") do
local candidate = string.lower(string.Trim(token))
if candidate ~= "" and candidate == current then
return true
end
end
return false
end

Ranks.RegisterPerk("max_hp", {
label = "Vie maximale",
defaults = { 100 },
apply = function(ply, data, snapshot)
local value = math.Clamp(math.floor(tonumber(data[1]) or 100), 1, 5000)
if snapshot.maxHealth == nil then
snapshot.maxHealth = ply:GetMaxHealth()
end
ply:SetMaxHealth(value)
if ply:Health() >= snapshot.maxHealth or ply:Health() > value then
ply:SetHealth(value)
end
end,
revoke = function(ply, snapshot)
if snapshot.maxHealth == nil then return end
local base = snapshot.maxHealth
if ply:Health() > base then ply:SetHealth(base) end
ply:SetMaxHealth(base)
snapshot.maxHealth = nil
end,
})

Ranks.RegisterPerk("max_armor", {
label = "Armure maximale",
defaults = { 50, true },
apply = function(ply, data, snapshot)
local value = math.Clamp(math.floor(tonumber(data[1]) or 0), 0, 5000)
local giveOnSpawn = data[2] ~= false
if snapshot.maxArmor == nil then
snapshot.maxArmor = ply:GetMaxArmor()
end
ply:SetMaxArmor(value)
if giveOnSpawn and ply:Armor() < value then
ply:SetArmor(value)
end
end,
revoke = function(ply, snapshot)
if snapshot.maxArmor == nil then return end
local base = snapshot.maxArmor
if ply:Armor() > base then ply:SetArmor(base) end
ply:SetMaxArmor(base)
snapshot.maxArmor = nil
end,
})

Ranks.RegisterPerk("extra_armor", {
label = "Armure bonus au spawn",
defaults = { 25 },
apply = function(ply, data)
local value = math.Clamp(math.floor(tonumber(data[1]) or 0), 0, 5000)
if value <= 0 then return end
local target = math.min(math.max(ply:GetMaxArmor(), value), ply:Armor() + value)
ply:SetArmor(target)
end,
})

Ranks.RegisterPerk("give_weapon", {
label = "Arme de grade",
defaults = { "" },
apply = function(ply, data)
local className = isstring(data[1]) and string.Trim(data[1]) or ""
if className == "" then return end
local weapon = ply:Give(className)
if IsValid(weapon) then
weapon.ParadoxMRP_RankWeapon = true
end
end,
})

Ranks.RegisterPerk("give_ammo", {
label = "Munitions de grade",
defaults = { "Pistol", 30 },
apply = function(ply, data)
local ammoType = isstring(data[1]) and string.Trim(data[1]) or ""
local amount = math.Clamp(math.floor(tonumber(data[2]) or 0), 0, 9999)
if ammoType == "" or amount <= 0 then return end
ply:GiveAmmo(amount, ammoType, true)
end,
})

Ranks.RegisterPerk("salary_bonus", {
label = "Modificateur de solde",

defaults = { 50, "add" },
modifySalary = function(baseSalary, data)
local value = tonumber(data[1]) or 0
local mode = data[2] or "add"
if mode == "set" then return math.max(0, math.floor(value)) end
if mode == "multiply" then return math.max(0, math.floor(baseSalary * value)) end
return math.max(0, math.floor(baseSalary + value))
end,
})

Ranks.RegisterPerk("set_bodygroup", {
label = "Bodygroup de grade",

defaults = { "Grades", 0, "" },
apply = function(ply, data)
if not matchesModelFilter(ply, data[3]) then return end
local rawGroup = data[1]
local groupID = tonumber(rawGroup)
if not groupID and isstring(rawGroup) and rawGroup ~= "" then
groupID = ply:FindBodygroupByName(rawGroup)
end
local value = math.floor(tonumber(data[2]) or 0)
if isnumber(groupID) and groupID >= 0 and value >= 0 then
ply:SetBodygroup(groupID, value)
end
end,
})

Ranks.RegisterPerk("speed_bonus", {
label = "Bonus vitesse marche / course",

defaults = { 0, 0 },
apply = function(ply, data, snapshot)
local walkDelta = math.Clamp(tonumber(data[1]) or 0, -100, 200)
local runDelta = math.Clamp(tonumber(data[2]) or 0, -100, 300)
if walkDelta == 0 and runDelta == 0 then return end
if snapshot.walkSpeed == nil then
snapshot.walkSpeed = ply:GetWalkSpeed()
snapshot.runSpeed = ply:GetRunSpeed()
end
ply:SetWalkSpeed(math.max(60, snapshot.walkSpeed + walkDelta))
ply:SetRunSpeed(math.max(80, snapshot.runSpeed + runDelta))
end,
revoke = function(ply, snapshot)
if snapshot.walkSpeed == nil then return end
ply:SetWalkSpeed(snapshot.walkSpeed)
ply:SetRunSpeed(snapshot.runSpeed)
snapshot.walkSpeed = nil
snapshot.runSpeed = nil
end,
})

