-- oink.industries
-- lua source: @militaryrp/gamemode/modules/properties/sh_breach.lua
ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.DoorProtection = ParadoxMRP.DoorProtection or {}

local DP = ParadoxMRP.DoorProtection

DP.NET_SYNC = "ParadoxMRP:DoorProtectionSync"
DP.NET_SET = "ParadoxMRP:DoorProtectionSet"

DP.ACTION_BITS = 3
DP.MAX_MANAGE_DIST_SQR = 500 * 500

DP.Action = {
SetDoor = 0,
ClearDoor = 1,
SetProperty = 2,
ClearProperty = 3,
SetDoorByID = 4,
ClearDoorByID = 5,
SetPropertyByID = 6,
ClearPropertyByID = 7,
}

DP.State = {
Default = 0,
Breachable = 1,
Reinforced = 2,
}

DP.Overrides = DP.Overrides or {}

local DOOR_CLASSES = {
prop_door_rotating = true,
func_door_rotating = true,
func_door = true,
}

function DP.CanManage(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

local access = ParadoxMRP.Access

if access and access.HasPrivilege then
return access.HasPrivilege(ply, "paradox:properties") == true
end

return Paragon ~= nil and Paragon.Can ~= nil and Paragon.Can(ply, "cami:paradox:properties") == true
end

function DP.IsDoorEntity(ent)
if not IsValid(ent) then return false end

if not DOOR_CLASSES[ent:GetClass()] then return false end

return ent:MapCreationID() >= 0
end

function DP.GetOverride(door)
if not IsValid(door) then return nil end

local mapID = door:MapCreationID()

if mapID < 0 then return nil end

return DP.Overrides[mapID]
end

function DP.IsJobProperty(def)
return istable(def) and istable(def.jobs) and #def.jobs > 0
end

function DP.GetDoorEffectiveState(mapID, isJobDoor)
local override = DP.Overrides[mapID]

if override == true then
return true, "reinforced"
elseif override == false then
return false, "breachable"
end

local protected = isJobDoor == true

return protected, protected and "default_reinforced" or "default_breachable"
end

function DP.IsProtected(door, lockedOverride)
if not IsValid(door) then return false end

local mapID = door:MapCreationID()

if mapID >= 0 and DP.Overrides[mapID] ~= nil then
return DP.Overrides[mapID] == true
end

local properties = Paradox.Properties
local def = properties and properties.Get and properties.Get(door) or nil

if not DP.IsJobProperty(def) then return false end

if SERVER then
return door:GetInternalVariable("m_bLocked") == true
end

return lockedOverride == true
end

function DP.IsDoorProtectedForToggle(door)
local override = DP.GetOverride(door)

if override ~= nil then
return override == true
end

local properties = Paradox.Properties
local def = properties and properties.Get and properties.Get(door) or nil

return DP.IsJobProperty(def)
end

function DP.GetPropertyProtectionStats(def)
if not istable(def) or not istable(def.doors) or #def.doors == 0 then
return 0, 0
end

local isJobDoor = DP.IsJobProperty(def)
local totalCount = #def.doors
local protectedCount = 0

for i = 1, totalCount do
local protected = DP.GetDoorEffectiveState(def.doors[i], isJobDoor)

if protected then
protectedCount = protectedCount + 1
end
end

return protectedCount, totalCount
end

function DP.IsPropertyProtected(def)
local protectedCount, totalCount = DP.GetPropertyProtectionStats(def)

return totalCount > 0 and protectedCount == totalCount
end

