-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_ranks.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local T, Ranks = MRP.UI, MRP.Ranks
local CL, C, R = Ranks._cl, UI.Theme.colors, UI.Renderer
local V = CL.View
local function removeDialog()
if IsValid(CL.dialog) then CL.dialog:Remove() end
CL.dialog = nil
end

function Ranks.OpenMenu(initialTab)
local ply = LocalPlayer()
local char = ply:GetChar()
local isAdmin = Ranks.IsAdmin(ply)
local rank = Ranks.GetPlayerRank(ply)
local hasDelegatedPromotion = false

if char then
local limits = char:GetPromotionLimits()

if istable(limits) then
for limitGroupID in pairs(limits) do
if Ranks.GetPromotionLimit(ply, limitGroupID) > 0 then
hasDelegatedPromotion = true
break
end
end
end
end

local canCommand = isAdmin or hasDelegatedPromotion
or (rank ~= nil and (rank.canPromote or rank.canDemote))
local canManage = MRP.OrgRoles ~= nil and MRP.OrgRoles.CanOpenManagement ~= nil
and MRP.OrgRoles.CanOpenManagement() == true and isfunction(CL.BuildManagement)

if not rank and not isAdmin and not canManage then
chat.AddText(CL.colWarnChat, "[MRBS] Sélectionnez un personnage pour accéder à la hiérarchie.")
return
end
if IsValid(CL.overlay) then CL.overlay:Remove() end
local root = T.CreateOverlay("MilitaryRP_MRBS")
CL.overlay = root
CL.hasManagementTab = canManage
local s = math.min(ScrW() / 1920, ScrH() / 1080)
local function u(n) return math.floor(n * s + 0.5) end
CL.scale = u
T.ConfigureFonts(s)
local page = V.Panel(root, 0, 0, 1920, 1080)
page:Center()
local S = MRP.F4._cl
local tabs = {}
if char then
tabs[#tabs + 1] = {id = "career", title = "MA CARRIÈRE", fn = CL.buildCareerTab}
tabs[#tabs + 1] = {id = "members", title = "MEMBRES", fn = CL.BuildMembers}
end
if canManage then
tabs[#tabs + 1] = {id = "management", title = "GESTION", fn = CL.BuildManagement}
end
if isAdmin then tabs[#tabs + 1] = {id = "admin", title = "ADMINISTRATION", fn = CL.BuildAdmin} end
local current = tabs[1]
for _, tab in ipairs(tabs) do
if tab.id == (initialTab or CL.activeTabID) then current = tab end
end
if not current then root:Remove() CL.overlay = nil return end
page.Paint = function(_, w, h)
T.DrawBrand(u(112), u(55), u(52))
R.Rect(u(314), u(36), 1, u(39), 0, C.line)
R.Rect(u(72), u(111) - 1, w - u(144), 1, 0, C.line)
R.Rect(u(72), u(1006), w - u(144), 1, 0, C.line)
S.drawKey(u(72), h - u(37), "ÉCHAP", "Fermer", u(64), u)
end
V.Label(page, "MRBS", "headline", 168, 0, 136, 110)
local close = V.Button(page, "", 1800, 31, 48, 48, "icon", function() T.CloseOverlay(root) end)
close.paradoxIcon = "close"
if char then
local unit = MRP.JobRegiments[char:GetRegimentID()]
local side = unit and unit.short or S.regimentName(S.currentJob(ply))
V.Label(page, T.FitText(S.upper(char:GetName()), T.Font("action"), u(550)), "action", 1124, 28, 550, 32, C.text, 6)
V.Label(page, (rank and rank.short or "") .. "  /  " .. side, "meta", 1124, 59, 550, 24, C.muted, 6)
local head = T.ModelPreview(page, ply:GetModel(), u(1694), u(27), u(56), u(56), {head = true})
S.dressPreview(head, ply)
head.PaintOver = function(_, w, h) R.Outline(0, 0, w, h, u(3), C.goldLight) end
end
local tabWidth = #tabs >= 4 and 184 or 216
local navWidth = #tabs >= 4 and 744 or 648
local nav = V.Panel(page, 362, 0, navWidth, 111)
local body
local function render(tab)
removeDialog()
CL.refreshProgress = nil
if IsValid(body) then body:Remove() end
current = tab
CL.activeTabID = tab.id
nav:Clear()
for i, t in ipairs(tabs) do
V.Tab(nav, t.title, (i - 1) * tabWidth, 0, tabWidth, 111, current == t, function()
if current ~= t then render(t) end
end)
end
body = V.Panel(page, 72, 149, 1776, 824)
tab.fn(body, u, isAdmin, canCommand)
end
CL.activeRefreshFn = function(source)
if not source and current.id == "admin" and Ranks.IsAdmin(ply) then return render(current) end
if source == "roster" or (source == "self" and current.id == "members" and rank == Ranks.GetPlayerRank(ply)) then
if current.id == "members" and CL.RefreshMembers then CL.RefreshMembers() end
return
end
if source == "self" and rank == Ranks.GetPlayerRank(ply) then
if CL.refreshProgress then CL.refreshProgress() end
return
end
Ranks.OpenMenu(current.id)
end
root.Think = function()
if not IsValid(ply) or char ~= ply:GetChar() then root:Remove() end
end
root.OnKeyCodePressed = function(_, key)
if key ~= KEY_ESCAPE then return end
if IsValid(CL.dialog) then removeDialog() else T.CloseOverlay(root) end
gui.HideGameUI()
end
root.OnRemove = function()
if root == CL.overlay then
CL.activeRefreshFn, CL.refreshProgress, CL.overlay, CL.dialog = nil, nil, nil, nil
CL.hasManagementTab = nil
end
end
render(current)
end

hook.Add("OnScreenSizeChanged", "ParadoxMRP:MRBSSize", function()
if IsValid(CL.overlay) then Ranks.OpenMenu(CL.activeTabID) end
end)

hook.Add("ParadoxMRP:OrgRolesUpdated", "ParadoxMRP:MRBSOrgRoles", function()
if not IsValid(CL.overlay) then return end

local canManageNow = MRP.OrgRoles ~= nil and MRP.OrgRoles.CanOpenManagement ~= nil
and MRP.OrgRoles.CanOpenManagement() == true and isfunction(CL.BuildManagement)

if CL.hasManagementTab == canManageNow then return end

local nextTab = CL.activeTabID

if nextTab == "management" and not canManageNow then
nextTab = "career"
end

Ranks.OpenMenu(nextTab)
end)
hook.Add("Paradox_ReceiveVar", "ParadoxMRP:RankAccess", function(name, value, ply, old)
if not IsValid(CL.overlay) or ply ~= LocalPlayer() then return end
if name == "Player:charID" and old and old[1] ~= value[1] then
CL.overlay:Remove()
elseif istable(value) and value.id == ply:GetCharID() and (name == "CharacterPrivate:promotionLimits"
or name == "Character:regimentID" or (CL.activeTabID == "career" and
(name == "CharacterPrivate:careerMedals" or name == "CharacterPrivate:careerCertificates"))) then
Ranks.OpenMenu(CL.activeTabID)
end
end)

net.Receive("ParadoxMRP:RanksOpenMenu", function() Ranks.OpenMenu() end)
for _, cmd in ipairs({"paradoxmrp_ranks", "mrs", "mrbs"}) do
concommand.Add(cmd, function() Ranks.OpenMenu() end)
end

