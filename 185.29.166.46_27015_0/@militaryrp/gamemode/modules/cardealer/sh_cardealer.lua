-- oink.industries
-- lua source: @militaryrp/gamemode/modules/cardealer/sh_cardealer.lua
ParadoxMRP.CarDealer = ParadoxMRP.CarDealer or {}

if not Paradox or not Paradox.CarDealer then return end

local Core = Paradox.CarDealer
local CD = ParadoxMRP.CarDealer

CD.Meta = CD.Meta or {}
CD.ServiceIDs = CD.ServiceIDs or {}

CD.Finishes = {
{
id = "forest",
label = "Vert forêt",
color = Color(255, 255, 255),
swatch = Color(98, 114, 72)
},
{
id = "earth",
label = "Camouflage terre",
color = Color(196, 158, 126),
swatch = Color(118, 76, 48),
camo = {
Color(74, 52, 38),
Color(152, 106, 68),
Color(56, 44, 34)
}
},
{
id = "sand",
label = "Sable",
color = Color(228, 204, 154),
swatch = Color(196, 166, 110)
},
{
id = "snow",
label = "Neige",
color = Color(240, 244, 248),
swatch = Color(228, 230, 228)
}
}

CD.UsageOrder = {
"Transport",
"Patrouille",
"Intervention",
"Combat",
"Artillerie",
"Reconnaissance"
}



local function registerEntry(id, def, meta)
assert(meta.minRank == nil or isnumber(meta.minRank) and meta.minRank >= 1 and meta.minRank % 1 == 0,
"Concessionnaire : minRank invalide pour le véhicule #" .. id)
assert(meta.category == nil or isstring(meta.category)
and ParadoxMRP.Vehicles.LicenseCategories[meta.category] ~= nil,
"Concessionnaire : catégorie de permis inconnue pour le véhicule #" .. id)

if meta.service then
def.jobs = def.jobs or {}
CD.ServiceIDs[id] = true
end

Core.RegisterVehicle(id, def)
meta.vehicleID = id
CD.Meta[id] = meta
end




CD.AccessOverrides = CD.AccessOverrides or {}





CD.DealerKinds = {
{id = "infanterie", label = "INFANTERIE", match = {"INFANTERIE"}},
{id = "heliport", label = "HÉLIPORT", match = {"LIPORT"}},
{id = "blinde", label = "BLINDÉ", match = {"BLIND"}}
}

CD.DealerKindByID = {}

for _, kind in ipairs(CD.DealerKinds) do
CD.DealerKindByID[kind.id] = kind
end

function CD.ParseDealerKind(raw)
if not isstring(raw) then return nil end

local key = string.lower(raw)

if key == "infanterie" or key == "inf" then return "infanterie" end
if string.find(key, "liport", 1, true) or string.find(key, "lico", 1, true) then return "heliport" end
if string.find(key, "blind", 1, true) then return "blinde" end

return nil
end

function CD.DealerKindFromLabel(label)
if not isstring(label) or label == "" then return nil end

local upper = string.upper(label)

for _, kind in ipairs(CD.DealerKinds) do
for _, needle in ipairs(kind.match) do
if string.find(upper, needle, 1, true) then return kind.id end
end
end

return nil
end


function CD.JobAllowed(meta, job)
if not istable(meta) or not istable(meta.jobs) then return true end
if not job then return false end

for _, allowed in ipairs(meta.jobs) do
if job.command == allowed then return true end
end

return false
end







CD.KindRegiments = {
blinde = {fr_501rcc = true, ru_12rch = true},
heliport = {fr_4rhfs = true, ru_55rhel = true}
}

CD.KindAudience = {
blinde = "tankistes (501e RCC, 12e RCh)",
heliport = "pilotes d'hélicoptère (4e RHFS, 55e RHEL)",
infanterie = "régiments d'infanterie"
}



CD.InfanterieExclusive = false


function CD.JobKind(job)
local regiment = job and job.regiment

if regiment then
for kindID, regiments in pairs(CD.KindRegiments) do
if regiments[regiment] then return kindID end
end
end

return "infanterie"
end

