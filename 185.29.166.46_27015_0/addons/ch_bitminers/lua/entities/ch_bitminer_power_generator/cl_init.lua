-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_generator/cl_init.lua
include( "shared.lua" )

-- Perf : constantes de la fumée hors du Think (SetVelocity/SetGravity copient le vecteur).
local smoke_velocity = Vector( 0, -15, 20 )
local smoke_gravity = Vector( 0, 0, 15 )
local smoke_sprites = {}

for i = 1, 9 do
	smoke_sprites[ i ] = "particle/smokesprites_000".. i
end

function ENT:Initialize()
	if not CH_Bitminers.Config.PowerSources["Generator"].GeneratorSmokeEffect then
		return
	end

	-- Set vars if enabled
	self.EmitTime = CurTime()
	self.ExhaustPos = ParticleEmitter( self:GetPos() )
end

function ENT:DrawTranslucent()
	self:DrawModel()
end

function ENT:Think()
	-- Smoke effect when generator is on
	local cur_time = CurTime()

	if CH_Bitminers.Config.PowerSources["Generator"].GeneratorSmokeEffect and self:GetPowerOn() and self.EmitTime < cur_time then
		-- Émetteur libéré par OnRemove (anciennes versions sans argument full_update) : on le recrée.
		if not self.ExhaustPos then
			self.ExhaustPos = ParticleEmitter( self:GetPos() )
		end

		local smoke = self.ExhaustPos:Add( smoke_sprites[ math.random( 1, 9 ) ], self:GetAttachment( 1 ).Pos )
		smoke:SetVelocity( smoke_velocity )
		smoke:SetDieTime( 1.5 )
		smoke:SetStartAlpha( 70 )
		smoke:SetEndAlpha( 5 )
		smoke:SetStartSize( math.random( 1, 3 ) )
		smoke:SetEndSize( math.random( 5, 7 ) )
		smoke:SetRoll( math.Rand( 180, 480 ) )
		smoke:SetRollDelta( math.Rand( -3, 3 ) )
		smoke:SetColor( 20, 20, 20, 250 )
		smoke_gravity.y = math.random( -35, 35 )
		smoke:SetGravity( smoke_gravity )
		smoke:SetAirResistance( 200 )

		self.EmitTime = cur_time + 0.02
	end

	-- Fuel Amount
	if self:GetFuel() >= 0 then
		self:SetPoseParameter( "arrow", self:GetFuel() )
	end

	self:InvalidateBoneCache()
end

-- Correctif fuite : l'émetteur de particules n'était jamais libéré à la suppression du générateur.
-- Lors d'une full update l'entité reste en place (Initialize n'est pas rappelé) : on garde l'émetteur.
function ENT:OnRemove( full_update )
	if full_update or not self.ExhaustPos then
		return
	end

	self.ExhaustPos:Finish()
	self.ExhaustPos = nil
end
