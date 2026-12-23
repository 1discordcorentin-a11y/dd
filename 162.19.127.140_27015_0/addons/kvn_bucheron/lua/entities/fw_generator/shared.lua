-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_generator/shared.lua





local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_generator")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Generator"





ENT.ScreenPos = Vector(17.4, 0, 57.2)
ENT.ScreenAngle = Angle(0, 90, 60)
ENT.ScreenSize = { 19, 11.5 }
ENT.Socket = Vector(-21, 24, 14)

function ENT:SetupFWData()
	self:NetworkVar("Bool", 0, "On")
	self:NetworkVar("Float", 0, "Fuel")
	self:NetworkVar("Int", 0, "Links")
	self:NetworkVar("Int", 1, "Busy")
end

function ENT:IsRunning()
	return self:GetOn() and self:GetFuel() > 0
end

