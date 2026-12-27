-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_uniforms.lua
ParadoxMRP.Uniforms = ParadoxMRP.Uniforms or {}
local Uniforms = ParadoxMRP.Uniforms


Paradox.RegisterCharacterVar("uniformPresets", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = false,
sendPermanently = false,
saveSQL = { date = "20261215" },
})

Paradox.RegisterCharacterVar("hideInsignia", Paradox.Types.BOOL, {
nullable = false,
defaultValue = false,
globalShareOnSelect = true,
sendPermanently = false,
saveSQL = { date = "20261215" },
})

Uniforms.Class = "ldt_closetter_closet"
Uniforms.MaxPresets = 8

Uniforms.FrenchGrades = {
SDT = 0, ["1CL"] = 1, CPL = 2, CCH = 3, CC1 = 4, SGT = 5, SCH = 6, ["SCH BM2"] = 17,
ADJ = 7, ADC = 8, MAJ = 9, ASP = 10, SLT = 11, LTN = 12, CNE = 13, CDT = 14, LCL = 15,
COL = 16, GBR = 18, GDI = 19, GCA = 20, GAR = 21,
}
Uniforms.SessionSeconds = 600
Uniforms.UseDistance = 140
Uniforms.MaxBytes = 16384
Uniforms.PresetAction = {DELETE = 1, SAVE = 2}
Uniforms.PresetActionBits = 2
Uniforms.LockedBodygroupNames = {grades = true, grade = true, rank = true, ranks = true, pogon = true}

function Uniforms.IsLockedBodygroup(name)
return isstring(name) and Uniforms.LockedBodygroupNames[string.lower(string.Trim(name))] == true
end

function Uniforms.Allowed(choices, value)
if not istable(choices) then return true end
for _, allowed in ipairs(choices) do
if allowed == value then return true end
end
return false
end


local function validAccessories(data)
if data == nil then return true end
local a = Uniforms.Accessories
if not istable(data) or not a.Encode(data) then return false end
local fields = a.Empty()
for key in pairs(data) do if fields[key] == nil then return false end end
return true
end

local keys = {}
for _, regiment in pairs(ParadoxMRP.JobRegiments) do
if regiment.uniform then keys[regiment.uniform] = true end
end


for id, reg in pairs(ParadoxMRP.JobRegiments) do
if ParadoxMRP.InfantryOption({regiment = id}) then keys[reg.uniform .. "_other"] = true end
end

function Uniforms.SpareOutfit(book, job, model)
local list = book.uniforms or {}
for _, key in ipairs({job.marnalUniform, job.marnalUniform .. "_other"}) do
if list[key] and list[key].model == model then return list[key] end
end
end

local berets = {
tank = {group = 7, bare = 1, index = 3, label = "Béret 501e RCC"},
pilot = {group = 5, bare = 3, index = 11, label = "Béret ALAT"},
}
function Uniforms.CrewBeret(model)
return berets[(model or ""):match("^models/marnal/tenue_trfr/fr_(%a+)_")]
end



function Uniforms.ModelFace(model, skin)
local profile = Uniforms.Accessories.Profile(model)
if not profile then return end
if not profile.skinFaces then return profile.face, skin end

for _, range in ipairs(profile.skinFaces) do
if skin >= range.first and skin < range.first + range.count then return range.face, skin - range.first end
end
end


function Uniforms.FaceRange(job, model, saved)
local profile = Uniforms.Accessories.Profile(model)
if not profile or not profile.skinFaces then return end
local face = ParadoxMRP.FaceForJob(job, saved)

for _, range in ipairs(profile.skinFaces) do
if range.face == face then return range.first, range.count end
end
end


function Uniforms.FitFaceSkin(job, model, saved, skin)
local first, count = Uniforms.FaceRange(job, model, saved)
if not first or (skin >= first and skin < first + count) then return skin end

return first
end

