-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_bmp2_9m113.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
AddCSLuaFile()

ENT.Base = "lvs_missile"
ENT.Type = "anim"

ENT.PrintName = "9M113 Konkurs"

ENT.Category = "Véhicules russes - Véhicules"

ENT.Spawnable = false
ENT.AdminOnly = true

ENT.ExplosionEffect = "lvs_explosion_small"

ENT.MDL = "models/marnal/vehicules/mrp/bdc21dbd83826e58b1d69f89.mdl"

ENT.LaunchSpeed = 2400
ENT.FlightSpeed = 6500
ENT.BoostTime = 0.8
ENT.LifeTime = 21
ENT.WireLength = 157000
ENT.GuideKp = 14
ENT.GuideKd = 7
ENT.GuideMaxAccel = 3200
ENT.RollRate = 0

if SERVER then
	function ENT:SetLauncher( ent ) self._launcher = ent end
	function ENT:GetLauncher() return self._launcher end

	function ENT:Initialize()
		self:SetModel( MarnalPackChemins.Model(self.MDL) )
		self:SetMoveType( MOVETYPE_NONE )
		self:SetRenderMode( RENDERMODE_TRANSALPHA )
	end

	function ENT:GetTarget()
		return self
	end

	function ENT:GetWire()
		if self._wireCut then return end

		local L = self:GetLauncher()

		if not IsValid( L ) or L:GetHP() <= 0 or (self:GetPos() - L:GetPos()):LengthSqr() > self.WireLength ^ 2 or (not IsValid( L:GetDriver() ) and not L:GetAI()) then
			self._wireCut = true
			self:SetNWBool( "WireCut", true )

			return
		end

		return L:GetATGMSightLine()
	end

	function ENT:GetTargetPos()
		local O, D = self:GetWire()

		if not O then return self:GetPos() + self:GetForward() * 2000 end

		return O + D * ((self:GetPos() - O):Dot( D ) + 1000)
	end

	function ENT:PhysicsSimulate( phys, deltatime )
		phys:Wake()

		local Age = CurTime() - (self.SpawnTime or CurTime())
		local Speed = Lerp( math.Clamp( Age / self.BoostTime, 0, 1 ), self.LaunchSpeed, self.FlightSpeed )

		local Pos = self:GetPos()
		local Vel = phys:GetVelocity()
		local velL = self:WorldToLocal( Pos + Vel )
		local Linear = (Vector( Speed, 0, 0 ) - velL) * 20

		local Fwd = self:GetForward()
		local Accel = Vector( 0, 0, 0 )
		local O, D = self:GetWire()

		if O then
			local rel = Pos - O
			local dt = math.max( deltatime, 0.001 )
			local Range = rel:Dot( D )

			if self._Dprev then
				local raw = (D - self._Dprev) / dt

				self._Ddot = self._Ddot and LerpVector( 0.15, self._Ddot, raw ) or raw
			end

			self._Dprev = D

			local L = self:GetLauncher()
			local LOSVel = (IsValid( L ) and L:GetVelocity() or Vector( 0, 0, 0 )) + (self._Ddot or Vector( 0, 0, 0 )) * Range
			local RelVel = LOSVel - Vel

			local err = D * Range - rel
			local derr = RelVel - D * RelVel:Dot( D )

			self._lastErr = err

			local gain = math.Clamp( Age / 0.35, 0.25, 1 )

			Accel = (err * self.GuideKp + derr * self.GuideKd + (self._Ddot or Vector( 0, 0, 0 )) * (2 * Vel:Dot( D ))) * gain
			Accel = Accel - Fwd * Accel:Dot( Fwd )

			local Len = Accel:Length()
			local Max = self.GuideMaxAccel * gain

			if Len > Max then
				Accel = Accel * (Max / Len)
			end
		else
			self._lastErr = nil
		end

		local Omega = Fwd:Cross( Accel ) / math.max( Vel:Length(), 500 )
		local AngVel = phys:GetAngleVelocity()

		local Target = Vector( self.RollRate, math.deg( Omega:Dot( -self:GetRight() ) ), math.deg( Omega:Dot( self:GetUp() ) ) )
		local Angular = (Target - AngVel) * 30

		return Angular, Linear, SIM_LOCAL_ACCELERATION
	end

	function ENT:Detonate( target )
		if self.IsEnabled and not self.IsDetonated then
			sound.Play( "lvs_bmp2/impacts/pierce_heat"..math.random( 1, 4 )..".wav", self:GetPos(), 120, math.random( 94, 104 ), 1 )
			sound.Play( "lvs_bmp2/impacts/big"..math.random( 1, 4 )..".wav", self:GetPos(), 115, math.random( 90, 100 ), 0.8 )
		end

		self.BaseClass.Detonate( self, target )
	end

	function ENT:Think()
		local T = CurTime()

		self:NextThink( T + 0.25 )

		if self.SpawnTime and (self.SpawnTime + self.LifeTime) < T then
			self:Detonate()
		end

		return true
	end
else
	local MatGlow = Material( "sprites/light_glow02_add" )
	local GLOW_OUTER, GLOW_CORE = Color( 255, 190, 120, 255 ), Color( 255, 255, 230, 255 )

	function ENT:Enable()
		if self.IsEnabled then return end

		self.IsEnabled = true

		self.snd = CreateSound( self, "lvs_bmp2/weapons/atgm_fly.wav" )
		self.snd:SetSoundLevel( 82 )
		self.snd:PlayEx( 0.9, 100 )

		local effectdata = EffectData()
			effectdata:SetOrigin( self:GetPos() )
			effectdata:SetEntity( self )
		util.Effect( "lvs_missiletrail", effectdata )
	end

	function ENT:Draw()
		if not self:GetActive() then return end

		self:DrawModel()

		local Pos = self:GetPos() - self:GetForward() * 25
		local s = math.Rand( 12, 20 )

		render.SetMaterial( MarnalPackChemins.Material(MatGlow) )
		render.DrawSprite( Pos, s, s, GLOW_OUTER )
		render.DrawSprite( Pos, s * 0.4, s * 0.4, GLOW_CORE )
	end

	function ENT:Think()
		if self.snd then
			self.snd:ChangePitch( 100 * self:CalcDoppler() )
		end

		if self.IsEnabled then
			local dl = DynamicLight( self:EntIndex() )

			if dl then
				dl.pos = self:GetPos() - self:GetForward() * 25
				dl.r = 255
				dl.g = 170
				dl.b = 90
				dl.brightness = 1.5
				dl.Decay = 2000
				dl.Size = 140
				dl.DieTime = CurTime() + 0.1
			end

			return
		end

		if self:GetActive() then
			self:Enable()
		end
	end
end

