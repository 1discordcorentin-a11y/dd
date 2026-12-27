-- oink.industries
-- lua source: @militaryrp/gamemode/modules/scoreboard/cl_scoreboard_helpers.lua
local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors

local colBadgeBase = Color(13, 16, 23, 245)
local colRegimentFR = Color(85, 173, 255)
local colRegimentRU = Color(196, 223, 153)

local function makeBadgeStyle(label, icon, r, g, b, order)
return {
label = label,
icon = icon,
order = order,
fg = Color(r, g, b, 255),
tint = Color(r, g, b, 34),
border = Color(r, g, b, 92),
}
end

local badgePresets = {
superadmin = makeBadgeStyle("Superadmin", "star", 255, 181, 152, 1),
owner = makeBadgeStyle("Superadmin", "star", 255, 181, 152, 1),
responsable = makeBadgeStyle("Responsable", "chevron_up", 201, 173, 249, 2),
admin = makeBadgeStyle("Administrateur", "shield", 166, 191, 255, 3),
["admin-test"] = makeBadgeStyle("Admin-Test", "shield", 166, 191, 255, 3),
modo = makeBadgeStyle("Modérateur", "check", 112, 221, 205, 4),
moderator = makeBadgeStyle("Modérateur", "check", 112, 221, 205, 4),
["modo-test"] = makeBadgeStyle("Modo-Test", "check", 112, 221, 205, 4),
vip = makeBadgeStyle("VIP", "star", 245, 206, 120, 5),
user = makeBadgeStyle("Joueur", "user", 181, 178, 191, 9),
}

local staffModeBadge = makeBadgeStyle("MODE STAFF", "shield", 222, 197, 139, 0)

local customBadgeCache = {}
local function badgeStyleForRank(rankName)
local key = string.lower(tostring(rankName or "user"))
if badgePresets[key] then return badgePresets[key] end
if customBadgeCache[key] then return customBadgeCache[key] end
local nice = string.upper(string.sub(key, 1, 1)) .. string.sub(key, 2)
local style = makeBadgeStyle(nice, "shield", 201, 173, 249, 4)
customBadgeCache[key] = style
return style
end

ParadoxMRP.Scoreboard = ParadoxMRP.Scoreboard or {}
local SB = { rootOverlay = nil, modalOpen = false }
ParadoxMRP.Scoreboard._cl = SB

local function runParagon(cmdID, sid64, minutes, reason)
net.Start("Paragon.Run")
net.WriteString(cmdID)
net.WriteString(sid64)
net.WriteUInt(minutes or 0, 32)
net.WriteString(reason or "")
net.WriteUInt(0, 4)
net.SendToServer()
end

local function getPlayerKey(ply)
local sid = ply:SteamID64()
if not ply:IsBot() and isstring(sid) and sid ~= "" and sid ~= "0" then return sid end
return "bot_" .. tostring(ply:UserID())
end

local function findPlayerByKey(key)
if not key then return nil end
for _, ply in player.Iterator() do
if getPlayerKey(ply) == key then
return ply
end
end
return nil
end

local function hasParagonAccess(ply, cmdID)
if not IsValid(ply) then return false end
if ply:IsSuperAdmin() then return true end
if CAMI and CAMI.PlayerHasAccess then
local allowed = false
CAMI.PlayerHasAccess(ply, "paragon:" .. cmdID, function(ok)
allowed = ok == true
end)
return allowed
end
return ply:IsAdmin()
end

local function staffRole(ply)
if not Paradox.Permissions then return end
local staff = Paradox.Permissions:Get("paragon_staff")
return staff and staff:getRank(ply)
end

local function isStaffViewer(ply)
if not IsValid(ply) then return false end
if ply:IsAdmin() or ply:IsSuperAdmin() then return true end
local rank = staffRole(ply)
return rank ~= nil and rank ~= "user" and rank ~= "vip"
end

local function resolvePlayerBadges(ply)
local rawRanks = {staffRole(ply) or ply:GetUserGroup() or "user"}
local seen, list = {}, {}
local staff = ParadoxMRP.StaffMode

