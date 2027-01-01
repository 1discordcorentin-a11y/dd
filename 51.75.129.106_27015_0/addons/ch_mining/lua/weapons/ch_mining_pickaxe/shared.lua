-- oink.industries
-- lua source: addons/ch_mining/lua/weapons/ch_mining_pickaxe/shared.lua
--[[ INFO
models/craphead_scripts/mining/craphead_c_miningpickaxe.mdl
models/craphead_scripts/mining/craphead_w_miningpickaxe.mdl
FOV: 85
Hold type: pistol
idle 		ACT_VM_FIDGET
dig 		ACT_VM_PRIMARYATTACK
hit 	 	ACT_VM_PRIMARYATTACK_1
swing 		ACT_VM_SECONDARYATTACK
inspect		ACT_VM_RELEASE
draw 		ACT_VM_DRAW
not sure 	ACT_VM_FIDGET
76561198300513464
--]]

if SERVER then
	SWEP.Weight				= 5
	SWEP.AutoSwitchTo		= true
	SWEP.AutoSwitchFrom		= true
	AddCSLuaFile( "shared.lua" )
end

if CLIENT then
	SWEP.PrintName			= "Pickaxe"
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
SWEP.Instructions 			= "Left Click: Mine rocks, Rick Click: Mine rocks harder, Reload: Flex pickaxe model"
SWEP.Category 				= "Mining by Crap-Head"

SWEP.UseHands				= true
SWEP.ViewModelFOV			= 85

SWEP.ViewModel 				= "models/craphead_scripts/mining/craphead_c_miningpickaxe.mdl"
SWEP.WorldModel				= "models/craphead_scripts/mining/craphead_w_miningpickaxe.mdl"

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Range			= 120
SWEP.Primary.Recoil			= 4.6
SWEP.Primary.Damage			= 100
SWEP.Primary.Cone			= 0.005
SWEP.Primary.NumShots		= 1

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false	
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

function SWEP:SetupDataTables()
	self:NetworkVar( "Float", 0, "NextIdle" )
end

function SWEP:Initialize()
	self:SetWeaponHoldType( "pistol" )
	
	self:SetNextIdle( 0 )
	
	self.SwingSound = CreateSound( self, "weapons/iceaxe/iceaxe_swing1.wav" )
	self.SwingSound:SetSoundLevel( CH_Mining.Config.WeaponSoundLevel )
	
	self.HitSound = CreateSound( self, "physics/metal/metal_computer_impact_bullet2.wav" )
	self.HitSound:SetSoundLevel( CH_Mining.Config.WeaponSoundLevel )
	
    return true
end

function SWEP:Deploy()
	local ply = self:GetOwner()
	local cur_time = CurTime()
	
	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetNextIdle( cur_time + self:SequenceDuration() )
	
	-- Do delay
	self:SetNextPrimaryFire( cur_time + self:SequenceDuration() )
	self:SetNextSecondaryFire( cur_time + self:SequenceDuration() )
	
	local skin = 0
	
	if ply and ply.CH_Mining_Experience then
		if ply:CH_Mining_GetLevel() >= CH_Mining.Config.PickaxeSkinLevels[ "Diamond" ] then
			ply.CH_Mining_PickaxeSkin = "Diamond"
			skin = 2
		elseif ply:CH_Mining_GetLevel() >= CH_Mining.Config.PickaxeSkinLevels[ "Gold" ] then
			ply.CH_Mining_PickaxeSkin = "Gold"
			skin = 1
		end
	end
	
	local vm = ply:GetViewModel()
	vm:SetSkin( skin )
	self:SetSkin( skin )
	
	return true
end

function SWEP:Holster( wep )
	if not IsFirstTimePredicted() then return end
	
	if self.SwingSound then 
		self.SwingSound:Stop() 
	end
	if self.HitSound then 
		self.HitSound:Stop() 
	end

	return true
end

