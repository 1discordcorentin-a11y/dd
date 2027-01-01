-- oink.industries
-- lua source: lua/weapons/tear_gas_mask.lua

AddCSLuaFile()

if SERVER then 
	SWEP.Weight 			= 1
	SWEP.AutoSwitchTo		= false
	SWEP.AutoSwitchFrom		= false
	
end

if (CLIENT) then
	local	_SELFENTNAME	= "tear_gas_mask"
	local	_INFONAME		= "Gas Mask"
	SWEP.Category			= "Madeinbe"
	SWEP.PrintName			= _INFONAME
	SWEP.Author   			= "Made"
	SWEP.Contact        	= ""
	SWEP.Instructions		= "RELOAD: Mask On/Off"	
	SWEP.Slot 				= 5
	SWEP.SlotPos 			= 64
	SWEP.ViewModelFOV		= 54
	SWEP.WepSelectIcon 		= surface.GetTextureID("vgui/hud/" .. _SELFENTNAME )
	SWEP.BounceWeaponIcon   = false
	SWEP.DrawWeaponInfoBox	= true
	SWEP.DrawCrosshair		= true
	SWEP.DrawAmmo			= false
	SWEP.SwayScale			= 1
	SWEP.BobScale			= 1

	language.Add( _SELFENTNAME, _INFONAME )	
	killicon.Add( _SELFENTNAME, "vgui/entities/".. _SELFENTNAME , Color( 255, 255, 255 ) )
end

util.PrecacheModel( "models/gmod4phun/w_contagion_gasmask_equipped.mdl" )
util.PrecacheSound( "jessev92/items/gas_mask_on.wav" )
util.PrecacheSound( "jessev92/items/gas_mask_off.wav" )

SWEP.Spawnable				= true
SWEP.AdminOnly				= false
SWEP.AccurateCrosshair		= true
SWEP.ViewModel				= Model("")
SWEP.WorldModel				= Model("")
SWEP.UseHands				= true

SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= true
SWEP.Secondary.Ammo			= "none"

sound.Add({	name		= "VNT_GaskMask.On",
	channel		= CHAN_BODY,
	level		= 75,
	volume		= 1.0,
	pitch		= { 95, 105 },
	sound		= {"jessev92/items/gas_mask_on.wav"},
})

sound.Add({	name		= "VNT_GaskMask.Off",
	channel		= CHAN_BODY,
	level		= 75,
	volume		= 1.0,
	pitch		= { 95, 105 },
	sound		= {"jessev92/items/gas_mask_off.wav"},
})

sound.Add({	name		= "VNT_STALKER_GasMask.FoleyOn",
	channel		= CHAN_BODY,
	level		= 75,
	volume		= 1.0,
	pitch		= { 95, 105 },
	sound		= {"jessev92/weapons/univ/iron_in3.wav"},
})

sound.Add({	name		= "VNT_STALKER_GasMask.FoleyOff",
	channel		= CHAN_BODY,
	level		= 75,
	volume		= 1.0,
	pitch		= { 95, 105 },
	sound		= {"jessev92/weapons/univ/iron_out3.wav"},
})

local ActionDelay = CurTime()
local AnimDelay = CurTime()

function SWEP:Initialize()
	self:SetHoldType( "normal" )
end

function SWEP:GrabEarAnim()

	AnimDelay = CurTime() + 1.5
	self.Owner.ChatGestureWeight = self.Owner.ChatGestureWeight or 0

	if ( AnimDelay >= CurTime() ) then
		self.Owner.ChatGestureWeight = math.Approach( self.Owner.ChatGestureWeight, 1, 1 )
	else
		self.Owner.ChatGestureWeight = math.Approach( self.Owner.ChatGestureWeight, 0, 1 )
	end

	if ( self.Owner.ChatGestureWeight > 0 ) then
	
		self.Owner:AnimRestartGesture( GESTURE_SLOT_VCD, ACT_GMOD_IN_CHAT, true )
		self.Owner:AnimSetGestureWeight( GESTURE_SLOT_VCD, self.Owner.ChatGestureWeight )
	
	end

end

function SWEP:Think()
	local vm = self.Owner:GetViewModel()
	if self.Owner:KeyPressed(IN_RELOAD) and ActionDelay <= CurTime() then
		if self.Owner:GetNWBool( "STALKER_PlyGasMaskOn" ) == false then
			--self.Owner:DoAnimationEvent( ACT_GMOD_GESTURE_ITEM_GIVE )
			self:GrabEarAnim()
			if CLIENT then
				self.Owner.MaskMDL = ClientsideModel( "models/gmod4phun/w_contagion_gasmask_equipped.mdl", RENDERGROUP_BOTH)
				local MaskMDL = self.Owner.MaskMDL	
				MaskMDL:SetParent( self.Owner )
				MaskMDL:AddEffects(EF_BONEMERGE)
				surface.PlaySound( "jessev92/items/gas_mask_on.wav" )
				RunConsoleCommand( "pp_mat_overlay", "jessev92/ui/overlays/mask_gas01" )	
			end
			if SERVER then
				self.Owner:ViewPunch(Angle(1,0,0))
				self.Owner:SetNWBool( "STALKER_PlyGasMaskOn", true )
			end
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "on" ) )
		elseif self.Owner:GetNWBool( "STALKER_PlyGasMaskOn" ) == true then
			--self.Owner:DoAnimationEvent( ACT_GMOD_IN_CHAT )
			self:GrabEarAnim()
			if CLIENT then
				surface.PlaySound( "jessev92/items/gas_mask_off.wav" )
				RunConsoleCommand( "pp_mat_overlay", "" )
				self.Owner.MaskMDL = self.Owner.MaskMDL or ClientsideModel( "models/gmod4phun/w_contagion_gasmask_equipped.mdl", RENDERGROUP_BOTH)
				local MaskMDL = self.Owner.MaskMDL	
				MaskMDL:Remove()
			end
			if SERVER then
				self.Owner:ViewPunch(Angle(1,0,0))
				self.Owner:SetNWBool( "STALKER_PlyGasMaskOn", false )
			end
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "off" ) )
		end
		ActionDelay = CurTime() + 3
	end
end

function SWEP:PrimaryAttack()
	return false
end

function SWEP:SecondaryAttack()
	return false
end

function SWEP:Reload()
	return false
end

function SWEP:OnDrop()
	if CLIENT then
		surface.PlaySound( "jessev92/items/gas_mask_off.wav" )
		RunConsoleCommand( "pp_mat_overlay", "" )
		self.Owner.MaskMDL = self.Owner.MaskMDL or ClientsideModel( "models/gmod4phun/w_contagion_gasmask_equipped.mdl", RENDERGROUP_BOTH)
		local MaskMDL = self.Owner.MaskMDL	
		self.Owner.MaskMDL:Remove()
	end
	if SERVER then
		self.Owner:SetNWBool( "STALKER_PlyGasMaskOn", false )
	end
	if IsValid( self ) then 
		self:Remove() 
	end
end
