-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_accessories.lua
local Uniforms = ParadoxMRP.Uniforms
Uniforms.Accessories = Uniforms.Accessories or {}
local A = Uniforms.Accessories


A.Slots = {"hood", "face", "eyes", "head"}
A.Labels = {
hood = "Cagoules · cou intégral", face = "Protections du visage", eyes = "Lunettes", head = "Couvre-chefs",
}


A.Items = {
bw_open = {slot = "hood", name = "Bundeswehr · nez découvert", model = "bundeswehr_1", fits = true, camo = true},
vkbo = {slot = "hood", name = "Cagoule VKBO", model = "vkbo", skins = 1, adaptive = true, camo = true},
ua_coldgear = {slot = "hood", name = "Under Armour ColdGear", model = "ua_coldgear", skins = 16, adaptive = true, camo = true,
retired = {[1] = true, [3] = true, [4] = true, [5] = true, [12] = true, [13] = true, [14] = true, [15] = true}},
skull = {slot = "hood", name = "Cagoule Skull", model = "skull", skins = 9, adaptive = true, camo = true,
retired = {[1] = true, [4] = true}},
nomex = {slot = "hood", name = "Cagoule Nomex", model = "nomex", skins = 1, adaptive = true, camo = true},
smoke = {slot = "hood", name = "Cagoule Smoke", model = "smoke", skins = 2, adaptive = true, camo = true,
retired = {[1] = true}},
three_holes = {slot = "hood", name = "Cagoule trois trous", model = "three_holes", skins = 13, adaptive = true, camo = true,
retired = {[3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true,
[11] = true, [12] = true}},
buffalo = {
slot = "face", name = "Demi-masque Buffalo", model = "buffalo", skins = 1, adaptive = true, layered = true,
},
skull_half = {
slot = "face", name = "Demi-masque Skull", model = "skull_half", skins = 10, adaptive = true, layered = true,
retired = {[4] = true, [5] = true, [6] = true, [8] = true, [9] = true},
},


avon_m53a1 = {
slot = "face", name = "Masque à gaz Avon M53A1", model = "avon_m53a1", skins = 2, coversEyes = true, layered = true,
harness = true,
},


goggles_6b34 = {
slot = "eyes", name = "Lunettes 6B34", model = "6b34", skins = 2, layered = true, wideStrap = true,
factions = {france = true, russie = true},
},
ushanka = {slot = "head", name = "Ouchanka", model = "ushanka", factions = {russie = true}},

panama = {
slot = "head", name = "Bob Jack Pyke · 1er RPIMa", model = "panama", factions = {france = true}, unit = "1rpima",
soft = true,
},
}
A.Order = {
"bw_open", "vkbo", "ua_coldgear", "skull", "nomex", "smoke", "three_holes",
"buffalo", "skull_half", "avon_m53a1", "goggles_6b34", "ushanka", "panama",
}
for id, item in pairs(A.Items) do item.id = id end
A.FitIndex = {
bare = 0, helmet = 1, closed = 2, kepi = 3, beret = 4,
pilot = 5, tank = 6, ushanka = 7, panama = 8, headset = 9,


cap = 10, scarf = 11, scarf_helmet = 12, scarf_cap = 13,
}



local oldPack = {goggles_6b34 = true, ushanka = true, panama = true}




A.Camos = {
{name = "Camouflage BME", faction = "france"},
{name = "Camouflage Centre-Europe", faction = "france"},
{name = "Camouflage Daguet", faction = "france"},
{name = "Camouflage neige", faction = "france"},
{name = "Camouflage EMR", faction = "russie"},
{name = "Camouflage désert", faction = "russie"},
{name = "Camouflage neige", faction = "russie"},
}
for _, item in pairs(A.Items) do
if item.camo then
item.camoFirst = item.skins or 1
item.skins = item.camoFirst + #A.Camos
end
end

function A.SkinCamo(item, skin)
return item and item.camoFirst and A.Camos[skin - item.camoFirst + 1] or nil
end

local function skinAllowed(item, skin, faction)
if item and item.retired and item.retired[skin] then return false end
local camo = A.SkinCamo(item, skin)
return not camo or camo.faction == faction
end


function A.SkinChoices(id, faction)
local item, list = A.Items[id], {}
for skin = 0, (item and item.skins or 1) - 1 do
if skinAllowed(item, skin, faction) then list[#list + 1] = skin end
end
return list
end

function A.Path(id)
local item = A.Items[id]
if item then return "models/marnal/accessoires/" .. (oldPack[id] and "accessoires/" or "bpm_visages/") .. item.model .. ".mdl" end
end

function A.Empty()
return {hood = "", face = "", eyes = "", head = "", hoodSkin = 0, faceSkin = 0, eyesSkin = 0}
end

function A.IsNativeHatGroup(name)
if not isstring(name) then return false end
name = string.Trim(string.lower(name))
return name == "hat" or name == "hats" or name == "helmet" or name == "headwear"
or name:find("casque", 1, true) ~= nil or name:find("kepi", 1, true) ~= nil or name:find("képi", 1, true) ~= nil
end

function A.IsNativeEyeGroup(name)
if not isstring(name) then return false end
name = string.Trim(string.lower(name))
return name == "glasses" or name == "goggles" or name:find("lunette", 1, true) ~= nil
or name:find("visor", 1, true) ~= nil or name:find("visiere", 1, true) ~= nil or name:find("visière", 1, true) ~= nil
end




A.Enabled = true





A.Disabled = {ushanka = true, panama = true}

function A.IsDisabled(id)
return A.Disabled[id] == true
end





local softHatWords = {"beret", "béret", "kepi", "képi", "calot", "cap", "casquette", "fleece", "bob_"}
local harnessHelmets = {altyn_up = true, kiver_up = true}

function A.IsSoftHat(label)
if not isstring(label) or label == "" then return false end
label = string.lower(label)
if harnessHelmets[label] or label:find("hat_0[1235]") then return true end
for _, word in ipairs(softHatWords) do
if label:find(word, 1, true) then return true end
end
return false
end



function A.HarnessClash(face, head, label)
local mask = A.Items[face]
if not mask or not mask.harness then return false end
local hat = A.Items[head]
if hat then return hat.soft == true end
return A.IsSoftHat(label)
end

function A.Profile(model)
if isstring(model) then return A.Profiles[string.lower(model)] end
end




local function allowed(profile, faction, item, regiment)
if not A.Enabled then return false end
if item and A.Disabled[item.id] then return false end
if not item or not profile or profile.faction ~= faction then return false end
if profile.slots and not profile.slots[item.slot] then return false end
if item.factions and not item.factions[faction] then return false end
if item.slot == "head" and profile.hatReplaceable == false then return false end
if item.unit then return profile.unit == item.unit and (regiment == true or regiment == "fr_1rpima") end
return true
end

function A.CanUse(model, faction, id, regiment)
return allowed(A.Profile(model), faction, A.Items[id], regiment)
end

function A.Options(model, faction, slot, regiment)
local profile = A.Profile(model)
local list = {{id = "", name = "Sans"}}
for _, id in ipairs(A.Order) do
local item = A.Items[id]
if item.slot == slot and allowed(profile, faction, item, regiment) then
list[#list + 1] = {id = id, name = item.name}
end
end
return list
end

local closedVisor = {altyn_down = true, kiver_down = true, maska_down = true, titan_down = true}




A.Exclusive = {hood = "face", face = "hood"}

function A.NativeHoodWorn(profile, groups)
local id = profile and profile.balaclavaGroup
return id ~= nil and istable(groups) and (tonumber(groups[id]) or 0) > 0
end

local function hoodEquipment(equipment)
return istable(equipment) and isstring(equipment.hood) and equipment.hood ~= ""
end



function A.ApplyExclusive(data, chosen)
local other = A.Exclusive[chosen]
if not other or not istable(data) or (data[chosen] or "") == "" or (data[other] or "") == "" then return end
data[other], data[other .. "Skin"] = "", 0
return other
end







function A.FitCombined(c, values)
local hat, scarf, gas = values[c.hat] or 0, values[c.scarf] or 0, values[c.gas] or 0
if gas > 0 then

scarf = 0
gas = hat == 0 and 2 or 1
end
local head = scarf > 0 and 2 or 0
local changed = values[c.head] ~= head or values[c.scarf] ~= scarf or values[c.gas] ~= gas
values[c.head], values[c.scarf], values[c.gas] = head, scarf, gas
return changed
end


function A.CombinedHood(c, values)
local hat, scarf = values[c.hat] or 0, (values[c.scarf] or 0) > 0
if scarf then
return hat > 0 and A.FitIndex.scarf_helmet or A.FitIndex.scarf, 18, 5
end
return hat > 0 and A.FitIndex.helmet or A.FitIndex.bare, 16, 1
end

local combinedNames = {["male_02"] = "head", ["tete"] = "hat", ["tour de cou"] = "scarf", ["masque a gas"] = "gas"}

local function combinedGroups(groups)
local found, count = {}, 0
for _, group in ipairs(groups or {}) do
local key = combinedNames[string.lower(string.Trim(group.name or ""))]
if key then found[key], count = group.id, count + 1 end
end
return count == 4 and found or nil
end




function A.FitNativeHead(groups, values)
local combined = combinedGroups(groups)
if combined then return A.FitCombined(combined, values) end
local head, hood
for _, group in ipairs(groups or {}) do
local name = string.lower(group.name or "")
if name == "head balaclava" then
hood = group.id
elseif name:find("french_army_head", 1, true) == 1 and group.num > 1 then
head = group.id
end
end
if not head or not hood or values[hood] == nil then return false end
local wanted = values[hood] > 0 and 1 or 0
if values[head] == wanted then return false end
values[head] = wanted
return true
end

local function normalize(model, faction, data, groups, regiment, strict, equipment)
local clean = A.Empty()

if not A.Enabled then return clean end
if not istable(data) then
if strict then return nil, "Sélection d’accessoires invalide." end
return clean
end
if strict then
for key in pairs(data) do
if clean[key] == nil then return nil, "Champ d’accessoire inconnu." end
end
end

local profile = A.Profile(model)
local dropped = {}
for _, slot in ipairs(A.Slots) do
local id = data[slot]
if id ~= nil and id ~= "" then
local item = isstring(id) and #id <= 32 and A.Items[id]
if item and item.slot == slot and allowed(profile, faction, item, regiment) then
clean[slot] = id
elseif item and item.slot == slot and A.Disabled[id] then

dropped[slot] = true
elseif strict then
return nil, "Accessoire invalide ou réservé à une autre tenue ou unité."
end
end
if slot ~= "head" then
local key = slot .. "Skin"
local skin = data[key]
if skin == nil or dropped[slot] then skin = 0 end
local item = A.Items[clean[slot]]
local count = item and item.skins or 1
if strict then
if not isnumber(skin) or skin % 1 ~= 0 or skin < 0 or skin >= count then
return nil, "Variante d’accessoire invalide."
end
else
skin = tonumber(skin) or 0
if skin ~= skin then skin = 0 end
skin = math.Clamp(math.floor(skin), 0, count - 1)
end

if item and not skinAllowed(item, skin, faction) then skin = A.SkinChoices(item.id, faction)[1] or 0 end
clean[key] = skin
end
end



if clean.face ~= "" and (clean.hood ~= "" or A.NativeHoodWorn(profile, groups) or hoodEquipment(equipment)) then
clean.face, clean.faceSkin = "", 0
end


local combined = profile and profile.combined
if combined and istable(groups) and (tonumber(groups[combined.gas]) or 0) > 0 then
clean.hood, clean.hoodSkin = "", 0
end

local mask = A.Items[clean.face]
if mask and mask.coversEyes and clean.eyes ~= "" then
if strict then return nil, "Le masque à gaz occupe déjà la place des lunettes." end
clean.eyes, clean.eyesSkin = "", 0
end




if clean.head ~= "" and A.HarnessClash(clean.face, clean.head) then
clean.face, clean.faceSkin = "", 0
end
if clean.face ~= "avon_m53a1" and clean.eyes == "" then return clean end


if groups == nil then return clean end
local state = istable(groups) and groups[profile.hatGroup]
if state == nil then return clean end
if not isnumber(state) or state < 0 or state % 1 ~= 0 then
if strict then return nil, "État de couvre-chef invalide." end
return clean
end
if clean.head == "" and A.HarnessClash(clean.face, "", profile.hatLabels[state + 1]) then
clean.face, clean.faceSkin = "", 0
if clean.eyes == "" then return clean end
end
local pilotMask = profile.pilot and state < 3
if pilotMask and clean.face == "avon_m53a1" then
if strict then return nil, "Retire le casque de vol avec son masque intégré pour porter l’Avon M53A1." end
clean.face, clean.faceSkin = "", 0
end
if clean.head == "" and (pilotMask or closedVisor[profile.hatLabels[state + 1]]) then
if strict then return nil, "Relève la visière ou change de casque pour porter ce masque ou ces lunettes." end
if clean.face == "avon_m53a1" then clean.face, clean.faceSkin = "", 0 end
clean.eyes, clean.eyesSkin = "", 0
end
return clean
end

function A.Clean(model, faction, data, groups, regiment, equipment)
return normalize(model, faction, data, groups, regiment, true, equipment)
end


function A.Effective(model, faction, data, groups, regiment, equipment)
return normalize(model, faction, data, groups, regiment, false, equipment)
end

