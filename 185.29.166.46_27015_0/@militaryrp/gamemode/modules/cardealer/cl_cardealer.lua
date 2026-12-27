-- oink.industries
-- lua source: @militaryrp/gamemode/modules/cardealer/cl_cardealer.lua
if not Paradox or not Paradox.CarDealer then return end

local Core = Paradox.CarDealer
local Action = Core.Action
local CD = ParadoxMRP.CarDealer
local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local M = ParadoxMRP.UI

local SHEET_TOP = M.ThemeSwatch("surface", 242)
local SHEET_BOT = M.ThemeSwatch("input", 246)
local CARD_BG = M.ThemeSwatch("raised", 198)
local CARD_BG_HOVER = M.ThemeSwatch("hover", 224)
local CARD_SEL_TOP = Color(36, 73, 107)
local CARD_SEL_BOT = Color(32, 60, 86)
local CARD_SEL_BORDER = Color(48, 97, 143)
local MODAL_SCRIM = Color(6, 9, 13, 196)
local MODAL_INSET = M.ThemeSwatch("canvas", 220)
local TAB_ACTIVE = Color(60, 122, 179, 48)
local TAB_HOVER = Color(60, 122, 179, 22)
local BADGE_WARN_BG = Color(58, 52, 34, 215)
local SWATCH_CHECK_BG = Color(16, 22, 29, 232)
local NAV_TOP = M.ThemeSwatch("canvas", 156)
local NAV_BOT = M.ThemeSwatch("surface", 24)
local WALLPAPER_FR = Material("paradox_mrp/computer/wallpaper_fr.png", "smooth")
local WALLPAPER_RU = Material("paradox_mrp/computer/wallpaper_ru.png", "smooth")
local MAT_WHITE = Material("vgui/white")
local BACKDROP_WHITE = Color(255, 255, 255)
local BACKDROP_FALLBACK = Color(10, 15, 20)
local BACKDROP_VEIL = Color(10, 15, 20, 198)
local VIGNETTE_R, VIGNETTE_G, VIGNETTE_B = 6, 10, 14
local VIGNETTE_EDGE_ALPHA = 115
local VIGNETTE_STEPS = 20
local VIGNETTE_CENTER_U = 0.40
local VIGNETTE_CENTER_V = 0.44

local MODEL_CARD_H = 130
local FICHE_Y = 163
local FICHE_H = 782
local DESC_START_Y = 178
local DESC_LINE_STEP = 28

local backdropVignette
local vignetteW = 0
local vignetteH = 0

local function getFactionWallpaper(factionID)
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)
local key = faction and faction.flagKey or factionID

if key == "ru" or key == "russie" then
return WALLPAPER_RU
end

return WALLPAPER_FR
end

local function ensureBackdropVignette(w, h)
if not Mesh or not mesh or w <= 0 or h <= 0 then return end

if backdropVignette and vignetteW == w and vignetteH == h then return end

if backdropVignette then
backdropVignette:Destroy()
end

backdropVignette = Mesh()
vignetteW, vignetteH = w, h

local pos = Vector(0, 0, 0)

local function pushVertex(i, j)
local u = i / VIGNETTE_STEPS
local v = j / VIGNETTE_STEPS
local dx = (u - VIGNETTE_CENTER_U) / 0.62
local dy = (v - VIGNETTE_CENTER_V) / 0.62
local radial = math.min(1, math.sqrt(dx * dx + dy * dy))
local alpha = math.floor(VIGNETTE_EDGE_ALPHA * radial * radial)
pos:SetUnpacked(u * w, v * h, 0)
mesh.Position(pos)
mesh.Color(VIGNETTE_R, VIGNETTE_G, VIGNETTE_B, alpha)
mesh.AdvanceVertex()
end

mesh.Begin(backdropVignette, MATERIAL_TRIANGLES, VIGNETTE_STEPS * VIGNETTE_STEPS * 2)

for j = 0, VIGNETTE_STEPS - 1 do
for i = 0, VIGNETTE_STEPS - 1 do
pushVertex(i, j)
pushVertex(i + 1, j)
pushVertex(i + 1, j + 1)
pushVertex(i, j)
pushVertex(i + 1, j + 1)
pushVertex(i, j + 1)
end
end

mesh.End()
end

local function paintAtmosphericBackdrop(mat, w, h)
if w <= 0 or h <= 0 then return end

if not mat or mat:IsError() then
surface.SetDrawColor(BACKDROP_FALLBACK)
surface.DrawRect(0, 0, w, h)
else
local mw, mh = mat:Width(), mat:Height()

if mw <= 0 or mh <= 0 then
mw, mh = 1920, 1080
end

local coverScale = math.max(w / mw, h / mh)
local dw = math.ceil(mw * coverScale)
local dh = math.ceil(mh * coverScale)
local dx = math.floor((w - dw) * 0.5)
local dy = math.floor((h - dh) * 0.5)

surface.SetMaterial(mat)
surface.SetDrawColor(BACKDROP_WHITE)
surface.DrawTexturedRect(dx, dy, dw, dh)
end

surface.SetDrawColor(BACKDROP_VEIL)
surface.DrawRect(0, 0, w, h)

if backdropVignette then
local prevBlend = render.GetBlend()
render.SetMaterial(MAT_WHITE)
render.SetBlend(prevBlend * surface.GetAlphaMultiplier())
backdropVignette:Draw()
render.SetBlend(prevBlend)
end
end

local function blendThemeColor(out, fromCol, toCol, t, alpha)
out.r = math.floor(fromCol.r + (toCol.r - fromCol.r) * t + 0.5)
out.g = math.floor(fromCol.g + (toCol.g - fromCol.g) * t + 0.5)
out.b = math.floor(fromCol.b + (toCol.b - fromCol.b) * t + 0.5)
out.a = alpha or 255
end

local function syncDealerThemeColors()
local sel = C.selected
local bot = C.selectedBot or sel
local accent = C.gold

blendThemeColor(CARD_SEL_TOP, sel, accent, 0.18, 255)
blendThemeColor(CARD_SEL_BOT, bot, accent, 0.14, 255)
blendThemeColor(CARD_SEL_BORDER, sel, accent, 0.38, 255)
blendThemeColor(TAB_ACTIVE, sel, accent, 0.58, 48)
blendThemeColor(TAB_HOVER, sel, accent, 0.58, 22)
end

syncDealerThemeColors()
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:CarDealerThemeColors", syncDealerThemeColors)

local DEFAULT_APPEARANCE_COLOR = {r = 255, g = 255, b = 255}
local TABS = {
{id = "catalog", label = "CATALOGUE"},
{id = "garage", label = "MON GARAGE"},
{id = "service", label = "SERVICE"}
}

local window
local trackedVehicle
local trackedState
local pendingSpawn

local ESCAPE_HOOK = "ParadoxMRP:CarDealerEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.30
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0

local function currentSysTime()
return isfunction(SysTime) and SysTime() or RealTime()
end

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function formatBodygroupName(raw)
if not isstring(raw) or raw == "" then return "Élément" end

local clean = raw:gsub("_", " ")
local first = string.upper(string.sub(clean, 1, 1))

return first .. string.sub(clean, 2)
end

local function getPlayerContext()
local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() then return nil end

local char = ply:GetChar()

if not char then return nil end

return ply, char
end

local function clearTrackedVehicle()
trackedVehicle = nil
trackedState = nil
pendingSpawn = nil
end

local function findActiveVehicle()
local ply = LocalPlayer()

if not IsValid(ply) then return nil end

local charID = ply.GetCharID and ply:GetCharID() or nil
local plyTeam = ply:Team()

if trackedState and (trackedState.charID ~= charID or trackedState.team ~= plyTeam) then
clearTrackedVehicle()
end

if IsValid(trackedVehicle) then
local info = trackedVehicle.Paradox_GetVar and trackedVehicle:Paradox_GetVar("CarDealerVehicle")

if istable(info) then
trackedState = {
charID = charID,
team = plyTeam,
vehicleID = info.vehicleID,
ownedID = info.id,
plate = info.plate
}

return {
entity = trackedVehicle,
vehicleID = info.vehicleID,
ownedID = info.id,
plate = info.plate
}
end
end

for _, ent in ents.Iterator() do
if IsValid(ent) and ent.Paradox_GetVar then
local info = ent:Paradox_GetVar("CarDealerVehicle")

if istable(info) and ent.CPPIGetOwner and ent:CPPIGetOwner() == ply then
trackedVehicle = ent
trackedState = {
charID = charID,
team = plyTeam,
vehicleID = info.vehicleID,
ownedID = info.id,
plate = info.plate
}

return {
entity = ent,
vehicleID = info.vehicleID,
ownedID = info.id,
plate = info.plate
}
end
end
end

trackedVehicle = nil

if trackedState then
return {
entity = nil,
vehicleID = trackedState.vehicleID,
ownedID = trackedState.ownedID,
plate = trackedState.plate
}
end

return nil
end

local function getFactionVehicles(garage, faction)
local list = {}

for _, car in ipairs(garage and garage.vehicles or {}) do
local meta = CD.GetMeta(car.vehicleID)

