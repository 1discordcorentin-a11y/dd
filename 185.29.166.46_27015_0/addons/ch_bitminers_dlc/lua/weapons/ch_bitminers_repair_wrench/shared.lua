-- oink.industries
-- lua source: addons/ch_bitminers_dlc/lua/weapons/ch_bitminers_repair_wrench/shared.lua
--[[ INFO
models/craphead_scripts/the_cocaine_factory/wrench/c_wrench.mdl
models/craphead_scripts/the_cocaine_factory/wrench/w_wrench.mdl
FOV: 65
Hold type: melee
Sequences:
(sequence_name       activity)
idle 		ACT_VM_IDLE
attack 		ACT_VM_PRIMARYATTACK
draw 		ACT_VM_DRAW
--]]

if SERVER then
	AddCSLuaFile( "shared.lua" )
end

if CLIENT then
	SWEP.PrintName			= CH_Bitminers.LangString( "Repair Wrench (Bitminers)" )
	SWEP.Slot = 2
	SWEP.SlotPos = 1
	SWEP.DrawAmmo			= false
	SWEP.DrawCrosshair		= true
end

SWEP.Author 				= "Crap-Head"
SWEP.Instructions 			= CH_Bitminers.LangString( "Left Click: Use repair wrench while aiming at a bitminer related entity." )

SWEP.ViewModelFOV			= 75
SWEP.ViewModel				= "models/craphead_scripts/the_cocaine_factory/wrench/c_wrench.mdl"
SWEP.WorldModel				= "models/craphead_scripts/the_cocaine_factory/wrench/w_wrench.mdl" 

SWEP.Spawnable 				= true
SWEP.AdminOnly 				= true
SWEP.Category 				= "Bitminers by Crap-Head"

SWEP.UseHands 				= true
SWEP.ViewModelFlip      	= false
SWEP.AnimPrefix  			= "stunstick"

SWEP.Primary.Range			= 90
SWEP.Primary.Recoil			= 4.6
SWEP.Primary.Damage			= 2
SWEP.Primary.Cone			= 0.02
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
	self:SetWeaponHoldType( "melee" )
	
	self:SetNextIdle( 0 )
	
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
	
	return true
end

function SWEP:PrimaryAttack()
	local ply = self:GetOwner()
	local cur_time = CurTime()
	
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	self:SetNextIdle( cur_time + self:SequenceDuration() )
	
	-- Do delay
	self:SetNextPrimaryFire( cur_time + self:SequenceDuration() )
	self:SetNextSecondaryFire( cur_time + self:SequenceDuration() )
	
	-- vars
 	local trace = util.GetPlayerTrace( ply )
 	local tr = util.TraceLine( trace )
	local ent = tr.Entity
	
	-- sounds and hit
	self:EmitSound( "weapons/stunstick/stunstick_swing1.wav", 100, math.random( 90, 120 ) )
	ply:SetAnimation( PLAYER_ATTACK1 )
	
	-- 76561198152707596
	
	if ( ply:GetPos() - tr.HitPos ):Length() < self.Primary.Range then
		ply:ViewPunch( Angle( math.random( -1, 1 ) * self.Primary.Recoil, math.random( -1, 1 ) * self.Primary.Recoil, 0 ) )
		
		if tr.HitNonWorld then
			if SERVER then
				if CH_Bitminers.ListOfEntities[ ent:GetClass() ] then
					local health_add = math.random( CH_Bitminers_DLC.Config.RepairMinHealth, CH_Bitminers_DLC.Config.RepairMaxHealth )
					
					if ent:Health() < ent:GetMaxHealth() then
						ent:SetHealth( math.Clamp( ent:Health() + health_add, 0, ent:GetMaxHealth() )  )
					else
						CH_Bitminers.NotifyPlayer( ply, CH_Bitminers.LangString( "This bitminer entity has reached it's maximum health!" ) )
						return
					end
					
					CH_Bitminers.NotifyPlayer( ply, CH_Bitminers.LangString( "Bitminer entity has been healed." ) )
				elseif ent:IsPlayer() then
					ent:TakeDamage( math.random( 12, 16 ), ply ) 
					ent:SetVelocity( ply:GetAngles():Forward() * 50 + ply:GetAngles():Up() * 10 )
				end
			end

			if CH_Bitminers.ListOfEntities[ ent:GetClass() ] then
				self:EmitSound( "physics/metal/metal_canister_impact_hard".. math.random( 1, 3 ) ..".wav", 100, math.random( 95, 110 ) )
			elseif tr.Entity:IsPlayer() then
				self:EmitSound( "physics/body/body_medium_impact_hard1.wav", 100, math.random( 95, 110 ) )
			end
		else
			self:EmitSound( "physics/body/body_medium_impact_hard1.wav", 100, math.random(95,110) )
		end
	end
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

