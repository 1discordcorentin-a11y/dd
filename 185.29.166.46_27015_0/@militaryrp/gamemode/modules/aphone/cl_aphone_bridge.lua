-- oink.industries
-- lua source: @militaryrp/gamemode/modules/aphone/cl_aphone_bridge.lua

local APhone = ParadoxMRP.APhone
local Action = APhone.Action
local FetchBit = APhone.FetchBit
local Section = APhone.Section
local SectionNames = APhone.SectionNames
local SectionByName = APhone.SectionByName
local LeaveScope = APhone.LeaveScope
local LeaveScopeByName = APhone.LeaveScopeByName
local LeaveKindByName = APhone.LeaveKindByName
local UrgencyByName = APhone.UrgencyByName
local ResponseKind = APhone.ResponseKind

local NET_QUEUE_INTERVAL = 0.3
local QUEUE_TIMER = "ParadoxMRP:APhoneNetQueue"
local MAX_QUEUED_ACTIONS = 16

local FETCH_BIT_BY_SECTION = {
[Section.MAIL] = FetchBit.MAIL,
[Section.BULLETINS] = FetchBit.BULLETINS,
[Section.ALERTS] = FetchBit.ALERTS,
[Section.SCHEDULE] = FetchBit.SCHEDULE,
[Section.RECIPIENTS] = FetchBit.RECIPIENTS
}

local cache = {
mail = {},
leaves_mine = {},
leaves_team = {},
bulletins = {},
alerts = {},
schedule = {},
recipients = {},
canCommand = nil
}

local badges = {
mail = 0,
alerts = 0,
latestAlertId = 0,
latestBulletinId = 0,
pendingLeaves = 0
}

local pendingSectionCallbacks = {}
local pendingActionCallbacks = {}
local lastNetSend = {}
local nextNetSendAt = 0
local queuedFetchMask = 0
local queuedSyncBadges = false
local queuedActions = {}
local queueScheduled = false
local serverClockOffset = 0

local function withAlpha(col, alpha)
return Color(col.r, col.g, col.b, alpha)
end

local function shiftColor(col, delta, alpha)
return Color(
math.Clamp(col.r + delta, 0, 255),
math.Clamp(col.g + delta, 0, 255),
math.Clamp(col.b + delta, 0, 255),
alpha or col.a or 255
)
end


local themeCache = {}

local function buildThemeColors(key)
local uiColors = Paradox.UI and Paradox.UI.Theme and Paradox.UI.Theme.colors
local palettes = ParadoxMRP.Palettes
local base = palettes and palettes.GetFactionPreviewColors
and palettes.GetFactionPreviewColors(key) or uiColors
local bg = base and base.canvas or Color(18, 22, 27)
local surfaceCol = base and base.surface or Color(24, 31, 39)
local raisedCol = base and base.raised or shiftColor(surfaceCol, 8)
local hoverCol = base and base.hover or shiftColor(raisedCol, 11)
local selectedCol = base and base.selected or shiftColor(hoverCol, 8)
local borderCol = base and base.line or (base and base.border) or Color(78, 92, 106)
local accent = base and base.gold or Color(192, 204, 214)
local accentHover = base and base.goldHover or shiftColor(accent, 24)
local danger = base and base.danger or Color(237, 86, 94)
local success = base and base.success or Color(98, 204, 150)
local warning = base and base.warning or Color(238, 184, 92)
local inputCol = base and base.input or shiftColor(bg, 2)

return {
key = key,
bg = bg,
surface = withAlpha(surfaceCol, 218),
card = withAlpha(raisedCol, 226),
cardHover = withAlpha(hoverCol, 236),
highlight = withAlpha(selectedCol, 234),
rim = withAlpha(accentHover, 52),
divider = withAlpha(borderCol, 120),
text = base and base.text or Color(242, 246, 249),
muted = base and base.muted or Color(175, 191, 204),
accent = accent,
accentHover = accentHover,
accentSoft = withAlpha(accent, 44),
accentText = base and base.onGold or bg,
danger = danger,
dangerSoft = withAlpha(danger, 42),
success = success,
successSoft = withAlpha(success, 40),
warning = warning,
warningSoft = withAlpha(warning, 42),
inputBg = withAlpha(inputCol, 236),
scrim = shiftColor(bg, -8, 168)
}
end

