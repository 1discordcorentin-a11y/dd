-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_base/cl_init.lua
include("shared.lua")

local FW = ForestWorks






ENT.ViewRadius = 110
ENT.ViewHeight = 90
ENT.PanelHeight = 62

function ENT:Initialize()
	self:ApplyRenderBounds()
end

function ENT:ApplyRenderBounds()
	local radius = self.ViewRadius
	self:SetRenderBounds(Vector(-radius, -radius, -30), Vector(radius, radius, self.ViewHeight))
end

function ENT:VisualKey()
	return self.ModelKey
end

function ENT:GetVisual()
	local key = self:VisualKey()
	if not key then return end

	local visual = self.FWVisual

	if not visual or not FW.Visual.IsValid(visual, key) then
		FW.Visual.Dispose(visual)
		visual = FW.Visual.Create(key)
		self.FWVisual = visual
		self:ApplyRenderBounds()
	end

	return visual
end


function ENT:HaloEntities()
	return self.FWVisual and FW.Visual.Entities(self.FWVisual) or nil
end

function ENT:Draw()
	local visual = self:GetVisual()
	if visual then FW.Visual.Draw(visual, self:GetPos(), self:GetAngles()) end
end


function ENT:PanelContent()
end

function ENT:DrawTranslucent()

	if FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen() then return end


	if FW.HUD and FW.HUD.Focus then
		local focus, distance = FW.HUD.Focus()
		if focus == self and distance <= FW.Config.Harvest.InfoDistance then return end
	end

	local limit = FW.Config.UI.PanelDistance
	local distance = EyePos():DistToSqr(self:GetPos())
	if distance > limit * limit then return end


	local now = RealTime()

	if (self.FWPanelAt or 0) <= now then
		self.FWPanelAt = now + 0.1
		self.FWPanelTitle, self.FWPanelLines, self.FWPanelProgress = self:PanelContent()
	end

	if not self.FWPanelTitle then return end

	FW.UI.Panel3D(self:GetPos() + Vector(0, 0, self.PanelHeight), self.FWPanelTitle, self.FWPanelLines, self.FWPanelProgress, math.sqrt(distance) / limit, self.PanelIcon)
end

function ENT:OnRemove()
	FW.Visual.Dispose(self.FWVisual)
	self.FWVisual = nil
	self:RemovedClient()
end

function ENT:RemovedClient()
end