function SWEP:Think()
	-- Used to reset idle animation for deployment and primaryattack
	if self:GetNextIdle() ~= 0 and self:GetNextIdle() < CurTime() then
		self:SendWeaponAnim( ACT_VM_IDLE )
		self:SetNextIdle( 0 )
	end
end

local col_green = Color( 0, 150, 0, 255 )

local entity_height_table = {
	["ch_bitminer_power_cable"] = 2,
	["ch_bitminer_power_cable_end"] = 2,
	["ch_bitminer_power_combiner"] = 10,
	["ch_bitminer_power_generator"] = 25,
	["ch_bitminer_power_rtg"] = 35,
	["ch_bitminer_power_solar"] = 25,
	["ch_bitminer_upgrade_cooling1"] = 3,
	["ch_bitminer_upgrade_cooling2"] = 3,
	["ch_bitminer_upgrade_cooling3"] = 12,
	["ch_bitminer_upgrade_miner"] = 3,
	["ch_bitminer_upgrade_rgb"] = 7,
	["ch_bitminer_upgrade_ups"] = 3,
	["ch_bitminer_power_wireless_cable"] = 2,
	["ch_bitminer_power_wireless_cable_end"] = 2,
	["ch_bitminer_power_generator_fuel_small"] = 5,
	["ch_bitminer_power_generator_fuel_medium"] = 10,
	["ch_bitminer_power_generator_fuel_large"] = 20,
	["ch_bitminer_power_windturbine"] = 20,
	["ch_bitminer_upgrade_clean_dirt"] = 1,
	["ch_bitminer_upgrade_alarm"] = 2,
	["ch_bitminer_antivirus_usb"] = 5, -- from dlc
	["ch_bitminer_hacking_usb"] = 5, -- from dlc
}

function SWEP:DrawHUD()
	local ply = LocalPlayer()
	
	for k, ent in ipairs( ents.FindInSphere( ply:GetPos(), CH_Bitminers_DLC.Config.ShowHealthDistance ) ) do
		local height = entity_height_table[ ent:GetClass() ]
		
		if not height then
			continue
		end

		local VPos = ent:GetPos() + Vector( 0, 0, height )
		local ScrPos = ( VPos + Vector( 0, 0, 10 )):ToScreen()

		local thetrace = {}
		thetrace.start = ply:GetPos() + Vector( 0, 0, height )
		thetrace.endpos = VPos
		thetrace.filter = {ply, ent}
	
		local tr = util.TraceLine( thetrace )
		
		if not tr.Hit then
			local cur_time = CurTime()
			
			local health_perc = math.Round( ( ent:Health() / ent:GetMaxHealth() ) * 100 )
			local prim_col = col_green

			if health_perc <= 35 then -- flash red
				prim_col = Color( 190 * math.abs( math.sin( cur_time * 1 ) ), 0, 0, 255 )
			elseif health_perc <= 75 then -- flash orange
				prim_col = Color( 240 * math.abs( math.sin( cur_time * 1 ) ), 137 * math.abs( math.sin( cur_time * 1 ) ), 19 * math.abs( math.sin( cur_time * 1 ) ), 255 )
			end
		
			if health_perc > 0 then
				draw.SimpleTextOutlined( CH_Bitminers.LangString( "Health:" ) .." ".. health_perc .."%", "BITMINER_DLC_TabletSmaller", ScrPos.x, ScrPos.y - 65, prim_col, 1, 1, 1, color_black )
			end	
		end
	end
end

local mat_crosshair = Material( "craphead_scripts/bitminers/dlc/crosshair.png" )

function SWEP:DoDrawCrosshair( x, y )
	local size = 16

	surface.SetDrawColor( color_white )
	surface.SetMaterial( mat_crosshair )
	surface.DrawTexturedRect( x - 8, y - 8, size, size )
	return true
end
