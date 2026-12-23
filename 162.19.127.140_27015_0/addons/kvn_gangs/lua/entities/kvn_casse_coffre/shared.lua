-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_casse_coffre/shared.lua







ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Coffre (casse)"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

ENT.SANS, ENT.TOURNE, ENT.CALEE, ENT.ARRET, ENT.OUVERT = 0, 1, 2, 3, 4


function ENT:Collisions()
	if self.kvnCollisions then return end
	self.kvnCollisions = true
	local C = KvnGangs.Scn.Geo.coffre
	self:PhysicsInitBox(C.mins, C.maxs)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	self:SetCollisionBounds(C.mins, C.maxs)
	local p = self:GetPhysicsObject()
	if IsValid(p) then
		p:EnableMotion(false)
		p:SetMaterial("metal")
	end
end