if staff and isfunction(staff.IsInRoster) and staff.IsInRoster(ply) then
list[#list + 1] = staffModeBadge
end

for _, name in ipairs(rawRanks) do
local key = string.lower(tostring(name or ""))
if key ~= "" and key ~= "user" and not seen[key] then
seen[key] = true
list[#list + 1] = badgeStyleForRank(key)
end
end
if ply.GetIsVIP and ply:GetIsVIP() == true and not seen.vip then
seen.vip = true
list[#list + 1] = badgePresets.vip
end
if #list == 0 then
list[1] = badgePresets.user
else
table.sort(list, function(a, b)
if a.order ~= b.order then return a.order < b.order end
return a.label < b.label
end)
end
return list, list[1].order
end

local function resolvePlayerName(ply, viewer)
if ParadoxMRP.Identity and ParadoxMRP.Identity.GetDisplayName then
return ParadoxMRP.Identity.GetDisplayName(ply, viewer, true)
end

local char = ply:GetChar()

if char then
local displayName = ParadoxMRP.GetCharacterDisplayName(char)

if displayName ~= "" then return displayName end
end

return ply:Nick()
end

local function resolveMilitaryInfo(ply)
local char = ply.GetChar and ply:GetChar() or nil
if not char then
return {
hasChar = false,
grade = "—",
regiment = nil,
regimentCol = C.muted,
func = "Sans personnage",
level = nil,
}
end

local factionID = char.GetFaction and char:GetFaction() or nil
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID) or nil

local gradeName, rankID
if ParadoxMRP.Ranks and ParadoxMRP.Ranks.GetPlayerRank then
local r = ParadoxMRP.Ranks.GetPlayerRank(ply)
if istable(r) and isstring(r.name) and r.name ~= "" then
gradeName, rankID = r.name, r.id
end
end
if not gradeName and faction and faction.ranks then
local rID = char.GetRankID and tonumber(char:GetRankID()) or 1
local r = faction.ranks[rID] or faction.ranks[1]
gradeName = r and r.name or nil
end

local funcName, unit
local jobID = char.GetJob and char:GetJob() or nil
if jobID and Paradox and Paradox.Jobs and Paradox.Jobs[jobID] then
local job = Paradox.Jobs[jobID]
local regiment = ParadoxMRP.JobRegiments[char:GetRegimentID()]
unit = regiment and regiment.name
funcName = (job.GetName and job:GetName()) or job.name
end
if not isstring(funcName) or funcName == "" then
local tn = team and team.GetName and team.GetName(ply:Team()) or ""
funcName = tn ~= "" and tn or (faction and faction.army or "—")
end

local regCol = C.info
if factionID == "france" then
regCol = colRegimentFR
elseif factionID == "russie" then
regCol = colRegimentRU
end

local lvl = char.GetLevel and math.max(1, tonumber(char:GetLevel()) or 1) or 1
return {
hasChar = true,
grade = gradeName or "—",
rankID = tonumber(rankID) or 0,
factionID = factionID,
regiment = unit or "Sans affectation",
regimentCol = regCol,
func = funcName,
level = lvl,
}
end

local function formatPlaytime(totalSeconds)
local sec = math.max(0, math.floor(tonumber(totalSeconds) or 0))
local hours = math.floor(sec / 3600)
local minutes = math.floor((sec % 3600) / 60)
return string.format("%d h %02d", hours, minutes)
end

local function getSessionSeconds(ply)
local startAt = ply:GetNWFloat("ParadoxMRP:SessionStart", 0)
if startAt <= 0 then return 0 end
return math.max(0, math.floor(CurTime() - startAt))
end

local function getTotalPlaytimeSeconds(ply)
local base = ply:GetNWInt("ParadoxMRP:BasePlaytime", -1)
if base >= 0 then
return base + getSessionSeconds(ply)
end
local saved = ply.GetTotalPlaytime and (tonumber(ply:GetTotalPlaytime()) or 0) or 0
return saved + getSessionSeconds(ply)
end

local function getPingQuality(ping)
if ping <= 0 then return 0, C.border end
if ping <= 60 then return 4, C.success end
if ping <= 100 then return 3, C.warning end
if ping <= 150 then return 2, C.warning or C.gold end
return 1, C.danger
end

local function layoutBadges(badges, maxW, u)
local font = UI.GetFont("metaStrong12")
surface.SetFont(font)
local bh = u(22)
local gapX, gapY = u(5), u(4)
local iconSz = u(11)
local padL, padR, iconGap = u(7), u(8), u(5)
local placed = {}
local curX, curY = 0, 0
local lineCount = 1

for _, badge in ipairs(badges) do
local tw = surface.GetTextSize(badge.label)
local bw = padL + iconSz + iconGap + tw + padR
if curX > 0 and curX + bw > maxW then
curX = 0
curY = curY + bh + gapY
lineCount = lineCount + 1
end
placed[#placed + 1] = {
badge = badge,
x = curX,
y = curY,
w = bw,
h = bh,
iconSz = iconSz,
padL = padL,
iconGap = iconGap,
}
curX = curX + bw + gapX
end

local totalH = lineCount * bh + math.max(0, lineCount - 1) * gapY
return placed, totalH, lineCount
end

local function drawPlacedBadges(placed, originX, originY, u)
local rad = u(5)
local font = UI.GetFont("metaStrong12")
for _, item in ipairs(placed) do
local b = item.badge
local bx, by = originX + item.x, originY + item.y
R.Rect(bx, by, item.w, item.h, rad, colBadgeBase)
R.Rect(bx, by, item.w, item.h, rad, b.tint)
R.Outline(bx, by, item.w, item.h, rad, b.border, 1)
UI.Icon(b.icon, bx + item.padL, by + math.floor((item.h - item.iconSz) * 0.5), item.iconSz, b.fg)
draw.SimpleText(b.label, font,
bx + item.padL + item.iconSz + item.iconGap, by + item.h * 0.5,
b.fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function createRoundedAvatar(parent, ply, size, radius)
local box = vgui.Create("DPanel", parent)
box:SetSize(size, size)
box:SetMouseInputEnabled(false)
box.Paint = function(self, w, h)
R.BeginMask(self, w, h, radius)
R.Rect(0, 0, w, h, 0, C.surface)
end
box.PaintOver = function(self)
R.EndMask(self)
end

local img = vgui.Create("AvatarImage", box)
img:Dock(FILL)
img:SetPlayer(ply, 64)
img:SetMouseInputEnabled(false)
return box
end

local function createGlassPanel(parent, x, y, w, h, useRootBlur)
local panel = UI.Create("DPanel", parent)
panel.paradoxRoot = useRootBlur ~= false
panel:SetPos(x, y)
panel:SetSize(w, h)
return panel
end

local function openSanctionModal(cmdID, targetPly, targetName)
if not IsValid(targetPly) or targetPly:IsBot() then return end
local sid64 = targetPly:SteamID64()
if not isstring(sid64) or sid64 == "" then return end
local isBan = cmdID == "ban"
local S = UI.Scale

SB.modalOpen = true
local title = (isBan and "Bannir " or "Expulser ") .. targetName
local win = UI.Window(title, S(440), S(isBan and 290 or 224), true)
win.OnClose = function()
SB.modalOpen = false
if not IsValid(SB.rootOverlay) then
gui.EnableScreenClicker(false)
end
end

local body = win.Body
body:DockPadding(0, 0, 0, 0)

local durEntry
if isBan then
local durLbl = UI.Create("DLabel", body)
durLbl:Dock(TOP)
durLbl:DockMargin(0, 0, 0, S(6))
durLbl:SetFont(UI.GetFont("meta12"))
durLbl:SetTextColor(C.muted)
durLbl:SetText("Durée en minutes (0 = permanent / limite du rang)")
durLbl:SizeToContentsY()

local durFrame = UI.TextEntry(body)
durFrame:Dock(TOP)
durFrame:DockMargin(0, 0, 0, S(12))
durFrame:SetTall(S(40))
durFrame.Entry:SetPlaceholderText("60")
durFrame.Entry:SetValue("60")
durEntry = durFrame.Entry
end

local reasonLbl = UI.Create("DLabel", body)
reasonLbl:Dock(TOP)
reasonLbl:DockMargin(0, 0, 0, S(6))
reasonLbl:SetFont(UI.GetFont("meta12"))
reasonLbl:SetTextColor(C.muted)
reasonLbl:SetText("Motif de la sanction")
reasonLbl:SizeToContentsY()

local reasonFrame = UI.TextEntry(body)
reasonFrame:Dock(TOP)
reasonFrame:DockMargin(0, 0, 0, S(16))
reasonFrame:SetTall(S(40))
reasonFrame.Entry:SetPlaceholderText(isBan and "Raison du bannissement…" or "Raison de l'expulsion…")
reasonFrame.Entry:RequestFocus()

local btnRow = vgui.Create("EditablePanel", body)
btnRow:Dock(BOTTOM)
btnRow:SetTall(S(40))

local cancelBtn = UI.Create("DButton", btnRow)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(S(184))
cancelBtn:SetText("Annuler")
cancelBtn.DoClick = function() win:Close() end

local confirmBtn = UI.Create("DButton", btnRow)
confirmBtn.paradoxVariant = "danger"
confirmBtn:Dock(RIGHT)
confirmBtn:SetWide(S(184))
confirmBtn:SetText(isBan and "Bannir" or "Expulser")
confirmBtn.DoClick = function()
local reason = string.Trim(reasonFrame.Entry:GetValue() or "")
if reason == "" then
reason = isBan and "Bannissement par l'administration" or "Expulsion par l'administration"
end
local minutes = 0
if isBan and IsValid(durEntry) then
minutes = math.max(0, math.floor(tonumber(durEntry:GetValue()) or 0))
end
runParagon(cmdID, sid64, minutes, reason)
win:Close()
end
end

local function makeContextButton(parent, label, danger, enabled, onClick, u)
local btn = UI.Create("DButton", parent)
btn:SetText(label)
btn:SetFont(UI.GetFont("label14"))
btn:SetSize(u(158), u(35))
if danger then
btn.paradoxVariant = "danger"
end
btn:SetEnabled(enabled ~= false)
btn.DoClick = onClick
return btn
end

local function buildActionGrid(parent, rows, u)
local wrap = vgui.Create("EditablePanel", parent)
wrap:Dock(TOP)
wrap:SetTall(#rows * u(35) + math.max(0, #rows - 1) * u(6))

for rowIdx, pair in ipairs(rows) do
local line = vgui.Create("EditablePanel", wrap)
line:Dock(TOP)
line:DockMargin(0, 0, 0, rowIdx < #rows and u(6) or 0)
line:SetTall(u(35))

local left = pair[1]
local b1 = makeContextButton(line, left.label, left.danger, left.enabled, left.onClick, u)
b1:Dock(LEFT)
b1:SetWide(u(158))

local right = pair[2]
if right then
local b2 = makeContextButton(line, right.label, right.danger, right.enabled, right.onClick, u)
b2:Dock(RIGHT)
b2:SetWide(u(158))
end
end
return wrap
end

SB.runParagon = runParagon
SB.getPlayerKey = getPlayerKey
SB.findPlayerByKey = findPlayerByKey
SB.hasParagonAccess = hasParagonAccess
SB.isStaffViewer = isStaffViewer
SB.resolvePlayerBadges = resolvePlayerBadges
SB.resolvePlayerName = resolvePlayerName
SB.resolveMilitaryInfo = resolveMilitaryInfo
SB.formatPlaytime = formatPlaytime
SB.getSessionSeconds = getSessionSeconds
SB.getTotalPlaytimeSeconds = getTotalPlaytimeSeconds
SB.getPingQuality = getPingQuality
SB.layoutBadges = layoutBadges
SB.drawPlacedBadges = drawPlacedBadges
SB.createRoundedAvatar = createRoundedAvatar
SB.createGlassPanel = createGlassPanel
SB.openSanctionModal = openSanctionModal
SB.buildActionGrid = buildActionGrid

