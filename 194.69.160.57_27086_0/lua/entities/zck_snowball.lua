-- oink.industries
-- lua source: lua/entities/zck_snowball.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_christmas/snowballswep/zck_w_snowballswep.mdl"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Snowball"
ENT.Category = "Zeros Snowball Swep"
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
	local snowballDamage = GetConVar("zck_snowball_damage"):GetFloat()
	cvars.AddChangeCallback("zck_snowball_damage", function(_, _, new)
		snowballDamage = tonumber(new) or snowballDamage
	end)

	function ENT:Initialize()
		self:SetModel(self.Model)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		local phys = self:GetPhysicsObject()

		if IsValid(phys) then
			phys:Wake()
			phys:EnableMotion(true)
		end

		if math.random() < 0.2 then
			self:Ignite(10)
		end
	end

	function ENT:PhysicsCollide(data, phys)
		if self.Exploded then return end
		local hit = data.HitEntity

		if IsValid(hit) and (hit:IsPlayer() or hit:IsNPC() or hit:IsNextBot()) and hit:Health() > 0 then
			local attacker = self:GetOwner()
			hit:TakeDamage(snowballDamage, IsValid(attacker) and attacker or self, self)

			if self:IsOnFire() and not attacker.build then
				hit:Ignite(5)
			end
		end

		self:Explode()
	end

	function ENT:Explode()
		self.Exploded = true
		SafeRemoveEntityDelayed(self, 0.1)
	end
else
	function ENT:Draw()
		self:DrawModel()
	end

	function ENT:Initialize()
		ParticleEffectAttach("zck_snowball_trail", PATTACH_POINT_FOLLOW, self, 0)
	end

	function ENT:OnRemove()
		ParticleEffect("zck_snowball_explode", self:GetPos(), angle_zero, NULL)
		self:EmitSound("zck_snowball_impact")
	end
end