local function clearTable(tbl)
for k in pairs(tbl) do
tbl[k] = nil
end
end

local function invalidateThemeCache()
clearTable(themeCache)
end

hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:APhoneThemeSync", invalidateThemeCache)
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:APhoneThemeSync", invalidateThemeCache)

function APhone.ServerNow()
return math.floor(os.time() + serverClockOffset)
end

local function cacheKey(sectionCode, scopeCode)
if sectionCode == Section.LEAVES then
return scopeCode == LeaveScope.TEAM and "leaves_team" or "leaves_mine"
end

return SectionNames[sectionCode] or "mail"
end

local function fetchBitFor(sectionCode, scopeCode)
if sectionCode == Section.LEAVES then
return scopeCode == LeaveScope.TEAM and FetchBit.LEAVES_TEAM or FetchBit.LEAVES_MINE
end

return FETCH_BIT_BY_SECTION[sectionCode] or 0
end

local function canSendNet(key, delay)
local now = CurTime()

if (lastNetSend[key] or 0) > now then return false end

lastNetSend[key] = now + (delay or 0.2)

return true
end

local flushNetQueue

local function hasQueuedTraffic()
return #queuedActions > 0 or queuedFetchMask ~= 0 or queuedSyncBadges
end

local function scheduleNetQueue()
if queueScheduled then return end

queueScheduled = true
local wait = nextNetSendAt - CurTime()
local delay = wait > 0 and wait or 0
timer.Create(QUEUE_TIMER, delay, 1, flushNetQueue)
end

flushNetQueue = function()
queueScheduled = false

if not hasQueuedTraffic() then return end

local ply = LocalPlayer()

if not IsValid(ply) or not ply.GetCharID or ply:GetCharID() <= 0 then
queuedFetchMask = 0
queuedSyncBadges = false
clearTable(queuedActions)
return
end

local now = CurTime()

if now < nextNetSendAt then
queueScheduled = true
timer.Create(QUEUE_TIMER, math.max(0.01, nextNetSendAt - now), 1, flushNetQueue)
return
end

if #queuedActions > 0 then
local sendFn = table.remove(queuedActions, 1)
sendFn()
elseif queuedFetchMask ~= 0 then
local mask = queuedFetchMask
queuedFetchMask = 0
net.Start(APhone.NetRequest)
net.WriteUInt(Action.FETCH_BATCH, 4)
net.WriteUInt(mask, 8)
net.SendToServer()
elseif queuedSyncBadges then
queuedSyncBadges = false
net.Start(APhone.NetRequest)
net.WriteUInt(Action.SYNC_BADGES, 4)
net.SendToServer()
end

nextNetSendAt = CurTime() + NET_QUEUE_INTERVAL

if hasQueuedTraffic() then
scheduleNetQueue()
end
end

local function enqueueAction(sendFn)
if #queuedActions >= MAX_QUEUED_ACTIONS then
table.remove(queuedActions, 1)
end

queuedActions[#queuedActions + 1] = sendFn
scheduleNetQueue()
end

local seenSettingCache = {}

local function getSeenSetting(name)
local ply = LocalPlayer()
local charID = IsValid(ply) and ply.GetCharID and ply:GetCharID() or 0

if charID <= 0 then return 0 end

local charBucket = seenSettingCache[charID]

if not charBucket then
charBucket = {}
seenSettingCache[charID] = charBucket
end

local cached = charBucket[name]

if cached ~= nil then return cached end

local val = tonumber(cookie.GetNumber("paradoxmrp_aphone_" .. name .. "_" .. charID, 0)) or 0
charBucket[name] = val

return val
end

local function setSeenSetting(name, value)
local ply = LocalPlayer()
local charID = IsValid(ply) and ply.GetCharID and ply:GetCharID() or 0

if charID <= 0 then return end

local clean = math.max(0, math.floor(value or 0))
local charBucket = seenSettingCache[charID]

if not charBucket then
charBucket = {}
seenSettingCache[charID] = charBucket
end

charBucket[name] = clean
cookie.Set("paradoxmrp_aphone_" .. name .. "_" .. charID, tostring(clean))
end

function APhone.GetFactionKey()
local ply = LocalPlayer()

if not IsValid(ply) or not ply.GetChar then return "neutral" end

local char = ply:GetChar()
local factionID = char and char.GetFaction and char:GetFaction() or ""

if factionID ~= "" and ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID) then
return factionID
end

