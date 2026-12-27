-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/pages/cl_bans.lua
local UI, Controls = Paradox.UI, Paragon.Controls
local C, S = UI.Theme.colors, UI.Scale
local G = Controls.Palette or {
tableBg = C.card,
tableHeader = C.rowSurface,
panel = C.card,
selectedBg = C.selected,
selectedBorder = C.border,
hoverBg = C.hover,
border = C.border,
divider = C.divider,
text = C.text,
muted = C.muted,
tones = {
neutral = {bg = C.card, fg = C.muted},
info = {bg = C.card, fg = C.info},
warning = {bg = C.card, fg = C.warning},
danger = {bg = C.card, fg = C.danger},
success = {bg = C.card, fg = C.success},
},
}
local currentView, sequence, nextOpen = nil, 0, 0

local View = {}
View.__index = View

local emptyKeys = {
[0] = "bans_empty_active",
"bans_empty_temp",
"bans_empty_perm",
"bans_empty_history",
}

local function makeBanRow(view, row, selected)
local name = row.playerName ~= "" and row.playerName or row.id
local historical = row.endedAt ~= nil
local stateText, tone
if historical then
stateText = row.liftedBy ~= "" and Paradox.L("bans_state_lifted") or Paradox.L("bans_state_expired")
tone = row.liftedBy ~= "" and "success" or "info"
elseif row.expiry == 0 then
stateText, tone = "PERM", "danger"
else
stateText, tone = "TEMP", "warning"
end

local when = row.endedAt or row.expiry
local whenText = when == 0 and Paradox.L("bans_permanent") or os.date("%d/%m/%Y · %H:%M", when)
local tStyle = G.tones[tone] or G.tones.neutral

local panel = vgui.Create("DButton", view.list:GetCanvas())
panel:SetText("")
panel:SetTall(S(56))
panel:Dock(TOP)
panel:DockMargin(S(8), S(2), S(10), S(2))
panel:SetTooltip(name .. "\n" .. row.id)
panel.m_bSelected = selected

local av = vgui.Create("AvatarImage", panel)
av:SetSize(S(32), S(32))
av:SetPos(S(10), S(12))
av:SetSteamID(row.id, 64)
av:SetMouseInputEnabled(false)

panel.Paint = function(self, w, h)
local st = UI.State(self)

if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
end

if not self.m_bSelected then
surface.SetDrawColor(G.divider)
surface.DrawRect(S(8), h - 1, w - S(16), 1)
end

