-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/kvn_vitres.lua







AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Vitres"
ENT.Spawnable = false
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true

local COINS = {
	{ 1, 1, 1 }, { 1, 1, 2 }, { 1, 2, 1 }, { 1, 2, 2 }, { 2, 1, 1 }, { 2, 1, 2 }, { 2, 2, 1 }, { 2, 2, 2 },
}


local function convexes(centre)
	local liste = {}
	for _, v in ipairs(KAVEN.VitresV2 or {}) do
		local bornes = { v[4], v[5] }
		local pts = {}
		for _, c in ipairs(COINS) do
			local local_ = Vector(bornes[c[1]].x, bornes[c[2]].y, bornes[c[3]].z)
			pts[#pts + 1] = LocalToWorld(local_, angle_zero, v[2], v[3]) - centre
		end
		liste[#liste + 1] = pts
	end
	return liste
end

function ENT:Construire()
	local c = convexes(self:GetPos())
	if #c == 0 then return end
	self:PhysicsInitMultiConvex(c)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	local mn, mx = Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
	for _, pts in ipairs(c) do
		for _, p in ipairs(pts) do
			mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
			mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
		end
	end
	self:SetCollisionBounds(mn, mx)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:EnableMotion(false)
		phys:SetMaterial("glass")
	end
end

function ENT:Initialize()
	self:DrawShadow(false)
	self:Construire()
	if SERVER then self:SetUnFreezable(true) end
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

if CLIENT then
	function ENT:Draw() end

	function ENT:Think()
		if not IsValid(self:GetPhysicsObject()) then self:Construire() end
		self:SetNextClientThink(CurTime() + 5)
		return true
	end
end

function ENT:CanProperty() return false end

