-- oink.industries
-- lua source: lua/effects/bloodsplatyellow/init.lua
local BLOOD_MATS = {
	Material("decals/yblood1"),
	Material("decals/yblood2"),
	Material("decals/yblood3"),
	Material("decals/yblood3")
}
local DECAL_COLOR = Color(255, 255, 255)

function EFFECT:Init(data)
	local splats = MA2_CV.togglebloodsplats:GetBool()
	local emitter = ParticleEmitter(data:GetOrigin())

	for i=1, math.random(4, 10) do
		local particle = emitter:Add( BLOOD_MATS[math.random(1,4)], data:GetOrigin() - data:GetNormal() * 4, (Color(255,0,0,25)) )
		particle:SetVelocity( VectorRand() * 50 )
		particle:SetGravity( Vector( 0, 0, -700 ) )
		particle:SetAirResistance( 0 )
		particle:SetDieTime( 1 )

		particle:SetStartSize( math.random( 0.5 ,2 ) )
		particle:SetEndSize( 0 )
		
		particle:SetStartLength( 0 ) 
		particle:SetEndLength( 50 )

		particle:SetRoll( math.Rand( 180, 480 ) )
		particle:SetRollDelta( math.Rand( -1, 1 ) )
		particle:SetCollide( true )
		
		if splats then
			local size = math.random(0.2,0.4)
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
