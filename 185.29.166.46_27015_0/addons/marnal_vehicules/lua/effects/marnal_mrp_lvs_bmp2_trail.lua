-- oink.industries
-- lua source: addons/marnal_vehicules/lua/effects/marnal_mrp_lvs_bmp2_trail.lua
function EFFECT:Init( data )
	self.Ent = data:GetEntity()
	self.Time = math.max( data:GetMagnitude(), 0.5 )
	self.DieTime = CurTime() + self.Time
	self.Scale = math.max( data:GetScale(), 0.2 )
	self.Next = 0

	if IsValid( self.Ent ) then
		self.Emitter = ParticleEmitter( self.Ent:GetPos(), false )
	end
end

function EFFECT:Think()
	local ent = self.Ent
	local T = CurTime()

	if not IsValid( ent ) or T > self.DieTime or not self.Emitter then
		if self.Emitter then
			self.Emitter:Finish()
			self.Emitter = nil
		end

		return false
	end

	if self.Next > T then return true end

	self.Next = T + 0.025

	local life = (self.DieTime - T) / self.Time
	local pos = ent:LocalToWorld( ent:OBBCenter() ) + VectorRand() * 6 * self.Scale
	local vel = ent:GetVelocity()
	local s = self.Scale

	if life > 0.35 then
		local f = self.Emitter:Add( "effects/fire_cloud" .. math.random( 1, 2 ), pos )

		if f then
			f:SetVelocity( vel * 0.2 + VectorRand() * 30 )
			f:SetDieTime( math.Rand( 0.25, 0.5 ) )
			f:SetStartAlpha( 230 )
			f:SetEndAlpha( 0 )
			f:SetStartSize( math.Rand( 14, 26 ) * s * life )
			f:SetEndSize( 4 * s )
			f:SetRoll( math.Rand( -180, 180 ) )
			f:SetRollDelta( math.Rand( -3, 3 ) )
			f:SetColor( 255, math.random( 150, 210 ), 120 )
			f:SetLighting( false )
		end
	end

	local p = self.Emitter:Add( "particle/smokesprites_000" .. math.random( 1, 9 ), pos )

	if p then
		local c = math.random( 25, 55 )

		p:SetVelocity( vel * 0.1 + VectorRand() * 20 + Vector( 0, 0, 20 ) )
		p:SetDieTime( math.Rand( 1.8, 3.2 ) )
		p:SetStartAlpha( 170 * math.min( life * 1.5, 1 ) )
		p:SetEndAlpha( 0 )
		p:SetStartSize( 10 * s )
		p:SetEndSize( math.Rand( 50, 90 ) * s )
		p:SetRoll( math.Rand( -180, 180 ) )
		p:SetRollDelta( math.Rand( -0.8, 0.8 ) )
		p:SetColor( c, c, c )
		p:SetAirResistance( 60 )
		p:SetGravity( Vector( 0, 0, 30 ) )
	end

	if math.random() < 0.3 * life then
		local sp = self.Emitter:Add( "effects/spark", pos )

		if sp then
			sp:SetVelocity( VectorRand() * 220 + vel * 0.3 )
			sp:SetDieTime( math.Rand( 0.5, 1.1 ) )
			sp:SetStartAlpha( 255 )
			sp:SetEndAlpha( 0 )
			sp:SetStartSize( 2 )
			sp:SetEndSize( 0 )
			sp:SetStartLength( 10 )
			sp:SetEndLength( 2 )
			sp:SetColor( 255, 180, 90 )
			sp:SetGravity( Vector( 0, 0, -500 ) )
		end
	end

	return true
end

function EFFECT:Render()
end