function CD.KindAllowed(kindID, job)
if not kindID then return true end
if not job then return false end

local jobKind = CD.JobKind(job)

if kindID == "infanterie" then
return jobKind == "infanterie" or not CD.InfanterieExclusive
end

return jobKind == kindID
end


function CD.VehicleAllowedForJob(meta, job)
if not istable(meta) then return true end

local override = meta.vehicleID and CD.AccessOverrides[meta.vehicleID]

if override then
if not job or (meta.faction and job.faction ~= meta.faction) then return false end

return override.all == true or (istable(override.jobs) and override.jobs[job.id] == true)
end

if istable(meta.jobs) then return CD.JobAllowed(meta, job) end
if not meta.kind then return true end

return CD.KindAllowed(meta.kind, job)
end


function CD.HasKindException(kindID, faction, job)
if not job then return false end

for _, meta in pairs(CD.Meta) do
local special = istable(meta.jobs) or CD.AccessOverrides[meta.vehicleID] ~= nil

if meta.kind == kindID and (not meta.faction or meta.faction == faction)
and special and CD.VehicleAllowedForJob(meta, job) then
return true
end
end

return false
end






local CENTAURE_WHEEL_Y = 28.8 + 7.38 * 1.22


registerEntry(201, {
class = "marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed",
vehicleType = Core.Type.LVS,
name = "VBMR Griffon",
model = "models/marnal/vehicules/mrp/griffon_hornet_t1_base.mdl",
previewBodygroups = {[1] = 1}
}, {
service = true,
kind = "infanterie",
usage = "Transport",
faction = "france",
defaultFinish = "Vert forêt",
description = "Griffon non armé de dotation pour le transport des groupes de combat."
})

registerEntry(202, {
class = "marnal_mrp_lvs_wheeldrive_upd_vbmr",
vehicleType = Core.Type.LVS,
name = "VBMR Griffon M2HB",
model = "models/marnal/vehicules/mrp/griffon_hornet_t1_base.mdl",
price = 100000,
previewBodygroups = {[1] = 0}
}, {
kind = "infanterie",
usage = "Combat",
faction = "france",
defaultFinish = "Vert forêt",
description = "Griffon armé d'un tourelleau M2HB pour l'appui des sections d'infanterie."
})

registerEntry(203, {
class = "marnal_mrp_lvs_wheeldrive_upd_panhard_vps",
vehicleType = Core.Type.LVS,
name = "Panhard VPS",
model = "models/marnal/vehicules/mrp/257a0a4bd7ee05bb27c34b78.mdl"
}, {
service = true,
kind = "infanterie",
jobs = {"marnalgign", "operateur1rpima"},
usage = "Intervention",
faction = "france",
defaultFinish = "Vert forêt",
description = "Véhicule des forces spéciales, réservé au GIGN et au 1er RPIMa."
})


registerEntry(211, {
class = "marnal_mrp_sw_marder1a5_fr",
vehicleType = Core.Type.LVS,
name = "Marder 1A5",
model = "models/marnal/vehicules/mrp/4811df44d5571d81a998d856.mdl"
}, {
service = true,
kind = "blinde",
usage = "Combat",
faction = "france",
defaultFinish = "Vert forêt",
description = "Véhicule de combat d'infanterie chenillé, en dotation gratuite."
})

registerEntry(212, {
class = "marnal_mrp_lvs_wheeldrive_rp_leclerc_s2",
vehicleType = Core.Type.LVS,
name = "Leclerc S2",
model = "models/marnal/vehicules/mrp/fac1a3370e8d8f3b66d4066f.mdl"
}, {
service = true,
kind = "blinde",
usage = "Combat",
faction = "france",
defaultFinish = "Vert forêt",
description = "Char de bataille Leclerc, version RP, en dotation gratuite."
})

registerEntry(213, {
class = "marnal_mrp_sw_jaguar",
vehicleType = Core.Type.LVS,
name = "EBRC Jaguar",
model = "models/marnal/vehicules/mrp/c355fe9ac1e3efdfed63bcc4.mdl"
}, {
service = true,
kind = "blinde",
usage = "Reconnaissance",
faction = "france",
defaultFinish = "Vert forêt",
description = "Engin blindé de reconnaissance et de combat à roues."
})

