-- oink.industries
-- lua source: @aphone/apps/call/cl_main.lua

local APP = {}

local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = aphone.L("Calls") or "Appels"
APP.icon = "akulla/aphone/app_calls.png"
APP.Order = 1

function APP:NotifyCount()
return tonumber(aphone.Clientside.GetSetting("callmissed", 0)) or 0
end

local function findOnlineByNumber()
local byNumber = {}
local byID = {}
local me = LocalPlayer()

for _, ply in player.Iterator() do
if ply ~= me and not ply:IsBot() and ply.aphone_number then
byNumber[ply:aphone_GetNumber()] = ply
byID[ply:aphone_GetID()] = ply
end
end

return byNumber, byID
end

function APP:Open(main, mainX, mainY, landscape)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local root, compact = ui.SetupRoot(main, mainX, mainY)
local activeTab = "keypad"
local digits = ""
local byNumber, byID = findOnlineByNumber()

if self:NotifyCount() > 0 then
aphone.Clientside.SaveSetting("callmissed", 0, true)
end

local banner = ui.CreateStatusBanner(root)
local body = vgui.Create("DPanel", root)
body:Dock(FILL)
body:SetPaintBackground(false)

local renderTab

ui.CreateHeader(root, APP.name, LocalPlayer().aphone_number and LocalPlayer():aphone_GetNumber() or nil, {
compact = compact,
onRefresh = function()
byNumber, byID = findOnlineByNumber()
renderTab()
end
})

ui.CreateTabs(root, {
{key = "keypad", label = "Clavier"},
{key = "recent", label = "Récents"},
{key = "services", label = "Urgences"}
}, activeTab, function(nextTab)
activeTab = nextTab
renderTab()
end)


banner:SetZPos(3)
body:SetZPos(4)

local function buildKeypad(container)
local display = vgui.Create("DPanel", container)
display:Dock(TOP)
display:SetTall(math.floor(scale(compact and 54 or 68)))
display:DockMargin(0, 0, 0, math.floor(scale(8)))

local displayFormatted = aphone.FormatNumber("0")
local displayTargetFit = "Saisir un numéro"
local displayHasTarget = false
local displayWidth = 0

local function refreshDisplay(w)
if w and w > 0 then
displayWidth = w
end

displayFormatted = digits ~= "" and aphone.FormatNumber(digits) or aphone.FormatNumber("0")
local target = digits ~= "" and byNumber[displayFormatted] or nil
displayHasTarget = IsValid(target)
local targetName = displayHasTarget and aphone.GetName(target)
or (digits == "" and "Saisir un numéro" or "Correspondant inconnu")

if displayWidth > 0 then
displayTargetFit = frosted.FitText(targetName, fonts.small, displayWidth - scale(20))
else
displayTargetFit = targetName
end
end

function display:PerformLayout(w)
refreshDisplay(w)
end

function display:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, c.card)
draw.SimpleText(displayFormatted, fonts.heading, w / 2, h * 0.36, digits ~= "" and c.accent or c.muted,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(displayTargetFit, fonts.small, w / 2, h * 0.74,
displayHasTarget and c.success or c.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local actionRow = vgui.Create("DPanel", container)
actionRow:Dock(BOTTOM)
actionRow:SetTall(math.floor(scale(compact and 36 or 44)))
actionRow:DockMargin(0, math.floor(scale(8)), 0, 0)
actionRow:SetPaintBackground(false)

local clearBtn = ui.CreateActionButton(actionRow, "Effacer", "secondary", function()
digits = string.sub(digits, 1, -2)
refreshDisplay()
end)
local callBtn = ui.CreateActionButton(actionRow, "Appeler", "primary", function()
if digits == "" then
banner:Show("Saisissez un numéro avant d'appeler.", "warning")
return
end

local formatted = aphone.FormatNumber(digits)
local target = byNumber[formatted]

if not IsValid(target) then
banner:Show("Numéro introuvable ou hors ligne.", "error")
return
end

aphone.Call.Request(target)
end)

function actionRow:PerformLayout(w, h)
local gap = math.floor(scale(8))
local half = math.floor((w - gap) / 2)
clearBtn:SetPos(0, 0)
clearBtn:SetSize(half, h)
callBtn:SetPos(half + gap, 0)
callBtn:SetSize(w - half - gap, h)
end

local gridHost = vgui.Create("DPanel", container)
gridHost:Dock(FILL)
gridHost:SetPaintBackground(false)

local keys = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"}
local keyButtons = {}

for i = 1, #keys do
local symbol = keys[i]
local btn = vgui.Create("DButton", gridHost)
btn:SetText("")
keyButtons[i] = btn

function btn:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 12, self:IsHovered() and c.highlight or c.card)
draw.SimpleText(symbol, fonts.heading, w / 2, h / 2, self:IsHovered() and c.accent or c.text,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function btn:DoClick()
if symbol == "*" or symbol == "#" then return end

if #digits >= (aphone.digitscount or 8) then return end

digits = digits .. symbol
refreshDisplay()
end
end

function gridHost:PerformLayout(w, h)
local gap = math.floor(scale(6))
local colW = math.floor((w - gap * 2) / 3)
local rowH = math.floor((h - gap * 3) / 4)

for i = 1, #keyButtons do
local col = (i - 1) % 3
local row = math.floor((i - 1) / 3)
keyButtons[i]:SetPos(col * (colW + gap), row * (rowH + gap))
keyButtons[i]:SetSize(colW, rowH)
end
end
end

local function buildRecent(container)
local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local history = aphone.Clientside.GetSetting("callhistory", {})

if #history == 0 then
ui.CreateEmptyState(scroll, "Aucun appel récent", "Vos appels entrants et sortants apparaîtront ici.")
return
end

for i = 1, math.min(#history, 30) do
local entry = history[i]
local targetID = entry.targetID
local onlinePly = byID[targetID]
local callerName = IsValid(onlinePly) and aphone.GetName(onlinePly) or aphone.GetName(targetID)
local missed = not entry.is_caller and entry.p
local dirLabel = entry.is_caller and "Sortant" or (missed and "Manqué" or "Entrant")
local durText = (entry.time or 0) > 0 and (entry.time .. "s") or "—"
local subLine = dirLabel .. " · " .. durText
local callerFit = callerName

local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 48 or 56)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))
row:SetText("")