function Uniforms.DefaultGroup(job, model, group)
if group.id == 14 and job.regiment == "fr_1rpima" and model:find("/forces_speciales_fr/", 1, true) then return 1 end
if group.id == 3 and string.lower(group.name):find("casques", 1, true) then return job.marnalHat end
if group.id == 12 and group.name == "Camouflage" and ParadoxMRP.InfantryOption(job) then return 3 end
end

local function validOutfit(item)
if istable(item) and item.beret ~= nil and not isbool(item.beret) then return false end
if not istable(item) or not isstring(item.model) or item.model == "" or #item.model > 260
or not isnumber(item.skin) or item.skin < 0 or item.skin % 1 ~= 0 or item.skin > 65535
or not istable(item.groups) then return false end
if item.camouflage ~= nil and not Uniforms.ValidCamo(item.camouflage) then return false end
for key, value in pairs(item.groups) do
local id = tonumber(key)
if not id or id < 0 or id > 255 or id % 1 ~= 0
or not isnumber(value) or value < 0 or value > 65535 or value % 1 ~= 0 then return false end
end
return true
end

function Uniforms.ReadLibrary(raw)
if raw == "" then return {revision = 0, items = {}} end
if not isstring(raw) or #raw > Uniforms.MaxBytes then return end
local book = util.JSONToTable(raw)
if not istable(book) or not istable(book.items) or not isnumber(book.revision)
or book.revision < 0 or book.revision % 1 ~= 0 or #book.items > Uniforms.MaxPresets then return end
if book.camouflage ~= nil and not Uniforms.ValidCamo(book.camouflage) then return end
if not validAccessories(book.accessories) or not Uniforms.Gear.Valid(book.equipment) then return end
if book.uniforms ~= nil then
if not istable(book.uniforms) then return end
for key, item in pairs(book.uniforms) do
if not keys[key] or not validOutfit(item) then return end
end
end
local seen = {}
for i, item in pairs(book.items) do
if not isnumber(i) or i < 1 or i > #book.items or i % 1 ~= 0 or not validOutfit(item)
or not isstring(item.name) or seen[item.name] or not isbool(item.hidden) then return end
if not validAccessories(item.accessories) or not Uniforms.Gear.Valid(item.equipment, item.model) then return end
if item.name == "" or #item.name > 128 or item.name:find("%c") or (utf8.len(item.name) or 33) > 32 then return end
seen[item.name] = true
end
return book
end

local helmet = {casque = true, helmet = true}
local hat = {casquette = true, beret = true, kepie = true, boonie = true}

local FS_MODEL_PREFIX = "models/marnal/forces_speciales_fr/"
local FS_HELMET_GROUP = 14
local FS_HELMET_PARTS = {[8] = 2, [9] = 1, [10] = 1, [11] = 2, [12] = 2, [13] = 1}
local FS_HELMET_PART_BY_NAME = {
["helmet - patch"] = 8,
["helmet - battery"] = 9,
["helmet - light"] = 10,
["helmet - cover/tape"] = 11,
["helmet - pvs31"] = 12,
["helmet - headset"] = 13,
}



local gromskoParts = {




["/gromsko/ru_strzyga_"] = {fixed = {[9] = 0, [22] = 0}, bare = {[21] = 0, [22] = 0, [23] = 0}, exact = {[4] = 0}, needs = {
[5] = {4}, [6] = {4}, [7] = {4}, [8] = {4}, [19] = {4}, [17] = {4, 7, 16}, [13] = {11}, [14] = {11},
}, clash = {[6] = 21}, sizes = {
[21] = {need = 4, 1, 2}, [23] = {need = 11, 1, 2}, [13] = {need = 11, 2, 3},
}},
}

local function gromskoRules(model)
for stem, rules in pairs(gromskoParts) do
if string.find(string.lower(model or ""), stem, 1, true) then return rules end
end
end

local vestRule

function Uniforms.FixedGroup(model, id)
local vest = vestRule(model)

