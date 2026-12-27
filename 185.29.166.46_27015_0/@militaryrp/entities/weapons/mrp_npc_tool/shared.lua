-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_npc_tool/shared.lua
AddCSLuaFile()

SWEP.PrintName = "OUTIL PNJ"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Instructions = "Clic G : Placer/Sauvegarder · Clic D : Configurer/Éditer · Molette : Pivoter · R : Supprimer"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "revolver"

SWEP.Slot = 5
SWEP.SlotPos = 11
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.NPCTool = ParadoxMRP.NPCTool or {}

local Tool = ParadoxMRP.NPCTool

Tool.NET_ACTION = "ParadoxMRP:NPCToolAction"
Tool.NET_RESULT = "ParadoxMRP:NPCToolResult"
Tool.NET_INSPECT = "ParadoxMRP:NPCToolInspect"
Tool.PRIVILEGE = "paradoxrp:persistence"

Tool.Action = {
SPAWN = 1,
UPDATE = 2,
SAVE = 3,
DELETE = 4,
SET_SPAWN_ZONE = 5,
RESET_SPAWN_ZONE = 6,

SPAWN_PAD = 7,
}
Tool.ActionBits = 3

Tool.MAX_PLACE_DIST = 600
Tool.MAX_PLACE_DIST_SQR = Tool.MAX_PLACE_DIST * Tool.MAX_PLACE_DIST
Tool.MAX_EDIT_DIST = 750
Tool.MAX_EDIT_DIST_SQR = Tool.MAX_EDIT_DIST * Tool.MAX_EDIT_DIST
Tool.MAX_COORD = 16384
Tool.MAX_ANGLE = 360000
Tool.MAX_MODEL_LEN = 160
Tool.MAX_LABEL_LEN = 64
Tool.MAX_ID_LEN = 48
Tool.YAW_STEP = 15
Tool.YAW_FINE_STEP = 5

