-- oink.industries
-- lua source: @militaryrp/gamemode/modules/f4menu/cl_f4_views_main.lua
local UI, T = Paradox.UI, ParadoxMRP.UI
local C, R = UI.Theme.colors, UI.Renderer
local S = ParadoxMRP.F4._cl
local catalog = T.UnitCatalog
local cardTop, cardBottom = T.ThemeSwatch("raised", 242, -1, -1, -1), T.ThemeSwatch("input", 245)
local edge = T.ThemeSwatch("muted", 66, -44, -35, -28)
local blue, green = T.Swatch(52, 104, 144, 245), T.Swatch(97, 124, 69, 245)
local blueEnd, greenEnd = T.Swatch(25, 51, 74, 194), T.Swatch(43, 59, 36, 194)

local function byOrder(a, b)
if a.order == b.order then return a.name < b.name end
return a.order < b.order
end

local function normalize(text)
return (S.upper(text):gsub("É", "E"):gsub("È", "E"):gsub("Ê", "E"):gsub("Ô", "O"):gsub("’", "'"))
end


local function population(faction)
local members = {}

for _, member in player.Iterator() do
local job = S.currentJob(member)

if job and (not faction or job.faction == faction) then members[job] = (members[job] or 0) + 1 end
end

return members
end

local function jobGroups(faction, members, query, freeOnly)
local lookup, groups = {}, {}
for _, job in pairs(Paradox.Jobs) do
if job.faction == faction then

