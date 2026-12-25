-- oink.industries
-- lua source: lua/effects/bleedingsplat/init.lua
local BLOOD_MATS = {
	Material("decals/blood2"),
	Material("decals/blood7"),
	Material("decals/blood3"),
	Material("decals/blood8")
}
local DECAL_COLOR = Color(255, 255, 255)

function EFFECT:Init(data)
	local splats = MA2_CV.togglebloodsplats:GetBool()
	local emitter = ParticleEmitter(data:GetOrigin())

	for i=1, 5 do
		local particle = emitter:Add( BLOOD_MATS[math.random(1,4)], data:GetOrigin() - data:GetNormal() * 4, (Color(255,0,0,25)) )
		particle:SetVelocity( 10 * VectorRand() + 10 * VectorRand() + 10 * VectorRand() )
		particle:SetGravity( Vector( 0, 0, -500 ) )
		particle:SetAirResistance( 0 )

		particle:SetDieTime( 1 )

		particle:SetStartSize( 2 )
		particle:SetEndSize( 0 )
		
		particle:SetStartLength( 0 ) 
		particle:SetEndLength( 5 )

		particle:SetRoll( math.Rand( 180, 480 ) )
		particle:SetRollDelta( math.Rand( -1, 1 ) )
		particle:SetCollide( true )
		
		if splats then
			local size = math.random(0.3,0.3)
			particle:SetCollideCallback( function(_, pos, normal)
				util.DecalEx(BLOOD_MATS[math.random(1,4)], Entity(0), pos, normal, DECAL_COLOR, size, size)
			end)
		end
	end

	emitter:Finish()
end

function EFFECT:Think()

	return false
end


function EFFECT:Render()
end
