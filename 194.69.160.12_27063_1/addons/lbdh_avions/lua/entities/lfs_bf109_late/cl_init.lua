-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/lfs_bf109_late/cl_init.lua


-- LBDH 18/12 : ne manipuler un os que s il existe (LookupBone peut renvoyer nil :
-- modele pas encore charge ou os absent), sinon erreur Lua a chaque image.
local function LBDH_BoneAng(ent, name, ang)
	local b = ent:LookupBone(name)
	if b then ent:ManipulateBoneAngles(b, ang) end
end
local function LBDH_BonePos(ent, name, pos)
	local b = ent:LookupBone(name)
	if b then ent:ManipulateBonePosition(b, pos) end
end
include("shared.lua")

function ENT:LFSCalcViewFirstPerson( view )
	
	view.origin = self:GetPos() + self:GetForward()*-10 + self:GetRight()*0.55 + self:GetUp()*86.5
	return view

end

function ENT:CalcEngineSound( RPM, Pitch, Doppler )
	local Low = 500
	local Mid = 700
	local High = 950
	
	if self.RPM1 then
		self.RPM1:ChangePitch( math.Clamp(100 + Pitch * 300 + Doppler,0,255) )
		self.RPM1:ChangeVolume( RPM < Low and 1 or 0, 1.5 )
	end
	
	if self.RPM2 then
		self.RPM2:ChangePitch(  math.Clamp(20 + Pitch * 270 + Doppler,0,255) )
		self.RPM2:ChangeVolume( (RPM >= Low and RPM < Mid) and 1 or 0, 1.5 )
	end
	
	if self.RPM3 then
		self.RPM3:ChangePitch(  math.Clamp(60 + Pitch * 110 + Doppler,0,255) )
		self.RPM3:ChangeVolume( (RPM >= Mid and RPM < High) and 1 or 0, 1.5 )
	end
	
	if self.RPM4 then
		self.RPM4:ChangePitch(  math.Clamp(75 + Pitch * 50 + Doppler,0,255) )
		self.RPM4:ChangeVolume( RPM >= High and 1 or 0, 1.5 )
	end
	
	if self.DIST then
		self.DIST:ChangePitch(  math.Clamp(math.Clamp(  50 + Pitch * 60, 50,255) + Doppler,0,255) )
		self.DIST:ChangeVolume( math.Clamp( -1 + Pitch * 6, 0,1) )
	end
end

function ENT:EngineActiveChanged( bActive )
	if bActive then
		self.RPM1 = CreateSound( self, "LFS_BF109_RPM1" )
		self.RPM1:PlayEx(0,0)
		
		self.RPM2 = CreateSound( self, "LFS_BF109_RPM2" )
		self.RPM2:PlayEx(0,0)
		
		self.RPM3 = CreateSound( self, "LFS_BF109_RPM3" )
		self.RPM3:PlayEx(0,0)
		
		self.RPM4 = CreateSound( self, "LFS_BF109_RPM4" )
		self.RPM4:PlayEx(0,0)
		
		self.DIST = CreateSound( self, "LFS_BF109_DIST" )
		self.DIST:PlayEx(0,0)
	else
		self:SoundStop()
	end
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

