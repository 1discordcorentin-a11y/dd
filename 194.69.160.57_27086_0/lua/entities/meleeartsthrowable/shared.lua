-- oink.industries
-- lua source: lua/entities/meleeartsthrowable/shared.lua
ENT.Type 			= "anim"
ENT.PrintName		= "MeleeArtsThrowable"
ENT.Author			= ""
ENT.Information		= "MeleeArtsThrowable"
ENT.Category		= "MeleeArts"

if SERVER then

AddCSLuaFile("shared.lua")

function ENT:Initialize()

	self.Owner = self.Entity.Owner

	self.Entity:PhysicsInit( SOLID_VPHYSICS )
	self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
	self.Entity:SetSolid( SOLID_VPHYSICS )
	self.Entity:DrawShadow( true )
	self.Entity:SetCollisionGroup( COLLISION_GROUP_PROJECTILE )
	self:SetAngles(self:GetAngles() + (self.AngleFix or angle_zero))
	
	local phys = self.Entity:GetPhysicsObject()
	if (phys:IsValid()) then
		phys:AddAngleVelocity(phys:GetAngleVelocity() + (self.SpinVector or vector_origin))
		phys:Wake()
		--phys:SetDragCoefficient( 0 ) makes throwing ridiculous... might renable in the future
		phys:SetMass(1)
		phys:SetDamping(0, 0)
		phys:SetBuoyancyRatio(.5)
	end
	self.Active = true
	self:Think()
	self.Entity:SetUseType(SIMPLE_USE)

	self.Entity.Trail = util.SpriteTrail( self.Entity, 0, Color( 255, 255, 255 ), false, 3, 1, .1, 1 / ( 15 + 1 ) * 0.5, "trails/smoke" )

	SafeRemoveEntityDelayed(self, 120)
end

function ENT:Think()
	if not self.Active then return end

	if self:WaterLevel() > 0 then
		SafeRemoveEntity(self.Trail)
		self.Active = false
		return
	end

	self:NextThink(CurTime() + 0.1)
	return true
end

function ENT:PhyHitDamn()
		end


function ENT:Use(activator, caller)
	if (activator:IsPlayer() and not self.Active) then
		local name = self.WeaponName or ""
		if activator:HasWeapon(name) then
			activator:PrintMessage(HUD_PRINTTALK,"You already have this weapon!")
		return end
		activator:Give(name)
		if name=="meleearts_gun" then
			activator:GetWeapon("meleearts_gun"):SetClip1(self.GunAmmo or 0)
		end
		self.Entity:Remove()
	end
end

function ENT:PhysicsCollide(data,phys)
	if data.HitEntity:IsPlayer() or data.HitEntity:IsNPC() then
		if not self.Active then return end
		local dmginfo = DamageInfo()

		local attacker = self.Entity:GetOwner()
		if ( !IsValid( attacker ) ) then attacker = self end
		dmginfo:SetAttacker( attacker )
		dmginfo:SetDamageType(4)
		dmginfo:SetInflictor( self )
		dmginfo:SetDamage( self.ThrowDamage or 0 )
		dmginfo:SetDamageForce( self.Owner:GetForward() * 5000 )
		
		dmginfo:ScaleDamage(MA2_DamageMult)
		data.HitEntity:TakeDamageInfo( dmginfo )

		phys:SetVelocity(Vector(0,0,0))
		
		if data.Speed > 2 then
			local w = math.random(1)
			w = math.random(1,2)
			if w == 1 then  
				self.Entity:EmitSound( self.Impact1Sound or "",60)
			elseif w == 2 then
				self.Entity:EmitSound( self.Impact2Sound or "",60)
			end
			timer.Simple(.1, function()
				if MA2_CV.toggleinfthrowing:GetFloat() == 1 then
					return
				end
				if IsValid(self) then self.Active = false end
			end)
		end
		
		if data.HitEntity:GetBloodColor()~=-1 then
			local effectdata = EffectData() 
			local blood = data.HitEntity:GetBloodColor()
			effectdata:SetColor(blood)
			effectdata:SetOrigin( self.Entity:GetPos() ) 
			effectdata:SetNormal( data.HitEntity:GetPos():GetNormal() ) 
			effectdata:SetEntity( data.HitEntity ) 
			effectdata:SetAttachment(5)
			if data.HitEntity:GetBloodColor()==0 then
				util.Effect( "bloodsplat", effectdata )
			else
				util.Effect( "bloodsplatyellow", effectdata )
			end
			if MA2_CV.toggledefaultfx:GetFloat() == 1 then
				util.Effect("BloodImpact", effectdata, true, true)
			else
				util.Effect( "ma2_slice", effectdata ) 
			end
		else
			local effectdata = EffectData() 
			effectdata:SetOrigin( self.Entity:GetPos() ) 
			effectdata:SetNormal( data.HitEntity:GetPos():GetNormal() ) 
			effectdata:SetEntity( data.HitEntity ) 
			effectdata:SetAttachment(5)
			util.Effect( "MetalSpark", effectdata)
		end
		local w = math.random(1)
		w = math.random(1,3)
		if w == 1 then  
			self.Entity:EmitSound( self.Hit1Sound or "")
		elseif w == 2 then
			self.Entity:EmitSound( self.Hit2Sound or "")
		elseif w == 3 then
			self.Entity:EmitSound( self.Hit3Sound or "")
		end
		SafeRemoveEntity(self.Entity.Trail)
		self.Active = false
		if MA2_CV.toggleinfthrowing:GetFloat() == 1 then
			self.Entity:Remove()
		end
	end

	if data.Speed > 2 then
		local w = math.random(1)
		w = math.random(1,2)
		if w == 1 and self.Active then  
			self.Entity:EmitSound( self.Impact1Sound or "",60)
		elseif w == 2 and self.Active then
			self.Entity:EmitSound( self.Impact2Sound or "",60)
		end
		if self.Active then
			SafeRemoveEntity(self.Entity.Trail)
			self.Active = false

			if MA2_CV.toggleinfthrowing:GetFloat() == 1 then
				self.Entity:Remove()
			end

			local effectdata = EffectData() 
			effectdata:SetOrigin( self.Entity:GetPos() ) 
			effectdata:SetNormal( self.Entity:GetPos():GetNormal() ) 
			effectdata:SetEntity( self.Entity ) 
			util.Effect( "ma2_wack", effectdata )
			util.Effect( "MetalSpark", effectdata )
		end
	end
	self:PhyHitDamn()

	--local impulse = -data.Speed * data.HitNormal * 0.9 + (data.OurOldVelocity * -0.7)
--	phys:ApplyForceCenter(impulse)
	
end

end
