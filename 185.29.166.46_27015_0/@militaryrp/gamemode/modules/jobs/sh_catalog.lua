-- oink.industries
-- lua source: @militaryrp/gamemode/modules/jobs/sh_catalog.lua

local MRP = ParadoxMRP
MRP.JobCorps = {
fr_terre = {name = "Armée de Terre", faction = "france", group = "Grade Armée française", lieutenant = 14},
fr_gendarmerie = {name = "Gendarmerie", faction = "france", group = "Grade Gendarmerie", lieutenant = 11},
ru_terre = {name = "Forces terrestres", faction = "russie", group = "Grade Armée russe", lieutenant = 13}
}

MRP.JobRegiments = {
fr_24ri = {short = "24e RI", name = "24e Régiment d’infanterie", corps = "fr_terre"},
fr_501rcc = {
short = "501e RCC", name = "501e Régiment de chars de combat", corps = "fr_terre",
uniform = "tank", hat = 3, modelStem = "marnal/tenue_trfr/fr_tank_"
},
fr_4rhfs = {short = "4e RHFS", name = "4e RHFS", corps = "fr_terre", uniform = "pilot", hat = 11, modelStem = "marnal/tenue_trfr/fr_pilot_"},
fr_2rep = {short = "2e REP", name = "2e REP", corps = "fr_terre", uniform = "2rep", hat = 5},
fr_7bca = {
short = "7e BCA", name = "7e BCA", corps = "fr_terre", uniform = "alpin", hat = 10,
modelStem = "marnal/tenue_trfr/fr_alpin_", femaleFolder = "marnal/tenue_trfr/fr_alpin/"
},
fr_gcm = {short = "GCM", name = "GCM", corps = "fr_terre", uniform = "gcm", hat = 10},
fr_1rpima = {
short = "1er RPIMa", name = "1er RPIMa", corps = "fr_terre",
uniform = "1rpima", hat = 12, modelStem = "marnal/forces_speciales_fr/"
},
fr_rcm = {short = "RCM", name = "Régiment de combat médical", corps = "fr_terre"},
fr_gign = {
short = "GIGN", name = "GIGN", corps = "fr_gendarmerie", uniform = "gign",
model = "models/slayxi/sunset/gendarmerie/gign/gend_gign_male_sunset_02.mdl"
},
fr_prevotale = {
short = "Prévôtale", name = "Gendarmerie prévôtale", corps = "fr_gendarmerie",
uniform = "prevotal", modelStem = "marnal/gendarmerie/gp/gp_"
},
ru_348rfm = {short = "348e RFM", name = "348e Régiment de fusiliers motorisés", corps = "ru_terre"},
ru_12rch = {short = "12e RCh", name = "12e Régiment de Chars", corps = "ru_terre"},
ru_137aero = {short = "137e aéroporté", name = "137e Régiment aéroporté", corps = "ru_terre"},
ru_34montagne = {short = "34e montagne", name = "34e Brigade de montagne", corps = "ru_terre", uniform = "ru_montagne", snow = true},
ru_55rhel = {short = "55e RHEL", name = "55e Régiment d’hélicoptères", corps = "ru_terre"},

ru_spetnaz = {
short = "Spetnaz", name = "Spetnaz", corps = "ru_terre", uniform = "spetnaz", keepWomen = true, keepFace = true,
modelStem = "marnal/tenue_ru/gromsko/ru_strzyga_"
},
ru_pm = {short = "Police militaire", name = "Police militaire", corps = "ru_terre", category = "Police Militaire russe"}
}

local faces = {"white_01", "white_02", "african", "asian", "greek", "persian"}



local dual = {fr_501rcc = true, fr_4rhfs = true, fr_1rpima = true}
function MRP.InfantryOption(job)
return dual[job.regiment] == true
end

function MRP.ModelForJob(job, saved, infantry)
local faction = MRP.Factions[job.faction]
local base = infantry and MRP.InfantryOption(job)
for i, path in ipairs(faction.maleModels) do
if saved == path or (faction.legacyMaleModels and saved == faction.legacyMaleModels[i]) then
return base and path or job.model[i]
end
end

