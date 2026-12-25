-- oink.industries
-- lua source: lua/entities/zck_snowballcrate.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_christmas/snowballswep/zck_snowballcrate.mdl"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Snowball Crate"
ENT.Category = "Zeros Snowball Swep"
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "UsedCrateCount")

	if SERVER then
		self:SetUsedCrateCount(0)
	end
end

if SERVER then
	local maxAmmo = GetConVar("zck_snowball_maxammo"):GetInt()
	cvars.AddChangeCallback("zck_snowball_maxammo", function(_, _, new)
		maxAmmo = math.floor(tonumber(new) or maxAmmo)
	end)

	function ENT:Initialize()
		self:SetModel(self.Model)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:DrawShadow(false)
		local phys = self:GetPhysicsObject()

		if IsValid(phys) then
			phys:Wake()
			phys:EnableMotion(false)
		end
	end

	function ENT:Use(ply)
		if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
		if (self.lastUsed or 0) > CurTime() then return end
		if ply:GetPos():Distance(self:GetPos()) >= 100 then return end

		self.lastUsed = CurTime() + 0.25
		local swep = ply:GetWeapon("zck_snowballswep")

		if IsValid(swep) then
			local count = swep:GetSnowballCount()

			if count < maxAmmo then
				swep:SetSnowballCount(math.min(count + 5, maxAmmo))
				self:TakeSnowBall()
			end
		else
			ply:Give("zck_snowballswep", false)
			ply:SelectWeapon("zck_snowballswep")
			self:TakeSnowBall()
		end
	end

	function ENT:TakeSnowBall()
		self:SetUsedCrateCount(self:GetUsedCrateCount() + 1)
	end
else
	function ENT:Draw()
		self:DrawModel()
	end

	function ENT:Initialize()
		self.UsedCrateCount = 0
	end

	function ENT:Think()
		local used = self:GetUsedCrateCount()

		if self.UsedCrateCount ~= used then
			self:EmitSound("zck_snowball_pickup")
			ParticleEffect("zck_snowball_pickup", self:GetPos() + self:GetUp() * 15, angle_zero, NULL)
			self.UsedCrateCount = used
		end
	end
end

