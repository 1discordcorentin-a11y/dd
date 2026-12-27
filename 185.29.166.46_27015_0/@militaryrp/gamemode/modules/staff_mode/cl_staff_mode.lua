-- oink.industries
-- lua source: @militaryrp/gamemode/modules/staff_mode/cl_staff_mode.lua
local StaffMode = ParadoxMRP.StaffMode
local ConfirmAction = StaffMode.ConfirmAction
local RosterAction = StaffMode.RosterAction
local CriticalFlag = StaffMode.CriticalFlag
local UI = Paradox.UI

local HUD_HOOK = "ParadoxMRP:StaffModeHUD"
local OVERHEAD_Z_OFFSET = 14

local vecHeadOffset = Vector(0, 0, OVERHEAD_Z_OFFSET)
local scratchPos = Vector(0, 0, 0)

local CRITICAL_DESCRIPTIONS = {
{CriticalFlag.DEAD, "• Mort (hors de combat)"},
{CriticalFlag.ARREST, "• Arrêt cardio-respiratoire (coma médical)"},
{CriticalFlag.WOUNDED, "• Blessé à terre"},
{CriticalFlag.CUFFED, "• Menotté / attaché"},
{CriticalFlag.JAILED, "• Incarcéré en cellule"},
{CriticalFlag.KNOCKED, "• Assommé / inconscient"},
}

local localActive = false
local localCriticalPurged = false
local roster = {}
local activeConfirmWindow = nil

function StaffMode.IsLocalActive()
return localActive
end

function StaffMode.IsCriticalPurged()
return localCriticalPurged
end

function StaffMode.IsActive(ply)
if ply == nil or ply == LocalPlayer() then
return localActive
end

return localActive and IsValid(ply) and ply:IsPlayer() and roster[ply:UserID()] ~= nil
end

