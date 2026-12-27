-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_computer_tool/shared.lua
AddCSLuaFile()

SWEP.PrintName = "OUTIL ORDINATEUR"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Instructions = "Clic G : Placer · Clic D : Angles XYZ · Molette : Pivoter · Alt : Axe X/Y/Z · R : Supprimer"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "revolver"

SWEP.Slot = 5
SWEP.SlotPos = 12
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.ComputerTool = ParadoxMRP.ComputerTool or {}

local Tool = ParadoxMRP.ComputerTool

Tool.CLASS = "mrp_computer"
Tool.MODEL = "models/marnal/equipements/veeds/computer/computer.mdl"
Tool.FALLBACK_MODEL = "models/props_lab/monitor02.mdl"
Tool.PRIVILEGE = (ParadoxMRP.Computer and ParadoxMRP.Computer.PRIVILEGE_MANAGE) or "paradoxmrp.computer_manage"

Tool.NET_ACTION = "ParadoxMRP:ComputerToolAction"
Tool.NET_RESULT = "ParadoxMRP:ComputerToolResult"
Tool.NET_INSPECT = "ParadoxMRP:ComputerToolInspect"

Tool.Action = {
SPAWN = 1,
UPDATE = 2,
DELETE = 3,
}
Tool.ActionBits = 3

Tool.Storage = {
NONE = 0,
SQL = 1,
PERMA = 2,
}
Tool.StorageBits = 2

Tool.Axis = {
YAW = 1,
PITCH = 2,
ROLL = 3,
}

Tool.AxisNames = {
[Tool.Axis.YAW] = "Y (Yaw)",
[Tool.Axis.PITCH] = "X (Pitch)",
[Tool.Axis.ROLL] = "Z (Roll)",
}

Tool.MAX_PLACE_DIST = 600
Tool.MAX_PLACE_DIST_SQR = Tool.MAX_PLACE_DIST * Tool.MAX_PLACE_DIST
Tool.MAX_EDIT_DIST = 750
Tool.MAX_EDIT_DIST_SQR = Tool.MAX_EDIT_DIST * Tool.MAX_EDIT_DIST
Tool.MAX_COORD = 16000
Tool.MAX_ANGLE = 3600
Tool.MAX_LABEL_LEN = 64
Tool.HEIGHT_MIN = -20
Tool.HEIGHT_MAX = 40
Tool.STEP_COARSE = 15
Tool.STEP_FINE = 5
Tool.STEP_MICRO = 1

function Tool.GetPrivilegeName()
local computer = ParadoxMRP and ParadoxMRP.Computer

return (computer and computer.PRIVILEGE_MANAGE) or Tool.PRIVILEGE
end

function Tool.CanManage(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

if CLIENT then
if ply ~= LocalPlayer() then return false end

local computer = ParadoxMRP and ParadoxMRP.Computer

if computer and isfunction(computer.CanManage) and istable(ParadoxMRP.Access) then
return computer.CanManage(ply) == true
end

local priv = Tool.GetPrivilegeName()

if istable(ParadoxMRP.Access) and isfunction(ParadoxMRP.Access.HasPrivilege) then
return ParadoxMRP.Access.HasPrivilege(ply, priv) == true
end

return CAMI ~= nil and isfunction(CAMI.PlayerHasAccess)
and (CAMI.PlayerHasAccess(ply, priv) == true
or CAMI.PlayerHasAccess(ply, "paradoxmrp.logistics_admin") == true)
end

if ply.IsFullyAuthenticated and not ply:IsFullyAuthenticated() then
return false
end

local computer = ParadoxMRP and ParadoxMRP.Computer
if not computer or not isfunction(computer.CanManage) then return false end

return computer.CanManage(ply) == true
end

function Tool.ResolveModel()
if not util or not isfunction(util.IsValidModel) or util.IsValidModel(Tool.MODEL) then
return Tool.MODEL
end

return Tool.FALLBACK_MODEL
end

function Tool.IsFiniteNumber(val)
return isnumber(val) and val == val and (val - val) == 0
end

function Tool.IsFiniteCoord(val)
return Tool.IsFiniteNumber(val) and math.abs(val) <= Tool.MAX_COORD
end

function Tool.IsFiniteAngle(val)
return Tool.IsFiniteNumber(val) and math.abs(val) <= Tool.MAX_ANGLE
end

function Tool.NormalizeAngle(val)
return (val + 180) % 360 - 180
end

function Tool.SanitizeLabel(value)
if not isstring(value) then return "" end

local cleaned = string.gsub(value, "[%c]", "")
cleaned = string.Trim(cleaned)

if #cleaned > Tool.MAX_LABEL_LEN then
cleaned = string.sub(cleaned, 1, Tool.MAX_LABEL_LEN)
end

return cleaned
end

function Tool.IsValidFaction(faction)
if not isstring(faction) then return false end
if faction == "" then return true end

return ParadoxMRP.GetFaction ~= nil and ParadoxMRP.GetFaction(faction) ~= nil
end

function SWEP:Initialize()
self:SetHoldType(self.HoldType)
end

