-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/swine_b25/cl_init.lua

include("shared.lua")


function ENT:DamageFX()
	local HP = self:GetHP()
	if HP == 0 or HP > self:GetMaxHP() * 0.5 then return end
	
	self.nextDFX = self.nextDFX or 0
	
	if self.nextDFX < CurTime() then
		self.nextDFX = CurTime() + 0.05
		
		local Size = 120

			local Pos = self:LocalToWorld( Vector(-200,0,15) )

			local effectdata = EffectData()
				effectdata:SetOrigin( Pos )
			util.Effect( "lfs_blacksmoke", effectdata )
		end
end


function ENT:ExhaustFX()

end


function ENT:CalcEngineSound( RPM, Pitch, Doppler )
	local Low = 500
	local Mid = 700
	local High = 950
	
	if self.RPM1 then
		self.RPM1:ChangePitch( math.Clamp(70 + Pitch * 300 + Doppler,0,255) * 0.8 )
		self.RPM1:ChangeVolume( RPM < Low and 1 or 0, 1.5 )
	end
	
	if self.RPM2 then
		self.RPM2:ChangePitch(  math.Clamp(50 + Pitch * 320 + Doppler,0,255) * 0.8 )
		self.RPM2:ChangeVolume( (RPM >= Low and RPM < Mid) and 1 or 0, 1.5 )
	end
	
	if self.RPM3 then
		self.RPM3:ChangePitch(  math.Clamp(75 + Pitch * 110 + Doppler,0,255) * 0.8 )
		self.RPM3:ChangeVolume( (RPM >= Mid and RPM < High) and 1 or 0, 1.5 )
	end
	
	if self.RPM4 then
		self.RPM4:ChangePitch(  math.Clamp(90 + Pitch * 50 + Doppler,0,255) * 0.8 )
		self.RPM4:ChangeVolume( RPM >= High and 1 or 0, 1.5 )
	end
	
	if self.DIST then
		self.DIST:ChangePitch(  math.Clamp(math.Clamp( 50 + Pitch * 60, 50,255) + Doppler,0,255) )
		self.DIST:ChangeVolume( math.Clamp( -1 + Pitch * 6, 0,1) )
	end
end

function ENT:EngineActiveChanged( bActive )
	if bActive then
		self.RPM1 = CreateSound( self, "B25_ENGINERPM1" )
		self.RPM1:PlayEx(0,0)
		
		self.RPM2 = CreateSound( self, "B25_ENGINERPM2" )
		self.RPM2:PlayEx(0,0)
		
		self.RPM3 = CreateSound( self, "B25_ENGINERPM3" )
		self.RPM3:PlayEx(0,0)
		
		self.RPM4 = CreateSound( self, "B25_ENGINERPM4" )
		self.RPM4:PlayEx(0,0)
		
		self.DIST = CreateSound( self, "B25_ENGINEDIST" )
		self.DIST:PlayEx(0,0)
	else
		self:SoundStop()
	end
end

function ENT:OnRemove()
	self:SoundStop()
end

function ENT:SoundStop()
	if self.RPM1 then
		self.RPM1:Stop()
	end
	if self.RPM2 then
		self.RPM2:Stop()
	end
	if self.RPM3 then
		self.RPM3:Stop()
	end
	if self.RPM4 then
		self.RPM4:Stop()
	end
	
	if self.DIST then
		self.DIST:Stop()
	end
end

function ENT:AnimFins()
	local FT = FrameTime() * 10
	local Pitch = self:GetRotPitch()
	local Yaw = self:GetRotYaw()
	local Roll = -self:GetRotRoll()
	self.smPitch = self.smPitch and self.smPitch + (Pitch - self.smPitch) * FT or 0
	self.smYaw = self.smYaw and self.smYaw + (Yaw - self.smYaw) * FT or 0
	self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
	
	--5,6
	--self:ManipulateBoneAngles( 4, Angle( 0,0,-self.smRoll) )
	
	self:ManipulateBoneAngles( 5, Angle( self.smYaw,0,0) )
	self:ManipulateBoneAngles( 6, Angle( self.smYaw,0,0) )
	self:ManipulateBoneAngles(11, Angle( 0,0,self.smPitch) )
	self:ManipulateBoneAngles(13, Angle( -self.smRoll,0,0) )
	self:ManipulateBoneAngles(14, Angle( -self.smRoll,0,0) )
	
end

function ENT:AnimRotor()
	local RPM = self:GetRPM()
	local PhysRot = RPM < 500
	self.RPM = self.RPM and (self.RPM + RPM * FrameTime() * (PhysRot and 4 or 1.1)) or 0
		
	self:SetBodygroup( 3, PhysRot and 0 or 1 )
	self:SetBodygroup( 4, PhysRot and 0 or 1 ) 
		
	self:ManipulateBoneAngles( 9, Angle( 0,self.RPM,0) )
	self:ManipulateBoneAngles( 10, Angle( 0,self.RPM,0) )

end

function ENT:AnimCabin()

end

function ENT:AnimLandingGear()
		
end


