-- oink.industries
-- lua source: @militaryrp/gamemode/modules/aphone/sh_aphone_bridge.lua

ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.APhone = ParadoxMRP.APhone or {}

local APhone = ParadoxMRP.APhone
local Computer = ParadoxMRP.Computer

APhone.NetRequest = "ParadoxMRP:APhoneReq"
APhone.NetResponse = "ParadoxMRP:APhoneRes"

APhone.Action = {
FETCH = 1,
SEND_MAIL = 2,
MARK_MAIL_READ = 3,
SUBMIT_LEAVE = 4,
DECIDE_LEAVE = 5,
POST_BULLETIN = 6,
SYNC_BADGES = 7,
FETCH_BATCH = 8
}

APhone.FetchBit = {
MAIL = 1,
LEAVES_MINE = 2,
LEAVES_TEAM = 4,
BULLETINS = 8,
ALERTS = 16,
SCHEDULE = 32,
RECIPIENTS = 64
}

APhone.Section = {
MAIL = 1,
LEAVES = 2,
BULLETINS = 3,
ALERTS = 4,
SCHEDULE = 5,
RECIPIENTS = 6
}

APhone.SectionNames = {
[1] = "mail",
[2] = "leaves",
[3] = "bulletins",
[4] = "alerts",
[5] = "schedule",
[6] = "recipients"
}

APhone.SectionByName = {
mail = 1,
leaves = 2,
bulletins = 3,
alerts = 4,
schedule = 5,
recipients = 6
}

APhone.LeaveScope = {
MINE = 1,
TEAM = 2
}

APhone.LeaveScopeNames = {
[1] = "mine",
[2] = "team"
}

APhone.LeaveScopeByName = {
mine = 1,
team = 2
}

APhone.LeaveKind = {
PERMISSION = 1,
ABSENCE = 2,
MEDICAL = 3,
MISSION = 4
}

APhone.LeaveKindNames = Computer and Computer.LeaveKindByCode or {
[1] = "permission",
[2] = "absence",
[3] = "medical",
[4] = "mission"
}

APhone.LeaveKindByName = Computer and Computer.LeaveKindCode or {
permission = 1,
absence = 2,
medical = 3,
mission = 4
}

APhone.LeaveKindLabels = Computer and Computer.LeaveKindLabels or {
permission = "Permission / Repos",
absence = "Absence / Indisponibilité",
medical = "Arrêt médical",
mission = "Mission extérieure / Stage"
}

APhone.LeaveStatusLabels = Computer and Computer.LeaveStatusLabels or {
pending = "En attente",
approved = "Approuvée",
rejected = "Refusée"
}

APhone.Urgency = {
NORMAL = 1,
IMPORTANT = 2,
URGENT = 3
}

APhone.UrgencyNames = Computer and Computer.UrgencyByCode or {
[1] = "normal",
[2] = "important",
[3] = "urgent"
}

APhone.UrgencyByName = Computer and Computer.UrgencyCode or {
normal = 1,
important = 2,
urgent = 3
}

APhone.UrgencyLabels = Computer and Computer.UrgencyLabels or {
normal = "Normal",
important = "Important",
urgent = "Urgent"
}

APhone.ResponseKind = {
SECTION_DATA = 1,
ACTION_RESULT = 2,
BADGES = 3
}

APhone.Limits = {
MAX_SUBJECT = 96,
MAX_BODY = 1024,
MAX_REASON = 320,
MAX_DATE = 32,
MAX_NOTE = 200,
MAX_ROWS = 60
}

function APhone.IsOfficer(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

if ParadoxMRP.Ranks and ParadoxMRP.Ranks.IsAdmin and ParadoxMRP.Ranks.IsAdmin(ply) then
return true
end

if ParadoxMRP.Ranks and ParadoxMRP.Ranks.GetPlayerRank then
local rank = ParadoxMRP.Ranks.GetPlayerRank(ply)

if rank and (rank.canPromote == true or rank.canDemote == true) then
return true
end
end

return false
end

function APhone.FormatMatricule(factionID, charID)
if Computer and Computer.FormatMatricule then
return Computer.FormatMatricule(factionID, charID)
end

local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)
local prefix = faction and faction.flagKey and string.upper(faction.flagKey) or "OP"
local numericID = math.max(0, math.floor(tonumber(charID) or 0))

return string.format("%s-%04d", prefix, numericID)
end

function APhone.GetUrgencyLabel(value)
local key = isnumber(value) and APhone.UrgencyNames[value] or string.lower(tostring(value or "normal"))

return APhone.UrgencyLabels[key] or "Normal"
end

function APhone.NormalizeLeaveKind(value)
if isnumber(value) then
return APhone.LeaveKindNames[value] or "permission"
end

if Computer and Computer.NormalizeLeaveKind then
return Computer.NormalizeLeaveKind(value)
end

local raw = string.Trim(string.lower(tostring(value or "")))

return APhone.LeaveKindByName[raw] and raw or "permission"
end

function APhone.GetLeaveKindLabel(value)
local key = APhone.NormalizeLeaveKind(value)

if Computer and Computer.GetLeaveKindLabel then
return Computer.GetLeaveKindLabel(key)
end

return APhone.LeaveKindLabels[key] or "Permission"
end

function APhone.GetLeaveStatusLabel(status)
local key = string.lower(tostring(status or "pending"))

if key == "denied" then
key = "rejected"
elseif key == "cancelled" then
return "Annulée"
end

return APhone.LeaveStatusLabels[key] or status or "En attente"
end