if vest and (id == 1 and not vest.empty or vest.off and table.HasValue(vest.off, id)) then return true end
local rules = gromskoRules(model)
return rules ~= nil and rules.fixed[id] ~= nil
end


function Uniforms.SizeValue(model, id, value)
local rules = gromskoRules(model)
local size = rules and rules.sizes[id]
return size and value == size[2] and size[1] or value
end

local function holds(rules, id, value)
value = value or 0
if rules.exact[id] then return value == rules.exact[id] end
return value ~= (rules.bare[id] or 1)
end


local function sized(rules, id, value)
local size = rules.sizes[id]
return size ~= nil and (value == size[1] or value == size[2])
end

local function fitGromsko(rules, values, editable)
local changed = false
local function set(id, value)
if (values[id] or 0) == value then return end
values[id], changed = value, true
if editable and editable[id] ~= nil then editable[id] = value end
end

for id, value in pairs(rules.fixed) do set(id, value) end

for id, other in pairs(rules.clash) do
if holds(rules, other, values[other]) then set(id, 1) end
end


for _ = 1, 2 do
for id, needs in pairs(rules.needs) do
for _, need in ipairs(needs) do
if not holds(rules, need, values[need]) and not sized(rules, id, values[id] or 0) then set(id, 1) end
end
end
end

for id, size in pairs(rules.sizes) do
if sized(rules, id, values[id] or 0) then
set(id, holds(rules, size.need, values[size.need]) and size[2] or size[1])
end
end

return changed
end






local vestRules = {
{"/gendarmerie/gp/gp_", 14, {8, 9, 10}, 12},
{"/infanterie/fr_ce_", 13, {7, 8, 9}, 11, off = {14, 15}},
{"/infanterie/fr_da_", 13, {7, 8, 9}, 11, off = {14, 15}},
{"/tenue_trfr/fr_alpin_", 13, {7, 8, 9}, 11, off = {14, 15}},
{"/infanterie/female_ce_3", 13, {7, 8, 9}, 11, off = {14, 15}},
{"/infanterie/female_da_3", 13, {7, 8, 9}, 11, off = {14, 15}},
{"/fr_alpin/female_3", 13, {7, 8, 9}, 11, off = {14, 15}},
{"/infanterie/female_ce_", 12, {7, 8, 9}, 11, off = {13, 14}},
{"/infanterie/female_da_", 12, {7, 8, 9}, 11, off = {13, 14}},
{"/fr_alpin/female_", 12, {7, 8, 9}, 11, off = {13, 14}},

{"/forces_speciales_fr/", 25, {15, 16, 17, 18, 19}, empty = {[15] = 2, [16] = 3, [17] = 2, [18] = 2, [19] = 1}},
}

local function vestEmpty(rule, id)
return rule.empty and rule.empty[id] or 0
end

function vestRule(model)
model = string.lower(model or "")
for _, rule in ipairs(vestRules) do
if string.find(model, rule[1], 1, true) then return rule end
end
end

local function fitVest(rule, values, editable)
local changed = not rule.empty and (values[1] or 0) > 0
if changed then
values[1] = 0
if editable and editable[1] ~= nil then editable[1] = 0 end
end
for _, id in ipairs(rule.off or {}) do
if (values[id] or 0) > 0 then
values[id], changed = 0, true
if editable and editable[id] ~= nil then editable[id] = 0 end
end
end
if (values[rule[2]] or 0) <= 0 then return changed end
for _, id in ipairs(rule[3]) do
local none = vestEmpty(rule, id)
if (values[id] or 0) ~= none then
values[id], changed = none, true
if editable and editable[id] ~= nil then editable[id] = none end
end
end
return changed
end



local ruBelt = {pistol = 13, set = 3, body = 6, without = {[3] = 2, [4] = 2, [6] = 5, [7] = 5}}

