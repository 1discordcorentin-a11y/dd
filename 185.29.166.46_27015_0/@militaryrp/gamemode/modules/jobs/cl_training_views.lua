-- oink.industries
-- lua source: @militaryrp/gamemode/modules/jobs/cl_training_views.lua

local UI, T, Ranks = Paradox.UI, ParadoxMRP.UI, ParadoxMRP.Ranks
local C, R = UI.Theme.colors, UI.Renderer
local CL = Ranks._cl
local V = CL.View
local catalog = T.UnitCatalog
local paper, card = T.ThemeSwatch("canvas"), T.ThemeSwatch("raised", 255, -1, 0, 0)
local function upper(text) return ParadoxMRP.F4._cl.upper(text) end
local function unitName(key)
local unit = ParadoxMRP.JobRegiments[key] or ParadoxMRP.JobCorps[key]
return unit and (unit.short or unit.name) or key or ""
end

local function label(parent, text, font, x, y, w, h, color, align, u)
local fitted = T.FitText(text, T.Font(font), u(w))
local node = V.Label(parent, fitted, font, x, y, w, h, color or C.text, align or 4)
if fitted ~= text then node:SetTooltip(text) end
return node
end

local function row(parent, x, y, w, h, selected, click)
local node = click and T.LayoutButton(parent) or vgui.Create("EditablePanel", parent)
local u = CL.scale
node:SetPos(u(x), u(y))
node:SetSize(u(w), u(h))
if click then
node:SetText("")
node.DoClick = click
end
node.Paint = function(self, width, height)
local isSelected = isfunction(selected) and selected() or selected == true

if isSelected then
R.Gradient(0, 0, width, height, 0, C.selected, C.transparent, false)
elseif click then
R.Rect(0, 0, width, height, 0, self:IsHovered() and C.hover or card)
end

if not click or isSelected then R.Rect(0, 0, width, 1, 0, C.divider) end

return true
end
return node
end

local function icon(parent, x, y, w, h, paint)
local p = V.Panel(parent, x, y, w, h)
p:SetMouseInputEnabled(false)
p.Paint = function(_, width, height) paint(width, height) end
end

local function crest(parent, x, y, h, key)
icon(parent, x, y, h, h, function(_, height) V.Crest(key, 0, 0, height) end)
end

local function mark(parent, x, y, size, member, group, rank)
if not rank then return end
icon(parent, x, y, size, size, function(w)
Ranks.DrawInsignia(group, rank.id, member.regiment, 0, 0, w)
end)
end

local function registerCheckWidget(ctx, index, check, entry, labelNode)
if not ctx.widgets or not isnumber(index) then return end

local list = ctx.widgets.checks[index]

if not list then
list = {}
ctx.widgets.checks[index] = list
end

