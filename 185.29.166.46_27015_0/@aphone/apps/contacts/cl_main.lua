-- oink.industries
-- lua source: @aphone/apps/contacts/cl_main.lua
local APP = {}

APP.name = aphone.L("Contacts")
APP.icon = "akulla/aphone/app_contacts.png"

local scale = aphone.GUI.ScaledSize
local fit = aphone.GUI.Frosted.FitText
local text = aphone.LanguageTable.ContactsUI or {
mine = "My card", add = "Add contact", edit = "Edit contact", remove = "Delete",
cancel = "Cancel", name = "Name", number = "Phone number",
empty = "No saved contacts", noResults = "No matching contacts",
call = "Call", offline = "Contact offline"
}

local background = Color(239, 244, 246)
local card = Color(250, 252, 253)
local ink = Color(21, 39, 50)
local muted = Color(74, 94, 105)
local line = Color(220, 229, 232)
local soft = Color(227, 236, 239)
local accent = Color(12, 104, 109)
local accentFill = Color(210, 235, 233)
local hovered = Color(224, 240, 240)
local danger = Color(149, 45, 59)

local accents = {}
for replacement, letters in pairs({
a = "ÀÁÂÃÄÅàáâãäå", ae = "Ææ", c = "Çç", e = "ÈÉÊËèéêë",
i = "ÌÍÎÏìíîï", n = "Ññ", o = "ÒÓÔÕÖØòóôõöø", oe = "Œœ",
u = "ÙÚÛÜùúûü", y = "ÝŸýÿ", ss = "ßẞ"
}) do
for letter in letters:gmatch(utf8.charpattern) do accents[letter] = replacement end
end

local function searchKey(value)
return string.Trim(value):gsub(utf8.charpattern, accents):lower()
end

local function digits(value)
return (value:gsub("%D", ""))
end

local function avatar(parent, name, ply, steamID, size)
local slot = vgui.Create("DPanel", parent)
slot:SetSize(size, size)
slot:SetMouseInputEnabled(false)

local initials = ""
for word in name:gmatch("%S+") do
initials = initials .. utf8.sub(word, 1, 1)
if utf8.len(initials) == 2 then break end
end
initials = initials ~= "" and initials:upper() or "?"
local font = aphone:GetFont("Little2")

