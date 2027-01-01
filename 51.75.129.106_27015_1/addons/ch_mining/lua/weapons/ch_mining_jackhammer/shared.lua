-- oink.industries
-- lua source: addons/ch_mining/lua/weapons/ch_mining_jackhammer/shared.lua
--[[ INFO
models/craphead_scripts/mining/c_jackhammer.mdl
models/craphead_scripts/mining/w_jackhammer.mdl
fov 		70
Hold type 	smg
idle 		ACT_VM_IDLE
trtrtr 		ACT_VM_PRIMARYATTACK
draw 		ACT_VM_DRAW
arrow 		0-100
76561198300513464
--]]

if SERVER then
	SWEP.Weight				= 5
	SWEP.AutoSwitchTo		= true
	SWEP.AutoSwitchFrom		= true
	AddCSLuaFile( "shared.lua" )
end

if CLIENT then
	SWEP.PrintName			= "Jackhammer"
	SWEP.Author				= "Crap-Head"
	SWEP.Slot				= 2
	SWEP.SlotPos			= 1
	SWEP.DrawAmmo			= false
	SWEP.DrawWeaponInfoBox	= false
	SWEP.BounceWeaponIcon   = false
	SWEP.SwayScale			= 1.0
	SWEP.BobScale			= 1.0
end

SWEP.Author					= "Crap-Head"
SWEP.Instructions 			= "Left Click: Mine rocks"
SWEP.Category 				= "Mining by Crap-Head"

SWEP.UseHands				= true
SWEP.ViewModelFOV			= 70

SWEP.ViewModel 				= "models/craphead_scripts/mining/c_jackhammer.mdl"
SWEP.WorldModel				= "models/craphead_scripts/mining/w_jackhammer.mdl"

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Range			= 120
SWEP.Primary.Recoil			= 4.6
SWEP.Primary.Damage			= 100
SWEP.Primary.Cone			= 0.005
SWEP.Primary.NumShots		= 1

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true	
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= true
SWEP.Secondary.Ammo			= "none"

function SWEP:SetupDataTables()	
	self:NetworkVar( "Float", 0, "Temperature" )
	
	self:NetworkVar( "Bool", 0, "IsMining" )
	self:NetworkVar( "Bool", 1, "IsOverheated" )
	
	self:NetworkVar( "Float" , 1, "NextIdle" )
end

function SWEP:Initialize()
	self:SetWeaponHoldType( "smg" )
	self:SetNextIdle( 0 )
	
	self:SetIsMining( false )
	self:SetIsOverheated( false )
	
	self.MiningSound = CreateSound( self, "craphead_scripts/ch_mining/weapons/jackhammer_loop.wav" )
	self.MiningSound:SetSoundLevel( CH_Mining.Config.WeaponSoundLevel )
	
    return true
end

function SWEP:Deploy()
	local cur_time = CurTime()
	local ply = self:GetOwner()
	
	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetNextIdle( cur_time + self:SequenceDuration() )
	
	-- Update temperature
	self:SetTemperature( ply.CH_Mining_JackhammerTemperature or 0 )
	
	-- Do delay
	self:SetNextPrimaryFire( cur_time + self:SequenceDuration() )
	self:SetNextSecondaryFire( cur_time + self:SequenceDuration() )
	
	return true
end

function SWEP:Holster( wep )
	if not IsFirstTimePredicted() then return end
	
	if self.MiningSound then 
		self.MiningSound:Stop() 
	end

	return true
end