return "neutral"
end

function APhone.GetThemeColors(factionOverride)
local key = factionOverride or APhone.GetFactionKey()
local cached = themeCache[key]

if not cached then
cached = buildThemeColors(key)
themeCache[key] = cached
end

return cached
end

function APhone.GetIdentitySnapshot()
local ply = LocalPlayer()
local valid = IsValid(ply)
local char = valid and ply.GetChar and ply:GetChar() or nil
local charID = valid and ply.GetCharID and ply:GetCharID() or 0
local factionKey = APhone.GetFactionKey()
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionKey) or nil
local regID = char and char.GetRegimentID and char:GetRegimentID() or ""
local reg = ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[regID] or nil
local rank = valid and ParadoxMRP.Ranks and ParadoxMRP.Ranks.GetPlayerRank(ply) or nil
local echelonDone, echelonMax, readyNomination = 0, 0, false

if valid and ParadoxMRP.Ranks and ParadoxMRP.Ranks.GetPlayerEchelon then
echelonDone, echelonMax, readyNomination = ParadoxMRP.Ranks.GetPlayerEchelon(ply)
end

local money = char and char.GetMoney and char:GetMoney() or 0
local job = valid and Paradox.JobsByTeam and Paradox.JobsByTeam[ply:Team()] or nil
local baseSalary = job and job.GetSalary and job:GetSalary() or 0
local salary = valid and ParadoxMRP.Ranks and ParadoxMRP.Ranks.ComputeSalary(ply, baseSalary) or baseSalary

local radioClient = ParadoxMRP.Radio and ParadoxMRP.Radio.Client or nil
local radioAvailable = radioClient and radioClient.available == true or false
local radioPower = radioAvailable and radioClient.power == true or false
local radioScopeIdx = radioClient and tonumber(radioClient.scope) or 0
local radioScopeLabel = radioScopeIdx > 0 and ParadoxMRP.Radio.Scopes[radioScopeIdx] or "Aucun"
local radioStatus = "Hors ligne"

if radioAvailable then
if not radioPower then
radioStatus = "Éteinte"
elseif radioClient.deaf then
radioStatus = "Assourdie"
elseif radioClient.mute then
radioStatus = "Micro coupé"
elseif radioClient.tx then
radioStatus = "Émission active"
else
radioStatus = "En veille · " .. radioScopeLabel
end
end

local fullName = char and char.GetName and char:GetName() or ""

if fullName == "" and valid then
fullName = ply:Nick()
end

local phoneNumber = valid and ply.aphone_number and ply.aphone_GetNumber
and ply:aphone_GetNumber() or "Non attribué"
local isOfficer

if isbool(cache.canCommand) then
isOfficer = cache.canCommand
else
isOfficer = valid and APhone.IsOfficer(ply) or false
end