Tool.CatalogDefinitions = {
{
class = "mrp_armorer",
label = "Armurier",
category = "Services",
desc = "PNJ d'armurerie régimentaire et d'accessoires d'armes.",
defaultModel = "models/Humans/Group03/male_07.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "ARMURERIE RÉGIMENTAIRE",
hasCustomID = true,
customIDLabel = "Identifiant point (optionnel)",
isNPC = true,
},
{
class = "mrp_cardealer",
label = "Concessionnaire (tout le catalogue)",
category = "Véhicules",
desc = "PNJ concessionnaire de véhicules personnels et de faction.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "CONCESSIONNAIRE",
hasFaction = true,
hasDealerID = true,
hasSpawnZone = true,
isNPC = true,
},
{
key = "mrp_cardealer:infanterie:france",
class = "mrp_cardealer",
label = "Concessionnaire Infanterie (France)",
category = "Véhicules",
desc = "Concessionnaire infanterie : uniquement le catalogue infanterie de la France.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "INFANTERIE · FRANCE",
hasDealerID = true,
hasSpawnZone = true,
fixedFaction = "france",
fixedKind = "infanterie",
isNPC = true,
},
{
key = "mrp_cardealer:heliport:france",
class = "mrp_cardealer",
label = "Concessionnaire Héliport (France)",
category = "Véhicules",
desc = "Concessionnaire héliport : uniquement le catalogue héliport de la France.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "HÉLIPORT · FRANCE",
hasDealerID = true,
hasSpawnZone = true,
fixedFaction = "france",
fixedKind = "heliport",
isNPC = true,
},
{
key = "mrp_cardealer:blinde:france",
class = "mrp_cardealer",
label = "Concessionnaire Blindé (France)",
category = "Véhicules",
desc = "Concessionnaire blindé : uniquement le catalogue blindé de la France.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "BLINDÉ · FRANCE",
hasDealerID = true,
hasSpawnZone = true,
fixedFaction = "france",
fixedKind = "blinde",
isNPC = true,
},
{
key = "mrp_cardealer:infanterie:russie",
class = "mrp_cardealer",
label = "Concessionnaire Infanterie (Russie)",
category = "Véhicules",
desc = "Concessionnaire infanterie : uniquement le catalogue infanterie de la Russie.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "INFANTERIE · RUSSIE",
hasDealerID = true,
hasSpawnZone = true,
fixedFaction = "russie",
fixedKind = "infanterie",
isNPC = true,
},
{
key = "mrp_cardealer:heliport:russie",
class = "mrp_cardealer",
label = "Concessionnaire Héliport (Russie)",
category = "Véhicules",
desc = "Concessionnaire héliport : uniquement le catalogue héliport de la Russie.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "HÉLIPORT · RUSSIE",
hasDealerID = true,
hasSpawnZone = true,
fixedFaction = "russie",
fixedKind = "heliport",
isNPC = true,
},
{
key = "mrp_cardealer:blinde:russie",
class = "mrp_cardealer",
label = "Concessionnaire Blindé (Russie)",
category = "Véhicules",
desc = "Concessionnaire blindé : uniquement le catalogue blindé de la Russie.",
defaultModel = "models/humans/group03/male_07.mdl",
fallbackModel = "models/breen.mdl",
allowModel = true,
hasLabel = true,
defaultLabel = "BLINDÉ · RUSSIE",
hasDealerID = true,
hasSpawnZone = true,
fixedFaction = "russie",
fixedKind = "blinde",
isNPC = true,
},
{
class = "mrp_vehicle_spawner",
label = "Garage / Dépôt véhicules",
category = "Véhicules",
desc = "Borne ou PNJ de sortie et gestion du parc véhicules.",
defaultModel = "models/props_combine/combine_interface001.mdl",
allowModel = true,
hasFaction = true,
hasCustomID = true,
customIDLabel = "Identifiant garage (vide = auto unique)",
isNPC = false,
},
{
class = "mrp_vehicle_receiver",
label = "Receleur véhicules (Commun)",
category = "Véhicules",
desc = "PNJ de revente de véhicules capturés (toutes factions).",
defaultModel = "models/Eli.mdl",
allowModel = true,
isNPC = true,
},
{
class = "mrp_vehicle_receiver_france",
label = "Receleur véhicules (France)",
category = "Véhicules",
desc = "PNJ de revente de véhicules réservé à la France.",
defaultModel = "models/Eli.mdl",
allowModel = true,
fixedFaction = "france",
isNPC = true,
},
{
class = "mrp_vehicle_receiver_russie",
label = "Receleur véhicules (Russie)",
category = "Véhicules",
desc = "PNJ de revente de véhicules réservé à la Russie.",
defaultModel = "models/Eli.mdl",
allowModel = true,
fixedFaction = "russie",
isNPC = true,
},
{
class = "marnal_medical_hospital",
label = "Médecin / Hôpital (Commun)",
category = "Médical",
desc = "PNJ médical de soin complet (toutes factions).",
defaultModel = "models/Humans/Group03m/male_07.mdl",
allowModel = true,
isNPC = true,
},
{
class = "marnal_medical_hospital_france",
label = "Médecin / Hôpital (France)",
category = "Médical",
desc = "PNJ médical de soin réservé à la France.",
defaultModel = "models/Humans/Group03m/male_07.mdl",
allowModel = true,
fixedFaction = "france",
isNPC = true,
},
{
class = "marnal_medical_hospital_russie",
label = "Médecin / Hôpital (Russie)",
category = "Médical",
desc = "PNJ médical de soin réservé à la Russie.",
defaultModel = "models/Humans/Group03m/male_07.mdl",
allowModel = true,
fixedFaction = "russie",
isNPC = true,
},
{
class = "mrp_jailer",
label = "Geôlier / Prévôté",
category = "Prévôté",
desc = "PNJ d'écrou et gestion des détenus (station prévôtale).",
defaultModel = "models/player/Group01/Female_01.mdl",
allowModel = true,
isNPC = true,
},
{
class = "mrp_bailer",
label = "Bureau de caution",
category = "Prévôté",
desc = "PNJ de libération sous caution des détenus.",
defaultModel = "models/Barney.mdl",
allowModel = true,
isNPC = true,
},
{
class = "ldt_closetter_closet",
label = "Vestiaire militaire",
category = "Équipement",
desc = "Armoire de changement de tenue, bodygroups et accessoires.",
defaultModel = "models/props_c17/lockers001a.mdl",
allowModel = false,
isNPC = false,
},
{
class = "mrp_computer",
label = "Poste informatique",
category = "Équipement",
desc = "Terminal de commandement, dossiers et logistique.",
defaultModel = "models/marnal/equipements/veeds/computer/computer.mdl",
fallbackModel = "models/props_lab/monitor02.mdl",
allowModel = false,
isNPC = false,
},
{
class = "mrp_ammo_crate",
label = "Caisse de munitions",
category = "Équipement",
desc = "Caisse de ravitaillement illimitée pour recharger toutes les armes en base.",
defaultModel = "models/marnal/avant_postes/ap/epic/sm_militarycrate_02.mdl",
fallbackModel = "models/items/ammocrate_smg1.mdl",
allowModel = false,
isNPC = false,
},
{
class = "mrp_ch_atm_france",
label = "Distributeur bancaire (France)",
category = "Banque",
desc = "Distributeur ATM réservé à la faction française (pose réservée au configurateur).",
defaultModel = "models/craphead_scripts/ch_atm/atm.mdl",
fallbackModel = "models/props_combine/combine_interface001.mdl",
allowModel = false,
fixedFaction = "france",
requireConfigurator = true,
isATM = true,
isNPC = false,
},
{
class = "mrp_ch_atm_russie",
label = "Distributeur bancaire (Russie)",
category = "Banque",
desc = "Distributeur ATM réservé à la faction russe (pose réservée au configurateur).",
defaultModel = "models/craphead_scripts/ch_atm/atm.mdl",
fallbackModel = "models/props_combine/combine_interface001.mdl",
allowModel = false,
fixedFaction = "russie",
requireConfigurator = true,
isATM = true,
isNPC = false,
},
{
class = "paradox_npc",
label = "PNJ Paradox générique",
category = "Services",
desc = "PNJ défini dans Paradox.NPC.Definitions.",
defaultModel = "models/Humans/Group03/male_07.mdl",
allowModel = true,
hasCustomID = true,
customIDLabel = "ID définition Paradox.NPC",
isNPC = true,
requireParadoxNPC = true,
},
}

