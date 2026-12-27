-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/pages/cl_ranks.lua
local UI, Controls = Paradox.UI, Paragon.Controls
local S, C = UI.Scale, UI.Theme.colors
local G = Controls.Palette or {
panel = C.card,
panelSubtle = C.rowSurface,
input = C.input,
pillBg = C.card,
selectedBg = C.selected,
selectedBorder = C.border,
hoverBg = C.hover,
border = C.border,
divider = C.divider,
text = C.text,
muted = C.muted,
}
local Tools = Paragon.Tools
local coreRanks = {user = true, admin = true, superadmin = true}

local function orderedRanks(state)
if state.ranks and #state.ranks > 0 then
local list = {}
for i, e in ipairs(state.ranks) do list[i] = e end
table.sort(list, function(a, b)
local ia, ib = tonumber(a.immunity) or 0, tonumber(b.immunity) or 0
if ia ~= ib then return ia > ib end

return a.name < b.name
end)

return list
end

return {
{name = "superadmin", immunity = 3, banLimit = 0, inherit = ""},
{name = "admin", immunity = 2, banLimit = 0, inherit = "superadmin"},
{name = "user", immunity = 1, banLimit = 0, inherit = "admin"},
}
end

local function findRank(state, name)
for _, entry in ipairs(state.ranks or {}) do
if entry.name == name then return entry end
end
end


local function populateParents(combo, state, excludeName, currentParent)
combo:Clear()
local selected = (isstring(currentParent) and currentParent ~= "") and currentParent or "admin"
local picked = false
for _, entry in ipairs(state.ranks or {}) do
local forbidden = entry.name == "user" or entry.name == excludeName
if not forbidden then
local match = entry.name == selected
combo:AddChoice(entry.name, entry.name, match)
if match then picked = true end
end
end

if not picked then
combo:AddChoice("admin", "admin", true)
selected = "admin"
end

return selected
end

