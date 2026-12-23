-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sawmill/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_blade"
ENT.PanelHeight = 78
ENT.ViewRadius = 130

local LOG_MUL = Vector(0.8, 0.8, 0.8)
local PLANK_MUL = Vector(0.9, 0.38, 0.55)

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local working = self:GetWorking()
	local base = self:GetPos()

	if working then base = base + Vector(0, 0, math.sin(RealTime() * 70) * 0.12) end

	FW.Visual.Draw(visual, base, self:GetAngles(), { spinning = working, level = FW.MachineLevel(self) })
	FW.Visual.DrawLevelKits(self, "Sawmill", base, self:GetAngles())

	if not working then return end


	local progress = self:GetProgress() or 0
	local travel = FW.Config.Bounds.Sawmill.y * 0.3

	local eased = progress < 0.1 and (progress / 0.1) ^ 2 * 0.05 or (progress > 0.9 and 1 - ((1 - progress) / 0.1) ^ 2 * 0.05 or 0.05 + (progress - 0.1) / 0.8 * 0.9)
	local along = -travel + eased * travel * 2
	local turned = self:GetAngles()
	local species = self:GetNWString("FW.Species", "")
	if species == "" then species = nil end
	base = self:GetPos()

	if along < 0 then
		local cutting = along > -24
		local shiver = cutting and math.sin(RealTime() * 90) * 0.15 or 0
		local pos, angles = LocalToWorld(Vector(4 + shiver, along, 39.2 + math.abs(shiver)), Angle(0, 90, 0), base, turned)

		FW.Visual.Draw(FW.Visual.Shared("Log"), pos, angles, { mul = LOG_MUL, species = species })
	else
		local split = math.min(1, along / travel)

		for side = -1, 1, 2 do
			local pos, angles = LocalToWorld(Vector(4 + side * split * 3.5, along, 37.5), Angle(0, 90, 0), base, turned)

			FW.Visual.Draw(FW.Visual.Shared("PlankBundle"), pos, angles, { mul = PLANK_MUL, species = species })
		end
	end
end

function ENT:PanelContent()
	return FW.L("ent_sawmill"), { self:StatusLine("sawing", "panel_sawmill_hint") }, self:GetProgress()
end


function ENT:UpdateLoop(working)
	if working and not self.FWLoop then
		local path = FW.Sound("MachineLoop")
		if not path then return end

		self.FWLoop = CreateSound(self, path)
		self.FWLoop:SetSoundLevel(70)
		self.FWLoop:PlayEx(0.65, 120)
	elseif not working and self.FWLoop then
		self.FWLoop:Stop()
		self.FWLoop = nil
	end
end

function ENT:Think()
	local working = not self:IsDormant() and self:GetWorking()

	self:UpdateLoop(working)


	if working and EyePos():DistToSqr(self:GetPos()) < 1200 * 1200 then
		local species = self:GetNWString("FW.Species", "")
		local blade = self:LocalToWorld(Vector(4, 2, 44))

		self.FWDustAt = self.FWDustAt or 0

		if CurTime() >= self.FWDustAt then
			self.FWDustAt = CurTime() + 0.4
			FW.Visual.Dust(self:LocalToWorld(Vector(4, 0, 40)), 2, 5, { 225, 195, 145 })
		end

		if FW.Visual.Chips then FW.Visual.Chips(blade, self:GetForward() * 0.4 + self:GetRight() * 0.6, 3, 1.5, 0.75, species ~= "" and species or nil) end
	end

	self:SetNextClientThink(CurTime() + (working and 0.08 or 0.4))

	return true
end

function ENT:NotifyShouldTransmit(visible)
	if not visible then self:UpdateLoop(false) end
end

function ENT:RemovedClient()
	self:UpdateLoop(false)

end

