-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log_deck/shared.lua








local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_conveyor"
ENT.PrintName = FW.L("ent_log_deck")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "LogDeck"

ENT.Front = 75
ENT.DeckHeight = 30
ENT.StopX = 64
ENT.Pitch = 13.4
ENT.Layer = 11.6
ENT.Slope = 0.075
ENT.Rows = { 10, 9, 8, 7 }

function ENT:SlotCount()
	local total = 0
	for _, count in ipairs(self.Rows) do total = total + count end

	return total
end


function ENT:SlotOf(index)
	local layer, i = 0, index - 1

	while self.Rows[layer + 1] and i >= self.Rows[layer + 1] do
		i = i - self.Rows[layer + 1]
		layer = layer + 1
	end

	return layer, i
end

function ENT:SlotIndex(layer, i)
	local count = self.Rows[layer + 1]
	if layer < 0 or not count or i < 0 or i >= count then return nil end

	local index = i + 1
	for below = 1, layer do index = index + self.Rows[below] end

	return index
end


function ENT:DeckZ(x)
	return self.DeckHeight + (self.StopX - x) * self.Slope
end

function ENT:SlotPos(index)
	local layer, i = self:SlotOf(index)
	local x = self.StopX - layer * self.Pitch / 2 - i * self.Pitch

	return Vector(x, 0, self:DeckZ(x) + layer * self.Layer)
end

