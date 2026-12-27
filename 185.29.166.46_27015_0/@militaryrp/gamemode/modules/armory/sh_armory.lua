-- oink.industries
-- lua source: @militaryrp/gamemode/modules/armory/sh_armory.lua
ParadoxMRP.Armory = ParadoxMRP.Armory or {}

local MRP = ParadoxMRP
local Armory = MRP.Armory






Armory.Config = {armorerDistance = 180, weaponPurchaseLocked = true, playtestKits = true, freeAttachments = true}
Armory.Weapons = Armory.Weapons or {}
Armory.Attachments = Armory.Attachments or {}
Armory.Revision = Armory.Revision or 1
Armory.CatalogVersion = Armory.CatalogVersion or 0

Paradox.RegisterCharacterVar("armoryPresets", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = false,
sendPermanently = false,
saveSQL = { date = "20261223" },
})

local categories = {
gadget = "Gadgets",
medical = "Matériel médical",
assault = "Fusils d’assaut", lmg = "Mitrailleuses", sniper = "Fusils de précision",
dmr = "Fusils de précision", smg = "Pistolets-mitrailleurs", pistol = "Pistolets",
shotgun = "Fusils à pompe", launcher = "Lanceurs", grenade_launcher = "Lance-grenades",
primary = "Principale", secondary = "Secondaire", special = "Spéciale", utility = "Équipement",
}

function Armory.CategoryLabel(key)
return categories[key] or key or ""
end

local weaponSlots = {primary = true, secondary = true, special = true, utility = true, melee = true}
local accessorySlots = {
optic = true, barrel = true, underbarrel = true, light = true,
laser = true, magazine = true, other = true,
}

function Armory.IsValidSlot(kind, slot)
if kind == "weapon" then return weaponSlots[slot] == true end
return kind == "attachment" and accessorySlots[slot] == true
end

function Armory.AreWeaponSkinsEnabled()
local settings = MRP.Settings
local armory = istable(settings) and settings.armory

return istable(armory) and armory.allowWeaponSkins == true
end

function Armory.IsSkinAttachment(id)
if not isstring(id) or id == "" then return false end

local weaponsMod = MRP.Weapons

if weaponsMod and isfunction(weaponsMod.GetSkinDef) and weaponsMod.GetSkinDef(id) ~= nil then
return true
end

if weaponsMod and istable(weaponsMod.Attachments) then
local known = weaponsMod.Attachments[id]

if istable(known) then return known.slot == "skin" end
end

if weaponsMod and isfunction(weaponsMod.GetAttachmentInfo) then
local info = weaponsMod.GetAttachmentInfo(id)

if istable(info) then return info.slot == "skin" end
end

return false
end

local RETIRED_CAMOS = {
mrp_skin_platinum = true,
mrp_camo_foliage_3d = true,
}


function Armory.IsRetiredCamo(id)
if not isstring(id) then return false end
if TFA and TFA.Attachments and TFA.Attachments.Atts and TFA.Attachments.Atts[id] then return false end

return RETIRED_CAMOS[id] == true
or id:find("^marnal_habit_") ~= nil
or id:find("^marnal_teinte_") ~= nil
end


Armory.RetiredWeapons = {
tfa_inss_mk14ebr = true,

["9k38_igla"] = true,
}


local setAside = MarnalSetAside or {Attachments = {}, Weapons = {}}
table.Merge(Armory.RetiredWeapons, setAside.Weapons)

function Armory.IsSetAside(attID)
return setAside.Attachments[attID] == true
end

function Armory.Slot(rule)

if rule.slot == "special" or rule.slot == "melee" then return "utility" end
return rule.slot
end

local function findJob(command)
for _, job in pairs(Paradox.Jobs) do
if job.command == command then return job end
end
end

local function assignment(class)
local registry = MARNAL_WEAPONS
local entry = registry and registry.Registry and registry.Registry[class]
local config = registry and registry.Config
local nation = config and config.Assignments and config.Assignments[class] or entry and entry.nation
return entry and (entry.kind or entry.category), nation
end

Armory.TubeDelay = MARNAL_TUBE.Times.marnal_rpg26.swap
Armory.Tubes = {
marnal_at4={faction="france",name="AT4",model="models/marnal/w_at4_uc.mdl"},
marnal_rpg26={faction="russie",name="RPG-26",model="models/marnal/w_rpg26.mdl"}
}
local laser = "weapon_marnal_laser"

Armory.Igla = "marnal_igla"
Armory.IglaReserve = 1



function Armory.LauncherDenial(class, faction, job)
local tube = Armory.Tubes[class == "marnal_at4_2" and "marnal_at4" or class]
if not tube and class ~= Armory.Igla then return end

if tube and faction ~= tube.faction then
return tube.faction == "france" and "Réservé aux Français." or "Réservé aux Russes."
end

local entry = isstring(job) and findJob(job)
if not entry or not entry.launchers then return "Réservé aux artilleurs et spécialistes." end
end



Armory.FieldKit = "marnal_field_kit"
local function fieldKitJob(ctx)
local job = isstring(ctx.job) and findJob(ctx.job)
return job and job.medicOption and job or nil
end

function Armory.IsHidden(class, ctx)
if class == Armory.Igla then return not weapons.GetStored(class) end
return class == Armory.FieldKit and not fieldKitJob(ctx)
end

local function evaluateFieldKit(ctx)
local job = fieldKitJob(ctx)
if not job then return "unavailable", "Réservé aux forces spéciales." end
local holder = MRP.Medical.FieldKitHolder(job)
if holder and holder ~= ctx.player then
return "unavailable", "Déjà pris par " .. MRP.Identity.GetDisplayName(holder, holder, true) .. "."
end
return "owned", "Dotation gratuite."
end

function Armory.BlockedLauncher(class,rule)
if class=="marnal_at4_2" then return true end
if Armory.Tubes[class] then return false end
return class == "tfa_ins2_rpg7_scoped" or class == "tfa_ins2_panzerfaust3"
or assignment(class) == "launcher" or (rule and rule.category == "launcher")
end

local function defaultSlot(category, slot)
if category == "launcher" or category == "grenade_launcher" then return "special" end
if category == "pistol" then return "secondary" end
if categories[category] then return "primary" end
if slot == 1 then return "secondary" end
if slot == 0 or (slot and slot >= 3) then return "utility" end
return "primary"
end