return {
charId = charID,
name = fullName ~= "" and fullName or "Soldat",
matricule = APhone.FormatMatricule(factionKey, charID),
factionKey = factionKey,
factionName = faction and faction.country or "Non affecté",
army = faction and faction.army or "Réserve",
regimentShort = reg and reg.short or (faction and faction.regimentShort or "—"),
regimentName = reg and reg.name or (faction and faction.regiment or "Sans affectation"),
rankId = rank and rank.id or 1,
rankShort = rank and rank.short or "REC",
rankName = rank and rank.name or "Recrue",
rankCategory = rank and rank.category or "Militaires du rang",
echelonDone = echelonDone or 0,
echelonMax = echelonMax or 0,
readyNomination = readyNomination == true,
money = money,
moneyFormatted = ParadoxMRP.FormatMoney and ParadoxMRP.FormatMoney(money, factionKey) or tostring(money),
salary = salary,
salaryFormatted = ParadoxMRP.FormatMoney and ParadoxMRP.FormatMoney(salary, factionKey) or tostring(salary),
level = char and char.GetLevel and char:GetLevel() or 1,
xp = char and char.GetXp and char:GetXp() or 0,
age = char and char.GetAge and char:GetAge() or 20,
sex = char and char.GetSex and char:GetSex() or "homme",
description = char and char.GetDescription and char:GetDescription() or "",
phoneNumber = phoneNumber,
radioAvailable = radioAvailable,
radioPower = radioPower,
radioScopeLabel = radioScopeLabel,
radioStatus = radioStatus,
radioMembersCount = radioClient and istable(radioClient.members) and #radioClient.members or 0,
isOfficer = isOfficer
}
end

function APhone.GetCache(section, scope)
local sectionCode = isnumber(section) and section or SectionByName[string.lower(tostring(section or ""))]

if not sectionCode then return {} end

local scopeName = string.lower(tostring(scope or "mine"))
local scopeCode = isnumber(scope) and scope or LeaveScopeByName[scopeName] or LeaveScope.MINE

return cache[cacheKey(sectionCode, scopeCode)] or {}
end

function APhone.GetUnreadCount(key)
if key == "mail" then return badges.mail end

if key == "alerts" then
if badges.latestAlertId > 0 and badges.latestAlertId <= getSeenSetting("alert_seen") then
return 0
end

return badges.alerts
end

if key == "bulletins" then
if badges.latestBulletinId > 0 and badges.latestBulletinId > getSeenSetting("bulletin_seen") then
return 1
end

return 0
end

if key == "leaves" then
return badges.pendingLeaves
end

return 0
end

function APhone.MarkAlertsSeen()
local maxStamp = badges.latestAlertId

for i = 1, #cache.alerts do
local stamp = cache.alerts[i].createdAt or cache.alerts[i].id or 0

if stamp > maxStamp then maxStamp = stamp end

cache.alerts[i].isRead = true
end

if maxStamp > 0 then
setSeenSetting("alert_seen", maxStamp)
end

badges.alerts = 0
end

function APhone.MarkBulletinsSeen()
local maxID = badges.latestBulletinId

for i = 1, #cache.bulletins do
local id = cache.bulletins[i].id or 0

if id > maxID then maxID = id end
end

if maxID > 0 then
setSeenSetting("bulletin_seen", maxID)
end
end

function APhone.Request(section, callback, scope)
local sectionCode = isnumber(section) and section or SectionByName[string.lower(tostring(section or ""))]

if not sectionCode then return end

local scopeName = string.lower(tostring(scope or "mine"))
local scopeCode = isnumber(scope) and scope or LeaveScopeByName[scopeName] or LeaveScope.MINE
local key = cacheKey(sectionCode, scopeCode)
local bitFlag = fetchBitFor(sectionCode, scopeCode)

if bitFlag == 0 then return end

if not canSendNet("fetch_" .. key, 0.25) then
if isfunction(callback) then
callback(cache[key] or {})
end

return
end

