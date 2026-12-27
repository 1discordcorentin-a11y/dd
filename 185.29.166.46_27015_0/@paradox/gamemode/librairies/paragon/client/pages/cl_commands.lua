-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/pages/cl_commands.lua
local UI, Controls = Paradox.UI, Paragon.Controls
local S, C = UI.Scale, UI.Theme.colors
local G = Controls.Palette or {
muted = C.muted,
text = C.text,
divider = C.divider,
tones = {danger = {fg = C.danger}},
}
local Tools = Paragon.Tools

local function isFiniteNumber(value)
return isnumber(value) and value == value and (value - value) == 0
end

local function readValidatedFields(fieldInputs)
local fields = {}
for _, item in ipairs(fieldInputs) do
local field = item.field
local raw = item.read()
local text = raw and string.Trim(raw) or ""
if text == "" then
if not field.optional then return nil end
elseif field.kind == "text" then
if #text > (field.maxLength or 255) or text:find("%c") then return nil end

fields[field.name] = text
elseif field.kind == "number" then
local number = tonumber(text)
if not isFiniteNumber(number) then return nil end

if field.integer and number % 1 ~= 0 then return nil end

if (field.min ~= nil and number < field.min) or (field.max ~= nil and number > field.max) then
return nil
end

fields[field.name] = text
else
fields[field.name] = text
end
end

return fields
end

local function buildDynamicFields(body, command, update)
local fieldInputs = {}
for _, field in ipairs(command.fields or {}) do
local cap = Controls.Heading(body, field.label, "meta12", 20)
cap:SetTextColor(G.muted)
cap:DockMargin(0, S(6), 0, S(4))
if field.kind == "choice" then
local selectedOption = ""
local combo = Controls.ComboBox and Controls.ComboBox(body) or UI.Create("DComboBox", body)
combo:Dock(TOP)
combo:DockMargin(0, 0, 0, S(10))
combo:SetTall(S(38))
combo:SetSortItems(false)
if field.optional then
combo:AddChoice(field.placeholder ~= "" and field.placeholder or Paradox.L("none"), "", true)
end

