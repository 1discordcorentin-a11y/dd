-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spawns/sh_spawns.lua

ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.Spawns = ParadoxMRP.Spawns or {}

local Spawns = ParadoxMRP.Spawns

Spawns.NET_CHANNEL = "ParadoxMRP.Spawns"
Spawns.PRIVILEGE = "paradoxmrp.spawns_manage"

Spawns.SCOPE_FACTION = 1
Spawns.SCOPE_REGIMENT = 2
Spawns.SCOPE_JOB = 3

Spawns.ScopeLabels = {
[Spawns.SCOPE_FACTION] = "FACTION",
[Spawns.SCOPE_REGIMENT] = "RÉGIMENT",
[Spawns.SCOPE_JOB] = "MÉTIER",
}

Spawns.ScopeTitles = {
[Spawns.SCOPE_FACTION] = "Faction",
[Spawns.SCOPE_REGIMENT] = "Régiment",
[Spawns.SCOPE_JOB] = "Métier",
}

Spawns.ACTION_SYNC = 1
Spawns.ACTION_ADD = 2
Spawns.ACTION_DELETE = 3
Spawns.ACTION_TELEPORT = 4
Spawns.ACTION_BITS = 4

Spawns.MAX_SPAWNS_PER_SCOPE = 32
Spawns.MAX_SPAWNS_PER_MAP = 256
Spawns.MAX_LABEL_LEN = 48
Spawns.MAX_KEY_LEN = 96
Spawns.MAX_COORD = 16384
Spawns.MAX_ANGLE = 360000
Spawns.MAX_PLACE_DIST = 900
Spawns.MAX_PLACE_DIST_SQR = Spawns.MAX_PLACE_DIST * Spawns.MAX_PLACE_DIST
Spawns.YAW_STEP = 15
Spawns.SPAWN_Z_OFFSET = 4

Spawns.HULL_MINS = Vector(-16, -16, 0)
Spawns.HULL_MAXS = Vector(16, 16, 72)

local colDefaultFaction = Color(180, 195, 210)
local colScopeFaction = Color(85, 173, 255)
local colScopeRegiment = Color(235, 190, 96)
local colScopeJob = Color(87, 220, 171)

Spawns.ScopeColors = {
[Spawns.SCOPE_FACTION] = colScopeFaction,
[Spawns.SCOPE_REGIMENT] = colScopeRegiment,
[Spawns.SCOPE_JOB] = colScopeJob,
}

