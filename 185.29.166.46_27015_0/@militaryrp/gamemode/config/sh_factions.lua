-- oink.industries
-- lua source: @militaryrp/gamemode/config/sh_factions.lua


ParadoxMRP.Factions = {
france = {
id = "france",
country = "France",
army = "Armée de Terre",
regiment = "24ème Régiment d'Infanterie",
regimentShort = "24e RI",
initialJobID = "MRP_FRANCE_24RI",
initialRegiment = "fr_24ri",
command = "fantassin24ri",
coalition = "west",
flagKey = "fr",
color = Color(85, 173, 255),
description = "Fantassin de la réserve de l'Armée de Terre française.",


maleModels = {
"models/marnal/tenue_trfr/infanterie/fr_ce_white_01.mdl",
"models/marnal/tenue_trfr/infanterie/fr_ce_white_02.mdl",
"models/marnal/tenue_trfr/infanterie/fr_ce_african.mdl",
"models/marnal/tenue_trfr/infanterie/fr_ce_asian.mdl",
"models/marnal/tenue_trfr/infanterie/fr_ce_greek.mdl",
"models/marnal/tenue_trfr/infanterie/fr_ce_persian.mdl",
},
femaleModels = {
"models/marnal/tenue_trfr/infanterie/female_ce_1.mdl",
"models/marnal/tenue_trfr/infanterie/female_ce_1_blonde.mdl",
"models/marnal/tenue_trfr/infanterie/female_ce_1_noire.mdl",
},
legacyMaleModels = {
"models/marnal/tenue_trfr/fr_tank_white_01.mdl",
"models/marnal/tenue_trfr/fr_tank_white_02.mdl",
"models/marnal/tenue_trfr/fr_tank_african.mdl",
"models/marnal/tenue_trfr/fr_tank_asian.mdl",
"models/marnal/tenue_trfr/fr_tank_greek.mdl",
"models/marnal/tenue_trfr/fr_tank_persian.mdl",
},
legacyFemaleModels = {},
ranks = {

{ name = "Soldat de 2de classe", short = "SDT", category = "Militaires du rang", accessMode = "start", maxEchelon = 0, initialSeconds = 10800 },
{ name = "Soldat de 1re classe", short = "1CL", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 7200, kind = "distinction" },
{ name = "Caporal", short = "CPL", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Caporal-chef", short = "CCH", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Caporal-chef de 1re classe", short = "CC1", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400, kind = "distinction" },

{ name = "Sergent", short = "SGT", category = "Sous-officiers subalternes", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Sergent-chef", short = "SCH", category = "Sous-officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Sergent-chef BM2", short = "SCH BM2", category = "Sous-officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400, kind = "qualification" },

{ name = "Adjudant", short = "ADJ", category = "Sous-officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Adjudant-chef", short = "ADC", category = "Sous-officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Major", short = "MAJ", category = "Sous-officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "Aspirant", short = "ASP", category = "Officiers subalternes", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Sous-lieutenant", short = "SLT", category = "Officiers subalternes", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Lieutenant", short = "LTN", category = "Officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Capitaine", short = "CNE", category = "Officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "Commandant", short = "CDT", category = "Officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Lieutenant-colonel", short = "LCL", category = "Officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Colonel", short = "COL", category = "Officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "Général de brigade", short = "GBR", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0 },
{ name = "Général de division", short = "GDI", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0 },
{ name = "Général de corps d'armée", short = "GCA", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0, kind = "rang et appellation" },
{ name = "Général d'armée", short = "GAR", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0, kind = "rang et appellation" },
},
},
russie = {
id = "russie",
country = "Russie",
army = "Forces terrestres",
regiment = "348ème Régiment de Fusiliers Motorisés",
regimentShort = "348e RFM",
initialJobID = "MRP_RUSSIE_348RFM",
initialRegiment = "ru_348rfm",
command = "fantassin348rfm",
coalition = "east",
flagKey = "ru",
color = Color(196, 223, 153),
description = "Fantassin volontaire des Forces terrestres russes.",
maleModels = {
"models/marnal/tenue_ru/ru_body_white_01.mdl",
"models/marnal/tenue_ru/ru_body_white_02.mdl",
"models/marnal/tenue_ru/ru_body_african.mdl",
"models/marnal/tenue_ru/ru_body_asian.mdl",
"models/marnal/tenue_ru/ru_body_greek.mdl",
"models/marnal/tenue_ru/ru_body_persian.mdl",
},
femaleModels = {
"models/marnal/tenue_ru/ru/foret_female_1_brune.mdl",
"models/marnal/tenue_ru/ru/foret_female_1_blonde.mdl",
"models/marnal/tenue_ru/ru/foret_female_1_noire.mdl",
},
ranks = {

{ name = "Volontaire", short = "VOL", category = "Militaires du rang", accessMode = "start", maxEchelon = 0, initialSeconds = 10800 },
{ name = "Ryadavoy", short = "RYD", category = "Militaires du rang", accessMode = "auto_only", maxEchelon = 8, echelonSeconds = 7200 },
{ name = "Yefreitor Junior", short = "YFR.JR", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Yefreitor", short = "YFR", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Yefreitor Senior", short = "YFR.SR", category = "Militaires du rang", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "Mladshiy Serzhant", short = "ML.SGT", category = "Sergents et starshina", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Serzhant", short = "SGT", category = "Sergents et starshina", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Starshiy Serzhant", short = "ST.SGT", category = "Sergents et starshina", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Starshina", short = "STNA", category = "Sergents et starshina", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 10800 },

{ name = "Praporshchik", short = "PRP", category = "Praporshchiki", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 10800 },
{ name = "Starshiy Praporshchik", short = "ST.PRP", category = "Praporshchiki", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "Mladshiy Leytenant", short = "ML.LT", category = "Officiers subalternes", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Leytenant", short = "LT", category = "Officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Starshiy Leytenant", short = "ST.LT", category = "Officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Kapitan", short = "KPT", category = "Officiers subalternes", accessMode = "mixed", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "Mayor", short = "MAY", category = "Officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Podpolkovnik", short = "PPK", category = "Officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },
{ name = "Polkovnik", short = "PLK", category = "Officiers supérieurs", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 14400 },

{ name = "General-Mayor", short = "GEN.MAJ", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0 },
{ name = "General-Leytenant", short = "GEN.LT", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0 },
{ name = "General-Polkovnik", short = "GEN.COL", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0 },
{ name = "General Armii", short = "GEN.ARM", category = "Officiers généraux", accessMode = "nomination", maxEchelon = 8, echelonSeconds = 0 },
},
},
}

function ParadoxMRP.GetFaction(factionID)
if not isstring(factionID) then return nil end
return ParadoxMRP.Factions[factionID]
end

function ParadoxMRP.GetFactionModels(factionID)
local faction = ParadoxMRP.GetFaction(factionID)
if not faction then return {} end

local models = {}
for _, path in ipairs(faction.maleModels) do
models[#models + 1] = path
end
for _, path in ipairs(faction.femaleModels) do
models[#models + 1] = path
end
return models
end

function ParadoxMRP.AreFactionsHostile(firstFactionID, secondFactionID)
local first = ParadoxMRP.GetFaction(firstFactionID)
local second = ParadoxMRP.GetFaction(secondFactionID)
if not first or not second then return false end
return first.coalition ~= second.coalition
end

local catalogue = (GM or GAMEMODE).FolderName .. "/gamemode/modules/jobs/sh_catalog.lua"

if SERVER then AddCSLuaFile(catalogue) end

include(catalogue)

