-- oink.industries
-- lua source: addons/gredwitch_base_fixed_3295886276/lua/entities/base_hellcannon.lua
AddCSLuaFile()

ENT.Base							 =	"base_anim"
ENT.Spawnable		            	 =  false
ENT.AdminSpawnable		             =  false     

ENT.PrintName		                 =  "Hellcannon fire"        
ENT.Author			                 =  ""      
ENT.Contact			                 =  ""      

ENT.GBOWNER                          =  nil            
ENT.DAMAGE_MUL						 = 1
ENT.Radius							 = 1000
ENT.Lifetime						 = 10
ENT.Damage							 = 1,2
ENT.Rate							 = 1

hook.Remove("OnEntityCreated", "vFireRemoveDefaultFires")

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/mm1/box.mdl")
		self:SetSolid( SOLID_NONE )
		self:SetMoveType( MOVETYPE_NONE )
		self:SetUseType( ONOFF_USE ) 
		self.Bursts = 0
		self.GBOWNER = self:GetVar("GBOWNER")
	end
	
	function ENT:Think()
		local pos = self:GetPos()
		pos.z = pos.z + self.Radius*0.5 -- don't want to create 2 vectors so
		
		debugoverlay.Sphere(pos,self.Radius,self.Rate)
		
		for k,v in pairs(ents.FindInSphere(pos,self.Radius)) do
			if v:IsPlayer() or v:IsNPC() then
				v:Ignite(5,10)
			else
				local phys = self:GetPhysicsObject()
				
				if phys:IsValid() then
					v:Ignite(5,10)
				end
			end
		end
		
		self.Bursts = self.Bursts + 1
		
		if (self.Bursts >= self.Lifetime) then
			self:Remove()
			return
		end
		
		self:NextThink(CurTime() + self.Rate)
		
		return true
	end
end