Tool.ModelPresets = {
{label = "Armurier / Soldat (Male 07)", path = "models/Humans/Group03/male_07.mdl"},
{label = "Soldat (Male 02)", path = "models/Humans/Group03/male_02.mdl"},
{label = "Soldat (Male 04)", path = "models/Humans/Group03/male_04.mdl"},
{label = "Soldat (Male 09)", path = "models/Humans/Group03/male_09.mdl"},
{label = "Soldat (Female 01)", path = "models/Humans/Group03/Female_01.mdl"},
{label = "Médecin (Male 07)", path = "models/Humans/Group03m/male_07.mdl"},
{label = "Médecin (Female 02)", path = "models/Humans/Group03m/Female_02.mdl"},
{label = "Officier Barney", path = "models/Barney.mdl"},
{label = "Receleur / Eli", path = "models/Eli.mdl"},
{label = "Administrateur Breen", path = "models/breen.mdl"},
{label = "Docteur Kleiner", path = "models/Kleiner.mdl"},
{label = "Officier Odessa", path = "models/Odessa.mdl"},
{label = "Mossman", path = "models/Mossman.mdl"},
{label = "Geôlier (Female 01)", path = "models/player/Group01/Female_01.mdl"},
{label = "Terminal Garage Combine", path = "models/props_combine/combine_interface001.mdl"},
}

local function isClassRegistered(def)
if def.requireParadoxNPC then
local npcLib = Paradox and Paradox.NPC
if not npcLib or not istable(npcLib.Definitions) or table.IsEmpty(npcLib.Definitions) then
return false
end
end

return scripted_ents ~= nil and scripted_ents.GetStored(def.class) ~= nil
end

function Tool.GetCatalog()
local catalog = {}

for i = 1, #Tool.CatalogDefinitions do
local def = Tool.CatalogDefinitions[i]