function SWEP:PrimaryAttack()
	local ply = self:GetOwner()
	local trace = ply:GetEyeTrace()
	local target = trace.Entity
	local cur_time = CurTime()
	
	-- Check if overheated and stop everything
	if self:GetIsOverheated() then
		return
	end
	
	-- Updating is mining and update temperature
	self:SetIsMining( true )
	self:SetTemperature( self:GetTemperature() + CH_Mining.Config.IncreaseTemperaturePerHit )
	
	-- Store variable for gauge meter on player
	ply.CH_Mining_JackhammerTemperature = self:GetTemperature()
	
    if CLIENT then return end
	
	-- Do delay
	self:SetNextPrimaryFire( cur_time + 1 )
	self:SetNextSecondaryFire( cur_time + 1 )
	
	-- Send anim
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )

	self.MiningSound:Play()
	
	if not IsValid( self ) or not IsValid( target ) then
		return
	end
	
	-- Check distance to target
	if ply:GetPos():DistToSqr( target:GetPos() ) > CH_Mining.Config.DistanceToRockMining then
		return
	end
	
	if target:GetClass() == "ch_mining_rock" then
		-- Check if rock is dead
		if target:GetIsDead() then
			return
		end
	
		CH_Mining.HitRock( ply, target, CH_Mining.Config.TakeDurabilityPerHitJackhammer )
	elseif target:IsPlayer() or target:IsNPC() then
		self:EmitSound( "physics/flesh/flesh_impact_hard" .. math.random( 1, 6 ) .. ".wav" )

		target:TakeDamage( math.random( 2, 4 ), ply, self )
	elseif target:GetClass() == "func_breakable_surf" then
		target:Fire( "Shatter" )
	end
end 

function SWEP:SecondaryAttack()
	return false
end

function SWEP:Think()
	local ply = self:GetOwner()
	
	-- Return to idle after deployment
	if self:GetNextIdle() ~= 0 and self:GetNextIdle() < CurTime() then
		self:SendWeaponAnim( ACT_VM_IDLE )
		self:SetNextIdle( 0 )
	end
	
	-- Update the arrow / temperature on the weapon
	if CLIENT then
		local vm = ply:GetViewModel()
		
		if self:GetTemperature() >= 0 then
			vm:SetPoseParameter( "arrow", self:GetTemperature() )
			
			vm:InvalidateBoneCache()
		end
	end

	if self:GetTemperature() >= 100 and not self:GetIsOverheated() then
		self:SendWeaponAnim( ACT_VM_IDLE )
		self:SetNextIdle( 0 )
		
		self:SetIsMining( false )
		self:SetIsOverheated( true )
		
		if self.MiningSound then 
			self.MiningSound:Stop() 
		end
	end
	
	-- If we're mining
	if self:GetIsMining() then
		local trace = ply:GetEyeTrace()
		local target = trace.Entity
		
		-- Check to see if we let go and return to idle and stop calling the code
		if not ply:KeyDown( IN_ATTACK ) then
			self:SendWeaponAnim( ACT_VM_IDLE )
			self:SetIsMining( false )
			
			if self.MiningSound then 
				self.MiningSound:Stop() 
			end
		end
		
		--[[ Emit spark effect from rock
		if ( IsFirstTimePredicted() ) then
			if target:GetClass() == "ch_mining_rock" then
				if not self:GetIsOverheated() and not target:GetIsDead() and ply:GetPos():DistToSqr( target:GetPos() ) < CH_Mining.Config.DistanceToRockMining then
					timer.Simple( 0, function()
						local effect = EffectData()
						effect:SetOrigin( trace.HitPos )
						util.Effect( "rock_spark" , effect )
					end )
					
				end
			end
		end
		--]]
	else
		self:SetTemperature( math.Clamp( self:GetTemperature() - ( ply.CH_Mining_JackhammerCooling or 0 ), 0, 100 ) )

		-- Store variable for gauge meter on player
		ply.CH_Mining_JackhammerTemperature = self:GetTemperature()
		
		if self:GetTemperature() <= CH_Mining.Config.RegainAfterOverheatingTemperature then
			self:SetIsOverheated( false )
		end
		
		self:NextThink( CurTime() + 2 )
		return true
	end
end

function SWEP:DoDrawCrosshair( x, y )
	local size = 16

	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Mining.Materials.CrosshairIcon )
	surface.DrawTexturedRect( x - 8, y - 8, size, size )
	return true
end
