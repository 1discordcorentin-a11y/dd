-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_mrs_editor.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local Ranks = ParadoxMRP.Ranks

local CL = Ranks._cl
local V = CL.View
local catalog = MRPUI.UnitCatalog
local E = {}
Ranks._editorUI = E
local PANEL = MRPUI.ThemeSwatch("canvas")
local FIELD = MRPUI.ThemeSwatch("input", 255, 1, 2, 2)

function E.Send(netName, payload)
local json = util.TableToJSON(payload, false)
if not isstring(json) then return false end
local blob = util.Compress(json)
if not isstring(blob) or #blob == 0 or #blob > (netName == "ParadoxMRP:RanksSaveConfig" and 1022 or 32766) then return false end
net.Start(netName)
net.WriteUInt(#blob, 16)
net.WriteData(blob, #blob)
net.SendToServer()
return true
end


local function makeButton(parent, label, variant, onClick, fontRole)
local btn = MRPUI.LayoutButton(parent)
btn:SetText(label)
if fontRole then
btn:SetFont(UI.GetFont(fontRole))
end
if variant == "primary" or variant == "danger" then
btn.paradoxVariant = variant
end
if onClick then
btn.DoClick = onClick
end
return btn
end

local function makeEntry(parent, placeholder, initialValue)
local field = UI.TextEntry(parent)
if placeholder and placeholder ~= "" then
field.Entry:SetPlaceholderText(placeholder)
end
if initialValue ~= nil then
field.Entry:SetValue(tostring(initialValue))
end
return field
end

local function makeLabeledRow(parent, label, u, height)
local row = vgui.Create("EditablePanel", parent)
row:Dock(TOP)
row:DockMargin(0, 0, u(6), u(8))
row:SetTall(u(height or 34))

local lbl = UI.Create("DLabel", row)
lbl:Dock(LEFT)
lbl:DockMargin(0, 0, u(8), 0)
lbl:SetWide(u(152))
lbl:SetFont(UI.GetFont("meta12"))
lbl:SetTextColor(C.muted)
lbl:SetContentAlignment(4)
lbl:SetText(label)
return row
end

local function addSectionHeader(parent, title, u)
local lbl = UI.Create("DLabel", parent)
lbl:Dock(TOP)
lbl:DockMargin(0, u(10), u(6), u(6))
lbl:SetTall(u(22))
lbl:SetFont(UI.GetFont("label14"))
lbl:SetTextColor(C.gold)
lbl:SetText(title)
return lbl
end

local function renderPerksSection(canvas, rank, rebuildRankPane, u)
addSectionHeader(canvas, "Avantages du grade (" .. tostring(#rank.perks) .. ")", u)

for idx, entry in ipairs(rank.perks) do
local def = Ranks.Perks[entry.id]
local row = vgui.Create("DPanel", canvas)
row:Dock(TOP)
row:DockMargin(0, 0, u(6), u(6))
row:SetTall(u(38))
row.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, MRPUI.Colors.glassLayer)
R.Outline(0, 0, w, h, 0, MRPUI.Colors.divider, 1)
end

local title = vgui.Create("DLabel", row)
title:Dock(LEFT)
title:DockMargin(u(8), 0, u(6), 0)
title:SetWide(u(240))
title:SetFont(UI.GetFont("meta12"))
title:SetTextColor(C.text)
title:SetText(MRPUI.FitText(def and def.label or entry.id, UI.GetFont("meta12"), u(234)))

local delBtn = makeButton(row, "×", "danger", function()
table.remove(rank.perks, idx)
rebuildRankPane()
end)
delBtn:Dock(RIGHT)
delBtn:DockMargin(u(4), u(4), u(4), u(4))
delBtn:SetWide(u(28))

local argCount = math.max(1, def and #def.defaults or 1)
entry.data = istable(entry.data) and entry.data or {}
for argIdx = 1, argCount do
local defaultVal = def and def.defaults[argIdx]
local curVal = entry.data[argIdx]
if curVal == nil then curVal = defaultVal end

local input = makeEntry(row, "arg" .. tostring(argIdx), tostring(curVal or ""))
input:Dock(LEFT)
input:DockMargin(0, u(4), u(4), u(4))
input:SetWide(u(argCount == 1 and 240 or (argCount == 2 and 118 or 78)))
input.Entry:SetUpdateOnType(true)
input.Entry.OnValueChange = function(_, v)
if isnumber(defaultVal) then
entry.data[argIdx] = tonumber(v) or 0
elseif isbool(defaultVal) then
entry.data[argIdx] = (string.lower(v) == "true" or v == "1")
else
entry.data[argIdx] = v
end
end
end
end


local perkList = {}
for perkID, def in SortedPairs(Ranks.Perks) do
perkList[#perkList + 1] = { id = perkID, def = def }
end

local perRow = 3
for i = 1, #perkList, perRow do
local line = vgui.Create("EditablePanel", canvas)
line:Dock(TOP)
line:DockMargin(0, u(2), u(6), u(4))
line:SetTall(u(30))
for col = 0, perRow - 1 do
local item = perkList[i + col]
if item then
local pBtn = makeButton(line, "+ " .. item.def.label, nil, function()
rank.perks[#rank.perks + 1] = {
id = item.id,
data = table.Copy(item.def.defaults or {}),
}
rebuildRankPane()
end, "meta12")
pBtn:Dock(LEFT)
pBtn:DockMargin(0, 0, u(6), 0)
pBtn:SetWide(u(330))
end
end
end
end

local function renderModelsSection(canvas, rank, faction, rebuildRankPane, u)
addSectionHeader(canvas, "Tenues du grade (" .. tostring(#rank.models) .. ")", u)

local options, labels = {}, {}
for _, job in SortedPairs(Paradox.JobsByTeam) do
if job.faction == faction then
for _, path in ipairs(job:GetModels()) do
if not labels[path] then
labels[path] = (path:match("([^/]+)%.mdl$") or path):gsub("_", " ")
options[#options + 1] = path
end
end
end
end

for idx, mdl in ipairs(rank.models) do
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:DockMargin(0, 0, u(6), u(6))
row:SetTall(u(34))

local delBtn = makeButton(row, "×", "danger", function()
table.remove(rank.models, idx)
rebuildRankPane()
end)
delBtn:Dock(RIGHT)
delBtn:SetWide(u(30))

local skinField = makeEntry(row, "skin", tostring(mdl.skin or 0))
skinField:Dock(RIGHT)
skinField:DockMargin(u(6), 0, u(6), 0)
skinField:SetWide(u(54))
skinField.Entry:SetUpdateOnType(true)
skinField.Entry.OnValueChange = function(_, v)
mdl.skin = math.max(0, math.floor(tonumber(v) or 0))
end

local choice = UI.Create("DComboBox", row)
choice:Dock(FILL)
choice:SetSortItems(false)
choice:SetValue(labels[mdl.model] or "Indisponible · choisir une tenue")
choice:SetTooltip(mdl.model)
for _, path in ipairs(options) do
choice:AddChoice(labels[path], path)
end
choice.OnSelect = function(self, _, _, path)
mdl.model = path
self:SetTooltip(path)
end
end

local caption = options[1] and "+ Ajouter une tenue au grade" or "Choisissez une faction liée"
local addBtn = makeButton(canvas, caption, nil, function()
rank.models[#rank.models + 1] = { model = options[1], skin = 0, bodygroups = {} }
rebuildRankPane()
end, "meta12")
addBtn:SetEnabled(options[1] ~= nil)
addBtn:Dock(TOP)
addBtn:DockMargin(0, u(2), u(6), u(8))
addBtn:SetTall(u(30))
end

function E.Box(parent, x, width)
return V.Panel(parent, x, 94, width, 730, PANEL)
end

function E.Line(parent, x, y, width)
return V.Panel(parent, x, y, width, 1, C.divider)
end

function E.Section(parent, x, y, width, title)
V.Label(parent, title, "action", x, y, width, 48, C.muted)
E.Line(parent, x, y + 48, width)
end

local function icon(parent, glyph, x, y, u, tip, click)
local button = MRPUI.LayoutButton(parent)
button:SetSize(u(48), u(48))
button:SetPos(u(x), u(y))
button:SetText("")
button.paradoxVariant, button.paradoxIcon = "icon", glyph
button:SetTooltip(tip)
button.DoClick = click
return button
end

function E.Row(parent, x, y, width, height, u, selected, click)
local button = MRPUI.LayoutButton(parent)
button:SetPos(u(x), u(y))
button:SetSize(u(width), u(height))
button:SetText("")
button.Paint = function(self, w, h)
if selected then
R.Gradient(0, 0, w, h, 0, C.selected, C.card, false)
R.Outline(0, 0, w, h, 0, C.gold)
UI.Icon("chevron_right", w - u(40), (h - u(24)) * 0.5, u(24), C.text)
else
R.Rect(0, 0, w, h, 0, self:IsHovered() and C.hover or FIELD)
R.Rect(0, h - 1, w, 1, 0, C.divider)
end
return true
end
button.DoClick = click
return button
end

function E.RankChoices(group)
local options = {}
for i, rank in ipairs(group.ranks) do options[i] = {label = rank.name, value = i} end
return options
end

function E.GroupChoices()
local ids = {}

for id in pairs(Ranks.Groups) do
ids[#ids + 1] = id
end

table.sort(ids, Ranks.CompareGroups)

local options = {}

for i = 1, #ids do
local id = ids[i]
local group = Ranks.Groups[id]
options[i] = {label = group.name, value = id}
end

return options
end


local function unitOf(seconds)
if seconds > 0 and seconds % 3600 == 0 then return 3600, "h" end
if seconds > 0 and seconds % 60 == 0 then return 60, "min" end
return 1, "s"
end

function E.Form(parent, x, y, width, target, u, step)
local form = {}
step = step or 74
local function row(name)
local at = y
y = y + step
V.Label(parent, name, "text18", x + 3, at, width, step)
E.Line(parent, x, y, width)
return at + step / 2
end
function form.check(name, key)
V.Check(parent, x + width - 34, row(name) - 12, 24, target[key], function(value)
target[key] = value
end, true)
end
function form.select(name, size, options, value, fn)
return V.Select(parent, x + width - size, row(name) - 26, size, 52, options, value, fn)
end
function form.field(name, size, key, min, max, suffix)
local at = row(name)
local value = target[key]
local factor = 1
if suffix == "duration" then
factor, suffix = unitOf(value or 0)
value = (value or 0) / factor
end
local field = makeEntry(parent, "", value)
field:SetPos(u(x + width - size), u(at - 24))
field:SetSize(u(size), u(48))
field.paradoxEntryPadding = 12
if suffix then
local unit = V.Label(field, suffix, "text18", 0, 0, 38, 48)
field.PerformLayout = function(self, w, h)
self.Entry:SetPos(u(10), 0)
self.Entry:SetSize(w - u(54), h)
surface.SetFont(self.Entry:GetFont())
local textWidth = surface.GetTextSize(self.Entry:GetValue())
unit:SetPos(math.min(u(20) + textWidth, w - u(42)), 0)
end
end
local entry = field.Entry
entry:SetFont(MRPUI.Font("text18"))
entry:SetUpdateOnType(true)
entry.OnValueChange = function(_, text)
if not min then
target[key] = string.Trim(text)
return
end
if suffix then field:InvalidateLayout() end
local clean = text:gsub(",", ".")
local num = tonumber(clean)
if num and num * factor >= min and num * factor <= max then
target[key] = math.floor(num * factor + 0.5)
end
end
if min then
entry.OnLoseFocus = function(self) self:SetValue(tostring((target[key] or 0) / factor)) end
end
return entry
end
return form
end

function E.Actions(parent, width, cancel, save)
E.Line(parent, 30, 628, width - 60)
V.Button(parent, "ANNULER", width - 436, 650, 162, 52, "secondary", cancel)
V.Button(parent, "ENREGISTRER", width - 258, 650, 228, 52, "primary", save)
end

local function advanced(pane, draft, rank, refresh, u)
local box = V.Panel(pane, 30, 102, 1150, 514)
local scroll = UI.Scroll(box)
local canvas = scroll:GetCanvas()
local limits = V.Panel(canvas, 0, 0, 1100, 216)
limits:Dock(TOP)
local form = E.Form(limits, 0, 0, 530, rank, u, 68)
form.field("Plafond de promotion", 130, "promoteLimit", 0, 255)
form.field("Plancher de rétrogradation", 130, "demoteLimit", 0, 255)
form.field("Durée du grade initial", 130, "initialSeconds", 0, 86400, "duration")
local other = E.Form(limits, 566, 0, 530, rank, u, 68)
other.field("Catégorie libre", 300, "category")
other.field("Whitelist imposée (ID)", 300, "forceJob")
local iconRow = makeLabeledRow(canvas, "Icône Imgur / Mat.", u, 46)
local iconPreview = vgui.Create("DPanel", iconRow)
iconPreview:Dock(RIGHT)
iconPreview:DockMargin(u(8), 0, 0, 0)
iconPreview:SetWide(u(46))
iconPreview.Paint = function(_, pw, ph)
R.Rect(0, 0, pw, ph, 0, MRPUI.Colors.glassLayer)
local mat, st = nil, "none"
if Ranks.GetRankIcon then
mat, st = Ranks.GetRankIcon(rank.icon)
end
local edge = st == "ready" and C.gold or (st == "failed" and C.danger or MRPUI.Colors.divider)
R.Outline(0, 0, pw, ph, 0, edge, 1)
if mat then
local pad = u(5)
surface.SetMaterial(mat)
surface.SetDrawColor(color_white)
surface.DrawTexturedRect(pad, pad, pw - pad * 2, ph - pad * 2)
elseif st == "loading" then
draw.SimpleText("…", UI.GetFont("label14"), pw * 0.5, ph * 0.5, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
elseif st == "failed" then
draw.SimpleText("!", UI.GetFont("label14"), pw * 0.5, ph * 0.5, C.danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
draw.SimpleText("—", UI.GetFont("meta12"), pw * 0.5, ph * 0.5, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

local iconField = makeEntry(iconRow, "ID Imgur (ex: aBcDeFg) ou URL i.imgur.com", tostring(rank.icon or ""))
iconField:Dock(FILL)
iconField:DockMargin(0, u(6), 0, u(6))
iconField.Entry:SetUpdateOnType(false)
iconField.Entry.OnValueChange = function(_, v)
rank.icon = string.Trim(v)
end
iconField.Entry.OnLoseFocus = function(self)
rank.icon = string.Trim(self:GetValue() or "")
end


renderPerksSection(canvas, rank, refresh, u)
renderModelsSection(canvas, rank, draft.faction, refresh, u)
end

local function progression(pane, draft, idx, rank, u, refresh)
local previous = draft.ranks[idx - 1]
local mode = Ranks.GetPromotionRule(previous, rank)
local selected = rank.promotionMode or (mode == "minutes" and "minutes" or rank.accessMode)
local options = {}
for _, key in ipairs({"start", "auto_only", "mixed", "nomination"}) do
options[#options + 1] = {value = key, label = Ranks.AccessModeLabels[key]}
end
if previous then
options[#options + 1] = {value = "xp", label = "XP de service"}
if previous.autoprom then options[#options + 1] = {value = "minutes", label = "Minutes de service"} end
end
E.Section(pane, 642, 106, 566, "PROGRESSION")
local form = E.Form(pane, 642, 154, 566, rank, u)
form.select("Accès", 354, options, selected, function(value)
if value == "xp" or value == "nomination" then
rank.promotionMode = value
rank.accessMode = value == "xp" and "auto_only" or "nomination"
else
rank.promotionMode = nil
if value ~= "minutes" then
rank.accessMode = value
if previous then previous.autoprom = nil end
end
end
refresh()
end)
form.field("Échelons", 140, "maxEchelon", 0, 20)
form.field("Durée par échelon", 140, "echelonSeconds", 0, 86400, "duration")
form.check("Peut promouvoir", "canPromote")
form.check("Peut rétrograder", "canDemote")
if selected == "xp" then
form.field("XP de service requise", 210, "promotionXP", 1, 2147483647)
elseif selected == "minutes" then
E.Form(pane, 642, 524, 566, previous, u).field("Minutes requises", 210, "autoprom", 1, 71582788)
end
end

local function identity(pane, draft, rank, u)
local categories, seen = {}, {}
for _, item in ipairs(draft.ranks) do
local name = item.category
if not seen[name] then
categories[#categories + 1] = {label = name == "" and "Aucune" or name, value = name}
seen[name] = true
end
end
local jobs = {{label = "Aucune", value = ""}}
for id, job in SortedPairs(Paradox.Jobs) do
jobs[#jobs + 1] = {label = job:GetName(), value = id}
end
E.Section(pane, 30, 106, 566, "IDENTITÉ")
local form = E.Form(pane, 30, 154, 566, rank, u)
form.field("Nom", 282, "name")
form.field("Abréviation", 138, "short")
form.select("Catégorie", 282, categories, rank.category, function(v) rank.category = v end)
form.select("Whitelist imposée", 282, jobs, rank.forceJob, function(v) rank.forceJob = v end)
form.check("Masquer le grade", "hidden")
end

local function gradePanel(parent, state, u, refresh)
local draft, idx = state.draft, state.index
local rank = draft.ranks[idx]
local pane = E.Box(parent, 536, 1240)
local function move(to)
if not draft.ranks[to] then return end
draft.ranks[to], draft.ranks[idx] = rank, draft.ranks[to]
draft.ranks[to].id, draft.ranks[idx].id = to, idx
state.index, state.page, state.query = to, math.ceil(to / 9), ""
refresh()
end
local badge = V.Panel(pane, 30, 28, 54, 54)
badge.Paint = function(_, w)
Ranks.DrawInsignia(draft.id, rank, state.unit, 0, 0, w)
end
V.Label(pane, ParadoxMRP.F4._cl.upper(rank.name), "heading", 102, 24, 638, 60)
V.Label(pane, rank.short, "meta", 748, 24, 234, 60, C.muted, 6)
icon(pane, state.advanced and "back" or "more_horizontal", 1028, 29, u,
state.advanced and "Identité et progression" or "Avantages, tenues et options", function()
state.advanced = not state.advanced
refresh()
end)
icon(pane, "chevron_up", 1094, 29, u, "Monter le grade", function() move(idx - 1) end):SetEnabled(idx > 1)
icon(pane, "chevron_down", 1160, 29, u, "Descendre le grade", function() move(idx + 1) end):SetEnabled(idx < #draft.ranks)

if state.advanced then
advanced(pane, draft, rank, refresh, u)
else
identity(pane, draft, rank, u)
progression(pane, draft, idx, rank, u, refresh)
end
V.Button(pane, "SUPPRIMER", 30, 650, 184, 52, "danger", function()
if #draft.ranks <= 1 then return end
V.Confirm("SUPPRIMER LE GRADE ?", rank.name, "Les grades suivants seront renumérotés.", function()
if not IsValid(pane) then return end
table.remove(draft.ranks, idx)
for i, item in ipairs(draft.ranks) do item.id = i end
for id, minimum in pairs(draft.jobs) do draft.jobs[id] = math.min(minimum, #draft.ranks) end
state.index = math.min(idx, #draft.ranks)
refresh()
end)
end):SetEnabled(#draft.ranks > 1)
return pane
end

function E.Grades(parent, state, u, refresh)
local draft = state.draft
local left = E.Box(parent, 0, 504)
V.Label(left, "HIÉRARCHIE", "heading", 30, 24, 370, 60)
icon(left, "plus", 426, 29, u, "Créer un grade", function()
local index = #draft.ranks + 1
if index > 255 then return end
draft.ranks[index] = Ranks.NormalizeRank({name = "Grade " .. index, short = "G" .. index,
maxEchelon = 8}, index, draft.faction, index)
state.index, state.page, state.query, state.advanced = index, math.ceil(index / 9), "", false
refresh()
end):SetEnabled(#draft.ranks < 255)
local list = V.Panel(left, 30, 168, 444, 552)
local upper = ParadoxMRP.F4._cl.upper
local function drawRanks()
list:Clear()
local filtered = {}
local query = upper(string.Trim(state.query))
for i, item in ipairs(draft.ranks) do
if upper(item.short .. " " .. item.name):find(query, 1, true) then filtered[#filtered + 1] = i end
end
local pages = math.max(1, math.ceil(#filtered / 9))
state.page = math.Clamp(state.page, 1, pages)
local offset = (state.page - 1) * 9
for i = 1, math.min(9, #filtered - offset) do
local idx = filtered[offset + i]
local item = draft.ranks[idx]
local short = MRPUI.FitText(item.short, MRPUI.Font("meta"), u(88))
local name = MRPUI.FitText(item.name, MRPUI.Font("action"), u(244))
local row = E.Row(list, 0, (i - 1) * 55, 444, 55, u, idx == state.index, function()
state.index, state.advanced = idx, false
refresh()
end)
row:SetTooltip(item.name)
row.PaintOver = function(_, _, h)
Ranks.DrawInsignia(draft.id, item, state.unit, u(14), (h - u(36)) / 2, u(36))
MRPUI.DrawText(short, "meta", u(61), h / 2, C.muted, 0, 1)
MRPUI.DrawText(name, "action", u(158), h / 2, C.text, 0, 1)
end
end
if #filtered == 0 then V.Label(list, "Aucun grade trouvé", "text18", 0, 0, 444, 80, C.muted, 5) end
V.Pager(list, 0, 495, 444, state.page, pages, function(page)
state.page = page
drawRanks()
end)
end
local entry = V.Search(left, 30, 98, 444, 52, "Rechercher un grade", function(text)
state.query, state.page = text, 1
drawRanks()
end)
if state.query ~= "" then entry:SetValue(state.query) end
drawRanks()
return gradePanel(parent, state, u, refresh)
end

local function jobGroups()
local choices, groups = {}, {}
for _, job in SortedPairs(Paradox.JobsByTeam) do
local key = catalog.UnitKey(job)
if not groups[key] then
local unit = ParadoxMRP.JobRegiments[key] or ParadoxMRP.JobCorps[key]
choices[#choices + 1] = {value = key, label = unit and (unit.short or unit.name) or key,
order = catalog.units[key] and catalog.units[key].order or 100}
groups[key] = {}
end
local post = catalog.posts[job.command]
local group = groups[key]
group[#group + 1] = {id = job:GetID(), title = post and post.role.name or job:GetName(),
order = post and post.order or job.team, icon = post and post.role.icon}
end
local function byOrder(a, b) return a.order < b.order end
table.sort(choices, byOrder)
for _, group in pairs(groups) do table.sort(group, byOrder) end
return choices, groups
end

local function links(pane, state, u, refresh)
local draft = state.draft
local units, groups = jobGroups()
local choices = E.RankChoices(draft)
if not units[1] then return end
if not groups[state.unit] then state.unit = units[1].value end
V.Select(pane, 802, 28, 292, 52, units, state.unit, function(unit)
state.unit = unit
refresh()
end)
V.Label(pane, "WHITELIST", "section", 30, 90, 300, 42, C.muted)
V.Label(pane, "LIÉ", "section", 700, 90, 130, 42, C.muted, 5)
V.Label(pane, "GRADE MINIMUM", "section", 802, 90, 292, 42, C.muted, 5)
local scroll = ParadoxMRP.F4._cl.scroll(pane, u(30), u(132), u(1064), u(496))
local canvas = scroll:GetCanvas()
for i, job in ipairs(groups[state.unit]) do
local row = V.Panel(canvas, 0, (i - 1) * 62, 1064, 62)
row.Paint = function(_, w, h)
R.Rect(0, 0, w, 1, 0, C.divider)
if job.icon and not job.icon:IsError() then
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(job.icon)
surface.DrawTexturedRect(u(5), (h - u(30)) / 2, u(56), u(30))
end
end
V.Label(row, job.title, "action", 86, 0, 600, 62)
local function setMinimum(v) draft.jobs[job.id] = v end
V.Check(row, 723, 19, 24, draft.jobs[job.id] ~= nil, function(on)
setMinimum(on and 1 or nil)
refresh()
end, true)
if draft.jobs[job.id] then
V.Select(row, 772, 5, 292, 52, choices, draft.jobs[job.id], setMinimum)
end
end
end

function E.Groups(parent, state, u, refresh)
local draft = state.draft
local left = E.Box(parent, 0, 620)
local pane = E.Box(parent, 652, 1124)
V.Label(left, "GROUPE", "heading", 30, 24, 300, 60)
V.Button(left, "NOUVEAU GROUPE", 374, 28, 216, 52, "secondary", function()
local index = 1
while Ranks.Groups["groupe_" .. index] do index = index + 1 end
local id = "groupe_" .. index
state.draft = Ranks.NormalizeGroup(id, {name = "Nouveau groupe", faction = draft.faction})
state.draft.oldID = ""
state.index, state.page, state.query, state.advanced = 1, 1, "", false
refresh()
end)
E.Line(left, 30, 100, 560)
local form = E.Form(left, 30, 100, 560, draft, u)
form.field("Nom", 300, "name")
form.field("Identifiant", 300, "id")
local factions = {{label = "Aucune", value = ""}}
for key, faction in SortedPairs(ParadoxMRP.Factions) do
factions[#factions + 1] = {label = faction.country or key, value = key}
end
form.select("Faction", 300, factions, draft.faction, function(v) draft.faction = v end)
form.check("Afficher l’abréviation", "showShort")
form.check("Visible des autres factions", "canSeeOtherFactions")
E.Line(left, 30, 628, 560)
V.Button(left, "SUPPRIMER", 30, 650, 184, 52, "danger", function()
if not Ranks.Groups[draft.oldID] then return end
V.Confirm("SUPPRIMER LE GROUPE ?", draft.name, "Les affectations de grades seront supprimées.", function()
if not IsValid(left) then return end
net.Start("ParadoxMRP:RanksDeleteGroup")
net.WriteString(draft.oldID)
net.SendToServer()
end)
end):SetEnabled(Ranks.Groups[draft.oldID] ~= nil)
V.Button(left, "EXPORTER JSON", 380, 650, 210, 52, "secondary", function()
RunConsoleCommand("paradoxmrp_mrs_export")
end)
V.Label(pane, "WHITELISTS LIÉES", "heading", 30, 24, 590, 60)
links(pane, state, u, refresh)
return pane
end

