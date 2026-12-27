-- oink.industries
-- lua source: @aphone/apps/boutique/sh_catalog.lua





aphone.Boutique = aphone.Boutique or {}

local Boutique = aphone.Boutique

Boutique.NetRequest = "APhone_Boutique"
Boutique.NetResponse = "APhone_BoutiqueRes"
Boutique.Action = {FETCH = 1, BUY = 2}
Boutique.Response = {STATE = 1, RESULT = 2}
Boutique.Cooldown = 1
Boutique.SpawnDistance = 85

Boutique.Categories = {
{key = "bit_ops", name = "Minage · Exploitation"},
{key = "bit_power", name = "Minage · Énergie"},
{key = "bit_upgrades", name = "Minage · Améliorations"},
{key = "bit_dlc", name = "Minage · Équipement"},
{key = "printers", name = "Imprimantes"},
{key = "printer_upgrades", name = "Imprimantes · Améliorations"},
{key = "alarms", name = "Alarmes"},
}

local staticItems = {

{name = "Étagère de minage", class = "ch_bitminer_shelf", category = "bit_ops", price = 5000, max = 1,
model = "models/craphead_scripts/bitminers/rack/rack.mdl"},
{name = "Module de minage", class = "ch_bitminer_upgrade_miner", category = "bit_ops", price = 350, max = 15,
model = "models/craphead_scripts/bitminers/utility/miner_solo.mdl"},

{name = "Câble d'alimentation", class = "ch_bitminer_power_cable", category = "bit_power", price = 150, max = 5,
model = "models/craphead_scripts/bitminers/utility/plug.mdl"},
{name = "Groupe électrogène", class = "ch_bitminer_power_generator", category = "bit_power", price = 1500, max = 4,
model = "models/craphead_scripts/bitminers/power/generator.mdl"},
{name = "Panneau solaire", class = "ch_bitminer_power_solar", category = "bit_power", price = 3000, max = 2,
model = "models/craphead_scripts/bitminers/power/solar_panel.mdl"},
{name = "Combineur électrique", class = "ch_bitminer_power_combiner", category = "bit_power", price = 1000, max = 2,
model = "models/craphead_scripts/bitminers/power/power_combiner.mdl"},
{name = "Générateur RTG", class = "ch_bitminer_power_rtg", category = "bit_power", price = 4500, max = 2,
model = "models/craphead_scripts/bitminers/power/rtg.mdl"},
{name = "Éolienne", class = "ch_bitminer_power_windturbine", category = "bit_power", price = 3750, max = 2,
model = "models/craphead_scripts/ch_bitminers_2/dannio/windturbine.mdl"},
{name = "Connecteur sans fil", class = "ch_bitminer_power_wireless_cable", category = "bit_power",
price = 2750, max = 3, model = "models/craphead_scripts/ch_bitminers_2/dannio/antenna.mdl"},

{name = "Refroidissement 1", class = "ch_bitminer_upgrade_cooling1", category = "bit_upgrades", price = 3000,
max = 10, model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_1.mdl"},
{name = "Refroidissement 2", class = "ch_bitminer_upgrade_cooling2", category = "bit_upgrades", price = 4000,
max = 10, model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_2.mdl"},
{name = "Refroidissement 3", class = "ch_bitminer_upgrade_cooling3", category = "bit_upgrades", price = 5000,
max = 10, model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_3.mdl"},
{name = "Kit RGB", class = "ch_bitminer_upgrade_rgb", category = "bit_upgrades", price = 1000, max = 8,
model = "models/craphead_scripts/bitminers/utility/rgb_kit.mdl"},
{name = "Onduleur", class = "ch_bitminer_upgrade_ups", category = "bit_upgrades", price = 500, max = 3,
model = "models/craphead_scripts/bitminers/utility/ups_solo.mdl"},
{name = "Carburant · petit", class = "ch_bitminer_power_generator_fuel_small", category = "bit_upgrades",
price = 500, max = 5, model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl"},
{name = "Carburant · moyen", class = "ch_bitminer_power_generator_fuel_medium", category = "bit_upgrades",
price = 1000, max = 5, model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl"},
{name = "Carburant · grand", class = "ch_bitminer_power_generator_fuel_large", category = "bit_upgrades",
price = 1500, max = 5, model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl"},
{name = "Produit de nettoyage", class = "ch_bitminer_upgrade_clean_dirt", category = "bit_upgrades", price = 500,
max = 5, model = "models/craphead_scripts/bitminers/cleaning/spraybottle.mdl"},
{name = "Module d'alarme", class = "ch_bitminer_upgrade_alarm", category = "bit_upgrades", price = 750, max = 2,
model = "models/craphead_scripts/adv_keys_2/alarm_module.mdl"},
{name = "Module silencieux", class = "ch_bitminer_upgrade_mute", category = "bit_upgrades", price = 600, max = 4,
model = "models/craphead_scripts/ch_printers/mute_upgrade.mdl"},
{name = "Kit de réparation", class = "ch_bitminer_upgrade_repair", category = "bit_upgrades", price = 2500,
max = 2, model = "models/craphead_scripts/ch_bitminers_2/upgrades/u_battery.mdl"},

{name = "Clé USB de piratage", class = "ch_bitminer_hacking_usb", category = "bit_dlc", price = 1500, max = 2,
model = "models/craphead_scripts/bitminers/dlc/usb.mdl"},
{name = "Clé USB antivirus", class = "ch_bitminer_antivirus_usb", category = "bit_dlc", price = 1500, max = 2,
model = "models/craphead_scripts/bitminers/dlc/usb_second.mdl"},
{name = "Tablette de contrôle à distance", class = "ch_bitminers_tablet", category = "bit_dlc", price = 2500,
max = 1, weapon = true, model = "models/craphead_scripts/bitminers/dlc/mediapad.mdl"},
{name = "Clé à molette de réparation", class = "ch_bitminers_repair_wrench", category = "bit_dlc", price = 1750,
max = 1, weapon = true, model = "models/craphead_scripts/the_cocaine_factory/wrench/w_wrench.mdl"},

{name = "Ventilateur", class = "ch_printers_upgrade_fan", category = "printer_upgrades", price = 100, max = 5,
model = "models/craphead_scripts/ch_printers/fan_upgrade.mdl"},
{name = "Cartouche d'encre", class = "ch_printers_upgrade_ink", category = "printer_upgrades", price = 100,
max = 5, model = "models/craphead_scripts/ch_printers/ink.mdl"},
{name = "Module silencieux", class = "ch_printers_upgrade_mute", category = "printer_upgrades", price = 100,
max = 5, model = "models/craphead_scripts/ch_printers/mute_upgrade.mdl"},
{name = "Rouleau de papier", class = "ch_printers_upgrade_paper", category = "printer_upgrades", price = 100,
max = 5, model = "models/craphead_scripts/ch_printers/paper_roll.mdl"},
{name = "Caisse à outils", class = "ch_printers_upgrade_repair", category = "printer_upgrades", price = 100,
max = 5, model = "models/craphead_scripts/ch_printers/toolbox.mdl"},
{name = "Extension de stockage", class = "ch_printers_upgrade_storage", category = "printer_upgrades",
price = 100, max = 5, model = "models/craphead_scripts/ch_printers/storage_upgrade.mdl"},

{name = "Alarme de véhicule", class = "ch_adv_keys_2_vehalarm", category = "alarms", price = 250, max = 10,
model = "models/craphead_scripts/adv_keys_2/alarm_module.mdl"},
{name = "Alarme de porte", class = "ch_adv_keys_2_dooralarm", category = "alarms", price = 250, max = 10,
model = "models/craphead_scripts/adv_keys_2/alarm_module.mdl"},
}



local function printerItems()
local printers = CH_Printers and CH_Printers.Printers
if not istable(printers) then return {} end

local keys = table.GetKeys(printers)
table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)

local items = {}
for _, key in ipairs(keys) do
local def = printers[key]
local price, max = tonumber(def.PrinterPrice), tonumber(def.PrinterMax)
if price and max then
items[#items + 1] = {
name = tostring(def.PrintName or key), class = "ch_printers_" .. key, category = "printers",
price = math.floor(price), max = math.floor(max),
model = "models/craphead_scripts/ch_printers/printer.mdl",
}
end
end

return items
end


function Boutique.Build()
local items = {}
for _, item in ipairs(staticItems) do items[#items + 1] = item end
for _, item in ipairs(printerItems()) do items[#items + 1] = item end

local categoryOrder = {}
for index, category in ipairs(Boutique.Categories) do categoryOrder[category.key] = index end

for id, item in ipairs(items) do
item.id = id
item.categoryOrder = categoryOrder[item.category] or #Boutique.Categories + 1
end

Boutique.Items = items
end

Boutique.Build()
hook.Add("InitPostEntity", "APhone_BoutiqueBuild", Boutique.Build)

function Boutique.IsInstalled(item)
if not item then return false end
if item.weapon then return weapons.GetStored(item.class) ~= nil end

return scripted_ents.GetStored(item.class) ~= nil
end


function Boutique.CanBuy(ply, item)
if not IsValid(ply) or not item then return false end

local char = ply.GetChar and ply:GetChar()
if not char then return false, "Aucun personnage actif." end

if item.factions and not item.factions[char:GetFaction()] then
return false, "Article réservé à une autre faction."
end

local job = ply.getJobTable and ply:getJobTable()
if item.jobs and not (job and item.jobs[job.command]) then
return false, "Article réservé à d'autres affectations."
end

if item.roles and not (job and item.roles[job.role]) then
return false, "Article réservé à d'autres postes."
end

return true
end

