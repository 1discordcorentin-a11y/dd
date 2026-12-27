-- oink.industries
-- lua source: @militaryrp/gamemode/modules/properties/cl_breach.lua
local DP = ParadoxMRP.DoorProtection
local Action = DP.Action

local CLIENT_COOLDOWN = 0.35
local nextRequestAt = 0

local function getProperty(door)
local properties = Paradox.Properties

if not properties or not properties.Get then return nil end

return properties.Get(door)
end

local function canReachDoor(ply, door)
local eye = ply:EyePos()

return eye:DistToSqr(door:NearestPoint(eye)) <= DP.MAX_MANAGE_DIST_SQR
end

net.Receive(DP.NET_SYNC, function()
local isFull = net.ReadBool()
local count = net.ReadUInt(16)

if isFull then
local overrides = {}

for _ = 1, count do
local mapID = net.ReadUInt(32)
overrides[mapID] = net.ReadBool()
end

DP.Overrides = overrides
else
for _ = 1, count do
local mapID = net.ReadUInt(32)
local hasOverride = net.ReadBool()

if hasOverride then
DP.Overrides[mapID] = net.ReadBool()
else
DP.Overrides[mapID] = nil
end
end
end

hook.Run("ParadoxMRP:DoorProtectionChanged")
end)

function DP.Request(action, door, reinforced)
if not DP.IsDoorEntity(door) then return false end

local ply = LocalPlayer()

if not DP.CanManage(ply) or not canReachDoor(ply, door) then return false end

local now = CurTime()

if now < nextRequestAt then return false end

nextRequestAt = now + CLIENT_COOLDOWN

net.Start(DP.NET_SET)
net.WriteUInt(action, DP.ACTION_BITS)
net.WriteEntity(door)
net.WriteBool(reinforced == true)
net.SendToServer()

return true
end

function DP.RequestByID(action, targetID, reinforced)
if not isnumber(targetID) or targetID <= 0 or targetID % 1 ~= 0 then return false end

if not DP.CanManage(LocalPlayer()) then return false end

local now = CurTime()

if now < nextRequestAt then return false end

nextRequestAt = now + CLIENT_COOLDOWN

net.Start(DP.NET_SET)
net.WriteUInt(action, DP.ACTION_BITS)
net.WriteUInt(targetID, 32)
net.WriteBool(reinforced == true)
net.SendToServer()

return true
end

properties.Add("paradox_mrp_door_reinforce", {
MenuLabel = "Anti-forçage TFA : Activer (cette porte)",
MenuIcon = "icon16/shield.png",
Order = 901,
Filter = function(_, ent, ply)
return DP.CanManage(ply) and DP.IsDoorEntity(ent) and canReachDoor(ply, ent)
end,
MenuOpen = function(_, option, ent)
local protected = DP.IsDoorProtectedForToggle(ent)
option:SetText(protected and "Anti-forçage TFA : Autoriser forçage (cette porte)"
or "Anti-forçage TFA : Activer (cette porte)")
option:SetImage(protected and "icon16/shield_delete.png" or "icon16/shield_add.png")
end,
Action = function(_, ent)
local protected = DP.IsDoorProtectedForToggle(ent)
DP.Request(Action.SetDoor, ent, not protected)
end,
})

properties.Add("paradox_mrp_door_prop_reinforce", {
MenuLabel = "Anti-forçage TFA : Protéger toute la propriété",
MenuIcon = "icon16/shield.png",
Order = 902,
Filter = function(_, ent, ply)
return DP.CanManage(ply) and DP.IsDoorEntity(ent) and getProperty(ent) ~= nil and canReachDoor(ply, ent)
end,
MenuOpen = function(_, option, ent)
local def = getProperty(ent)
local protected = DP.IsPropertyProtected(def)
option:SetText(protected and "Anti-forçage TFA : Autoriser forçage (propriété)"
or "Anti-forçage TFA : Protéger toute la propriété")
option:SetImage(protected and "icon16/shield_delete.png" or "icon16/shield_add.png")
end,
Action = function(_, ent)
local def = getProperty(ent)

if not def then return end

local protected = DP.IsPropertyProtected(def)
DP.Request(Action.SetProperty, ent, not protected)
end,
})

properties.Add("paradox_mrp_door_reset", {
MenuLabel = "Anti-forçage TFA : Réinitialiser (défaut)",
MenuIcon = "icon16/arrow_undo.png",
Order = 903,
Filter = function(_, ent, ply)
return DP.CanManage(ply) and DP.IsDoorEntity(ent) and DP.GetOverride(ent) ~= nil and canReachDoor(ply, ent)
end,
Action = function(_, ent)
DP.Request(Action.ClearDoor, ent, false)
end,
})

properties.Add("paradox_mrp_door_admin", {
MenuLabel = "Gestionnaire des portes (Admin)",
MenuIcon = "icon16/door_open.png",
Order = 904,
Filter = function(_, ent, ply)
return DP.CanManage(ply) and DP.IsDoorEntity(ent)
end,
Action = function(_, ent)
local admin = ParadoxMRP.DoorAdmin

if not admin or not admin.Open then return end

local def = getProperty(ent)
admin.Open(def and def.id or nil, ent:MapCreationID())
end,
})