function SWEP:PrimaryAttack()
	local ply = self:GetOwner()
	local trace = ply:GetEyeTrace()
	local target = trace.Entity
	local cur_time = CurTime()
	
    if CLIENT then return end
	
	-- Do delay
	local speed_level = ply:CH_Mining_GetSkillPoints( "Speed" )
	local speed_mine = CH_Mining.Skills["Speed"].Levels[ speed_level ]
	
	if CH_BoostUpgrades and CH_BoostUpgrades.MiningSpeedActivated then
		speed_mine = speed_mine / 2
	end
	
	self:SetNextPrimaryFire( cur_time + speed_mine )
	self:SetNextSecondaryFire( cur_time + 3 )
	
	-- Send anim
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK_1 )
	self:SetNextIdle( cur_time + self:SequenceDuration() )
	self.SwingSound:Play()
	
	-- Timer in order to wait for anim to look realistic
	timer.Simple( 0.5, function()
		if not IsValid( self ) or not IsValid( target ) or ply:GetActiveWeapon():GetClass() != "ch_mining_pickaxe" then
			return
		end

		-- Check distance to target
		if ply:GetPos():DistToSqr( target:GetPos() ) > CH_Mining.Config.DistanceToRockMining then
			return
		end
		
		self.HitSound:Play()
		
		if target:GetClass() == "ch_mining_rock" then
			-- Stop everything if rock is dead
			if target:GetIsDead() then
				return
			end
		
			CH_Mining.HitRock( ply, target, CH_Mining.Config.TakeDurabilityPerHitPickaxe )
			
			--[[
			if ( IsFirstTimePredicted() ) then
				timer.Simple( 0, function()
					local effect = EffectData()
					effect:SetOrigin( trace.HitPos )
					util.Effect( "rock_spark" , effect )
				end )
			end
			--]]
		elseif target:IsPlayer() or target:IsNPC() then
			self:EmitSound( "physics/flesh/flesh_impact_hard" .. math.random( 1, 6 ) .. ".wav" )

			target:TakeDamage( math.random( 2, 4 ), ply, self )
		elseif target:GetClass() == "func_breakable_surf" then
			target:Fire( "Shatter" )
		end
	end )
end 

function SWEP:SecondaryAttack()
	local ply = self:GetOwner()
	local trace = ply:GetEyeTrace()
	local target = trace.Entity
	local cur_time = CurTime()
	
    if CLIENT then return end
	
	-- Do delay
	local speed_level = ply:CH_Mining_GetSkillPoints( "Speed" )
	local speed_mine = CH_Mining.Skills["Speed"].Levels[ speed_level ]
	
	self:SetNextPrimaryFire( cur_time + speed_mine )
	self:SetNextSecondaryFire( cur_time + 3 )
	
	self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
	self:SetNextIdle( CurTime() + self:SequenceDuration() )
end

function SWEP:Reload()
	local ply = self:GetOwner()
	local cur_time = CurTime()
	
    if CLIENT then return end
	
	-- Do delay
	local speed_level = ply:CH_Mining_GetSkillPoints( "Speed" )
	local speed_mine = CH_Mining.Skills["Speed"].Levels[ speed_level ]
	
	self:SetNextPrimaryFire( cur_time + speed_mine )
	self:SetNextSecondaryFire( cur_time + 3 )
	
	if ( self.CurDelay or 0 ) > cur_time then
		return
	end
	
	self.CurDelay = cur_time + 5
	
	-- Send anim
	self:SendWeaponAnim( ACT_VM_RELEASE )
end

function SWEP:Think()
	-- Used to reset idle animation for deployment and primaryattack
	if self:GetNextIdle() ~= 0 and self:GetNextIdle() < CurTime() then
		self:SendWeaponAnim( ACT_VM_FIDGET )
		self:SetNextIdle( 0 )
		
		if self.SwingSound then 
			self.SwingSound:Stop() 
		end
		if self.HitSound then 
			self.HitSound:Stop() 
		end
	end
end

function SWEP:DoDrawCrosshair( x, y )
	local size = 16

	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Mining.Materials.CrosshairIcon )
	surface.DrawTexturedRect( x - 8, y - 8, size, size )
	return true
end