local c2 = math.floor(w * 0.46)
local c3 = math.floor(w * 0.68)
draw.SimpleText(name, UI.GetFont("body14"), S(52), S(18), G.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(row.id, UI.GetFont("meta12"), S(52), S(38), G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local pw, ph = S(68), S(24)
UI.Renderer.Rect(c2, math.floor((h - ph) / 2), pw, ph, S(6), tStyle.bg)
draw.SimpleText(
stateText,
UI.GetFont("metaStrong12"),
c2 + pw / 2,
h / 2,
tStyle.fg,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)

draw.SimpleText(whenText, UI.GetFont("meta12"), c3, h / 2, G.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

panel.DoClick = function()
if not view.pending and not view.searchAt then view:Select(row) end
end

return panel
end

function View:Status(text, color)
self.status:SetText(text)
self.status:SetTextColor(color or G.muted)
self.status:SetVisible(text ~= "")
end

function View:RefreshControls()
local ready = not self.pending and not self.searchAt and not self.nextRequest
self.previous:SetEnabled(ready and self.page > 1)
self.next:SetEnabled(ready and self.page < self.total)
self.refresh:SetEnabled(ready)
local active = self.banType ~= 3
self.actions:SetVisible(active)
self.unban:SetVisible(active)
self.save:SetVisible(active and self.canBan == true)
local selected = active and ready and self.selected
self.unban:SetEnabled(active and ready and self.selected ~= nil)
if not selected or not self.canBan then
self.save:SetEnabled(false)

return
end

local reason = string.Trim(self.reason:GetValue())
local duration = string.Trim(self.duration:GetValue())
local minutes = duration:match("^%d+$") and tonumber(duration)
local limit = self.banLimit
local serverNow = self.serverNow and (self.serverNow + math.floor(RealTime() - self.serverNowAt)) or os.time()
local exceedsCap = selected.expiry == 0 or selected.expiry > serverNow + limit * 60
local cannotKeep = limit > 0 and duration == "" and exceedsCap
local tooLong = limit > 0 and minutes ~= nil and minutes > limit
local caption = Paradox.L("bans_new_duration")
if cannotKeep then
caption = Paradox.L("bans_edit_cap_required", limit)
elseif tooLong then
caption = Paradox.L("max_duration", limit)
end

local dangerColor = (G.tones.danger and G.tones.danger.fg) or C.danger
self.durationLabel:SetText(caption)
self.durationLabel:SetTextColor((cannotKeep or tooLong) and dangerColor or G.muted)
self.save:SetEnabled(not cannotKeep and not tooLong and #reason <= 255 and not reason:find("%c")
and (duration == "" or (minutes ~= nil and minutes <= Paragon.MaxMinutes()))
and (reason ~= selected.reason or duration ~= ""))
end

function View:Request(page, action)
if self.pending or self.nextRequest then return end

if (action == 1 or action == 2) and (self.banType == 3 or not self.selected or self.selected.endedAt) then
return
end

self:ResetUnbanConfirm()
sequence = (sequence + 1) % 65536
local request = sequence
self.pending = request
self.pendingAction, self.nextRequest = action, RealTime() + 0.55
nextOpen = self.nextRequest
self.keepStatus = action == 0 and self.filterRefresh
self.filterRefresh = nil
if not self.keepStatus then self:Status(action == 0 and Paradox.L("loading") or Paradox.L("saving")) end

self:RefreshControls()

net.Start("Paragon.BanRequest")
net.WriteUInt(request, 16)
net.WriteUInt(page, 16)
net.WriteUInt(action, 2)
net.WriteUInt(self.banType, 2)
if action == 0 then
local queryText = self.filter ~= "" and self.filter or nil
net.WriteBool(queryText ~= nil)
if queryText then net.WriteString(queryText) end
else
net.WriteString(self.selected.id)
net.WriteUInt(self.selected.revision, 32)
net.WriteUInt(self.selected.expiry, 32)
net.WriteString(self.selected.reason)
if action == 1 then
net.WriteString(string.Trim(self.reason:GetValue()))
net.WriteInt(tonumber(string.Trim(self.duration:GetValue())) or -1, 32)
end
end
net.SendToServer()

timer.Simple(10, function()
if currentView ~= self or not IsValid(self.listHost) or self.pending ~= request then return end

self.pending = nil
if action == 1 or action == 2 then self:Apply({}, 1, 1) end

self:Status(Paradox.L("no_response"), (G.tones.warning and G.tones.warning.fg) or C.warning)
self:RefreshControls()
end)
end

function View:ResetUnbanConfirm()
self.unbanConfirmUntil = 0
if IsValid(self.unban) then self.unban:SetText(Paradox.L("unban")) end
end

function View:Select(row)
self:ResetUnbanConfirm()
self.selected = row
for key, panel in pairs(self.rowButtons) do panel.m_bSelected = row and row.revision == key end
Paragon.RenderBanDetail(self, row)
end

function View:Apply(rows, page, total)
local key = self.selected and self.selected.revision
self.page, self.total, self.rows = page, total, rows
self.pageLabel:SetText(("Page %d / %d"):format(page, total))
if self.state and self.state.setSubtitle then
self.state.setSubtitle(Paradox.L("sub_bans_count", #rows))
end

self.list:Clear()
self.rowButtons = {}
local selected
for _, row in ipairs(rows) do
local id = row.revision
local panel = makeBanRow(self, row, id == key)
self.rowButtons[id] = panel
if id == key then selected = row end
end

if #rows == 0 then
Controls.EmptyList(
self.list,
self.filter == "" and Paradox.L(emptyKeys[self.banType]) or Paradox.L("no_results")
)
end

if not selected and rows[1] then selected = rows[1] end

if selected ~= self.selected or not selected then self:Select(selected) end
end

function View:ChooseType(value)
if self.requestedType == value then return end

self.requestedType, self.searchAt = value, RealTime()
self:RefreshControls()
end

function View:Think()
local now = RealTime()
if self.unbanConfirmUntil and self.unbanConfirmUntil > 0 and now >= self.unbanConfirmUntil then
self:ResetUnbanConfirm()
end

if self.nextRequest and now >= self.nextRequest then
self.nextRequest = nil
self:RefreshControls()
end

if self.pending or not self.searchAt or now < self.searchAt or self.nextRequest then return end

self.searchAt = nil
if self.banType ~= self.requestedType then
self.banType = self.requestedType
self:Select()
self:Status("")
end

self.filter = IsValid(self.searchEntry) and string.Trim(self.searchEntry:GetValue() or "") or ""
self:Request(1, 0)
self:RefreshControls()
end

function Paragon.Tools.bans(parent, state)
local host = vgui.Create("EditablePanel", parent)
host:Dock(FILL)

local view = setmetatable({
page = 1,
total = 1,
filter = "",
banType = 0,
requestedType = 0,
activeType = 0,
canBan = state.grants.ban,
banLimit = state.banLimit or 0,
state = state,
}, View)
parent.ParagonBanView = view
currentView = view

local drawerW = (ScrW and ScrW() <= 1400) and 290 or 326
local layoutPane = Controls.TemplateTableDrawer and Controls.TemplateTableDrawer(host, drawerW) or nil
local listHost, detailHost
if layoutPane then
listHost, detailHost = layoutPane.Main, layoutPane.Drawer
else
listHost, detailHost = Controls.Column(host), Controls.Column(host)
listHost:Dock(FILL)
detailHost:Dock(RIGHT)
detailHost:SetWide(S(drawerW))
end

view.listHost, view.detailHost = listHost, detailHost
listHost.OnRemove = function()
if currentView == view then currentView = nil end
end


local topBar = vgui.Create("DPanel", listHost)
topBar:SetPaintBackground(false)
topBar:Dock(TOP)
topBar:SetTall(S(46))
topBar:DockPadding(S(12), S(8), S(12), S(2))

if Controls.Segmented then
local seg = Controls.Segmented(topBar, {
{value = 0, label = Paradox.L("bans_tab_active")},
{value = 1, label = Paradox.L("bans_tab_temp")},
{value = 2, label = Paradox.L("bans_tab_perm")},
{value = 3, label = Paradox.L("bans_tab_history")},
}, 0, function(val) view:ChooseType(val) end)
seg:Dock(FILL)
end

view.refresh = UI.Create("DButton", topBar)
view.refresh:SetVisible(false)
view.refresh:SetSize(0, 0)
view.refresh.DoClick = function() view:Request(view.page, 0) end
if state then state.pageRefresh = function() view:Request(view.page, 0) end end

if state and state.setTopSearch then
view.searchEntry = state.setTopSearch(Paradox.L("bans_search_placeholder"), function()
view.searchAt = RealTime() + 0.3
view:RefreshControls()
end, "")
else
view.searchEntry = Controls.Entry(topBar, Paradox.L("bans_search_placeholder"), true)
view.searchEntry:GetParent():SetVisible(false)
view.searchEntry.OnValueChange = function()
view.searchAt = RealTime() + 0.3
view:RefreshControls()
end
end

listHost.Think = function() view:Think() end


local headers = vgui.Create("DPanel", listHost)
headers:Dock(TOP)
headers:SetTall(S(36))
headers.Paint = function(_, w, h)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, h - 1, w, 1)
end
local h1 = Controls.Label(headers, Paradox.L("player"), "metaStrong12")
local h2 = Controls.Label(headers, Paradox.L("status"), "metaStrong12")
local h3 = Controls.Label(headers, Paradox.L("bans_col_time_date"), "metaStrong12")
for _, l in ipairs({h1, h2, h3}) do
l:SetWrap(false)
l:SetTextColor(G.muted)
end
headers.PerformLayout = function(_, w, h)
local c2, c3 = math.floor(w * 0.46), math.floor(w * 0.68)
h1:SetPos(S(16), 0)
h1:SetSize(math.max(1, c2 - S(22)), h)
h2:SetPos(c2, 0)
h2:SetSize(math.max(1, c3 - c2 - S(8)), h)
h3:SetPos(c3, 0)
h3:SetSize(math.max(1, w - c3 - S(16)), h)
end


local pager = vgui.Create("DPanel", listHost)
pager:Dock(BOTTOM)
pager:SetTall(S(52))
pager:DockPadding(S(14), S(10), S(14), S(10))
pager.Paint = function(_, w)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, 0, w, 1)
end

view.previous = Controls.AdminButton(pager, Paradox.L("prev_page"))
view.previous:Dock(LEFT)
view.previous:SetWide(S(96))
view.previous:SetTall(S(32))
view.previous.DoClick = function() view:Request(view.page - 1, 0) end

view.next = Controls.AdminButton(pager, Paradox.L("next_page"))
view.next:Dock(RIGHT)
view.next:SetWide(S(88))
view.next:SetTall(S(32))
view.next.DoClick = function() view:Request(view.page + 1, 0) end

view.pageLabel = Controls.Label(pager, "Page 1 / 1", "metaStrong12")
view.pageLabel:Dock(FILL)
view.pageLabel:SetWrap(false)
view.pageLabel:SetTextColor(G.muted)
view.pageLabel:SetContentAlignment(5)

view.list = Controls.Scroll(listHost)
view.list.paradoxCanvasPadding = 0


local actions = vgui.Create("DPanel", detailHost)
actions:SetPaintBackground(false)
actions:Dock(BOTTOM)
actions:SetTall(S(88))
actions:DockMargin(0, S(10), 0, 0)
view.actions = actions

local saveRow = vgui.Create("DPanel", actions)
saveRow:SetPaintBackground(false)
saveRow:Dock(TOP)
saveRow:SetTall(S(38))
saveRow:DockMargin(0, 0, 0, S(10))
view.save = Controls.AdminButton(saveRow, Paradox.L("save"))
view.save.paradoxVariant = "primary"
view.save:Dock(RIGHT)
view.save:SetWide(S(136))
view.save.DoClick = function()
if view.selected then view:Request(view.page, 1) end
end

view.unban = Controls.AdminButton(actions, Paradox.L("unban"))
view.unban.paradoxVariant = "danger"
view.unban:Dock(TOP)
view.unban:SetTall(S(38))
view.unban.DoClick = function()
if not view.selected then return end

if view.unbanConfirmUntil and RealTime() < view.unbanConfirmUntil then
view:ResetUnbanConfirm()
view:Request(view.page, 2)

return
end

view.unbanConfirmUntil = RealTime() + 4
view.unban:SetText(Paradox.L("confirm_action"))
end

view.status = Controls.Label(detailHost, "", "meta12")
view.status:Dock(BOTTOM)
view.status:SetTall(S(24))
view.status:SetVisible(false)
view.detail = Controls.Scroll(detailHost)
view.detail.paradoxCanvasPadding = 0
view.rowButtons = {}
view:Select()
if nextOpen > RealTime() then
view.searchAt = nextOpen
else
view:Request(1, 0)
end

return view
end

net.Receive("Paragon.BanPage", function()
local request, success, message = net.ReadUInt(16), net.ReadBool(), net.ReadString()
local view = currentView
if not view or not IsValid(view.listHost) or request ~= view.pending then return end

local action = view.pendingAction
view.pending = nil
if view.searchAt and action == 0 then return end

local hasPage = net.ReadBool()
if hasPage then
view.serverNow, view.serverNowAt = net.ReadUInt(32), RealTime()
local page, total = net.ReadUInt(16), net.ReadUInt(16)
local rows = {}
for index = 1, net.ReadUInt(4) do
local row = {
id = net.ReadString(),
playerName = net.ReadString(),
revision = net.ReadInt(32),
issuer = net.ReadString(),
created = net.ReadUInt(32),
expiry = net.ReadUInt(32),
reason = net.ReadString(),
}
if view.banType == 3 then
row.endedAt = net.ReadUInt(32)
row.liftedBy = net.ReadString()
end

rows[index] = row
end
if action ~= 0 and view.filter ~= "" then
view.filterRefresh, view.searchAt = true, RealTime()
else
view:Apply(rows, page, total)
end
else
view:Apply({}, 1, 1)
end

if not success or not view.keepStatus then
local statusColor = success
and ((G.tones.success and G.tones.success.fg) or C.success)
or ((G.tones.danger and G.tones.danger.fg) or C.danger)
view:Status(message, statusColor)
end

view:RefreshControls()
end)