registerEntry(214, {
class = "marnal_mrp_sw_caesar",
vehicleType = Core.Type.LVS,
name = "CAESAR",
model = "models/marnal/vehicules/mrp/062e7a85677fda84c7959bdb.mdl",
previewWheels = {
wheel = "models/marnal/vehicules/mrp/c1f070828238049e494582db.mdl",
points = {
{131.2, 40, 20, 0, 90, 0},
{131.2, -40, 20, 0, -90, 0},
{-21.5, 40, 20, 0, 90, 0},
{-21.5, -40, 20, 0, -90, 0},
{-72.75, 40, 20, 0, 90, 0},
{-72.75, -40, 20, 0, -90, 0}
}
}
}, {
service = true,
kind = "blinde",
jobs = {"artilleur24ri"},
usage = "Artillerie",
faction = "france",
defaultFinish = "Vert forêt",
description = "Camion équipé d'un canon de 155 mm, réservé aux artilleurs."
})

registerEntry(215, {
class = "marnal_centaure_lvs",
vehicleType = Core.Type.LVS,
name = "Centaure",
model = "models/marnal/vehicules/centaure/chassis.mdl",
price = 100000,
previewWheels = {
wheel = "models/marnal/vehicules/mrp/4a63d6680ca9cee7c413e956.mdl",
points = {
{85.61, CENTAURE_WHEEL_Y - 0.17, 20.25, 0, 90, 0},
{85.61, -CENTAURE_WHEEL_Y - 0.17, 20.25, 0, -90, 0},
{-85.96, CENTAURE_WHEEL_Y - 0.17, 18.9, 0, 90, 0},
{-85.96, -CENTAURE_WHEEL_Y - 0.17, 18.9, 0, -90, 0}
}
},
previewParts = {
{model = "models/marnal/vehicules/centaure/tourelle_v2.mdl", pos = Vector(0, 0, 124.90), ang = Angle(0, -90, 0)}
}
}, {
kind = "blinde",
jobs = {"marnalgign", "gendarmeprevotal"},
usage = "Intervention",
faction = "france",
defaultFinish = "Vert forêt",
description = "Blindé de maintien de l'ordre, réservé au GIGN et à la prévôté."
})


registerEntry(221, {
class = "marnal_mrp_lvs_helicopter_caracal_unarmed",
vehicleType = Core.Type.LVS,
name = "H225M Caracal",
model = "models/marnal/vehicules/mrp/1dc463327ddab7d83b029414.mdl"
}, {
service = true,
kind = "heliport",
usage = "Transport",
faction = "france",
defaultFinish = "Vert forêt",
description = "Hélicoptère de transport de troupes non armé."
})

registerEntry(222, {
class = "marnal_mrp_lvs_helicopter_caracal_armed",
vehicleType = Core.Type.LVS,
name = "H225M Caracal armé",
model = "models/marnal/vehicules/mrp/1dc463327ddab7d83b029414.mdl"
}, {
service = true,
kind = "heliport",
usage = "Transport",
faction = "france",
defaultFinish = "Vert forêt",
description = "Hélicoptère de transport armé pour l'appui des insertions."
})

registerEntry(223, {
class = "marnal_mrp_sw_ec665",
vehicleType = Core.Type.LVS,
name = "Tigre EC-665 HAD",
model = "models/marnal/vehicules/mrp/2b843f3c404e6d3ae132f0d8.mdl"
}, {
service = true,
kind = "heliport",
usage = "Combat",
faction = "france",
defaultFinish = "Vert forêt",
description = "Hélicoptère d'attaque et d'appui-destruction."
})

registerEntry(224, {
class = "marnal_mrp_lfs_grdn_sa341f",
vehicleType = Core.Type.LVS,
name = "Gazelle SA 341F",
model = "models/marnal/vehicules/mrp/gazelle/fr.mdl"
}, {
service = true,
kind = "heliport",
usage = "Combat",
faction = "france",
defaultFinish = "Vert forêt",
description = "Hélicoptère léger de combat et de reconnaissance."
})