local function itemRule(id, rule, previous)
local previousRule = previous or {}
local shop, enabled = rule.shopOnly, rule.enabled
if shop == nil then shop = previousRule.shopOnly end
if enabled == nil then enabled = previousRule.enabled end
return {
name = rule.name or previousRule.name or id,
enabled = enabled ~= false,
price = math.Clamp(math.floor(tonumber(rule.price or previousRule.price) or 0), 0, 16777215),
paymentSource = (rule.paymentSource or previousRule.paymentSource) == "regiment" and "regiment" or "personal",
allowedFactions = rule.allowedFactions
or (rule.faction and rule.faction ~= "" and {[rule.faction] = true})
or previousRule.allowedFactions,
minRank = math.Clamp(math.floor(tonumber(rule.minRank or previousRule.minRank) or 1), 1, 64),
minLevel = math.Clamp(math.floor(tonumber(rule.minLevel or previousRule.minLevel) or 1), 1, 100),
minEchelon = math.Clamp(math.floor(tonumber(rule.minEchelon or previousRule.minEchelon) or 0), 0, 20),
requiredTraining = rule.requiredTraining or previousRule.requiredTraining or "",
requiredJob = rule.requiredJob or previousRule.requiredJob or "",
shopOnly = shop == true,
}
end

function Armory.NormalizeWeapon(class, rule)
local old = Armory.Weapons[class] or {}
local item = itemRule(class, rule, old)
local kind, nation = assignment(class)
if not item.allowedFactions and (nation == "fr" or nation == "ru") then
item.allowedFactions = {[nation == "fr" and "france" or "russie"] = true}
end
if nation == "shop" and rule.shopOnly == nil and old.shopOnly == nil then item.shopOnly = true end
item.slot = rule.slot or old.slot or defaultSlot(kind)
item.model = rule.model or old.model or ""
item.category = rule.category or old.category or kind or Armory.Slot(item)
item.description = rule.description or old.description or ""
item.image = rule.image or old.image or ("marnal_tfa_catalog/armory/" .. class .. ".png")
local tube = Armory.Tubes[class]
if tube or class == laser then
item.enabled, item.price, item.shopOnly, item.allowedFactions = true, 0, false, tube and {[tube.faction]=true} or nil
item.image = "marnal_tfa_catalog/armory/" .. class .. ".png"
item.slot = "utility"
item.category = tube and "launcher" or "gadget"
item.name = tube and (tube.name .. " ×2") or "Désignateur laser"
item.model = tube and tube.model or "models/himars/binocular.mdl"
item.description = tube and "Deux tubes jetables. Le second se prend dans le dos après le premier tir." or "Marque un point sur le F4, le PDA et le CAESAR. Maintenir le clic gauche pour suivre un véhicule adverse."
end
return item
end

function Armory.NormalizeAttachment(attID, rule)
local old = Armory.Attachments[attID] or {}
local item = itemRule(attID, rule, old)
item.id = attID
item.slot = rule.slot or old.slot or "other"
return item
end

function Armory.RegisterWeapon(class, rule)
assert(isstring(class) and class ~= "" and istable(rule), "Invalid armory weapon rule")
Armory.Weapons[class] = Armory.NormalizeWeapon(class, rule)
Armory.CatalogVersion = Armory.CatalogVersion + 1
end

function Armory.RegisterAttachment(attID, rule)
assert(isstring(attID) and attID ~= "" and istable(rule), "Invalid armory attachment rule")
Armory.Attachments[attID] = Armory.NormalizeAttachment(attID, rule)
Armory.CatalogVersion = Armory.CatalogVersion + 1
end





local previewClass, previewFrame, previewDefinition
local definitions = {}
local function mounted(class)
if not weapons or not weapons.Get then return end
if SERVER then
definitions[class] = definitions[class] or weapons.Get(class)
return definitions[class]
end
local frame = isfunction(FrameNumber) and FrameNumber() or 0
if previewClass ~= class or previewFrame ~= frame then
previewClass, previewFrame, previewDefinition = class, frame, (MarnalReadWeapon or weapons.Get)(class)
end
return previewDefinition
end
Armory.Definition = mounted

local function mountedOptions(class)
if class == MRP.Parachute.Class then return MRP.Parachute.SkinByID end
return TFA and TFA.Attachments and TFA.Attachments.Atts or {}
end

local function applyStatMod(val, mod, mockWep)
if mod == nil then return val end

if isnumber(mod) then return mod end

if isfunction(mod) and isnumber(val) then
local result = mod(mockWep, val)

if isnumber(result) and result == result then return result end
end

return val
end

local function applyWeaponTable(state, tbl, mockWep)
if not istable(tbl) then return end

local prim = istable(tbl.Primary) and tbl.Primary or nil

if prim then
state.damage = applyStatMod(state.damage, prim.Damage, mockWep)
state.capacity = applyStatMod(state.capacity, prim.ClipSize, mockWep)
state.rpm = applyStatMod(state.rpm, prim.RPM, mockWep)
state.spread = applyStatMod(state.spread, prim.Spread, mockWep)
state.spread = applyStatMod(state.spread, prim.Accuracy, mockWep)

local recoilMod = prim.KickUp ~= nil and prim.KickUp or prim.Recoil
state.recoil = applyStatMod(state.recoil, recoilMod, mockWep)
state.numShots = applyStatMod(state.numShots, prim.NumShots, mockWep)

if isnumber(state.numShots) then
mockWep.Primary.NumShots = state.numShots
end
end

local moveMod = tbl.RegularMoveSpeedMultiplier ~= nil and tbl.RegularMoveSpeedMultiplier or tbl.MoveSpeed
state.moveSpeed = applyStatMod(state.moveSpeed, moveMod, mockWep)
state.ironSightTime = applyStatMod(state.ironSightTime, tbl.IronSightTime, mockWep)
end

local function applySingleAttachment(state, available, overrides, id, mockWep)
if not isstring(id) then return end

local att = available[id]

if istable(att) then applyWeaponTable(state, att.WeaponTable, mockWep) end

if overrides and istable(overrides[id]) then applyWeaponTable(state, overrides[id], mockWep) end
end

local function applySelectedAttachments(state, definition, primary, selected, available)
local mockPrimary = {}

for k, v in pairs(primary) do
mockPrimary[k] = v
end

mockPrimary.NumShots = state.numShots

local mockWep = {Primary = mockPrimary, Primary_TFA = mockPrimary}
local overrides = istable(definition.AttachmentTableOverride) and definition.AttachmentTableOverride or nil
local firstKey, firstID = next(selected)

if firstKey ~= nil and next(selected, firstKey) == nil then
applySingleAttachment(state, available, overrides, firstID, mockWep)

return
end

for _, id in SortedPairs(selected) do
applySingleAttachment(state, available, overrides, id, mockWep)
end
end

local function statsForDefinition(definition, class, selected, available)
local primary = istable(definition.Primary) and definition.Primary or {}
local moveSpeed = (MARNAL_WEAPONS and isfunction(MARNAL_WEAPONS.GetMoveMultiplier)
and MARNAL_WEAPONS.GetMoveMultiplier(class))
or tonumber(definition.RegularMoveSpeedMultiplier or definition.MoveSpeed) or 1
local state = {
damage = tonumber(primary.Damage),
capacity = tonumber(primary.ClipSize),
rpm = tonumber(primary.RPM),
recoil = tonumber(primary.KickUp or primary.Recoil),
spread = tonumber(primary.Spread),
numShots = tonumber(primary.NumShots) or 1,
moveSpeed = moveSpeed,
ironSightTime = tonumber(definition.IronSightTime) or 0.25,
}