function Spawns.CanManage(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

if SERVER and ply.IsFullyAuthenticated and not ply:IsFullyAuthenticated() then
return false
end

return istable(ParadoxMRP.Access)
and isfunction(ParadoxMRP.Access.HasPrivilege)
and ParadoxMRP.Access.HasPrivilege(ply, Spawns.PRIVILEGE) == true
end

function Spawns.IsFiniteNumber(val)
return isnumber(val) and val == val and (val - val) == 0
end

function Spawns.IsValidCoord(val)
return Spawns.IsFiniteNumber(val) and math.abs(val) <= Spawns.MAX_COORD
end

function Spawns.NormalizeYaw(yaw)
if not Spawns.IsFiniteNumber(yaw) or math.abs(yaw) > Spawns.MAX_ANGLE then
return nil
end

local normalized = (yaw + 180) % 360 - 180

if normalized == 0 then
normalized = 0
end

return normalized
end

function Spawns.FormatYawDeg(yaw)
local clean = Spawns.NormalizeYaw(yaw) or 0
local deg = math.floor(clean + 0.5) % 360

return deg
end

function Spawns.CleanLabel(value)
if not isstring(value) then return "" end

local cleaned = string.gsub(value, "[%c]", "")
cleaned = string.Trim(cleaned)

if #cleaned > Spawns.MAX_LABEL_LEN then
cleaned = string.sub(cleaned, 1, Spawns.MAX_LABEL_LEN)
end


while cleaned ~= "" and not utf8.len(cleaned) do
cleaned = string.sub(cleaned, 1, -2)
end

return cleaned
end

function Spawns.IsValidScopeType(scopeType)
return scopeType == Spawns.SCOPE_FACTION
or scopeType == Spawns.SCOPE_REGIMENT
or scopeType == Spawns.SCOPE_JOB
end

function Spawns.IsValidScope(scopeType, scopeKey)
if not Spawns.IsValidScopeType(scopeType) then return false end
if not isstring(scopeKey) or scopeKey == "" or #scopeKey > Spawns.MAX_KEY_LEN then return false end

if scopeType == Spawns.SCOPE_FACTION then
return istable(ParadoxMRP.Factions) and ParadoxMRP.Factions[scopeKey] ~= nil
end

if scopeType == Spawns.SCOPE_REGIMENT then
return istable(ParadoxMRP.JobRegiments) and ParadoxMRP.JobRegiments[scopeKey] ~= nil
end

if scopeType == Spawns.SCOPE_JOB then
return istable(Paradox) and istable(Paradox.Jobs) and Paradox.Jobs[scopeKey] ~= nil
end

return false
end

local function resolveFactionColor(factionID)
local fac = isstring(factionID) and ParadoxMRP.Factions and ParadoxMRP.Factions[factionID]

if fac and IsColor(fac.color) then
return fac.color
end

return colDefaultFaction
end

local function resolveRegimentFaction(reg)
if not istable(reg) or not isstring(reg.corps) then return "" end

local corps = ParadoxMRP.JobCorps and ParadoxMRP.JobCorps[reg.corps]

return corps and isstring(corps.faction) and corps.faction or ""
end

function Spawns.ResolveScopeMeta(scopeType, scopeKey)
local badge = Spawns.ScopeLabels[scopeType] or "SPAWN"
local scopeColor = Spawns.ScopeColors[scopeType] or colDefaultFaction

if scopeType == Spawns.SCOPE_FACTION then
local fac = ParadoxMRP.Factions and ParadoxMRP.Factions[scopeKey]

if fac then
return {
label = fac.country or scopeKey,
subtitle = fac.army or "",
factionID = scopeKey,
badge = badge,
color = IsColor(fac.color) and fac.color or colDefaultFaction,
scopeColor = scopeColor,
active = true,
}
end
elseif scopeType == Spawns.SCOPE_REGIMENT then
local reg = ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[scopeKey]

if reg then
local factionID = resolveRegimentFaction(reg)
local fac = factionID ~= "" and ParadoxMRP.Factions and ParadoxMRP.Factions[factionID]
local facName = fac and fac.country or factionID
local sub = reg.name or facName or ""

if facName ~= "" and sub ~= facName then
sub = facName .. " · " .. sub
end

return {
label = reg.short or reg.name or scopeKey,
subtitle = sub,
factionID = factionID,
badge = badge,
color = resolveFactionColor(factionID),
scopeColor = scopeColor,
active = true,
}
end
elseif scopeType == Spawns.SCOPE_JOB then
local job = Paradox and Paradox.Jobs and Paradox.Jobs[scopeKey]

if job then
local factionID = isstring(job.faction) and job.faction or ""
local reg = isstring(job.regiment) and ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[job.regiment]
local fac = factionID ~= "" and ParadoxMRP.Factions and ParadoxMRP.Factions[factionID]
local unitName = (reg and reg.short) or (fac and fac.country) or factionID
local sub = unitName

if isstring(job.command) and job.command ~= "" then
sub = sub ~= "" and (sub .. " · " .. job.command) or job.command
end

return {
label = job.name or scopeKey,
subtitle = sub,
factionID = factionID,
badge = badge,
color = IsColor(job.color) and job.color or resolveFactionColor(factionID),
scopeColor = scopeColor,
active = true,
}
end
end

return {
label = isstring(scopeKey) and scopeKey or "Inconnu",
subtitle = "Clé inactive",
factionID = "",
badge = badge,
color = colDefaultFaction,
scopeColor = scopeColor,
active = false,
}
end

local function compareEntries(a, b)
if a.factionID ~= b.factionID then
return a.factionID < b.factionID
end

if a.label ~= b.label then
return a.label < b.label
end

return a.key < b.key
end

local function addScopeEntry(list, scopeType, key)
local meta = Spawns.ResolveScopeMeta(scopeType, key)
local hay = string.lower(meta.label .. " " .. meta.subtitle .. " " .. key .. " " .. meta.factionID)

list[#list + 1] = {
key = key,
label = meta.label,
subtitle = meta.subtitle,
factionID = meta.factionID,
color = meta.color,
scopeColor = meta.scopeColor,
searchText = hay,
}
end

function Spawns.GetScopeEntries(scopeType)
local list = {}

if scopeType == Spawns.SCOPE_FACTION then
for factionID in pairs(ParadoxMRP.Factions or {}) do
addScopeEntry(list, scopeType, factionID)
end
elseif scopeType == Spawns.SCOPE_REGIMENT then
for regID in pairs(ParadoxMRP.JobRegiments or {}) do
addScopeEntry(list, scopeType, regID)
end
elseif scopeType == Spawns.SCOPE_JOB then
for jobID in pairs((Paradox and Paradox.Jobs) or {}) do
addScopeEntry(list, scopeType, jobID)
end
end

table.sort(list, compareEntries)

return list
end

