-- oink.industries
-- lua source: addons/marnal_vehicules/lua/effects/marnal_mrp_lvs_bmp2_blast.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local Glow = Material( "sprites/light_glow02_add" )

-- Big hull / ammo-rack explosion: flash, fireball, black mushroom, ground shockwave, sparks, embers, flecks.
function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Up = data:GetNormal()
	local S = math.max( data:GetMagnitude(), 0.3 )

	if Up:IsZero() then Up = Vector( 0, 0, 1 ) end

	self.Pos = Pos
	self.S = S
	self.T0 = CurTime()
	self.DieTime = self.T0 + 0.6

	self:SetRenderBoundsWS( Pos - Vector( 1200, 1200, 1200 ) * S, Pos + Vector( 1200, 1200, 1200 ) * S )

	local flash = DynamicLight( math.random( 20000, 29999 ) )

	if flash then
		flash.pos = Pos
		flash.r, flash.g, flash.b = 255, 180, 90
		flash.brightness = 8 * S
		flash.Decay = 4000
		flash.Size = 1100 * S
		flash.DieTime = CurTime() + 0.3
	end

	local fire = DynamicLight( math.random( 30000, 39999 ) )

	if fire then
		fire.pos = Pos + Up * 40
		fire.r, fire.g, fire.b = 255, 130, 50
		fire.brightness = 3 * S
		fire.Decay = 350
		fire.Size = 800 * S
		fire.DieTime = CurTime() + 3
	end

	local em = ParticleEmitter( Pos, false )

	if not em then return end

	-- fireball
	for i = 1, math.floor( 28 * S ) do
		local p = em:Add( "effects/fire_cloud"..math.random( 1, 2 ), Pos + VectorRand() * 25 * S )

		if p then
			p:SetVelocity( VectorRand() * math.Rand( 150, 560 ) * S + Up * math.Rand( 80, 380 ) * S )
			p:SetDieTime( math.Rand( 0.6, 1.3 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 40, 80 ) * S )
			p:SetEndSize( math.Rand( 130, 230 ) * S )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -2, 2 ) )
			p:SetColor( 255, math.random( 140, 220 ), math.random( 60, 110 ) )
			p:SetAirResistance( 200 )
			p:SetLighting( false )
		end
	end

	-- rising fire core
	for i = 1, math.floor( 10 * S ) do
		local p = em:Add( "effects/fire_cloud"..math.random( 1, 2 ), Pos + VectorRand() * 15 * S )

		if p then
			p:SetVelocity( Up * math.Rand( 300, 700 ) * S + VectorRand() * 60 * S )
			p:SetDieTime( math.Rand( 1.0, 1.8 ) )
			p:SetStartAlpha( 230 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 50, 90 ) * S )
			p:SetEndSize( math.Rand( 120, 200 ) * S )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -1, 1 ) )
			p:SetColor( 255, math.random( 120, 180 ), 60 )
			p:SetAirResistance( 120 )
			p:SetGravity( Up * -120 )
			p:SetLighting( false )
		end
	end

	-- black mushroom and stem
	for i = 1, math.floor( 30 * S ) do
		local stem = i % 3 == 0
		local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos + VectorRand() * 40 * S )

		if p then
			local c = math.random( 22, 48 )

			p:SetVelocity( Up * math.Rand( stem and 120 or 260, stem and 260 or 520 ) * S + VectorRand() * (stem and 50 or 180) * S )
			p:SetDieTime( math.Rand( 6, 12 ) )
			p:SetStartAlpha( math.random( 170, 220 ) )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 60, 110 ) * S )
			p:SetEndSize( math.Rand( 220, 360 ) * S )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -0.5, 0.5 ) )
			p:SetColor( c, c, c )
			p:SetAirResistance( stem and 40 or 90 )
			p:SetGravity( Up * math.Rand( 10, 40 ) + Vector( math.Rand( -8, 8 ), math.Rand( -8, 8 ), 0 ) )
		end
	end

	-- ground shockwave
	local tr = util.TraceLine( { start = Pos, endpos = Pos - Vector( 0, 0, 400 ), mask = MASK_SOLID_BRUSHONLY } )

	if tr.Hit then
		local Ground = tr.HitPos + Vector( 0, 0, 6 )

		for i = 1, math.floor( 44 * S ) do
			local a = math.rad( i / math.floor( 44 * S ) * 360 + math.Rand( -4, 4 ) )
			local Dir = Vector( math.cos( a ), math.sin( a ), 0 )
			local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Ground + Dir * 40 * S )

			if p then
				local c = math.random( 95, 130 )

				p:SetVelocity( Dir * math.Rand( 700, 1100 ) * S + Vector( 0, 0, math.Rand( 10, 60 ) ) )
				p:SetDieTime( math.Rand( 1.4, 2.4 ) )
				p:SetStartAlpha( 170 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( 30 * S )
				p:SetEndSize( math.Rand( 120, 190 ) * S )
				p:SetRoll( math.Rand( -180, 180 ) )
				p:SetColor( c, c * 0.93, c * 0.82 )
				p:SetAirResistance( 140 )
			end
		end
	end

	-- sparks and burning fragments
	for i = 1, math.floor( 50 * S ) do
		local p = em:Add( "effects/spark", Pos )

		if p then
			p:SetVelocity( (VectorRand() + Up * 0.8):GetNormalized() * math.Rand( 500, 1400 ) * S )
			p:SetDieTime( math.Rand( 0.8, 2.4 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 2, 4 ) )
			p:SetEndSize( 0 )
			p:SetStartLength( math.Rand( 30, 70 ) )
			p:SetEndLength( 4 )
			p:SetColor( 255, math.random( 170, 220 ), 120 )
			p:SetGravity( Vector( 0, 0, -600 ) )
			p:SetCollide( true )
			p:SetBounce( 0.3 )
		end
	end

	for i = 1, math.floor( 36 * S ) do
		local p = em:Add( "effects/fire_embers"..math.random( 1, 3 ), Pos + VectorRand() * 30 * S )

		if p then
			p:SetVelocity( VectorRand() * math.Rand( 100, 400 ) * S + Up * math.Rand( 100, 300 ) )
			p:SetDieTime( math.Rand( 2, 4.5 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 4, 9 ) )
			p:SetEndSize( 0 )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetColor( 255, math.random( 150, 210 ), 90 )
			p:SetGravity( Vector( 0, 0, -120 ) )
			p:SetAirResistance( 40 )
			p:SetLighting( false )
		end
	end

	for i = 1, math.floor( 40 * S ) do
		local p = em:Add( "effects/fleck_cement"..math.random( 1, 2 ), Pos + VectorRand() * 20 * S )

		if p then
			p:SetVelocity( (VectorRand() + Up * 0.6):GetNormalized() * math.Rand( 300, 900 ) * S )
			p:SetDieTime( math.Rand( 3, 6 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 2, 6 ) )
			p:SetEndSize( math.Rand( 2, 6 ) )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -8, 8 ) )
			p:SetColor( 40, 36, 32 )
			p:SetGravity( Vector( 0, 0, -600 ) )
			p:SetCollide( true )
			p:SetBounce( 0.25 )
		end
	end

	em:Finish()
end

function EFFECT:Think()
	return CurTime() < self.DieTime
end

function EFFECT:Render()
	local f = 1 - (CurTime() - self.T0) / 0.6

	if f <= 0 then return end

	local s = 850 * self.S * f

	render.SetMaterial( MarnalPackChemins.Material(Glow) )
	render.DrawSprite( self.Pos, s, s, Color( 255, 190, 120, 255 * f ) )
	render.DrawSprite( self.Pos, s * 0.35, s * 0.35, Color( 255, 250, 225, 255 * f ) )
end