local function makeReadOnlyBox(parent, textColor)
local box = vgui.Create("DPanel", parent)
box:Dock(TOP)
box:SetTall(S(36))
box.displayValue = ""
box.Paint = function(self, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
draw.SimpleText(
self.displayValue,
UI.GetFont("body14"),
S(12),
h / 2,
textColor or G.text,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

return box
end

local function makeCaption(parent, text)
local cap = Controls.Label(parent, text, "meta12")
cap:SetTextColor(G.muted)
cap:SetWrap(false)
cap:SetTall(S(18))
cap:Dock(TOP)
cap:DockMargin(0, 0, 0, S(4))

return cap
end

local function buildCreateDrawer(parent, state)
local card = Controls.Surface and Controls.Surface(parent, 8, G.panel) or vgui.Create("DPanel", parent)
card:Dock(BOTTOM)
card:SetTall(S(132))
card:DockMargin(0, S(8), 0, 0)
card:DockPadding(S(12), S(10), S(12), S(10))
card:SetVisible(false)

local nameEntry = Controls.Entry(card, Paradox.L("rank_name_hint"))
nameEntry:GetParent():SetTall(S(32))
nameEntry:GetParent():DockMargin(0, 0, 0, S(6))

local inheritCombo = Controls.ComboBox and Controls.ComboBox(card) or UI.Create("DComboBox", card)
inheritCombo:Dock(TOP)
inheritCombo:SetTall(S(32))
inheritCombo:DockMargin(0, 0, 0, S(8))
inheritCombo:SetSortItems(false)
inheritCombo:SetTooltip(Paradox.L("rank_inherit_label"))
local selectedParent = populateParents(inheritCombo, state, nil, "admin")
inheritCombo.OnSelect = function(_, _, _, value) selectedParent = value or "admin" end

local createBtn = Controls.AdminButton(card, Paradox.L("new_rank"))
createBtn.paradoxVariant = "primary"
createBtn:Dock(TOP)
createBtn:SetTall(S(32))
createBtn:SetEnabled(false)

local function readInput()
local name = string.Trim(nameEntry:GetValue()):lower()
if #name < 2 or #name > 32 or not name:match("^[a-z][a-z0-9_-]+$") then return end

return name
end

local function update() createBtn:SetEnabled(readInput() ~= nil) end

nameEntry.OnValueChange = update
createBtn.DoClick = function()
local name = readInput()
if not name then return end

state.createRank(name, selectedParent)
nameEntry:SetValue("")
card:SetVisible(false)
parent:InvalidateLayout(true)
update()
end

local function toggle()
card:SetVisible(not card:IsVisible())
parent:InvalidateLayout(true)
end

return toggle, function(newState)
state = newState
selectedParent = populateParents(inheritCombo, state, nil, selectedParent)
end
end


local function buildMetadataGrid(parent, state)
local grid = vgui.Create("DPanel", parent)
grid:SetPaintBackground(false)
grid:Dock(TOP)
grid:SetTall(S(136))
grid:DockMargin(0, S(4), 0, S(12))

local row1 = vgui.Create("DPanel", grid)
row1:SetPaintBackground(false)
row1:Dock(TOP)
row1:SetTall(S(62))
row1:DockMargin(0, 0, 0, S(8))

local nameCol = vgui.Create("DPanel", row1)
nameCol:SetPaintBackground(false)
nameCol:Dock(LEFT)
makeCaption(nameCol, Paradox.L("ranks_name"))
local nameBox = makeReadOnlyBox(nameCol, G.text)

local immCol = vgui.Create("DPanel", row1)
immCol:SetPaintBackground(false)
immCol:Dock(FILL)
immCol:DockMargin(S(14), 0, 0, 0)
makeCaption(immCol, Paradox.L("rank_immunity_label"))
local immBox = makeReadOnlyBox(immCol, G.muted)

row1.PerformLayout = function(_, w) nameCol:SetWide(math.floor((w - S(14)) / 2)) end

local row2 = vgui.Create("DPanel", grid)
row2:SetPaintBackground(false)
row2:Dock(TOP)
row2:SetTall(S(66))

local parentCol = vgui.Create("DPanel", row2)
parentCol:SetPaintBackground(false)
parentCol:Dock(LEFT)
makeCaption(parentCol, Paradox.L("rank_inherit_label"))
local parentCombo = Controls.ComboBox and Controls.ComboBox(parentCol) or UI.Create("DComboBox", parentCol)
parentCombo:Dock(TOP)
parentCombo:SetTall(S(36))
parentCombo:SetSortItems(false)

local limCol = vgui.Create("DPanel", row2)
limCol:SetPaintBackground(false)
limCol:Dock(FILL)
limCol:DockMargin(S(14), 0, 0, 0)
makeCaption(limCol, Paradox.L("ranks_max_ban"))
local limEntry = Controls.Entry(limCol, Paradox.L("ranks_perm_hint"))
limEntry:GetParent():SetTall(S(36))

row2.PerformLayout = function(_, w) parentCol:SetWide(math.floor((w - S(14)) / 2)) end

local currentEntry, selectedParent, currentLimit, selectedRankName = nil, "admin", 0, "admin"

local function readChanges()
if not state.configure or selectedRankName == "superadmin" then return nil, nil end

local rawLim = string.Trim(limEntry:GetValue())
local lim = rawLim:match("^%d+$") and tonumber(rawLim)
local newLimit = (lim ~= nil and lim ~= currentLimit and lim <= Paragon.MaxMinutes()) and lim or nil
local newParent
if currentEntry and not coreRanks[selectedRankName] then
local curInh = (currentEntry.inherit and currentEntry.inherit ~= "") and currentEntry.inherit or "admin"
if selectedParent ~= "" and selectedParent ~= curInh then
newParent = selectedParent
end
end

return newLimit, newParent
end

local function canSave()
local newLimit, newParent = readChanges()

return newLimit ~= nil or newParent ~= nil
end

local onDirty = function() end
limEntry.OnValueChange = function() onDirty() end
parentCombo.OnSelect = function(_, _, _, value)
selectedParent = value or "admin"
onDirty()
end

local function save()
local newLimit, newParent = readChanges()

if newLimit ~= nil then
state.setBanLimit(selectedRankName, newLimit)
end

if newParent ~= nil and currentEntry then
state.editRank(currentEntry.name, newParent)
end
end

local function sync(newState, rankName)
state = newState
selectedRankName = rankName
local entry = findRank(state, rankName)
currentEntry = entry
nameBox.displayValue = rankName
immBox.displayValue = tostring(entry and entry.immunity or 0)
local isCustom = state.configure == true and not coreRanks[rankName] and entry ~= nil
if rankName == "superadmin" then
parentCombo:Clear()
parentCombo:AddChoice(Paradox.L("none"), "", true)
selectedParent = ""
else
selectedParent = populateParents(parentCombo, state, rankName, entry and entry.inherit or "admin")
end

parentCombo:SetEnabled(isCustom)
currentLimit = (state.banLimits and state.banLimits[rankName]) or 0
limEntry:SetValue(tostring(currentLimit))
limEntry:SetEnabled(state.configure == true and rankName ~= "superadmin")
onDirty()
end

return {
sync = sync,
canSave = canSave,
save = save,
setOnDirty = function(fn) onDirty = fn end,
}
end

function Tools.ranks(parent, state)
local pane = Controls.AdminColumns(parent, 268, 0.27)
local ranksList = orderedRanks(state)
if state.setSubtitle then state.setSubtitle(Paradox.L("sub_ranks_count", #ranksList)) end

local leftHdr = Controls.Heading(pane.List, Paradox.L("ranks_heading"), "title", 26)
leftHdr:DockMargin(S(4), 0, 0, S(2))
local leftSub = Controls.Label(pane.List, Paradox.L("ranks_by_immunity"), "meta12")
leftSub:SetTextColor(G.muted)
leftSub:SetWrap(false)
leftSub:SetTall(S(18))
leftSub:Dock(TOP)
leftSub:DockMargin(S(4), 0, 0, S(12))

local toggleCreate, refreshCreateBar
if state.configure then
toggleCreate, refreshCreateBar = buildCreateDrawer(pane.List, state)
local createBtn = Controls.AdminButton(pane.List, Paradox.L("ranks_create_btn"))
createBtn:Dock(BOTTOM)
createBtn:SetTall(S(36))
createBtn:DockMargin(0, S(8), 0, 0)
createBtn.DoClick = toggleCreate
if state.setTopAction then state.setTopAction(Paradox.L("new_rank"), toggleCreate) end
end

local ranksScroll = Controls.Scroll(pane.List)
ranksScroll.paradoxCanvasPadding = 0

local headerBar = vgui.Create("DPanel", pane.Details)
headerBar:SetPaintBackground(false)
headerBar:Dock(TOP)
headerBar:SetTall(S(34))
headerBar:DockMargin(0, 0, 0, S(10))

local deleteBtn = Controls.AdminButton(headerBar, Paradox.L("delete_rank"))
deleteBtn.paradoxVariant = "danger"
deleteBtn:Dock(RIGHT)
deleteBtn:SetWide(S(136))
deleteBtn:SetTall(S(32))
deleteBtn:SetVisible(false)

local kindBadge
if Controls.Badge then
kindBadge = Controls.Badge(headerBar, Paradox.L("ranks_badge_system"), "info")
kindBadge:Dock(RIGHT)
kindBadge:DockMargin(0, S(5), S(8), S(5))
end

local title = Controls.Label(headerBar, "", "title")
title:SetWrap(false)
title:Dock(FILL)

local meta = buildMetadataGrid(pane.Details, state)
if Controls.Divider then Controls.Divider(pane.Details):DockMargin(0, 0, 0, S(12)) end

local permHdr = Controls.Heading(pane.Details, "Permissions", "title", 24)
permHdr:DockMargin(0, 0, 0, S(8))

local permTab = "paragon"
local refreshPermissions
if Controls.Segmented then
local seg = Controls.Segmented(pane.Details, {
{value = "paragon", label = Paradox.L("ranks_tab_commands")},
{value = "cami", label = Paradox.L("ranks_tab_cami")},
}, "paragon", function(tab)
permTab = tab
if refreshPermissions then refreshPermissions(false) end
end)
seg:Dock(TOP)
seg:DockMargin(0, 0, 0, S(10))
end

local footer = vgui.Create("DPanel", pane.Details)
footer:SetPaintBackground(false)
footer:Dock(BOTTOM)
footer:SetTall(S(46))
footer:DockMargin(0, S(8), 0, 0)
footer.Paint = function(_, w)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, 0, w, 1)
end
local saveBtn = Controls.AdminButton(footer, Paradox.L("save"))
saveBtn.paradoxVariant = "primary"
saveBtn:Dock(RIGHT)
saveBtn:SetWide(S(132))
saveBtn:SetTall(S(36))
saveBtn:DockMargin(0, S(10), 0, 0)
saveBtn:SetEnabled(false)
saveBtn.DoClick = meta.save
meta.setOnDirty(function() saveBtn:SetEnabled(meta.canSave()) end)

local search = Controls.Entry(pane.Details, Paradox.L("search_permissions"), true)
local list = Controls.Scroll(pane.Details)
list.paradoxCanvasPadding = 0
local selected = state.selectedRank or "admin"
local deleteConfirmUntil = 0

local function resetDeleteConfirm()
deleteConfirmUntil = 0
deleteBtn:SetText(Paradox.L("delete_rank"))
end

headerBar.Think = function()
if deleteConfirmUntil > 0 and RealTime() >= deleteConfirmUntil then resetDeleteConfirm() end
end

deleteBtn.DoClick = function()
if coreRanks[selected] or not state.configure then return end

if RealTime() < deleteConfirmUntil then
resetDeleteConfirm()
state.deleteRank(selected)

return
end

deleteConfirmUntil = RealTime() + 4
deleteBtn:SetText(Paradox.L("confirm_action"))
end

refreshPermissions = function(preserveScroll)
local vbar = list.GetVBar and list:GetVBar()
local savedScroll = preserveScroll and IsValid(vbar) and vbar:GetScroll() or nil
resetDeleteConfirm()
title:SetText(selected)
deleteBtn:SetVisible(state.configure == true and not coreRanks[selected])
if IsValid(kindBadge) and kindBadge.SetBadge then
local custom = not coreRanks[selected]
kindBadge:SetBadge(
Paradox.L(custom and "ranks_badge_custom" or "ranks_badge_system"),
custom and "info" or "neutral"
)
end

meta.sync(state, selected)

local filtered = {}
for _, p in ipairs(state.permissions or {}) do
local isCami = isstring(p.id) and p.id:sub(1, 5) == "cami:"
if (permTab == "cami" and isCami) or (permTab ~= "cami" and not isCami) then
filtered[#filtered + 1] = p
end
end

Controls.CommandList(list, filtered, search, function(command, body)
local editable = selected ~= "superadmin" and state.configure == true
local allowed = selected == "superadmin" or (command.ranks and command.ranks[selected] == true)
local displayLabel = command.label
local subtitle = (isstring(command.description) and command.description ~= "")
and command.description or command.category
local hasCustomCamiLabel = isstring(command.name) and command.name ~= ""
and command.name ~= displayLabel
local showTechnicalId = hasCustomCamiLabel
or (not isstring(command.name) and command.id ~= displayLabel)
local tooltipHeader = showTechnicalId
and (displayLabel .. " (" .. command.id .. ")") or displayLabel
local tooltip = (isstring(subtitle) and subtitle ~= "")
and (tooltipHeader .. "\n" .. subtitle) or tooltipHeader

if Controls.Toggle then
local row = Controls.Toggle(body, displayLabel, allowed, function(v)
state.grant(selected, command.id, v)
end, subtitle, editable)

if IsValid(row) and row.SetTooltip then
row:SetTooltip(tooltip)
end

Controls.Divider(body)
else
local toggle = UI.Create("DCheckBox", body)
toggle:SetChecked(allowed)
toggle:SetEnabled(editable)
toggle.DoClick = function() state.grant(selected, command.id, not allowed) end
end
end)

if savedScroll then
timer.Simple(0, function()
if IsValid(vbar) then vbar:SetScroll(savedScroll) end
end)
end
end

local function rebuildRankRail()
ranksScroll:Clear()
local listEntries = orderedRanks(state)
local found = false
for _, entry in ipairs(listEntries) do
if entry.name == selected then
found = true
break
end
end

if not found and listEntries[1] then selected = listEntries[1].name end

local rows = {}
for _, entry in ipairs(listEntries) do
local rankName, imm = entry.name, tonumber(entry.immunity) or 0
local btn = vgui.Create("DButton", ranksScroll:GetCanvas())
btn:Dock(TOP)
btn:SetTall(S(44))
btn:DockMargin(0, 0, 0, S(4))
btn:SetText("")
btn.m_bSelected = selected == rankName
btn.Paint = function(self, w, h)
local st = UI.State(self)

if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
end

local fg = self.m_bSelected and G.text or G.muted
if UI.Icon and UI.Icons and UI.Icons.shield then
UI.Icon("shield", S(12), math.floor((h - S(16)) / 2), S(16), fg)
end

draw.SimpleText(rankName, UI.GetFont("body14"), S(36), h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local pw, ph = S(38), S(22)
local px, py = w - pw - S(10), math.floor((h - ph) / 2)
UI.Renderer.Rect(px, py, pw, ph, S(6), G.pillBg or G.panel)
draw.SimpleText(
tostring(imm),
UI.GetFont("metaStrong12"),
px + pw / 2,
py + ph / 2,
G.muted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end
btn.DoClick = function()
if rows[selected] then rows[selected].m_bSelected = false end

selected, state.selectedRank = rankName, rankName
btn.m_bSelected = true
refreshPermissions(false)
end
rows[rankName] = btn
end
end

parent.RefreshState = function(newState)
state = newState

if state.setSubtitle then state.setSubtitle(Paradox.L("sub_ranks_count", #orderedRanks(state))) end

if refreshCreateBar then refreshCreateBar(newState) end

rebuildRankRail()
refreshPermissions(true)
end

search.OnValueChange = function() refreshPermissions(false) end
rebuildRankRail()
refreshPermissions(false)

return pane
end

