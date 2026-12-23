-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_planter/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_leaf"
ENT.PanelHeight = 40
ENT.ViewRadius = 350
ENT.ViewHeight = 520


ENT.RotorInset = 27.5
ENT.RotorHeight = ENT.Grass and 0 or 4.4
ENT.RotorPop = 4.4
ENT.BoostTime = 3.5
ENT.SprayArc = 38
ENT.RootLift = -0.6
ENT.RootSink = -1.2
ENT.SaplingUntil = 0.3
ENT.TreeFrom = 0.045





function ENT:Spraying(slot)
	if not self:GetNWBool("FW.AutoWater") or self:SlotState(slot) ~= "growing" then return false, 0, 0 end

	local since = CurTime() - self:GetNWFloat("FW.WaterAt" .. slot, -100)
	local boost = since >= 0 and since < self.BoostTime and 1 - since / self.BoostTime or 0

	return true, CurTime() + slot * 1.37, boost
end



function ENT:RotorLift(slot)
	local t = self.FWLift and self.FWLift[slot] or 0

	return t * t * (3 - 2 * t)
end

function ENT:RotorFor(slot)
	local hole = self:SlotOffset(slot)
	local sx, sy = hole.x < 0 and -1 or 1, hole.y < 0 and -1 or 1
	local at = Vector(sx * self.RotorInset, sy * self.RotorInset, self.RotorHeight + self:RotorLift(slot) * self.RotorPop)

	return at, math.deg(math.atan2(hole.y - at.y, hole.x - at.x))
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:GetPos(), self:GetAngles()

	FW.Visual.Draw(visual, pos, angles)
	if self.Grass then FW.Meadow.Draw(self, pos, angles) end


	local sapling
	local roots = FW.Visual.Shared("PlanterRoots")
	if roots.emergency then roots = nil end

	for slot = 1, self:SlotCount() do
		local state, progress = self:SlotState(slot)
		local species = self["GetSpecies" .. slot](self)
		local hole = self:SlotOffset(slot) - Vector(0, 0, 1)

		local rootAt = LocalToWorld(hole + Vector(0, 0, self.RootLift), angle_zero, pos, angles)

		if state == "growing" then
			sapling = sapling or FW.Visual.Shared("Sapling")

			local at = LocalToWorld(hole, angle_zero, pos, angles)
			local start = self["GetStart" .. slot](self)
			local born = math.Clamp((CurTime() - start) / 0.6, 0, 1)
			local pop = born < 1 and (1 - (1 - born) ^ 3) * (1 + math.sin(born * math.pi) * 0.25) or 1
			local size = (0.3 + math.min(progress, self.SaplingUntil) / self.SaplingUntil * 0.7) * pop
			local time = RealTime() + slot * 1.7
			local sway = Angle(math.sin(time * 1.3) * 2.2, angles.y + slot * 77, math.sin(time * 0.9) * 2.6)


			if roots and progress > 0.3 then
				local buried = LocalToWorld(hole + Vector(0, 0, self.RootSink), angle_zero, pos, angles)
				FW.Visual.Draw(roots, buried, Angle(0, angles.y + slot * 53, 0), { mul = math.max(0.05, (progress - 0.3) / 0.7) ^ 0.8 * math.Clamp((FW.SpeciesData(species) and FW.SpeciesData(species).BarkRadius or 12) * 1.15 / 7.6, 1.05, 1.7), species = species })
			end


			local def = FW.SpeciesData(species)
			local tree = def and FW.Visual.Shared(def.Model)
			local yaw, variant = self:SlotLook(slot)
			local soil = LocalToWorld(self:SlotOffset(slot) - Vector(0, 0, 0.4), angle_zero, pos, angles)
			local grown = false

			FW.Growth.Sprout(soil, yaw, progress, species, slot + self:EntIndex() * 0.31)

			if progress >= FW.GrowthPose.Young then
				grown = FW.Growth.Tree(self, slot, LocalToWorld(self:SlotOffset(slot), angle_zero, pos, angles), Angle(0, yaw, 0), species, progress, FW.TreeVariantMul(variant))
			else
				FW.Growth.Forget(self, slot)
				grown = true
			end

			if grown then

			elseif tree and not tree.emergency then
				local height = Lerp(progress ^ 0.8, self.TreeFrom, 0.96) * pop
				local girth = Lerp(progress, self.TreeFrom * 0.7, 0.96) * pop
				local bend = Angle(math.sin(time * 0.8) * 1.2 * (1 - progress * 0.7), angles.y + slot * 77, math.sin(time * 0.6) * 1.4 * (1 - progress * 0.7))

				FW.Visual.Draw(tree, at, bend, { mul = Vector(girth, girth, height), species = species })
			else
				FW.Visual.Draw(sapling, at, sway, { mul = size, species = species })
			end
		elseif state == "tree" and roots then

			local def = FW.SpeciesData(species)
			local mul = math.Clamp((def and def.BarkRadius or 12) * 1.15 / 7.6, 1.05, 1.7)

			FW.Visual.Draw(roots, rootAt, Angle(0, angles.y + slot * 53, 0), { mul = mul, species = species })
		end
	end

	for slot = 1, 4 do
		if self.FWGrows and self.FWGrows[slot] and (slot > self:SlotCount() or self:SlotState(slot) ~= "growing") then FW.Growth.Forget(self, slot) end
	end

	FW.Plant.DrawStakes(self)
	self:DrawIrrigation(pos, angles)