local function hasBeltRule(model)
model = string.lower(model or "")
for _, camo in ipairs({"body", "neige", "sable"}) do
if string.StartWith(model, "models/marnal/tenue_ru/ru_" .. camo .. "_") then return true end
end
return string.StartWith(model, "models/marnal/tenue_ru/ru/") and model:find("_female_", 1, true) ~= nil
end

local function beltClash(pistol, body)
return pistol == ruBelt.set and ruBelt.without[body] ~= nil
end


function Uniforms.RefuseVestRadio(ent, id, value)
local vest = vestRule(ent:GetModel())
if vest and id == vest[4] and value > 0 and ent:GetBodygroup(vest[2]) > 0 then
return "Ce gilet a déjà sa radio."
end
end


function Uniforms.SealParts(ent)
local vest = vestRule(ent:GetModel())
if vest and not vest.empty and ent:GetBodygroup(1) > 0 then ent:SetBodygroup(1, 0) end
for _, id in ipairs(vest and vest.off or {}) do
if ent:GetBodygroup(id) > 0 then ent:SetBodygroup(id, 0) end
end
if vest and ent:GetBodygroup(vest[2]) > 0 then
for _, id in ipairs(vest[3]) do
local none = vestEmpty(vest, id)
if ent:GetBodygroup(id) ~= none then ent:SetBodygroup(id, none) end
end
if vest[4] and ent:GetBodygroup(vest[4]) > 0 then ent:SetBodygroup(vest[4], 0) end
end
if hasBeltRule(ent:GetModel()) and beltClash(ent:GetBodygroup(ruBelt.pistol), ent:GetBodygroup(ruBelt.body)) then
ent:SetBodygroup(ruBelt.pistol, 0)
end

local rules = gromskoRules(ent:GetModel())
if not rules then return end

local values, before = {}, {}
for _, group in ipairs(ent:GetBodyGroups()) do
values[group.id] = ent:GetBodygroup(group.id)
before[group.id] = values[group.id]
end
if not fitGromsko(rules, values) then return end
for id, value in pairs(values) do
if before[id] ~= value then ent:SetBodygroup(id, value) end
end
end

function Uniforms.HasPartRules(model)
return gromskoRules(model) ~= nil
end


local function chooseGromsko(rules, ent, key, value, previous)
local values, chosen = {}, nil
for _, group in ipairs(ent:GetBodyGroups()) do
values[group.id] = ent:GetBodygroup(group.id)
if string.lower(string.Trim(group.name)) == key then chosen = group.id end
end
if not chosen then return end

if holds(rules, chosen, value) then

local function wear(id)
if rules.clash[id] then values[rules.clash[id]] = 0 end
for _, need in ipairs(rules.needs[id] or {}) do
if not holds(rules, need, values[need]) then values[need] = 0 end
wear(need)
end
end
if not sized(rules, chosen, value) then wear(chosen) end

if not holds(rules, chosen, previous) then
for id, needs in pairs(rules.needs) do
for _, need in ipairs(needs) do
if need == chosen and values[id] == 1 then values[id] = 0 end
end
end
end
end

fitGromsko(rules, values)
for id, v in pairs(values) do
if ent:GetBodygroup(id) ~= v then ent:SetBodygroup(id, v) end
end
end

function Uniforms.NormalizeFSHeadwear(model, values, editable)
local rules = gromskoRules(model)
if rules then return fitGromsko(rules, values, editable) end


if hasBeltRule(model) then
if not beltClash(values[ruBelt.pistol], values[ruBelt.body]) then return false end
values[ruBelt.pistol] = 0
if editable and editable[ruBelt.pistol] ~= nil then editable[ruBelt.pistol] = 0 end
return true
end

local vest = vestRule(model)
if vest and not vest.empty then return fitVest(vest, values, editable) end

if not string.StartWith(string.lower(model or ""), FS_MODEL_PREFIX) then return false end

local changed = vest ~= nil and fitVest(vest, values, editable)

if (values[FS_HELMET_GROUP] or 0) <= 0 then return changed end

for partID, emptyVal in pairs(FS_HELMET_PARTS) do
if values[partID] ~= emptyVal then
values[partID] = emptyVal
changed = true
end