if isClassRegistered(def) then
catalog[#catalog + 1] = def
end
end

return catalog
end



function Tool.EntryKey(def)
return istable(def) and (def.key or def.class) or nil
end

function Tool.GetEntry(className)
if not isstring(className) or className == "" then return nil end

for i = 1, #Tool.CatalogDefinitions do
local def = Tool.CatalogDefinitions[i]

if def.key and def.key == className then
if not isClassRegistered(def) then return nil end

return def
end
end


for i = 1, #Tool.CatalogDefinitions do
local def = Tool.CatalogDefinitions[i]

if not def.key and def.class == className then
if not isClassRegistered(def) then return nil end

return def
end
end

return nil
end

function Tool.IsManagedClass(className)
return Tool.GetEntry(className) ~= nil
end

function Tool.CanManage(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

if CLIENT then
if istable(ParadoxMRP.Access) and isfunction(ParadoxMRP.Access.HasPrivilege) then
return ply == LocalPlayer() and ParadoxMRP.Access.HasPrivilege(ply, Tool.PRIVILEGE) == true
end

return CAMI ~= nil and isfunction(CAMI.PlayerHasAccess)
and ply == LocalPlayer() and CAMI.PlayerHasAccess(ply, Tool.PRIVILEGE) == true
end

if ply.IsFullyAuthenticated and not ply:IsFullyAuthenticated() then
return false
end

local persist = Paradox and Paradox.Persistence
if not persist or not persist.CanManage then return false end

return persist.CanManage(ply) == true
end

function Tool.ResolveEntryModel(entry, customModel)
if entry.allowModel and Tool.ValidateModelPath(customModel)
and (not util.IsValidModel or util.IsValidModel(customModel)) then
return customModel
end

if entry.defaultModel and (not util.IsValidModel or util.IsValidModel(entry.defaultModel)) then
return entry.defaultModel
end

if entry.fallbackModel and (not util.IsValidModel or util.IsValidModel(entry.fallbackModel)) then
return entry.fallbackModel
end

return "models/Humans/Group03/male_07.mdl"
end

function Tool.ValidateModelPath(path)
if not isstring(path) then return false end

local len = #path
if len < 12 or len > Tool.MAX_MODEL_LEN then return false end

if string.find(path, "..", 1, true) then return false end
if not string.match(path, "^[%w_/%-%.]+$") then return false end

local lower = string.lower(path)
if not string.StartWith(lower, "models/") then return false end
if not string.EndsWith(lower, ".mdl") then return false end

return true
end

function Tool.IsFiniteCoord(v)
return isnumber(v) and v == v and math.abs(v) <= Tool.MAX_COORD
end

function Tool.IsFiniteAngle(v)
return isnumber(v) and v == v and math.abs(v) <= Tool.MAX_ANGLE
end

function Tool.NormalizeYaw(yaw)
return (yaw + 180) % 360 - 180
end

function Tool.SanitizeText(value, maxLen)
if not isstring(value) then return "" end

local cleaned = string.gsub(value, "[%c]", "")
cleaned = string.Trim(cleaned)
local cap = maxLen or Tool.MAX_LABEL_LEN

if #cleaned > cap then
cleaned = string.sub(cleaned, 1, cap)
end

return cleaned
end

function Tool.SanitizeID(value)
if not isstring(value) then return "" end

local cleaned = string.Trim(value)

if cleaned == "" or #cleaned > Tool.MAX_ID_LEN then return "" end
if not string.match(cleaned, "^[a-zA-Z0-9_%-]+$") then return "" end

return cleaned
end

function Tool.IsValidFaction(faction)
if not isstring(faction) then return false end
if faction == "" then return true end

return ParadoxMRP.GetFaction ~= nil and ParadoxMRP.GetFaction(faction) ~= nil
end

function SWEP:Initialize()
self:SetHoldType(self.HoldType)
end

function SWEP:GetAimTrace(maxDist)
local owner = self:GetOwner()
if not IsValid(owner) then return nil end

local startPos = owner:EyePos()
local endPos = startPos + owner:EyeAngles():Forward() * (maxDist or Tool.MAX_PLACE_DIST)

return util.TraceLine({
start = startPos,
endpos = endPos,
filter = owner,
})
end

