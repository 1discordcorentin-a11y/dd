-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_gear.lua


local U = ParadoxMRP.Uniforms
local G = {Bits = 8, Slots = {"bag", "hood", "vest"}}
U.Gear = G
G.Labels = {bag = "SAC À DOS", hood = "CAGOULE COMPLÉMENTAIRE", vest = "GILET COMPLÉMENTAIRE"}

local profiles = {}
local function register(name, faction, female, pilot)
profiles["models/marnal/" .. name .. ".mdl"] = {faction = faction, female = female, pilot = pilot}
end
for _, face in ipairs({"african", "asian", "greek", "persian", "white_01", "white_02"}) do
register("tenue_ru/ru_body_" .. face, "russie")
register("tenue_ru/ru_neige_" .. face, "russie")
register("tenue_trfr/fr_pilot_" .. face, "france", false, true)
register("tenue_trfr/fr_tank_" .. face, "france")
end
for _, hair in ipairs({"brune", "blonde", "noire"}) do
register("tenue_ru/ru/foret_female_1_" .. hair, "russie", true)
register("tenue_ru/ru/neige_female_1_" .. hair, "russie", true)
end
function G.Profile(model)
return profiles[model]
end

local ids, index = {}, {}
G.Items = {}
for _, slot in ipairs(G.Slots) do
ids[slot], index[slot] = {[0] = ""}, {[""] = 0}
end
local function add(slot, base, title, finish, label)
local id = finish and base .. "_" .. finish or base
local list = ids[slot]
list[#list + 1] = id
index[slot][id] = #list
G.Items[id] = {base = base, finish = finish, name = label and title .. " · " .. label or title}
end
for _, id in ipairs({"beta", "attaka"}) do
local title = id == "beta" and "Ana Tactical Beta" or "Attaka 2"
add("bag", id, title, nil, "Auto")
add("bag", id, title, "original", "Origine")
add("bag", id, title, "foret", "Forêt")
add("bag", id, title, "sable", "Sable")
add("bag", id, title, "neige", "Neige")
end
for _, id in ipairs({"hood_ksk", "hood_gign"}) do
local title = id == "hood_ksk" and "KSK" or "GIGN"
add("hood", id, title, "original", "Origine")
add("hood", id, title, "olive", "Olive")
add("hood", id, title, "sable", "Sable")
end
add("vest", "press_vest", "Beetle-3 · PRESS")



G.HoodEnabled = false

local function supported(profile, slot)
if slot == "hood" and not G.HoodEnabled then return false end
return profile and ((slot == "vest") == (profile.faction == "france"))
end
function G.Options(model, slot)
local options = {{id = "", name = "Sans"}}
if ids[slot] and supported(profiles[model], slot) then
for _, id in ipairs(ids[slot]) do options[#options + 1] = {id = id, name = G.Items[id].name} end
end
return options
end

function G.Effective(model, data)
local out = {bag = "", hood = "", vest = ""}
if istable(data) then
for _, slot in ipairs(G.Slots) do
if supported(profiles[model], slot) and index[slot][data[slot]] then out[slot] = data[slot] end
end
end
return out
end


function G.Encode(data)
if not istable(data) then return end
local bag, hood, vest = index.bag[data.bag], index.hood[data.hood], index.vest[data.vest]
if not bag or not hood or not vest or (vest > 0 and (bag > 0 or hood > 0)) then return end
return bag + 16 * hood + 128 * vest
end

function G.Decode(value)
if not isnumber(value) or value < 0 or value >= 256 or value % 1 ~= 0 then return end
local data = {bag = ids.bag[value % 16], hood = ids.hood[math.floor(value / 16) % 8],
vest = ids.vest[math.floor(value / 128)]}
if G.Encode(data) then return data end
end

function G.Valid(data, model)
if data == nil then return true end

if not G.HoodEnabled and istable(data) and data.hood ~= nil and data.hood ~= "" then
data = table.Copy(data)
data.hood = ""
end
local code = G.Encode(data)
if not code then return false end
for slot in pairs(data) do if not ids[slot] then return false end end
return not model or G.Encode(G.Effective(model, data)) == code
end


function G.Offset(ent)
local model = ent:GetModel()
local profile = profiles[model]
if profile and profile.female then return ent:GetSkin() end
local camo = ent.mrpCamo
return camo and camo.model == model and camo.offset or 0
end

function G.Visible(model, data, offset)
local chosen = G.Effective(model, data)
if chosen.bag == "beta" or chosen.bag == "attaka" then
chosen.bag = chosen.bag .. "_" .. U.RussianTerrain(model, offset)
end
return chosen
end

