-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/weapons/fire_extinguisher/shared.lua
if SERVER then
	AddCSLuaFile("shared.lua")
end

if CLIENT then
	SWEP.PrintName = "Fire Extinguisher"
	SWEP.Slot = 2
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "Crap-Head"
SWEP.Instructions = "Aim at a fire to extinguish it. Left Click: Extinguish Fires"
SWEP.Category = "DarkRP Fire System"

SWEP.ViewModelFOV = 75
SWEP.ViewModelFlip = false

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Ammo = ""

SWEP.ViewModel = "models/craphead_scripts/ocrp2/props_meow/weapons/c_extinguisher.mdl"
SWEP.WorldModel = "models/craphead_scripts/ocrp2/props_meow/weapons/w_extinguisher.mdl"

function SWEP:Initialize()
	self:SetWeaponHoldType( "normal" ) -- else use "normal"
	local Len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_DRAW ) )

    self:SendWeaponAnim( ACT_VM_DRAW )
    self:SetNextPrimaryFire( CurTime() + Len )
end

function SWEP:PrimaryAttack()
	if self:WaterLevel() > 0 then
		return
	end
	
	local owner = self:GetOwner()
	
	if SERVER then
		if not owner:IsFireFighter() then
			if not self.HasBeenActivated then
				timer.Simple( CH_FireSystem.Config.FireExtRemoveTimer, function()
					if IsValid( self ) and IsValid( owner ) and owner:HasWeapon( "fire_extinguisher" ) then
						owner:StripWeapon( "fire_extinguisher" )
						DarkRP.notify( owner, 1, 5, CH_FireSystem.LangString( "Your citizen fire extinguisher has expired." ) )
					end
				end )
				
				DarkRP.notify( owner, 1, 5, CH_FireSystem.LangString( "Your citizen fire extinguisher has been activated. You can use it for" ) .." ".. CH_FireSystem.Config.FireExtRemoveTimer .." ".. CH_FireSystem.LangString( "seconds." ) )
			end
			
			self.HasBeenActivated = true
		end
	end
	
	self:EmitSound( Sound("ambient/wind/wind_hit2.wav") )
	self.Attacking = true

	local Len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_PRIMARYATTACK ) )

	timer.Simple( Len, function()
		if IsValid( self ) and IsValid( owner ) then
			if IsValid( owner:GetActiveWeapon() ) then
				if owner:GetActiveWeapon():GetClass() == "fire_extinguisher" then
					if owner:KeyDown( IN_ATTACK ) then
						self:SendWeaponAnim( ACT_VM_RECOIL1 )
					end
				end
			end
		end
	end )
	
	local cur_time = CurTime()
	
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    self:SetNextPrimaryFire( cur_time + Len )
	
	self:SendWeaponAnim( ACT_VM_RECOIL1 )
	self:SetNextPrimaryFire( cur_time + 0.1 )
	
	local ExtinguishEffect = EffectData()
	ExtinguishEffect:SetAttachment( 1 )
	ExtinguishEffect:SetEntity( owner )
	ExtinguishEffect:SetOrigin( owner:GetShootPos() )
	ExtinguishEffect:SetNormal( owner:GetAimVector() )
	util.Effect( "extinguish", ExtinguishEffect )
	
	if SERVER then
		local trace = {}
		trace.start = owner:GetShootPos()
		trace.endpos = owner:GetShootPos() + owner:GetAimVector() * 150
		trace.filter = owner

		local tr = util.TraceLine( trace )
		
		for k, v in ipairs( ents.FindInSphere( tr.HitPos, 50 ) ) do
			if v:GetClass() == "fire" then
				v:ExtinguishAttack( owner, false )
			end
			
			if v:IsOnFire() then 
				v:Extinguish()
				v:SetColor( color_white )
			end
		end
	end
end

function SWEP:SecondaryAttack()
end

function SWEP:Think()
	local owner = self:GetOwner()
	
	if owner:KeyDown( IN_ATTACK ) then
		-- do nothing
	else
		if self.Attacking then
			self.Attacking = false

			local Len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_SECONDARYATTACK ) )
			self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
			self:SetNextPrimaryFire( CurTime() + Len )
		end
	end
end