end

function ENT:RemovedClient()
	FW.Growth.Forget(self)
end


function ENT:DrawIrrigation(pos, angles)
	if not self:GetNWBool("FW.AutoWater") then return end

	local kit = FW.Visual.Shared(self.Grass and "PlanterIrrigationGrass" or "PlanterIrrigation")
	if kit.emergency then return end

	FW.Visual.Draw(kit, pos, angles)

	local nozzle = FW.Visual.Shared("SprinklerNozzle")
	if nozzle.emergency then return end

	self.FWLift = self.FWLift or {}

	for slot = 1, 4 do
		local spraying, since = self:Spraying(slot)
		self.FWLift[slot] = math.Approach(self.FWLift[slot] or 0, spraying and 1 or 0, FrameTime() * 2.5)

		local at, yaw = self:RotorFor(slot)


		if spraying then yaw = yaw + math.sin(since * 1.9) * self.SprayArc + math.sin(since * 23) * 1.2 end

		local wpos, wang = LocalToWorld(at, Angle(0, yaw, 0), pos, angles)
		FW.Visual.Draw(nozzle, wpos, wang)
	end
end


function ENT:DrawTranslucent()
	self.BaseClass.DrawTranslucent(self)
	FW.Meadow.DrawAlive(self)
	FW.Plant.DrawMarks(self)
end

function ENT:Think()
	local now = CurTime()

	if self.Grass and not self:IsDormant() and now >= (self.FWMeadowNext or 0) then
		self.FWMeadowNext = now + 0.5
		FW.Meadow.Tick(self)
	end

	if self:IsDormant() or not self:GetNWBool("FW.AutoWater") then
		self:SetNextClientThink(CurTime() + 0.5)

		return true
	end

	local pos, angles = self:GetPos(), self:GetAngles()

	local any = false

	for slot = 1, 4 do
		local spraying, since, boost = self:Spraying(slot)


		if spraying and self:RotorLift(slot) > 0.6 then
			any = true

			local at, yaw = self:RotorFor(slot)
			yaw = yaw + math.sin(since * 1.9) * self.SprayArc
			local nozzleTip = LocalToWorld(Vector(7.2, 0, 5.8), angle_zero, at, Angle(0, yaw, 0))
			local tip, dir = LocalToWorld(nozzleTip, Angle(-25 - boost * 8, yaw, 0), pos, angles)


			FW.Visual.Spray(tip, dir:Forward(), 0.78 + boost * 0.5)
			if boost > 0.3 then FW.Visual.Spray(tip, dir:Forward(), 1 + boost * 0.35) end
		end
	end


	self:SetNextClientThink(CurTime() + (any and 0.09 or 0.5))

	return true
end

function ENT:PanelContent()
	local growing, trees, nextIn = self:Summary()
	local lines = { FW.L("panel_planter", growing, trees) }

	if nextIn then lines[2] = FW.L("panel_planter_next", FW.MenuUI.TimeLeft(nextIn)) end

	return FW.L("ent_planter"), lines
end

