-- oink.industries
-- lua source: @militaryrp/gamemode/modules/properties/cl_admin.lua


local P = Paradox.Properties

if not P then return end

local MRP, UI = ParadoxMRP, Paradox.UI
local M, C, R = MRP.UI, UI.Theme.colors, UI.Renderer
local DP = MRP.DoorProtection
local DPAction = DP.Action

MRP.DoorAdmin = MRP.DoorAdmin or {}
local DA = MRP.DoorAdmin

local PROP_SEARCH_TIMER = "ParadoxMRP:DoorAdminPropSearch"
local JOB_SEARCH_TIMER = "ParadoxMRP:DoorAdminJobSearch"
local FREE_SEARCH_TIMER = "ParadoxMRP:DoorAdminFreeSearch"

local SYNC_POLL_INTERVAL = 0.3
local PREVIEW_SCAN_INTERVAL = 0.1
local DOOR_CACHE_REFRESH_INTERVAL = 1.0
local SAVE_TIMEOUT = 4.0
local EDIT_COOLDOWN = 0.5
local MAX_PRICE = 2000000000
local WIRE_DIST_SQR = 2500 * 2500
local WIRE_EXPAND = 0.6

local adminGlassOpts = {radius = 4, color = C.window, root = true}
local previewMins, previewMaxs = Vector(), Vector()
local goldMins, goldMaxs = Vector(), Vector()
local doorEntityCache = {}
local nextDoorCacheRefresh = 0

local overlay
local openManager
local rebuildActiveView

local state = {
tab = "properties",
selectedPropID = nil,
selectedFreeDoor = nil,
propSearch = "",
propFilter = "all",
jobSearch = "",
freeSearch = "",
collapsedFactions = {},
draft = nil,
dirty = false,
confirmDelete = false,
pendingNav = nil,
savePending = false,
saveKind = nil,
savePendingUntil = 0,
knownIDsBeforeSave = nil,
savedPropSignature = nil,
statusText = "",
statusKind = "muted",
focusDoorMapID = nil,
compactShowEditor = false,
lastSignature = "",
nextSyncPoll = 0,
feedbackText = nil,
feedbackUntil = 0,
}

local hudCacheStage, hudCacheCount, hudCacheFeedback, hudCacheScale
local hudBadgeText, hudBadgeW, hudInstructionText, hudRightText
local hudHoverMapID, hudHoverText, hudHoverColor
local nextPreviewScan = 0
local previewDoorCount = 0

local function canManage()
return DP ~= nil and DP.CanManage(LocalPlayer())
end

local function doorCountLabel(count)
return count == 1 and "1 porte" or (count .. " portes")
end

local function computePropertySignature(def)
if not istable(def) then return "" end

local doors = {}

if istable(def.doors) then
for i = 1, #def.doors do
doors[i] = tostring(def.doors[i])
end

table.sort(doors)
end

local jobs = {}

if istable(def.jobs) then
for i = 1, #def.jobs do
jobs[i] = tostring(def.jobs[i])
end

table.sort(jobs)
end

return (def.id or 0) .. ":" .. (def.name or "") .. ":" .. (def.price or 0)
.. ":d[" .. table.concat(doors, ",") .. "]:j[" .. table.concat(jobs, ",") .. "]"
end

local function computeDefinitionsSignature()
local parts = {}
local count = 0

for _, def in pairs(P.Definitions) do
count = count + 1
parts[count] = computePropertySignature(def)
end

table.sort(parts)

return count .. "|" .. table.concat(parts, ";")
end

local function clearDoorEntityCache()
for mapID in pairs(doorEntityCache) do
doorEntityCache[mapID] = nil
end
end

local function rebuildDoorEntityCache()
clearDoorEntityCache()

for _, ent in ents.Iterator() do
if ent.isDoor and ent:isDoor() then
local mapID = ent:MapCreationID()

if mapID >= 0 then
doorEntityCache[mapID] = ent
end
end
end

nextDoorCacheRefresh = CurTime() + DOOR_CACHE_REFRESH_INTERVAL
end

local function computeTopSummary()
local propCount = 0
local propDoorCount = 0
local freeOverrideCount = 0
local explicitReinforced = 0

