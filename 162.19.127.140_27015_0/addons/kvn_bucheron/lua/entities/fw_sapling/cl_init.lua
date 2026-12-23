-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sapling/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.ViewRadius = 260
ENT.ViewHeight = 340
ENT.PanelIcon = "ui_leaf"
ENT.PanelHeight = 64


function ENT:GrowthStage()
	local stages = math.max(1, FW.Config.Planting.Stages)

	return math.min(stages, math.floor(self:GetGrowthPercent() / 100 * stages) + 1), stages
end

function ENT:VisualKey()
	local stage = self:GrowthStage()
	local def = FW.SpeciesData(self:GetSpecies())

	if stage <= 1 or not def then return "Sapling" end

	return def.Model
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local stage, stages = self:GrowthStage()
	local size = Lerp(math.min(1, self:GetGrowthPercent() * stages / 100), 0.6, 1.2)

	if stage > 1 then size = Lerp((stage - 2) / math.max(1, stages - 2), 0.12, 0.45) end


	self.FWBorn = self.FWBorn or RealTime()

	local born = math.Clamp((RealTime() - self.FWBorn) / 0.7, 0, 1)
	local pop = born < 1 and (1 - (1 - born) ^ 3) * (1 + math.sin(born * math.pi) * 0.2) or 1

	self.FWSize = Lerp(math.min(1, FrameTime() * 2), self.FWSize or size, size)

	local time = RealTime() + self:EntIndex()
	local base = self:GetAngles()
	local sway = Angle(base.p + math.sin(time * 1.1) * 1.8, base.y, base.r + math.sin(time * 0.8) * 2.2)

	FW.Visual.Draw(visual, self:GetPos(), sway, { mul = self.FWSize * pop })
end

function ENT:PanelContent()

	if EyePos():DistToSqr(self:GetPos()) > 180 * 180 then return end

	local percent = self:GetGrowthPercent()

	return FW.L("hud_sapling", FW.SpeciesName(self:GetSpecies()), percent), nil, percent / 100
end

