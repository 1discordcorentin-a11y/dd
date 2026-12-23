-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_casse_largage/shared.lua









ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Largage (casse)"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

function ENT:Collisions()
	if self.kvnCollisions then return end
	self.kvnCollisions = true
	local L = KvnGangs.Scn.Geo.largage
	self:PhysicsInitBox(L.mins, L.maxs)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	self:SetCollisionBounds(L.mins, L.maxs)
	local p = self:GetPhysicsObject()
	if IsValid(p) then
		p:EnableMotion(false)
		p:SetMaterial("metal")
	end
end


function ENT:Posee()
	local p = self:GetNW2Float("Pose", 0)
	return p > 0 and CurTime() >= p
end

