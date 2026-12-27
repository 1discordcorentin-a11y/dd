-- oink.industries
-- lua source: @militaryrp/gamemode/modules/staff_mode/sh_staff_mode.lua
ParadoxMRP.StaffMode = ParadoxMRP.StaffMode or {}

local StaffMode = ParadoxMRP.StaffMode

StaffMode.PRIVILEGE = "paradoxmrp.staff_mode"

StaffMode.NET_CONFIRM = "ParadoxMRP:StaffConfirm"
StaffMode.ConfirmActionBits = 2
StaffMode.ConfirmAction = {
REQUEST = 1,
CONFIRM = 2,
CANCEL = 3,
}

StaffMode.NET_ROSTER = "ParadoxMRP:StaffRoster"
StaffMode.RosterActionBits = 3
StaffMode.RosterAction = {
SNAPSHOT = 1,
ADD = 2,
REMOVE = 3,
CLEAR = 4,
POSITIONS = 5,
}

StaffMode.NET_SELF = "ParadoxMRP:StaffSelf"

StaffMode.CriticalFlagBits = 7
StaffMode.CriticalFlag = {
DEAD = 1,
ARREST = 2,
WOUNDED = 4,
CUFFED = 8,
JAILED = 16,
KNOCKED = 32,
}

StaffMode.TOOLS = {"weapon_physgun", "gmod_tool"}
StaffMode.ALLOWED_WEAPONS = {
weapon_physgun = true,
gmod_tool = true,
}

function StaffMode.CanAccess(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

local access = ParadoxMRP.Access

if access and isfunction(access.HasPrivilege) then
return access.HasPrivilege(ply, StaffMode.PRIVILEGE) == true
end

return false
end

if not isfunction(StaffMode.IsActive) then
function StaffMode.IsActive()
return false
end
end

if not isfunction(StaffMode.IsInRoster) then
function StaffMode.IsInRoster()
return false
end
end

