-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mim104/shared.lua
ENT.Base = "lvs_base_wheeldrive_trailer"

ENT.PrintName = "[LVS] MIM-104"

ENT.Category = "Véhicules russes - Véhicules"

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/274fa968d609131eab94e049.mdl"
ENT.AITEAM = 2

ENT.MaxHealth = 500
ENT.PhysicsWeightScale = 1
ENT.PhysicsMass = 630
ENT.PhysicsInertia = Vector(475,452,162)
ENT.PhysicsDampingSpeed = 4000
ENT.PhysicsDampingForward = false
ENT.PhysicsDampingReverse = false

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "Fold" )
	self:AddDT( "String", "LinkCode", { KeyName = "Link code", Edit = { type = "String", order = 1, category = "Misc"}} )
end

function ENT:InitWeapons()
	local missile = {}
	missile.Icon = Material("lvs/weapons/missile.png")
	missile.Ammo = 4
	missile.Delay = 3
	missile.HeatRateUp = 1
	missile.HeatRateDown = 0.5
	missile.Attack = function(ent)
		local Radar = self:GetNWEntity("Radar")
		if not IsValid(Radar) or not MarnalAA or not MarnalAA.VehicleReady(Radar, Radar:GetClosestEnt()) then return end
		
		self._MuzzleID = self._MuzzleID and self._MuzzleID + 1 or 1
		if self._MuzzleID > 4 then
			self._MuzzleID = 1
		end
		local ID = self:LookupAttachment( "muzzle_"..self._MuzzleID )
		local Attachment = self:GetAttachment( ID )
		if not Attachment then return end

		if not IsValid( self.SNDMis ) then return end
			
		local projectile = MarnalWS.Launch(self, ent, {
			kind = "missile",
			pos = Attachment.Pos,
			ang = Attachment.Ang,
			damage = 5000,
			radius = 350,
			speed = 10676,
			target = Radar:GetClosestEnt(),
			antiair = "mistral", radar = Radar,
		})
		if IsValid(projectile) == false then return end
		self.SNDMis:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		Radar:SetNWEntity("Missile",projectile)
		

		MarnalWS.Muzzle(Attachment.Pos+Attachment.Ang:Forward()*100,Attachment.Ang,self)

		ent:SetHeat(1)
		ent:TakeAmmo(1)
	end
	missile.OnThink = function(ent)
		if self:GetAI() then
			self:SetAI(false)
		end
	end
	self:AddWeapon( missile )
end

