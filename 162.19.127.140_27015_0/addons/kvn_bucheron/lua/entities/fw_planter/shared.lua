-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_planter/shared.lua





local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_planter")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH


local grass = FW.Config.Planter.Look == "grass"

ENT.Grass = grass
ENT.ModelKey = grass and "PlanterGrass" or "Planter"
ENT.SoilHeight = grass and 3.6 or 9

function ENT:SetupFWData()
	for slot = 1, 4 do
		self:NetworkVar("String", slot - 1, "Species" .. slot)
		self:NetworkVar("Float", slot - 1, "Start" .. slot)
		self:NetworkVar("Float", slot + 3, "Ready" .. slot)
		self:NetworkVar("Entity", slot, "Tree" .. slot)
	end
end

function ENT:SlotCount()
	return math.Clamp(FW.Config.Planter.Slots, 1, 4)
end


function ENT:SlotOffset(slot)
	local half = FW.Config.Planter.Spacing / 2
	local x = (slot % 2 == 1) and -half or half
	local y = slot <= 2 and -half or half

	return Vector(x, y, self.SoilHeight)
end


function ENT:SlotLook(slot)
	local start = math.floor(self["GetStart" .. slot](self))

	return (self:GetAngles().y + slot * 77) % 360, (start * 7 + slot * 31) % 100
end


function ENT:SlotState(slot)
	if IsValid(self["GetTree" .. slot](self)) then return "tree", 1 end

	local species = self["GetSpecies" .. slot](self)
	if species == "" or not FW.SpeciesData(species) then return "empty", 0 end

	local start, ready = self["GetStart" .. slot](self), self["GetReady" .. slot](self)

	return "growing", math.Clamp((CurTime() - start) / math.max(1, ready - start), 0, 1)
end


function ENT:HasPlants()
	for slot = 1, self:SlotCount() do
		if self:SlotState(slot) ~= "empty" then return true end
	end

	return false
end

function ENT:Summary()
	local growing, trees, nextIn = 0, 0, nil

	for slot = 1, self:SlotCount() do
		local state = self:SlotState(slot)

		if state == "growing" then
			growing = growing + 1

			local left = math.max(0, self["GetReady" .. slot](self) - CurTime())
			nextIn = nextIn and math.min(nextIn, left) or left
		elseif state == "tree" then
			trees = trees + 1
		end
	end

	return growing, trees, nextIn and math.ceil(nextIn) or nil
end

