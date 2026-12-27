-- oink.industries
-- lua source: addons/marnal_armes/lua/entities/m320_grenade_2.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
ENT.Type 			= "anim"
ENT.Base 			= "base_anim"
ENT.PrintName		= "M320 Grenade"
ENT.Category		= "None"

ENT.Spawnable		= false
ENT.AdminSpawnable	= false


ENT.MyModel = "models/items/ar2_grenade.mdl"
ENT.MyModelScale = 1
ENT.Damage = (engine.ActiveGamemode() == "sandbox" and 120) or 240
ENT.Radius = (engine.ActiveGamemode() == "sandbox" and 110) or 220
if SERVER then

	AddCSLuaFile()

	function ENT:Initialize()

		local model = self.MyModel and self.MyModel or "models/weapons/w_sgv_hx25_nade.mdl"

		self.Class = self:GetClass()

		self:SetModel(MarnalPackChemins.Model(model))

		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:DrawShadow(true)
		if engine.ActiveGamemode() == "zombiesurvival" then
			self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			else
			self:SetCollisionGroup(COLLISION_GROUP_NONE)
		end
		self:SetHealth(1)
		self:SetModelScale(self.MyModelScale,0)
		util.SpriteTrail(self, 0, Color(255,255,255), false, 4, 1, 0.4, 0.125, "trails/smoke.vmt")

		local phys = self:GetPhysicsObject()

		if (phys:IsValid()) then
			phys:Wake()
		end
	end

	-- Several contacts can fire in one physics step: explode once, and outside
	-- the physics callback (BlastDamage/Remove there can crash the engine).
	function ENT:PhysicsCollide(data, physobj)
		if self.Exploded then return end
		self.Exploded = true
		local pos, normal = self:GetPos(), data.HitNormal
		timer.Simple(0, function()
			if not IsValid(self) then return end
			local owent = self.Owner and self.Owner or self
			util.BlastDamage(self,owent,pos,self.Radius,self.Damage)
			local fx = EffectData()
			fx:SetOrigin(pos)
			fx:SetNormal(normal)
			util.Effect("Explosion",fx)
			self:EmitSound("L4D2_PORTS.M320.Explode",110,100,1,CHAN_WEAPON)
			self:Remove()
		end)
	end
end

if CLIENT then

	function ENT:Draw()
		self:DrawModel()
	end

end
