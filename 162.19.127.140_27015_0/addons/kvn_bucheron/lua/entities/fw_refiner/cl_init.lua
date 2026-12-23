-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_refiner/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_star"
ENT.PanelHeight = 66
ENT.ViewRadius = 80

local PLANK_MUL = Vector(0.55, 0.42, 0.3)
local PACK_MUL = Vector(0.62, 0.5, 0.5)

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local working = self:GetWorking()
	FW.Visual.Draw(visual, self:GetPos(), self:GetAngles(), { spinning = working, level = FW.MachineLevel(self) })
	FW.Visual.DrawLevelKits(self, "Refiner", self:GetPos(), self:GetAngles())

	if not working then return end

	if not self.FWLoadVisual or not FW.Visual.IsValid(self.FWLoadVisual, "PlankBundle") then
		FW.Visual.Dispose(self.FWLoadVisual)
		self.FWLoadVisual = FW.Visual.Create("PlankBundle")
	end


	local progress = self:GetProgress() or 0
	local eased = progress * progress * (3 - 2 * progress)
	local along = -40 + (progress * 0.6 + eased * 0.4) * 80

	local underHead = math.abs(along) < 12
	local bob = underHead and 0 or math.abs(math.sin(along * 0.4)) * 0.25
	local pos, angles = LocalToWorld(Vector(0, along, 27.6 + bob), Angle(0, 90, 0), self:GetPos(), self:GetAngles())


	local shown = along < 0 and self.FWLoadVisual or FW.Visual.Shared("PlankRefined")

	local species = self:GetNWString("FW.Species", "")


	local squeeze = math.Clamp((along + 40) / 30, 0, 1)
	local mul = along < 0 and LerpVector(squeeze, PACK_MUL, PLANK_MUL) or PLANK_MUL

	FW.Visual.Draw(shown, pos, angles, { mul = mul, shade = along < 0 and 0.85 or 1, species = species ~= "" and species or nil })
end

function ENT:PanelContent()
	return FW.L("ent_refiner"), { self:StatusLine("refining", "panel_refiner_hint") }, self:GetProgress()
end

function ENT:UpdateLoop(working)
	if working and not self.FWLoop then
		local path = FW.Sound("RefinerLoop")
		if not path then return end

		self.FWLoop = CreateSound(self, path)
		self.FWLoop:SetSoundLevel(66)
		self.FWLoop:PlayEx(0.4, 110)
	elseif not working and self.FWLoop then
		self.FWLoop:Stop()
		self.FWLoop = nil
	end
end

function ENT:Think()
	local working = not self:IsDormant() and self:GetWorking()

	self:UpdateLoop(working)


	if working and EyePos():DistToSqr(self:GetPos()) < 1200 * 1200 then
		local along = -40 + (self:GetProgress() or 0) * 80
		local species = self:GetNWString("FW.Species", "")

		self.FWDustAt = self.FWDustAt or 0

		if CurTime() >= self.FWDustAt then
			self.FWDustAt = CurTime() + 0.4
			FW.Visual.Dust(self:LocalToWorld(Vector(0, 0, 36)), 2, 4, { 235, 210, 165 })
		end

		if math.abs(along) < 18 and FW.Visual.Chips then
			FW.Visual.Chips(self:LocalToWorld(Vector(-8, 0, 40)), -self:GetForward(), 2, 2, 0.55, species ~= "" and species or nil)
		end
	end

	self:SetNextClientThink(CurTime() + (working and 0.1 or 0.4))

	return true
end

function ENT:NotifyShouldTransmit(visible)
	if not visible then self:UpdateLoop(false) end
end

function ENT:RemovedClient()
	self:UpdateLoop(false)

	FW.Visual.Dispose(self.FWLoadVisual)
	self.FWLoadVisual = nil
end

