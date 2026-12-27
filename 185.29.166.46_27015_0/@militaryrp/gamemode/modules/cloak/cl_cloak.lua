-- oink.industries
-- lua source: @militaryrp/gamemode/modules/cloak/cl_cloak.lua
local Cloak = ParadoxMRP.Cloak
local HiddenAction = Cloak.HiddenAction
local UI = Paradox.UI

local HUD_HOOK = "ParadoxMRP:CloakHUD"
local localCloaked = false
local hiddenUserIDs = {}
local hudAttached = false

function Cloak.IsLocalActive()
return localCloaked
end

function Cloak.IsHiddenUserID(uid)
return uid ~= nil and hiddenUserIDs[uid] == true
end

local function onHUDPaint()
if not localCloaked then return end

if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive() then return end

if ParadoxMRP.StaffMode and ParadoxMRP.StaffMode.IsLocalActive
and ParadoxMRP.StaffMode.IsLocalActive() then
return
end

local ply = LocalPlayer()

if not IsValid(ply) then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local hud = ParadoxMRP.HUD
local S = UI.Scale
local width = S(32) + hud._cl.indicatorWidth("INVISIBLE", "action")
local x = math.floor((ScrW() - width) * 0.5)
local cy = ScrH() - S(116)

hud._cl.drawIconGlyphShadow("eye_off", x, cy - S(12), S(24), hud.Colors.text)
hud._cl.drawIndicatorText("INVISIBLE", "action", x + S(32), cy, hud.Colors.warning)
end

local function setHUDAttached(attach)
if attach and not hudAttached then
hudAttached = true
hook.Add("HUDPaint", HUD_HOOK, onHUDPaint)
elseif not attach and hudAttached then
hudAttached = false
hook.Remove("HUDPaint", HUD_HOOK)
end
end

net.Receive(Cloak.NET_STATE, function()
localCloaked = net.ReadBool()
setHUDAttached(localCloaked)
end)

net.Receive(Cloak.NET_HIDDEN, function()
local action = net.ReadUInt(Cloak.HiddenActionBits)

if action == HiddenAction.SNAPSHOT then
hiddenUserIDs = {}
local count = net.ReadUInt(8)

for _ = 1, count do
hiddenUserIDs[net.ReadUInt(16)] = true
end

return
end

local uid = net.ReadUInt(16)

if action == HiddenAction.ADD then
hiddenUserIDs[uid] = true
elseif action == HiddenAction.REMOVE then
hiddenUserIDs[uid] = nil
end
end)

hook.Add("PrePlayerDraw", "ParadoxMRP:CloakHidePlayer", function(ply)
if ply == LocalPlayer() then return end

if hiddenUserIDs[ply:UserID()] or (ply:GetNoDraw() and Cloak.IsHidden(ply)) then
return true
end
end, HOOK_HIGH)

