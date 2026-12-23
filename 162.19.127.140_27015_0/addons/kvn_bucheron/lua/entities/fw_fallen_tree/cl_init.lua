-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_fallen_tree/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.ViewRadius = 620
ENT.ViewHeight = 640

local UP = Vector(0, 0, 1)

function ENT:VisualKey()
	return "Log"
end

local function smooth(x)
	x = math.Clamp(x, 0, 1)

	return x * x * (3 - 2 * x)
end


local function fallAmount(t, impact)
	local crack = impact * 0.3

	if t < crack then return 0.06 * smooth(t / crack) + math.sin(t * 90) * 0.004 * (t / crack) end
	if t < impact then return 0.06 + 0.94 * ((t - crack) / (impact - crack)) ^ 2.4 end

	local rebound = (t - impact) / math.max(0.01, 1 - impact)

	return 1 - math.abs(math.sin(rebound * math.pi * 2)) * (1 - rebound) * 0.03
end

function ENT:StumpScale()
	local def = FW.SpeciesData(self:GetSpecies())
	local radius = def and (def.BarkRadius or def.TrunkRadius * 0.8) or 12

	return radius / 16, math.Clamp(radius / 16, 0.6, 1) * 0.8
end

function ENT:DrawStump()
	local stump = FW.Visual.Shared("Stump")
	if stump.emergency then return end

	local wide, tall = self:StumpScale()


	FW.Visual.Draw(stump, self:GetBasePos(), Angle(0, self:GetAngles().y, 0), { mul = Vector(wide, wide, tall), species = self:GetSpecies() })
end


function ENT:DrawFalling()
	local def = FW.SpeciesData(self:GetSpecies())
	if not def then return end

	local visual = self.FWTreeVisual

	if not visual or not FW.Visual.IsValid(visual, def.Model) then
		FW.Visual.Dispose(visual)
		visual = FW.Visual.Create(def.Model)
		self.FWTreeVisual = visual
	end

	local time = math.Clamp((CurTime() - self:GetFallStart()) / math.max(0.1, FW.Config.Fall.Duration), 0, 1)
	local impact = math.Clamp(FW.Config.Effects.FallImpactAt, 0.2, 0.98)
	local amount = fallAmount(time, impact)

	local forward = self:GetForward()
	local flat = Vector(forward.x, forward.y, 0)
	flat:Normalize()

	local final = 90 - math.deg(math.asin(math.Clamp(forward.z, -1, 1)))
	local angles = Angle(0, self:GetTreeYaw(), 0)
	angles:RotateAroundAxis(UP:Cross(flat), final * amount)

	local wide, tall = self:StumpScale()
	local slide = smooth((time - impact * 0.72) / (impact * 0.28))
	local foot = self:GetBasePos() + Vector(0, 0, 16 * tall * (1 - slide) * math.min(1, amount * 8)) + flat * (14 * wide * slide)

	FW.Visual.Draw(visual, foot, angles, { mul = FW.TreeVariantMul(self:GetVariant()) })
end

function ENT:Draw()
	self:DrawStump()

	if not self:GetLanded() then return self:DrawFalling() end

	if self.FWTreeVisual then
		FW.Visual.Dispose(self.FWTreeVisual)
		self.FWTreeVisual = nil
	end

	local visual = self:GetVisual()
	if not visual then return end

	local count = math.max(1, self:GetZoneCount())
	local size = FW.Config.Bounds.Log
	local radius = self:TrunkRadius()
	local segment = self:GetLength() / count
	local options = {
		mul = Vector(segment * 0.985 / size.x, radius * 2 / size.y, radius * 2 / size.z),
		species = self:GetSpecies(),
	}

	local angles = self:GetAngles()

	self.FWCutSeen, self.FWCutAt, self.FWJolt = self.FWCutSeen or {}, self.FWCutAt or {}, self.FWJolt or {}

	for zone = 1, count do
		if self:HasZone(zone) then
			local progress = self:GetZoneProgress(zone)

			if progress ~= self.FWCutSeen[zone] then
				if self.FWCutSeen[zone] then self.FWCutAt[zone] = RealTime() end

				self.FWCutSeen[zone] = progress
			end


			local age = self.FWCutAt[zone] and RealTime() - self.FWCutAt[zone] or 1
			local jolt = age < 0.35 and math.sin(age * 55) * math.exp(-age * 12) * (0.8 + progress * 1.4) or 0

			self.FWJolt[zone] = math.abs(jolt)
			FW.Visual.Draw(visual, self:LocalToWorld(Vector(self:ZoneOffset(zone), 0, math.abs(jolt))), angles, options)
		end
	end

	self:DrawCuts(count, radius, angles)
end





function ENT:DrawCuts(count, radius, angles)
	local mark = FW.Visual.Shared("CutMark")
	local scale = radius * 16.2 / FW.Config.Bounds.Log.z / 12
	local seen, _, at = FW.HUD.SpotState()
	local aimed = seen == self and self:NearestZone(at or EyePos()) or nil
	local marks = FW.Config.Felling.Marks ~= false and not mark.emergency

	for zone = 1, count do
		if self:HasZone(zone) then
			local progress = self:GetZoneProgress(zone)
			local x, lift = self:ZoneOffset(zone), self.FWJolt[zone] or 0

			if marks then
				local shade = zone == aimed and 1.2 + 0.25 * math.abs(math.sin(RealTime() * 3.2)) or 0.85

				FW.Visual.Draw(mark, self:LocalToWorld(Vector(x, 0, lift)), angles, { mul = Vector(1.15, scale, scale), shade = shade })
			end

			if progress > 0 then

				local origin, frame = LocalToWorld(Vector(x, 0, radius + lift), Angle(-90, 0, 0), self:GetPos(), angles)
				local age = self.FWCutAt[zone] and RealTime() - self.FWCutAt[zone] or 1

				FW.Visual.Wound(origin, frame, radius * 0.97, progress * 0.92, self:GetSpecies(), self:EntIndex() + zone * 7, age, true)


				local side = Angle(0, angles.y, 0):Right()
				local under = self:LocalToWorld(Vector(x, 0, 0))

				for k = -1, 1, 2 do
					FW.Visual.Litter(self, zone * 2 + (k + 1) / 2, under + side * k * (radius + 7), angles.y - 90 * k, 0.6, progress * 0.7, self:GetSpecies())
				end
			end
		end
	end
end

function ENT:DrawTranslucent()
end

function ENT:RemovedClient()
	FW.Visual.Dispose(self.FWTreeVisual)
	self.FWTreeVisual = nil
end