if editable and editable[partID] ~= nil then
editable[partID] = emptyVal
end
end

return changed
end

function Uniforms.EnforceDependencies(ent, name, value, previous)
local key = string.lower(string.Trim(name or ""))
local rules = gromskoRules(ent:GetModel())
if rules then return chooseGromsko(rules, ent, key, value, previous) end

if string.StartWith(string.lower(ent:GetModel() or ""), FS_MODEL_PREFIX) then
local partID = FS_HELMET_PART_BY_NAME[key]

if key == "helmet" and value > 0 then
for id, emptyVal in pairs(FS_HELMET_PARTS) do
ent:SetBodygroup(id, emptyVal)
end
elseif partID and value ~= FS_HELMET_PARTS[partID] then
ent:SetBodygroup(FS_HELMET_GROUP, 0)
end


local vest = vestRule(ent:GetModel())
for _, group in ipairs(vest and ent:GetBodyGroups() or {}) do
if string.lower(string.Trim(group.name)) == key then
if group.id == vest[2] and value > 0 then
for _, id in ipairs(vest[3]) do ent:SetBodygroup(id, vestEmpty(vest, id)) end
elseif vest.empty[group.id] and value ~= vest.empty[group.id] then
ent:SetBodygroup(vest[2], 0)
end
end
end

return
end

if value <= 0 then return end


if hasBeltRule(ent:GetModel()) and beltClash(ent:GetBodygroup(ruBelt.pistol), ent:GetBodygroup(ruBelt.body)) then
if key == "pistol" then
ent:SetBodygroup(ruBelt.body, ruBelt.without[ent:GetBodygroup(ruBelt.body)])
elseif key == "body" then
ent:SetBodygroup(ruBelt.pistol, 0)
end
end


local vest = vestRule(ent:GetModel())
if vest then
local chosen
for _, group in ipairs(ent:GetBodyGroups()) do
if string.lower(string.Trim(group.name)) == key then chosen = group.id end
end
if chosen == vest[2] then
for _, id in ipairs(vest[3]) do ent:SetBodygroup(id, 0) end
elseif table.HasValue(vest[3], chosen) then
ent:SetBodygroup(vest[2], 0)
end
end

local excluded = helmet[key] and hat or hat[key] and helmet

if not excluded then return end

for _, group in ipairs(ent:GetBodyGroups()) do
if excluded[string.lower(group.name)] then ent:SetBodygroup(group.id, 0) end
end
end

function Uniforms.HasConflict(groups, values)
local hasHelmet, hasHat = false, false
for _, group in ipairs(groups) do
if (values[group.id] or 0) > 0 then
local name = string.lower(group.name)
hasHelmet = hasHelmet or helmet[name]
hasHat = hasHat or hat[name]
end
end
return hasHelmet and hasHat
end

local closet = {
Type = "anim",
Base = "base_gmodentity",
PrintName = "Vestiaire militaire",
Category = "Paradox MilitaryRP",
Spawnable = true,
AdminOnly = true,
}

if SERVER then
function closet:SpawnFunction(ply, tr, className)
if not tr.Hit then return end

local ent = ents.Create(className)

if not IsValid(ent) then return end

ent:SetPos(tr.HitPos + tr.HitNormal * 39)
ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
ent:Spawn()
ent:Activate()

return ent
end

function closet:Initialize()
self:SetModel("models/props_c17/lockers001a.mdl")
self:PhysicsInit(SOLID_VPHYSICS)
self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)
self:SetUseType(SIMPLE_USE)
local physics = self:GetPhysicsObject()

if IsValid(physics) then physics:EnableMotion(false) end
end

function closet:Use(ply)
if IsValid(ply) and ply:IsPlayer() then Uniforms.Open(ply, self) end
end
else
function closet:Draw()
self:DrawModel()
end
end

scripted_ents.Register(closet, Uniforms.Class)

