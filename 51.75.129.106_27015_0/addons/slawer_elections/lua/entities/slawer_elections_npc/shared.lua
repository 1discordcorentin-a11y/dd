-- oink.industries
-- lua source: addons/slawer_elections/lua/entities/slawer_elections_npc/shared.lua
ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName = "Elections NPC"
ENT.Category = "Slawer | Elections"

ENT.Spawnable = true
ENT.AdminOnly = true

ENT.AutomaticFrameAdvance = true

function ENT:SetAutomaticFrameAdvance(bUsingAnim)
	self.AutomaticFrameAdvance = bUsingAnim
end
