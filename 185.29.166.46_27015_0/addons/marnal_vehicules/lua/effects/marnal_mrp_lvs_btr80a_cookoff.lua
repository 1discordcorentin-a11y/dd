-- oink.industries
-- lua source: addons/marnal_vehicules/lua/effects/marnal_mrp_lvs_btr80a_cookoff.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local Glow = Material( "sprites/light_glow02_add" )

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local Mag = math.max( data:GetMagnitude(), 0.3 )

	self.Pos = Pos
	self.LifeTime = 0.14
	self.DieTime = CurTime() + self.LifeTime
	self.Size = 140 * Mag

	local dl = DynamicLight( math.random( 9000, 16000 ) )

	if dl then
		dl.pos = Pos
		dl.r = 255
		dl.g = 160
		dl.b = 70
		dl.brightness = 4 * Mag
		dl.Decay = 3000
		dl.Size = 350 * Mag
		dl.DieTime = CurTime() + 0.2
	end

	local emitter = ParticleEmitter( Pos, false )

	if not emitter then return end

	for i = 1, math.random( 3, 6 ) do
		local p = emitter:Add( "effects/spark", Pos )

		if p then
			p:SetVelocity( (Dir + VectorRand() * 0.8):GetNormalized() * math.Rand( 900, 1800 ) )
			p:SetDieTime( math.Rand( 0.5, 1.1 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 3 )
			p:SetEndSize( 1 )
			p:SetStartLength( 50 )
			p:SetEndLength( 10 )
			p:SetColor( 255, 190, 90 )
			p:SetGravity( Vector( 0, 0, -600 ) )
			p:SetCollide( true )
			p:SetBounce( 0.3 )
		end
	end

	for i = 1, 14 do
		local p = emitter:Add( "effects/spark", Pos )

		if p then
			p:SetVelocity( VectorRand() * math.Rand( 150, 450 ) + Dir * 150 )
			p:SetDieTime( math.Rand( 0.3, 0.8 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 2 )
			p:SetEndSize( 0 )
			p:SetStartLength( 12 )
			p:SetEndLength( 2 )
			p:SetColor( 255, 200, 120 )
			p:SetGravity( Vector( 0, 0, -500 ) )
		end
	end

	for i = 1, 4 do
		local p = emitter:Add( "particle/smokesprites_000" .. math.random( 1, 9 ), Pos )

		if p then
			local c = math.random( 50, 80 )

			p:SetVelocity( Dir * math.Rand( 60, 160 ) + VectorRand() * 40 )
			p:SetDieTime( math.Rand( 1.5, 3 ) )
			p:SetStartAlpha( 120 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 10 * Mag )
			p:SetEndSize( 70 * Mag )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -1, 1 ) )
			p:SetColor( c, c, c )
			p:SetAirResistance( 80 )
			p:SetGravity( Vector( 0, 0, 60 ) )
		end
	end

	emitter:Finish()
end

function EFFECT:Think()
	return CurTime() < self.DieTime
end

function EFFECT:Render()
	local f = math.max( (self.DieTime - CurTime()) / self.LifeTime, 0 )

	render.SetMaterial( MarnalPackChemins.Material(Glow) )
	render.DrawSprite( self.Pos, self.Size * f, self.Size * f, Color( 255, 180, 90, 255 * f ) )
end