--[[function ENT:LFSHudPaint( X, Y, data ) -- driver only
	local y = 110
	if self.GetAmmoCannon then
		draw.SimpleText( "HISPANOS", "LFS_FONT", 10, y, Color(255,255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		draw.SimpleText( self:GetAmmoCannon(), "LFS_FONT", 120, y, Color(255,255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
	end
end]]

function ENT:OnRemove()
	self:SoundStop()
	
	if IsValid( self.TheRotor ) then
		self.TheRotor:Remove()
	end
	
	if IsValid( self.TheLandingGear ) then
		self.TheLandingGear:Remove()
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
	
	LBDH_BoneAng(self, "aileron_l", Angle( self.smRoll,0,0) )
	LBDH_BoneAng(self, "aileron_r", Angle( self.smRoll,0,0) )
	
	LBDH_BoneAng(self, "elevator1", Angle( self.smPitch,0,0) )
	LBDH_BoneAng(self, "elevator2", Angle( self.smPitch,0,0) )
	
	LBDH_BoneAng(self, "rudder", Angle( self.smYaw/2,0,0 ) )

	if self.smPitch > 0 then
		LBDH_BoneAng(self, "slat_l", Angle( -self.smPitch,0,0) )
		LBDH_BoneAng(self, "slat_r", Angle( self.smPitch,0, 0) )
	end

end

function ENT:AnimRotor()
	local RPM = self:GetRPM()
	local PhysRot = RPM < 700
	self.RPM = self.RPM and (self.RPM + RPM * FrameTime() * (PhysRot and 3 or 1)) or 0
	
	local Rot = Angle( self.RPM,0,0)
	Rot:Normalize() 
	LBDH_BoneAng(self, "propellor", Rot )
	
	if RPM > 1100 then
		self:SetBodygroup( self:FindBodygroupByName( "propeller" ),1, PhysRot and 1 or 0 )
	end
		if RPM < 1100 then
		self:SetBodygroup( self:FindBodygroupByName( "propeller" ),0, PhysRot and 1 or 0 )
		
	end

end

function ENT:AnimCabin()
	local bOn = self:GetActive()
	local Pitch = self:GetRotPitch()
	local Yaw = self:GetRotYaw()
	local Roll = -self:GetRotRoll()
	
	LBDH_BoneAng(self, "joystick", Angle(0, Yaw / 3, -Pitch / 3))
	
	local TVal = bOn and 0 or 1
	
	local Speed = FrameTime() * 4
	
	self.SMcOpen = self.SMcOpen and self.SMcOpen + math.Clamp(TVal - self.SMcOpen,-Speed,Speed) or 0
	
	--self:ManipulateBoneAngles( 14 , Angle( self.SMcOpen * 80,0,0) )
end


function ENT:AnimLandingGear()
	self.SMLG = self.SMLG and self.SMLG + (85 *  self:GetLGear() - self.SMLG) * FrameTime() * 6 or 0
	self.SMRG = self.SMRG and self.SMRG + (20 *  self:GetRGear() - self.SMRG) * FrameTime() * 8 or 0

	self.SMCG = self.SMCG and self.SMCG + (8 *  self:GetRGear() - self.SMCG) * FrameTime() * 10 or 0

	self.SMFG = self.SMFG and self.SMFG + (90 *  self:GetRGear() - self.SMFG) * FrameTime() * 8 or 0
	self.FIVE = self.FIVE and self.FIVE + (5 *  self:GetRGear() - self.FIVE) * FrameTime() * 8 or 0

	self.BACK = self.BACK and self.BACK + ((1 - self:GetLGear()) - self.BACK) * FrameTime() * 8 or 0
	self.TWOF = self.TWOF and self.TWOF + (35 *  self:GetRGear() - self.TWOF) * FrameTime() * 8 or 0
	
	--[[self:ManipulateBoneAngles( 7, Angle( self.SMRG / 2,0,0) )
	self:ManipulateBoneAngles( 8, Angle( self.SMRG / 2,0,0) )
	self:ManipulateBoneAngles( 9, Angle( self.SMRG / 2,0,0) )
	self:ManipulateBoneAngles( 5, Angle( self.SMRG / 2,0,0) )
	self:ManipulateBoneAngles( 6, Angle( self.SMRG / 2,0,0) )]]--

	LBDH_BoneAng(self, "wheel_r", Angle( self.SMLG ,0,self.SMRG) )
	LBDH_BonePos(self, "wheel_r", Vector( 0 ,0,-self.SMCG) )

	LBDH_BoneAng(self, "flap_r", Angle( self.TWOF,0,0) )
	LBDH_BoneAng(self, "flap2_r", Angle( self.TWOF / 2,0,0) )
	--LBDH_BoneAng(self, "right_flap.001", Angle( self.SMRG / 2,0,0) )

	LBDH_BoneAng(self, "wheel_l", Angle( -self.SMLG ,0,self.SMRG) )
	LBDH_BonePos(self, "wheel_l", Vector( 0 ,0,-self.SMCG) )

	LBDH_BoneAng(self, "flap_l", Angle( -self.TWOF,0,0) )
	LBDH_BoneAng(self, "flap2_l", Angle( -self.TWOF / 2,0,0) )

	LBDH_BoneAng(self, "wheel_c", Angle( 0 ,0,-self.SMFG) )
	LBDH_BonePos(self, "wheel_c", Vector( -self.FIVE ,0,self.FIVE) )

	LBDH_BoneAng(self, "back_wheel_door_l", Angle( -self.SMFG ,0,0) )
	LBDH_BoneAng(self, "back_wheel_door_r", Angle( self.SMFG ,0,0) )
	--LBDH_BoneAng(self, "left_flap.001", Angle( -self.SMRG / 2,0,0) )

end

function ENT:ExhaustFX()
	if not self:GetEngineActive() then return end
	
	self.nextEFX = self.nextEFX or 0
	
	local THR = (self:GetRPM() - self.IdleRPM) / (self.LimitRPM - self.IdleRPM)
	
	if self.nextEFX < CurTime() then
		self.nextEFX = CurTime() + 0.05 + (1 - THR) / 10
		
		local Pos = {
			Vector(80.066,-16.793,51.651),
			Vector(66.92,-16.793,51.651),
			Vector(51.594,-16.793,51.651),

			Vector(80.066,16.793,51.651),
			Vector(66.92,16.793,51.651),
			Vector(51.594,16.793,51.651)
		}
		
		for _, v in pairs(Pos) do 
			if math.random(0,1) == 1 then
				local effectdata = EffectData()
					effectdata:SetOrigin( v )
					effectdata:SetAngles( Angle(-90,-20,0) )
					effectdata:SetMagnitude( math.Clamp(THR,0.2,1) ) 
					effectdata:SetEntity( self )
				util.Effect( "lfs_exhaust", effectdata )
			end
			
			if math.random(0,1) == 1 then
				local vr = v
				vr.y = -v.y
				
				local effectdata = EffectData()
					effectdata:SetOrigin( vr )
					effectdata:SetAngles( Angle(-90,20,0) )
					effectdata:SetMagnitude( math.Clamp(THR,0.2,1) ) 
					effectdata:SetEntity( self )
				util.Effect( "lfs_exhaust", effectdata )
			end
		end
	end
end

function ENT:PlayFlybySND()
	self:EmitSound( "BF109_FLYBY" )
end
