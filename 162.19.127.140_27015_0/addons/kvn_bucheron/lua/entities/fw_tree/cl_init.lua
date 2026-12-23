-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_tree/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.ViewRadius = 320
ENT.ViewHeight = 640

local LEAN = { 0, 1.2, 3.5 }
local SHADE = { 1, 0.94, 0.86 }
local UP = Vector(0, 0, 1)
local KERF = Color(38, 26, 18)
local KERF_EDGE = Color(214, 178, 128)

function ENT:VisualKey()
	local def = FW.SpeciesData(self:GetSpecies())

	return def and def.Model
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local stage = math.Clamp(self:GetStage(), 1, 3)
	local pos, base = self:GetPos(), self:GetAngles()
	local species = self:GetSpecies()
	local hit = self:GetLastHit()
	local def = FW.SpeciesData(species)

	if hit ~= self.FWSeenHit then

		if self.FWSeenHit ~= nil and hit > 0 then
			self.FWShakeAt = RealTime()

			if def then FW.Visual.Leaves(pos + Vector(0, 0, (def.Height or 420) * 0.6), species, 5, 60) end
		end

		self.FWSeenHit = hit
	end


	local back = self:GetBackCut()
	local wanted = LEAN[stage] * 0.4 + math.max(0, back - 0.55) / 0.45 * 2.2

	self.FWLean = Lerp(math.min(1, FrameTime() * 4), self.FWLean or wanted, wanted)

	local lean = self.FWLean
	local shake = self.FWShakeAt and RealTime() - self.FWShakeAt or 1

	if shake < 0.9 then lean = lean + math.sin(shake * 30) * math.exp(-shake * 5.5) * (0.8 + back * 0.8) end

	local fallYaw = self:GetNotchYaw()
	local angles = Angle(base.p, base.y, base.r)

	if math.abs(lean) > 0.001 and (self:GetNotchCut() > 0 or back > 0) then
		angles:RotateAroundAxis(UP:Cross(Angle(0, fallYaw, 0):Forward()), lean)
	end

	local variant = FW.TreeVariantMul(self:GetVariant())

	FW.Visual.Draw(visual, pos, angles, { shade = SHADE[stage], mul = variant })

	if not def then return end

	local notchCut = self:GetNotchCut()
	if notchCut <= 0 and back <= 0 then return end

	local bark = (def.BarkRadius or def.TrunkRadius * 0.72) * variant.x
	local spot = FW.Config.Harvest.SpotHeight


	if FW.Config.Felling.Simple then
		local _, frame = LocalToWorld(vector_origin, Angle(0, fallYaw + 180 - base.y, 0), vector_origin, angles)


		FW.Visual.Wound(LocalToWorld(Vector(0, 0, spot), angle_zero, pos, angles), frame, bark * 1.08, FW.FellProgress(self), species, self:EntIndex(), shake)


		local out = Angle(0, fallYaw + 180, 0):Forward()
		self.FWLitterMin = self:GetNWBool("FW.OnPlot", false) and pos.z + 0.4 or nil
		FW.Visual.Litter(self, 1, Vector(pos.x, pos.y, pos.z) + out * (bark + 13), fallYaw + 180, 0.75 + bark / 40, FW.FellProgress(self), species)

		return
	end


	local notch = FW.Visual.Shared("Notch")

	if not notch.emergency and notchCut > 0 then
		local radius = bark * 1.03 / 10
		local open = 0.35 + math.min(1, notchCut) * 1.15
		local at, facing = LocalToWorld(Vector(0, 0, spot - 2 - 7 * open), Angle(0, fallYaw - base.y, 0), pos, angles)

		FW.Visual.Draw(notch, at, facing, { mul = Vector(radius, radius, open), species = species })
	end

	if back <= 0 then return end



	local depth = math.min(1, back) * bark * 1.42
	local frame = Angle(0, fallYaw, 0)
	local origin = LocalToWorld(Vector(0, 0, spot + FW.Config.Felling.BackLift), angle_zero, pos, angles)
	local slices = 6

	render.SetColorMaterial()

	for k = 0, slices - 1 do
		local x0 = -bark * 1.02 + depth * k / slices
		local x1 = -bark * 1.02 + depth * (k + 1) / slices
		local mid = (x0 + x1) / 2
		local half = math.sqrt(math.max(0, bark * bark - mid * mid)) * 1.02

		render.DrawBox(origin, frame, Vector(x0, -half, -0.45), Vector(x1, half, 0.45), KERF)
	end

	local edge = -bark * 1.02 + depth
	local edgeHalf = math.sqrt(math.max(0, bark * bark - edge * edge)) * 1.01

	render.DrawBox(origin, frame, Vector(edge - 0.3, -edgeHalf, -0.5), Vector(edge, edgeHalf, 0.5), KERF_EDGE)
end

function ENT:DrawTranslucent()
end