registerEntry(231, {
class = "marnal_mrp_sw_gaz2330_non_arme",
vehicleType = Core.Type.LVS,
name = "GAZ-2330 Tigr",
model = "models/marnal/vehicules/mrp/gaz2330_rws_8_multi.mdl",
previewBodygroups = {[1] = 0}
}, {
service = true,
kind = "infanterie",
usage = "Transport",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Tigr non armé de dotation pour le transport des groupes de combat."
})

registerEntry(232, {
class = "marnal_mrp_sw_gaz2330_tourelle_auto",
vehicleType = Core.Type.LVS,
name = "GAZ-2330 Tigr tourelle",
model = "models/marnal/vehicules/mrp/gaz2330_rws_8_hatch.mdl",
price = 100000,
previewBodygroups = {[1] = 5},
previewWheels = {
wheel = "models/marnal/vehicules/mrp/0f5ca47cc37379cf5cd49e97.mdl",
points = {
{72.8, 43, 23.4, 0, 90, 0},
{72.8, -43, 23.4, 0, -90, 0},
{-71.2, 43, 23.4, 0, 90, 0},
{-71.2, -43, 23.4, 0, -90, 0}
}
}
}, {
kind = "infanterie",
usage = "Combat",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Tigr à tourelle téléopérée avec lance-fumigènes intégrés."
})

registerEntry(233, {
class = "marnal_mrp_sw_sarmat2",
vehicleType = Core.Type.LVS,
name = "Sarmat-2",
model = "models/marnal/vehicules/mrp/231036d8f43df64c5714a8cb.mdl"
}, {
service = true,
kind = "infanterie",
jobs = {"operateurspetnaz"},
usage = "Intervention",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Tout-terrain léger des forces spéciales, réservé aux Spetsnaz."
})


registerEntry(241, {
class = "marnal_mrp_sw_marder1a5_ru",
vehicleType = Core.Type.LVS,
name = "Marder 1A5",
model = "models/marnal/vehicules/mrp/4811df44d5571d81a998d856.mdl"
}, {
service = true,
kind = "blinde",
usage = "Combat",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Véhicule de combat d'infanterie chenillé, en dotation gratuite."
})

registerEntry(242, {
class = "marnal_mrp_lvs_wheeldrive_rp_t90m",
vehicleType = Core.Type.LVS,
name = "T-90M",
model = "models/marnal/vehicules/mrp/d094797cbe8cd86930c90e74.mdl"
}, {
service = true,
kind = "blinde",
usage = "Combat",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Char de bataille T-90M, version RP, en dotation gratuite."
})

registerEntry(243, {
class = "marnal_mrp_sw_caesar_ru",
vehicleType = Core.Type.LVS,
name = "Artillerie 155 mm",
model = "models/marnal/vehicules/mrp/b359b16b82bcf17c43a4bd04.mdl"
}, {
service = true,
kind = "blinde",
jobs = {"artilleur348rfm"},
usage = "Artillerie",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Camion équipé d'un canon de 155 mm, réservé aux artilleurs."
})


registerEntry(251, {
class = "marnal_mrp_sw_mi17md",
vehicleType = Core.Type.LVS,
name = "Mi-17MD Transport",
model = "models/marnal/vehicules/mrp/mi17/cabin.mdl"
}, {
service = true,
kind = "heliport",
usage = "Transport",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Hélicoptère de transport de troupes non armé."
})

registerEntry(252, {
class = "marnal_mrp_sw_mi17md_armed",
vehicleType = Core.Type.LVS,
name = "Mi-17MD armé",
model = "models/marnal/vehicules/mrp/mi17/cabin_fortochka.mdl"
}, {
service = true,
kind = "heliport",
usage = "Transport",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Hélicoptère de transport armé pour l'appui des insertions."
})

registerEntry(253, {
class = "marnal_mrp_gazelle_ru",
vehicleType = Core.Type.LVS,
name = "Gazelle SA 341F",
model = "models/marnal/vehicules/mrp/gazelle/ru.mdl"
}, {
service = true,
kind = "heliport",
usage = "Combat",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Hélicoptère léger de combat et de reconnaissance."
})

