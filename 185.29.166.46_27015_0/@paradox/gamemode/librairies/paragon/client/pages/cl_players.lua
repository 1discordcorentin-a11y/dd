-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/pages/cl_players.lua
local UI, Controls = Paradox.UI, Paragon.Controls
local S, C = UI.Scale, UI.Theme.colors
local G = Controls.Palette or {
panel = C.card,
panelSubtle = C.rowSurface,
panelRaised = C.rowSurface,
input = C.input,
pillBg = C.card,
selectedBg = C.selected,
selectedBorder = C.border,
hoverBg = C.hover,
border = C.border,
divider = C.divider,
text = C.text,
muted = C.muted,
tones = {success = {fg = C.success}, danger = {bg = C.card, fg = C.danger}},
}
local Tools = Paragon.Tools

local actionIcons = {kick = "logout", ban = "lock", unban = "unlock"}
local rosterEvents = {"player_activate", "player_disconnect", "player_changename"}
local COUNTRIES_HOOK = "Paragon:CountriesUpdated"

Paragon.PlayerCountries = Paragon.PlayerCountries or {}

local flagMaterials = {}
local FLAG_WHITE = Color(255, 255, 255, 255)
local FLAG_BORDER = Color(255, 255, 255, 42)
local FLAG_FALLBACK_BG = Color(45, 49, 55, 235)

net.Receive("Paragon.Countries", function()
local isSnapshot = net.ReadBool()
local count = net.ReadUInt(8)

if isSnapshot then Paragon.PlayerCountries = {} end

local store = Paragon.PlayerCountries
local lastSid = nil

for _ = 1, count do
local sid64 = net.ReadString()
local code = string.lower(net.ReadString())
local name = net.ReadString()

if Paragon.IsValidSteamID64(sid64) and string.match(code, "^[a-z][a-z]$") then
local upper = string.upper(code)
store[sid64] = {
code = code,
name = name ~= "" and name or upper,
codeUpper = upper,
}
lastSid = sid64
end
end

hook.Run(COUNTRIES_HOOK, (not isSnapshot and count == 1) and lastSid or nil)
end)

local function getFlagMaterial(code)
if not isstring(code) or code == "" then return nil end

local cached = flagMaterials[code]

if cached ~= nil then return cached or nil end

if not isfunction(Material) then
flagMaterials[code] = false

return nil
end

local mat = Material("flags16/" .. code .. ".png", "smooth")

if mat and not mat:IsError() then
flagMaterials[code] = mat

return mat
end

flagMaterials[code] = false

return nil
end

local function drawCountryFlag(country, x, y, w, h)
local mat = getFlagMaterial(country.code)

if mat then
surface.SetDrawColor(FLAG_WHITE)
surface.SetMaterial(mat)
surface.DrawTexturedRect(x, y, w, h)
surface.SetDrawColor(FLAG_BORDER)
surface.DrawOutlinedRect(x, y, w, h, 1)

return
end

