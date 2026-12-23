-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_machine_base/shared.lua




local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_base")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.BLOCK_NONE = 0
ENT.BLOCK_FUEL = 1
ENT.BLOCK_POWER = 2

function ENT:SetupFWData()
	self:NetworkVar("Bool", 0, "Working")
	self:NetworkVar("Bool", 1, "Powered")
	self:NetworkVar("Float", 0, "StartTime")
	self:NetworkVar("Float", 1, "EndTime")
	self:NetworkVar("Int", 0, "QueueCount")
	self:NetworkVar("Int", 1, "Blocked")
	self:NetworkVar("Entity", 1, "PowerSource")
end

function ENT:GetProgress()
	if not self:GetWorking() then return end

	local from, to = self:GetStartTime(), self:GetEndTime()

	return math.Clamp((CurTime() - from) / math.max(0.01, to - from), 0, 1)
end

