-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/sh_ranks.lua



ParadoxMRP.Ranks = ParadoxMRP.Ranks or {}

local Ranks = ParadoxMRP.Ranks


Paradox.RegisterCharacterVar("promotionLimits", Paradox.Types.TABLE, {
nullable = false,
defaultValue = {},
globalShareOnSelect = false,
sendPermanently = false,
saveSQL = false,
})


for _, name in ipairs({"careerCertificates", "careerMedals"}) do
Paradox.RegisterCharacterVar(name, Paradox.Types.TABLE, {
nullable = false, defaultValue = {}, globalShareOnSelect = false,
sendPermanently = false, saveSQL = false,
})
end

Ranks.ADMIN_PRIVILEGE = "paradoxmrp.ranks.admin"

if CAMI and CAMI.RegisterPrivilege then
CAMI.RegisterPrivilege({
Name = Ranks.ADMIN_PRIVILEGE,
MinAccess = "superadmin",
Label = "Administration MRBS (Grades & Galons)",
Category = "MRBS · Grades & Galons",
Description = "Ouvrir la gestion MRBS (/mrbs) : créer/modifier les groupes de grades, "
.. "galons, perks et promouvoir/rétrograder",
})
end

Ranks.NameFormats = {
[1] = "[{0}] {1}",
[2] = "({0}) {1}",
[3] = "{0} | {1}",
[4] = "{0} {1}",
[5] = "{1} [{0}]",
}

Ranks.AccessModes = {
start = true,
auto_only = true,
mixed = true,
nomination = true,
}

Ranks.AccessModeLabels = {
start = "Départ",
auto_only = "Auto. uniquement",
mixed = "Auto. ou nomination",
nomination = "Nomination uniquement",
}

Ranks.DefaultConfig = {
show3D2D = false,
showHUD = false,
nameFormat = 1,
formatPlayerName = true,
maxDistance = 260,
iconSize = 36,
autoPromoteEnabled = true,
dailyQuotaSeconds = 7200,
defaultInitialSeconds = 10800,
officerNextRankOnly = false,
nominationRequiresMaxEchelon = false,
paydayInterval = 300,
commandOpen = "/mrbs",
commandPromote = "/promote",
commandDemote = "/demote",
}

Ranks.Config = Ranks.Config or table.Copy(Ranks.DefaultConfig)
Ranks.Groups = Ranks.Groups or {}


Ranks._playerState = Ranks._playerState or {}

local defaultOfficerStart = {
france = 12,
russie = 12,
}


local function lastSundayDay(year, month)

local utc31 = os.date("!*t", os.time({ year = year, month = month, day = 31, hour = 12, min = 0, sec = 0 }))
local offset = (utc31.wday - 1) % 7
return 31 - offset
end

local function makeUtcTimestamp(year, month, day, hour)
local localEpoch = os.time({ year = year, month = month, day = day, hour = hour, min = 0, sec = 0 })
local utcDate = os.date("!*t", localEpoch)
local localDate = os.date("*t", localEpoch)
local utcAsLocal = os.time({
year = utcDate.year, month = utcDate.month, day = utcDate.day,
hour = utcDate.hour, min = utcDate.min, sec = utcDate.sec,
isdst = localDate.isdst,
})
return localEpoch + (localEpoch - utcAsLocal)
end

function Ranks.GetParisOffsetSeconds(unixTime)
local t = math.floor(tonumber(unixTime) or os.time())
local utc = os.date("!*t", t)
local marchStart = makeUtcTimestamp(utc.year, 3, lastSundayDay(utc.year, 3), 1)
local octEnd = makeUtcTimestamp(utc.year, 10, lastSundayDay(utc.year, 10), 1)
if t >= marchStart and t < octEnd then
return 7200
end
return 3600
end

function Ranks.GetParisDateKey(unixTime)
local t = math.floor(tonumber(unixTime) or os.time())
local shifted = t + Ranks.GetParisOffsetSeconds(t)
local d = os.date("!*t", shifted)
return string.format("%04d-%02d-%02d", d.year, d.month, d.day)
end


