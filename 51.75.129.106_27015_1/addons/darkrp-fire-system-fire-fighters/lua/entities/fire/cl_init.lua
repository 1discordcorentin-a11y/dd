-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/entities/fire/cl_init.lua
include( "shared.lua" )

local PMETA = FindMetaTable( "Player" )

function ENT:Draw()
end

function ENT:Initialize()	
	self.LastFireEffect = 0
	
	self.RandomSound = math.random( 1, 2 )
	
	if self.RandomSound == 1 then
		self.FireSound = CreateSound( self, Sound( "ambient/fire/fire_med_loop1.wav" ) )
		self.SoundDuration = 6.5
	elseif self.RandomSound == 2 then
		self.FireSound = CreateSound( self, Sound( "ambient/fire/firebig.wav" ) )
		self.SoundDuration = 5
	end
	
	self.LastPlay = 0
end

function ENT:Think()
	local ply = LocalPlayer()
	local cur_time = CurTime()
	
	if not ply:CanSee( self ) and not ply:InVehicle() then
		return
	end
	
	if self.LastFireEffect + 0.25 < cur_time then
		self.LastFireEffect = cur_time

		local FireEffect = EffectData()
		FireEffect:SetOrigin( self:GetPos() )
		util.Effect( "fire_effect", FireEffect )
	end
	
	if self.LastPlay + self.SoundDuration < cur_time then
		self.FireSound:Stop()
		self.FireSound:Play()
		self.LastPlay = cur_time
	end
end

function ENT:OnRemove()
	self.FireSound:Stop()
end

local CanSeeCache = {}

function PMETA:CanSee( ent, close )
	if not IsValid( ent ) then
		return false
	end

	-- Caching by player and entity
	local cur_time = CurTime()
	CanSeeCache[ self ] = CanSeeCache[ self ] or {}
	local entCache = CanSeeCache[ self ][ ent ]

	if entCache and entCache.time > cur_time then
		return entCache.result
	end
	
	local pos = ent:GetPos()
	if not self:IsLineOfSightClear( pos ) then
		CanSeeCache[ self ][ ent ] = { result = false, time = cur_time + 1 }
		return false 
	end
	
	local fov = self:GetFOV()
	local disp = pos - self:GetPos()
	local distsqr = disp:LengthSqr()
	local size = ent:BoundingRadius() * 0.5

	if distsqr > ( 5000 * 5000 ) then
		CanSeeCache[ self ][ ent ] = { result = false, time = cur_time + 1 }

		return false
	end

	local maxcos = math.abs( math.cos( math.atan2( size, math.sqrt( distsqr ) ) + math.rad( fov ) ) )
	disp:Normalize()

	local result = disp:Dot( self:EyeAngles():Forward() ) > maxcos
	CanSeeCache[ self ][ ent ] = { result = result, time = cur_time + 1 }
	
	return result
end
