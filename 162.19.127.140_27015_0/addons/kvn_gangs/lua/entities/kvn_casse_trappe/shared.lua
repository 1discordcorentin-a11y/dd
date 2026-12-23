-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_casse_trappe/shared.lua







ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Trappe (casse)"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

function ENT:Collisions()
	if self.kvnCollisions then return end
	self.kvnCollisions = true
	local T = KvnGangs.Scn.Geo.planque.trappe
	local mn, mx = Vector(-T.p / 2 - 2, -T.l / 2 - 2, 0), Vector(T.p / 2 + 2, T.l / 2 + 2, 1.2)
	self:PhysicsInitBox(mn, mx)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	self:SetCollisionBounds(mn, mx)
	local p = self:GetPhysicsObject()
	if IsValid(p) then
		p:EnableMotion(false)
		p:SetMaterial("wood")
	end
end

