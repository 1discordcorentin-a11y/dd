-- oink.industries
-- lua source: @militaryrp/gamemode/modules/vehicles/sh_vehicles.lua
ParadoxMRP.Vehicles = ParadoxMRP.Vehicles or {}

local Vehicles = ParadoxMRP.Vehicles

Vehicles.LicenseCategories = {
light = { id = "light", name = "Véhicules légers & liaison" },
armored = { id = "armored", name = "Blindés légers / VAB / VBL / BTR" },
heavy = { id = "heavy", name = "Chars lourds & chenillés" },
air = { id = "air", name = "Aéronefs & hélicoptères" },
artillery = { id = "artillery", name = "Artillerie (CAESAR / MLRS)" },
}



Vehicles.Catalog = Vehicles.Available and Vehicles.Catalog or {}
Vehicles.Available = Vehicles.Available or {}
Vehicles.Unavailable = Vehicles.Unavailable or {}

local function validClass(id)
return isstring(id) and #id <= 160 and id:match("^marnal_mrp_[a-z0-9_]+$") ~= nil
end

Vehicles.ValidClass = validClass

local function validText(value, limit)
return isstring(value) and #value > 0 and #value <= limit and not value:find("%c")
end

local function amount(value, minimum)
return isnumber(value) and value >= minimum and value <= 1000000000 and value % 1 == 0
end

local function resolveModel(path)
if not validText(path, 260) then return end
if MarnalPackChemins then path = MarnalPackChemins.Model(path) end
if validText(path, 260) and path:lower():match("^models/.+%.mdl$") and not path:find("..", 1, true) then
return path
end
end


function Vehicles.VehicleClass(class)
if not validClass(class) then return nil, "Classe Marnal invalide." end
local entry = scripted_ents and scripted_ents.GetStored and scripted_ents.GetStored(class)
local def = entry and entry.t
if not istable(def) or not scripted_ents.IsBasedOn or not scripted_ents.IsBasedOn(class, "lvs_base") then
return nil, "Classe LVS indisponible."
end

if def.MDL == nil and scripted_ents.Get then def = scripted_ents.Get(class) or def end
local model = resolveModel(def.MDL)

if model and model:lower() == "models/marnal/vehicules/mrp/d094797cbe8cd86930c90e74.mdl" then
return nil, "Modèle incompatible avec le client."
end
if not model or not util.IsValidModel(model) then return nil, "Modèle indisponible." end
return def, model
end

function Vehicles.DiscoverMountedLVS()
local available, unavailable = {}, {}
local entries = scripted_ents and scripted_ents.GetList and scripted_ents.GetList() or {}
for class in pairs(entries) do
if validClass(class) then
local def, model = Vehicles.VehicleClass(class)
if def then
available[class] = {
class = class,
model = model,
name = validText(def.PrintName, 160) and def.PrintName or class,
drivingLabel = validText(def.MarnalDrivingCategory, 160) and def.MarnalDrivingCategory or nil,
}
else
unavailable[class] = model
end
end
end
Vehicles.Available, Vehicles.Unavailable = available, unavailable
return available, unavailable
end


function Vehicles.QualifyRule(class, def)
if not validClass(class) or not istable(def) or def.class ~= nil and def.class ~= class then
return nil, "Classe de véhicule invalide."
end
local price = def.price
if price == nil then price = def.cost end
if not amount(price, 0) or def.cost ~= nil and def.cost ~= price then return nil, "Tarif invalide." end
if not ParadoxMRP.GetFaction(def.faction) then return nil, "Faction inconnue." end
if def.corps ~= nil then
local corps = isstring(def.corps) and ParadoxMRP.JobCorps[def.corps]
if not corps or corps.faction ~= def.faction then return nil, "Corps incompatible avec cette faction." end
end
if def.minRank ~= nil and not amount(def.minRank, 1) then return nil, "Grade invalide." end
if def.level ~= nil and not amount(def.level, 1) then return nil, "Niveau invalide." end
if def.category ~= nil and (not isstring(def.category) or not Vehicles.LicenseCategories[def.category]) then
return nil, "Catégorie de permis inconnue."
end
if def.name ~= nil and not validText(def.name, 160) then return nil, "Nom de véhicule invalide." end
local model = resolveModel(def.model)
if def.model ~= nil and not model then return nil, "Chemin de modèle invalide." end
return {
class = class, name = def.name or class, model = model, price = price, cost = price,
faction = def.faction, corps = def.corps, minRank = def.minRank or 1,
level = def.level or 1, category = def.category,
}
end

function Vehicles.Register(class, def)
local rule, reason = Vehicles.QualifyRule(class, def)
if not rule then return false, reason end
Vehicles.Catalog[class] = rule
return true, rule
end


function Vehicles.CanBuy(who, rule)
if not istable(who) or not istable(rule) or not validText(who.role, 64) or who.role == "inactive" then return false end
local corps = isstring(who.corps) and ParadoxMRP.JobCorps[who.corps]
if not corps or corps.faction ~= who.faction or rule.faction ~= who.faction then return false end
if rule.corps ~= nil and rule.corps ~= who.corps then return false end
return amount(rule.price, 0) and amount(rule.minRank, 1) and amount(who.rank, 1) and who.rank >= rule.minRank
end


hook.Add("MarnalScorpion.PlayerFaction", "ParadoxMRP:ScorpionPlayerFaction", function(ply)
local char = IsValid(ply) and ply:GetChar()
local faction = char and ParadoxMRP.GetFaction(char:GetFaction())


return faction and faction.coalition or false
end)

