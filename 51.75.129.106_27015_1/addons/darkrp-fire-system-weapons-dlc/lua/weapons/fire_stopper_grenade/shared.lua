-- oink.industries
-- lua source: addons/darkrp-fire-system-weapons-dlc/lua/weapons/fire_stopper_grenade/shared.lua
if SERVER then
	AddCSLuaFile( "shared.lua" )
	
	SWEP.Weight				= 5
	SWEP.AutoSwitchTo		= false
	SWEP.AutoSwitchFrom		= false

end

if CLIENT then
	SWEP.PrintName			= "Firestopper Grenade"	
	SWEP.Author				= "Crap-Head"
	SWEP.DrawAmmo 			= false
	SWEP.DrawCrosshair 		= false
	
	SWEP.Slot				= 2
	SWEP.SlotPos			= 1
	SWEP.IconLetter			= "G"
end

SWEP.HoldType				= "melee"
SWEP.AnimPrefix				= "stunstick"

SWEP.Instructions 			= "Left click to throw the grenade."
SWEP.Category				= "DarkRP Fire System"

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.UseHands				= true
SWEP.ViewModelFlip			= false
SWEP.ViewModelFOV			= 54
SWEP.ViewModel 				= "models/weapons/cstrike/c_eq_smokegrenade.mdl"
SWEP.WorldModel 			= "models/weapons/w_eq_smokegrenade.mdl" 

SWEP.Weight					= 0.1
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false

SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 1
SWEP.Primary.Automatic		= false
SWEP.Primary.NumShots		= 1
SWEP.Primary.Cone			= 0.12
SWEP.Primary.Ammo			= "none"
SWEP.Primary.Delay			= 1

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Damage		= 0
SWEP.Secondary.Automatic	= true
SWEP.Secondary.Ammo			= "none"

function SWEP:Initialize() 
	self:SetWeaponHoldType( "melee" )
end 

function SWEP:Deploy()
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	
	owner:SetAnimation( PLAYER_ATTACK1 )
	
	local trace = {}
	trace.start = owner:GetShootPos()
	trace.endpos = owner:GetShootPos() + owner:GetAimVector() * 10 ^ 14
	trace.filter = owner
	local tr = util.TraceLine( trace )

	if SERVER then
		local grenade = ents.Create( "ent_stopper_grenade" )
		grenade:SetPos( owner:GetShootPos() + owner:GetAimVector() * 10 + owner:EyeAngles():Up() * 10 * -1 )
		grenade:SetAngles( owner:GetAimVector():Angle() )
		grenade:Spawn()
		grenade:Activate()
		
		local phys = grenade:GetPhysicsObject()
		if IsValid( phys ) then
			phys:ApplyForceCenter( owner:GetAimVector():Angle():Forward() * 900 )
		end
	end

	self:SetNextPrimaryFire( CurTime() + 1 )
	self:SetNextSecondaryFire( CurTime() + 1 )
	
	if SERVER then
		owner:StripWeapon( "fire_stopper_grenade" )
	end
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end