if not meta.faction or meta.faction == faction then
list[#list + 1] = car
end
end

return list
end

local function resolveDefinition(vehicleID, catalogEntry)
local base = Core.Vehicles and Core.Vehicles[vehicleID]

if base then return base end

if catalogEntry then
return {
class = catalogEntry.class,
vehicleType = catalogEntry.vehicleType,
name = catalogEntry.name,
model = catalogEntry.model,
skin = catalogEntry.skin,
price = catalogEntry.price,
wheels = catalogEntry.wheels
}
end

return nil
end

local function countActiveBodygroups(bodygroups)
if not istable(bodygroups) then return 0 end

local count = 0

for _, val in pairs(bodygroups) do
if isnumber(val) and val > 0 then
count = count + 1
end
end

return count
end

local function cloneAppearance(car)
local col = car and car.color or {r = 255, g = 255, b = 255}
local copy = {
color = Color(col.r or 255, col.g or 255, col.b or 255),
skin = car and car.skin or 0,
bodygroups = {}
}

for id, val in pairs(car and car.bodygroups or {}) do
local numeric = tonumber(id)

if numeric then
copy.bodygroups[numeric] = val
end
end

return copy
end

local function appearanceDiffers(car, draft)
if not car or not draft then return false end

local c1 = car.color or {r = 255, g = 255, b = 255}
local c2 = draft.color

if (c1.r or 255) ~= c2.r or (c1.g or 255) ~= c2.g or (c1.b or 255) ~= c2.b then
return true
end

if (car.skin or 0) ~= (draft.skin or 0) then
return true
end

local orig = car.bodygroups or {}
local nextBG = draft.bodygroups or {}

for id, val in pairs(nextBG) do
if (orig[id] or orig[tostring(id)] or 0) ~= val then
return true
end
end

for id, val in pairs(orig) do
local num = tonumber(id)

if num and (nextBG[num] or 0) ~= val then
return true
end
end

return false
end

local function wrapLines(text, role, maxW, maxLines)
local lines = {}
local current = ""

for word in string.gmatch(tostring(text or ""), "%S+") do
local candidate = current == "" and word or (current .. " " .. word)

if current ~= "" and M.TextWidth(candidate, role) > maxW then
if #lines + 1 >= maxLines then
lines[#lines + 1] = M.FitText(candidate, M.Font(role), maxW)

return lines
end

lines[#lines + 1] = current
current = word
else
current = candidate
end
end

if current ~= "" then
lines[#lines + 1] = M.TextWidth(current, role) > maxW and M.FitText(current, M.Font(role), maxW) or current
end

return lines
end

local function measureBadge(text, u)
return math.max(u(88), M.TextWidth(text, "meta") + u(24))
end

local function drawBadge(x, y, text, bgColor, textColor, u, precomputedW)
local bw = precomputedW or measureBadge(text, u)
local bh = u(32)
R.Rect(x, y, bw, bh, 0, bgColor)
M.DrawText(text, "meta", x + u(12), y + bh * 0.5, textColor, 0, 1)

return bw
end

local function drawSpecRow(px, sy, cw, rowH, index, iconName, keyLabel, fittedVal, u)
local ry = sy + (index - 1) * rowH
local mid = ry + rowH * 0.5
UI.Icon(iconName, px, mid - u(11), u(22), C.muted)
M.DrawText(keyLabel, "body", px + u(36), mid, C.muted, 0, 1)
M.DrawText(fittedVal, "action", px + cw, mid, C.text, 2, 1)
R.Rect(px, ry + rowH, cw, 1, 0, C.border)
end

local function drawFicheBackground(w, h)
R.Gradient(0, 0, w, h, 0, SHEET_TOP, SHEET_BOT, true)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

local function drawCamoSwatch(x, y, w, h, finish)
R.Rect(x, y, w, h, 0, finish.swatch)

if not finish.camo then return end

local camo = finish.camo
R.Rect(x, y, math.floor(w * 0.45), math.floor(h * 0.55), 0, camo[1])
R.Rect(x + math.floor(w * 0.35), y + math.floor(h * 0.25), math.floor(w * 0.45), math.floor(h * 0.5), 0, camo[2])
R.Rect(x + math.floor(w * 0.55), y + math.floor(h * 0.55), math.floor(w * 0.45), math.floor(h * 0.45), 0, camo[3])
R.Rect(x + math.floor(w * 0.1), y + math.floor(h * 0.65), math.floor(w * 0.42), math.floor(h * 0.35), 0, camo[2])
end

local function makeButton(parent, labelText, x, y, w, h, variant, onClick, u, enabled)
local btn = M.LayoutButton(parent)
UI.Place(btn, x, y, w, h)
btn:SetText(labelText)
btn.paradoxVariant = variant

if variant == "primary" or variant == "danger" then
btn:SetContentAlignment(4)
btn:SetTextInset(u(16), 0)
end

local isEnabled = enabled == nil and (onClick ~= nil) or (enabled == true)
btn:SetEnabled(isEnabled)
btn.DoClick = function(self)
if (self.IsEnabled and not self:IsEnabled()) or not onClick then return end

onClick()
end

return btn
end

local function getSortedCatalogEntries(catalog, serviceOnly)
local list = {}

for vehicleID, entry in pairs(catalog or {}) do
local isJob = entry.job == true

if isJob == serviceOnly then
local meta = CD.GetMeta(vehicleID)
list[#list + 1] = {
vehicleID = vehicleID,
name = entry.name or entry.class,
model = entry.model,
class = entry.class,
vehicleType = entry.vehicleType,
skin = entry.skin or 0,
price = entry.price or 0,
job = isJob,
wheels = entry.wheels,
adminHidden = entry.adminHidden == true,
usage = meta.usage or "Liaison",
description = meta.description or "Véhicule disponible auprès de ce concessionnaire.",
defaultFinish = meta.defaultFinish or "Vert forêt"
}
end
end

table.sort(list, function(a, b)
if a.price ~= b.price then return a.price < b.price end

return a.name < b.name
end)

return list
end

local renderView



local accessEditor

local function requestAccessData(root)
local ply = LocalPlayer()

if not IsValid(root) or not IsValid(ply) or not ply:IsSuperAdmin() then return end

net.Start("ParadoxMRP:CDAccessRequest")
net.WriteUInt(root.dealerID or 0, 16)
net.SendToServer()
end

local function sendAccessChange(root, vehicleID, mode, jobIDs)
net.Start("ParadoxMRP:CDAccessSet")
net.WriteUInt(root.dealerID or 0, 16)
net.WriteUInt(vehicleID, 16)
net.WriteUInt(mode, 2)

if mode == 2 then
net.WriteUInt(math.min(#jobIDs, 255), 8)

for i = 1, math.min(#jobIDs, 255) do
net.WriteString(jobIDs[i])
end
end

net.SendToServer()
end

local function openAccessEditor(root, entry, u)
if IsValid(accessEditor) then accessEditor:Remove() end

local info = root.accessData and root.accessData[entry.vehicleID]

if not info then
requestAccessData(root)
M.Toast("warning", "Concessionnaire", "Chargement des accès, réessayez dans un instant.", 3)

return
end

local frame = vgui.Create("DFrame")
accessEditor = frame
frame:SetSize(u(620), u(760))
frame:Center()
frame:SetTitle("")
frame:SetDraggable(true)
frame:ShowCloseButton(false)
frame:MakePopup()
frame.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.background or Color(14, 18, 24, 250))
R.Outline(0, 0, w, h, 0, C.border, 1)
M.DrawText("ACCÈS AU VÉHICULE", "heading", u(24), u(34), C.text, 0, 1)
M.DrawText(M.FitText(M.Upper(entry.name), M.Font("meta"), w - u(48)), "meta", u(24), u(66), C.gold, 0, 1)
local state = info.overridden and (info.all and "Réglage manuel : tous les métiers" or "Réglage manuel")
or "Règle par défaut (régiments du concessionnaire, exceptions)"
M.DrawText(state, "body", u(24), u(96), C.muted, 0, 1)
end

local allBox = vgui.Create("DCheckBoxLabel", frame)
allBox:SetPos(u(24), u(122))
allBox:SetText("Tous les métiers de la faction")
allBox:SetTextColor(C.text)
allBox:SetValue(info.overridden and info.all)
allBox:SizeToContents()

local scroll = vgui.Create("DScrollPanel", frame)
scroll:SetPos(u(24), u(156))
scroll:SetSize(u(572), u(500))

local boxes = {}
local lastCategory

for _, job in ipairs(info.jobs) do
if job.category ~= lastCategory then
lastCategory = job.category
local header = scroll:Add("DLabel")
header:Dock(TOP)
header:DockMargin(0, u(10), 0, u(2))
header:SetText(job.category ~= "" and M.Upper(job.category) or "SANS CATÉGORIE")
header:SetTextColor(C.gold)
header:SetFont(M.Font("meta12"))
end

local box = scroll:Add("DCheckBoxLabel")
box:Dock(TOP)
box:DockMargin(u(8), u(3), 0, u(3))
box:SetText(job.name)
box:SetTextColor(C.text)
box:SetValue(job.allowed)
boxes[#boxes + 1] = {id = job.id, box = box}
end

local function syncAll()
local all = allBox:GetChecked()

for _, item in ipairs(boxes) do
item.box:SetEnabled(not all)
end
end

allBox.OnChange = syncAll
syncAll()

makeButton(frame, "RÉTABLIR PAR DÉFAUT", u(24), u(676), u(200), u(60), "secondary", function()
sendAccessChange(root, entry.vehicleID, 0)
frame:Remove()
end, u)

makeButton(frame, "ANNULER", u(236), u(676), u(150), u(60), "secondary", function()
frame:Remove()
end, u)

makeButton(frame, "VALIDER", u(398), u(676), u(198), u(60), "primary", function()
if allBox:GetChecked() then
sendAccessChange(root, entry.vehicleID, 1)
else
local list = {}

for _, item in ipairs(boxes) do
if item.box:GetChecked() then list[#list + 1] = item.id end
end

sendAccessChange(root, entry.vehicleID, 2, list)
end

frame:Remove()
end, u)
end

net.Receive("ParadoxMRP:CDAccessData", function()
local dealerID = net.ReadUInt(16)
local data = {}

for _ = 1, net.ReadUInt(8) do
local vehicleID = net.ReadUInt(16)
local info = {faction = net.ReadString(), overridden = net.ReadBool(), all = net.ReadBool(), jobs = {}}

for _ = 1, net.ReadUInt(8) do
info.jobs[#info.jobs + 1] = {
id = net.ReadString(), name = net.ReadString(), category = net.ReadString(), allowed = net.ReadBool()
}
end

data[vehicleID] = info
end

local root = window

if not IsValid(root) or root.dealerID ~= dealerID then return end

root.accessData = data


local added = false

for vehicleID in pairs(data) do
if not root.catalog[vehicleID] then
local definition = Core.Vehicles[vehicleID]
local resolved = definition and Core.Resolve(definition)

if resolved then
root.catalog[vehicleID] = {
name = resolved.name or definition.class, model = resolved.model,
vehicleType = resolved.vehicleType, class = definition.class, skin = definition.skin or 0,
price = definition.price or 0, job = definition.jobs ~= nil, wheels = resolved.wheels,
adminHidden = true
}
added = true
end
end
end

if added and not root.busy then
renderView(root)
end
end)

local function sendRequest(root, action, id, appearance, vehicleID)
if not IsValid(root) or root.busy then return false end


if action == Action.Job and CD.GetLoadouts(id)
and Paradox.CooldownPassed("Paradox:CarDealerAction", LocalPlayer(), 1) then
net.Start("ParadoxMRP:CarDealerLoadout")
net.WriteUInt(id, 16)
net.WriteUInt(root.loadouts and root.loadouts[id] or 1, 8)
net.SendToServer()
end

local sent = Core.Request(action, root.dealerID, id, appearance)

if not sent then
M.Toast("warning", "Concessionnaire", "Patientez un instant avant la prochaine action.", 3)

return false
end

if action == Action.Spawn then
pendingSpawn = {vehicleID = vehicleID, ownedID = id}
elseif action == Action.Job then
pendingSpawn = {vehicleID = id, ownedID = nil}
else
pendingSpawn = nil
end

root.busy = true
root.busySince = RealTime()
root.notice = nil

if root.refreshBusy then
root.refreshBusy()
end

return true
end

local function buildHeaderAndFooter(root, body, u, char)
local faction = char:GetFaction()
local charName = M.FitText(M.Upper(char:GetName()), M.Font("action"), u(186))
local close = M.LayoutButton(body)
local clearance = u(115) - u(48)
close.mrpHalfEdge = clearance % 2 == 1
UI.Place(close, u(1728), math.floor(clearance * 0.5), u(48), u(48) + clearance % 2)
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = function() M.CloseOverlay(root) end

for i, tab in ipairs(TABS) do
local tx = u(430 + (i - 1) * 202)
local btn = M.LayoutButton(body)
UI.Place(btn, tx, 0, u(202), u(115))
btn:SetText("")
btn.Paint = function(self, bw, bh)
local isActive = root.tab == tab.id
local isHot = self:IsHovered() or self:HasFocus()

if isActive or isHot then
R.Gradient(0, 0, bw, bh, 0, C.transparent, isActive and TAB_ACTIVE or TAB_HOVER, true)
end

if isActive then
R.Rect(0, bh - u(4), bw, u(4), 0, C.gold)
end

M.DrawText(tab.label, "action", bw * 0.5, bh * 0.5, (isActive or isHot) and C.text or C.muted, 1, 1)

return true
end

btn.DoClick = function()
if root.tab == tab.id and not root.customizing then return end

root.tab = tab.id
root.customizing = false
root.draft = nil
root.notice = nil
renderView(root)
end
end

local footerBack = vgui.Create("DButton", body)
UI.Place(footerBack, 0, u(1008), u(320), u(58))
footerBack:SetText("")
footerBack.Paint = function() end
footerBack.DoClick = function()
if IsValid(root.modal) then
root.modal:Remove()
elseif root.customizing then
root.customizing = false
root.draft = nil
renderView(root)
else
M.CloseOverlay(root)
end
end

local lastMoney = char:GetMoney()
local liveBalance = ParadoxMRP.FormatMoney(lastMoney, faction)

body.Paint = function(_, w)
local currentMoney = char:GetMoney()

if currentMoney ~= lastMoney then
lastMoney = currentMoney
liveBalance = ParadoxMRP.FormatMoney(currentMoney, faction)
end

R.Gradient(0, 0, w, u(115), 0, NAV_TOP, NAV_BOT, true)
M.DrawBrand(u(40), u(58), u(56))
R.Rect(u(104), u(36), 1, u(44), 0, C.line)
M.DrawText("CONCESSIONNAIRE", "heading", u(129), u(58), C.text, 0, 1)
R.Rect(0, u(115), w, 1, 0, C.line)

M.DrawText("PORTEFEUILLE", "meta", u(1423), u(40), C.muted, 2, 1)
M.DrawText(liveBalance, "action", u(1423), u(71), C.text, 2, 1)
R.Rect(u(1450), u(36), 1, u(44), 0, C.line)

M.DrawText(charName, "action", u(1656), u(58), C.text, 2, 1)
UI.Icon("user", u(1674), u(46), u(24), C.text)

R.Rect(0, u(992), w, 1, 0, C.line)
R.Outline(0, u(1021), u(74), u(30), 0, C.muted, 1)
M.DrawText("ÉCHAP", "footerKey", u(37), u(1036), C.text, 1, 1)

local escLabel = root.customizing and "Retour au garage" or "Terminer la conversation"
M.DrawText(escLabel, "footerLabel", u(90), u(1036), C.muted, 0, 1)
end
end

local function buildHorizontalStrip(parent, x, y, w, h, u)
local host = vgui.Create("EditablePanel", parent)
UI.Place(host, x, y, w, h)

local scroller = vgui.Create("DHorizontalScroller", host)
scroller:Dock(FILL)
scroller:SetOverlap(-u(16))

scroller.OnMouseWheeled = function(self, delta)
local target = self.OffsetX - delta * u(160)
self:SetScroll(target)

return true
end

return host, scroller
end

local function buildModelCard(scroller, clipHost, def, appearance, eyebrow, titleText, subText, isSelected, onClick, u)
local card = M.LayoutButton(scroller)
card:SetSize(u(604), u(MODEL_CARD_H))
card:SetText("")
card.mrpSelected = isSelected == true

local fittedTitle = M.FitText(M.Upper(titleText), M.Font("heading"), u(356))
local fittedEyebrow = M.FitText(M.Upper(eyebrow), M.Font("meta"), u(356))
local fittedSub = M.FitText(subText, M.Font("body"), u(356))

CD.CreateThumbPanel(card, def, appearance, u(6), u(4), u(170), u(122), clipHost)

card.Paint = function(self, cw, ch)
local selected = self.mrpSelected == true
local isHot = self:IsHovered() or self:HasFocus()

if selected then
R.Gradient(0, 0, cw, ch, 0, CARD_SEL_TOP, CARD_SEL_BOT, false)
R.Outline(0, 0, cw, ch, 0, CARD_SEL_BORDER, 1)
else
R.Rect(0, 0, cw, ch, 0, isHot and CARD_BG_HOVER or CARD_BG)

if isHot then
R.Outline(0, 0, cw, ch, 0, C.line, 1)
end
end

M.DrawText(fittedEyebrow, "meta", u(184), u(35), selected and C.goldHover or C.muted, 0, 1)
M.DrawText(fittedTitle, "heading", u(184), u(65), C.text, 0, 1)
M.DrawText(fittedSub, "body", u(184), u(97), C.muted, 0, 1)

if selected then
UI.Icon("check", cw - u(42), math.floor((ch - u(24)) * 0.5), u(24), C.text)
end

return true
end

card.DoClick = onClick
scroller:AddPanel(card)

return card
end

local function openResaleModal(root, car, def, entryName, finishLabel, u, char)
if IsValid(root.modal) then
root.modal:Remove()
end

local faction = char:GetFaction()
local resaleRate = Core.Config.resale or 0.8
local resalePercent = math.Round(resaleRate * 100)
local refund = math.floor((car.paid or 0) * resaleRate)
local afterBalance = char:GetMoney() + refund

local scrim = vgui.Create("EditablePanel", root)
scrim:SetPos(0, 0)
scrim:SetSize(root:GetWide(), root:GetTall())
scrim:SetZPos(120)
root.modal = scrim

scrim.Paint = function(_, sw, sh)
surface.SetDrawColor(MODAL_SCRIM)
surface.DrawRect(0, 0, sw, sh)
end

scrim.OnMousePressed = function(self, key)
if key == MOUSE_LEFT then
self:Remove()
end
end

local mw, mh = u(680), u(520)
local card = vgui.Create("EditablePanel", scrim)
card:SetSize(mw, mh)
card:Center()
card.OnMousePressed = function() end

local closeBtn = M.LayoutButton(card)
UI.Place(closeBtn, mw - u(80), u(28), u(48), u(48))
closeBtn:SetText("")
closeBtn.paradoxVariant, closeBtn.paradoxIcon = "icon", "close"
closeBtn.DoClick = function() scrim:Remove() end

local inset = vgui.Create("EditablePanel", card)
UI.Place(inset, u(36), u(122), mw - u(72), u(96))
inset:SetMouseInputEnabled(false)

CD.CreateThumbPanel(inset, def, car, u(10), u(8), u(120), u(80), inset)

local upperName = M.FitText(M.Upper(entryName), M.Font("heading"), mw - u(240))
inset.Paint = function(_, iw, ih)
R.Rect(0, 0, iw, ih, 0, MODAL_INSET)
M.DrawText(upperName, "heading", u(148), u(36), C.text, 0, 1)
M.DrawText(finishLabel, "body", u(148), u(66), C.muted, 0, 1)
end

local paidStr = ParadoxMRP.FormatMoney(car.paid or 0, faction)
local refundStr = ParadoxMRP.FormatMoney(refund, faction)
local afterStr = ParadoxMRP.FormatMoney(afterBalance, faction)
local rateLabel = string.format("Reprise à %d %%", resalePercent)

card.Paint = function(_, cw, ch)
drawFicheBackground(cw, ch)
M.DrawText("REVENTE", "meta", u(36), u(40), C.warning, 0, 1)
M.DrawText("REVENDRE CE VÉHICULE ?", "headline", u(36), u(82), C.text, 0, 1)

local padX = u(36)
local rowW = cw - u(72)

M.DrawText("Prix payé", "body", padX, u(252), C.muted, 0, 1)
M.DrawText(paidStr, "data", cw - padX, u(252), C.text, 2, 1)
R.Rect(padX, u(278), rowW, 1, 0, C.border)

M.DrawText(rateLabel, "body", padX, u(304), C.muted, 0, 1)
M.DrawText(refundStr, "data", cw - padX, u(304), C.gold, 2, 1)
R.Rect(padX, u(330), rowW, 1, 0, C.border)

M.DrawText("Solde après revente", "body", padX, u(356), C.muted, 0, 1)
M.DrawText(afterStr, "data", cw - padX, u(356), C.text, 2, 1)

M.DrawText("La revente est définitive. Le coffre doit être vide.", "body", padX, u(404), C.muted, 0, 1)
end

makeButton(card, "ANNULER", u(36), mh - u(94), u(200), u(60), "secondary", function()
scrim:Remove()
end, u)

makeButton(card, "CONFIRMER LA REVENTE", u(248), mh - u(94), mw - u(284), u(60), "danger", function()
scrim:Remove()
sendRequest(root, Action.Sell, car.id)
end, u)
end

local function buildCatalogOrServiceTab(root, body, u, char, serviceOnly)
local faction = char:GetFaction()
local active = findActiveVehicle()
local entries = getSortedCatalogEntries(root.catalog, serviceOnly)

if #entries == 0 then
local emptyHost = vgui.Create("EditablePanel", body)
UI.Place(emptyHost, 0, u(116), u(1776), u(876))
emptyHost.Paint = function(_, ew, eh)
UI.Icon("truck", (ew - u(40)) * 0.5, eh * 0.5 - u(96), u(40), C.muted)
local title = serviceOnly and "AUCUN VÉHICULE DE SERVICE" or "CATALOGUE INDISPONIBLE"
local sub = serviceOnly and "Votre affectation ne dispose d'aucun véhicule de service ici."
or "Aucun véhicule personnel n'est proposé par ce concessionnaire."
M.DrawText(title, "headline", ew * 0.5, eh * 0.5 - u(20), C.text, 1, 1)
M.DrawText(sub, "body", ew * 0.5, eh * 0.5 + u(24), C.muted, 1, 1)
end

return
end

local previewPanel = CD.CreatePreviewPanel(body, {fov = 32})
UI.Place(previewPanel, 0, u(118), u(1224), u(624))

local zoomBtn = M.LayoutButton(body)
UI.Place(zoomBtn, u(1168), u(156), u(48), u(48))
zoomBtn:SetText("")
zoomBtn.paradoxVariant, zoomBtn.paradoxIcon = "icon", "zoom"
zoomBtn:SetTooltip("Agrandir / Réduire l'aperçu")
zoomBtn.DoClick = function() previewPanel:ToggleZoom() end

local searchLabel = vgui.Create("EditablePanel", body)
UI.Place(searchLabel, 0, u(742), u(720), u(52))
searchLabel:SetMouseInputEnabled(false)
searchLabel.Paint = function(_, _, sh)
M.DrawText(serviceOnly and "DOTATIONS DE SERVICE" or "MODÈLES", "heading", 0, sh * 0.5, C.text, 0, 1)
end

local searchEntry = UI.SearchEntry(body, "Rechercher un modèle", true)
local searchFrame = searchEntry:GetParent()
searchFrame:Dock(NODOCK)
UI.Place(searchFrame, u(752), u(742), u(408), u(52))
M.StyleSearch(searchFrame, u)
searchEntry:SetText(root.searchQuery or "")

local filterBtn = M.LayoutButton(body)
UI.Place(filterBtn, u(1176), u(744), u(48), u(48))
filterBtn:SetText("")
filterBtn.paradoxVariant, filterBtn.paradoxIcon = "icon", "filter"
filterBtn:SetToggle(root.usageFilter ~= nil)
filterBtn:SetTooltip(root.usageFilter or "Filtrer par usage")

local ficheBottom = u(FICHE_Y) + u(FICHE_H)
local stripH = u(MODEL_CARD_H)
local stripHost, scroller = buildHorizontalStrip(body, 0, ficheBottom - stripH, u(1224), stripH, u)
local fiche = vgui.Create("EditablePanel", body)
UI.Place(fiche, u(1268), u(FICHE_Y), u(508), u(FICHE_H))

local function renderFiche(entry)
fiche:Clear()

if not entry then
previewPanel:SetVehicle(nil)
fiche.Paint = function(_, fw, fh)
drawFicheBackground(fw, fh)
M.DrawText("Aucun modèle correspondant.", "body", fw * 0.5, fh * 0.5, C.muted, 1, 1)
end

return
end

local def = resolveDefinition(entry.vehicleID, entry)
previewPanel:SetVehicle(def, {skin = entry.skin, color = DEFAULT_APPEARANCE_COLOR, bodygroups = {}})

local wallet = char:GetMoney()
local garage = LocalPlayer():GetCarDealerGarage()
local ownedCount = garage and garage.vehicles and #garage.vehicles or 0
local maxOwned = math.min(Core.Config.maxOwned or 64, 64)
local hasActive = active ~= nil
local isThisServiceOut = serviceOnly and hasActive and active.ownedID == nil
and active.vehicleID == entry.vehicleID
local canAfford = serviceOnly or wallet >= entry.price
local garageFull = not serviceOnly and ownedCount >= maxOwned

local upperName = M.Upper(entry.name)
local nameFont = M.TextWidth(upperName, "display") <= u(444) and "display"
or M.TextWidth(upperName, "headline") <= u(444) and "headline" or "heading"
local fittedName = M.FitText(upperName, M.Font(nameFont), u(444))
local descLines = wrapLines(entry.description, "text18", u(444), 3)

local priceStr = serviceOnly and "Gratuit" or ParadoxMRP.FormatMoney(entry.price, faction)
local afterStr = ParadoxMRP.FormatMoney(wallet - entry.price, faction)

local lockMsg = root.notice

if not lockMsg and entry.adminHidden then
lockMsg = "Hors de votre accès (visible car superadmin)."
end

if not lockMsg then
if isThisServiceOut then
lockMsg = "Rangez ce véhicule ici, où qu'il soit sur la carte (même détruit)."
elseif hasActive then
lockMsg = serviceOnly and "Rangez d'abord votre véhicule actif, où qu'il soit sur la carte (même détruit)."
or "Rangez d'abord votre véhicule actuellement sorti."
elseif garageFull then
lockMsg = "Votre garage personnel est plein."
elseif not canAfford then
lockMsg = "Solde insuffisant pour cet achat."
end
end

local loadouts = serviceOnly and not hasActive and CD.GetLoadouts(entry.vehicleID) or nil
local loadout, loadoutCounter

if loadouts then
local function selectLoadout(step)
root.loadouts = root.loadouts or {}
local index = ((root.loadouts[entry.vehicleID] or 1) - 1 + step) % #loadouts + 1
root.loadouts[entry.vehicleID] = index
loadout = loadouts[index]
loadoutCounter = index .. " / " .. #loadouts
previewPanel:SetLoadout(index)
end

selectLoadout(0)

for step, x in pairs({[-1] = 314, [1] = 440}) do
local btn = M.LayoutButton(fiche)
UI.Place(btn, u(x), u(560), u(36), u(36))
btn:SetText("")
btn.paradoxVariant, btn.paradoxIcon = "icon", step < 0 and "chevron_left" or "chevron_right"
btn:SetTooltip(step < 0 and "Armement précédent" or "Armement suivant")
btn.DoClick = function() selectLoadout(step) end
end
else

local out = isThisServiceOut and IsValid(trackedVehicle) and trackedVehicle.GetLoadout
and trackedVehicle:GetLoadout()
local chosen = CD.GetLoadouts(entry.vehicleID) and root.loadouts and root.loadouts[entry.vehicleID]
previewPanel:SetLoadout(out or chosen or 1)
end

local idleCtaLabel = serviceOnly and (isThisServiceOut and "RANGER LE VÉHICULE"
or (hasActive and "RANGER LE VÉHICULE ACTIF" or "SORTIR LE VÉHICULE")) or "ACHETER"
local ctaLabel = root.busy and "TRAITEMENT..." or idleCtaLabel

local canAct = serviceOnly or (not hasActive and not garageFull and canAfford)
local cta = makeButton(
fiche,
ctaLabel,
u(32),
u(684),
u(444),
u(66),
"primary",
function()
if serviceOnly and hasActive then
sendRequest(root, Action.Store)
elseif serviceOnly then
sendRequest(root, Action.Job, entry.vehicleID)
else
sendRequest(root, Action.Buy, entry.vehicleID)
end
end,
u,
not root.busy and canAct
)

if LocalPlayer():IsSuperAdmin() then
local editBtn = makeButton(fiche, "MODIFIER", u(330), u(26), u(146), u(44), "secondary", function()
openAccessEditor(root, entry, u)
end, u)
editBtn:SetTooltip("Choisir les métiers qui ont accès à ce véhicule (superadmin)")
end

root.refreshBusy = function()
if IsValid(cta) then
cta:SetEnabled(not root.busy and canAct)
cta:SetText(root.busy and "TRAITEMENT..." or idleCtaLabel)
end
end

local badgeText = isThisServiceOut and "VÉHICULE SORTI"
or (serviceOnly and "DOTATION SERVICE" or "ACHAT PERSONNEL")
local badgeBg = isThisServiceOut and BADGE_WARN_BG or C.selected
local badgeCol = isThisServiceOut and C.warning or C.goldHover
local badgeW = measureBadge(badgeText, u)
local valMaxW = u(444) - u(172)
local fittedUsage = M.FitText(entry.usage, M.Font("action"), valMaxW)
local fittedProp = M.FitText(serviceOnly and "Service" or "Personnelle", M.Font("action"), valMaxW)
local fittedFinish = M.FitText(entry.defaultFinish, M.Font("action"), valMaxW)
local fittedLockMsg = lockMsg and M.FitText(lockMsg, M.Font("body"), u(444) - u(30)) or nil

fiche.Paint = function(_, fw, fh)
drawFicheBackground(fw, fh)

local px = u(32)
local cw = fw - u(64)

drawBadge(px, u(32), badgeText, badgeBg, badgeCol, u, badgeW)
M.DrawText(fittedName, nameFont, px, u(116), C.text, 0, 1)

for i = 1, #descLines do
M.DrawText(descLines[i], "text18", px, u(DESC_START_Y) + (i - 1) * u(DESC_LINE_STEP), C.muted, 0, 1)
end

local sy = u(272)
R.Rect(px, sy, cw, 1, 0, C.border)

drawSpecRow(px, sy, cw, u(64), 1, "truck", "Usage", fittedUsage, u)
drawSpecRow(px, sy, cw, u(64), 2, "user", "Propriété", fittedProp, u)
drawSpecRow(px, sy, cw, u(64), 3, "crosshair", "Livrée d'origine", fittedFinish, u)

if not serviceOnly then
M.DrawText("PRIX DE VENTE", "meta", px, u(538), C.muted, 0, 1)
M.DrawText(priceStr, "headline", px, u(578), C.text, 0, 1)
R.Rect(px, u(616), cw, 1, 0, C.border)
M.DrawText("Solde après achat", "body", px, u(642), C.muted, 0, 1)
M.DrawText(afterStr, "data", px + cw, u(642), canAfford and C.text or C.danger, 2, 1)
elseif loadout then
drawSpecRow(px, sy, cw, u(64), 4, "info", "Tarif de sortie", "Gratuit", u)
M.DrawText("ARMEMENT", "meta", px, u(548), C.muted, 0, 1)
M.DrawText(loadout.name, "action", px, u(578), C.text, 0, 1)
M.DrawText(loadoutCounter, "data", u(395), u(578), C.text, 1, 1)
M.DrawText(loadout.content, "body", px, u(610), C.goldHover, 0, 1)
M.DrawText(loadout.crew, "body", px, u(634), C.muted, 0, 1)

if not fittedLockMsg then
M.DrawText(loadouts.common, "body", px, u(658), C.muted, 0, 1)
end
else
M.DrawText("TARIF DE SORTIE", "meta", px, u(538), C.muted, 0, 1)
M.DrawText("Gratuit", "headline", px, u(578), C.gold, 0, 1)
end

if fittedLockMsg then
local noticeY = loadout and u(658) or serviceOnly and u(638) or u(494)
UI.Icon("lock", px, noticeY - u(10), u(20), C.warning)
M.DrawText(fittedLockMsg, "body", px + u(28), noticeY, C.muted, 0, 1)
end
end
end

local stripCards = {}

local function rebuildStrip()
scroller:Clear()
stripCards = {}
local query = M.Upper(string.Trim(searchEntry:GetValue() or ""))
root.searchQuery = searchEntry:GetValue() or ""

local filtered = {}
local chosen

for _, entry in ipairs(entries) do
local matchQuery = query == "" or M.Upper(entry.name):find(query, 1, true)
or M.Upper(entry.usage):find(query, 1, true)
local matchUsage = not root.usageFilter or entry.usage == root.usageFilter

if matchQuery and matchUsage then
filtered[#filtered + 1] = entry

if entry.vehicleID == root.selectedCatalogID then
chosen = entry
end
end
end

chosen = chosen or filtered[1]
root.selectedCatalogID = chosen and chosen.vehicleID or nil

for _, entry in ipairs(filtered) do
local def = resolveDefinition(entry.vehicleID, entry)
local priceLine = serviceOnly and "Gratuit" or ParadoxMRP.FormatMoney(entry.price, faction)
local isChosen = chosen and entry.vehicleID == chosen.vehicleID

local card = buildModelCard(
scroller,
stripHost,
def,
{skin = entry.skin, color = DEFAULT_APPEARANCE_COLOR, bodygroups = {}},
entry.usage,
entry.name,
priceLine,
isChosen,
function()
if root.selectedCatalogID == entry.vehicleID then return end

root.selectedCatalogID = entry.vehicleID

for _, item in ipairs(stripCards) do
item.card.mrpSelected = item.id == entry.vehicleID
end

renderFiche(entry)
end,
u
)

stripCards[#stripCards + 1] = {id = entry.vehicleID, card = card}
end

renderFiche(chosen)
end

searchEntry.OnValueChange = rebuildStrip

filterBtn.DoClick = function()
local menu = DermaMenu()
root.menu = menu

local function addOption(value, labelText)
local opt = menu:AddOption(labelText, function()
root.usageFilter = value
filterBtn:SetToggle(value ~= nil)
filterBtn:SetTooltip(value or "Filtrer par usage")
rebuildStrip()
end)
opt:SetChecked(root.usageFilter == value)
end

addOption(nil, "Tous les usages")

for _, usage in ipairs(CD.UsageOrder) do
addOption(usage, usage)
end

menu:Open()
end

rebuildStrip()
end

local function buildAtelierPanel(root, fiche, previewPanel, car, u, char)
local faction = char:GetFaction()
local draft = root.draft or cloneAppearance(car)
root.draft = draft
local modelInfo = previewPanel:GetModelInfo()
local customizePrice = Core.Config.customizePrice or 10

local function refreshAtelier()
previewPanel:UpdateAppearance(draft)
fiche:Clear()

local finishName, activeFinish = CD.MatchFinish(draft.color, draft.skin)
local hasChanges = appearanceDiffers(car, draft)
local canAfford = char:GetMoney() >= customizePrice
local canApplyBase = hasChanges and canAfford

for i, finish in ipairs(CD.Finishes) do
local sx = u(32 + (i - 1) * 114)
local swatchBtn = vgui.Create("DButton", fiche)
UI.Place(swatchBtn, sx, u(233), u(102), u(90))
swatchBtn:SetText("")
swatchBtn:SetTooltip(finish.label)
local isPicked = activeFinish and activeFinish.id == finish.id

swatchBtn.Paint = function(self, sw, sh)
local hot = self:IsHovered() or self:HasFocus()
R.Rect(0, 0, sw, sh, 0, C.canvas)
drawCamoSwatch(u(5), u(5), sw - u(10), sh - u(10), finish)

if isPicked or hot then
R.Outline(0, 0, sw, sh, 0, isPicked and C.gold or C.line, isPicked and 2 or 1)
end

if isPicked then
R.Rect(sw - u(35), u(5), u(30), u(30), 0, SWATCH_CHECK_BG)
UI.Icon("check", sw - u(31), u(9), u(22), C.text)
end
end

swatchBtn.DoClick = function()
draft.color = Color(finish.color.r, finish.color.g, finish.color.b)
refreshAtelier()
end
end

local bgTopY = u(398)

if modelInfo.skinCount > 1 then
bgTopY = u(454)
local skinRow = vgui.Create("EditablePanel", fiche)
UI.Place(skinRow, u(32), u(346), u(444), u(40))
local skinLabel = string.format("%02d / %02d", (draft.skin or 0) + 1, modelInfo.skinCount)
skinRow.Paint = function(_, rw, rh)
M.DrawText("Livrée du modèle", "body", 0, rh * 0.5, C.muted, 0, 1)
M.DrawText(skinLabel, "data", rw - u(80), rh * 0.5, C.text, 1, 1)
end

local prevSkin = M.LayoutButton(skinRow)
UI.Place(prevSkin, u(282), u(2), u(36), u(36))
prevSkin:SetText("")
prevSkin.paradoxVariant, prevSkin.paradoxIcon = "icon", "chevron_left"
prevSkin.DoClick = function()
draft.skin = ((draft.skin or 0) - 1) % modelInfo.skinCount
refreshAtelier()
end

local nextSkin = M.LayoutButton(skinRow)
UI.Place(nextSkin, u(408), u(2), u(36), u(36))
nextSkin:SetText("")
nextSkin.paradoxVariant, nextSkin.paradoxIcon = "icon", "chevron_right"
nextSkin.DoClick = function()
draft.skin = ((draft.skin or 0) + 1) % modelInfo.skinCount
refreshAtelier()
end
end

local bgHost = vgui.Create("EditablePanel", fiche)
UI.Place(bgHost, u(32), bgTopY + u(34), u(444), u(548) - (bgTopY + u(34)))
local bgScroll = UI.Scroll(bgHost)
bgScroll.paradoxCanvasPadding = 0
local bgCanvas = bgScroll:GetCanvas()
bgCanvas:DockPadding(0, 0, 0, 0)

if #modelInfo.bodygroups == 0 then
local none = UI.Create("DLabel", bgCanvas)
none:Dock(TOP)
none:SetTall(u(32))
none:SetFont(M.Font("body"))
none:SetTextColor(C.muted)
none:SetText("Aucun élément amovible sur ce modèle.")
else
for _, bg in ipairs(modelInfo.bodygroups) do
local currentVal = draft.bodygroups[bg.id] or 0
local prettyName = formatBodygroupName(bg.name)

if bg.num == 2 then
local cb = UI.CheckBox(bgCanvas, prettyName, currentVal == 1)
cb:Dock(TOP)
cb:DockMargin(0, 0, 0, u(8))
cb:SetTall(u(36))
cb:SetFont(M.Font("body"))
cb.PerformLayout = function(self, _, ch)
local side = u(24)
self.Button:SetSize(side, side)
self.Button:SetPos(0, math.floor((ch - side) * 0.5))
self.Label:SizeToContents()
self.Label:SetPos(u(36), math.floor((ch - self.Label:GetTall()) * 0.5))
end
cb.OnChange = function(_, checked)
draft.bodygroups[bg.id] = checked and 1 or 0
refreshAtelier()
end
else
local row = vgui.Create("EditablePanel", bgCanvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(8))
row:SetTall(u(38))
local fittedBGName = M.FitText(prettyName, M.Font("body"), u(444) - u(170))
local bgCounter = string.format("%02d / %02d", currentVal + 1, bg.num)
row.Paint = function(_, rw, rh)
M.DrawText(fittedBGName, "body", 0, rh * 0.5, C.text, 0, 1)
M.DrawText(bgCounter, "data", rw - u(78), rh * 0.5, C.text, 1, 1)
end

local prevBG = M.LayoutButton(row)
UI.Place(prevBG, u(274), u(2), u(34), u(34))
prevBG:SetText("")
prevBG.paradoxVariant, prevBG.paradoxIcon = "icon", "chevron_left"
prevBG.DoClick = function()
draft.bodygroups[bg.id] = (currentVal - 1) % bg.num
refreshAtelier()
end

local nextBG = M.LayoutButton(row)
UI.Place(nextBG, u(398), u(2), u(34), u(34))
nextBG:SetText("")
nextBG.paradoxVariant, nextBG.paradoxIcon = "icon", "chevron_right"
nextBG.DoClick = function()
draft.bodygroups[bg.id] = (currentVal + 1) % bg.num
refreshAtelier()
end
end
end
end

makeButton(fiche, "ANNULER", u(32), u(684), u(152), u(66), "secondary", function()
root.customizing = false
root.draft = nil
renderView(root)
end, u)

local applyBtn = makeButton(
fiche,
root.busy and "APPLICATION…" or "APPLIQUER",
u(196),
u(684),
u(280),
u(66),
"primary",
function()
sendRequest(root, Action.Customize, car.id, draft)
end,
u,
canApplyBase and not root.busy
)

root.refreshBusy = function()
if IsValid(applyBtn) then
applyBtn:SetEnabled(canApplyBase and not root.busy)
applyBtn:SetText(root.busy and "APPLICATION…" or "APPLIQUER")
end
end

local priceStr = ParadoxMRP.FormatMoney(customizePrice, faction)
local fittedFinish = M.FitText(finishName, M.Font("action"), u(210))
local previewBadgeW = measureBadge("APERÇU", u)

fiche.Paint = function(_, fw, fh)
drawFicheBackground(fw, fh)
local px = u(32)
local cw = fw - u(64)

drawBadge(px, u(32), "APERÇU", C.selected, C.goldHover, u, previewBadgeW)
M.DrawText("PERSONNALISATION", "headline", px, u(104), C.text, 0, 1)

M.DrawText("Teinte et camouflage", "body", px, u(198), C.text, 0, 1)
M.DrawText(fittedFinish, "action", px + cw, u(198), C.gold, 2, 1)

R.Rect(px, bgTopY - u(16), cw, 1, 0, C.border)
M.DrawText("Éléments du modèle", "body", px, bgTopY + u(12), C.text, 0, 1)

R.Rect(px, u(563), cw, 1, 0, C.border)
M.DrawText("Tarif de la modification", "body", px, u(594), C.muted, 0, 1)
M.DrawText(priceStr, "data", px + cw, u(594), canAfford and C.text or C.danger, 2, 1)

if not canAfford then
M.DrawText("Solde insuffisant.", "body", px, u(636), C.danger, 0, 1)
end
end
end

refreshAtelier()
end

local function buildGarageTab(root, body, u, char)
local faction = char:GetFaction()
local garage = LocalPlayer():GetCarDealerGarage()
local vehicles = getFactionVehicles(garage, faction)
local maxOwned = math.min(Core.Config.maxOwned or 64, 64)

if #vehicles == 0 then
root.customizing = false
root.draft = nil
local emptyHost = vgui.Create("EditablePanel", body)
UI.Place(emptyHost, 0, u(116), u(1776), u(876))
emptyHost.Paint = function(_, ew, eh)
UI.Icon("truck", (ew - u(40)) * 0.5, eh * 0.5 - u(112), u(40), C.muted)
M.DrawText("GARAGE VIDE", "headline", ew * 0.5, eh * 0.5 - u(36), C.text, 1, 1)
M.DrawText("Vos véhicules personnels apparaîtront ici.", "body", ew * 0.5, eh * 0.5 + u(12), C.muted, 1, 1)
end

makeButton(emptyHost, "VOIR LE CATALOGUE", u(718), u(494), u(340), u(62), "primary", function()
root.tab = "catalog"
renderView(root)
end, u)

return
end

local selectedCar

for _, car in ipairs(vehicles) do
if car.id == root.selectedOwnedID then
selectedCar = car
break
end
end

selectedCar = selectedCar or vehicles[1]
root.selectedOwnedID = selectedCar.id

local active = findActiveVehicle()
local hasAnyActive = active ~= nil
local isSelectedSpawned = hasAnyActive and active.ownedID == selectedCar.id
local multiCopies = #vehicles > 1 and not root.customizing

if isSelectedSpawned and root.customizing then
root.customizing = false
root.draft = nil
end

local stageY = multiCopies and u(142) or u(148)
local stageH = multiCopies and u(660) or u(734)
local previewPanel = CD.CreatePreviewPanel(body, {fov = 32})
UI.Place(previewPanel, 0, stageY, u(1224), stageH)

local topTitle = vgui.Create("EditablePanel", body)
UI.Place(topTitle, 0, u(146), u(420), u(96))
topTitle:SetMouseInputEnabled(false)
local counterText = string.format("%02d / %02d", #vehicles, maxOwned)
local atelierSub = ""

topTitle.Paint = function()
if root.customizing then
M.DrawText("APPARENCE", "headline", 0, u(34), C.text, 0, 1)
M.DrawText(atelierSub, "meta", u(3), u(78), C.muted, 0, 1)
else
M.DrawText("MON GARAGE", "headline", 0, u(34), C.text, 0, 1)
M.DrawText(counterText, "meta", u(3), u(78), C.muted, 0, 1)
end
end

local fiche = vgui.Create("EditablePanel", body)
UI.Place(fiche, u(1268), u(FICHE_Y), u(508), u(FICHE_H))

local function renderGarageFiche(car)
local catEntry = root.catalog[car.vehicleID]
local def = resolveDefinition(car.vehicleID, catEntry)
local vehicleName = (catEntry and catEntry.name) or (def and def.name) or ("Véhicule #" .. car.vehicleID)
atelierSub = M.Upper(vehicleName)
previewPanel:SetVehicle(def, root.customizing and root.draft or car)

if root.customizing then
buildAtelierPanel(root, fiche, previewPanel, car, u, char)

return
end

fiche:Clear()

local isThisSpawned = hasAnyActive and active.ownedID == car.id
local finishLabel = CD.MatchFinish(car.color, car.skin)
local bgCount = countActiveBodygroups(car.bodygroups)
local equipLabel = bgCount > 0 and (bgCount == 1 and "Installé" or (bgCount .. " modifiés")) or "Origine"
local paidStr = ParadoxMRP.FormatMoney(car.paid or 0, faction)
local resaleVal = math.floor((car.paid or 0) * (Core.Config.resale or 0.8))
local resaleStr = ParadoxMRP.FormatMoney(resaleVal, faction)

local upperName = M.Upper(vehicleName)
local nameFont = M.TextWidth(upperName, "display") <= u(444) and "display"
or M.TextWidth(upperName, "headline") <= u(444) and "headline" or "heading"
local fittedName = M.FitText(upperName, M.Font(nameFont), u(444))

local descText = isThisSpawned
and "Ce véhicule est sorti : vous pouvez le ranger d'ici, où qu'il soit sur la carte, même détruit."
or "Véhicule personnel disponible auprès de ce concessionnaire."
local descLines = wrapLines(descText, "text18", u(444), 3)

local refStr = #vehicles > 1 and string.format("RÉF. %04d", car.id) or nil
local customizeBtn
local sellBtn
local actionBtn
local idleActionLabel = isThisSpawned and "RANGER LE VÉHICULE"
or (hasAnyActive and "RANGER LE VÉHICULE ACTIF" or "SORTIR LE VÉHICULE")
local busyActionLabel = "TRAITEMENT..."

if isThisSpawned then
actionBtn = makeButton(
fiche,
root.busy and busyActionLabel or idleActionLabel,
u(32),
u(684),
u(444),
u(66),
"primary",
function()
sendRequest(root, Action.Store)
end,
u,
not root.busy
)
else
local canModify = not hasAnyActive and not root.busy
customizeBtn = makeButton(
fiche,
"PERSONNALISER",
u(32),
u(610),
u(257),
u(56),
"secondary",
function()
root.customizing = true
root.draft = cloneAppearance(car)
renderView(root)
end,
u,
canModify
)

sellBtn = makeButton(
fiche,
"REVENDRE",
u(301),
u(610),
u(175),
u(56),
"danger",
function()
openResaleModal(root, car, def, vehicleName, finishLabel, u, char)
end,
u,
canModify
)

actionBtn = makeButton(
fiche,
root.busy and busyActionLabel or idleActionLabel,
u(32),
u(684),
u(444),
u(66),
"primary",
function()
if hasAnyActive then
sendRequest(root, Action.Store)
else
sendRequest(root, Action.Spawn, car.id, nil, car.vehicleID)
end
end,
u,
not root.busy
)
end

root.refreshBusy = function()
if IsValid(customizeBtn) then
customizeBtn:SetEnabled(not hasAnyActive and not root.busy)
end

if IsValid(sellBtn) then
sellBtn:SetEnabled(not hasAnyActive and not root.busy)
end

if IsValid(actionBtn) then
actionBtn:SetEnabled(not root.busy)
actionBtn:SetText(root.busy and busyActionLabel or idleActionLabel)
end
end

local badgeText = isThisSpawned and "VÉHICULE SORTI" or "AU GARAGE"
local badgeBg = isThisSpawned and BADGE_WARN_BG or C.selected
local badgeCol = isThisSpawned and C.warning or C.goldHover
local badgeW = measureBadge(badgeText, u)
local valMaxW = u(444) - u(172)
local fittedFinish = M.FitText(finishLabel, M.Font("action"), valMaxW)
local fittedEquip = M.FitText(equipLabel, M.Font("action"), valMaxW)
local fittedPaid = M.FitText(paidStr, M.Font("action"), valMaxW)
local fittedNotice = root.notice and M.FitText(root.notice, M.Font("body"), u(444) - u(28)) or nil

fiche.Paint = function(_, fw, fh)
drawFicheBackground(fw, fh)
local px = u(32)
local cw = fw - u(64)

drawBadge(px, u(32), badgeText, badgeBg, badgeCol, u, badgeW)

if refStr then
M.DrawText(refStr, "meta", px + cw, u(48), C.muted, 2, 1)
end

M.DrawText(fittedName, nameFont, px, u(116), C.text, 0, 1)

for i = 1, #descLines do
M.DrawText(descLines[i], "text18", px, u(DESC_START_Y) + (i - 1) * u(DESC_LINE_STEP), C.muted, 0, 1)
end

local sy = u(267)
R.Rect(px, sy, cw, 1, 0, C.border)

drawSpecRow(px, sy, cw, u(60), 1, "crosshair", "Finition", fittedFinish, u)
drawSpecRow(px, sy, cw, u(60), 2, "box", "Équipements", fittedEquip, u)
drawSpecRow(px, sy, cw, u(60), 3, "user", "Prix payé", fittedPaid, u)

if isThisSpawned then
UI.Icon("lock", px, u(570), u(22), C.muted)
M.DrawText("Rangez-le avant toute modification.", "body", px + u(32), u(581), C.muted, 0, 1)
else
M.DrawText("Valeur de reprise", "body", px, u(494), C.muted, 0, 1)
M.DrawText(resaleStr, "data", px + cw, u(494), C.text, 2, 1)

if hasAnyActive then
UI.Icon("lock", px, u(546), u(20), C.warning)
M.DrawText(
"Rangez votre autre véhicule avant modification.",
"body",
px + u(28),
u(556),
C.muted,
0,
1
)
elseif fittedNotice then
UI.Icon("warning", px, u(546), u(20), C.warning)
M.DrawText(fittedNotice, "body", px + u(28), u(556), C.warning, 0, 1)
end
end
end
end

if not multiCopies then
local hints = vgui.Create("EditablePanel", body)
UI.Place(hints, u(360), u(892), u(620), u(44))
hints:SetMouseInputEnabled(root.customizing == true)
hints.Paint = function(_, _, hh)
local cy = hh * 0.5
local startX = root.customizing and u(72) or u(124)
UI.Icon("rotate", startX, cy - u(11), u(22), C.muted)
M.DrawText("Rotation", "body", startX + u(32), cy, C.muted, 0, 1)
UI.Icon("zoom", startX + u(152), cy - u(11), u(22), C.muted)
M.DrawText("Zoom", "body", startX + u(184), cy, C.muted, 0, 1)

if root.customizing then
UI.Icon("chevron_left", startX + u(282), cy - u(11), u(22), C.text)
M.DrawText("Retour au garage", "body", startX + u(310), cy, C.text, 0, 1)
end
end

if root.customizing then
local backBtn = vgui.Create("DButton", hints)
UI.Place(backBtn, u(346), 0, u(210), u(44))
backBtn:SetText("")
backBtn.Paint = function() end
backBtn.DoClick = function()
root.customizing = false
root.draft = nil
renderView(root)
end
end
else
local ficheBottom = u(FICHE_Y) + u(FICHE_H)
local stripH = u(MODEL_CARD_H)
local stripHost, scroller = buildHorizontalStrip(body, 0, ficheBottom - stripH, u(1224), stripH, u)
local stripCards = {}

for _, car in ipairs(vehicles) do
local cEntry = root.catalog[car.vehicleID]
local cDef = resolveDefinition(car.vehicleID, cEntry)
local cName = (cEntry and cEntry.name) or (cDef and cDef.name) or ("Véhicule #" .. car.vehicleID)
local cFinish = CD.MatchFinish(car.color, car.skin)
local isCarOut = hasAnyActive and active.ownedID == car.id
local refLabel = string.format("RÉF. %04d%s", car.id, isCarOut and " · SORTI" or "")

local card = buildModelCard(
scroller,
stripHost,
cDef,
car,
refLabel,
cName,
cFinish,
car.id == selectedCar.id,
function()
if root.selectedOwnedID == car.id then return end

root.selectedOwnedID = car.id

for _, item in ipairs(stripCards) do
item.card.mrpSelected = item.id == car.id
end

renderGarageFiche(car)
end,
u
)

stripCards[#stripCards + 1] = {id = car.id, card = card}
end
end

renderGarageFiche(selectedCar)
end

renderView = function(root)
if not IsValid(root) then return end

local _, char = getPlayerContext()

if not char or char ~= root.char then
root:Remove()

return
end

if IsValid(root.menu) then
root.menu:Remove()
end

root:Clear()
local w, h = ScrW(), ScrH()
root:SetSize(w, h)
root.backdropMat = getFactionWallpaper(char:GetFaction())
ensureBackdropVignette(w, h)
local scale = math.min(w / 1920, h / 1080)

local function u(n)
return math.floor(n * scale + 0.5)
end

local body = vgui.Create("EditablePanel", root)
body:SetSize(u(1776), u(1080))
body:Center()

buildHeaderAndFooter(root, body, u, char)

if root.tab == "garage" then
buildGarageTab(root, body, u, char)
elseif root.tab == "service" then
buildCatalogOrServiceTab(root, body, u, char, true)
else
buildCatalogOrServiceTab(root, body, u, char, false)
end

root:RequestFocus()
end

local function handleEscape(root)
if not IsValid(root) or root.mrpClosing then return end

local frame = isfunction(FrameNumber) and FrameNumber() or nil

if frame ~= nil and root.lastEscFrame == frame then
if gui and gui.HideGameUI then gui.HideGameUI() end

return
end

if frame ~= nil then root.lastEscFrame = frame end

escWasDown = true
wasGameUIOpen = false
escSuppressUntil = currentSysTime() + ESCAPE_SUPPRESS_SECONDS

if gui and gui.HideGameUI then gui.HideGameUI() end

if IsValid(root.menu) then
root.menu:Remove()
root.menu = nil

return
end

if IsValid(root.modal) then
root.modal:Remove()

return
end

if root.customizing then
root.customizing = false
root.draft = nil
renderView(root)

return
end

M.CloseOverlay(root)
end

local function attachEscapeHook()
escWasDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = currentSysTime()
local escDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(window) or window.mrpClosing then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscape(window)
end
end)
end

local function openDealer(dealerID, dealerEntity, catalog)
local ply, char = getPlayerContext()

if not ply then return end

if IsValid(window) then
window.dealerID = dealerID
window.dealerEntity = dealerEntity
window.catalog = catalog
window.busy = false
renderView(window)
requestAccessData(window)

return
end

local root = M.CreateOverlay("ParadoxMRPCarDealer", nil, true)
window = root
root.dealerID = dealerID
root.dealerEntity = dealerEntity
root.catalog = catalog
root.char = char
root.team = ply:Team()
root.tab = "catalog"
root.busy = false
root.backdropMat = getFactionWallpaper(char:GetFaction())
root.Paint = function(self, w, h)
paintAtmosphericBackdrop(self.backdropMat, w, h)
end

root.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
handleEscape(self)
end
end

root.Think = function(self)
local lp, ch = getPlayerContext()

if not lp or ch ~= self.char or lp:Team() ~= self.team then
self:Remove()

return
end

if self.dealerEntity ~= nil then
if not IsValid(self.dealerEntity) then
self:Remove()

return
end

local maxDist = (Core.Config.distance or 160) + 64
local eye = lp:EyePos()

if eye:DistToSqr(self.dealerEntity:NearestPoint(eye)) > maxDist * maxDist then
self:Remove()

return
end
end

if self.busy and self.busySince and RealTime() - self.busySince > 8 then
self.busy = false
self.busySince = nil
self.notice = "Aucune réponse du serveur. Réessayez."
M.Toast("warning", "Concessionnaire", self.notice, 4)
renderView(self)
end
end

root.OnRemove = function(self)
if IsValid(self.menu) then
self.menu:Remove()
end

if IsValid(accessEditor) then
accessEditor:Remove()
end

if window == self then
window = nil
end

if currentSysTime() >= escSuppressUntil then
detachEscapeHook()
end
end

attachEscapeHook()
renderView(root)
requestAccessData(root)
end

hook.Add("Paradox:CarDealerOpen", "ParadoxMRP:CarDealerUI", openDealer)

hook.Add("Paradox:CarDealerResult", "ParadoxMRP:CarDealerUI", function(action, success, message, entity)
if success and (action == Action.Spawn or action == Action.Job) then
local ply = LocalPlayer()
local validEnt = IsValid(entity)
trackedVehicle = validEnt and entity or nil
local info = validEnt and entity.Paradox_GetVar and entity:Paradox_GetVar("CarDealerVehicle")
trackedState = {
charID = IsValid(ply) and ply.GetCharID and ply:GetCharID() or nil,
team = IsValid(ply) and ply:Team() or nil,
vehicleID = (istable(info) and info.vehicleID) or (pendingSpawn and pendingSpawn.vehicleID) or nil,
ownedID = (istable(info) and info.id) or (pendingSpawn and pendingSpawn.ownedID) or nil,
plate = istable(info) and info.plate or nil
}
pendingSpawn = nil
elseif success and action == Action.Store then
clearTrackedVehicle()
elseif not success then
pendingSpawn = nil

if action == Action.Store and not IsValid(trackedVehicle) then
trackedState = nil
end
end

if not success then
local text = isstring(message) and message ~= "" and message or "Opération refusée."
M.Toast("warning", "Concessionnaire", text, 5)

if IsValid(window) then
window.busy = false
window.busySince = nil
window.notice = text
renderView(window)
end

return
end

if action == Action.Buy then
M.Toast("success", "Concessionnaire", "Véhicule acheté et ajouté à votre garage.", 4)

if IsValid(window) then
window.busy = false
window.busySince = nil
window.notice = nil
window.tab = "garage"
local garage = LocalPlayer():GetCarDealerGarage()
local last = garage and garage.vehicles and garage.vehicles[#garage.vehicles]

if last then
window.selectedOwnedID = last.id
end

renderView(window)
end
elseif action == Action.Sell then
M.Toast("success", "Concessionnaire", "Véhicule revendu avec succès.", 4)

if IsValid(window) then
window.busy = false
window.busySince = nil
window.notice = nil
window.selectedOwnedID = nil
renderView(window)
end
elseif action == Action.Customize then
M.Toast("success", "Atelier", "Personnalisation appliquée.", 4)

if IsValid(window) then
window.busy = false
window.busySince = nil
window.notice = nil
window.customizing = false
window.draft = nil
renderView(window)
end
elseif action == Action.Spawn or action == Action.Job then
M.Toast("success", "Concessionnaire", "Véhicule sorti sur l'aire de départ.", 4)

if IsValid(window) then
M.CloseOverlay(window)
end
elseif action == Action.Store then
M.Toast("success", "Concessionnaire", "Véhicule rangé au garage.", 4)

if IsValid(window) then
window.busy = false
window.busySince = nil
window.notice = nil
renderView(window)
end
end
end)

hook.Add("Paradox_ReceiveVar", "ParadoxMRP:CarDealerVarSync", function(name, _, ent)
if ent ~= LocalPlayer() or not IsValid(window) then return end

if name == "Player:carDealerGarage" then
timer.Simple(0, function()
if IsValid(window) and not window.customizing then
renderView(window)
end
end)
end
end)

local function handleResize()
if IsValid(window) then
renderView(window)
end
end

net.Receive("ParadoxMRP:CarDealerActive", function()
local hasActive = net.ReadBool()

if not hasActive then
clearTrackedVehicle()

if IsValid(window) and not window.customizing then
renderView(window)
end

return
end

local vehicleID = net.ReadUInt(16)
local ownedID = net.ReadBool() and net.ReadUInt(32) or nil
local ply = LocalPlayer()
trackedState = {
charID = IsValid(ply) and ply.GetCharID and ply:GetCharID() or nil,
team = IsValid(ply) and ply:Team() or nil,
vehicleID = vehicleID,
ownedID = ownedID
}

if IsValid(window) and not window.customizing then
renderView(window)
end
end)

hook.Add("Paradox:CharacterChanged", "ParadoxMRP:CarDealerResetTracked", clearTrackedVehicle)
hook.Add("OnPlayerChangedTeam", "ParadoxMRP:CarDealerResetTracked", clearTrackedVehicle)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:CarDealerSize", handleResize)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:CarDealerScale", handleResize)