UI.Renderer.Rect(x, y, w, h, S(2), FLAG_FALLBACK_BG)
UI.Renderer.Outline(x, y, w, h, S(2), FLAG_BORDER)
draw.SimpleText(
country.codeUpper or "",
UI.GetFont("meta12"),
x + w * 0.5,
y + h * 0.5,
G.text,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

local function utf8Next(str, pos)
local b = string.byte(str, pos)

if not b then return pos end

if b < 128 then return pos + 1 end

if b < 224 then return pos + 2 end

if b < 240 then return pos + 3 end

return pos + 4
end

local function fitText(text, font, maxW)
if not isstring(text) or text == "" then return "" end

if maxW <= 0 or not (surface and surface.SetFont and surface.GetTextSize) then return text end

surface.SetFont(font)

if surface.GetTextSize(text) <= maxW then return text end

local ellipsis = "..."
local bestEnd = 0
local pos = 1
local len = #text

while pos <= len do
local nextPos = utf8Next(text, pos)
local candidate = string.sub(text, 1, nextPos - 1) .. ellipsis

if surface.GetTextSize(candidate) <= maxW then
bestEnd = nextPos - 1
pos = nextPos
else
break
end
end

if bestEnd == 0 then return ellipsis end

return string.gsub(string.sub(text, 1, bestEnd), "%s+$", "") .. ellipsis
end

local function makeCountryBadge(parent, country)
local pill = vgui.Create("DPanel", parent)
local style = (G.tones and G.tones.neutral) or {bg = G.pillBg or G.panel, fg = G.muted}
local font = UI.GetFont("metaStrong12")
local fullLabel = country.name .. " (" .. country.codeUpper .. ")"
local flagW, flagH = S(16), S(11)
local padX, gap = S(8), S(6)
local maxPillW = S(240)
local maxTextW = maxPillW - padX * 2 - flagW - gap
local label = fitText(fullLabel, font, maxTextW)
local pillW = S(108)

if surface and surface.SetFont and surface.GetTextSize then
surface.SetFont(font)
pillW = math.min(maxPillW, padX + flagW + gap + math.ceil(surface.GetTextSize(label)) + padX)
end

pill:SetTall(S(24))
pill:SetWide(pillW)
pill:SetTooltip(fullLabel)
pill.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(6), style.bg)
drawCountryFlag(country, padX, math.floor((h - flagH) * 0.5), flagW, flagH)
draw.SimpleText(
label,
font,
padX + flagW + gap,
h * 0.5,
style.fg,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

return pill
end

local function matches(value, query)
return value:lower():find(query, 1, true) ~= nil
end

function Controls.Heading(parent, text, font, height)
local panel = Controls.Label(parent, text, font)
panel:SetWrap(false)
panel:SetTall(S(height))
panel:Dock(TOP)

return panel
end

function Controls.CommandIcon(id)
return actionIcons[id] or "shield"
end

function Controls.IsDestructive(id)
return id == "kick" or id == "ban"
end

function Controls.CommandList(list, commands, search, drawRow)
list:Clear()
local query = IsValid(search) and string.Trim(search:GetValue() or ""):lower() or ""
local categories = {}
for _, command in ipairs(commands) do
local group = command.category
if matches(command.id, query) or matches(command.label, query) or matches(group, query)
or (isstring(command.name) and matches(command.name, query))
or (isstring(command.description) and matches(command.description, query)) then
categories[group] = categories[group] or {}
table.insert(categories[group], command)
end
end
local idx = 0
for group, entries in SortedPairs(categories) do
local heading = Controls.Heading(list:GetCanvas(), string.upper(group), "metaStrong12", 24)
heading:DockMargin(S(8), idx > 0 and S(12) or S(2), 0, S(4))
heading:SetTextColor(G.dim or G.muted)
idx = idx + 1
for _, command in ipairs(entries) do
drawRow(command, list:GetCanvas())
end
end

if not next(categories) then Controls.EmptyList(list, Paradox.L("no_matches")) end
end

local function createAvatar(parent, ply, size)
local avatar = vgui.Create("AvatarImage", parent)
avatar:SetPlayer(ply, size)
avatar:SetMouseInputEnabled(false)

return avatar
end

local function makePlayerCard(canvas, ply, isSelected, onClick)
local id, name, grp = ply:SteamID64(), ply:Nick(), ply:GetUserGroup() or "user"
local country = Paragon.PlayerCountries[id]
local btn = vgui.Create("DButton", canvas)
btn:Dock(TOP)
btn:SetTall(S(56))
btn:DockMargin(0, 0, 0, S(6))
btn:SetText("")
btn.m_bSelected = isSelected
btn:SetTooltip(country
and (name .. "\n" .. id .. "\n" .. country.name .. " (" .. country.codeUpper .. ")")
or (name .. "\n" .. id))

local av = createAvatar(btn, ply, 64)
av:SetSize(S(36), S(36))
av:SetPos(S(10), S(10))

local nameFont = UI.GetFont("body14")
local subFont = UI.GetFont("meta12")
local pillFont = UI.GetFont("metaStrong12")
local nameX = S(56)
local flagW, flagH = S(16), S(11)
local pillW = S(82)
local textX = country and (nameX + flagW + S(6)) or nameX
local onlineLabel = Paradox.L("player_online")
local rawSub = country and (onlineLabel .. " · " .. country.name) or onlineLabel

btn.paradoxFitName = name
btn.paradoxFitSub = rawSub
btn.paradoxFitGrp = grp

btn.PerformLayout = function(self, w)
if w <= 0 then return end

local px = w - pillW - S(10)
local maxNameW = math.max(S(24), px - textX - S(8))
local maxSubW = math.max(S(24), px - nameX - S(8))
self.paradoxFitName = fitText(name, nameFont, maxNameW)
self.paradoxFitSub = fitText(rawSub, subFont, maxSubW)
self.paradoxFitGrp = fitText(grp, pillFont, pillW - S(8))
end

btn.Paint = function(self, w, h)
local st = UI.State(self)

if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
end

if country then
drawCountryFlag(country, nameX, math.floor(S(18) - flagH * 0.5), flagW, flagH)
end

draw.SimpleText(
self.paradoxFitName,
nameFont,
textX,
S(18),
self.m_bSelected and G.text or G.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
draw.SimpleText(
self.paradoxFitSub,
subFont,
nameX,
S(38),
G.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)

local px, py, ph = w - pillW - S(10), math.floor((h - S(24)) / 2), S(24)
UI.Renderer.Rect(px, py, pillW, ph, S(6), G.pillBg or G.panel)
draw.SimpleText(
self.paradoxFitGrp,
pillFont,
px + pillW / 2,
py + ph / 2,
G.muted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end
btn.DoClick = onClick

return btn
end

function Controls.PlayerList(parent, selected, selectPlayer, autoSelect, externalSearch)
local search = externalSearch or Controls.Entry(parent, Paradox.L("search_players"), true)
local list = Controls.Scroll(parent)
list.paradoxCanvasPadding = 0

local function refresh(fromCountries)
list:Clear()
local humans, buttons = player.GetHumans(), {}
table.sort(humans, function(a, b) return a:Nick():lower() < b:Nick():lower() end)
local query = IsValid(search) and string.Trim(search:GetValue() or ""):lower() or ""
local first, chosen
for _, ply in ipairs(humans) do
local id, name = ply:SteamID64(), ply:Nick()
local country = id and Paragon.PlayerCountries[id] or nil
local matchCountry = country ~= nil
and (matches(country.name, query) or matches(country.code, query))

if id and #id == 17
and (query == "" or matches(name, query) or matches(id, query) or matchCountry) then
first = first or ply

if id == selected then chosen = ply end

local button
button = makePlayerCard(list:GetCanvas(), ply, id == selected, function()
if not IsValid(ply) then return refresh() end

if buttons[selected] then buttons[selected].m_bSelected = false end

selected, button.m_bSelected = id, true
selectPlayer(ply)
end)
buttons[id] = button
end
end

if not first then Controls.EmptyList(list, Paradox.L("no_players")) end

if autoSelect then
local prevSelected = selected
chosen = chosen or first
if chosen then
selected = chosen:SteamID64()
if buttons[selected] then buttons[selected].m_bSelected = true end
end

if fromCountries ~= true or selected ~= prevSelected then
selectPlayer(chosen)
end
end
end

if not externalSearch and IsValid(search) then search.OnValueChange = refresh end

for _, event in ipairs(rosterEvents) do
gameevent.Listen(event)
hook.Add(event, list, function()
timer.Simple(0, function()
if IsValid(list) then refresh() end
end)
end)
end
hook.Add(COUNTRIES_HOOK, list, function()
if IsValid(list) then refresh(true) end
end)

local onRemove = list.OnRemove
list.OnRemove = function(self)
for _, event in ipairs(rosterEvents) do hook.Remove(event, self) end

hook.Remove(COUNTRIES_HOOK, self)

if onRemove then onRemove(self) end
end
refresh()

return search, refresh
end

function Controls.TargetPicker(parent, state, changed)
local button = UI.Create("DButton", parent)
button:Dock(TOP)
button:DockMargin(0, 0, 0, S(8))
button:SetTall(S(40))
button:SetText("")
button.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
end
local avatar = vgui.Create("AvatarImage", button)
avatar:Dock(LEFT)
avatar:SetWide(S(24))
avatar:DockMargin(S(12), S(8), 0, S(8))
avatar:SetMouseInputEnabled(false)
local name = Controls.Label(button, "")
name:SetWrap(false)
name:SetMouseInputEnabled(false)
name:Dock(FILL)
local picker = Controls.Column(parent)
picker:Dock(TOP)
picker:DockMargin(0, 0, 0, S(8))
picker:SetTall(S(160))
picker:SetVisible(false)

local function display(ply)
local valid = IsValid(ply)

if valid then avatar:SetPlayer(ply, 32) end

avatar:SetVisible(valid)
name:DockMargin(S(valid and 9 or 42), 0, S(36), 0)
name:SetText(valid and (ply:Nick() .. " · " .. ply:GetUserGroup()) or Paradox.L("select_player"))
name:SetTextColor(valid and G.text or G.muted)
button:SetTooltip(valid and ply:SteamID64() or Paradox.L("select_player"))
end

button.PaintOver = function(_, w, h)
local size = S(16)
local y = math.floor((h - size) / 2)

if not avatar:IsVisible() then UI.Icon("user", S(14), y, size, G.muted) end

local open = picker:IsVisible()
UI.Icon(open and "chevron_up" or "chevron_down", w - size - S(12), y, size, open and G.text or G.muted)
end
local search, refresh = Controls.PlayerList(picker, state.selectedPlayer, function(ply)
state.selectedPlayer = ply:SteamID64()
display(ply)
picker:SetVisible(false)
parent:InvalidateLayout(true)
changed(ply)
end)
button.DoClick = function()
picker:SetVisible(not picker:IsVisible())
parent:InvalidateLayout(true)
if picker:IsVisible() then
refresh()
search:RequestFocus()
end
end
display(state.selectedPlayer and player.GetBySteamID64(state.selectedPlayer))
end

local function makeCopyField(parent, caption, value)
local wrap = vgui.Create("DPanel", parent)
wrap:SetPaintBackground(false)

local cap = Controls.Label(wrap, caption, "meta12")
cap:SetTextColor(G.muted)
cap:SetWrap(false)
cap:SetTall(S(18))
cap:Dock(TOP)
cap:DockMargin(0, 0, 0, S(4))

local row = vgui.Create("DPanel", wrap)
row:SetPaintBackground(false)
row:Dock(TOP)
row:SetTall(S(38))

local copyBtn = Controls.IconButton(row, caption, "copy", function()
if SetClipboardText then SetClipboardText(value) end

if Paragon.Notify then Paragon.Notify(true, Paradox.L("player_copied")) end
end)
copyBtn:Dock(RIGHT)
copyBtn:SetWide(S(38))
copyBtn:DockMargin(S(8), 0, 0, 0)

local box = vgui.Create("DPanel", row)
box:Dock(FILL)
box.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
draw.SimpleText(value, UI.GetFont("body14"), S(12), h / 2, G.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

return wrap
end


local function buildRankAssigner(body, state, ply, steamID64)
if not state.configure or not state.ranks or #state.ranks == 0 then return end

local hdr = Controls.Heading(body, Paradox.L("player_assign_rank"), "title", 26)
hdr:DockMargin(0, 0, 0, S(12))

local rankCap = Controls.Label(body, Paradox.L("player_rank_label"), "meta12")
rankCap:SetTextColor(G.muted)
rankCap:SetWrap(false)
rankCap:SetTall(S(18))
rankCap:Dock(TOP)
rankCap:DockMargin(0, 0, 0, S(4))

local currentRank = ply:GetUserGroup() or "user"
local selectedRank = currentRank

local combo = Controls.ComboBox and Controls.ComboBox(body) or UI.Create("DComboBox", body)
combo:Dock(TOP)
combo:SetTall(S(38))
combo:DockMargin(0, 0, 0, S(10))
combo:SetSortItems(false)
for _, entry in ipairs(state.ranks) do
combo:AddChoice(entry.name, entry.name, entry.name == currentRank)
end

local hint = Controls.Label(body, Paradox.L("player_assign_hint"), "meta12")
hint:SetTextColor(G.muted)
hint:SetWrap(false)
hint:SetTall(S(20))
hint:Dock(TOP)
hint:DockMargin(0, 0, 0, S(12))

local btnRow = vgui.Create("DPanel", body)
btnRow:SetPaintBackground(false)
btnRow:Dock(TOP)
btnRow:SetTall(S(38))
btnRow:DockMargin(0, 0, 0, S(16))

local apply = Controls.AdminButton(btnRow, Paradox.L("player_assign_btn"))
apply.paradoxVariant = "primary"
apply:Dock(RIGHT)
apply:SetWide(S(168))
apply:SetEnabled(false)

local function update()
apply:SetEnabled(selectedRank ~= nil and selectedRank ~= currentRank)
end

combo.OnSelect = function(_, _, _, value)
selectedRank = value
update()
end
apply.DoClick = function()
if selectedRank and selectedRank ~= currentRank then
state.setRank(steamID64, selectedRank)
end
end
update()

Controls.Divider(body):DockMargin(0, 0, 0, S(16))
end

local function buildOfflineRankToggle(parent, state)
if not state.configure or not state.ranks or #state.ranks == 0 then return end

local wrap = vgui.Create("DPanel", parent)
wrap:SetPaintBackground(false)
wrap:Dock(BOTTOM)
wrap:SetTall(S(38))
wrap:DockMargin(0, S(8), 0, 0)

local expanded = false
local form = Controls.Surface(wrap, 8, G.panel)
form:Dock(FILL)
form:DockPadding(S(10), S(10), S(10), S(10))
form:SetVisible(false)

local toggleBtn = Controls.AdminButton(wrap, Paradox.L("offline_rank_title"))
toggleBtn:Dock(TOP)
toggleBtn:SetTall(S(36))
toggleBtn.DoClick = function()
expanded = not expanded
form:SetVisible(expanded)
wrap:SetTall(S(expanded and 172 or 38))
parent:InvalidateLayout(true)
end

local steamEntry = Controls.Entry(form, Paradox.L("steamid_placeholder"))
steamEntry:GetParent():SetTall(S(32))
steamEntry:GetParent():DockMargin(0, 0, 0, S(6))

local selectedRank = state.ranks[1].name
local combo = Controls.ComboBox and Controls.ComboBox(form) or UI.Create("DComboBox", form)
combo:Dock(TOP)
combo:SetTall(S(32))
combo:DockMargin(0, 0, 0, S(6))
combo:SetSortItems(false)

local function fillRanks(ranks)
combo:Clear()
local found = false
for _, entry in ipairs(ranks or {}) do
local pick = entry.name == selectedRank
combo:AddChoice(entry.name, entry.name, pick)
if pick then found = true end
end

if not found and ranks and ranks[1] then
selectedRank = ranks[1].name
combo:ChooseOptionID(1)
end
end

fillRanks(state.ranks)

local apply = Controls.AdminButton(form, Paradox.L("set_rank"))
apply.paradoxVariant = "primary"
apply:Dock(TOP)
apply:SetTall(S(30))
apply:SetEnabled(false)

local function readValues()
local steamID64 = string.Trim(steamEntry:GetValue())
if not Paragon.IsValidSteamID64(steamID64) or not selectedRank then return end

return steamID64, selectedRank
end

local function update() apply:SetEnabled(readValues() ~= nil) end

steamEntry.OnValueChange = update
combo.OnSelect = function(_, _, _, value)
selectedRank = value
update()
end
apply.DoClick = function()
local steamID64, rank = readValues()
if not steamID64 then return end

state.setRank(steamID64, rank)
steamEntry:SetValue("")
update()
end

return function(newState)
state = newState
fillRanks(state.ranks)
update()
end
end

function Tools.players(parent, state)
local pane = Controls.AdminColumns(parent, 294, 0.30)
local humansCount = #player.GetHumans()
if state.setSubtitle then state.setSubtitle(Paradox.L("sub_players_online", humansCount)) end

local leftHdr = Controls.Heading(pane.List, Paradox.L("players_connected"), "title", 26)
leftHdr:DockMargin(S(2), 0, 0, S(2))
local leftCount = Controls.Label(pane.List, Paradox.L("players_count", humansCount), "meta12")
leftCount:SetTextColor(G.muted)
leftCount:SetWrap(false)
leftCount:SetTall(S(18))
leftCount:Dock(TOP)
leftCount:DockMargin(S(2), 0, 0, S(12))

local refreshOffline = buildOfflineRankToggle(pane.List, state)
local profile = Controls.Scroll(pane.Details)
profile.paradoxCanvasPadding = 0
local currentPlayer
local currentCountryKey = ""

local function show(ply)
currentPlayer = ply
currentCountryKey = ""
profile:Clear()
if not IsValid(ply) then return Controls.EmptyList(profile, Paradox.L("select_player")) end

local id, body = ply:SteamID64(), profile:GetCanvas()
local country = Paragon.PlayerCountries[id]
currentCountryKey = country and (country.code .. "|" .. country.name) or ""
state.rosterSelection = id


local identity = vgui.Create("DPanel", body)
identity:SetPaintBackground(false)
identity:Dock(TOP)
identity:SetTall(S(58))
identity:DockMargin(0, 0, 0, S(16))

local avatar = createAvatar(identity, ply, 64)
avatar:SetWide(S(50))
avatar:Dock(LEFT)
avatar:DockMargin(0, S(4), S(14), S(4))

local link = Controls.IconButton(identity, Paradox.L("open_steam_profile"), "external_link", function()
gui.OpenURL("https://steamcommunity.com/profiles/" .. id)
end)
link:SetWide(S(34))
link:Dock(RIGHT)
link:DockMargin(S(8), S(12), 0, S(12))

local onlineLbl = Controls.Label(identity, Paradox.L("player_online"), "metaStrong12")
onlineLbl:SetWrap(false)
onlineLbl:SetTextColor((G.tones.success and G.tones.success.fg) or C.success)
onlineLbl:SetContentAlignment(6)
onlineLbl:Dock(RIGHT)
onlineLbl:SetWide(S(72))

local capBox = vgui.Create("DPanel", identity)
capBox:SetPaintBackground(false)
capBox:Dock(FILL)
Controls.Heading(capBox, ply:Nick(), "title", 26)
local badgeRow = vgui.Create("DPanel", capBox)
badgeRow:SetPaintBackground(false)
badgeRow:Dock(TOP)
badgeRow:SetTall(S(24))
badgeRow:DockMargin(0, S(4), 0, 0)
local rankPill = Controls.Badge(badgeRow, ply:GetUserGroup() or "user", "neutral")
rankPill:Dock(LEFT)

if country then
local countryBadge = makeCountryBadge(badgeRow, country)
countryBadge:Dock(LEFT)
countryBadge:DockMargin(S(8), 0, 0, 0)
end

Controls.Divider(body):DockMargin(0, 0, 0, S(16))


local idGrid = vgui.Create("DPanel", body)
idGrid:SetPaintBackground(false)
idGrid:Dock(TOP)
idGrid:SetTall(S(64))
idGrid:DockMargin(0, 0, 0, S(16))

local s1 = makeCopyField(idGrid, "SteamID", ply:SteamID() or "—")
s1:Dock(LEFT)
local s2 = makeCopyField(idGrid, "SteamID64", id)
s2:Dock(FILL)
s2:DockMargin(S(14), 0, 0, 0)
idGrid.PerformLayout = function(_, w) s1:SetWide(math.floor((w - S(14)) / 2)) end

Controls.Divider(body):DockMargin(0, 0, 0, S(16))


buildRankAssigner(body, state, ply, id)


local modHdr = Controls.Heading(body, Paradox.L("player_moderation"), "title", 26)
modHdr:DockMargin(0, 0, 0, S(10))

local flow = vgui.Create("DIconLayout", body)
flow:Dock(TOP)
flow:DockMargin(0, 0, 0, S(16))
flow:SetSpaceX(S(8))
flow:SetSpaceY(S(8))
if flow.SetStretchHeight then flow:SetStretchHeight(true) end

local ordered = {}
for _, cmd in ipairs(state.commands) do
if (cmd.target == "online" or cmd.target == "steamid") and Controls.IsDestructive(cmd.id) then
ordered[#ordered + 1] = cmd
end
end
for _, cmd in ipairs(state.commands) do
if (cmd.target == "online" or cmd.target == "steamid") and not Controls.IsDestructive(cmd.id) then
ordered[#ordered + 1] = cmd
end
end

for _, command in ipairs(ordered) do
local btn = Controls.AdminButton(flow, command.label)
btn.paradoxVariant = Controls.IsDestructive(command.id) and "danger" or nil
btn:SetTall(S(34))

if isstring(command.description) and command.description ~= "" then
btn:SetTooltip(command.description)
end
if surface and surface.SetFont and surface.GetTextSize then
surface.SetFont(UI.GetFont("label14"))
btn:SetWide(math.max(S(78), math.ceil(surface.GetTextSize(command.label)) + S(28)))
else
btn:SetWide(S(110))
end

btn.DoClick = function()
state.selectedCommand, state.selectedPlayer = command.id, id
state.route("commands")
end
end
end

local topSearch, refreshList
if state.setTopSearch then
topSearch = state.setTopSearch(Paradox.L("search_players"), function()
if refreshList then refreshList() end
end, "")
end

local initialTarget = state.rosterSelection or state.selectedPlayer
_, refreshList = Controls.PlayerList(pane.List, initialTarget, show, true, topSearch)

hook.Add(COUNTRIES_HOOK, profile, function(_, updatedSid)
if not IsValid(currentPlayer) then return end

local currentId = currentPlayer:SteamID64()

if updatedSid ~= nil and updatedSid ~= currentId then return end

local nextCountry = Paragon.PlayerCountries[currentId]
local nextKey = nextCountry and (nextCountry.code .. "|" .. nextCountry.name) or ""

if nextKey ~= currentCountryKey then show(currentPlayer) end
end)

local profileOnRemove = profile.OnRemove
profile.OnRemove = function(self)
hook.Remove(COUNTRIES_HOOK, self)

if profileOnRemove then profileOnRemove(self) end
end

parent.RefreshState = function(newState)
state = newState
local cnt = #player.GetHumans()
leftCount:SetText(Paradox.L("players_count", cnt))

if state.setSubtitle then state.setSubtitle(Paradox.L("sub_players_online", cnt)) end

if refreshOffline then refreshOffline(newState) end

if IsValid(currentPlayer) then show(currentPlayer) end
end

return pane
end

