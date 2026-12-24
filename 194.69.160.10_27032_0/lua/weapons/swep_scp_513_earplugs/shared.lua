-- oink.industries
-- lua source: lua/weapons/swep_scp_513_earplugs/shared.lua
-- SCP-513, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2025 MrMarrant.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

AddCSLuaFile()
AddCSLuaFile( "cl_init.lua" )

local ACTION_NONE = 0
local ACTION_INSERT = 1
local ACTION_REMOVE = 2

SWEP.Slot = 5
SWEP.SlotPos = 1

SWEP.Spawnable = true

SWEP.Category = "SCP"
SWEP.ViewModel = Model("models/weapons/scp_513_earplug/c_scp_513_earplug.mdl")
SWEP.WorldModel = Model("models/weapons/scp_513_earplug/w_scp_513_earplug.mdl")

SWEP.ViewModelFOV = 65
SWEP.HoldType = "slam"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.DrawAmmo = false

function SWEP:SetupDataTables()
	self:NetworkVar( "Int", 0, "PendingAction" )
	self:NetworkVar( "Float", 0, "ActionEnd" )
	self:NetworkVar( "Float", 1, "NextIdle" )
	self:NetworkVar( "Bool", 0, "Worn" ) --? Predicted copy of the earplugs state, the NWBool of the player arrives too late clientside
end

function SWEP:Initialize()
	self:SetHoldType( self.HoldType )
end

-- Play an animation on the view model and return its duration
function SWEP:PlayAnim( act )
	self:SendWeaponAnim( act )
	local vm = self:GetOwner():GetViewModel()
	return IsValid( vm ) and vm:SequenceDuration() or 0
end

-- True when the view model has to be hidden : earplugs are worn and no animation is playing
function SWEP:IsViewModelHidden()
	return self:GetWorn() and self:GetPendingAction() == ACTION_NONE
end

function SWEP:Deploy()
	self:SetPendingAction( ACTION_NONE )
	self:SetNextIdle( 0 )

	if ( not self:GetWorn() ) then
		local duration = self:PlayAnim( ACT_VM_DRAW )
		self:SetNextIdle( CurTime() + duration )
		self:SetNextPrimaryFire( CurTime() + duration )
		self:SetNextSecondaryFire( CurTime() + duration )
	end
	return true
end

function SWEP:Holster()
	self:SetPendingAction( ACTION_NONE ) --? Switching weapon cancel the current action
	return true
end

function SWEP:PrimaryAttack()
	local isWorn = self:GetWorn()
	local duration = self:PlayAnim( isWorn and ACT_VM_SECONDARYATTACK or ACT_VM_PRIMARYATTACK )

	self:SetPendingAction( isWorn and ACTION_REMOVE or ACTION_INSERT )
	self:SetActionEnd( CurTime() + duration )
	self:SetNextIdle( 0 )
	self:SetNextPrimaryFire( CurTime() + duration )
	self:SetNextSecondaryFire( CurTime() + duration )
end

function SWEP:SecondaryAttack()
	if CLIENT then return end

	local ply = self:GetOwner()
	scp_513.DropEarplugs( ply, 1 )
	ply:StripWeapon( self:GetClass() ) --? Remove also the immunity, see SWEP:OnRemove
end

function SWEP:Think()
	local pendingAction = self:GetPendingAction()
	if ( pendingAction != ACTION_NONE and CurTime() >= self:GetActionEnd() ) then
		self:SetPendingAction( ACTION_NONE )
		self:SetWorn( pendingAction == ACTION_INSERT )
		if SERVER then scp_513.SetEarplugs( self:GetOwner(), pendingAction == ACTION_INSERT ) end
		if ( pendingAction == ACTION_REMOVE ) then self:SetNextIdle( CurTime() ) end
	end

	local nextIdle = self:GetNextIdle()
	if ( nextIdle > 0 and CurTime() >= nextIdle and not self:GetWorn() ) then
		self:SetNextIdle( 0 )
		self:SendWeaponAnim( ACT_VM_IDLE )
	end
end

if SERVER then
	function SWEP:Equip( newOwner )
		self.EarplugsOwner = newOwner
	end

	--? Whatever the way the player lose the swep, he loses the immunity too
	function SWEP:RemoveImmunity()
		self:SetWorn( false )
		if ( IsValid( self.EarplugsOwner ) ) then
			scp_513.SetEarplugs( self.EarplugsOwner, false )
		end
		self.EarplugsOwner = nil
	end

	function SWEP:OnDrop()
		self:RemoveImmunity()
	end

	function SWEP:OnRemove()
		self:RemoveImmunity()
	end
end