if istable(selected) and next(selected) then
applySelectedAttachments(state, definition, primary, selected, available)
end

local spread = state.spread and math.max(0, state.spread) or nil
local shots = math.max(1, state.numShots or 1)

return {
damage = state.damage and math.max(0, state.damage * shots) or nil,
capacity = state.capacity and math.max(0, math.floor(state.capacity + 0.5)) or nil,
rpm = state.rpm and math.max(0, state.rpm) or nil,
recoil = state.recoil and math.max(0, state.recoil) or nil,
spread = spread,
precision = spread and math.Clamp(math.floor(100 * (1 - spread) + 0.5), 0, 100) or nil,
mobility = state.moveSpeed and math.Clamp(math.floor(state.moveSpeed * 100 + 0.5), 0, 100) or nil,
adsTime = state.ironSightTime and math.max(0, math.floor(state.ironSightTime * 1000 + 0.5)) or nil,
}
end


function Armory.Stats(class, selected)
local definition = mounted(class)

if not definition then return {} end

return statsForDefinition(definition, class, selected, mountedOptions())
end

Armory.StatsWithAttachments = Armory.Stats

Armory.StatSpecs = {
{key = "damage", invert = false},
{key = "precision", invert = false},
{key = "recoil", invert = true},
{key = "rpm", invert = false},
{key = "mobility", invert = false},
{key = "adsTime", invert = true},
}

local GENERIC_HEADERS = {
optic = true, optics = true, sight = true, sights = true, scope = true, scopes = true,
barrel = true, muzzle = true, silencer = true, suppressor = true, muzzlebarrel = true,
underbarrel = true, grip = true, foregrip = true, bipod = true, handguard = true,
tactical = true, laser = true, light = true, flashlight = true, rail = true, rails = true,
laserlight = true, ammo = true, ammunition = true, magazine = true, magazines = true,
mag = true, mags = true, stock = true, skin = true, skins = true, finish = true,
camo = true, camouflage = true, paint = true, attachment = true, attachments = true,
accessory = true, accessories = true, other = true, misc = true,
grenadelauncher = true, launcher = true,
}

local function isGenericHeader(header)
if header == "" or string.sub(header, 1, 1) == "#" then return true end

local normalized = string.gsub(string.lower(header), "[%s/_%-]+", "")

return GENERIC_HEADERS[normalized] == true
end

local function localizedWeaponMeta(weaponsMod, class, definition)
local name = definition.PrintName or class
local description = isstring(definition.Purpose) and definition.Purpose or ""

if not weaponsMod or not weaponsMod.GetWeaponMeta then
return name, description
end

local source = isstring(definition.ClassName) and definition or class
local meta = weaponsMod.GetWeaponMeta(source)

if not istable(meta) then
return name, description
end

if isstring(meta.name) and meta.name ~= "" and (meta.name ~= class or name == class) then
name = meta.name
end

if isstring(meta.purpose) and meta.purpose ~= "" then
description = meta.purpose
end

return name, description
end

local potentialCache, potentialCacheCount, potentialCacheRev = {}, 0, nil

function Armory.DiscoverMountedTFA()
potentialCache, potentialCacheCount = {}, 0

local weaponsMod = MRP.Weapons
for _,class in ipairs({"marnal_at4","marnal_rpg26",laser}) do
if weapons and weapons.GetStored(class) then Armory.RegisterWeapon(class,{}) end
end

if weapons and weapons.GetList then
for _, swep in ipairs(weapons.GetList()) do
local class = swep.ClassName

if isstring(class) and swep.Spawnable and not swep.AdminOnly and not Armory.Weapons[class]
and not Armory.RetiredWeapons[class]
and (swep.IsTFAWeapon or weapons.IsBasedOn(class, "tfa_gun_base")) then
local definition = mounted(class) or swep
local kind = assignment(class)
local name, description = localizedWeaponMeta(weaponsMod, class, definition)

Armory.RegisterWeapon(class, {
name = name,
slot = defaultSlot(kind, definition.Slot),
price = 1500,
model = definition.WorldModel or "",
category = kind,
description = description,
})
end
end
end

local skinsEnabled = Armory.AreWeaponSkinsEnabled()

for id, att in pairs(mountedOptions()) do
if isstring(id) and istable(att) and not Armory.Attachments[id]
and (skinsEnabled or not Armory.IsSkinAttachment(id)) then
local info = weaponsMod and weaponsMod.GetAttachmentInfo and weaponsMod.GetAttachmentInfo(id, att)
local attName = info and isstring(info.name) and info.name ~= "" and info.name or att.Name or id
local attSlot = info and isstring(info.slot) and Armory.IsValidSlot("attachment", info.slot)
and info.slot or nil

Armory.RegisterAttachment(id, {name = attName, slot = attSlot, price = 400})
end
end


definitions = {}
Armory.CatalogVersion = Armory.CatalogVersion + 1
end

if SERVER then
hook.Add("TFAAttachmentsInitialized", "ParadoxMRP:RefreshArmory", Armory.DiscoverMountedTFA)
end

local function collectRawGroupOptions(atts, available, skinsEnabled)
local options = {}