local key = catalog.UnitKey(job)
local unit = ParadoxMRP.JobRegiments[key] or ParadoxMRP.JobCorps[key]
local name = unit and (unit.short or unit.name) or S.regimentName(job)
local post = catalog.posts[job.command]
local role = post and post.role
local label = role and role.name or job:GetName()
local keywords = table.concat({label, job:GetName(), name, S.regimentName(job)}, " ")
local limit, used = job:GetMaxPlayers() or 0, members[job] or 0
if (not freeOnly or limit <= 0 or used < limit) and
(query == "" or string.find(normalize(keywords), query, 1, true)) then
local group = lookup[key]
if not group then
local crest = catalog.units[key]
group = {name = name, fullName = unit and unit.name or name, crest = crest,
order = crest and crest.order or 100, items = {}, corps = not job.regiment}
groups[#groups + 1] = group
lookup[key] = group
end
local quantity = used .. " / " .. (limit > 0 and limit or "∞")
group.items[#group.items + 1] = {
job = job, name = label, title = S.upper(label), role = role, count = used,
description = post and post.description or job:GetDescription() or "",
order = post and post.order or 100, quantity = quantity,
}
end
end
end
table.sort(groups, byOrder)
for _, group in ipairs(groups) do table.sort(group.items, byOrder) end
return groups
end

local function layout(parent, x, y, width, height, u, button)
local panel = button and T.LayoutButton(parent) or vgui.Create("EditablePanel", parent)
panel:SetPos(u(x), u(y))
panel:SetSize(u(width), u(height))
if button then panel:SetText("") end
return panel
end

local function drawDetails(panel, group, item, u, joinJob)
panel:Clear()
local w = panel:GetWide()
local job = item.job
local available = item.status == "available"
local paintTag, width = T.MetaCaption(item.tag)
local heading = item.role and item.role.title or "f4Title46"
if T.TextWidth(item.title, heading) > w then heading = "f4Title40" end
local title = item.title
if T.TextWidth(title, heading) > w then title = T.FitText(title, T.Font(heading), w) end
local caption = T.MetaCaption("ÉQUIPEMENT DE DÉPART")
local kit = job:GetWeapons() or {}
local summary = #kit > 0 and (#kit .. (#kit > 1 and " éléments" or " élément")) or "Aucune dotation spécifique"
local salary = ParadoxMRP.FormatMoney(job:GetSalary(), job.faction)
local function stat(y, icon, key, value)
UI.Icon(icon, 0, u(y - 12), u(24), C.text)
T.DrawText(key, "body", u(36), u(y), C.muted, 0, 1)
T.DrawText(value, "f4Post", u(256), u(y), C.text, 0, 1)
R.Rect(0, u(y + 30), w, 1, 0, C.border)
end
panel.Paint = function()
R.Rect(0, u(2), math.min(w, math.max(u(154), width + u(24))), u(32), 0, available and C.selected or C.raised)
paintTag(u(12), u(18), available and C.goldHover or C.muted)
T.DrawText(title, heading, 0, u(101), C.text, 0, 1)
stat(315, "regiment", group.corps and "Corps" or "Régiment", group.name)
stat(377, "group", "Effectif", item.quantity)
stat(439, "clock", "Solde", salary)
caption(0, u(519), C.muted)
UI.Icon("bag", 0, u(548), u(24), C.text)
T.DrawText(summary, "action", u(36), u(560), C.text, 0, 1)
end
local y = 172
for line in string.gmatch(item.description, "[^\n]+") do
if y >= 284 then break end
S.label(panel, line, "text18", 0, u(y), w, u(28), C.muted):SetTooltip(job:GetDescription() or item.description)
y = y + 28
end
local join = layout(panel, 0, 671, 432, 68, u, true)
join.paradoxVariant = "primary"
join:SetFont(T.Font("action"))
join:SetContentAlignment(4)
join:SetTextInset(u(16), 0)
join:SetText(available and "REJOINDRE" or item.tag)
join:SetEnabled(available)
join.DoClick = function() if available then joinJob(job) end end
end

function S.buildJobsView(body, u)
local ply = LocalPlayer()
local char = ply:GetChar()
local faction = char:GetFaction()
local russian = faction == "russie"
local accent, rowEnd = russian and green or blue, russian and greenEnd or blueEnd
local current = S.currentJob(ply)
local chosen, active = current, nil
local query, freeOnly = "", false
local offset = math.max(0, math.floor((body:GetTall() - u(876)) / 2))
local page = vgui.Create("EditablePanel", body)
page:SetPos(0, offset)
page:SetSize(body:GetWide(), u(876))
local preview = layout(page, 800, 69, 592, 716, u)
local listHeight = 700
local list = layout(page, 0, 124, 304, listHeight, u)
local grid = layout(page, 328, 184, 520, 632, u)
local detail = layout(page, 1344, 77, 432, 740, u)
S.label(page, "RÉGIMENTS", "headline", 0, u(43), u(304), u(56))
local search = UI.SearchEntry(page, "Rechercher un métier", true)
local frame = search:GetParent()
frame:Dock(NODOCK)
frame:SetPos(u(328), u(42))
frame:SetSize(u(520), u(56))
T.StyleSearch(frame, u)
local free = UI.Create("DCheckBoxLabel", page)
free:SetPos(u(328), u(116))
free.paradoxDirect = false
free:SetFont(T.Font("body"))
free:SetText("Places libres uniquement")
free:SetSize(u(338), u(40))
free.PerformLayout = function(self, _, height)
self.Button:SetSize(u(28), u(28))
self.Button:SetPos(0, math.floor((height - u(28)) / 2))
self.Label:SizeToContents()
self.Label:SetPos(u(40), math.floor((height - self.Label:GetTall()) / 2))
end

local model, modelPath
local function previewJob(job)
local path = job == current and ply:GetModel() or ParadoxMRP.ModelForJob(job, char:GetModel())
if IsValid(model) and modelPath == path then return end
if IsValid(model) then model:Remove() end
modelPath = path
model = T.ModelPreview(preview, path, 0, 0, preview:GetWide(), preview:GetTall(),
{interactive = true, bust = true,
skin = ParadoxMRP.Uniforms.FitFaceSkin(job, path, char:GetModel(), ply:GetSkin())})
S.dressPreview(model, ply)
end

local rebuild
local function joinJob(job)
if ply:GetChar() ~= char or chosen ~= job then return end
if S.evaluateJobEligibility(ply, job, population()[job] or 0) ~= "available" then
rebuild()
return
end
RunConsoleCommand("paradoxmrp_job", job:GetID())
ParadoxMRP.F4.Close()
end
local function selectPost(item)
chosen = item.job
previewJob(chosen)
drawDetails(detail, active, item, u, joinJob)
end

local function openGroup(group)
active = group
grid:Clear()
local count = #group.items
local compact = count <= 4
local choice = group.items[1]
local scale = u(192) / 192
grid.Paint = function(_, w)
if compact then
catalog.DrawCrest(group.crest, (w - u(192)) / 2, u(20), scale)
T.DrawText(group.name, "f4Crest", w / 2, u(261), C.text, 1, 1)
end
end
local rows = math.ceil(count / 2)
local height = math.min(149, math.floor(644 / rows) - 12)
for i, item in ipairs(group.items) do
if chosen == item.job then choice = item end
item.status, item.tag = S.evaluateJobEligibility(ply, item.job, item.count)
item.tag = S.upper(item.tag)
local single = count == 1
local wide = i == count and count % 2 == 1
local x = wide and 0 or (i - 1) % 2 * 266
local y = single and 376 or (compact and 312 or 0) + math.floor((i - 1) / 2) * (height + 12)
local button = layout(grid, x, y, wide and 520 or 254, single and 164 or height, u, true)
local locked = item.status ~= "available" and item.status ~= "current"
local font = T.TextWidth(item.title, "f4Post") > button:GetWide() - u(28) and "f4Long" or "f4Post"
button.Paint = function(self, w, h)
local selected = chosen == item.job
local hot = self:IsHovered() or self:HasFocus()
R.Gradient(0, 0, w, h, 0, selected and accent or cardTop,
selected and C.selected or cardBottom, true, self)
R.Outline(0, 0, w, h, 0, selected and C.gold or hot and C.goldHover or edge, selected and u(2) or 1)
if locked or item.status == "current" then
UI.Icon(locked and "lock" or "check", u(12), u(11), u(24), locked and C.muted or C.text)
end
T.DrawText(item.quantity, "meta", w - u(15), u(18), C.muted, 2, 1)
local top = math.floor((h - u(88)) / 2)
if item.role and not item.role.icon:IsError() then
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(item.role.icon)
surface.DrawTexturedRect((w - u(96)) / 2, top, u(96), u(52))
else
UI.Icon("shield", (w - u(48)) / 2, top, u(48), C.text)
end
T.DrawText(item.title, font, w / 2, top + u(80), C.text, 1, 1)
return true
end
button.DoClick = function() selectPost(item) end
end
selectPost(choice)
end

local lastMembers
rebuild = function()
if not IsValid(ply) or ply:GetChar() ~= char then return end

current = S.currentJob(ply)
lastMembers = population(faction)
local groups = jobGroups(faction, lastMembers, query, freeOnly)
list:Clear()
local target = groups[1]
local step = math.min(70, math.floor(listHeight / math.max(1, #groups)))

for i, group in ipairs(groups) do
for _, item in ipairs(group.items) do
if item.job == chosen then target = group end
end

local row = layout(list, 0, (i - 1) * step, 304, step - 6, u, true)

if group.fullName ~= group.name then row:SetTooltip(group.fullName) end

local count = string.format("%02d", #group.items)
local scale = u(48) / 192
row.Paint = function(self, w, h)
local selected = active == group
local hot = self:IsHovered() or self:HasFocus()

if selected then
R.Gradient(0, 0, w, h, 0, C.selected, rowEnd, false, self)
R.Outline(0, 0, w, h, 0, accent)
elseif hot then
R.Rect(0, 0, w, h, 0, C.hover)
end

catalog.DrawCrest(group.crest, u(10), math.floor((h - 208 * scale) / 2 + 0.5), scale)
T.DrawText(group.name, "f4Unit", u(72), h / 2, C.text, 0, 1)
T.DrawText(count, "meta", w - u(22), h / 2, C.muted, 2, 1)

return true
end

row.DoClick = function()
if active ~= group then
chosen = current
openGroup(group)
end
end
end

grid:SetVisible(target ~= nil)
detail:SetVisible(target ~= nil)
preview:SetVisible(target ~= nil)

if target then
openGroup(target)
else
S.label(list, "Aucun métier trouvé", "body", 0, 0, u(304), u(52), C.muted)
end
end
free.OnChange = function(_, enabled)
freeOnly = enabled
rebuild()
end
search.OnValueChange = function(_, value)
query = normalize(string.Trim(value))
rebuild()
end
hook.Add("ParadoxMRP:JobAccessChanged", body, rebuild)
local nextUpdate = 0
body.Think = function()
if RealTime() < nextUpdate then return end

nextUpdate = RealTime() + 0.5

if not IsValid(ply) or ply:GetChar() ~= char then return end

local now = S.currentJob(ply)

if now ~= current then
chosen = now

return rebuild()
end

local members = population(faction)

for job, count in pairs(lastMembers) do
if members[job] ~= count then return rebuild() end
end

for job in pairs(members) do
if not lastMembers[job] then return rebuild() end
end

if active and detail:IsVisible() then
for _, item in ipairs(active.items) do
local status, tag = S.evaluateJobEligibility(ply, item.job, item.count)

if status ~= item.status or S.upper(tag) ~= item.tag then return rebuild() end
end
end
end
rebuild()
end