list[#list + 1] = {check = check, entry = entry, label = labelNode}
end

local function toggle(ctx, parent, x, y, entry, labelNode)
if not entry then
V.Label(parent, "—", "meta", x, y, 24, 24, C.muted, 5)

return
end

local optimistic = ctx.queueToggle ~= nil and entry.power ~= "manager"
local check
check = V.Check(parent, x, y, 24, entry.remove, function()
if optimistic then
ctx.queueToggle(entry)

return
end


check:SetChecked(entry.remove == true)
ctx.submitImmediate(entry)
end, true)
check:SetTooltip(entry.title .. " · " .. entry.scope)
registerCheckWidget(ctx, entry.index, check, entry, labelNode)
end

local function toggleAll(ctx, parent, x, y, listEntries)
if not istable(listEntries) then
V.Label(parent, "—", "meta", x, y, 24, 24, C.muted, 5)

return
end

local valid, seen = {}, {}

for _, entry in ipairs(listEntries) do
if istable(entry) and entry.index and not seen[entry.index] then
seen[entry.index] = true
valid[#valid + 1] = entry
end
end

if #valid == 0 then
V.Label(parent, "—", "meta", x, y, 24, 24, C.muted, 5)

return
end

local function inspect()
local toCheck = {}

for _, entry in ipairs(valid) do
if not entry.remove then
toCheck[#toCheck + 1] = entry
end
end

return #toCheck == 0, toCheck
end

local initialAll, initialToCheck = inspect()
local check
check = V.Check(parent, x, y, 24, initialAll, function()
local allChecked, toCheck = inspect()
local targets = allChecked and valid or toCheck

if ctx.queueBatch then
ctx.queueBatch(targets)

return
end

check:SetChecked(allChecked)

if #targets == 1 then
ctx.submitImmediate(targets[1])
elseif ctx.submitBatch then
ctx.submitBatch(targets)
end
end, true)

local function refreshSelectAll()
if not IsValid(check) then return end

local allChecked, toCheck = inspect()
check:SetChecked(allChecked)
local tip = allChecked and ("Tout décocher (" .. #valid .. ")")
or ("Tout cocher (" .. #toCheck .. ")")
check:SetTooltip(tip)
end

local tip = initialAll and ("Tout décocher (" .. #valid .. ")")
or ("Tout cocher (" .. #initialToCheck .. ")")
check:SetTooltip(tip)

if ctx.widgets then
ctx.widgets.selectAlls[#ctx.widgets.selectAlls + 1] = refreshSelectAll
end
end

local function orderOf(key)
local item = catalog.units[key] or catalog.posts[key]
return item and item.order or 999
end

local function sorted(a, b)
if a.order == b.order then return a.title < b.title end
return a.order < b.order
end

local function collect(rows)
local data = {commands = {}, groups = {}, units = {}, certificates = {}, medals = {}, access = {}}
local byMedal, byCert = {}, {}
for i, entry in ipairs(rows) do
entry.index = i
local power, area, detail = entry.power, entry.area, entry.detail
if power == "promote" then
local key, limit = detail:match("^(.+):(%d+)$")
local rankID = tonumber(limit) or 0
local group = Ranks.Groups[key]

if key then
local list = data.groups[key] or {}
data.groups[key] = list
local rank = group and group.ranks[rankID]
list[#list + 1] = {
label = rank and rank.name or ("#" .. limit),
value = i,
rankID = rankID,
active = entry.remove == true,
locked = entry.locked == true,
}
end
elseif power == "manager" or power == "award" then
data.commands[power] = entry
elseif power == "admit" then
entry.order = orderOf(detail)
data.units[#data.units + 1] = entry
elseif power == "train" or power == "revoke" or power == "earned" or power == "general" or power == "general_revoke" then
local key = detail or "*"
local cert = byCert[key]
if not cert then
local title = detail and entry.title:gsub("^.- · ", "") or "Tous les brevets"
cert = {id = key, title = title}
byCert[key] = cert
data.certificates[#data.certificates + 1] = cert
end
if power == "earned" then
cert.earned = entry
else
cert[area] = cert[area] or {}
cert[area][power] = entry
end
elseif entry.family then
local medal = byMedal[entry.family]
if not medal then
medal = {id = entry.family, title = entry.title:match("^(.-) · ") or entry.title, variants = {}}
byMedal[entry.family] = medal
data.medals[#data.medals + 1] = medal
end
local text = entry.title:match(" · (.+)$") or "Unique"
local held = entry.remove == true
medal.held = medal.held or held
medal.variants[#medal.variants + 1] = {
label = text:gsub("^%l", string.upper) .. (held and " · obtenue" or ""),
value = i,
held = held,
}
elseif area and entry.subject and power then
local set = data.access[area] or {}
data.access[area] = set
local id = entry.subject
local post = area == "job" and catalog.posts[id]
local title = post and post.role.name or entry.title:gsub("^.- · ", "")
local item = set[id] or {
id = id, title = title, order = orderOf(id), post = post,
regiment = entry.regiment, short = entry.regiment and unitName(entry.regiment) or nil,
}
if not item.regiment and entry.regiment then
item.regiment = entry.regiment
item.short = unitName(entry.regiment)
end
set[id] = item
item[power] = entry
end
end
table.sort(data.units, sorted)

for _, list in pairs(data.groups) do
table.sort(list, function(a, b)
if a.rankID ~= b.rankID then return a.rankID < b.rankID end

return a.value < b.value
end)
end

return data
end

local GROUP_ORDER = {
france = 1,
fr_gendarmerie = 2,
russie = 3,
}

local function resolveDefaultGroup(member, availableGroups)
if member.group and availableGroups[member.group] then
return member.group
end

local reg = ParadoxMRP.JobRegiments[member.regiment]
local corpsID = reg and reg.corps

if corpsID == "fr_gendarmerie" and availableGroups.fr_gendarmerie then
return "fr_gendarmerie"
end

local corps = corpsID and ParadoxMRP.JobCorps[corpsID]

if corps and availableGroups[corps.faction] then
return corps.faction
end
end

local function admissions(ctx, body)
local data, state, u = ctx.data, ctx.state, ctx.u
local hasCommand = next(data.commands) or next(data.groups)

if hasCommand then V.Label(body, "COMMANDEMENT", "heading", 32, 24, 410, 52) end

local groups = {}

for key in pairs(data.groups) do
local group = Ranks.Groups[key]
groups[#groups + 1] = {
label = group and group.name or key,
value = key,
order = GROUP_ORDER[key] or 100,
}
end

table.sort(groups, function(a, b)
if a.order ~= b.order then return a.order < b.order end

return a.value < b.value
end)

if #groups > 1 then
if not data.groups[state.group] then
state.group = resolveDefaultGroup(ctx.member, data.groups) or groups[1].value
end

V.Label(body, "Catégorie de grades", "meta", 648, 18, 224, 52, C.muted, 6)
V.Select(body, 888, 18, 344, 52, groups, state.group, function(id)
state.group = id
ctx.redraw()
end)
else
state.group = groups[1] and groups[1].value
local corps = ParadoxMRP.JobRegiments[ctx.member.regiment]
local faction = corps and ParadoxMRP.Factions[ParadoxMRP.JobCorps[corps.corps].faction]
V.Label(body, faction and upper(faction.country) or "", "meta", 720, 24, 512, 52, C.muted, 6)
end

for i, power in ipairs({"manager", "award"}) do
local entry = data.commands[power]

if entry then
local panel = V.Panel(body, 32 + (i - 1) * 360, 84, 344, 78, card)
toggle(ctx, panel, 24, 27, entry)
V.Label(panel, entry.title, "text18", 68, 0, 268, 78)
end
end

local choices = data.groups[state.group]

if choices and #choices > 0 then
local panel = V.Panel(body, 752, 84, 480, 78, card)
local activeChoice
local locked = false

for _, opt in ipairs(choices) do
if opt.active then activeChoice = opt end
if opt.locked then locked = true end
end

state.promoChoice = state.promoChoice or {}
local remembered = state.promoChoice[state.group]
local selected

if activeChoice then
selected = activeChoice.value
else
for _, opt in ipairs(choices) do
if opt.value == remembered then
selected = remembered

break
end
end
end

selected = selected or choices[1].value
state.promoChoice[state.group] = selected

local isChecked = activeChoice ~= nil
local check
check = V.Check(panel, 24, 27, 24, isChecked, function()
check:SetChecked(isChecked)

if locked then return end

if activeChoice then
ctx.submitImmediate(ctx.view.rows[activeChoice.value])
else
ctx.submitImmediate(ctx.view.rows[selected])
end
end, not locked)

local tip = locked and "Mandat administratif (SuperAdmin)"
or (isChecked and "Décocher pour révoquer le plafond de promotion"
or "Cocher pour activer le plafond de promotion sélectionné")
check:SetTooltip(tip)
V.Label(panel, "Promouvoir jusqu’à", "text18", 68, 0, 196, 78)

local pick = V.Select(panel, 264, 13, 202, 52, choices, selected, function(id)
if locked then return end

selected = id
state.promoChoice[state.group] = id

if activeChoice and id ~= activeChoice.value then
ctx.submitImmediate(ctx.view.rows[id])
end
end)
pick:SetEnabled(not locked)

if locked then
pick:SetTooltip("Mandat administratif (SuperAdmin)")
end
end

if #data.units == 0 then return end

local top = hasCommand and 200 or 24
V.Label(body, "MANDATS D'ADMISSION (DÉLÉGATION)", "heading", 32, top, 760, 52)
V.Label(body, "Tout sélectionner", "meta", 972, top, 200, 52, C.gold, 6)
toggleAll(ctx, body, 1180, top + 14, data.units)
local perColumn = math.ceil(#data.units / 2)
local h = math.min(72, math.floor(360 / perColumn))

for i, entry in ipairs(data.units) do
local x = i > perColumn and 648 or 32
local panel = row(body, x, top + 54 + ((i - 1) % perColumn) * h, 584, h, function()
return entry.remove
end)
crest(panel, 18, (h - 44) / 2, 44, entry.detail)
local unitLabel = label(panel, entry.scope, "action", 82, 0, 420, h, entry.remove and C.text or C.muted, 4, u)
toggle(ctx, panel, 532, (h - 24) / 2, entry, unitLabel)
end
end

local function filtered(ctx, body, entries, size, placeholder, drawList, wide)
local state = ctx.state
local list = V.Panel(body, 32, 116, wide and 672 or 1200, 504)
local function show(page)
list:Clear()
local result = {}
local query = upper(string.Trim(state.query or ""))
for _, item in ipairs(entries) do
if upper(item.title .. " " .. (item.short or "")):find(query, 1, true) then result[#result + 1] = item end
end
local pages = math.max(1, math.ceil(#result / size))
state.page = math.Clamp(page or 1, 1, pages)
local first = (state.page - 1) * size
local items = {}
for i = first + 1, math.min(first + size, #result) do items[#items + 1] = result[i] end
if #items == 0 then V.Label(list, "Aucun résultat", "text18", 0, 88, 510, 48, C.muted) end
drawList(list, items, result)
if pages > 1 then V.Pager(list, 0, 448, wide and 672 or 1200, state.page, pages, show) end
end
local syncingSearch = false
local search = V.Search(
body,
wide and 32 or ctx.state.tab == "MÉDAILLES" and 890 or 618,
wide and 116 or 30,
wide and 672 or 342,
52,
placeholder,
function(text)
if syncingSearch then return end

state.query = text
show(1)
end
)
local initial = state.page

if state.query and state.query ~= "" then
syncingSearch = true
search:SetValue(state.query)
syncingSearch = false
end

show(initial)
end

local powers = {"wh", "bl", "wh_add", "wh_remove", "bl_add", "bl_remove"}
local labels = {"Liste blanche", "Liste noire", "Ajouter WH", "Retirer WH", "Ajouter BL", "Retirer BL"}
local axis = {490, 640, 782, 901, 1021, 1140}
local function jobIcon(parent, material)
if material:IsError() then return end
icon(parent, 14, 7, 62, 34, function(w, h)
surface.SetMaterial(material)
surface.SetDrawColor(color_white)
surface.DrawTexturedRect(0, 0, w, h)
end)
end

local function paintSelectAllBorder(_, w, h)
R.Rect(0, 0, w, 1, 0, C.divider)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

local function populateCertSelectAll(ctx, bar, area, allFiltered)
local earnedList, trainList, revokeList = {}, {}, {}

for _, item in ipairs(allFiltered) do
local scope = item[area]

if item.earned then
earnedList[#earnedList + 1] = item.earned
end

if scope then
local trainEntry = scope.train or scope.general
local revokeEntry = scope.revoke or scope.general_revoke

if trainEntry then trainList[#trainList + 1] = trainEntry end
if revokeEntry then revokeList[#revokeList + 1] = revokeEntry end
end
end

toggleAll(ctx, bar, 788, 7, earnedList)
toggleAll(ctx, bar, 948, 7, trainList)
toggleAll(ctx, bar, 1108, 7, revokeList)
end

local function populateJobSelectAll(ctx, bar, allFiltered)
for k, power in ipairs(powers) do
local colEntries = {}

for _, item in ipairs(allFiltered) do
if item[power] then
colEntries[#colEntries + 1] = item[power]
end
end

toggleAll(ctx, bar, axis[k] - 12, 7, colEntries)
end
end

local function buildSelectAllBar(ctx, list, certificates, area, allFiltered)
local barY = certificates and 12 or 28
local labelW = certificates and 686 or 394
local bar = V.Panel(list, 0, barY, 1200, 38, card)
bar.PaintOver = paintSelectAllBorder
V.Label(bar, "Tout sélectionner (" .. #allFiltered .. ")", "meta", 16, 0, labelW, 38, C.gold, 4)

if certificates then
populateCertSelectAll(ctx, bar, area, allFiltered)
else
populateJobSelectAll(ctx, bar, allFiltered)
end
end

local function matrix(ctx, body, certificates)
local state, data, u = ctx.state, ctx.data, ctx.u
local choices, entries = {}, {}
local isJobArea = false
if certificates then
choices = {{value = "regiment", label = "Portée · " .. unitName(ctx.member.regiment)}, {value = "faction", label = "Portée · faction"}}
state.area = state.area or "regiment"
entries = data.certificates
else
if data.access.job then
local units, seen = {}, {}
for _, item in pairs(data.access.job) do
local regID = item.regiment
if regID and not seen[regID] then
seen[regID] = true
units[#units + 1] = {id = regID, label = unitName(regID), order = orderOf(regID)}
end
end
table.sort(units, function(a, b)
if a.order == b.order then return a.label < b.label end
return a.order < b.order
end)
if #units > 1 then
choices[#choices + 1] = {value = "job:*", label = "Tous les régiments"}
end
for _, reg in ipairs(units) do
choices[#choices + 1] = {value = "job:" .. reg.id, label = reg.label}
end
end
for i, area in ipairs({"regiment", "category", "faction"}) do
if data.access[area] then
local names = {"Régiments", "Catégories", "Faction"}
choices[#choices + 1] = {value = area, label = names[i]}
end
end
if not choices[1] then return end
local found = false
for _, opt in ipairs(choices) do
if opt.value == state.area then found = true break end
end
if not found then state.area = choices[1].value end
if state.area:sub(1, 4) == "job:" then
isJobArea = true
local filterReg = state.area:sub(5)
for _, item in pairs(data.access.job) do
if filterReg == "*" or item.regiment == filterReg then
entries[#entries + 1] = item
end
end
table.sort(entries, function(a, b)
local oa, ob = orderOf(a.regiment), orderOf(b.regiment)
if oa ~= ob then return oa < ob end
return sorted(a, b)
end)
else
for _, item in pairs(data.access[state.area]) do entries[#entries + 1] = item end
table.sort(entries, sorted)
end
end
V.Label(body, certificates and "BREVETS" or "GESTION DES WHITELISTS", "heading", 32, 30, 550, 52)
V.Select(body, 976, 30, 256, 52, choices, state.area, function(value)
state.area, state.page = value, 1
ctx.redraw()
end)
if certificates then
V.Label(body, "INTITULÉ", "section", 32, 92, 480, 32, C.muted)
for i, title in ipairs({"OBTENU", "PEUT FORMER", "PEUT RETIRER"}) do
V.Label(body, title, "section", 752 + (i - 1) * 160, 92, 160, 32, C.muted, 5)
end
else
V.Label(body, "ACCÈS PERSONNEL", "section", 447, 84, 300, 28, C.text, 5)
V.Label(body, "GESTION DES ACCÈS", "section", 755, 84, 474, 28, C.text, 5)
for i, title in ipairs(labels) do
V.Label(body, title, "body", axis[i] - 48, 112, 160, 28, C.muted, 5)
end
end

local pageSize = certificates and 5 or 7
local searchHint = certificates and "Rechercher un brevet" or "Rechercher une whitelist"

filtered(ctx, body, entries, pageSize, searchHint, function(list, items, allFiltered)
if ctx.widgets then
ctx.widgets.checks = {}
ctx.widgets.selectAlls = {}
end

if #allFiltered > 0 then
buildSelectAllBar(ctx, list, certificates, state.area, allFiltered)
end

for i, item in ipairs(items) do
if certificates then
local scope = item[state.area] or {}
local line = row(list, 0, 56 + (i - 1) * 68, 1200, 68, function()
return item.earned and item.earned.remove
end)
if item.id ~= "*" then
icon(line, 12, 4, 60, 60, function(w, h) V.Award("certificate", item.id, 0, 0, w, h) end)
end
label(line, item.title, "text18", 94, 0, 608, 68, C.text, 4, u)
toggle(ctx, line, 788, 22, item.earned)
toggle(ctx, line, 948, 22, scope.train or scope.general)
toggle(ctx, line, 1108, 22, scope.revoke or scope.general_revoke)
else
local line = row(list, 0, 70 + (i - 1) * 48, 1200, 48, function()
return item.wh and item.wh.remove
end)
if item.post then
jobIcon(line, item.post.role.icon)
elseif state.area == "regiment" then
crest(line, 22, 4, 40, item.id)
elseif isJobArea and item.regiment then
crest(line, 22, 4, 40, item.regiment)
end
local rowTitle = isJobArea and item.short and (item.title .. " · " .. item.short) or item.title
label(line, rowTitle, "action", 96, 0, 314, 48, C.text, 4, u)
for k, power in ipairs(powers) do toggle(ctx, line, axis[k] - 12, 12, item[power]) end
end
end
end)
end

local function medalIcon(id, variant)
return function(x, y, w, h) V.Award("medal", id, x, y, w, h, variant) end
end

local function medals(ctx, body)
local state, u, member = ctx.state, ctx.u, ctx.member
V.Label(body, "DÉCORATIONS", "heading", 32, 30, 550, 52)
local preview = V.Panel(body, 760, 116, 472, 496, card)
local function selectMedal(medal)
preview:Clear()
state.medal = medal.id
local selected = medal.variants[1].value


for _, variant in ipairs(medal.variants) do
if variant.held then selected = variant.value end
end

local function draw(w, h) V.Award("medal", medal.id, 0, 0, w, h, ctx.view.rows[selected].variant) end
icon(preview, 86, 62, 300, 75, draw)
label(preview, medal.title, "f4Crest", 20, 162, 432, 64, C.text, 5, u)
V.Label(preview, "ÉCHELON", "section", 32, 235, 260, 34, C.muted)
local action

local function syncAction()
local held = ctx.view.rows[selected].remove == true
action:SetText(held and "RETIRER" or "ATTRIBUER")
action.paradoxVariant = held and "danger" or "primary"
end

V.Select(preview, 32, 272, 408, 52, medal.variants, selected, function(id)
selected = id
syncAction()
end)
crest(preview, 32, 359, 36, member.regiment)
label(preview, member.name, "action", 82, 348, 340, 58, C.text, 4, u)
action = V.Button(preview, "ATTRIBUER", 32, 412, 408, 52, "primary", function()
local entry = ctx.view.rows[selected]
local title = entry.remove and "RETIRER LA MÉDAILLE ?" or "ATTRIBUER LA MÉDAILLE ?"
V.Confirm(title, member.name, entry.title, function()
if IsValid(preview) then ctx.submitImmediate(entry) end
end, medalIcon(medal.id, entry.variant))
end)
syncAction()
end
filtered(ctx, body, ctx.data.medals, 7, "Rechercher une médaille", function(list, items)
local selected = items[1]
for _, medal in ipairs(items) do if state.medal == medal.id then selected = medal end end
if not selected then return preview:Clear() end
selectMedal(selected)
for i, medal in ipairs(items) do
local line = row(list, 0, (i - 1) * 64, 696, 60, false, function() selectMedal(medal) end)
line.PaintOver = function(_, w, h)
if state.medal == medal.id then R.Outline(0, 0, w, h, 0, C.gold, 1) end
end
icon(line, 18, 18, 100, 25, function(w, h) V.Award("medal", medal.id, 0, 0, w, h) end)
label(line, medal.title, "text18", 142, 0, medal.held and 420 or 532, 60, C.text, 4, u):SetMouseInputEnabled(false)

if medal.held then
V.Label(line, "OBTENUE", "meta", 574, 0, 104, 60, C.gold, 6)
end
end
end)
preview:SetZPos(2)
end

local pending
net.Receive("ParadoxMRP:OfficerSetRank", function()
local actor, target = net.ReadUInt(32), net.ReadUInt(32)
local groupID, rankID = net.ReadString(), net.ReadUInt(8)
local item = pending
if not item or not IsValid(item.overlay) or item.overlay ~= CL.overlay or CL.activeTabID ~= "members"
or actor ~= LocalPlayer():GetCharID() or item.member.id ~= target
or item.group ~= groupID or item.rank.id ~= rankID then return end
pending = nil
V.Confirm(item.demote and "RÉTROGRADATION VALIDÉE" or "NOMINATION VALIDÉE", item.member.name,
item.rank.name .. "   /   " .. unitName(item.member.regiment), nil, function(x, y, w, h)
V.Crest(item.member.regiment, x + (w - h) / 2, y, h)
end)
end)

local function nomination(ctx, body)
local member, state, u = ctx.member, ctx.state, ctx.u
local actor, target = LocalPlayer(), member.player
if not IsValid(target) or target:GetCharID() ~= member.id then return end
local active, activeGroup = Ranks.GetPlayerRank(target)
local groupID = ctx.admin and state.ladder or activeGroup
if not Ranks.Groups[groupID] then groupID = activeGroup end
local group = Ranks.Groups[groupID]
if not group then return end
local current = groupID == activeGroup and active or nil
V.Label(body, "NOMINATION", "heading", 32, 28, 590, 52)
if ctx.admin then
local targetChar = target:GetChar()
local targetFaction = targetChar and targetChar:GetFaction() or nil
local options, valid = {}, {}
for key, item in SortedPairs(Ranks.Groups) do
if targetFaction and item.faction == targetFaction then
options[#options + 1] = {label = item.name, value = key}
valid[key] = true
end
end
if #options == 0 then
for key, item in SortedPairs(Ranks.Groups) do
options[#options + 1] = {label = item.name, value = key}
valid[key] = true
end
end
if not valid[groupID] and options[1] then
groupID = valid[activeGroup] and activeGroup or options[1].value
group = Ranks.Groups[groupID]
current = groupID == activeGroup and active or nil
end
V.Select(body, 816, 25, 416, 52, options, groupID, function(value)
state.ladder, state.page, state.query = value, 1, nil
ctx.redraw()
end)
else
label(body, upper(group.name), "meta", 616, 28, 616, 52, C.muted, 6, u)
end
local choices = {}
for i, rank in ipairs(group.ranks) do
if rank ~= current and Ranks.CanOfficerChangeRank(actor, target, i, groupID) then
choices[#choices + 1] = {id = i, title = rank.name, short = rank.short, rank = rank}
end
end
local preview = V.Panel(body, 744, 116, 488, 486, card)
crest(preview, 192, 22, 104, member.regiment)
label(preview, upper(member.name), "heading", 18, 136, 452, 56, C.text, 5, u)
local done, maxSteps, ready = Ranks.GetPlayerEchelon(target)
local status = ready and "Éligible à la nomination" or ("Échelon " .. done .. " / " .. maxSteps)
V.Label(preview, current and status or group.name, "body", 20, 192, 448, 32, C.muted, 5)
local summary = V.Label(preview, "", "action", 20, 232, 448, 52, C.gold, 5)
local reason = UI.TextEntry(preview)
reason:Dock(NODOCK)
reason:SetPos(u(24), u(292))
reason:SetSize(u(440), u(44))
reason.Entry:SetPlaceholderText("Motif facultatif")
local archive = false
local check = V.Check(preview, 26, 354, 24, false, function(value) archive = value end, true)
local hint = V.Label(preview, "Restaurer l’archive", "body", 66, 346, 380, 40)
V.Button(preview, "ANNULER", 24, 408, 158, 52, "secondary", function()
state.tab, state.page, state.query = nil, 1, nil
if ctx.hasTabs then ctx.redraw() else ctx.back() end
end)
local selected
local apply = V.Button(preview, "NOMMER", 198, 408, 266, 52, "primary", function()
if not selected or not IsValid(target) or target:GetCharID() ~= member.id
or actor:GetCharID() ~= ctx.view.character or not Ranks.CanOfficerChangeRank(actor, target, selected.id, groupID) then return end
local demote = current and current.id > selected.id
local message = string.Trim(reason.Entry:GetValue())
if #message > 120 then return chat.AddText(C.danger, "Le motif dépasse 120 octets.") end
local function send()
if not IsValid(body) or not IsValid(target) or target:GetCharID() ~= member.id or actor:GetCharID() ~= ctx.view.character then return end
if not Ranks.CanOfficerChangeRank(actor, target, selected.id, groupID) then return end
pending = {overlay = CL.overlay, member = member, rank = selected, group = groupID, demote = demote}
net.Start("ParadoxMRP:OfficerSetRank")
net.WriteEntity(target)
net.WriteString(groupID)
net.WriteUInt(selected.id, 8)
net.WriteString(message)
net.WriteBool(demote and archive or false)
net.SendToServer()
end
if demote then V.Confirm("RÉTROGRADER ?", member.name, selected.name, send) else send() end
end)
local function pick(entry)
selected = entry and entry.rank
local demote = selected and current and current.id > selected.id or false
check:SetVisible(demote)
hint:SetVisible(demote)
apply:SetEnabled(selected ~= nil)
apply:SetText(demote and "RÉTROGRADER" or "NOMMER")
apply.paradoxVariant = demote and "danger" or "primary"
local text = #choices == 0 and "Aucun grade accessible" or "Sélectionnez un grade"
if selected then text = (current and current.short or "—") .. "   ›   " .. selected.name end
summary:SetText(T.FitText(text, T.Font("action"), u(448)))
end
filtered(ctx, body, choices, 7, "Rechercher un grade", function(list, items)

local following
for _, item in ipairs(items) do
if current and item.id == current.id + 1 then following = item break end
end
pick(following)
for i, item in ipairs(items) do
local line = row(list, 0, 68 + (i - 1) * 53, 672, 50, false, function() pick(item) end)
line.PaintOver = function(_, w, h)
if selected == item.rank then R.Outline(0, 0, w, h, 0, C.gold, 1) end
end
mark(line, 14, 6, 38, member, groupID, item.rank)
V.Label(line, item.short, "meta", 74, 0, 104, 50, C.muted):SetMouseInputEnabled(false)
label(line, item.title, "action", 192, 0, 464, 50, C.text, 4, u):SetMouseInputEnabled(false)
end
end, true)
preview:SetZPos(2)
end

local function buildCopyEmailButton(parent, email, x, y, w, h, variant)
local hasEmail = isstring(email) and string.Trim(email) ~= ""
local btn
btn = V.Button(parent, "COPIER E-MAIL", x, y, w, h, variant or "secondary", function()
if not hasEmail then return end

SetClipboardText(email)
chat.AddText(C.gold, "[MRBS] Adresse e-mail copiée : " .. email)
btn:SetText("COPIÉ !")
timer.Simple(1.5, function()
if IsValid(btn) then btn:SetText("COPIER E-MAIL") end
end)
end)
btn:SetEnabled(hasEmail)
btn:SetTooltip(hasEmail and ("Copier " .. email) or "Aucune adresse e-mail renseignée")

return btn
end

local function buildFicheInfo(ctx)
local member = ctx.member
local details = ctx.view and ctx.view.memberDetails
local regDef = ParadoxMRP.JobRegiments[member.regiment]
local corpsDef = regDef and ParadoxMRP.JobCorps[regDef.corps]
local facID = (details and details.faction) or member.faction or (corpsDef and corpsDef.faction) or ""
local facDef = ParadoxMRP.Factions and ParadoxMRP.Factions[facID]
local groupDef = member.group and Ranks.Groups[member.group]

return {
name = (details and details.name) or member.name or "—",
nick = (details and details.nick) or (member.nick ~= "" and member.nick) or "—",
matricule = (details and details.matricule) or (member.matricule ~= "" and member.matricule) or "—",
email = (details and details.email) or member.email or "",
factionName = (details and details.factionName) or (facDef and facDef.country) or facID or "—",
regimentName = (details and details.regimentName) or (regDef and regDef.name) or member.regiment or "—",
rankName = (details and details.rankName) or (member.rank and member.rank.name) or "—",
rankGroupName = (details and details.rankGroupName) or (groupDef and groupDef.name) or "—",
roles = (details and istable(details.roles) and details.roles)
or (istable(member.roles) and member.roles) or {},
whitelists = details and istable(details.whitelists) and details.whitelists or {},
certificates = details and istable(details.certificates) and details.certificates or {},
medals = details and istable(details.medals) and details.medals or {},
hasDetails = istable(details),
}
end

local function buildFicheListCard(body, u, x, y, w, h, title, items, emptyText, isMedals)
local box = V.Panel(body, x, y, w, h, card)
V.Label(box, title .. " (" .. #items .. ")", "section", 18, 10, w - 36, 30, C.gold)
V.Panel(box, 18, 44, w - 36, 1, C.divider)
local scroll = ParadoxMRP.F4._cl.scroll(box, u(10), u(52), u(w - 20), u(h - 62))
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)

if #items == 0 then
local empty = vgui.Create("EditablePanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(48))
V.Label(empty, emptyText, "meta", 10, 8, w - 40, 32, C.muted)

return
end

for i, item in ipairs(items) do
local entry = vgui.Create("EditablePanel", canvas)
entry:Dock(TOP)
entry:SetTall(u(38))
local rowBg = i % 2 == 0 and paper or nil
local text = isMedals and item.title or item
local textX = isMedals and 68 or 12
local fitted = T.FitText(text, T.Font("body"), u(w - 36 - textX))

if fitted ~= text then entry:SetTooltip(text) end

entry.Paint = function(_, pw, ph)
if rowBg then R.Rect(0, 0, pw, ph, 0, rowBg) end

if isMedals then
V.Award("medal", item.id, u(10), u(10), u(48), u(18), item.variant)
end

T.DrawText(fitted, "body", u(textX), ph / 2, C.text, 0, 1)
end
end
end

local function fiche(ctx, body)
local u = ctx.u
local info = buildFicheInfo(ctx)
local idCard = V.Panel(body, 28, 20, 740, 232, card)
V.Label(idCard, "IDENTITÉ & AFFECTATION", "section", 20, 10, 420, 30, C.gold)
V.Panel(idCard, 20, 44, 700, 1, C.divider)

local function field(fx, fy, fw, captionText, valueText)
V.Label(idCard, captionText, "meta", fx, fy, 118, 30, C.muted)
label(idCard, valueText, "body", fx + 120, fy, fw - 120, 30, C.text, 4, u)
end

field(20, 50, 340, "Nom RP", info.name)
field(376, 50, 344, "Faction", info.factionName)
field(20, 82, 340, "Pseudo Steam", info.nick)
field(376, 82, 344, "Régiment", info.regimentName)
field(20, 114, 340, "Matricule", info.matricule)
field(376, 114, 344, "Grade", info.rankName)
field(20, 146, 340, "Catégorie", info.rankGroupName)
V.Panel(idCard, 20, 180, 700, 1, C.divider)
V.Label(idCard, "E-mail", "meta", 20, 188, 92, 36, C.muted)
local emailDisplay = info.email ~= "" and info.email or "Non renseignée"
local emailColor = info.email ~= "" and C.text or C.muted
label(idCard, emailDisplay, "body", 116, 188, 428, 36, emailColor, 4, u)
buildCopyEmailButton(idCard, info.email, 556, 187, 164, 38, "secondary")

buildFicheListCard(
body, u, 788, 20, 448, 232,
"FONCTIONS & HABILITATIONS",
info.roles,
"Aucune fonction / habilitation active",
false
)

local noDetailMsg = info.hasDetails and "Aucune whitelist attribuée" or "Réservé aux dossiers d'habilitation"
local noCertMsg = info.hasDetails and "Aucun brevet obtenu" or "Réservé aux dossiers d'habilitation"
local noMedalMsg = info.hasDetails and "Aucune médaille obtenue" or "Réservé aux dossiers d'habilitation"
buildFicheListCard(body, u, 28, 272, 388, 344, "WHITELISTS ATTRIBUÉES", info.whitelists, noDetailMsg, false)
buildFicheListCard(body, u, 436, 272, 388, 344, "BREVETS OBTENUS", info.certificates, noCertMsg, false)
buildFicheListCard(body, u, 844, 272, 392, 344, "MÉDAILLES OBTENUES", info.medals, noMedalMsg, true)
end

local function career(ctx, body)
local target = ctx.member.player
local details = ctx.view and ctx.view.memberDetails

if not IsValid(target) or target:GetCharID() ~= ctx.member.id then
V.Label(body, "Joueur déconnecté", "text18", 32, 28, 1000, 48, C.muted)

return
end

CL.BuildMemberCareer(body, ctx.u, target, details and details.serviceProgress)
end

local function syncWidgetList(list)
for _, w in ipairs(list) do
if IsValid(w.check) then
w.check:SetChecked(w.entry.remove == true)
end

if IsValid(w.label) then
w.label:SetTextColor(w.entry.remove and C.text or C.muted)
end
end
end

function CL.RenderDossier(parent, u, member, view, state, submit, back, admin, submitBatch, helpers)
local data = collect(view.rows)
local ctx = {
data = data,
member = member,
view = view,
state = state,
u = u,
submit = submit,
submitImmediate = helpers and helpers.submitImmediate or submit,
queueToggle = helpers and helpers.queueToggle or nil,
queueBatch = helpers and helpers.queueBatch or nil,
submitBatch = submitBatch,
back = back,
admin = admin,
widgets = {checks = {}, selectAlls = {}},
}

local function syncWidgets(onlyIndex)
if not ctx.widgets then return end

if onlyIndex then
local list = ctx.widgets.checks[onlyIndex]

if list then syncWidgetList(list) end
else
for _, list in pairs(ctx.widgets.checks) do
syncWidgetList(list)
end
end

for _, refreshAll in ipairs(ctx.widgets.selectAlls) do
refreshAll()
end
end

if helpers and helpers.bindWidgets then
helpers.bindWidgets(syncWidgets)
end

local function redraw()
ctx.widgets = {checks = {}, selectAlls = {}}
CL.refreshMemberProgress = nil
parent:Clear()
local details = view.memberDetails
local memberEmail = (details and isstring(details.email) and details.email)
or (isstring(member.email) and member.email) or ""
local hasEmail = string.Trim(memberEmail) ~= ""
local headerW = member.command and (hasEmail and 764 or 912) or (hasEmail and 912 or 1120)
crest(parent, 0, 8, 92, member.regiment)
label(parent, upper(member.name), "headline", 108, 6, headerW, 66, C.text, 4, u)
local unit = ParadoxMRP.JobRegiments[member.regiment]
local info = (member.rank and member.rank.name .. "   /   " or "") .. (unit and unit.name or "")
label(parent, info, "text18", 108, 62, headerW, 40, C.muted, 4, u)

if hasEmail then
local emailX = member.command and 888 or 1082
buildCopyEmailButton(parent, memberEmail, emailX, 27, 182, 52, "secondary")
end

local tabs = {"FICHE"}

if member.rank and IsValid(member.player) then tabs[#tabs + 1] = "CARRIÈRE" end
if next(data.commands) or next(data.groups) or #data.units > 0 then tabs[#tabs + 1] = "HABILITATIONS" end
if next(data.access) then tabs[#tabs + 1] = "WHITELISTS" end
if #data.certificates > 0 then tabs[#tabs + 1] = "BREVETS" end
if #data.medals > 0 then tabs[#tabs + 1] = "MÉDAILLES" end

ctx.hasTabs = #tabs > 0

local function pick(tab)
state.tab, state.area, state.page, state.query = tab, nil, 1, nil
redraw()
end

if member.command then
V.Button(parent, "NOMMER", 1082, 27, 182, 52, "primary", function() pick("NOMMER") end)
end

local found = false

for _, tab in ipairs(tabs) do
if state.tab == tab then
found = true

break
end
end

if not (state.tab == "NOMMER" and member.command) and not found then
state.tab, state.area = tabs[1], nil
end

local x = 0

for _, tab in ipairs(tabs) do
local width = tab == "HABILITATIONS" and 216 or (tab == "FICHE" and 148 or 180)
V.Tab(parent, tab, x, 118, width, 70, state.tab == tab, function() pick(tab) end)
x = x + width
end

local body = V.Panel(parent, 0, 188, 1264, 636, paper)

if state.tab == "FICHE" then
fiche(ctx, body)
elseif state.tab == "CARRIÈRE" then
career(ctx, body)
elseif state.tab == "HABILITATIONS" then
admissions(ctx, body)
elseif state.tab == "WHITELISTS" or state.tab == "BREVETS" then
matrix(ctx, body, state.tab == "BREVETS")
elseif state.tab == "MÉDAILLES" then
medals(ctx, body)
elseif state.tab == "NOMMER" then
nomination(ctx, body)
else
V.Label(body, "Aucune modification autorisée pour ce dossier", "text18", 32, 28, 1000, 48, C.muted)
end
end
ctx.redraw = redraw
redraw()
if view.receipt then
V.Confirm(view.receipt.held and "MÉDAILLE RETIRÉE" or "MÉDAILLE ATTRIBUÉE", member.name, view.receipt.title, nil, medalIcon(view.receipt.family, view.receipt.variant))
view.receipt = nil
end
end

