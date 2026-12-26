-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/ju52/cl_init.lua

include("shared.lua")

function ENT:DamageFX()
	local HP = self:GetHP()
	if HP == 0 or HP > self:GetMaxHP() * 0.5 then return end
	
	self.nextDFX = self.nextDFX or 0
	
	if self.nextDFX < CurTime() then
		self.nextDFX = CurTime() + 0.05
		
		local Size = 120

			local Pos = self:LocalToWorld( Vector(-250,0,15) )

			local effectdata = EffectData()
				effectdata:SetOrigin( Pos )
			util.Effect( "lfs_blacksmoke", effectdata )
		end
end

function ENT:CalcEngineSound( RPM, Pitch, Doppler )
	local THR = RPM / self:GetLimitRPM()
	
	if self.ENG then
		self.ENG:ChangePitch( math.Clamp( math.min(RPM / self:GetIdleRPM(),1) * 80+ Doppler + THR * 20,0,255) )
		self.ENG:ChangeVolume( math.Clamp(THR,0.8,1) )
	end
end

function ENT:EngineActiveChanged( bActive )
	if bActive then
		self.ENG = CreateSound( self, "ju_engine_sound" )
		self.ENG:PlayEx(0,0)
	else
		self:SoundStop()
	end
end

function ENT:OnRemove()
	self:SoundStop()
end

function ENT:SoundStop()
	if self.DIST then
		self.DIST:Stop()
	end
	
	if self.ENG then
		self.ENG:Stop()
	end
end

function ENT:AnimFins()
	local FT = FrameTime() * 10
	local FT2 = FrameTime() * 25
	local FT3 = FrameTime() * 3
	local Pitch = self:GetRotPitch()
	local Yaw = self:GetRotYaw()
	local Roll = -self:GetRotRoll()
	self.smPitch = self.smPitch and self.smPitch + (Pitch - self.smPitch) * FT3 or 0
	self.smYaw = self.smYaw and self.smYaw + (Yaw - self.smYaw) * FT2 or 0
	self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
	
	self:ManipulateBoneAngles( 28, Angle( -self.smRoll,0,0) )
	self:ManipulateBoneAngles( 29, Angle( -self.smRoll,0,0) )
	
	self:ManipulateBoneAngles( 25, Angle( 0,0,self.smPitch) )
	
	self:ManipulateBoneAngles( 26, Angle( self.smYaw,0,0 ) )
	self:ManipulateBoneAngles( 27, Angle( self.smYaw,0,0 ) )
	
	self:ManipulateBoneAngles( 30, Angle( 0,0,-self.smPitch ) )
	self:ManipulateBoneAngles( 31, Angle( 0,self.smYaw,0 ) )
end

function ENT:AnimRotor()
    if not IsValid( self.TheRotor ) then -- spawn the rotor for all clients that dont have one
        local Rotor = ents.CreateClientProp()
        Rotor:SetPos( self:GetRotorPos() )
		Rotor:SetPos(self:LocalToWorld(Vector(278, 0, 35)))
        Rotor:SetAngles( self:LocalToWorldAngles( Angle(0,0,90) ) )
        Rotor:SetModel( "models/ju52/ju52prop.mdl" )
        Rotor:SetParent( self )
        Rotor:Spawn()
        
        self.TheRotor = Rotor
    end
    
    if !IsValid(self.TailRotor) then
        local ent = ents.CreateClientProp()
        ent:SetPos(self:LocalToWorld(Vector(211.5,124,20))) -- tail rotor pos goes here (you might wanna take a look at the WAC shared.lua file of the original helicopter)
        ent:SetAngles(self:LocalToWorldAngles(Angle(0,0,0))) -- same thing here (if i remember how wac works correctly)
        ent:SetModel("models/ju52/ju52prop.mdl") -- should be this
        ent:SetParent(self)
        ent:Spawn()
        
        self.TailRotor = ent
    end

	if !IsValid(self.TailRotor2) then
        local ent = ents.CreateClientProp()
        ent:SetPos(self:LocalToWorld(Vector(211.5,-124,20))) -- tail rotor pos goes here (you might wanna take a look at the WAC shared.lua file of the original helicopter)
        ent:SetAngles(self:LocalToWorldAngles(Angle(0,0,0))) -- same thing here (if i remember how wac works correctly)
        ent:SetModel("models/ju52/ju52prop.mdl") -- should be this
        ent:SetParent(self)
        ent:Spawn()
        
        self.TailRotor2 = ent
    end
    
    local RPM = self:GetRPM() * 2 -- spin twice as fast
    self.RPM = self.RPM and (self.RPM + RPM * FrameTime()) or 0
    
    local Rot = Angle(0,0,-self.RPM)
    Rot:Normalize() 
    
    self.TheRotor:SetAngles(self:LocalToWorldAngles(Rot))
    self.TailRotor:SetAngles(self:LocalToWorldAngles(Angle(Rot))) -- that's how tail rotors work
	self.TailRotor2:SetAngles(self:LocalToWorldAngles(Angle(Rot))) -- that's how tail rotors work 2
end

function ENT:OnRemove()
    self:SoundStop()
    if IsValid(self.TheRotor) then self.TheRotor:Remove() end
	if IsValid(self.TailRotor) then self.TailRotor:Remove() end
	if IsValid(self.TailRotor2) then self.TailRotor2:Remove() end
	if IsValid(self.Wheel1) then self.Wheel1:Remove() end
	if IsValid(self.Wheel2) then self.Wheel2:Remove() end
end

function ENT:AnimCabin()
end

function ENT:AnimLandingGear()
if !IsValid(self.Wheel1) then
        local ent = ents.CreateClientProp()
        ent:SetPos(self:LocalToWorld(Vector(142.5,58,-33))) 
        ent:SetAngles(self:LocalToWorldAngles(Angle(0,0,0))) 
        ent:SetModel("models/gredwitch/ju52/ju52_wr.mdl") 
        ent:SetParent(self)
        ent:Spawn()
        
        self.Wheel1 = ent
    end

if !IsValid(self.Wheel2) then
        local ent = ents.CreateClientProp()
        ent:SetPos(self:LocalToWorld(Vector(142.5,-58,-33))) 
        ent:SetAngles(self:LocalToWorldAngles(Angle(0,0,0))) 
        ent:SetModel("models/gredwitch/ju52/ju52_wl.mdl") 
        ent:SetParent(self)
        ent:Spawn()
        
        self.Wheel2 = ent
    end
end