for index, option in ipairs(field.options or {}) do
local pick = not field.optional and index == 1
combo:AddChoice(option, option, pick)
if pick then selectedOption = option end
end
combo.OnSelect = function(_, _, _, value)
selectedOption = value or ""
update()
end
fieldInputs[#fieldInputs + 1] = {field = field, read = function() return selectedOption end}
else
local fallback = field.optional and Paradox.L("optional") or ""
local hint = field.placeholder ~= "" and field.placeholder or fallback
local entry = Controls.Entry(body, hint)
entry.OnValueChange = update
fieldInputs[#fieldInputs + 1] = {field = field, read = function() return entry:GetValue() end}
end
end

return fieldInputs
end

function Tools.commands(parent, state)
local pane = Controls.AdminColumns(parent, 294, 0.30)

local leftHdr = Controls.Heading(pane.List, Paradox.L("page_commands"), "title", 28)
leftHdr:DockMargin(S(4), 0, 0, S(10))

local search, refresh
if state.setTopSearch then
search = state.setTopSearch(Paradox.L("search_commands"), function()
if refresh then refresh() end
end, "")
else
search = Controls.Entry(pane.List, Paradox.L("search_commands"), true)
end

local list = Controls.Scroll(pane.List)
list.paradoxCanvasPadding = 0

local footer = vgui.Create("DPanel", pane.Details)
footer:SetTall(S(50))
footer:Dock(BOTTOM)
footer:DockMargin(0, S(10), 0, 0)
footer.Paint = function(_, w)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, 0, w, 1)
end
local submit = Controls.AdminButton(footer, "")
submit:Dock(RIGHT)
submit:DockMargin(0, S(12), 0, 0)
submit:SetTall(S(38))
footer.PerformLayout = function(_, width) submit:SetWide(math.min(S(210), math.floor(width * 0.45))) end

local form = Controls.Scroll(pane.Details)
form.paradoxCanvasPadding = 0
local dangerColor = (G.tones and G.tones.danger and G.tones.danger.fg) or C.danger

local function show(command)
form:Clear()
submit:SetVisible(command ~= nil)
if not command then return Controls.EmptyList(form, Paradox.L("select_command")) end

state.selectedCommand = command.id
local body = form:GetCanvas()
local target, duration, reason, durationLabel
local fieldInputs = {}
local optional = command.allowZeroMinutes == true or command.id == "ban"
local cap = command.id == "ban" and state.banLimit or 0

local function values()
local id = target and string.Trim(target:GetValue()) or state.selectedPlayer or ""

if command.target == "online" and (id == "" or not IsValid(player.GetBySteamID64(id))) then return end

if command.target == "steamid" and not Paragon.IsValidSteamID64(id) then return end

local minutes = 0
if duration then
local text = string.Trim(duration:GetValue())

if optional and text == "" then text = "0" end

minutes = text:match("^%d+$") and tonumber(text)
if not minutes or (minutes == 0 and not optional) or minutes > Paragon.MaxMinutes() then return end

if cap > 0 and minutes > cap then return end
end

local message = reason and string.Trim(reason:GetValue()) or ""
if #message > 255 or message:find("%c") then return end

local fields = readValidatedFields(fieldInputs)
if not fields then return end

return id, minutes, message, fields
end

local function update()
if duration and cap > 0 then
local tooLong = (tonumber(duration:GetValue()) or 0) > cap
durationLabel:SetText(
tooLong and Paradox.L("max_duration", cap) or Paradox.L("commands_duration_minutes")
)
durationLabel:SetTextColor(tooLong and dangerColor or G.muted)
end

submit:SetEnabled(values() ~= nil)
end

local hasDescription = isstring(command.description) and command.description ~= ""

Controls.Heading(body, command.label, "title", 28)
local sub = Controls.Label(body, (command.category or "") .. " · " .. command.id, "meta12")
sub:SetTextColor(G.muted)
sub:SetWrap(false)
sub:SetTall(S(18))
sub:Dock(TOP)
sub:DockMargin(0, S(2), 0, S(hasDescription and 8 or 14))

if hasDescription then
local desc = Controls.Label(body, command.description, "body14")
desc:SetTextColor(G.muted)
desc:SetTall(S(20))

if desc.SetAutoStretchVertical then desc:SetAutoStretchVertical(true) end

desc:Dock(TOP)
desc:DockMargin(0, 0, 0, S(14))
end

if Controls.Divider then Controls.Divider(body):DockMargin(0, 0, 0, S(16)) end

if command.target == "online" then
local tHdr = Controls.Heading(body, Paradox.L("commands_target"), "label14", 22)
tHdr:DockMargin(0, 0, 0, S(6))
Controls.TargetPicker(body, state, update)
elseif command.target == "steamid" then
local tHdr = Controls.Heading(body, Paradox.L("player_or_steamid"), "label14", 22)
tHdr:DockMargin(0, 0, 0, S(6))
Controls.TargetPicker(body, state, function(ply)
if IsValid(ply) and IsValid(target) then target:SetValue(ply:SteamID64()) end

update()
end)
target = Controls.Entry(body, Paradox.L("steamid_placeholder"))
if state.selectedPlayer then target:SetValue(state.selectedPlayer) end

target.OnValueChange = update
end

if command.minutes then
durationLabel = Controls.Heading(body, Paradox.L("commands_duration_minutes"), "meta12", 20)
durationLabel:SetTextColor(G.muted)
durationLabel:DockMargin(0, S(6), 0, S(4))
local hint = Paradox.L("minutes")
if optional then
if cap > 0 then
hint = Paradox.L("ban_hint_cap", cap)
else
hint = command.id == "ban" and Paradox.L("ban_hint_perm") or Paradox.L("allow_zero_hint")
end
end

duration = Controls.Entry(body, hint)
duration.OnValueChange = update
end

if command.reason then
local rHdr = Controls.Heading(body, Paradox.L("reason"), "meta12", 20)
rHdr:SetTextColor(G.muted)
rHdr:DockMargin(0, S(6), 0, S(4))
reason = Controls.Entry(body, Paradox.L("optional"))
reason.OnValueChange = update
end

fieldInputs = buildDynamicFields(body, command, update)
submit.paradoxVariant = Controls.IsDestructive(command.id) and "danger" or "primary"
submit:SetText(command.label)
submit.DoClick = function()
local id, minutes, message, fields = values()
if id then state.run(command.id, id, minutes, message, fields) end
end
update()
end

refresh = function()
local rows = {}
Controls.CommandList(list, state.commands, search, function(command, body)
local button = Controls.ListRow(body, command.label, nil, state.selectedCommand == command.id)
local hasDescription = isstring(command.description) and command.description ~= ""
local tooltip = hasDescription
and (command.label .. " (" .. command.id .. ")\n" .. command.description)
or (command.label .. " (" .. command.id .. ")")
rows[command.id] = button
button:SetTooltip(tooltip)
button.DoClick = function()
local previous = rows[state.selectedCommand]
if previous then previous.m_bSelected = false end

button.m_bSelected = true
show(command)
end
end)
end

local selected = state.commands[1]
for _, command in ipairs(state.commands) do
if command.id == state.selectedCommand then
selected = command
break
end
end
show(selected)
if not state.setTopSearch and IsValid(search) then search.OnValueChange = refresh end

refresh()

return pane
end

