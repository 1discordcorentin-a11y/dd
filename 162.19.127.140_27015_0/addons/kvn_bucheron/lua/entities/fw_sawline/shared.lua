-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sawline/shared.lua








local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_log_deck"
ENT.PrintName = FW.L("ent_sawline")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "SawLine"


ENT.Front = 150
ENT.DeckHeight = 34
ENT.StopX = -74
ENT.Slope = 0.075
ENT.Rows = { 6, 5, 4, 3 }

ENT.BedX = -46
ENT.HeadTravel = 34
ENT.BeltFrom = -20
ENT.BeltTo = 50
ENT.BeltHeight = 34
ENT.OutFrom = 96
ENT.OutTo = 140
ENT.Exit = Vector(172, 0, 0)


function ENT:IntakeBox()
	return Vector(-156, -36, 22), Vector(-60, 36, 110)
end







function ENT:HullBoxes(level)
	local all = FW.SawLineHull

	return all and (all[level] or all[1]) or nil
end

function ENT:BuildHull(level)
	level = math.Clamp(math.floor(level or 1), 1, 5)

	local boxes = self:HullBoxes(level)
	if not boxes or #boxes == 0 then return false end

	local convexes = {}
	local mins, maxs = FW.Bounds(self.ModelKey)
	mins, maxs = Vector(mins), Vector(maxs)

	for index, b in ipairs(boxes) do
		convexes[index] = {
			Vector(b[1], b[2], b[3]), Vector(b[4], b[2], b[3]), Vector(b[1], b[5], b[3]), Vector(b[4], b[5], b[3]),
			Vector(b[1], b[2], b[6]), Vector(b[4], b[2], b[6]), Vector(b[1], b[5], b[6]), Vector(b[4], b[5], b[6]),
		}

		mins.x, mins.y, mins.z = math.min(mins.x, b[1]), math.min(mins.y, b[2]), math.min(mins.z, b[3])
		maxs.x, maxs.y, maxs.z = math.max(maxs.x, b[4]), math.max(maxs.y, b[5]), math.max(maxs.z, b[6])
	end

	if not self:PhysicsInitMultiConvex(convexes, "metal") then return false end

	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	self:SetCollisionBounds(mins, maxs)

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:EnableMotion(false) end

	self.FWHullLevel = level
	self.FWHullBoxes = boxes

	return true
end