for _, def in pairs(P.Definitions) do
propCount = propCount + 1
propDoorCount = propDoorCount + (istable(def.doors) and #def.doors or 0)
end

for mapID, reinforced in pairs(DP.Overrides) do
if reinforced == true then
explicitReinforced = explicitReinforced + 1
end

if not P.Doors[mapID] then
freeOverrideCount = freeOverrideCount + 1
end
end

local propLabel = propCount == 1 and "1 propriété" or (propCount .. " propriétés")
local doorLabel = doorCountLabel(propDoorCount)
local reinfLabel = explicitReinforced == 1 and "1 renforcée" or (explicitReinforced .. " renforcées")

return propLabel .. " · " .. doorLabel .. " · " .. reinfLabel, freeOverrideCount
end

local function newEmptyDraft()
return {
id = 0,
name = "",
mode = "buyable",
price = 1000,
jobs = {},
doors = {},
doorSet = {},
stage = nil,
first = nil,
focusNameOnReturn = false,
pendingBatchTFA = nil,
}
end

local function draftFromDefinition(def)
local draft = newEmptyDraft()

if not istable(def) then return draft end

draft.id = def.id or 0
draft.name = def.name or ""
draft.mode = DP.IsJobProperty(def) and "jobs" or "buyable"
draft.price = math.max(1, math.floor(tonumber(def.price) or 1000))

if istable(def.jobs) then
for i = 1, #def.jobs do
draft.jobs[def.jobs[i]] = true
end
end

if istable(def.doors) then
for i = 1, #def.doors do
local mapID = def.doors[i]

if isnumber(mapID) and not draft.doorSet[mapID] then
draft.doorSet[mapID] = true
draft.doors[#draft.doors + 1] = mapID
end
end
end

return draft
end

local function removeOverlay()
timer.Remove(PROP_SEARCH_TIMER)
timer.Remove(JOB_SEARCH_TIMER)
timer.Remove(FREE_SEARCH_TIMER)

if IsValid(overlay) then
overlay:Remove()
end

overlay = nil
end

local function clearAllTimersAndState()
removeOverlay()
clearDoorEntityCache()
state.draft = nil
state.dirty = false
state.confirmDelete = false
state.pendingNav = nil
state.savePending = false
state.saveKind = nil
state.savedPropSignature = nil
state.feedbackText = nil
state.focusDoorMapID = nil
end

local function buildDraftPayload(draft)
local name = string.Trim(draft.name or "")

if name == "" then
return nil, "Nom requis"
end

if #draft.doors == 0 then
return nil, "Ajoutez au moins une porte"
end

local cleanDoors = {}

for i = 1, #draft.doors do
local mapID = draft.doors[i]
local ownerDef = P.Doors[mapID]

if ownerDef and ownerDef.id ~= draft.id then
return nil, "Porte #" .. mapID .. " déjà affectée"
end

cleanDoors[i] = mapID
end

local cleanJobs = {}
local cleanPrice = 0

if draft.mode == "jobs" then
for jobID, selected in pairs(draft.jobs) do
if selected and Paradox.Jobs[jobID] then
cleanJobs[#cleanJobs + 1] = jobID
end
end

table.sort(cleanJobs)

if #cleanJobs == 0 then
return nil, "Sélectionnez au moins un métier"
end
else
cleanPrice = math.floor(tonumber(draft.price) or 0)

if cleanPrice < 1 or cleanPrice > MAX_PRICE then
return nil, "Prix invalide (1 à 2 000 000 000)"
end
end

return {
id = draft.id,
name = name,
price = cleanPrice,
doors = cleanDoors,
jobs = cleanJobs,
}, nil
end

local function doorsMatchSaved(draft)
if not draft or draft.id <= 0 then return false end

local saved = P.Definitions[draft.id]

if not saved or not istable(saved.doors) or #saved.doors ~= #draft.doors then
return false
end

for i = 1, #saved.doors do
if not draft.doorSet[saved.doors[i]] then return false end
end

return true
end

local function sendPropertyEdit(removing, payload)
if not canManage() then return false, "Permission refusée." end

if not Paradox.Cooldown("Paradox:PropertyEdit", LocalPlayer(), EDIT_COOLDOWN) then
return false, "Patientez un instant…"
end

local known = {}

for id in pairs(P.Definitions) do
known[id] = true
end

state.knownIDsBeforeSave = known
state.savedPropSignature = (not removing and payload.id > 0)
and computePropertySignature(P.Definitions[payload.id]) or nil
state.savePending = true
state.saveKind = removing and "delete" or (payload.id == 0 and "create" or "update")
state.savePendingUntil = CurTime() + SAVE_TIMEOUT
state.statusText = removing and "Suppression…" or "Enregistrement…"
state.statusKind = "muted"

net.Start("Paradox:PropertyEdit")
net.WriteBool(removing)
net.WriteUInt(payload.id, 32)

if not removing then
P.WriteDefinition(payload)
end

net.SendToServer()

return true, nil
end

local function applyPendingBatchTFA(propID, batchMode)
if not propID or propID <= 0 or not batchMode then return end

if batchMode == "reinforced" then
DP.RequestByID(DPAction.SetPropertyByID, propID, true)
elseif batchMode == "breachable" then
DP.RequestByID(DPAction.SetPropertyByID, propID, false)
elseif batchMode == "default" then
DP.RequestByID(DPAction.ClearPropertyByID, propID, false)
end
end

local function saveCurrentDraft()
local draft = state.draft

if not draft then return false end

local payload, err = buildDraftPayload(draft)

if not payload then
state.statusText = err
state.statusKind = "danger"

return false
end

local existingDef = payload.id > 0 and P.Definitions[payload.id] or nil

if existingDef and computePropertySignature(payload) == computePropertySignature(existingDef) then
local batchMode = draft.pendingBatchTFA
draft.pendingBatchTFA = nil
state.dirty = false
state.confirmDelete = false
state.statusText = "Aucune modification"
state.statusKind = "muted"

if batchMode ~= nil then
applyPendingBatchTFA(payload.id, batchMode)
end

local nextNav = state.pendingNav
state.pendingNav = nil

if nextNav then nextNav() end

return true
end

local ok, sendErr = sendPropertyEdit(false, payload)

if not ok then
state.statusText = sendErr
state.statusKind = "danger"
end

return ok
end

local function resolveSavedProperty()
local draft = state.draft

if not draft then return false end

if state.saveKind == "delete" then
if P.Definitions[draft.id] then return false end

state.savePending = false
state.saveKind = nil
state.savedPropSignature = nil
state.draft = nil
state.selectedPropID = nil
state.dirty = false
state.confirmDelete = false
state.statusText = "Propriété supprimée"
state.statusKind = "success"

return true
end

local targetDef

if state.saveKind == "create" then
local bestID = 0
local known = state.knownIDsBeforeSave or {}

for id, def in pairs(P.Definitions) do
if not known[id] and id > bestID then
bestID = id
targetDef = def
end
end
else
targetDef = P.Definitions[draft.id]

if not targetDef or computePropertySignature(targetDef) == state.savedPropSignature then
return false
end
end

if not targetDef then return false end

local batchToApply = draft.pendingBatchTFA
state.savePending = false
state.saveKind = nil
state.savedPropSignature = nil
state.selectedPropID = targetDef.id
state.draft = draftFromDefinition(targetDef)
state.dirty = false
state.confirmDelete = false
state.statusText = "Enregistré"
state.statusKind = "success"

if batchToApply then
applyPendingBatchTFA(targetDef.id, batchToApply)
end

local nextNav = state.pendingNav
state.pendingNav = nil

if nextNav then
nextNav()
end

return true
end

local function buildFactionJobGroups()
local byKey = {}
local keys = {}

for jobID, job in pairs(Paradox.Jobs or {}) do
local rawFac = isstring(job.faction) and job.faction ~= "" and job.faction or "_other"
local group = byKey[rawFac]

if not group then
local facDef = rawFac ~= "_other" and MRP.GetFaction(rawFac) or nil
group = {
id = rawFac,
label = facDef and facDef.country or (rawFac == "_other" and "Autres" or rawFac),
order = rawFac == "_other" and 1 or 0,
jobs = {},
}
byKey[rawFac] = group
keys[#keys + 1] = group
end

local displayName = isstring(job.name) and job.name or jobID
group.jobs[#group.jobs + 1] = {
id = jobID,
name = displayName,
lowerName = string.lower(displayName),
}
end

table.sort(keys, function(a, b)
if a.order ~= b.order then return a.order < b.order end

return string.lower(a.label) < string.lower(b.label)
end)

for i = 1, #keys do
table.sort(keys[i].jobs, function(a, b)
if a.lowerName ~= b.lowerName then return a.lowerName < b.lowerName end

return a.id < b.id
end)
end

return keys
end

local function collectFilteredProperties()
local needle = string.lower(string.Trim(state.propSearch or ""))
local filter = state.propFilter
local list = {}

for _, def in pairs(P.Definitions) do
local isJob = DP.IsJobProperty(def)
local protCount, totalCount = DP.GetPropertyProtectionStats(def)
local passFilter = filter == "all"
or (filter == "jobs" and isJob)
or (filter == "buyable" and not isJob)
or (filter == "reinforced" and protCount > 0)

if passFilter then
local name = def.name or ("#" .. (def.id or 0))

if needle == "" or string.find(string.lower(name), needle, 1, true) ~= nil then
list[#list + 1] = {
def = def,
name = name,
lowerName = string.lower(name),
isJob = isJob,
protCount = protCount,
totalCount = totalCount,
}
end
end
end

table.sort(list, function(a, b)
if a.lowerName ~= b.lowerName then return a.lowerName < b.lowerName end

return (a.def.id or 0) < (b.def.id or 0)
end)

return list
end

local function collectFreeOverriddenDoors()
local needle = string.Trim(state.freeSearch or "")
local list = {}

for mapID, reinforced in pairs(DP.Overrides) do
if not P.Doors[mapID] then
local idStr = tostring(mapID)

if needle == "" or string.find(idStr, needle, 1, true) ~= nil then
list[#list + 1] = {
mapID = mapID,
idStr = idStr,
reinforced = reinforced == true,
}
end
end
end

table.sort(list, function(a, b)
return a.mapID < b.mapID
end)

return list
end

local function enter3DMode(stage)
if not canManage() then return end

if not state.draft then
state.draft = newEmptyDraft()
end

state.draft.stage = stage
state.draft.first = nil
state.feedbackText = nil
state.feedbackUntil = 0
hudCacheStage = nil
rebuildDoorEntityCache()
removeOverlay()
end

local function buildTopBar(win, u, guardUnsaved, summaryText, freeCount)
local bar = vgui.Create("DPanel", win)
bar:Dock(TOP)
bar:SetTall(u(112))
bar:DockPadding(u(24), u(8), u(24), 0)
bar.Paint = function(_, w, h)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

local row1 = vgui.Create("DPanel", bar)
row1:Dock(TOP)
row1:SetTall(u(52))
row1.Paint = function() end

local closeBtn = M.LayoutButton(row1)
closeBtn:Dock(RIGHT)
closeBtn:SetSize(u(40), u(40))
closeBtn:DockMargin(u(14), u(6), 0, u(6))
closeBtn:SetText("")
closeBtn.paradoxVariant = "icon"
closeBtn.paradoxIcon = "close"
closeBtn.DoClick = function()
guardUnsaved(function()
clearAllTimersAndState()
end)
end

local titleSummary = vgui.Create("DPanel", row1)
titleSummary:Dock(FILL)
local curSummary = summaryText
titleSummary.Paint = function(_, w, h)
M.DrawText("GESTIONNAIRE DES PORTES", "heading", 0, h * 0.5, C.text, 0, 1)
M.DrawText(curSummary, "meta", w, h * 0.5, C.muted, 2, 1)
end

local row2 = vgui.Create("DPanel", bar)
row2:Dock(TOP)
row2:SetTall(u(48))
row2:DockMargin(0, u(4), 0, 0)
row2.Paint = function() end

local newBtn = M.LayoutButton(row2)
newBtn:Dock(RIGHT)
newBtn:SetWide(u(308))
newBtn:DockMargin(u(12), u(4), 0, u(4))
newBtn:SetFont(M.Font("section"))
newBtn:SetText("+ NOUVELLE PROPRIÉTÉ (ZONE 3D)")
newBtn.paradoxVariant = "secondary"
newBtn.DoClick = function()
guardUnsaved(function()
state.tab = "properties"
state.selectedPropID = nil
state.draft = newEmptyDraft()
state.draft.focusNameOnReturn = true
state.dirty = true
state.confirmDelete = false
state.statusText = ""
state.compactShowEditor = true
enter3DMode("first")
end)
end

local tabsWrap = vgui.Create("DPanel", row2)
tabsWrap:Dock(FILL)
tabsWrap.Paint = function() end

local function makeTab(id, label)
local tabBtn = vgui.Create("DButton", tabsWrap)
tabBtn:Dock(LEFT)
tabBtn:DockMargin(0, 0, u(8), 0)
tabBtn:SetText("")
tabBtn:SetCursor("hand")

local curLabel = label
local tabW = M.TextWidth(curLabel, "section") + u(28)
tabBtn:SetWide(tabW)

tabBtn.Paint = function(self, w, h)
local active = state.tab == id
local ink = active and C.text or (self:IsHovered() and C.goldHover or C.muted)

if active then
R.Rect(0, h - u(3), w, u(3), 0, C.gold)
end

M.DrawText(curLabel, "section", w * 0.5, h * 0.5, ink, 1, 1)
end

tabBtn.DoClick = function()
if state.tab == id then return end

guardUnsaved(function()
state.tab = id
state.confirmDelete = false
rebuildActiveView()
end)
end

return tabBtn, function(newText)
curLabel = newText
tabBtn:SetWide(M.TextWidth(curLabel, "section") + u(28))
end
end

makeTab("properties", "PROPRIÉTÉS")
local freeTabLabel = freeCount > 0
and ("PORTES LIBRES RENFORCÉES (" .. freeCount .. ")")
or "PORTES LIBRES RENFORCÉES"
local _, setFreeTabText = makeTab("free", freeTabLabel)

return function()
local nextSummary, nextFree = computeTopSummary()
curSummary = nextSummary
setFreeTabText(nextFree > 0
and ("PORTES LIBRES RENFORCÉES (" .. nextFree .. ")")
or "PORTES LIBRES RENFORCÉES")
end
end

local function buildUnsavedBanner(parent, u, onSave, onDiscard, onCancel)
local banner = vgui.Create("DPanel", parent)
banner:Dock(TOP)
banner:SetTall(u(54))
banner:DockPadding(u(20), u(8), u(20), u(8))
banner:SetVisible(false)
banner.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.selected)
R.Rect(0, h - 1, w, 1, 0, C.gold)
end

local cancelBtn = M.LayoutButton(banner)
cancelBtn:Dock(RIGHT)
cancelBtn:SetWide(u(108))
cancelBtn:DockMargin(u(8), 0, 0, 0)
cancelBtn:SetFont(M.Font("section"))
cancelBtn:SetText("ANNULER")
cancelBtn.paradoxVariant = "ghost"
cancelBtn.DoClick = onCancel

local discardBtn = M.LayoutButton(banner)
discardBtn:Dock(RIGHT)
discardBtn:SetWide(u(132))
discardBtn:DockMargin(u(8), 0, 0, 0)
discardBtn:SetFont(M.Font("section"))
discardBtn:SetText("ABANDONNER")
discardBtn.paradoxVariant = "danger"
discardBtn.DoClick = onDiscard

local saveBtn = M.LayoutButton(banner)
saveBtn:Dock(RIGHT)
saveBtn:SetWide(u(144))
saveBtn:DockMargin(u(8), 0, 0, 0)
saveBtn:SetFont(M.Font("section"))
saveBtn:SetText("ENREGISTRER")
saveBtn.paradoxVariant = "primary"
saveBtn.DoClick = onSave

local unsavedRaw = "Modifications non enregistrées — choisissez une action."
local unsavedFitted = unsavedRaw
local msg = vgui.Create("DPanel", banner)
msg:Dock(FILL)
msg.PerformLayout = function(_, w)
unsavedFitted = M.FitText(unsavedRaw, M.Font("body"), math.max(u(48), w - u(8)))
end

msg.Paint = function(_, _, h)
M.DrawText(unsavedFitted, "body", 0, h * 0.5, C.text, 0, 1)
end

return banner
end

local function buildPropertyCard(canvas, item, u, onSelect)
local def = item.def
local isSelected = state.draft and state.draft.id == def.id
local radius = u(2)
local iconSize = u(16)
local subtitleLeft = item.isJob and "Métiers" or MRP.FormatMoney(def.price, LocalPlayer())
local subtitleRight = doorCountLabel(item.totalCount)
local hasShield = item.protCount > 0
local isPartial = item.protCount > 0 and item.protCount < item.totalCount
local fractionText = isPartial and (item.protCount .. "/" .. item.totalCount) or nil
local fractionW = fractionText and M.TextWidth(fractionText, "meta") or 0

local card = vgui.Create("DButton", canvas)
card:Dock(TOP)
card:SetTall(u(68))
card:DockMargin(0, 0, 0, u(6))
card:SetText("")
card:SetCursor("hand")

local fittedName = item.name
local padX = u(12)
local rightReserve = hasShield and (iconSize + u(8) + (isPartial and (fractionW + u(6)) or 0)) or 0

card.PerformLayout = function(_, w)
fittedName = M.FitText(item.name, M.Font("body"), math.max(u(48), w - padX * 2 - rightReserve))
end

card.Paint = function(self, w, h)
local hovered = self:IsHovered()

if isSelected then
R.Rect(0, 0, w, h, radius, C.selected)
R.Outline(0, 0, w, h, radius, C.goldLight, 1)
R.Rect(0, 0, u(3), h, 0, C.gold)
elseif hovered then
R.CarbonGradient(0, 0, w, h, radius, C.raised, C.surface, C.line, nil, self)
else
R.Rect(0, 0, w, h, radius, C.surface)
R.Outline(0, 0, w, h, radius, C.border, 1)
end

M.DrawText(fittedName, "body", padX, u(22), C.text, 0, 1)
M.DrawText(subtitleLeft, "meta", padX, h - u(20), C.muted, 0, 1)
M.DrawText(subtitleRight, "meta", w - padX, h - u(20), C.muted, 2, 1)

if hasShield then
local sx = w - padX - iconSize
UI.Icon("shield", sx, u(22) - iconSize * 0.5, iconSize, C.gold)

if fractionText then
M.DrawText(fractionText, "meta", sx - u(6), u(22), C.gold, 2, 1)
end
end
end

card.DoClick = function()
onSelect(def)
end
end

local function buildPropertiesCatalog(parent, width, u, guardUnsaved, onRefreshAll)
local col = vgui.Create("DPanel", parent)
col:Dock(width and LEFT or FILL)

if width then col:SetWide(width) end

col:DockPadding(u(16), u(14), u(16), u(14))
col.Paint = function() end

local searchFrame = UI.TextEntry(col)
searchFrame:Dock(TOP)
searchFrame:SetTall(u(40))
M.StyleSearch(searchFrame, u)
local searchEntry = searchFrame.Entry
searchEntry:SetDrawLanguageID(false)
searchEntry:SetPlaceholderText("Rechercher…")
searchEntry:SetUpdateOnType(true)
searchEntry:SetText(state.propSearch or "")

local filterWrap = vgui.Create("DPanel", col)
filterWrap:Dock(TOP)
filterWrap:SetTall(u(70))
filterWrap:DockMargin(0, u(8), 0, u(10))
filterWrap.Paint = function() end

local populateList
local filterRadius = u(2)

local function makeFilterRow(leftID, leftLabel, rightID, rightLabel, topMargin)
local row = vgui.Create("DPanel", filterWrap)
row:Dock(TOP)
row:SetTall(u(32))

if topMargin > 0 then row:DockMargin(0, topMargin, 0, 0) end

row.Paint = function() end

local function makePill(id, label)
local pill = vgui.Create("DButton", row)
pill:SetText("")
pill:SetCursor("hand")
pill.Paint = function(self, w, h)
local active = state.propFilter == id
local fill = active and C.selected or (self:IsHovered() and C.raised or C.surface)
local edge = active and C.gold or C.border
local ink = active and C.gold or (self:IsHovered() and C.text or C.muted)
R.Rect(0, 0, w, h, filterRadius, fill)
R.Outline(0, 0, w, h, filterRadius, edge, 1)
M.DrawText(label, "section", w * 0.5, h * 0.5, ink, 1, 1)
end

pill.DoClick = function()
if state.propFilter == id then return end

state.propFilter = id
populateList()
end

return pill
end

local leftBtn = makePill(leftID, leftLabel)
local rightBtn = makePill(rightID, rightLabel)
row.PerformLayout = function(_, w, h)
local gap = u(6)
local half = math.floor((w - gap) * 0.5)
leftBtn:SetPos(0, 0)
leftBtn:SetSize(half, h)
rightBtn:SetPos(half + gap, 0)
rightBtn:SetSize(w - half - gap, h)
end
end

makeFilterRow("all", "Toutes", "jobs", "Métiers", 0)
makeFilterRow("buyable", "Achetables", "reinforced", "Renforcées", u(6))

local scroll = UI.Scroll(col)
scroll.paradoxCanvasPadding = 0

populateList = function()
if not IsValid(scroll) then return end

scroll:Clear()
local items = collectFilteredProperties()
local canvas = scroll:GetCanvas()

if #items == 0 then
local emptyLabel = next(P.Definitions) == nil and "Aucune propriété enregistrée" or "Aucun résultat"
local empty = vgui.Create("DPanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(48))
empty.Paint = function(_, _, h)
M.DrawText(emptyLabel, "body", u(8), h * 0.5, C.muted, 0, 1)
end

return
end

for i = 1, #items do
buildPropertyCard(canvas, items[i], u, function(def)
if state.draft and state.draft.id == def.id and not state.compactShowEditor then
state.compactShowEditor = true
onRefreshAll()

return
end

if state.draft and state.draft.id == def.id then return end

guardUnsaved(function()
state.selectedPropID = def.id
state.draft = draftFromDefinition(def)
state.dirty = false
state.confirmDelete = false
state.statusText = ""
state.focusDoorMapID = nil
state.compactShowEditor = true
onRefreshAll()
end)
end)
end
end

searchEntry.OnChange = function(self)
state.propSearch = self:GetValue() or ""
timer.Create(PROP_SEARCH_TIMER, 0.08, 1, function()
if IsValid(scroll) then populateList() end
end)
end

populateList()

return populateList
end

local function buildJobSelector(parent, draft, u, markDirty)
local wrap = vgui.Create("DPanel", parent)
wrap:Dock(TOP)
wrap:SetTall(u(272))
wrap:DockMargin(0, u(10), 0, 0)
wrap.Paint = function() end

local countText = ""
local countCol = C.muted

local function refreshCount()
local n = 0

for jobID, selected in pairs(draft.jobs) do
if selected and Paradox.Jobs[jobID] then n = n + 1 end
end

countText = n == 1 and "1 métier sélectionné" or (n .. " métiers sélectionnés")
countCol = n > 0 and C.gold or C.danger
end

refreshCount()

local head = vgui.Create("DPanel", wrap)
head:Dock(TOP)
head:SetTall(u(24))
head.Paint = function(_, w, h)
M.DrawText("Métiers autorisés", "body", 0, h * 0.5, C.muted, 0, 1)
M.DrawText(countText, "meta", w, h * 0.5, countCol, 2, 1)
end

local searchFrame = UI.TextEntry(wrap)
searchFrame:Dock(TOP)
searchFrame:SetTall(u(38))
searchFrame:DockMargin(0, u(6), 0, u(8))
M.StyleSearch(searchFrame, u)
local searchEntry = searchFrame.Entry
searchEntry:SetDrawLanguageID(false)
searchEntry:SetPlaceholderText("Rechercher un métier…")
searchEntry:SetUpdateOnType(true)
searchEntry:SetText(state.jobSearch or "")

local listHost = vgui.Create("DPanel", wrap)
listHost:Dock(FILL)
local listRadius = u(2)
listHost.Paint = function(_, w, h)
R.Rect(0, 0, w, h, listRadius, C.input)
R.Outline(0, 0, w, h, listRadius, C.border, 1)
end

local scroll = UI.Scroll(listHost)
scroll.paradoxCanvasPadding = 4

local groups = buildFactionJobGroups()
local boxSize = u(20)
local iconSize = u(14)
local populateJobs

local function countGroupSelected(group)
local n = 0

for j = 1, #group.jobs do
if draft.jobs[group.jobs[j].id] then n = n + 1 end
end

return n
end

local function buildJobRow(canvas, jobItem, onGroupToggle)
local row = vgui.Create("DButton", canvas)
row:Dock(TOP)
row:SetTall(u(34))
row:DockMargin(u(10), 0, u(4), u(2))
row:SetText("")
row:SetCursor("hand")

local fitted = jobItem.name
local textX = u(10) + boxSize + u(10)

row.PerformLayout = function(_, w)
fitted = M.FitText(jobItem.name, M.Font("body"), math.max(u(48), w - textX - u(8)))
end

row.Paint = function(self, w, h)
local checked = draft.jobs[jobItem.id] == true
local fill = checked and C.selected or (self:IsHovered() and C.raised or C.transparent)

if fill ~= C.transparent then
R.Rect(0, 0, w, h, listRadius, fill)
end

local by = math.floor((h - boxSize) * 0.5)
R.Rect(u(8), by, boxSize, boxSize, listRadius, checked and C.gold or C.surface)
R.Outline(u(8), by, boxSize, boxSize, listRadius, checked and C.gold or C.line, 1)

if checked then
UI.Icon("check", u(8) + (boxSize - iconSize) * 0.5, by + (boxSize - iconSize) * 0.5,
iconSize, C.onGold)
end

M.DrawText(fitted, "body", textX, h * 0.5, checked and C.text or C.muted, 0, 1)
end

row.DoClick = function()
draft.jobs[jobItem.id] = not draft.jobs[jobItem.id] or nil
refreshCount()
onGroupToggle()
markDirty()
end
end

local function buildFactionGroup(canvas, group, needle)
local matches = {}

for j = 1, #group.jobs do
local jobItem = group.jobs[j]

if needle == "" or string.find(jobItem.lowerName, needle, 1, true) ~= nil then
matches[#matches + 1] = jobItem
end
end

if #matches == 0 then return false end

local collapsed = needle == "" and state.collapsedFactions[group.id] == true
local groupHeader = vgui.Create("DButton", canvas)
groupHeader:Dock(TOP)
groupHeader:SetTall(u(32))
groupHeader:DockMargin(0, u(2), 0, u(2))
groupHeader:SetText("")
groupHeader:SetCursor("hand")

local headerLabel = (collapsed and "▸ " or "▾ ") .. group.label
local totalInGroup = #group.jobs
local groupCountText = ""
local groupCountCol = C.muted

local function syncGroupCount()
local sel = countGroupSelected(group)
groupCountText = sel .. "/" .. totalInGroup
groupCountCol = sel > 0 and C.gold or C.muted
end

syncGroupCount()

groupHeader.Paint = function(self, w, h)
R.Rect(0, 0, w, h, listRadius, self:IsHovered() and C.hover or C.raised)
M.DrawText(headerLabel, "section", u(10), h * 0.5, C.text, 0, 1)
M.DrawText(groupCountText, "meta", w - u(10), h * 0.5, groupCountCol, 2, 1)
end

groupHeader.DoClick = function()
if needle ~= "" then return end

state.collapsedFactions[group.id] = not state.collapsedFactions[group.id] or nil
populateJobs()
end

if not collapsed then
for j = 1, #matches do
buildJobRow(canvas, matches[j], syncGroupCount)
end
end

return true
end

populateJobs = function()
if not IsValid(scroll) then return end

scroll:Clear()
local needle = string.lower(string.Trim(state.jobSearch or ""))
local canvas = scroll:GetCanvas()
local anyShown = false

for i = 1, #groups do
if buildFactionGroup(canvas, groups[i], needle) then
anyShown = true
end
end

if not anyShown then
local empty = vgui.Create("DPanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(36))
empty.Paint = function(_, _, h)
M.DrawText("Aucun métier correspondant", "body", u(10), h * 0.5, C.muted, 0, 1)
end
end
end

searchEntry.OnChange = function(self)
state.jobSearch = self:GetValue() or ""
timer.Create(JOB_SEARCH_TIMER, 0.08, 1, function()
if IsValid(scroll) then populateJobs() end
end)
end

populateJobs()

return wrap
end

local function buildDoorRow(parent, draft, mapID, u, onRemove)
local radius = u(2)
local isFocused = state.focusDoorMapID == mapID
local hasConflict = false

local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(u(46))
row:DockMargin(0, 0, 0, u(4))
row:DockPadding(u(10), u(6), u(6), u(6))

local titleLabel = "Porte #" .. mapID
local subLabel = ""
local subCol = C.muted
local curOverride = DP.Overrides[mapID]

local function syncState()
curOverride = DP.Overrides[mapID]
local conflictDef = P.Doors[mapID]
hasConflict = conflictDef ~= nil and conflictDef.id ~= draft.id

if hasConflict then
subLabel = "Déjà affectée"
subCol = C.danger

return
end

local _, kind = DP.GetDoorEffectiveState(mapID, draft.mode == "jobs")

if kind == "reinforced" then
subLabel, subCol = "Renforcée", C.gold
elseif kind == "breachable" then
subLabel, subCol = "Forçable", C.text
elseif kind == "default_reinforced" then
subLabel, subCol = "Défaut · Renforcée", C.gold
else
subLabel, subCol = "Défaut · Forçable", C.muted
end
end

syncState()

row.Paint = function(_, w, h)
local edge = hasConflict and C.danger or (isFocused and C.gold or C.border)
R.Rect(0, 0, w, h, radius, isFocused and C.selected or C.surface)
R.Outline(0, 0, w, h, radius, edge, 1)
M.DrawText(titleLabel, "body", u(12), h * 0.34, C.text, 0, 1)
M.DrawText(subLabel, "meta", u(12), h * 0.72, subCol, 0, 1)
end

local removeBtn = M.LayoutButton(row)
removeBtn:Dock(RIGHT)
removeBtn:SetWide(u(34))
removeBtn:DockMargin(u(6), 0, 0, 0)
removeBtn:SetText("")
removeBtn.paradoxVariant = "ghost"
removeBtn.paradoxIcon = "close"
removeBtn:SetTooltip("Retirer cette porte du brouillon")
removeBtn.DoClick = function()
onRemove(mapID)
end

local function makeSeg(label, width, matchVal, onClick)
local btn = vgui.Create("DButton", row)
btn:Dock(RIGHT)
btn:SetWide(width)
btn:DockMargin(u(4), 0, 0, 0)
btn:SetText("")
btn:SetCursor("hand")

btn.Paint = function(self, w, h)
local selected = curOverride == matchVal
local fill = selected and (matchVal == true and C.selected or C.raised)
or (self:IsHovered() and C.hover or C.input)
local edge = selected and (matchVal == true and C.gold or C.line) or C.border
local ink = selected and (matchVal == true and C.gold or C.text)
or (self:IsHovered() and C.text or C.muted)
R.Rect(0, 0, w, h, radius, fill)
R.Outline(0, 0, w, h, radius, edge, 1)
M.DrawText(label, "meta", w * 0.5, h * 0.5, ink, 1, 1)
end

btn.DoClick = onClick
end

makeSeg("DÉF.", u(62), nil, function()
DP.RequestByID(DPAction.ClearDoorByID, mapID, false)
end)

makeSeg("FORÇ.", u(72), false, function()
DP.RequestByID(DPAction.SetDoorByID, mapID, false)
end)

makeSeg("RENF.", u(76), true, function()
DP.RequestByID(DPAction.SetDoorByID, mapID, true)
end)

return syncState
end

local function buildPropertiesEditor(parent, u, compactMode, onRefreshCatalog, onRefreshTop, onOpenCatalog)
local col = vgui.Create("DPanel", parent)
col:Dock(FILL)
col:DockPadding(u(20), u(14), u(20), u(14))
col.Paint = function() end

if compactMode then
local backBar = vgui.Create("DPanel", col)
backBar:Dock(TOP)
backBar:SetTall(u(36))
backBar:DockMargin(0, 0, 0, u(10))
backBar.Paint = function() end

local backBtn = M.LayoutButton(backBar)
backBtn:Dock(LEFT)
backBtn:SetWide(u(196))
backBtn:SetFont(M.Font("section"))
backBtn:SetText("← CATALOGUE PROPRIÉTÉS")
backBtn.paradoxVariant = "ghost"
backBtn.DoClick = onOpenCatalog
end

local draft = state.draft

if not draft then
local emptyCard = vgui.Create("DPanel", col)
emptyCard:Dock(FILL)
local radius = u(4)
emptyCard.Paint = function(self, w, h)
R.CarbonGradient(0, 0, w, h, radius, C.raised, C.surface, C.border, nil, self)
M.DrawText("Sélectionnez une propriété dans la liste", "heading", w * 0.5, h * 0.45, C.text, 1, 1)
M.DrawText("ou cliquez sur « + NOUVELLE PROPRIÉTÉ (ZONE 3D) » pour en créer une.",
"body", w * 0.5, h * 0.53, C.muted, 1, 1)
end

return function() end, function() end
end

local footer = vgui.Create("DPanel", col)
footer:Dock(BOTTOM)
footer:SetTall(u(66))
footer:DockMargin(0, u(10), 0, 0)
footer:DockPadding(0, u(12), 0, 0)
footer.Paint = function(_, w)
R.Rect(0, 0, w, 1, 0, C.line)
end

local normalFooter = vgui.Create("DPanel", footer)
normalFooter:Dock(FILL)
normalFooter.Paint = function() end

local deleteFooter = vgui.Create("DPanel", footer)
deleteFooter:Dock(FILL)
deleteFooter:SetVisible(state.confirmDelete == true)
normalFooter:SetVisible(not state.confirmDelete)
deleteFooter.Paint = function() end

local deleteBtn
local saveBtn
local nameEntry
local priceWang
local statusPanel
local statusLabel = state.statusText
local fittedStatus = statusLabel
local statusColor = C[state.statusKind] or C.muted

local function syncStatusFit()
if not IsValid(statusPanel) then
fittedStatus = statusLabel

return
end

local availW = statusPanel:GetWide()
fittedStatus = availW > 0 and M.FitText(statusLabel, M.Font("body"), availW) or statusLabel
end

local function refreshFooter()
local payload, err = buildDraftPayload(draft)

if IsValid(nameEntry) then
nameEntry.paradoxError = string.Trim(draft.name or "") == ""
end

if IsValid(priceWang) then
local curPrice = math.floor(tonumber(draft.price) or 0)
priceWang.paradoxError = draft.mode == "buyable" and (curPrice < 1 or curPrice > MAX_PRICE)
end

if state.savePending then
statusLabel = state.statusText
statusColor = C.muted
elseif err then
statusLabel = err
statusColor = C.danger
elseif state.dirty then
statusLabel = "Modifications non enregistrées"
statusColor = C.gold
elseif state.statusText ~= "" then
statusLabel = state.statusText
statusColor = C[state.statusKind] or C.muted
else
statusLabel = ""
statusColor = C.muted
end

syncStatusFit()

if IsValid(saveBtn) then
saveBtn:SetEnabled(not state.savePending and state.dirty and payload ~= nil)
saveBtn:SetText(state.savePending and "EN COURS…" or "ENREGISTRER")
end

if IsValid(deleteBtn) then
deleteBtn:SetVisible(draft.id > 0)
deleteBtn:SetEnabled(not state.savePending)
end
end

local function triggerSave()
local ok = saveCurrentDraft()
refreshFooter()

return ok
end

local delPromptText = ""
local fittedDelMsg = ""
local delMsg

local function syncDeletePrompt()
local display = string.Trim(draft.name or "")
delPromptText = "Supprimer « " .. (display ~= "" and display or ("#" .. draft.id))
.. " » (" .. doorCountLabel(#draft.doors) .. ") ?"

if IsValid(delMsg) then
fittedDelMsg = M.FitText(delPromptText, M.Font("body"), math.max(u(60), delMsg:GetWide() - u(8)))
else
fittedDelMsg = delPromptText
end
end

deleteBtn = M.LayoutButton(normalFooter)
deleteBtn:Dock(LEFT)
deleteBtn:SetWide(u(168))
deleteBtn:SetFont(M.Font("section"))
deleteBtn:SetText("SUPPRIMER")
deleteBtn.paradoxVariant = "danger"
deleteBtn.DoClick = function()
state.confirmDelete = true
syncDeletePrompt()
normalFooter:SetVisible(false)
deleteFooter:SetVisible(true)
end

saveBtn = M.LayoutButton(normalFooter)
saveBtn:Dock(RIGHT)
saveBtn:SetWide(u(200))
saveBtn:SetFont(M.Font("section"))
saveBtn:SetText("ENREGISTRER")
saveBtn.paradoxVariant = "primary"
saveBtn.DoClick = triggerSave

statusPanel = vgui.Create("DPanel", normalFooter)
statusPanel:Dock(FILL)
statusPanel:DockMargin(u(12), 0, u(12), 0)
statusPanel.PerformLayout = function()
syncStatusFit()
end

statusPanel.Paint = function(_, w, h)
M.DrawText(fittedStatus, "body", w * 0.5, h * 0.5, statusColor, 1, 1)
end

local cancelDelBtn = M.LayoutButton(deleteFooter)
cancelDelBtn:Dock(RIGHT)
cancelDelBtn:SetWide(u(108))
cancelDelBtn:DockMargin(u(8), 0, 0, 0)
cancelDelBtn:SetFont(M.Font("section"))
cancelDelBtn:SetText("ANNULER")
cancelDelBtn.paradoxVariant = "ghost"
cancelDelBtn.DoClick = function()
state.confirmDelete = false
deleteFooter:SetVisible(false)
normalFooter:SetVisible(true)
end

local confirmDelBtn = M.LayoutButton(deleteFooter)
confirmDelBtn:Dock(RIGHT)
confirmDelBtn:SetWide(u(220))
confirmDelBtn:DockMargin(u(8), 0, 0, 0)
confirmDelBtn:SetFont(M.Font("section"))
confirmDelBtn:SetText("CONFIRMER SUPPRESSION")
confirmDelBtn.paradoxVariant = "danger"
confirmDelBtn.DoClick = function()
local ok, sendErr = sendPropertyEdit(true, {id = draft.id})

if not ok then
state.statusText = sendErr
state.statusKind = "danger"
end

state.confirmDelete = false
deleteFooter:SetVisible(false)
normalFooter:SetVisible(true)
refreshFooter()
end

delMsg = vgui.Create("DPanel", deleteFooter)
delMsg:Dock(FILL)
delMsg.PerformLayout = function(_, w)
fittedDelMsg = M.FitText(delPromptText, M.Font("body"), math.max(u(60), w - u(8)))
end

delMsg.Paint = function(_, _, h)
M.DrawText(fittedDelMsg, "body", 0, h * 0.5, C.danger, 0, 1)
end

syncDeletePrompt()

local function markDirty()
state.dirty = true
state.statusText = ""
refreshFooter()
end

local scroll = UI.Scroll(col)
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
local cardRadius = u(4)


local idCard = vgui.Create("DPanel", canvas)
idCard:Dock(TOP)
idCard:DockPadding(u(16), u(12), u(16), u(14))
idCard.Paint = function(self, w, h)
R.CarbonGradient(0, 0, w, h, cardRadius, C.raised, C.surface, C.border, nil, self)
end

local idTitle = vgui.Create("DPanel", idCard)
idTitle:Dock(TOP)
idTitle:SetTall(u(26))
idTitle.Paint = function(_, _, h)
M.DrawText("IDENTITÉ & RÉGIME", "section", 0, h * 0.5, C.gold, 0, 1)
end

local nameFrame = UI.TextEntry(idCard)
nameFrame:Dock(TOP)
nameFrame:SetTall(u(42))
nameFrame:DockMargin(0, u(8), 0, u(10))
nameEntry = nameFrame.Entry
nameEntry:SetDrawLanguageID(false)
nameEntry:SetFont(M.Font("text18"))
nameEntry:SetPlaceholderText("Nom de la propriété / du service")
nameEntry:SetUpdateOnType(true)
nameEntry:SetText(draft.name)
nameEntry.OnChange = function(self)
draft.name = self:GetValue() or ""
markDirty()
end

if draft.focusNameOnReturn then
draft.focusNameOnReturn = false
timer.Simple(0, function()
if IsValid(nameEntry) then nameEntry:RequestFocus() end
end)
end

local modeRow = vgui.Create("DPanel", idCard)
modeRow:Dock(TOP)
modeRow:SetTall(u(40))
modeRow.Paint = function() end

local buyableSub
local jobsSub
local refreshDoorStates
local syncIdCardHeight

local function makeModeBtn(modeID, label)
local btn = vgui.Create("DButton", modeRow)
btn:SetText("")
btn:SetCursor("hand")
local radius = u(2)

btn.Paint = function(self, w, h)
local active = draft.mode == modeID
local fill = active and C.selected or (self:IsHovered() and C.hover or C.input)
local edge = active and C.gold or C.border
local ink = active and C.gold or (self:IsHovered() and C.text or C.muted)
R.Rect(0, 0, w, h, radius, fill)
R.Outline(0, 0, w, h, radius, edge, 1)
M.DrawText(label, "section", w * 0.5, h * 0.5, ink, 1, 1)
end

btn.DoClick = function()
if draft.mode == modeID then return end

draft.mode = modeID
buyableSub:SetVisible(modeID == "buyable")
jobsSub:SetVisible(modeID == "jobs")
syncIdCardHeight()
markDirty()

if refreshDoorStates then refreshDoorStates() end
end

return btn
end

local buyModeBtn = makeModeBtn("buyable", "ACHETABLE")
local jobModeBtn = makeModeBtn("jobs", "RÉSERVÉE MÉTIERS")
modeRow.PerformLayout = function(_, w, h)
local gap = u(8)
local half = math.floor((w - gap) * 0.5)
buyModeBtn:SetPos(0, 0)
buyModeBtn:SetSize(half, h)
jobModeBtn:SetPos(half + gap, 0)
jobModeBtn:SetSize(w - half - gap, h)
end

buyableSub = vgui.Create("DPanel", idCard)
buyableSub:Dock(TOP)
buyableSub:SetTall(u(74))
buyableSub:DockMargin(0, u(10), 0, 0)
buyableSub:SetVisible(draft.mode == "buyable")
buyableSub.Paint = function() end

local pricePrompt = "Prix d'achat (" .. MRP.GetCurrency(LocalPlayer()) .. ")"
local priceLabel = vgui.Create("DPanel", buyableSub)
priceLabel:Dock(TOP)
priceLabel:SetTall(u(24))
priceLabel.Paint = function(_, _, h)
M.DrawText(pricePrompt, "body", 0, h * 0.5, C.muted, 0, 1)
end

priceWang = UI.Create("DNumberWang", buyableSub)
priceWang.paradoxDirect = false
priceWang:Dock(TOP)
priceWang:SetTall(u(42))
priceWang:DockMargin(0, u(6), 0, 0)
priceWang:SetDrawLanguageID(false)
priceWang:SetUpdateOnType(true)
priceWang:SetFont(M.Font("data"))
priceWang:SetMinMax(1, MAX_PRICE)
priceWang:SetDecimals(0)
priceWang:SetValue(math.max(1, draft.price))
priceWang.OnValueChanged = function(_, value)
draft.price = math.floor(tonumber(value) or 0)
markDirty()
end

priceWang.OnChange = function(self)
draft.price = math.floor(tonumber(self:GetValue()) or 0)
markDirty()
end

jobsSub = buildJobSelector(idCard, draft, u, markDirty)
jobsSub:SetVisible(draft.mode == "jobs")

syncIdCardHeight = function()
local subH = draft.mode == "jobs" and u(282) or u(84)
idCard:SetTall(u(26) + u(42) + u(40) + u(44) + subH)
end

syncIdCardHeight()


local doorsCard = vgui.Create("DPanel", canvas)
doorsCard:Dock(TOP)
doorsCard:DockMargin(0, u(12), 0, 0)
doorsCard:DockPadding(u(16), u(12), u(16), u(14))
doorsCard.Paint = function(self, w, h)
R.CarbonGradient(0, 0, w, h, cardRadius, C.raised, C.surface, C.border, nil, self)
end

local doorsHead = vgui.Create("DPanel", doorsCard)
doorsHead:Dock(TOP)
doorsHead:SetTall(u(26))
local doorCountText = doorCountLabel(#draft.doors)
doorsHead.Paint = function(_, w, h)
M.DrawText("PORTES & PROTECTION TFA", "section", 0, h * 0.5, C.gold, 0, 1)
M.DrawText(doorCountText, "meta", w, h * 0.5, C.muted, 2, 1)
end

local terrainRow = vgui.Create("DPanel", doorsCard)
terrainRow:Dock(TOP)
terrainRow:SetTall(u(40))
terrainRow:DockMargin(0, u(8), 0, 0)
terrainRow.Paint = function() end

local zoneBtn = M.LayoutButton(terrainRow)
zoneBtn:SetFont(M.Font("section"))
zoneBtn:SetText("DESSINER ZONE 3D")
zoneBtn.paradoxVariant = "secondary"
zoneBtn.DoClick = function() enter3DMode("first") end

local pickBtn = M.LayoutButton(terrainRow)
pickBtn:SetFont(M.Font("section"))
pickBtn:SetText("POINTER PORTE (3D)")
pickBtn.paradoxVariant = "secondary"
pickBtn.DoClick = function() enter3DMode("door") end

terrainRow.PerformLayout = function(_, w, h)
local gap = u(10)
local half = math.floor((w - gap) * 0.5)
zoneBtn:SetPos(0, 0)
zoneBtn:SetSize(half, h)
pickBtn:SetPos(half + gap, 0)
pickBtn:SetSize(w - half - gap, h)
end

local batchRow = vgui.Create("DPanel", doorsCard)
batchRow:Dock(TOP)
batchRow:SetTall(u(34))
batchRow:DockMargin(0, u(8), 0, u(10))
batchRow.Paint = function() end

local batchNote = vgui.Create("DPanel", doorsCard)
batchNote:Dock(TOP)
batchNote:SetTall(u(22))
batchNote:DockMargin(0, 0, 0, u(6))
batchNote:SetVisible(draft.pendingBatchTFA ~= nil)
local batchNoteText = "Protection de lot prête — sera appliquée à l'enregistrement."
batchNote.Paint = function(_, _, h)
M.DrawText(batchNoteText, "meta", 0, h * 0.5, C.gold, 0, 1)
end

local doorsListHost = vgui.Create("DPanel", doorsCard)
doorsListHost:Dock(TOP)
doorsListHost.Paint = function() end

local doorRowSyncers = {}
local rebuildDoorsList

local function requestBatchTFA(mode)
if #draft.doors == 0 then return end

if doorsMatchSaved(draft) then
draft.pendingBatchTFA = nil
batchNote:SetVisible(false)
applyPendingBatchTFA(draft.id, mode)

return
end

draft.pendingBatchTFA = mode
batchNote:SetVisible(true)
markDirty()
rebuildDoorsList()
end

local bReinf = M.LayoutButton(batchRow)
bReinf:SetFont(M.Font("meta"))
bReinf:SetText("TOUT RENFORCER")
bReinf.paradoxVariant = "ghost"
bReinf.DoClick = function() requestBatchTFA("reinforced") end

local bBreach = M.LayoutButton(batchRow)
bBreach:SetFont(M.Font("meta"))
bBreach:SetText("TOUT FORÇABLE")
bBreach.paradoxVariant = "ghost"
bBreach.DoClick = function() requestBatchTFA("breachable") end

local bDef = M.LayoutButton(batchRow)
bDef:SetFont(M.Font("meta"))
bDef:SetText("DÉFAUT")
bDef.paradoxVariant = "ghost"
bDef.DoClick = function() requestBatchTFA("default") end

batchRow.PerformLayout = function(_, w, h)
local gap = u(8)
local third = math.floor((w - gap * 2) / 3)
bReinf:SetPos(0, 0)
bReinf:SetSize(third, h)
bBreach:SetPos(third + gap, 0)
bBreach:SetSize(third, h)
bDef:SetPos((third + gap) * 2, 0)
bDef:SetSize(w - (third + gap) * 2, h)
end

local function syncDoorsCardHeight()
local rowsH = math.max(1, #draft.doors) * u(50)
doorsListHost:SetTall(rowsH)
local noteH = batchNote:IsVisible() and u(28) or 0
doorsCard:SetTall(u(26) + u(48) + u(52) + noteH + rowsH + u(28))
end

rebuildDoorsList = function()
if not IsValid(doorsListHost) then return end

doorsListHost:Clear()
doorRowSyncers = {}
doorCountText = doorCountLabel(#draft.doors)

if #draft.doors == 0 then
local empty = vgui.Create("DPanel", doorsListHost)
empty:Dock(TOP)
empty:SetTall(u(46))
empty.Paint = function(_, _, h)
M.DrawText("Aucune porte sélectionnée — utilisez la zone 3D ou le pointeur.",
"body", u(6), h * 0.5, C.muted, 0, 1)
end

syncDoorsCardHeight()

return
end

for i = 1, #draft.doors do
local mapID = draft.doors[i]
doorRowSyncers[#doorRowSyncers + 1] = buildDoorRow(
doorsListHost, draft, mapID, u,
function(targetID)
draft.doorSet[targetID] = nil

for idx = #draft.doors, 1, -1 do
if draft.doors[idx] == targetID then
table.remove(draft.doors, idx)
end
end

markDirty()
rebuildDoorsList()
end
)
end

syncDoorsCardHeight()
end

refreshDoorStates = function()
for i = 1, #doorRowSyncers do
doorRowSyncers[i]()
end

onRefreshCatalog()
onRefreshTop()
end

rebuildDoorsList()
refreshFooter()

return refreshDoorStates, refreshFooter
end

local function buildFreeDoorsTab(body, leftW, compactMode, u, onRefreshTop)
local container = vgui.Create("DPanel", body)
container:Dock(FILL)
container.Paint = function() end

local leftCol = vgui.Create("DPanel", container)
leftCol:Dock(compactMode and TOP or LEFT)

if compactMode then
leftCol:SetTall(u(240))
else
leftCol:SetWide(leftW)
end

leftCol:DockPadding(u(16), u(14), u(16), u(14))
leftCol.Paint = function() end

local searchFrame = UI.TextEntry(leftCol)
searchFrame:Dock(TOP)
searchFrame:SetTall(u(40))
searchFrame:DockMargin(0, 0, 0, u(10))
M.StyleSearch(searchFrame, u)
local searchEntry = searchFrame.Entry
searchEntry:SetDrawLanguageID(false)
searchEntry:SetPlaceholderText("Rechercher #mapID…")
searchEntry:SetUpdateOnType(true)
searchEntry:SetText(state.freeSearch or "")

local scroll = UI.Scroll(leftCol)
scroll.paradoxCanvasPadding = 0

if not compactMode then
local sep = vgui.Create("DPanel", container)
sep:Dock(LEFT)
sep:SetWide(1)
sep.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.line)
end
end

local rightCol = vgui.Create("DPanel", container)
rightCol:Dock(FILL)
rightCol:DockPadding(u(20), u(14), u(20), u(14))
rightCol.Paint = function() end

local populateFree
local rebuildDetail

rebuildDetail = function()
if not IsValid(rightCol) then return end

rightCol:Clear()
local mapID = state.selectedFreeDoor

if not mapID or DP.Overrides[mapID] == nil or P.Doors[mapID] ~= nil then
state.selectedFreeDoor = nil
local empty = vgui.Create("DPanel", rightCol)
empty:Dock(FILL)
local radius = u(4)
empty.Paint = function(self, w, h)
R.CarbonGradient(0, 0, w, h, radius, C.raised, C.surface, C.border, nil, self)
M.DrawText("Sélectionnez une porte libre renforcée", "heading", w * 0.5, h * 0.45, C.text, 1, 1)
M.DrawText("Les overrides TFA hors propriété apparaissent dans la colonne de gauche.",
"body", w * 0.5, h * 0.53, C.muted, 1, 1)
end

return
end

local reinforced = DP.Overrides[mapID] == true
local ent = ents.GetMapCreatedEntity(mapID)
local entPresent = IsValid(ent) and DP.IsDoorEntity(ent)
local titleText = "Porte #" .. mapID
local entStatus = entPresent and "Entité présente sur la carte" or "Entité hors PVS ou absente"
local overrideText = reinforced
and "Override : Renforcée (anti-forçage TFA actif)"
or "Override : Forçable (raid autorisé)"
local overrideCol = reinforced and C.gold or C.text

local card = vgui.Create("DPanel", rightCol)
card:Dock(TOP)
card:SetTall(u(256))
card:DockPadding(u(20), u(16), u(20), u(16))
local radius = u(4)
card.Paint = function(self, w, h)
R.CarbonGradient(0, 0, w, h, radius, C.raised, C.surface, C.border, nil, self)
end

local info = vgui.Create("DPanel", card)
info:Dock(TOP)
info:SetTall(u(96))
info.Paint = function(_, _, h)
M.DrawText(titleText, "heading", 0, u(20), C.text, 0, 1)
M.DrawText(overrideText, "body", 0, u(54), overrideCol, 0, 1)
M.DrawText(entStatus, "meta", 0, h - u(14), C.muted, 0, 1)
end

local actionRow = vgui.Create("DPanel", card)
actionRow:Dock(TOP)
actionRow:SetTall(u(44))
actionRow:DockMargin(0, u(16), 0, 0)
actionRow.Paint = function() end

local toggleBtn = M.LayoutButton(actionRow)
toggleBtn:SetFont(M.Font("section"))
toggleBtn:SetText(reinforced and "BASCULER EN FORÇABLE" or "BASCULER EN RENFORCÉE")
toggleBtn.paradoxVariant = "secondary"
toggleBtn.DoClick = function()
DP.RequestByID(DPAction.SetDoorByID, mapID, not reinforced)
end

local clearBtn = M.LayoutButton(actionRow)
clearBtn:SetFont(M.Font("section"))
clearBtn:SetText("RETIRER OVERRIDE")
clearBtn.paradoxVariant = "danger"
clearBtn.DoClick = function()
DP.RequestByID(DPAction.ClearDoorByID, mapID, false)
end

actionRow.PerformLayout = function(_, w, h)
local gap = u(12)
local half = math.floor((w - gap) * 0.5)
toggleBtn:SetPos(0, 0)
toggleBtn:SetSize(half, h)
clearBtn:SetPos(half + gap, 0)
clearBtn:SetSize(w - half - gap, h)
end

local assignBtn = M.LayoutButton(card)
assignBtn:Dock(TOP)
assignBtn:SetTall(u(40))
assignBtn:DockMargin(0, u(10), 0, 0)
assignBtn:SetFont(M.Font("section"))
assignBtn:SetText("CRÉER UNE PROPRIÉTÉ AVEC CETTE PORTE")
assignBtn.paradoxVariant = "ghost"
assignBtn.DoClick = function()
local draft = newEmptyDraft()
draft.doors[1] = mapID
draft.doorSet[mapID] = true
draft.focusNameOnReturn = true
state.tab = "properties"
state.selectedPropID = nil
state.draft = draft
state.dirty = true
state.confirmDelete = false
state.statusText = ""
state.compactShowEditor = true
rebuildActiveView()
end
end

populateFree = function()
if not IsValid(scroll) then return end

scroll:Clear()
local items = collectFreeOverriddenDoors()
local canvas = scroll:GetCanvas()
local rowRadius = u(2)

if #items == 0 then
local empty = vgui.Create("DPanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(48))
empty.Paint = function(_, _, h)
M.DrawText("Aucune porte libre avec override TFA.", "body", u(8), h * 0.5, C.muted, 0, 1)
end

rebuildDetail()

return
end

if not state.selectedFreeDoor then
state.selectedFreeDoor = items[1].mapID
end

for i = 1, #items do
local entry = items[i]
local row = vgui.Create("DButton", canvas)
row:Dock(TOP)
row:SetTall(u(52))
row:DockMargin(0, 0, 0, u(6))
row:SetText("")
row:SetCursor("hand")

local label = "Porte #" .. entry.idStr
local badge = entry.reinforced and "Renforcée" or "Forçable"
local badgeCol = entry.reinforced and C.gold or C.muted

row.Paint = function(self, w, h)
local selected = state.selectedFreeDoor == entry.mapID

if selected then
R.Rect(0, 0, w, h, rowRadius, C.selected)
R.Outline(0, 0, w, h, rowRadius, C.goldLight, 1)
R.Rect(0, 0, u(3), h, 0, C.gold)
else
R.Rect(0, 0, w, h, rowRadius, self:IsHovered() and C.raised or C.surface)
R.Outline(0, 0, w, h, rowRadius, C.border, 1)
end

M.DrawText(label, "body", u(12), h * 0.5, C.text, 0, 1)
M.DrawText(badge, "meta", w - u(12), h * 0.5, badgeCol, 2, 1)
end

row.DoClick = function()
state.selectedFreeDoor = entry.mapID
rebuildDetail()
end
end

rebuildDetail()
end

searchEntry.OnChange = function(self)
state.freeSearch = self:GetValue() or ""
timer.Create(FREE_SEARCH_TIMER, 0.08, 1, function()
if IsValid(scroll) then populateFree() end
end)
end

populateFree()

return function()
onRefreshTop()
populateFree()
end
end

openManager = function()
if not canManage() then return end

if state.draft then
state.draft.stage = nil
state.draft.first = nil
end

clearDoorEntityCache()
removeOverlay()
state.lastSignature = computeDefinitionsSignature()
state.nextSyncPoll = CurTime() + SYNC_POLL_INTERVAL

local u = UI.Scale
adminGlassOpts.radius = u(4)

local winW = math.min(u(1120), ScrW() - u(48))
local winH = math.min(u(720), ScrH() - u(48))
local compactMode = winW < u(880)
local leftW = winW < u(1000) and u(292) or u(340)

local root = M.CreateOverlay("ParadoxMRPDoorAdmin", nil, true)
overlay = root

local win = vgui.Create("EditablePanel", root)
win.paradoxRoot = true
win:SetSize(winW, winH)
win:Center()
win.Paint = function(self, w, h)
R.Glass(self, w, h, adminGlassOpts)
R.Outline(0, 0, w, h, adminGlassOpts.radius, C.line, 1)
end

local unsavedBanner
local refreshEditorFooter

local function guardUnsaved(actionFn)
if not state.dirty or not state.draft then
actionFn()

return
end

state.pendingNav = actionFn

if IsValid(unsavedBanner) then
unsavedBanner:SetVisible(true)
end
end

local summaryText, freeCount = computeTopSummary()
local refreshTop = buildTopBar(win, u, guardUnsaved, summaryText, freeCount)

unsavedBanner = buildUnsavedBanner(
win, u,
function()
if IsValid(unsavedBanner) then unsavedBanner:SetVisible(false) end

local ok = saveCurrentDraft()

if not ok then
state.pendingNav = nil
end

if not IsValid(root) then return end

if refreshEditorFooter then
refreshEditorFooter()
elseif not ok then
state.tab = "properties"
state.compactShowEditor = true
rebuildActiveView()
end
end,
function()
local nextAction = state.pendingNav
state.pendingNav = nil
state.dirty = false

if IsValid(unsavedBanner) then unsavedBanner:SetVisible(false) end

if nextAction then nextAction() end
end,
function()
state.pendingNav = nil

if IsValid(unsavedBanner) then unsavedBanner:SetVisible(false) end
end
)

local body = vgui.Create("DPanel", win)
body:Dock(FILL)
body.Paint = function() end

local onProtectionChanged = function() end

rebuildActiveView = function()
if not IsValid(body) then return end

body:Clear()
refreshTop()
refreshEditorFooter = nil

if state.tab == "free" then
onProtectionChanged = buildFreeDoorsTab(body, leftW, compactMode, u, refreshTop)

return
end

if compactMode then
if state.compactShowEditor and state.draft then
local refreshDoors, footerFn = buildPropertiesEditor(
body, u, true, function() end, refreshTop,
function()
guardUnsaved(function()
state.compactShowEditor = false
rebuildActiveView()
end)
end
)
refreshEditorFooter = footerFn
onProtectionChanged = refreshDoors
else
local refreshCatalog = buildPropertiesCatalog(body, nil, u, guardUnsaved, rebuildActiveView)
onProtectionChanged = function()
refreshTop()
refreshCatalog()
end
end

return
end

local refreshCatalog = buildPropertiesCatalog(body, leftW, u, guardUnsaved, rebuildActiveView)
local sep = vgui.Create("DPanel", body)
sep:Dock(LEFT)
sep:SetWide(1)
sep.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.line)
end

local refreshDoors, footerFn = buildPropertiesEditor(body, u, false, refreshCatalog, refreshTop)
refreshEditorFooter = footerFn
onProtectionChanged = refreshDoors
end

rebuildActiveView()

hook.Add("ParadoxMRP:DoorProtectionChanged", root, function()
if IsValid(root) then onProtectionChanged() end
end)

root.Think = function()
if not canManage() then
clearAllTimersAndState()

return
end

local now = CurTime()

if state.savePending and now >= state.savePendingUntil then
state.savePending = false
state.saveKind = nil
state.savedPropSignature = nil
state.pendingNav = nil
state.statusText = "Refus serveur — vérifiez la notification"
state.statusKind = "danger"
rebuildActiveView()

return
end

if now < state.nextSyncPoll then return end

state.nextSyncPoll = now + SYNC_POLL_INTERVAL
local sig = computeDefinitionsSignature()

if sig == state.lastSignature then return end

state.lastSignature = sig

if state.savePending then
if resolveSavedProperty() then
if IsValid(root) then rebuildActiveView() end
else
refreshTop()
end

return
end

if state.draft and state.draft.id > 0 and not P.Definitions[state.draft.id] then
state.draft = nil
state.selectedPropID = nil
state.dirty = false
end

if not state.dirty then
rebuildActiveView()
else
refreshTop()
end
end

root.OnKeyCodePressed = function(_, key)
if key ~= KEY_ESCAPE then return end

if state.pendingNav then
state.pendingNav = nil

if IsValid(unsavedBanner) then unsavedBanner:SetVisible(false) end

gui.HideGameUI()

return
end

if state.confirmDelete then
state.confirmDelete = false
rebuildActiveView()
gui.HideGameUI()

return
end

guardUnsaved(function()
clearAllTimersAndState()
end)
gui.HideGameUI()
end
end

function DA.Open(propID, focusDoorMapID)
if not canManage() then return false end

if MRP.PropertiesUI and MRP.PropertiesUI.Close then
MRP.PropertiesUI.Close()
end

state.tab = "properties"
state.confirmDelete = false
state.pendingNav = nil
state.statusText = ""
state.focusDoorMapID = focusDoorMapID

if isnumber(propID) and P.Definitions[propID] then
state.selectedPropID = propID
state.draft = draftFromDefinition(P.Definitions[propID])
state.dirty = false
state.compactShowEditor = true
elseif isnumber(focusDoorMapID) and not P.Doors[focusDoorMapID] and DP.Overrides[focusDoorMapID] ~= nil then
state.tab = "free"
state.selectedFreeDoor = focusDoorMapID
elseif not state.draft and state.selectedPropID and P.Definitions[state.selectedPropID] then
state.draft = draftFromDefinition(P.Definitions[state.selectedPropID])
state.dirty = false
end

openManager()

return true
end

function DA.Close()
clearAllTimersAndState()
end

function DA.IsOpen()
return IsValid(overlay)
end

function DA.IsIn3DMode()
return state.draft ~= nil and state.draft.stage ~= nil
end

concommand.Add("paradox_properties_editor", function()
DA.Open()
end)

concommand.Add("mrp_doors_admin", function()
DA.Open()
end)


local function captureDoorsInBox(draft, firstPos, secondPos)
local minX = math.min(firstPos.x, secondPos.x)
local minY = math.min(firstPos.y, secondPos.y)
local minZ = math.min(firstPos.z, secondPos.z)
local maxX = math.max(firstPos.x, secondPos.x)
local maxY = math.max(firstPos.y, secondPos.y)
local maxZ = math.max(firstPos.z, secondPos.z)
previewMins:SetUnpacked(minX, minY, minZ)
previewMaxs:SetUnpacked(maxX, maxY, maxZ)

local added = 0

for _, ent in ents.Iterator() do
if ent.isDoor and ent:isDoor() and ent:GetPos():WithinAABox(previewMins, previewMaxs) then
local mapID = ent:MapCreationID()
local existing = P.Get(ent)

if mapID >= 0 and (not existing or existing.id == draft.id) and not draft.doorSet[mapID] then
draft.doorSet[mapID] = true
draft.doors[#draft.doors + 1] = mapID
added = added + 1
end
end
end

return added
end

local function togglePointedDoor(draft, ent)
if not IsValid(ent) or not ent.isDoor or not ent:isDoor() or ent:MapCreationID() < 0 then
state.feedbackText = "Porte non valide"
state.feedbackUntil = CurTime() + 1.5

return false
end

local mapID = ent:MapCreationID()
local existing = P.Get(ent)

if existing and existing.id ~= draft.id then
state.feedbackText = "Porte #" .. mapID .. " déjà affectée"
state.feedbackUntil = CurTime() + 2.0

return false
end

if draft.doorSet[mapID] then
draft.doorSet[mapID] = nil

for i = #draft.doors, 1, -1 do
if draft.doors[i] == mapID then
table.remove(draft.doors, i)
end
end
else
draft.doorSet[mapID] = true
draft.doors[#draft.doors + 1] = mapID
end

hudHoverMapID = nil

return true
end

hook.Add("PlayerBindPress", "ParadoxMRP:DoorAdminEditor", function(ply, bind, pressed)
local draft = state.draft

if not draft or not draft.stage or not pressed then return end

if not DP.CanManage(ply) then
clearAllTimersAndState()

return
end

if bind == "+attack2" then
draft.stage = nil
draft.first = nil
openManager()

return true
end

if bind ~= "+attack" then return end

local trace = M.GetEyeTrace(ply)

if not trace then return true end

if draft.stage == "first" then
draft.first = Vector(trace.HitPos.x, trace.HitPos.y, trace.HitPos.z)
draft.stage = "second"
previewDoorCount = 0
hudCacheStage = nil

return true
end

if draft.stage == "second" then
local added = captureDoorsInBox(draft, draft.first, trace.HitPos)

if added > 0 then state.dirty = true end

draft.stage = nil
draft.first = nil
draft.focusNameOnReturn = draft.name == ""
openManager()

return true
end

if draft.stage == "door" then
if togglePointedDoor(draft, trace.Entity) then
state.dirty = true
draft.stage = nil
openManager()
end

return true
end

return true
end)

local function drawDoorWireframe(door, mainCol, drawGoldOuter)
local pos = door:GetPos()
local ang = door:GetAngles()
local mins = door:OBBMins()
local maxs = door:OBBMaxs()
render.DrawWireframeBox(pos, ang, mins, maxs, mainCol, true)

if drawGoldOuter then
goldMins:SetUnpacked(mins.x - WIRE_EXPAND, mins.y - WIRE_EXPAND, mins.z - WIRE_EXPAND)
goldMaxs:SetUnpacked(maxs.x + WIRE_EXPAND, maxs.y + WIRE_EXPAND, maxs.z + WIRE_EXPAND)
render.DrawWireframeBox(pos, ang, goldMins, goldMaxs, C.gold, true)
end
end

local function drawCachedDoor(mapID, eye, mainCol, drawGoldOuter)
local door = doorEntityCache[mapID]

if not IsValid(door) then return true end

if eye:DistToSqr(door:GetPos()) <= WIRE_DIST_SQR then
drawDoorWireframe(door, mainCol, drawGoldOuter)
end

return false
end

hook.Add("PostDrawTranslucentRenderables", "ParadoxMRP:DoorAdminEditor", function(_, skybox)
local draft = state.draft

if skybox or not draft or not draft.stage then return end

local ply = LocalPlayer()

if not DP.CanManage(ply) then return end

local eye = ply:EyePos()

if draft.stage == "second" and draft.first then
local trace = M.GetEyeTrace(ply)

if trace then
local a, b = draft.first, trace.HitPos
previewMins:SetUnpacked(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))
previewMaxs:SetUnpacked(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
render.DrawWireframeBox(vector_origin, angle_zero, previewMins, previewMaxs, C.white, true)
end
end

local isJobDraft = draft.mode == "jobs"
local needsCacheRefresh = false

for i = 1, #draft.doors do
local mapID = draft.doors[i]
local reinforced = DP.GetDoorEffectiveState(mapID, isJobDraft)

if drawCachedDoor(mapID, eye, C.success, reinforced) then
needsCacheRefresh = true
end
end

for mapID, reinforced in pairs(DP.Overrides) do
if reinforced == true and not draft.doorSet[mapID]
and drawCachedDoor(mapID, eye, C.gold, false) then
needsCacheRefresh = true
end
end

if needsCacheRefresh and CurTime() >= nextDoorCacheRefresh then
rebuildDoorEntityCache()
end

if draft.stage == "door" then
local trace = M.GetEyeTrace(ply)
local ent = trace and trace.Entity or nil

if IsValid(ent) and ent.isDoor and ent:isDoor() and ent:MapCreationID() >= 0 then
local existing = P.Get(ent)
local conflict = existing ~= nil and existing.id ~= draft.id
drawDoorWireframe(ent, conflict and C.danger or C.gold, false)
end
end
end)

local function updatePreviewDoorCount(draft, ply)
local now = CurTime()

if now < nextPreviewScan then return end

nextPreviewScan = now + PREVIEW_SCAN_INTERVAL
local trace = M.GetEyeTrace(ply)

if not trace or not draft.first then return end

local a, b = draft.first, trace.HitPos
previewMins:SetUnpacked(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))
previewMaxs:SetUnpacked(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))

local count = 0

for _, ent in ents.Iterator() do
if ent.isDoor and ent:isDoor() and ent:GetPos():WithinAABox(previewMins, previewMaxs) then
local mapID = ent:MapCreationID()
local existing = P.Get(ent)

if mapID >= 0 and (not existing or existing.id == draft.id) then
count = count + 1
end
end
end

previewDoorCount = count
end

hook.Add("HUDPaint", "ParadoxMRP:DoorAdminEditor", function()
local draft = state.draft

if not draft or not draft.stage then return end

local ply = LocalPlayer()

if not DP.CanManage(ply) then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

if draft.stage == "second" then
updatePreviewDoorCount(draft, ply)
end

local now = CurTime()
local activeFeedback = (state.feedbackText and now < state.feedbackUntil) and state.feedbackText or nil
local curScale = UI.Options.scale
local u = UI.Scale
local barW = math.min(u(760), ScrW() - u(48))

if draft.stage ~= hudCacheStage or previewDoorCount ~= hudCacheCount
or activeFeedback ~= hudCacheFeedback or curScale ~= hudCacheScale then
hudCacheStage = draft.stage
hudCacheCount = previewDoorCount
hudCacheFeedback = activeFeedback
hudCacheScale = curScale
hudBadgeText = draft.stage == "door" and "POINTEUR 3D" or "ZONE 3D"
hudBadgeW = M.TextWidth(hudBadgeText, "meta") + u(18)
hudRightText = "Clic droit : retour au gestionnaire"

local rawInstr

if activeFeedback then
rawInstr = activeFeedback
elseif draft.stage == "first" then
rawInstr = "Coin 1 · Clic gauche pour placer"
elseif draft.stage == "second" then
rawInstr = "Coin 2 (" .. doorCountLabel(previewDoorCount) .. ") · Clic gauche pour valider"
else
rawInstr = "Cliquer une porte pour l'ajouter ou la retirer"
end

local rightW = M.TextWidth(hudRightText, "meta")
local maxInstrW = math.max(u(80), barW - hudBadgeW - rightW - u(56))
hudInstructionText = M.FitText(rawInstr, M.Font("body"), maxInstrW)
end

local barH = u(56)
local bx = math.floor((ScrW() - barW) * 0.5)
local by = ScrH() - u(72) - barH
local cy = by + barH * 0.5

R.Rect(bx, by, barW, barH, u(2), C.surface)
R.Outline(bx, by, barW, barH, u(2), C.line, 1)
R.Rect(bx, by, barW, u(2), 0, C.gold)

local badgeX = bx + u(14)
R.Rect(badgeX, cy - u(13), hudBadgeW, u(26), u(2), C.selected)
R.Outline(badgeX, cy - u(13), hudBadgeW, u(26), u(2), C.gold, 1)
M.DrawText(hudBadgeText, "meta", badgeX + hudBadgeW * 0.5, cy, C.gold, 1, 1)

local instrX = badgeX + hudBadgeW + u(14)
local instrCol = activeFeedback and C.danger or C.text
M.DrawText(hudInstructionText, "body", instrX, cy, instrCol, 0, 1)
M.DrawText(hudRightText, "meta", bx + barW - u(14), cy, C.muted, 2, 1)

local trace = M.GetEyeTrace(ply)
local ent = trace and trace.Entity or nil

if IsValid(ent) and ent.isDoor and ent:isDoor() and ent:MapCreationID() >= 0 then
local mapID = ent:MapCreationID()

if mapID ~= hudHoverMapID then
hudHoverMapID = mapID
local existing = P.Get(ent)

if existing and existing.id ~= draft.id then
hudHoverText = "Porte #" .. mapID .. " · Conflit"
hudHoverColor = C.danger
elseif draft.doorSet[mapID] then
hudHoverText = "Porte #" .. mapID .. " · Sélectionnée"
hudHoverColor = C.success
else
hudHoverText = "Porte #" .. mapID
hudHoverColor = C.text
end
end

M.DrawText(hudHoverText, "meta", ScrW() * 0.5, ScrH() * 0.5 + u(42), hudHoverColor, 1, 1)
else
hudHoverMapID = nil
end
end)

local function handleScaleOrScreenChange()
hudCacheStage = nil
hudHoverMapID = nil

if IsValid(overlay) then
openManager()
end
end

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:DoorAdminScale", handleScaleOrScreenChange)
hook.Add("OnScreenSizeChanged", "ParadoxMRP:DoorAdminScreen", handleScaleOrScreenChange)