for i, path in ipairs(faction.femaleModels) do
if saved == path then
if base then return path end
return job.model[#faction.maleModels + i]
end
end

return base and faction.maleModels[1] or job.model[1]
end



function MRP.FaceForJob(job, saved)
local faction = MRP.Factions[job.faction]

for i, path in ipairs(faction.maleModels) do
if saved == path or (faction.legacyMaleModels and saved == faction.legacyMaleModels[i]) then return faces[i] end
end

for i, path in ipairs(faction.femaleModels) do
if saved == path then return faces[i] or faces[1] end
end

return faces[1]
end

function MRP.WornModel(job, saved, book)
local outfit = book and book.uniforms and book.uniforms[job.marnalUniform]

if outfit and outfit.infantry == true and MRP.InfantryOption(job) and outfit.model == MRP.ModelForJob(job, saved, true) then
return outfit.model
end
return MRP.ModelForJob(job, saved)
end

local function jobModels(faction, regiment)
local models = MRP.GetFactionModels(faction.id)

if not regiment then return models end

if regiment.model then
for i = 1, #models do models[i] = regiment.model end

return models
end

local stem = regiment.modelStem

if regiment.snow then
stem = "marnal/tenue_ru/ru_neige_"

for i = #faces + 1, #models do
models[i] = models[i]:gsub("/foret_", "/neige_", 1)
end
end

if stem then
for i, face in ipairs(faces) do
models[i] = "models/" .. stem .. face .. ".mdl"
end
end


if regiment.modelStem and not regiment.femaleFolder and not regiment.keepWomen then

for i, fallback in ipairs({1, 2, 3}) do models[#faces + i] = models[fallback] end
elseif regiment.femaleFolder then
for i = #faces + 1, #models do
models[i] = "models/" .. regiment.femaleFolder .. string.GetFileFromFilename(models[i]):gsub("^female_ce_", "female_")
end
end

return models
end


function MRP.DefineJob(job, teamID, command, unit, name, role)
local regiment = MRP.JobRegiments[unit]
local corpsID = regiment and regiment.corps or unit
local corps = MRP.JobCorps[corpsID]
local faction = MRP.Factions[corps.faction]
local initial = command == faction.command

job.id = initial and faction.initialJobID or "MRP_" .. string.upper(command)
job.team = teamID
job.name = name
job.command = command
job.faction = faction.id
job.corps = corpsID
job.regiment = regiment and unit or nil
job.role = role
job.color = faction.color
job.model = jobModels(faction, regiment)
if MRP.InfantryOption(job) then
for _, path in ipairs(MRP.GetFactionModels(faction.id)) do
job.model[#job.model + 1] = path
end
end
job.salary = 0
job.max = 0
job.walkspeed = MRP.Settings.walkSpeed
job.runspeed = MRP.Settings.runSpeed

if initial then job.description = faction.description end

if regiment then
job.marnalUniform = regiment.uniform
job.marnalHat = regiment.hat
job.marnalKeepFace = regiment.keepFace
end

if corpsID == "fr_gendarmerie" then
job.category = corps.name
elseif unit == faction.initialRegiment then
job.category = faction.regiment
else
job.category = regiment.category or regiment.name
end
end

if SERVER then return end

local activeID, available = 0, {}

net.Receive("ParadoxMRP:JobAccess", function()
activeID = net.ReadUInt(32)
available = {}

for i = 1, net.ReadUInt(16) do
available[net.ReadString()] = true
end

hook.Run("ParadoxMRP:JobAccessChanged")
end)

function MRP.JobDenial(ply, job)
local char = ply:GetChar()

if not char or not job or char:GetFaction() ~= job.faction then return "Autre faction" end
if job.id == MRP.Factions[job.faction].initialJobID then return end
if ply ~= LocalPlayer() or activeID ~= ply:GetCharID() or not available[job.id] then
return "Accès requis"
end
end