if isfunction(callback) then
pendingSectionCallbacks[key] = pendingSectionCallbacks[key] or {}
pendingSectionCallbacks[key][#pendingSectionCallbacks[key] + 1] = callback
end

queuedFetchMask = bit.bor(queuedFetchMask, bitFlag)
scheduleNetQueue()
end

function APhone.RefreshBadges()
local ply = LocalPlayer()

if not IsValid(ply) or not ply.GetCharID or ply:GetCharID() <= 0 then return end

if not canSendNet("sync_badges", 1.5) then return end

queuedSyncBadges = true
scheduleNetQueue()
end

function APhone.SendMail(recipientCharId, subject, body, callback)
if not canSendNet("send_mail", 0.5) then
if isfunction(callback) then callback(false, "Veuillez patienter.") end

return
end

if isfunction(callback) then
pendingActionCallbacks[Action.SEND_MAIL] = callback
end

local targetID = math.max(0, math.floor(tonumber(recipientCharId) or 0))
local subjectStr = tostring(subject or "")
local bodyStr = tostring(body or "")

enqueueAction(function()
net.Start(APhone.NetRequest)
net.WriteUInt(Action.SEND_MAIL, 4)
net.WriteUInt(targetID, 32)
net.WriteString(subjectStr)
net.WriteString(bodyStr)
net.SendToServer()
end)
end

function APhone.MarkMailRead(mailId, callback)
local id = math.max(0, math.floor(tonumber(mailId) or 0))

if id <= 0 then return end

for i = 1, #cache.mail do
local entry = cache.mail[i]

if entry.id == id and entry.recipientCharId > 0 and not entry.isSent and not entry.isRead then
entry.isRead = true
badges.mail = math.max(0, badges.mail - 1)
break
end
end

if isfunction(callback) then
pendingActionCallbacks[Action.MARK_MAIL_READ] = callback
end

enqueueAction(function()
net.Start(APhone.NetRequest)
net.WriteUInt(Action.MARK_MAIL_READ, 4)
net.WriteUInt(id, 32)
net.SendToServer()
end)
end

function APhone.SubmitLeave(kind, startDate, endDate, reason, callback)
if not canSendNet("submit_leave", 0.5) then
if isfunction(callback) then callback(false, "Veuillez patienter.") end

return
end

local canonicalKind = APhone.NormalizeLeaveKind(kind)
local kindCode = isnumber(kind) and kind or LeaveKindByName[canonicalKind] or 1

if isfunction(callback) then
pendingActionCallbacks[Action.SUBMIT_LEAVE] = callback
end

local startStr = tostring(startDate or "")
local endStr = tostring(endDate or "")
local reasonStr = tostring(reason or "")

enqueueAction(function()
net.Start(APhone.NetRequest)
net.WriteUInt(Action.SUBMIT_LEAVE, 4)
net.WriteUInt(kindCode, 4)
net.WriteString(startStr)
net.WriteString(endStr)
net.WriteString(reasonStr)
net.SendToServer()
end)
end

function APhone.DecideLeave(leaveId, approved, note, callback)
if not canSendNet("decide_leave", 0.4) then
if isfunction(callback) then callback(false, "Veuillez patienter.") end

return
end

if isfunction(callback) then
pendingActionCallbacks[Action.DECIDE_LEAVE] = callback
end

local id = math.max(0, math.floor(tonumber(leaveId) or 0))
local approvedBool = approved == true
local noteStr = isstring(note) and string.Trim(note) or ""

enqueueAction(function()
net.Start(APhone.NetRequest)
net.WriteUInt(Action.DECIDE_LEAVE, 4)
net.WriteUInt(id, 32)
net.WriteBool(approvedBool)
net.WriteBool(noteStr ~= "")

if noteStr ~= "" then
net.WriteString(noteStr)
end

net.SendToServer()
end)
end

function APhone.PostBulletin(title, body, urgency, callback)
if not canSendNet("post_bulletin", 0.5) then
if isfunction(callback) then callback(false, "Veuillez patienter.") end

return
end

local urgencyName = string.lower(tostring(urgency or "normal"))
local urgencyCode = isnumber(urgency) and urgency or UrgencyByName[urgencyName] or 1

if isfunction(callback) then
pendingActionCallbacks[Action.POST_BULLETIN] = callback
end

local titleStr = tostring(title or "")
local bodyStr = tostring(body or "")

enqueueAction(function()
net.Start(APhone.NetRequest)
net.WriteUInt(Action.POST_BULLETIN, 4)
net.WriteString(titleStr)
net.WriteString(bodyStr)
net.WriteUInt(urgencyCode, 4)
net.SendToServer()
end)
end

local function readMailRows()
local count = net.ReadUInt(8)
local rows = {}
local unread = 0

for i = 1, count do
local entry = {
id = net.ReadUInt(32),
senderCharId = net.ReadUInt(32),
senderName = net.ReadString(),
senderRank = net.ReadString(),
recipientCharId = net.ReadUInt(32),
recipientName = net.ReadString(),
subject = net.ReadString(),
body = net.ReadString(),
isRead = net.ReadBool(),
isSent = net.ReadBool(),
createdAt = net.ReadUInt(32)
}
rows[i] = entry

if entry.recipientCharId > 0 and not entry.isSent and not entry.isRead then
unread = unread + 1
end
end

badges.mail = unread

return rows
end

local function readLeaveRows(scopeCode)
local count = net.ReadUInt(8)
local rows = {}
local pending = 0

for i = 1, count do
local entry = {
id = net.ReadUInt(32),
charId = net.ReadUInt(32),
applicantName = net.ReadString(),
applicantRank = net.ReadString(),
kind = net.ReadString(),
startDate = net.ReadString(),
endDate = net.ReadString(),
reason = net.ReadString(),
status = net.ReadString(),
decisionNote = net.ReadString(),
decidedBy = net.ReadString(),
createdAt = net.ReadUInt(32)
}
rows[i] = entry

if scopeCode == LeaveScope.TEAM and string.lower(entry.status) == "pending" then
pending = pending + 1
end
end

if scopeCode == LeaveScope.TEAM then
badges.pendingLeaves = pending
end

return rows
end

local function readBulletinRows()
local count = net.ReadUInt(8)
local rows = {}
local maxID = badges.latestBulletinId

for i = 1, count do
local entry = {
id = net.ReadUInt(32),
title = net.ReadString(),
body = net.ReadString(),
urgency = net.ReadString(),
authorName = net.ReadString(),
authorRank = net.ReadString(),
createdAt = net.ReadUInt(32)
}
rows[i] = entry

if entry.id > maxID then maxID = entry.id end
end

badges.latestBulletinId = maxID

return rows
end

local function readAlertRows()
local count = net.ReadUInt(8)
local rows = {}
local unread = 0
local maxID = badges.latestAlertId

for i = 1, count do
local entry = {
id = net.ReadUInt(32),
title = net.ReadString(),
body = net.ReadString(),
severity = net.ReadString(),
category = net.ReadString(),
isRead = net.ReadBool(),
createdAt = net.ReadUInt(32)
}
rows[i] = entry

local stamp = entry.createdAt > 0 and entry.createdAt or entry.id

if stamp > maxID then maxID = stamp end

if not entry.isRead then unread = unread + 1 end
end

badges.latestAlertId = maxID
badges.alerts = unread

return rows
end

local function readScheduleRows()
local count = net.ReadUInt(8)
local rows = {}

for i = 1, count do
rows[i] = {
id = net.ReadUInt(32),
title = net.ReadString(),
description = net.ReadString(),
kind = net.ReadString(),
location = net.ReadString(),
organizer = net.ReadString(),
startTime = net.ReadString(),
endTime = net.ReadString(),
status = net.ReadString()
}
end

return rows
end

local function readRecipientRows()
local count = net.ReadUInt(8)
local rows = {}

for i = 1, count do
rows[i] = {
charId = net.ReadUInt(32),
name = net.ReadString(),
rankShort = net.ReadString(),
regimentShort = net.ReadString()
}
end

return rows
end

net.Receive(APhone.NetResponse, function()
local kind = net.ReadUInt(4)

if kind == ResponseKind.SECTION_DATA then
local sectionCode = net.ReadUInt(4)
local scopeCode = net.ReadUInt(4)
local rows = {}

if sectionCode == Section.MAIL then
rows = readMailRows()
elseif sectionCode == Section.LEAVES then
rows = readLeaveRows(scopeCode)
elseif sectionCode == Section.BULLETINS then
rows = readBulletinRows()
elseif sectionCode == Section.ALERTS then
rows = readAlertRows()
elseif sectionCode == Section.SCHEDULE then
rows = readScheduleRows()
elseif sectionCode == Section.RECIPIENTS then
rows = readRecipientRows()
end

local key = cacheKey(sectionCode, scopeCode)
cache[key] = rows

local callbacks = pendingSectionCallbacks[key]
pendingSectionCallbacks[key] = nil

if callbacks then
for i = 1, #callbacks do
callbacks[i](rows)
end
end

hook.Run("ParadoxMRP:APhoneUpdated", key, rows)
elseif kind == ResponseKind.ACTION_RESULT then
local actionCode = net.ReadUInt(4)
local ok = net.ReadBool()
local hasId = net.ReadBool()
local createdId = hasId and net.ReadUInt(32) or nil
local hasMsg = net.ReadBool()
local msg = hasMsg and net.ReadString() or nil
local cb = pendingActionCallbacks[actionCode]
pendingActionCallbacks[actionCode] = nil

if isfunction(cb) then
cb(ok, msg or createdId)
end

hook.Run("ParadoxMRP:APhoneActionResult", actionCode, ok, msg or createdId)
elseif kind == ResponseKind.BADGES then
badges.mail = net.ReadUInt(12)
badges.alerts = net.ReadUInt(12)
badges.latestAlertId = net.ReadUInt(32)
badges.latestBulletinId = net.ReadUInt(32)
badges.pendingLeaves = net.ReadUInt(12)
cache.canCommand = net.ReadBool()

local serverNow = net.ReadUInt(32)

if serverNow > 0 then
serverClockOffset = serverNow - os.time()
end

hook.Run("ParadoxMRP:APhoneBadgesUpdated", badges)
end
end)

local function syncFactionState()
local factionKey = APhone.GetFactionKey()

if aphone and aphone.Clientside and aphone.Clientside.GetSetting
and (factionKey == "france" or factionKey == "russie") then
local currentBg = aphone.Clientside.GetSetting("Background")
local wrongPreset = factionKey == "russie" and "preset:fr" or "preset:ru"

if currentBg == wrongPreset then
aphone.Clientside.SaveSetting("Background", nil, true)
end
end

if aphone and aphone.GUI and aphone.GUI.Frosted and aphone.GUI.Frosted.SyncFactionTheme then
aphone.GUI.Frosted.SyncFactionTheme()
end

hook.Run("APhone_ChangedBackground")
APhone.RefreshBadges()
end

local function resetCharacterCache()
cache.mail = {}
cache.leaves_mine = {}
cache.leaves_team = {}
cache.bulletins = {}
cache.alerts = {}
cache.schedule = {}
cache.recipients = {}
cache.canCommand = nil

badges.mail = 0
badges.alerts = 0
badges.latestAlertId = 0
badges.latestBulletinId = 0
badges.pendingLeaves = 0
queuedFetchMask = 0
queuedSyncBadges = false
queueScheduled = false
timer.Remove(QUEUE_TIMER)
clearTable(queuedActions)
clearTable(lastNetSend)
clearTable(pendingSectionCallbacks)
clearTable(pendingActionCallbacks)
end

hook.Add("Paradox_ReceiveVar", "ParadoxMRP:APhoneFactionSync", function(name, _, ent)
if ent ~= LocalPlayer() then return end

if name == "Player:charID" then
resetCharacterCache()
timer.Simple(0, syncFactionState)
elseif name == "CharacterPublic:faction" or name == "CharacterPrivate:faction" then
timer.Simple(0, syncFactionState)
end
end)

hook.Add("InitPostEntity", "ParadoxMRP:APhoneInit", function()
timer.Simple(1, syncFactionState)
end)

concommand.Add("aphone", function(_, _, args)
local ply = LocalPlayer()

if not IsValid(ply) then return end

local mode = args[1] and string.lower(args[1]) or nil

if mode == "portrait" or mode == "landscape" or mode == "flat" then
if aphone and aphone.GUI and aphone.GUI.SetOrientation then
aphone.GUI.SetOrientation(mode)
end

return
end

if mode == "2d" then
if aphone and aphone.ChangeParameters then
aphone:ChangeParameters("Core", "2D", not aphone:Is2D())
end

return
end

local wep = ply:GetWeapon("aphone")

if IsValid(wep) then
input.SelectWeapon(wep)
elseif ParadoxMRP.Toast then
ParadoxMRP.Toast("Vous ne portez pas de téléphone militaire.", "warning", 4, "APhone")
else
chat.AddText(APhone.GetThemeColors().accent, "[APhone] ", color_white,
"Vous ne portez pas de téléphone militaire.")
end
end)