function StaffMode.IsInRoster(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

if ply == LocalPlayer() then
return localActive
end

return localActive and roster[ply:UserID()] ~= nil
end

local function isOverlayBlockingHUD()
local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if charUI and IsValid(charUI.overlay) then return true end

local board = ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl

if board and IsValid(board.rootOverlay) then return true end

return false
end

local function drawSelfBadge(cl, colors, S)
local cy = cl.indicatorTop()
local y, size = cy - S(12), S(24)

cl.drawIndicatorTitle("regiment", "MODE STAFF", cy, colors.warning)
cl.drawIconGlyphShadow("eye_off", S(197), y, size, colors.text)
cl.drawIndicatorText("Invisible", "body", S(227), cy, colors.text)
cl.drawIconGlyphShadow("shield", S(311), y, size, colors.text)
cl.drawIndicatorText("Immortel", "body", S(341), cy, colors.text)
end

local function drawOverheadBadges(spectate, myUid)
local sw, sh = ScrW(), ScrH()
local origin = EyePos()

for uid, entry in pairs(roster) do
if uid ~= myUid then
local target = Player(uid)
local worldPos = entry.pos

if IsValid(target) and not target:IsDormant() then
scratchPos:Set(target:EyePos())
scratchPos:Add(vecHeadOffset)
worldPos = scratchPos
end

if worldPos then
local scr = worldPos:ToScreen()

if scr.visible and scr.x >= -120 and scr.x <= sw + 120
and scr.y >= -60 and scr.y <= sh + 60 then
spectate.DrawStaffPeer(entry, entry.nick, scr.x, scr.y, origin:DistToSqr(worldPos))
end
end
end
end
end

local function onHUDPaint()
if not localActive then return end

local ply = LocalPlayer()

if not IsValid(ply) then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

if isOverlayBlockingHUD() then return end

local hud = ParadoxMRP.HUD
local spectate = ParadoxMRP.Spectate
if spectate and spectate.IsActive() then return end

drawSelfBadge(hud._cl, hud.Colors, UI.Scale)
if spectate and spectate.DrawStaffMarkers and spectate.DrawStaffMarkers(ply) then return end

if next(roster) and spectate and spectate.DrawStaffPeer then
drawOverheadBadges(spectate, ply:UserID())
end
end

local function upsertRosterEntry(uid, nick, pos)
local cleanNick = isstring(nick) and nick ~= "" and nick or ("#" .. uid)
roster[uid] = {
uid = uid,
nick = cleanNick,
pos = pos,
}
end

net.Receive(StaffMode.NET_SELF, function()
localActive = net.ReadBool()
localCriticalPurged = net.ReadBool()
if localActive then
hook.Add("HUDPaint", HUD_HOOK, onHUDPaint, HOOK_LOW)
else
roster = {}
local spectate = ParadoxMRP.Spectate
if spectate and spectate.ClearStaffMarkers then spectate.ClearStaffMarkers() end
hook.Remove("HUDPaint", HUD_HOOK)
end
end)

net.Receive(StaffMode.NET_ROSTER, function()

if not localActive then return end
local action = net.ReadUInt(StaffMode.RosterActionBits)

if action == RosterAction.CLEAR then
roster = {}

return
end

if action == RosterAction.SNAPSHOT then
roster = {}
local count = net.ReadUInt(8)

for _ = 1, count do
local uid = net.ReadUInt(16)
local nick = net.ReadString()
local pos = net.ReadVector()
upsertRosterEntry(uid, nick, pos)
end

return
end

if action == RosterAction.ADD then
local uid = net.ReadUInt(16)
local nick = net.ReadString()
local pos = net.ReadVector()
upsertRosterEntry(uid, nick, pos)

return
end

if action == RosterAction.REMOVE then
local uid = net.ReadUInt(16)
roster[uid] = nil

return
end

if action == RosterAction.POSITIONS then
local count = net.ReadUInt(8)

for _ = 1, count do
local uid = net.ReadUInt(16)
local pos = net.ReadVector()
local entry = roster[uid]

if entry then
entry.pos = pos
end
end
end
end)

local function sendConfirmResponse(confirmed, tok1, tok2)
net.Start(StaffMode.NET_CONFIRM)
net.WriteUInt(confirmed and ConfirmAction.CONFIRM or ConfirmAction.CANCEL, StaffMode.ConfirmActionBits)

if confirmed then
net.WriteUInt(tok1, 32)
net.WriteUInt(tok2, 32)
end

net.SendToServer()
end

local function buildCriticalMessage(flags, timeout)
local lines = {}

for i = 1, #CRITICAL_DESCRIPTIONS do
local entry = CRITICAL_DESCRIPTIONS[i]

if bit.band(flags, entry[1]) ~= 0 then
lines[#lines + 1] = entry[2]
end
end

local listText = #lines > 0 and table.concat(lines, "\n") or "• État RP critique actif"

return "États RP critiques détectés :\n"
.. listText
.. "\n\nPasser en mode staff retirera définitivement ces états "
.. "(menottes, prison, arrêt cardiaque, mort…) SANS retour arrière possible à la sortie."
.. "\n\nExpiration automatique dans " .. timeout .. " s."
end

net.Receive(StaffMode.NET_CONFIRM, function()
local action = net.ReadUInt(StaffMode.ConfirmActionBits)

if action ~= ConfirmAction.REQUEST then return end

local tok1 = net.ReadUInt(32)
local tok2 = net.ReadUInt(32)
local flags = net.ReadUInt(StaffMode.CriticalFlagBits)
local timeout = math.max(1, net.ReadUInt(6))

if IsValid(activeConfirmWindow) then
activeConfirmWindow._mrpSuperseded = true
activeConfirmWindow:Close()
activeConfirmWindow = nil
end

local responded = false
local message = buildCriticalMessage(flags, timeout)
local win = UI.Confirm(
"Mode Staff — État RP critique",
message,
"Activer le mode staff",
function()
if responded then return end

responded = true
sendConfirmResponse(true, tok1, tok2)
end,
true
)

activeConfirmWindow = win

local origRemove = win.OnRemove
win.OnRemove = function(self)
if activeConfirmWindow == self then
activeConfirmWindow = nil
end

local superseded = self._mrpSuperseded == true


if not responded and not superseded then
timer.Simple(0, function()
if responded then return end

responded = true
sendConfirmResponse(false)
end)
end

if origRemove then
origRemove(self)
end
end

timer.Simple(timeout, function()
if IsValid(win) and activeConfirmWindow == win then
win:Close()
end
end)
end)

hook.Add("DrawPhysgunBeam", "ParadoxMRP:StaffHideBeam", function(ply)
if not IsValid(ply) then return end

local cloak = ParadoxMRP.Cloak
local isCloaked = cloak and isfunction(cloak.IsHidden) and cloak.IsHidden(ply)
local isStaff = StaffMode.IsActive(ply)

if not isCloaked and not isStaff then return end

if not localActive or not StaffMode.CanAccess(LocalPlayer()) then
return false
end
end)