for key, id in pairs(atts) do
if isnumber(key) and isstring(id) and available[id]
and (skinsEnabled or not Armory.IsSkinAttachment(id)) then
options[#options + 1] = {index = key, id = id}
end
end

if #options > 1 then
table.sort(options, function(a, b) return a.index < b.index end)
end

return options
end

local function resolveGroupSlotMeta(weaponsMod, entry, usedCounts)
if not weaponsMod or not weaponsMod.ResolveSlotInfo then
return "other", "settings", nil
end

local info = weaponsMod.ResolveSlotInfo({
header = entry.header,
name = entry.rawName,
options = entry.options,
}, usedCounts)

if not istable(info) then return "other", "settings", nil end

local slotKey = isstring(info.slot) and info.slot or "other"
local icon = isstring(info.icon) and info.icon or "settings"
local resolvedLabel = slotKey ~= "other" and isstring(info.label) and info.label ~= "" and info.label or nil

return slotKey, icon, resolvedLabel
end



function Armory.Groups(class, definition)
local resolved = definition or mounted(class)
local available = mountedOptions(class)
local skinsEnabled = Armory.AreWeaponSkinsEnabled()
local rawGroups = {}

for index, group in pairs(resolved and resolved.Attachments or {}) do
if isnumber(index) and istable(group) and istable(group.atts) then
local options = collectRawGroupOptions(group.atts, available, skinsEnabled)

if #options > 0 then
rawGroups[#rawGroups + 1] = {
index = index,
header = isstring(group.header) and string.Trim(group.header) or "",
rawName = isstring(group.name) and string.Trim(group.name) or "",
options = options,
}
end
end
end

table.sort(rawGroups, function(a, b) return a.index < b.index end)

local weaponsMod = MRP.Weapons
local usedCounts = {}
local groups = {}

for i = 1, #rawGroups do
local entry = rawGroups[i]
local customHeader = entry.header ~= "" and entry.header or entry.rawName
local slotKey, icon, resolvedLabel = resolveGroupSlotMeta(weaponsMod, entry, usedCounts)

if skinsEnabled or slotKey ~= "skin" then
local displayName

if customHeader ~= "" and not isGenericHeader(customHeader) then
displayName = customHeader
elseif resolvedLabel then
displayName = resolvedLabel
else
displayName = "Emplacement " .. entry.index
end

groups[#groups + 1] = {
index = entry.index,
name = displayName,
slotKey = slotKey,
icon = icon,
options = entry.options,
}
end
end

return groups
end

local function meetsDependency(required, used)
if isstring(required) then return used[required] end
if not istable(required) then return true end
local all = required.type == "AND"
for k, id in pairs(required) do
if k ~= "type" and k ~= "BaseClass" then
if all and not used[id] then return false end
if not all and used[id] then return true end
end
end
return all
end

local function hasOption(group, id)
if not istable(group) or not istable(group.atts) then return false end
for index, key in pairs(group.atts) do
if isnumber(index) and key == id then return true end
end
return false
end

local function validateForDefinition(definition, selected, available)
if not definition or not istable(selected) then return false, "Équipement introuvable." end

local used = {}
local skinsEnabled = Armory.AreWeaponSkinsEnabled()

for key, id in pairs(selected) do
local index = tonumber(key)
local group = definition.Attachments and definition.Attachments[index]

if not index or tostring(index) ~= key or used[id] or not available[id] or not hasOption(group, id) then
return false, "Accessoire incompatible."
end

if not skinsEnabled and Armory.IsSkinAttachment(id) then
return false, "Les camouflages d'armes sont temporairement désactivés."
end

used[id] = true
end

for id in pairs(used) do
local excludes = definition.AttachmentExclusions and definition.AttachmentExclusions[id]

for _, other in pairs(excludes or {}) do
if used[other] then return false, "Ces accessoires sont incompatibles." end
end

local requires = definition.AttachmentDependencies and definition.AttachmentDependencies[id]

if not meetsDependency(requires, used) then return false, "Autre accessoire requis." end
end

return true
end

function Armory.ValidateSelection(class, selected)
return validateForDefinition(mounted(class), selected, mountedOptions(class))
end

local MAX_LOADOUT_ATTS = 12
local MAX_POTENTIAL_EVALS = 256
local MAX_POTENTIAL_CACHE = 256

local function updateMetricBound(bounds, spec, val)
local b = bounds[spec.key]

if not b then
bounds[spec.key] = {best = val, worst = val}

return
end

if spec.invert then
if val < b.best then b.best = val end

if val > b.worst then b.worst = val end

return
end

if val > b.best then b.best = val end

if val < b.worst then b.worst = val end
end

local function mergeStatBounds(bounds, stats)
if not istable(stats) then return end

for i = 1, #Armory.StatSpecs do
local spec = Armory.StatSpecs[i]
local val = stats[spec.key]

if isnumber(val) then updateMetricBound(bounds, spec, val) end
end
end

local function addDeps(definition, id, outSet)
local requires = definition.AttachmentDependencies and definition.AttachmentDependencies[id]

if isstring(requires) then
if outSet[requires] then return false end

outSet[requires] = true

return true
end

if not istable(requires) then return false end

local added = false

for k, reqID in pairs(requires) do
if k ~= "type" and k ~= "BaseClass" and isstring(reqID) and not outSet[reqID] then
outSet[reqID] = true
added = true
end
end

return added
end

local function isConstrainedAtt(definition, id)
local excl = definition.AttachmentExclusions and definition.AttachmentExclusions[id]

if istable(excl) and next(excl) ~= nil then return true end

local req = definition.AttachmentDependencies and definition.AttachmentDependencies[id]

return req ~= nil
end

local function collectGroupOptionIDs(options, available)
local ids = {}

for _, opt in ipairs(options) do
local id = istable(opt) and opt.id or (isstring(opt) and opt or nil)
local st = istable(opt) and opt.state or nil
local ok = st == nil or st == "owned" or st == "buy" or st == "funds_locked"

if isstring(id) and available[id] and ok then
ids[#ids + 1] = id
end
end

return ids
end

local function collectAvailableGroups(availableGroups, available)
local clean = {}

if not istable(availableGroups) then return clean end

for _, group in ipairs(availableGroups) do
if istable(group) and group.index ~= nil and istable(group.options) then
local ids = collectGroupOptionIDs(group.options, available)

if #ids > 0 then
clean[#clean + 1] = {key = tostring(group.index), ids = ids}
end
end
end

return clean
end

local function buildPotentialCacheKey(class, cleanGroups)
local parts = {class}

for i = 1, #cleanGroups do
local g = cleanGroups[i]
local sortedIDs = {}

for k = 1, #g.ids do
sortedIDs[k] = g.ids[k]
end

table.sort(sortedIDs)
parts[#parts + 1] = g.key .. "=" .. table.concat(sortedIDs, ",")
end

if #parts > 2 then
local tail = {}

for i = 2, #parts do
tail[#tail + 1] = parts[i]
end

table.sort(tail)

return class .. "|" .. table.concat(tail, ";")
end

return table.concat(parts, "|")
end

local function pickGroupCandidates(ids, byOpt, baseVal, key, preferHigher, definition)
local scored = {}

for _, id in ipairs(ids) do
local stats = byOpt[id]
local val = stats and stats[key]

if isnumber(val) and ((preferHigher and val > baseVal) or (not preferHigher and val < baseVal)) then
scored[#scored + 1] = {id = id, val = val, delta = math.abs(val - baseVal)}
end
end

if #scored == 0 then return nil, 0 end

table.sort(scored, function(a, b)
if preferHigher then return a.val > b.val end

return a.val < b.val
end)

local chosen, seen, freeKept = {}, {}, 0

for _, item in ipairs(scored) do
local constrained = isConstrainedAtt(definition, item.id)

if constrained or freeKept < 2 then
chosen[#chosen + 1] = item.id
seen[item.id] = true

if not constrained then freeKept = freeKept + 1 end
end
end

return chosen, scored[1].delta, seen
end

local function expandDependencies(definition, depSet)
local added = true

while added do
added = false

local pending = {}

for depID in pairs(depSet) do
pending[#pending + 1] = depID
end

for i = 1, #pending do
if addDeps(definition, pending[i], depSet) then added = true end
end
end
end

local function attachDependencyOption(byKey, ordered, groupKey, id)
local entry = byKey[groupKey]

if not entry then
entry = {key = groupKey, ids = {}, seen = {}, delta = 0}
byKey[groupKey] = entry
ordered[#ordered + 1] = entry
end

if not entry.seen[id] then
entry.seen[id] = true
entry.ids[#entry.ids + 1] = id
end
end

local function includeDependencySlots(cleanGroups, depSet, byKey, ordered, definition)
expandDependencies(definition, depSet)

for _, group in ipairs(cleanGroups) do
for _, id in ipairs(group.ids) do
if depSet[id] then
attachDependencyOption(byKey, ordered, group.key, id)
end
end
end
end

local function buildMetricCandidates(cleanGroups, singleMap, baseVal, key, preferHigher, definition)
local byKey, depSet, ordered = {}, {}, {}

for _, group in ipairs(cleanGroups) do
local chosen, topDelta, seen = pickGroupCandidates(
group.ids, singleMap[group.key], baseVal, key, preferHigher, definition
)

if chosen then
local entry = {key = group.key, ids = chosen, seen = seen, delta = topDelta}
byKey[group.key] = entry
ordered[#ordered + 1] = entry

for _, id in ipairs(chosen) do
addDeps(definition, id, depSet)
end
end
end

if next(depSet) then
includeDependencySlots(cleanGroups, depSet, byKey, ordered, definition)
end

table.sort(ordered, function(a, b) return a.delta > b.delta end)

return ordered
end

local function evaluateCandidateSelection(definition, class, available, selection, bounds)
if validateForDefinition(definition, selection, available) then
mergeStatBounds(bounds, statsForDefinition(definition, class, selection, available))
end
end

local function exploreStep(ctx, pos, count)
if ctx.evals >= MAX_POTENTIAL_EVALS then return end

if pos > #ctx.slotCands then
if count == 0 or count > MAX_LOADOUT_ATTS then return end

ctx.evals = ctx.evals + 1
evaluateCandidateSelection(ctx.definition, ctx.class, ctx.available, ctx.selection, ctx.bounds)

return
end

local slot = ctx.slotCands[pos]

if count < MAX_LOADOUT_ATTS then
for i = 1, #slot.ids do
ctx.selection[slot.key] = slot.ids[i]
exploreStep(ctx, pos + 1, count + 1)

if ctx.evals >= MAX_POTENTIAL_EVALS then break end
end
end

ctx.selection[slot.key] = nil
exploreStep(ctx, pos + 1, count)
end

local function exploreCandidates(definition, class, available, slotCands, bounds)
if #slotCands == 0 then return end

local ctx = {
definition = definition,
class = class,
available = available,
slotCands = slotCands,
bounds = bounds,
selection = {},
evals = 0,
}
exploreStep(ctx, 1, 0)
end

local function cachePotentialResult(cacheKey, bounds)
if potentialCacheCount >= MAX_POTENTIAL_CACHE then
potentialCache, potentialCacheCount = {}, 0
end

potentialCache[cacheKey] = bounds
potentialCacheCount = potentialCacheCount + 1
end


function Armory.WeaponPotential(class, availableGroups, definition)
local available = mountedOptions()
local cleanGroups = collectAvailableGroups(availableGroups, available)
local rev = Armory.Revision or 1

if potentialCacheRev ~= rev then
potentialCache, potentialCacheCount, potentialCacheRev = {}, 0, rev
end

local cacheKey = buildPotentialCacheKey(class, cleanGroups)
local cached = potentialCache[cacheKey]

if cached then return cached end

local resolved = definition or mounted(class)

if not resolved then return {} end

local base = statsForDefinition(resolved, class, nil, available)
local bounds = {}
mergeStatBounds(bounds, base)

if #cleanGroups == 0 then
cachePotentialResult(cacheKey, bounds)

return bounds
end

local singleMap, singleSel = {}, {}

for _, group in ipairs(cleanGroups) do
local byOpt = {}

for _, id in ipairs(group.ids) do
singleSel[group.key] = id
local st = statsForDefinition(resolved, class, singleSel, available)
byOpt[id] = st

if validateForDefinition(resolved, singleSel, available) then
mergeStatBounds(bounds, st)
end
end

singleSel[group.key] = nil
singleMap[group.key] = byOpt
end

for _, spec in ipairs(Armory.StatSpecs) do
local baseVal = base[spec.key]

if isnumber(baseVal) then
local bestCands = buildMetricCandidates(
cleanGroups, singleMap, baseVal, spec.key, not spec.invert, resolved
)
exploreCandidates(resolved, class, available, bestCands, bounds)

local worstCands = buildMetricCandidates(
cleanGroups, singleMap, baseVal, spec.key, spec.invert, resolved
)
exploreCandidates(resolved, class, available, worstCands, bounds)
end
end

cachePotentialResult(cacheKey, bounds)

return bounds
end

local function mergeBoundPair(bounds, spec, b)
local acc = bounds[spec.key]

if not acc then
bounds[spec.key] = {best = b.best, worst = b.worst}

return
end

if spec.invert then
if b.best < acc.best then acc.best = b.best end

if isnumber(b.worst) and (not isnumber(acc.worst) or b.worst > acc.worst) then acc.worst = b.worst end
else
if b.best > acc.best then acc.best = b.best end

if isnumber(b.worst) and (not isnumber(acc.worst) or b.worst < acc.worst) then acc.worst = b.worst end
end
end

local function mergeWeaponBounds(bounds, weaponBounds)
for _, spec in ipairs(Armory.StatSpecs) do
local b = weaponBounds[spec.key]

if istable(b) and isnumber(b.best) then
mergeBoundPair(bounds, spec, b)
end
end
end


function Armory.ArsenalBounds(entries)
local bounds = {}

if not istable(entries) then return bounds end

for _, entry in ipairs(entries) do
local weaponBounds = istable(entry) and isstring(entry.class)
and (entry.bounds or Armory.WeaponPotential(entry.class, entry.groups, entry.definition))
local comparable = istable(weaponBounds)
and (weaponBounds.damage ~= nil or weaponBounds.rpm ~= nil
or weaponBounds.recoil ~= nil or weaponBounds.precision ~= nil)

if comparable then mergeWeaponBounds(bounds, weaponBounds) end
end

return bounds
end

if SERVER then
function Armory.IsValidGate(training, command, faction)
if faction ~= "" and not MRP.GetFaction(faction) then return false end
local certificate = training ~= "" and MRP.JobPermissions.certificates[training]
local job = command ~= "" and findJob(command)
if training ~= "" and not certificate or command ~= "" and not job then return false end
if job and certificate and job.faction ~= certificate.faction then return false end

return faction == ""
or ((not job or job.faction == faction) and (not certificate or certificate.faction == faction))
end

function Armory.BuildContext(ply, weaponClass)
local char = ply:GetChar()
if not char then return end
local own = MRP.Logistics.GetOwnership(char.id)
local faction = char:GetFaction()
local access = MRP.GetJobAccess(ply)
local job = Paradox.Jobs[char:GetJob()]
local current, groupID, group = MRP.Ranks.GetPlayerRank(ply)
return {
player = ply,
characterID = char.id,
faction = faction,
rankID = current and current.id or char:GetRankID(),
groupID = groupID,
unit = char:GetRegimentID(),
ranks = group and group.ranks,
echelon = MRP.Ranks.GetPlayerEchelon(ply),
level = char:GetLevel(),
money = char:GetMoney(),

regimentMoney = access and access.characterID == char.id
and MRP.Logistics.GetUnitBalance(access.regiment) or 0,
weaponClass = weaponClass,
ownedWeapons = own.weapons,
ownedAttachments = own.attachments,
earned = access and access.characterID == char.id and access.earned,
job = job and job == Paradox.JobsByTeam[ply:Team()] and not MRP.JobDenial(ply, job) and job.command,
}
end
end

local function formatAllowedFactionNames(factions)
local names = {}

for id, allowed in SortedPairs(factions) do
if allowed then
local faction = MRP.Factions[id]
names[#names + 1] = faction and faction.country or id
end
end

return "Faction · " .. table.concat(names, " / ")
end



local function accessDenial(rule, ctx, info)
local state, reason
local function check(ok, code, message, label)
if not ok and not state then state, reason = code, message end

if info and label then info.lines[#info.lines + 1] = {label, ok == true} end
end

local factions = rule.allowedFactions

if factions and next(factions) then
local factionLabel = info and formatAllowedFactionNames(factions) or nil
check(factions[ctx.faction], "faction_locked", "Réservé à une autre faction.", factionLabel)
end

local job = rule.requiredJob ~= "" and findJob(rule.requiredJob)
local certificate = rule.requiredTraining ~= "" and MRP.JobPermissions
and MRP.JobPermissions.certificates[rule.requiredTraining]

if rule.minRank > 1 then
local groupID, unit = ctx.groupID, ctx.unit
local faction = job and job.faction or certificate and certificate.faction

if not faction and factions and not factions[ctx.faction] then faction = next(factions) end

if job then
local _, id = MRP.Ranks.GetGroupForJob(job)
groupID, unit = id or groupID, job.regiment or unit
elseif faction and faction ~= ctx.faction then
groupID, unit = faction, ""
end

local group = groupID and MRP.Ranks.GetGroup(groupID)
local ranks = group and group.ranks or ctx.ranks
local rank = ranks and ranks[rule.minRank]
local ok = (ctx.rankID or 1) >= rule.minRank and (not groupID or groupID == ctx.groupID)
and (not ranks or rank ~= nil)

if info then
info.rank, info.met, info.group, info.unit = rule.minRank, ok, groupID, unit
end

if not ok and not state then
check(ok, "rank_locked", rank and (rank.name .. " requis") or ("Grade " .. rule.minRank .. " requis"))
end
end


if rule.minEchelon > 0 then
local ok = (ctx.echelon or 0) >= rule.minEchelon

if info or (not ok and not state) then
local label = "Échelon " .. rule.minEchelon
check(ok, "echelon_locked", label .. " requis", label)
end
end

if rule.minLevel > 1 then
local ok = (ctx.level or 1) >= rule.minLevel

if info or (not ok and not state) then
local label = "Niveau " .. rule.minLevel
check(ok, "level_locked", label .. " requis", label)
end
end

if rule.requiredTraining ~= "" then
local ok = ctx.earned and ctx.earned[rule.requiredTraining]

if info or (not ok and not state) then
local name = certificate and certificate.name or rule.requiredTraining
check(ok, "training_locked", "Brevet requis · " .. name, "Brevet · " .. name)
end

if info then info.certificate, info.certificateLine = rule.requiredTraining, #info.lines end
end

if rule.requiredJob ~= "" then
local ok = ctx.job == rule.requiredJob

if info or (not ok and not state) then
local name = job and job.name or rule.requiredJob
check(ok, "job_locked", "Spécialité requise · " .. name, "Spécialité · " .. name)
end
end

return state, reason
end

local function isCompatible(ctx, id)
local class = ctx.weaponClass
if ctx.checkedClass ~= class then
local definition = mounted(class)
ctx.checkedClass, ctx.definition = class, definition
end
if not mountedOptions(class)[id] or not ctx.definition then return false end
for index, group in pairs(ctx.definition.Attachments or {}) do
if isnumber(index) and hasOption(group, id) then return true end
end
return false
end



local baseKits = {}

local function baseKit(classes, commands)
for _, command in ipairs(commands) do
local kit = baseKits[command] or {}
for _, class in ipairs(classes) do kit[class] = true end
baseKits[command] = kit
end
end


baseKit({"tfa_ins2_pm"}, {"fantassin348rfm", "infanterie348rfm", "mitrailleur348rfm", "tireurprecision348rfm",
"artilleur348rfm", "medecin348rfm", "logisticien348rfm", "etatmajorru", "tankiste12rch", "parachutiste137aero",
"tireurprecision137aero", "mitrailleur137aero", "specialiste137aero", "chasseur34montagne",
"tireurprecision34montagne", "mitrailleur34montagne", "specialiste34montagne", "pilote55rhel",
"operateurspetnaz", "policierpmru"})
baseKit({"tfa_akm_advnd"}, {"fantassin348rfm", "infanterie348rfm", "artilleur348rfm", "medecin348rfm",
"logisticien348rfm", "etatmajorru", "tankiste12rch", "parachutiste137aero", "specialiste137aero",
"chasseur34montagne", "specialiste34montagne", "pilote55rhel", "operateurspetnaz", "policierpmru"})
baseKit({"tfa_mw_pkm"}, {"mitrailleur348rfm", "mitrailleur137aero", "mitrailleur34montagne"})
baseKit({"tfa_eft_svd"}, {"tireurprecision348rfm", "tireurprecision137aero", "tireurprecision34montagne"})

baseKit({"tfa_tom_glock17_gen5"}, {"fantassin24ri", "infanterie24ri", "mitrailleur24ri", "tireurprecision24ri",
"artilleur24ri", "logisticien24ri", "etatmajorfr", "tankiste501rcc", "pilote4rhfs", "equipier4rhfs",
"parachutiste2rep", "tireurprecision2rep", "mitrailleur2rep", "specialiste2rep", "chasseur7bca",
"tireurprecision7bca", "mitrailleur7bca", "specialiste7bca", "operateurgcm", "operateur1rpima", "medecinrcm",
"marnaletatmajorgd", "marnalgign", "gendarmeprevotal"})
baseKit({"tfa_tom_giat_famas_f1"}, {"gendarmeprevotal"})
baseKit({"tfa_tom_fn_minimi_mk3"}, {"mitrailleur24ri", "mitrailleur2rep", "mitrailleur7bca"})
baseKit({"tfa_tom_fn_scarh_pr"}, {"tireurprecision24ri", "tireurprecision2rep", "tireurprecision7bca"})
baseKit({"tfa_tom_hk416_fs"}, {"fantassin24ri", "infanterie24ri", "artilleur24ri", "logisticien24ri", "etatmajorfr",
"tankiste501rcc", "pilote4rhfs", "equipier4rhfs", "parachutiste2rep", "specialiste2rep", "chasseur7bca",
"specialiste7bca", "operateurgcm", "operateur1rpima", "medecinrcm", "marnaletatmajorgd", "marnalgign"})
Armory.BaseKits = baseKits



local playtestKits = {}

local function addPlaytestClasses(commands, classes)
for _, command in ipairs(commands) do
local kit = playtestKits[command] or {}

for _, class in ipairs(classes) do kit[class] = true end

playtestKits[command] = kit
end
end

local ruStandardJobs = {
"fantassin348rfm", "infanterie348rfm", "artilleur348rfm", "medecin348rfm",
"logisticien348rfm", "etatmajorru", "tankiste12rch", "parachutiste137aero",
"specialiste137aero", "chasseur34montagne", "specialiste34montagne", "pilote55rhel",
"policierpmru", "interventionpmru",
}
local ruSniperJobs = {"tireurprecision348rfm", "tireurprecision137aero", "tireurprecision34montagne"}
local ruLmgJobs = {"mitrailleur348rfm", "mitrailleur137aero", "mitrailleur34montagne"}
local ruSpecialJobs = {"operateurspetnaz"}
local ruPistol = {"tfa_ins2_pm"}
local ruStandardWeapons = {
"tfa_ins2_ak103", "tfa_ins2_ak12", "tfa_ins2_akalfa", "tfa_ins2_wpn_akms",
"tfa_akm_advnd", "tfa_ins2_akz", "tfa_inss_asval", "tfa_ins2_moe_akm",
"tfa_ins2_norinco_qbz97",
}
local ruSniperWeapons = {
"tfa_ins2_sks", "tfa_eft_svd", "tfa_ins2_mosin_nagant", "tfa_ins2_warface_orsis_t5000",
"tfa_ins2_sv98",
}
local ruLmgWeapons = {"tfa_mw_pkm", "tfa_ins2_rpk_74m"}
local ruSpecialExtras = {"tfa_ins2_volk", "tfa_ins2_ots_33_pernach"}

addPlaytestClasses(ruStandardJobs, ruPistol)
addPlaytestClasses(ruStandardJobs, ruStandardWeapons)
addPlaytestClasses(ruSniperJobs, ruPistol)
addPlaytestClasses(ruSniperJobs, ruSniperWeapons)
addPlaytestClasses(ruLmgJobs, ruPistol)
addPlaytestClasses(ruLmgJobs, ruLmgWeapons)
addPlaytestClasses(ruSpecialJobs, ruPistol)
addPlaytestClasses(ruSpecialJobs, ruStandardWeapons)
addPlaytestClasses(ruSpecialJobs, ruSniperWeapons)
addPlaytestClasses(ruSpecialJobs, ruLmgWeapons)
addPlaytestClasses(ruSpecialJobs, ruSpecialExtras)

local frStandardJobs = {
"fantassin24ri", "infanterie24ri", "artilleur24ri", "logisticien24ri",
"etatmajorfr", "tankiste501rcc", "pilote4rhfs", "equipier4rhfs",
"parachutiste2rep", "specialiste2rep", "chasseur7bca", "specialiste7bca",
"operateurgcm", "medecinrcm", "marnaletatmajorgd", "gendarmeprevotal",
}
local frSniperJobs = {"tireurprecision24ri", "tireurprecision2rep", "tireurprecision7bca"}
local frLmgJobs = {"mitrailleur24ri", "mitrailleur2rep", "mitrailleur7bca"}
local frSpecialJobs = {"marnalgign", "operateur1rpima"}
local frPistol = {"tfa_tom_glock17_gen5"}
local frStandardWeapons = {
"tfa_tom_hk416_fs", "tfa_ins2_g36a1", "tfa_inss_g36k", "tfa_tom_giat_famas_f1",
"tfa_tom_giat_famas_felin", "tfa_tom_giat_famas_inf", "tfa_tom_giat_famas_valorise",
"tfa_tom_hk416_fc", "tfa_ins2_hk416d", "tfa_ins2_scarl",
}
local frSniperWeapons = {
"tfa_tom_fn_scarh_pr", "tfa_ins2_g28", "tfa_tom_hk417_dmr", "tfa_inss_wpn_m110sass",
"tfa_ins2_sr25_eft", "tfa_ins2_barrett_m98_bravo", "tfa_tom_giat_frf2",
"tfa_tom_pgm_hecate_2",
}
local frLmgWeapons = {
"tfa_tom_fn_maximi_mk1", "tfa_tom_fn_minimi_mk1", "tfa_tom_fn_minimi_mk3",
"tfa_ins2_hk_mg36", "tfa_ins2_ultimax100",
}
local frSpecialExtras = {
"tfa_ins2_m9", "tfa_ins2_mr96", "tfa_inss2_hk_mp5a5", "tfa_ins2_ump45",
"tfa_ins2_remington_m870",
}

addPlaytestClasses(frStandardJobs, frPistol)
addPlaytestClasses(frStandardJobs, frStandardWeapons)
addPlaytestClasses(frSniperJobs, frPistol)
addPlaytestClasses(frSniperJobs, frSniperWeapons)
addPlaytestClasses(frLmgJobs, frPistol)
addPlaytestClasses(frLmgJobs, frLmgWeapons)
addPlaytestClasses(frSpecialJobs, frPistol)
addPlaytestClasses(frSpecialJobs, frStandardWeapons)
addPlaytestClasses(frSpecialJobs, frSniperWeapons)
addPlaytestClasses(frSpecialJobs, frLmgWeapons)
addPlaytestClasses(frSpecialJobs, frSpecialExtras)

Armory.PlaytestKits = playtestKits



Armory.RegisterWeapon("weapon_marnal_laser", {
name = "Désignateur laser", slot = "utility", category = "gadget",
model = "models/himars/binocular.mdl", image = "",
description = "Marque un point sur le F4, le PDA et le CAESAR. Maintenir le clic gauche pour suivre un véhicule adverse.",
})
for _, kits in ipairs({baseKits, playtestKits}) do
for _, kit in pairs(kits) do
kit.weapon_marnal_laser = true
end
end
Armory.RegisterWeapon(Armory.Igla, {
name = "Igla antiaérien ×2", slot = "utility", category = "gadget", image = "",
description = "Lance-missiles portable contre les hélicoptères et les avions. Un missile chargé, un en réserve.",
})
Armory.RegisterWeapon(Armory.FieldKit, {
name = "Kit médical", slot = "utility", category = "gadget",
model = "models/marnal/equipements/weapons/dd97b0c2/w_medpack.mdl", image = "",
description = "Trousse de secours et défibrillateur. Un seul par unité : son porteur soigne comme un médecin.",
})



Armory.RegisterWeapon(MRP.Parachute.Class, {
name = "Parachute", slot = "utility", category = "gadget",
model = MRP.Parachute.Visuals[MRP.Parachute.Config.visual].canopy, image = "",
description = "Un seul saut. Se recharge à une caisse de munitions ou en le rééquipant à l'armurerie.",
})
for _, skin in ipairs(MRP.Parachute.Skins) do
Armory.RegisterAttachment(skin.id, {
name = skin.name, slot = "other", price = skin.price,
faction = not MRP.Parachute.Config.testMode and skin.faction or nil,
})
end



local playtestAttachments = {

tfa_tom_fn_scarh_pr = {tfa_tom_cw_sb_scope = true, ins2_si_mx4 = true},
tfa_ins2_g28 = {pmii_scope_g28 = true},
tfa_tom_hk417_dmr = {tfa_tom_cw_sb_scope = true, ins2_si_mx4 = true},
tfa_inss_wpn_m110sass = {tfa_inss_scope_m110 = true},
tfa_ins2_sr25_eft = {ins2_si_mx4 = true},
tfa_ins2_barrett_m98_bravo = {ins2_si_mx4 = true},
tfa_tom_giat_frf2 = {tfa_tom_cw_scrome_j8 = true, ins2_si_mx4 = true},
tfa_tom_pgm_hecate_2 = {tfa_tom_cw_scrome_j10 = true, ins2_si_mx4 = true},

tfa_ins2_sks = {ins2_si_mosin = true},
tfa_ins2_sv98 = {ins2_si_mosin = true, ins2_si_mx4 = true},
tfa_ins2_warface_orsis_t5000 = {ins2_si_mosin = true, ins2_si_mx4 = true},
tfa_ins2_mosin_nagant = {ins2_si_mosin = true, ins2_si_mx4 = true},
tfa_eft_svd = {eft_si_pso = true},
}

Armory.PlaytestAttachments = playtestAttachments

function Armory.IsBaseKitAttachment(class, id)
if not Armory.Config.playtestKits or not isstring(class) or not isstring(id) then
return false
end

local atts = playtestAttachments[class]

return atts and atts[id] == true or false
end

function Armory.IsBaseKit(command, class)
if not isstring(command) then return false end

local source = Armory.Config.playtestKits and playtestKits or baseKits
local kit = source[command]

return kit and kit[class] == true or false
end

function Armory.Evaluate(kind, id, ctx, info)
if not istable(ctx) or not ctx.characterID or ctx.characterID <= 0 then
return "unavailable", "Personnage requis."
end
local rule, owned, parentDenial
if kind == "weapon" then
rule = Armory.Weapons[id]
if Armory.BlockedLauncher(id,rule) then return "unavailable","Lanceur suspendu." end
if weapons and weapons.GetStored and not weapons.GetStored(id) then
return "unavailable", "Objet non monté sur ce serveur."
end
if id == Armory.FieldKit and rule and rule.enabled then return evaluateFieldKit(ctx) end
local denial = Armory.LauncherDenial(id, ctx.faction, ctx.job)
if denial then return "unavailable", denial end
if rule and rule.enabled and (Armory.Tubes[id] or id == laser or id == Armory.Igla) then
return "owned", "Dotation gratuite."
end
if rule and rule.enabled and id == MRP.Parachute.Class then
if MRP.Parachute.CanUse(ctx.job) then return "owned", "Dotation gratuite." end
return "unavailable", "Réservé aux unités parachutistes."
end
owned = ctx.ownedWeapons and ctx.ownedWeapons[id]
elseif kind == "attachment" then
if not Armory.AreWeaponSkinsEnabled() and Armory.IsSkinAttachment(id) then
return "unavailable", "Les camouflages d'armes sont temporairement désactivés."
end
local class = ctx.weaponClass
if not class or class == "" then return "unavailable", "Sélectionnez un objet." end
local state, reason = Armory.Evaluate("weapon", class, ctx)
if state ~= "owned" then
parentDenial = state == "buy" and "Acquérez d’abord l’objet." or reason
if not info then return "weapon_locked", parentDenial end
end
if not parentDenial and not isCompatible(ctx, id) then return "incompatible", "Accessoire incompatible." end
rule = Armory.Attachments[id]
local byWeapon = ctx.ownedAttachments and ctx.ownedAttachments[class]
owned = byWeapon and byWeapon[id]
end
if not rule or not rule.enabled then return "unconfigured", "Objet indisponible." end

if kind == "attachment" and ctx.weaponClass == MRP.Parachute.Class then
local state, reason = MRP.Parachute.EvaluateSkin(id, ctx.job, ctx.faction)
if state then
if parentDenial then return "weapon_locked", parentDenial end
return state, reason
end
end

if kind == "weapon" and Armory.IsBaseKit(ctx.job, id) then
if Armory.Config.playtestKits then
if info then info.lines[#info.lines + 1] = {"Dotation playtest du métier", true} end

return "owned", "Dotation playtest (temporaire)."
end

if info then info.lines[#info.lines + 1] = {"Paquetage de base du métier", true} end

return "owned", "Paquetage de base."
end

if kind == "attachment" and Armory.IsBaseKitAttachment(ctx.weaponClass, id) then
if info then
if parentDenial then
info.lines[#info.lines + 1] = {"Équipement de base · " .. parentDenial, false}
end

info.lines[#info.lines + 1] = {"Dotation playtest de l’arme", true}
end

if parentDenial then return "weapon_locked", parentDenial end

return "owned", "Dotation playtest (temporaire)."
end


if kind == "attachment" and Armory.Config.freeAttachments and ctx.weaponClass ~= MRP.Parachute.Class then
if info then
if parentDenial then
info.lines[#info.lines + 1] = {"Équipement de base · " .. parentDenial, false}
end

info.lines[#info.lines + 1] = {"Accessoire gratuit (test)", true}
end

if parentDenial then return "weapon_locked", parentDenial end

return "owned", "Accessoire gratuit (test)."
end



if kind == "weapon" and not owned and Armory.Config.weaponPurchaseLocked and rule.category ~= "medical" then
if info then info.lines[#info.lines + 1] = {"Achat bloqué pour l'instant", false} end

return "purchase_locked", "Bloqué"
end


local state, reason = accessDenial(rule, ctx, info)
if info then
if parentDenial then info.lines[#info.lines + 1] = {"Équipement de base · " .. parentDenial, false} end
if rule.shopOnly then info.lines[#info.lines + 1] = {"Boutique", owned == true} end
end
if parentDenial then return "weapon_locked", parentDenial end
if state then return state, reason end
if owned then return "owned", "Déjà acquis." end
if rule.shopOnly then return "shop_locked", "Disponible en boutique." end

local shared = rule.paymentSource == "regiment"
local balance = shared and (ctx.regimentMoney or 0) or (ctx.money or 0)
if balance < rule.price then
return "funds_locked", shared and "Trésorerie régimentaire insuffisante." or "Solde insuffisant."
end
return "buy", "Disponible à l'achat."
end

