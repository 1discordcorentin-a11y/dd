-- oink.industries
-- lua source: addons/darkrp-fire-system-weapons-dlc/lua/weapons/fire_hose/shared.lua
if SERVER then
	AddCSLuaFile( "shared.lua" )
end

if CLIENT then
	SWEP.PrintName 			= "Fire Hose"
	SWEP.Slot				= 2
	SWEP.SlotPos 			= 1
	SWEP.DrawAmmo 			= false
	SWEP.DrawCrosshair 		= false
end

SWEP.Author 				= "Crap-Head"
SWEP.Instructions 			= "Left Click: Extinguish Fires\nCan only be used near a firetruck!"
SWEP.Category				= "DarkRP Fire System"

SWEP.UseHands				= true
SWEP.ViewModelFOV 			= 80
SWEP.ViewModelFlip 			= false

SWEP.Spawnable 				= true
SWEP.AdminSpawnable 		= true

SWEP.Primary.ClipSize 		= -1
SWEP.Primary.DefaultClip 	= 0
SWEP.Primary.Automatic 		= true
SWEP.Primary.Ammo 			= ""

SWEP.Secondary.ClipSize 	= -1
SWEP.Secondary.DefaultClip 	= 0
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo 		= ""

SWEP.ViewModel 				= "models/craphead_scripts/ocrp2/props_meow/weapons/c_firehose.mdl"
SWEP.WorldModel 			= "models/craphead_scripts/ocrp2/props_meow/weapons/w_firehose.mdl"

function SWEP:Initialize()
	self:SetWeaponHoldType( "shotgun" )
	
	local Len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_DRAW ) )

    self:SendWeaponAnim( ACT_VM_DRAW )
    self:SetNextPrimaryFire( CurTime() + Len )
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	
	if not IsValid(owner) then return end
	local pos, dist2 = owner:GetPos(), CH_FIRE_WeaponsDLC.Config.FireHoseDistance
	owner.TruckClose = nil
	
	for k, v in ipairs( ents.FindInSphere(pos, math.sqrt(dist2)) ) do
		if v:GetPos():DistToSqr(pos) <= dist2 then
			if ( v:IsVehicle() and ( (v.IsFireTruck and v:IsFireTruck()) or CH_FIRE_WeaponsDLC.Config.FireTruckAllowedModels[ string.lower( v:GetModel() or "" ) ] ) ) or ( v:GetClass() == "ch_fire_hydrant" and v:GetWater() > 0 ) then
				owner.TruckClose = v
				break
			end
		end
	end
	
	if not IsValid( owner.TruckClose ) then
		self:SetNextPrimaryFire(CurTime() + 0.5)		
		if SERVER then
			if not owner.CantUse then
				owner.CantUse = true
				timer.Simple( 3, function()
					if IsValid( owner ) then
						owner.CantUse = false
					end
				end )
				
				DarkRP.notify( owner, 1, 5, CH_FireSystem.LangString( "You must be near a firetruck or fire hydrant to use the hose!" ) )
				return
			end
		end
	else
		self:EmitSound( Sound( "ambient/wind/wind_hit2.wav" ) )
		
		local Len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_PRIMARYATTACK ) )

		timer.Simple( Len, function()
			if IsValid( owner ) then
				if IsValid(self) and owner:GetActiveWeapon() == self then
					if owner:KeyDown( IN_ATTACK ) then
						self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
					end
				end
			end
		end )
		
		self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
		self:SetNextPrimaryFire( CurTime() + Len )
		
		if SERVER then
			local trace = {}
			trace.start = owner:GetShootPos()
			trace.endpos = owner:GetShootPos() + owner:GetAimVector() * 400
			trace.filter = owner

			local tr = util.TraceLine( trace )
			
			for k, v in ipairs( ents.FindInSphere( tr.HitPos, 150 ) ) do
				if v:GetClass() == "fire" then
					v:ExtinguishAttack( owner, true )
				end
				
				if v:IsOnFire() then 
					v:Extinguish()
					v:SetColor( color_white )
				end
			end
			
			if owner.TruckClose:GetClass() == "ch_fire_hydrant" then
				owner.TruckClose:SetWater( owner.TruckClose:GetWater() - 0.5 )
			end
		end
	end
end

function SWEP:Think()
	local owner = self:GetOwner()
	
	if owner:KeyDown( IN_ATTACK ) then
		if IsValid( owner.TruckClose ) then
			local ExtinguishHoseEffect = EffectData()
			ExtinguishHoseEffect:SetAttachment( 1 )
			ExtinguishHoseEffect:SetEntity( owner )
			ExtinguishHoseEffect:SetOrigin( owner:GetShootPos() )
			ExtinguishHoseEffect:SetNormal( owner:GetAimVector() )
			util.Effect( "hose_extinguish", ExtinguishHoseEffect )
		end
	else
		if self.Attacking then
			self.Attacking = false

			local Len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_PRIMARYATTACK ) )
			self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
			self:SetNextPrimaryFire( CurTime() + Len )
		end
	end
end