function row:PerformLayout(w)
callerFit = frosted.FitText(callerName, fonts.bold, w - scale(96))
end

function row:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 12, self:IsHovered() and c.cardHover or c.card)
local barColor = missed and c.danger or (entry.is_caller and c.accent or c.success)
draw.RoundedBox(2, scale(5), scale(10), scale(3), h - scale(20), barColor)
draw.SimpleText(callerFit, fonts.bold,
scale(16), h * 0.34, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(subLine, fonts.small,
scale(16), h * 0.72, missed and c.danger or c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(IsValid(onlinePly) and "Rappeler" or "Hors ligne", fonts.small,
w - scale(12), h * 0.5, IsValid(onlinePly) and c.accent or c.muted,
TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
if not IsValid(onlinePly) then
banner:Show("Correspondant hors ligne.", "warning")
return
end

aphone.Call.Request(onlinePly)
end
end
end

local function buildServices(container)
local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local count = 0

for _, service in SortedPairs(aphone.SpecialNumbers or {}) do
if not service.showcondition or service.showcondition() then
count = count + 1
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 54 or 64)))
row:DockMargin(0, 0, 0, math.floor(scale(8)))
row:SetText("")
row:SetTooltip(service.desc or service.name)

local descRaw = service.desc or "Ligne prioritaire"
local nameFit = service.name
local descFit = descRaw

function row:PerformLayout(w)
local avail = w - scale(compact and 52 or 62) - scale(12)
nameFit = frosted.FitText(service.name, fonts.bold, avail)
descFit = frosted.FitText(descRaw, fonts.small, avail)
end

function row:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, self:IsHovered() and c.highlight or c.card)

if service.icon and not service.icon:IsError() then
local iconSide = scale(compact and 30 or 38)
surface.SetDrawColor(color_white)
surface.SetMaterial(service.icon)
surface.DrawTexturedRect(scale(12), (h - iconSide) / 2, iconSide, iconSide)
end

local tx = scale(compact and 52 or 62)
draw.SimpleText(nameFit, fonts.bold,
tx, h * 0.34, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(descFit,
fonts.small, tx, h * 0.70, c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
service.func()
banner:Show("Appel vers " .. service.name .. " lancé.", "info")
end
end
end

if count == 0 then
ui.CreateEmptyState(scroll, "Aucun service configuré",
"Les numéros d'urgence de la faction s'afficheront ici.")
end
end

renderTab = function()
body:Clear()

if landscape then
local leftCol = vgui.Create("DPanel", body)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor(mainX * 0.44))
leftCol:DockMargin(0, 0, math.floor(scale(14)), 0)
leftCol:SetPaintBackground(false)

local rightCol = vgui.Create("DPanel", body)
rightCol:Dock(FILL)
rightCol:SetPaintBackground(false)

buildKeypad(leftCol)

if activeTab == "services" then
buildServices(rightCol)
else
buildRecent(rightCol)
end
elseif activeTab == "keypad" then
buildKeypad(body)
elseif activeTab == "recent" then
buildRecent(body)
else
buildServices(body)
end

main:aphone_RemoveCursor()
end

renderTab()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