function Ranks.GetNextParisMidnight(unixTime)
local t = math.floor(tonumber(unixTime) or os.time())
local offset = Ranks.GetParisOffsetSeconds(t)
local shifted = t + offset
local secInDay = shifted % 86400
local candidate = t + (86400 - secInDay)

local offsetAtCandidate = Ranks.GetParisOffsetSeconds(candidate)
if offsetAtCandidate ~= offset then
candidate = candidate + (offset - offsetAtCandidate)
end
return candidate
end

function Ranks.FormatDuration(seconds)
local s = math.max(0, math.floor(tonumber(seconds) or 0))
local hours = math.floor(s / 3600)
local mins = math.floor((s % 3600) / 60)
if hours > 0 and mins > 0 then
return string.format("%dh %02d", hours, mins)
end
if hours > 0 then
return string.format("%d h", hours)
end
return string.format("%d min", mins)
end

function Ranks.IsAutomaticAccess(accessMode)
return accessMode == "auto_only" or accessMode == "mixed"
end


local function validServiceXP(value)
return isnumber(value) and value >= 1 and value <= 2147483647 and value % 1 == 0
end

local function validLegacyMinutes(value)
return isnumber(value) and value >= 1 and value <= math.floor(4294967295 / 60)
end

function Ranks.ValidatePromotionRules(group)
if not istable(group) or not istable(group.ranks) or #group.ranks < 1 or #group.ranks > 255 then return false end
for _, rank in pairs(group.ranks) do
if not istable(rank) then return false end
local mode = rank.promotionMode
if mode ~= nil and mode ~= "nomination" and (mode ~= "xp" or not validServiceXP(rank.promotionXP)) then
return false
end
if rank.autoprom and rank.autoprom ~= 0 and not validLegacyMinutes(rank.autoprom) then return false end
end
return true
end

function Ranks.GetPromotionRule(current, destination)
if not destination then return "maximum" end
if destination.promotionMode == "xp" and validServiceXP(destination.promotionXP) then
return "xp", destination.promotionXP
end
if destination.promotionMode ~= nil then return "nomination" end
if current and validLegacyMinutes(current.autoprom) then return "minutes", current.autoprom end
return "echelons"
end

function Ranks.IsValidGroupID(groupID)
if not isstring(groupID) then return false end
if #groupID < 2 or #groupID > 64 then return false end
return string.match(groupID, "^[a-zA-Z0-9_%-]+$") ~= nil
end



function Ranks.ParseImgurIcon(raw)
if not isstring(raw) then return nil end
local text = string.Trim(raw)
if text == "" or #text > 128 then return nil end

if string.find(text, "://", 1, true) then
local id, ext = string.match(text, "^https?://i%.imgur%.com/([a-zA-Z0-9]+)%.([a-zA-Z]+)$")
if not id then
id = string.match(text, "^https?://imgur%.com/([a-zA-Z0-9]+)$")
ext = "png"
end
if not id or #id < 5 or #id > 16 then return nil end
ext = string.lower(ext or "png")
if ext == "jpeg" then ext = "jpg" end
if ext ~= "png" and ext ~= "jpg" then return nil end
return { id = id, ext = ext, url = "https://i.imgur.com/" .. id .. "." .. ext }
end

if string.find(text, "/", 1, true) or string.find(text, "\\", 1, true) then
return nil
end

local bareID, bareExt = string.match(text, "^([a-zA-Z0-9]+)%.([a-zA-Z]+)$")
if bareID then
bareExt = string.lower(bareExt)
if bareExt == "jpeg" then bareExt = "jpg" end
if #bareID >= 5 and #bareID <= 16 and (bareExt == "png" or bareExt == "jpg") then
return { id = bareID, ext = bareExt, url = "https://i.imgur.com/" .. bareID .. "." .. bareExt }
end
return nil
end