function slot:Paint(w, h)
draw.RoundedBox(h / 2, 0, 0, w, h, accentFill)
draw.SimpleText(initials, font, w / 2, h / 2, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

if IsValid(ply) or steamID then
local image = vgui.Create("aphone_CircleAvatar", slot)
image:Dock(FILL)
if IsValid(ply) then
image:SetPlayer(ply, 64)
else
image:SetSteamID(steamID, 64)
end
end
return slot
end

function APP:Open(main, mainX, mainY, landscape)
local margin = scale(22)
local fontTitle = aphone:GetFont("Roboto40_700")
local fontName = aphone:GetFont("Small")
local fontSmall = aphone:GetFont("Roboto18_500")
local fontBold = aphone:GetFont("Little2")
local phoneIcon = aphone:GetFont("SVG_25")
local localPlayer = LocalPlayer()
local contacts = aphone.Contacts
local cacheKey = "ContactsProfile_" .. game.GetIPAddress()
local profiles = aphone.Clientside.GetSetting(cacheKey, {})

local function remember(id, ply)
local key = tostring(id)
local steamID = ply:SteamID64()
if #steamID ~= 17 or not steamID:match("^%d+$") then steamID = nil end
local number = ply:aphone_GetNumber()
local older = profiles[key]
steamID = steamID or (older and older.steamID)
if older and older.number == number and older.steamID == steamID then return older end

local profile = {number = number, steamID = steamID}
profiles[key] = profile
aphone.Clientside.SaveSetting(cacheKey, profiles)
return profile
end

function main:Paint(w, h)
surface.SetDrawColor(background)
surface.DrawRect(0, 0, w, h)
end
main:Phone_DrawTop(mainX, mainY, true)

local header = vgui.Create("DPanel", main)
header:Dock(TOP)
header:DockMargin(margin, scale(43), margin, scale(12))
header:SetTall(scale(51))

function header:Paint(_, h)
draw.SimpleText(APP.name, fontTitle, 0, h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local showEditor
local add = vgui.Create("DButton", header)
add:Dock(RIGHT)
add:DockMargin(0, scale(4), 0, scale(4))
add:SetWide(scale(43))
add:SetText("")
add:SetTooltip(text.add)

function add:Paint(w, h)
local centerX, centerY = w / 2, h / 2
local length, stroke = scale(17), math.max(1, scale(2))
draw.RoundedBox(h / 2, 0, 0, w, h, self:IsHovered() and hovered or accentFill)
surface.SetDrawColor(accent)
surface.DrawRect(centerX - length / 2, centerY - stroke / 2, length, stroke)
surface.DrawRect(centerX - stroke / 2, centerY - length / 2, stroke, length)
end

function add:DoClick()
showEditor()
end

local directory = vgui.Create("DPanel", main)
directory:Dock(FILL)
directory:DockMargin(margin, 0, margin, scale(7))
directory:SetPaintBackground(false)

local details = vgui.Create("DPanel", directory)
details:SetPaintBackground(false)
if landscape then
details:Dock(LEFT)
details:SetWide(scale(252))
details:DockMargin(0, 0, scale(18), 0)
else
details:Dock(TOP)
details:SetTall(scale(146))
end

local query = ""
local rebuild
local search = vgui.Create("DButton", details)
search:Dock(TOP)
search:DockMargin(0, 0, 0, scale(10))
search:SetTall(scale(43))
search:SetFont(fontSmall)
search:SetText(aphone.L("Search"))
search:SetContentAlignment(4)
search:SetTextInset(scale(40), 0)
search:SetTextColor(muted)

function search:Paint(_, h)
draw.RoundedBox(h / 2, 0, 0, self:GetWide(), h, self:IsHovered() and line or soft)
local x, y = scale(19), h / 2 - scale(2)
local r = scale(5.5)
surface.DrawCircle(x, y, r, muted)
surface.SetDrawColor(muted)
surface.DrawLine(x + r * 0.65, y + r * 0.65, x + r * 1.48, y + r * 1.48)
end

function search:DoClick()
self:Phone_AskTextEntry(query, 64)
end

function search:textChange(value)
if query == value then return end
query = value
self:SetTextColor(ink)
rebuild(true)
end

function search:textEnd(value)
value = string.Trim(value)
self:textChange(value)
self:SetText(value == "" and aphone.L("Search") or value)
self:SetTextColor(value == "" and muted or ink)
end

local own = vgui.Create("DPanel", details)
own:Dock(TOP)
own:SetTall(scale(82))
own:SetMouseInputEnabled(false)
local ownAvatar = avatar(own, localPlayer:Nick(), localPlayer, nil, scale(47))
ownAvatar:SetPos(scale(12), scale(17))
local ownName
function own:PerformLayout(w)
ownName = fit(localPlayer:Nick(), fontName, w - scale(84))
end

function own:Paint(w, h)
draw.RoundedBox(scale(20), 0, 0, w, h, card)
local x = scale(72)
draw.SimpleText(text.mine, fontSmall, x, h * 0.24, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(ownName or localPlayer:Nick(), fontName, x, h * 0.50, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
local number = localPlayer.aphone_number and localPlayer:aphone_GetNumber() or aphone.L("No_Number")
draw.SimpleText(number, fontSmall, x, h * 0.77, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local rail = vgui.Create("DScrollPanel", directory)
rail:Dock(RIGHT)
rail:DockMargin(scale(5), 0, 0, 0)
rail:SetWide(scale(25))
rail:aphone_PaintScroll()

local list = vgui.Create("DScrollPanel", directory)
list:Dock(FILL)
list:aphone_PaintScroll()

function list:Paint(w, h)
draw.RoundedBox(scale(15), 0, 0, w, h, card)
end

rebuild = function(fromSearch)
local previousScroll = fromSearch and 0 or list:GetVBar():GetScroll()
list:Clear()
rail:Clear()

local online, entries = {}, {}
for _, ply in ipairs(player.GetHumans()) do
local id = ply:aphone_GetID()
if id ~= 0 and ply.aphone_number then online[id] = ply end
end

local term = searchKey(query)
local numericTerm = term:match("^%+?[%d%s%.%-]+$") and digits(term)
local serviceCount = 0
for _, service in SortedPairs(aphone.SpecialNumbers) do
if (not service.showcondition or service.showcondition()) and
(term == "" or searchKey(service.name):find(term, 1, true)) then
serviceCount = serviceCount + 1
local row = vgui.Create("DButton", list)
row:Dock(TOP)
row:SetTall(scale(67))
row:SetText("")
row:SetTooltip(service.desc or service.name)
row.DoClick = service.func
function row:Paint(w, h)
if self:IsHovered() then draw.RoundedBox(scale(9), scale(5), 0, w - scale(10), h, hovered) end
surface.SetMaterial(service.icon)
surface.SetDrawColor(color_white)
surface.DrawTexturedRect(scale(14), scale(16), scale(35), scale(35))
draw.SimpleText(fit(service.name, fontName, w - scale(80)), fontName,
scale(63), h * 0.34, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText("Service", fontSmall, scale(63), h * 0.72, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end
end
for id, savedName in pairs(contacts.GetContacts()) do
local name = utf8.force(savedName)
local ply = online[id]
local profile = IsValid(ply) and remember(id, ply) or profiles[tostring(id)]
local number = profile and profile.number or aphone.GetNumber(id)
local key = searchKey(name)
if term == "" or key:find(term, 1, true) or
(numericTerm and numericTerm ~= "" and digits(number):find(numericTerm, 1, true)) then
local initial = key:match("^[a-z]")
entries[#entries + 1] = {
id = id, name = name, key = key, letter = initial and initial:upper() or "#",
number = number, ply = ply, steamID = profile and profile.steamID
}
end
end

table.sort(entries, function(a, b)
if a.letter ~= b.letter then
if a.letter == "#" then return false end
if b.letter == "#" then return true end
return a.letter < b.letter
end
if a.key ~= b.key then return a.key < b.key end
return a.id < b.id
end)

local currentLetter
for _, entry in ipairs(entries) do
if entry.letter ~= currentLetter then
currentLetter = entry.letter
local letter = currentLetter
local section = vgui.Create("DPanel", list)
section:Dock(TOP)
section:SetTall(scale(31))
section:SetMouseInputEnabled(false)
function section:Paint(w, h)
draw.RoundedBox(scale(8), scale(7), scale(3), w - scale(14), h - scale(5), soft)
draw.SimpleText(letter, fontBold, scale(14), h / 2, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local jump = vgui.Create("DButton", rail)
jump:Dock(TOP)
jump:SetTall(scale(21))
jump:SetText("")
jump:SetTooltip(letter)
function jump:Paint(w, h)
if self:IsHovered() then draw.RoundedBox(scale(7), 0, 0, w, h, accentFill) end
draw.SimpleText(letter, fontSmall, w / 2, h / 2, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
function jump:DoClick()
list:InvalidateLayout(true)
list:GetVBar():SetScroll(section:GetY())
end
end

local row = vgui.Create("DButton", list)
row:Dock(TOP)
row:SetTall(scale(67))
row:SetText("")
row:SetTooltip(entry.name .. "\n" .. entry.number)
local face = avatar(row, entry.name, entry.ply, entry.steamID, scale(39))
face:SetPos(scale(12), scale(14))
local dial = vgui.Create("DButton", row)
dial:SetText("")
dial:SetSize(scale(38, 38))
dial:SetVisible(false)

function row:Think()
local highlighted = self:IsHovered() or self:IsChildHovered()
if dial:IsVisible() == highlighted then return end
dial:SetVisible(highlighted)
if highlighted then
dial:SetTooltip(IsValid(entry.ply) and entry.ply ~= localPlayer and text.call or text.offline)
end
end

function dial:Paint(w, h)
local available = IsValid(entry.ply) and entry.ply ~= localPlayer
draw.RoundedBox(h / 2, 0, 0, w, h, available and (self:IsHovered() and hovered or accentFill) or soft)
draw.SimpleText("o", phoneIcon, w / 2, h / 2, available and accent or muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function dial:DoClick()
aphone.Call.Request(entry.ply)
end

local name, number
function row:PerformLayout(w, h)
local width = w - scale(117)
name = fit(entry.name, fontName, width)
number = fit(entry.number, fontSmall, width)
dial:SetPos(w - scale(51), (h - dial:GetTall()) / 2)
end
function row:Paint(w, h)
local highlighted = self:IsHovered() or self:IsChildHovered()
if highlighted then
draw.RoundedBox(scale(9), scale(5), 0, w - scale(10), h, hovered)
end
local x = scale(63)
draw.SimpleText(name or entry.name, fontName, x, h * 0.34, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(number or entry.number, fontSmall, x, h * 0.72, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
surface.SetDrawColor(line)
surface.DrawRect(x, h - 1, w - x - scale(13), 1)
if not highlighted then
surface.SetDrawColor(muted)
surface.DrawLine(w - scale(18), h / 2 - scale(4), w - scale(14), h / 2)
surface.DrawLine(w - scale(14), h / 2, w - scale(18), h / 2 + scale(4))
end
end
function row:DoClick()
showEditor(entry)
end
end

rail:SetVisible(#entries > 0)
if #entries == 0 and serviceCount == 0 then
local empty = vgui.Create("DLabel", list)
empty:Dock(TOP)
empty:SetTall(scale(75))
empty:SetFont(fontSmall)
empty:SetTextColor(muted)
empty:SetContentAlignment(5)
empty:SetText(term == "" and text.empty or text.noResults)
end
list:InvalidateLayout(true)
list:GetVBar():SetScroll(previousScroll)
directory:aphone_RemoveCursor()
end

showEditor = function(entry)
directory:SetVisible(false)
add:SetVisible(false)

local sheet = vgui.Create("DPanel", main)
sheet:Dock(TOP)
local side = landscape and math.max(margin, (mainX - scale(490)) / 2) or margin
sheet:DockMargin(side, 0, side, scale(5))
sheet:DockPadding(scale(14, 9, 14, 12))
sheet:SetTall(scale(236))
function sheet:Paint(w, h)
draw.RoundedBox(scale(20), 0, 0, w, h, card)
end

local function dismiss()
sheet:Remove()
directory:SetVisible(true)
add:SetVisible(true)
end

local title = vgui.Create("DLabel", sheet)
title:Dock(TOP)
title:SetTall(scale(37))
title:SetFont(fontName)
title:SetTextColor(ink)
title:SetText(entry and text.edit or text.add)

local function field(label, value, limit)
local input = vgui.Create(limit and "DButton" or "DLabel", sheet)
input:Dock(TOP)
input:DockMargin(0, 0, 0, scale(8))
input:SetTall(scale(39))
input:SetFont(fontSmall)
input:SetTextInset(scale(12), 0)
input:SetContentAlignment(4)
input:SetTextColor(value ~= "" and ink or muted)
input:SetText(value ~= "" and value or label)
input.value = value
function input:Paint(w, h)
draw.RoundedBox(scale(11), 0, 0, w, h, soft)
end
if limit then
input:SetTooltip(label)
function input:DoClick()
self:Phone_AskTextEntry(self.value, limit)
end
function input:textEnd(updated)
self.value = string.Trim(utf8.sub(updated, 1, limit))
self:SetText(self.value ~= "" and self.value or label)
self:SetTextColor(self.value ~= "" and ink or muted)
end
end
return input
end

local nameField = field(text.name, entry and entry.name or "", 32)
local numberField = field(text.number, entry and entry.number or "", not entry and 48)
local feedback = vgui.Create("DLabel", sheet)
feedback:Dock(TOP)
feedback:SetTall(scale(24))
feedback:SetFont(fontSmall)
feedback:SetTextColor(danger)
feedback:SetText("")

local actions = vgui.Create("DPanel", sheet)
actions:Dock(BOTTOM)
actions:SetTall(scale(41))
actions:SetPaintBackground(false)
local function action(label, paint, color, callback)
local button = vgui.Create("DButton", actions)
button:SetText(label)
button:SetFont(fontSmall)
button:SetTextColor(color)
button.DoClick = callback
function button:Paint(w, h)
draw.RoundedBox(h / 2, 0, 0, w, h, self:IsHovered() and hovered or paint)
end
end
action(text.cancel, soft, ink, dismiss)
if entry then
action(text.remove, soft, danger, function()
contacts.Remove(entry.id)
profiles[tostring(entry.id)] = nil
aphone.Clientside.SaveSetting(cacheKey, profiles)
dismiss()
rebuild()
end)
end
action(aphone.L("Confirm"), accentFill, accent, function()
if nameField.value == "" then
feedback:SetText(aphone.L("PutName"))
return
end

if entry then
contacts.ChangeName(entry.id, nameField.value)
else
local wanted = digits(numberField.value)
if wanted == "" then
feedback:SetText(aphone.L("PutNumber"))
return
end
local matching
for _, ply in ipairs(player.GetHumans()) do
if ply:aphone_GetID() ~= 0 and ply.aphone_number and digits(ply:aphone_GetNumber()) == wanted then
matching = ply
break
end
end
if not IsValid(matching) then
feedback:SetText(aphone.L("PlayerNotFound"))
return
end
local id = matching:aphone_GetID()
if contacts.GetName(id) then
feedback:SetText(aphone.L("Already_Exist"))
return
end
contacts.Add(id, nameField.value)
remember(id, matching)
end
dismiss()
rebuild()
end)

function actions:PerformLayout(w, h)
local children = self:GetChildren()
local gap = scale(6)
local width = (w - gap * (#children - 1)) / #children
for i, button in ipairs(children) do
button:SetSize(width, h)
button:SetPos((i - 1) * (width + gap), 0)
end
end
main:aphone_RemoveCursor()
end

rebuild()
main:aphone_RemoveCursor()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