registerEntry(254, {
class = "marnal_mrp_sw_mi28",
vehicleType = Core.Type.LVS,
name = "Mi-28NM",
model = "models/marnal/vehicules/mrp/99623b8c5cf645aebd0699fc.mdl"
}, {
service = true,
kind = "heliport",
usage = "Combat",
faction = "russie",
defaultFinish = "Vert forêt",
description = "Hélicoptère d'attaque tout temps."
})



CD.Loadouts = {
[223] = {
enabled = true,
common = "Toujours : canon 30 mm (450 obus), 64 leurres",
{name = "Roquettes", content = "80 roquettes", crew = "Tir : pilote"},
{name = "Roquettes + air-sol", content = "40 roquettes, 4 missiles Hellfire",
crew = "Roquettes : pilote. Hellfire : tireur"},
{name = "Roquettes + anti-aérien", content = "40 roquettes, 4 missiles Mistral", crew = "Tir : pilote"},
{name = "Anti-aérien", content = "8 missiles Mistral", crew = "Tir : pilote"},
{name = "Air-sol", content = "16 missiles Hellfire", crew = "Tir : tireur"},
{name = "Anti-aérien + air-sol", content = "4 missiles Mistral, 8 missiles Hellfire",
crew = "Mistral : pilote. Hellfire : tireur"}
},
[254] = {
enabled = true,
common = "Toujours : canon 30 mm (450 obus), 64 leurres",
{name = "Roquettes", content = "80 roquettes", crew = "Tir : pilote"},
{name = "Roquettes + air-sol", content = "40 roquettes, 4 missiles Khrizantema",
crew = "Roquettes : pilote. Khrizantema : tireur"},
{name = "Roquettes + anti-aérien", content = "40 roquettes, 4 missiles Igla", crew = "Tir : pilote"},
{name = "Anti-aérien", content = "8 missiles Igla", crew = "Tir : pilote"},
{name = "Air-sol", content = "16 missiles Khrizantema", crew = "Tir : tireur"},
{name = "Anti-aérien + air-sol", content = "4 missiles Igla, 8 missiles Khrizantema",
crew = "Igla : pilote. Khrizantema : tireur"}
}
}

function CD.GetLoadouts(vehicleID)
local loadouts = CD.Loadouts[vehicleID]

return loadouts and loadouts.enabled and loadouts or nil
end


function CD.ValidLoadout(vehicleID, index)
local loadouts = CD.GetLoadouts(vehicleID)

return loadouts and isnumber(index) and loadouts[index] and index or nil
end

function CD.SyncServiceJobs()
if not istable(Paradox.Jobs) or not next(Paradox.Jobs) then return end

for vehicleID in pairs(CD.ServiceIDs) do
local def = Core.Vehicles[vehicleID]
local meta = CD.Meta[vehicleID]

if def and meta then
local allowed = {}

for jobID, job in pairs(Paradox.Jobs) do
if (not meta.faction or job.faction == meta.faction) and CD.VehicleAllowedForJob(meta, job) then
allowed[jobID] = true
end
end

def.jobs = allowed
end
end
end

function CD.GetMeta(vehicleID)
return CD.Meta[vehicleID] or {}
end

function CD.MatchFinish(color, skin)
local r = color and color.r or 255
local g = color and color.g or 255
local b = color and color.b or 255

for _, finish in ipairs(CD.Finishes) do
local fc = finish.color

if math.abs(fc.r - r) <= 3 and math.abs(fc.g - g) <= 3 and math.abs(fc.b - b) <= 3 then
if isnumber(skin) and skin > 0 then
return finish.label .. " · Livrée " .. (skin + 1), finish
end

return finish.label, finish
end
end

if isnumber(skin) and skin > 0 then
return "Personnalisée · Livrée " .. (skin + 1), nil
end

return "Personnalisée", nil
end

CD.SyncServiceJobs()

hook.Add("Initialize", "ParadoxMRP:CarDealerServiceJobs", CD.SyncServiceJobs)
hook.Add("InitPostEntity", "ParadoxMRP:CarDealerServiceJobsReady", CD.SyncServiceJobs)