if string.match(text, "^[a-zA-Z0-9]+$") and #text >= 5 and #text <= 16 then
return { id = text, ext = "png", url = "https://i.imgur.com/" .. text .. ".png" }
end

return nil
end

function Ranks.IsAdmin(ply)
if not IsValid(ply) then return false end
if CAMI and CAMI.PlayerHasAccess then
local allowed = false
CAMI.PlayerHasAccess(ply, Ranks.ADMIN_PRIVILEGE, function(hasAccess)
allowed = hasAccess == true
end)
if allowed then return true end
end
return ply:IsSuperAdmin() == true
end

function Ranks.NormalizeRank(raw, index, factionID, totalCount)
raw = istable(raw) and raw or {}
local officerMin = defaultOfficerStart[factionID] or (totalCount + 1)
local defaultOfficer = index >= officerMin

local perks = {}
if istable(raw.perks) then
for _, entry in ipairs(raw.perks) do
if istable(entry) and isstring(entry.id) and entry.id ~= "" then
perks[#perks + 1] = {
id = entry.id,
data = istable(entry.data) and entry.data or {},
}
end
end
end

if #perks == 0 then
if isnumber(raw.maxHP) and raw.maxHP > 0 and raw.maxHP ~= 100 then
perks[#perks + 1] = { id = "max_hp", data = { raw.maxHP } }
end
if isnumber(raw.maxArmor) and raw.maxArmor > 0 then
perks[#perks + 1] = { id = "max_armor", data = { raw.maxArmor, true } }
end
if isnumber(raw.salaryBonus) and raw.salaryBonus ~= 0 then
perks[#perks + 1] = { id = "salary_bonus", data = { raw.salaryBonus, "add" } }
end
if istable(raw.weapons) then
for _, cls in ipairs(raw.weapons) do
if isstring(cls) and cls ~= "" then
perks[#perks + 1] = { id = "give_weapon", data = { cls } }
end
end
end
if istable(raw.bodygroups) then
for bgKey, bgVal in pairs(raw.bodygroups) do
perks[#perks + 1] = { id = "set_bodygroup", data = { bgKey, bgVal, "" } }
end
end
end

local models = {}
if istable(raw.models) then
for _, m in ipairs(raw.models) do
if istable(m) and isstring(m.model) and m.model ~= "" then
models[#models + 1] = {
model = m.model,
skin = math.max(0, math.floor(tonumber(m.skin) or 0)),
bodygroups = istable(m.bodygroups) and m.bodygroups or {},
}
end
end
end


local rawMode = raw.accessMode == "auto" and "mixed" or raw.accessMode
local accessMode = isstring(rawMode) and Ranks.AccessModes[rawMode] and rawMode
or (index == 1 and "start" or "nomination")
local promotionMode = raw.promotionMode
if promotionMode ~= nil then

promotionMode = promotionMode == "xp" and validServiceXP(raw.promotionXP) and "xp" or "nomination"
accessMode = promotionMode == "xp" and "auto_only" or "nomination"
end
local maxEchelon = math.Clamp(math.floor(tonumber(raw.maxEchelon) or 0), 0, 20)


local echelonSeconds = math.max(0, math.floor(tonumber(raw.echelonSeconds) or 0))
if echelonSeconds == 0 and isnumber(raw.echelonMinutes) and raw.echelonMinutes > 0 then
echelonSeconds = math.floor(raw.echelonMinutes * 60)
end

local initialSeconds = math.max(0, math.floor(tonumber(raw.initialSeconds) or 0))
if initialSeconds == 0 and isnumber(raw.autoPromoteMinutes) and raw.autoPromoteMinutes > 0 then
initialSeconds = math.floor(raw.autoPromoteMinutes * 60)
end

return {
id = index,
name = isstring(raw.name) and raw.name ~= "" and raw.name or ("Grade " .. tostring(index)),
short = isstring(raw.short) and raw.short ~= "" and raw.short or ("G" .. tostring(index)),
category = isstring(raw.category) and raw.category or "",
accessMode = accessMode,
promotionMode = promotionMode,
promotionXP = promotionMode == "xp" and raw.promotionXP or nil,
autoprom = validLegacyMinutes(raw.autoprom) and raw.autoprom or nil,
maxEchelon = maxEchelon,
echelonSeconds = echelonSeconds,
initialSeconds = initialSeconds,
kind = isstring(raw.kind) and raw.kind or nil,
icon = isstring(raw.icon) and raw.icon or "",
hidden = raw.hidden == true,
canPromote = raw.canPromote == true or (raw.canPromote == nil and defaultOfficer),
canDemote = raw.canDemote == true or (raw.canDemote == nil and defaultOfficer),
promoteLimit = math.max(0, math.floor(tonumber(raw.promoteLimit) or 0)),
demoteLimit = math.max(0, math.floor(tonumber(raw.demoteLimit) or 0)),
forceJob = isstring(raw.forceJob) and raw.forceJob or "",
models = models,
perks = perks,
maxHP = raw.maxHP or 100,
maxArmor = raw.maxArmor or 0,
salaryBonus = raw.salaryBonus or 0,
}
end

function Ranks.NormalizeGroup(groupID, raw)
raw = istable(raw) and raw or {}
local factionID = isstring(raw.faction) and raw.faction or ""
local jobs = {}
if istable(raw.jobs) then
for jobID, minRank in pairs(raw.jobs) do
if isstring(jobID) and jobID ~= "" then
local parsed = tonumber(minRank)
if parsed and parsed >= 1 then
jobs[jobID] = math.floor(parsed)
elseif minRank == true then
jobs[jobID] = 1
end
end
end
end

local sourceRanks = istable(raw.ranks) and raw.ranks or {}
local normalizedRanks = {}
for index, entry in ipairs(sourceRanks) do
normalizedRanks[index] = Ranks.NormalizeRank(entry, index, factionID, #sourceRanks)
end
if #normalizedRanks == 0 then
normalizedRanks[1] = Ranks.NormalizeRank({ name = "Recrue", short = "REC", accessMode = "start" }, 1, factionID, 1)
end

return {
id = groupID,
name = isstring(raw.name) and raw.name ~= "" and raw.name or groupID,
faction = factionID,
showShort = raw.showShort ~= false,
canSeeOtherFactions = raw.canSeeOtherFactions == true,
jobs = jobs,
ranks = normalizedRanks,
}
end

local defaultGroupNames = {
france = "Grade Armée française",
russie = "Grade Armée russe",
}

local defaultGroupOrder = {
france = 1,
russie = 2,
fr_gendarmerie = 3,
}

function Ranks.GetGroupOrder(groupID)
return isstring(groupID) and defaultGroupOrder[groupID] or 99
end

function Ranks.CompareGroups(aID, bID)
local orderA = Ranks.GetGroupOrder(aID)
local orderB = Ranks.GetGroupOrder(bID)

if orderA ~= orderB then
return orderA < orderB
end

return tostring(aID or "") < tostring(bID or "")
end

local gendarmerie = {
{ name = "Gendarme adjoint volontaire", short = "GAV" },
{ name = "Brigadier", short = "BRI" },
{ name = "Brigadier-chef", short = "BRC" },
{ name = "Gendarme", short = "GND" },
{ name = "Maréchal des logis-chef", short = "MDC" },
{ name = "Adjudant", short = "ADJ" },
{ name = "Adjudant-chef", short = "ADC" },
{ name = "Major", short = "MAJ" },
{ name = "Aspirant", short = "ASP" },
{ name = "Sous-lieutenant", short = "SLT" },
{ name = "Lieutenant", short = "LTN" },
{ name = "Capitaine", short = "CNE" },
{ name = "Chef d’escadron", short = "CEN" },
{ name = "Lieutenant-colonel", short = "LCL" },
{ name = "Colonel", short = "COL" },
{ name = "Général de brigade", short = "GBR" },
{ name = "Général de division", short = "GDI" },
{ name = "Général de corps d’armée", short = "GCA" },
{ name = "Général d’armée", short = "GAR" },
}

function Ranks.BuildDefaultGroups()
local defaults = {}
for factionID, faction in pairs(ParadoxMRP.Factions or {}) do
local groupID = factionID
local jobs = {}
if isstring(faction.initialJobID) and faction.initialJobID ~= "" then
jobs[faction.initialJobID] = 1
end
defaults[groupID] = Ranks.NormalizeGroup(groupID, {
name = defaultGroupNames[factionID] or faction.regiment or faction.country or groupID,
faction = factionID,
showShort = true,
canSeeOtherFactions = false,
jobs = jobs,
ranks = faction.ranks or {},
})
end
local ranks = {}

for index, entry in ipairs(gendarmerie) do
local officer = index >= 10
ranks[index] = {
name = entry.name,
short = entry.short,
accessMode = "nomination",
canPromote = officer,
canDemote = officer,
}
end

defaults.fr_gendarmerie = Ranks.NormalizeGroup("fr_gendarmerie", {
name = "Grade Gendarmerie", faction = "france", showShort = true, ranks = ranks
})

return defaults
end

function Ranks.EnsureDefaultsLoaded()
if next(Ranks.Groups) ~= nil then return end
Ranks.Groups = Ranks.BuildDefaultGroups()
end

function Ranks.GetGroup(groupID)
Ranks.EnsureDefaultsLoaded()
if not isstring(groupID) or groupID == "" then return nil end
return Ranks.Groups[groupID]
end

function Ranks.GetAll(groupOrFactionID)
local group = Ranks.GetGroup(groupOrFactionID)
if not group then return {} end
return group.ranks
end

function Ranks.Get(groupOrFactionID, rankID)
local list = Ranks.GetAll(groupOrFactionID)
if #list == 0 then return nil end
local index = math.Clamp(math.floor(tonumber(rankID) or 1), 1, #list)
return list[index]
end



function Ranks.GetStepDuration(rank)
if not rank then return 0 end
if (rank.maxEchelon or 0) <= 0 then
local initSec = tonumber(rank.initialSeconds) or 0
if initSec > 0 then return initSec end
return tonumber(Ranks.Config.defaultInitialSeconds) or 10800
end
return math.max(0, tonumber(rank.echelonSeconds) or 0)
end

function Ranks.GetGroupForJob(jobOrID)
Ranks.EnsureDefaultsLoaded()
local jobID
local factionFallback

if isstring(jobOrID) then
jobID = jobOrID
local jobObj = Paradox.Jobs and Paradox.Jobs[jobID]
factionFallback = jobObj and jobObj.faction or nil
elseif isnumber(jobOrID) then
local jobObj = Paradox.JobsByTeam and Paradox.JobsByTeam[jobOrID]
jobID = jobObj and jobObj:GetID() or nil
factionFallback = jobObj and jobObj.faction or nil
elseif istable(jobOrID) then
jobID = jobOrID.GetID and jobOrID:GetID() or jobOrID.id
factionFallback = jobOrID.faction
end

if isstring(jobID) and jobID ~= "" then
for groupID, group in SortedPairs(Ranks.Groups) do
if group.jobs[jobID] then
return group, groupID, group.jobs[jobID]
end
end
end

local job = jobID and Paradox.Jobs[jobID]

if job and job.corps == "fr_gendarmerie" and Ranks.Groups.fr_gendarmerie then
return Ranks.Groups.fr_gendarmerie, "fr_gendarmerie", 1
end

if isstring(factionFallback) and factionFallback ~= "" and Ranks.Groups[factionFallback] then
return Ranks.Groups[factionFallback], factionFallback, 1
end

return nil, nil, nil
end

function Ranks.GetPlayerGroup(ply)
Ranks.EnsureDefaultsLoaded()
local synced = Ranks._playerState[ply]
if synced and isstring(synced.groupID) and Ranks.Groups[synced.groupID] then
return Ranks.Groups[synced.groupID], synced.groupID
end

local character = ply:GetChar()
if not character then return nil, nil end

local jobID = character:GetJob()
if isstring(jobID) and jobID ~= "" then
local group, groupID = Ranks.GetGroupForJob(jobID)
if group then return group, groupID end
end

local factionID = character:GetFaction()
if isstring(factionID) and factionID ~= "" and Ranks.Groups[factionID] then
return Ranks.Groups[factionID], factionID
end

return nil, nil
end

function Ranks.GetPlayerRank(ply)
local group, groupID = Ranks.GetPlayerGroup(ply)
if not group then return nil, nil, nil end

local synced = Ranks._playerState[ply]
local rankID = synced and synced.groupID == groupID and synced.rankID or nil
if not rankID then
local character = ply:GetChar()
rankID = character and character:GetRankID() or 1
end

local rank = Ranks.Get(groupID, rankID)
return rank, groupID, group
end


function Ranks.GetPlayerProgressState(ply)
local rank, _, group = Ranks.GetPlayerRank(ply)
local mode, goal = Ranks.GetPromotionRule(rank, rank and group.ranks[rank.id + 1])
local maxEch = rank and (rank.maxEchelon or 0) or 0
local st = Ranks._playerState[ply]
local stepsDone = st and math.Clamp(st.stepsDone or 0, 0, maxEch) or 0
return {
promotionMode = mode,
promotionGoal = goal,
promotionProgress = goal and st and st.promotionProgress or nil,
stepsDone = stepsDone,
maxEchelon = maxEch,
stepSeconds = st and (st.stepSeconds or 0) or 0,
initialSeconds = st and (st.initialSeconds or 0) or 0,
dailySeconds = st and (st.dailySeconds or 0) or 0,
dailyDate = st and (st.dailyDate or "") or "",
readyNomination = not goal and ((maxEch > 0 and stepsDone >= maxEch) or (st and st.readyNomination == true or false)),
}
end

function Ranks.GetPlayerEchelon(ply)
local p = Ranks.GetPlayerProgressState(ply)
return p.stepsDone, p.maxEchelon, p.readyNomination
end

function Ranks.IsReadyForNomination(ply)
return Ranks.GetPlayerProgressState(ply).readyNomination == true
end

function Ranks.ComputeSalary(ply, baseSalary)
local salary = math.max(0, math.floor(tonumber(baseSalary) or 0))
local rank = Ranks.GetPlayerRank(ply)
if not rank then return salary end

for _, entry in ipairs(rank.perks) do
local def = Ranks.Perks[entry.id]
if def and def.modifySalary then
salary = def.modifySalary(salary, entry.data)
end
end
return salary
end

function Ranks.FormatCharacterName(ply, forceFull)
local character = ply:GetChar()

if not character then return ply:Nick() end

local baseName = ParadoxMRP.GetCharacterDisplayName(character)

if baseName == "" then baseName = ply:Nick() end

if not Ranks.Config.formatPlayerName then return baseName end

local rank, _, group = Ranks.GetPlayerRank(ply)

if not rank or not group or rank.hidden then return baseName end

local token = (not forceFull and group.showShort) and rank.short or rank.name
local fmt = Ranks.NameFormats[Ranks.Config.nameFormat] or Ranks.NameFormats[1]
local formatted = string.gsub(fmt, "{0}", function() return token end)
formatted = string.gsub(formatted, "{1}", function() return baseName end)

return formatted
end

function Ranks.GetPromotionLimit(ply, groupID)
if not IsValid(ply) or (CLIENT and ply ~= LocalPlayer()) then return 0 end
local character = ply:GetChar()
local group = Ranks.GetGroup(groupID)
if not character or not group or group.faction ~= character:GetFaction() then return 0 end

local limits = SERVER and Ranks._sv.promotionLimits(ply) or character:GetPromotionLimits()
local limit = limits[groupID]
if not limit or not group.ranks[limit] then return 0 end
return limit
end

function Ranks.CanOfficerChangeRank(actor, target, newRankID, targetGroupID)
if not IsValid(actor) or not IsValid(target) or not target:IsPlayer() then return false, "Joueur invalide." end

if SERVER and (Ranks._sv.rankLoads[actor] or Ranks._sv.rankLoads[target]) then
return false, "Grades indisponibles."
end

local isAdmin = Ranks.IsAdmin(actor)
if actor == target and not isAdmin then
return false, "Vous ne pouvez pas modifier votre propre grade."
end

local targetRank, activeTargetGroupID = Ranks.GetPlayerRank(target)
local groupID = isstring(targetGroupID) and targetGroupID ~= "" and targetGroupID or activeTargetGroupID
local group = Ranks.GetGroup(groupID)
if not group then return false, "Groupe de grades introuvable." end

local desired = tonumber(newRankID)
if not desired or desired % 1 ~= 0 or desired < 1 or desired > #group.ranks then
return false, "Grade cible invalide."
end

if isAdmin then
return true
end

local actorRank, actorGroupID = Ranks.GetPlayerRank(actor)
if not actorRank or not targetRank then
return false, "Les deux joueurs doivent être en personnage."
end
if activeTargetGroupID ~= groupID then
return false, "Le soldat appartient à un autre groupe de grades."
end
if desired == targetRank.id then
return false, "Le soldat possède déjà ce grade."
end

local promoting = desired > targetRank.id
local sameBranch = actorGroupID == groupID
local actorChar, targetChar = actor:GetChar(), target:GetChar()
local sameFaction = actorChar and targetChar and actorChar:GetFaction() == group.faction
and targetChar:GetFaction() == group.faction

if group.faction ~= "" and not sameFaction then
return false, "Le soldat appartient à une autre faction."
end

local delegatedLimit = sameFaction and Ranks.GetPromotionLimit(actor, groupID) or 0
local viaDelegation = promoting and sameFaction and delegatedLimit > 0
and desired <= delegatedLimit and targetRank.id < delegatedLimit

if not sameBranch and not viaDelegation then
return false, "Le soldat appartient à un autre groupe de grades."
end

if promoting and not viaDelegation
and (not actorRank.canPromote or (actorRank.promoteLimit > 0 and desired > actorRank.promoteLimit)) then
return false, "Vous n'êtes pas autorisé à nommer à ce grade."
end

if not promoting and not actorRank.canDemote then
return false, "Votre grade ne vous autorise pas à rétrograder."
end

if not viaDelegation then
if targetRank.id >= actorRank.id then
return false, "Vous ne pouvez agir que sur un subordonné."
end

if desired >= actorRank.id then
return false, "Ce grade dépasse votre autorité hiérarchique."
end
end

if promoting and Ranks.Config.officerNextRankOnly and desired ~= (targetRank.id + 1) then
return false, "Une nomination ne peut viser que le grade immédiatement supérieur."
end

for rankID = targetRank.id + 1, desired do
if Ranks.GetPromotionRule(group.ranks[rankID - 1], group.ranks[rankID]) == "xp" then
return false, "Ce grade s'obtient avec l'XP de service."
end
end

local targetNewRank = group.ranks[desired]
if promoting and targetNewRank and targetNewRank.accessMode == "auto_only" then
return false, "Ce grade s'obtient uniquement par passage automatique (aucune nomination anticipée)."
end

if not promoting and actorRank.demoteLimit > 0 and desired < actorRank.demoteLimit then
return false, "Ce grade est inférieur à votre limite de rétrogradation."
end


if promoting and Ranks.Config.nominationRequiresMaxEchelon
and targetNewRank and targetNewRank.accessMode == "nomination" and targetRank.maxEchelon > 0 then
local stepsDone, maxEch = Ranks.GetPlayerEchelon(target)
if stepsDone < maxEch then
return false, "Le soldat doit valider ses " .. tostring(maxEch) .. " échelons avant nomination."
end
end

return true
end

