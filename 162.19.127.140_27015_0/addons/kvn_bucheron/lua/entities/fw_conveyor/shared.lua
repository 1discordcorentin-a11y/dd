-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_conveyor/shared.lua






local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_conveyor")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Conveyor"

ENT.Front = 56
ENT.DeckHeight = 30

function ENT:SetupFWData()
	self:NetworkVar("Bool", 0, "Powered")
	self:NetworkVar("Bool", 1, "Working")
	self:NetworkVar("Bool", 2, "Premium")
	self:NetworkVar("Bool", 3, "Wrong")
	self:NetworkVar("Entity", 1, "PowerSource")
	self:NetworkVar("Entity", 2, "Target")
	self:NetworkVar("String", 0, "Load")
	self:NetworkVar("Int", 0, "MoveSerial")
	self:NetworkVar("Float", 0, "MoveAt")
	self:NetworkVar("Int", 1, "AddSerial")
	self:NetworkVar("Float", 1, "AddAt")
	self:NetworkVar("Vector", 0, "AddFrom")
	self:NetworkVar("Bool", 4, "AddByHand")
	self:NetworkVar("Bool", 5, "AddFromBelt")
end


function ENT:SlotX(index)
	return self.Front - 10 - (index - 1) * FW.Config.Conveyor.Spacing
end

function ENT:BackPoint()
	return self:LocalToWorld(Vector(-self.Front, 0, self.DeckHeight))
end

function ENT:FrontPoint()
	return self:LocalToWorld(Vector(self.Front, 0, self.DeckHeight))
end

