-- oink.industries
-- lua source: addons/ch_mining/lua/weapons/ch_mining_pickaxe_afk/shared.lua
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
	SWEP.PrintName			= "AFK Pickaxe"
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
SWEP.Instructions 			= "Left Click: Start auto-mining rocks, Rick Click: Stop auto-mining"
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
	self:NetworkVar( "Float" , 0 , "NextIdle" )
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
	
	self:ToggleAutoMine( ply, false )
	
	-- Do delay
	self:SetNextPrimaryFire( cur_time + self:SequenceDuration() )

	local vm = ply:GetViewModel()
	vm:SetSkin( 0 )
	self:SetSkin( 0 )
	
	return true
end

function SWEP:Holster( wep )
	if not IsFirstTimePredicted() then return end
	
	local ply = self:GetOwner()
	
	if self.SwingSound then 
		self.SwingSound:Stop() 
	end
	if self.HitSound then 
		self.HitSound:Stop() 
	end
	
	self:ToggleAutoMine( ply, false )
	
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
	
	-- Send anim
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK_1 )
	self:SetNextIdle( cur_time + speed_mine )
	self.SwingSound:Play()
	
	-- Auto mine features
	self:ToggleAutoMine( ply, true )
	
	-- Timer in order to wait for anim to look realistic
	timer.Simple( 0.5, function()
		if not IsValid( self ) or not IsValid( target ) or ply:GetActiveWeapon():GetClass() != "ch_mining_pickaxe_afk" then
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
		end
	end )
end 

function SWEP:SecondaryAttack()
	local ply = self:GetOwner()

	-- Stop auto mining
	self:ToggleAutoMine( ply, false )
end

function SWEP:Think()
	local ply = self:GetOwner()
	
	-- Check if not looking at a rock to stop auto mining
	local trace = ply:GetEyeTrace()
	local target = trace.Entity
	
	if not IsValid( self ) or not IsValid( target ) or ply:GetActiveWeapon():GetClass() != "ch_mining_pickaxe_afk" then
		self:ToggleAutoMine( ply, false )
	end
	if IsValid( target ) and ply:GetPos():DistToSqr( target:GetPos() ) > CH_Mining.Config.DistanceToRockMining then
		self:ToggleAutoMine( ply, false )
	end
	if IsValid( target ) and target:GetClass() != "ch_mining_rock" then
		self:ToggleAutoMine( ply, false )
	end
	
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
		
		if ply.CH_Mining_IsAFKMining then
			self:PrimaryAttack()
		end
	end
end

function SWEP:ToggleAutoMine( ply, toggle )
	if CLIENT then return end
	
	if toggle then
		-- Auto mine features
		ply.CH_Mining_IsAFKMining = true
		
		if CH_Mining.Config.GodModeAFKMiners then
			ply:GodEnable()
		end
	else
		-- Stop auto mining
		self:SetNextIdle( 0 )
		ply.CH_Mining_IsAFKMining = false
		
		if CH_Mining.Config.GodModeAFKMiners then
			ply:GodDisable()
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
