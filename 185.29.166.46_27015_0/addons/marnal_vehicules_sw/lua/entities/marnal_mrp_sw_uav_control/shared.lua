-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_uav_control/shared.lua
ENT.Base = "lvs_base_wheeldrive_trailer"

ENT.PrintName = "[LVS] UAV Control"

ENT.Category = "Véhicules autres - Véhicules"

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/b3dc4c02c7a8f8fffd37b069.mdl"

ENT.AITEAM = 0

ENT.MaxHealth = 250

function ENT:CalcMainActivity( ply )
	if ply ~= self:GetDriver() then return self:CalcMainActivityPassenger( ply ) end

	if ply.m_bWasNoclipping then 
		ply.m_bWasNoclipping = nil 
		ply:AnimResetGestureSlot( GESTURE_SLOT_CUSTOM ) 
		
		if CLIENT then 
			ply:SetIK( true )
		end 
	end 

	ply.CalcIdeal = ACT_STAND
	ply.CalcSeqOverride = ply:LookupSequence( "cidle_knife" )

	return ply.CalcIdeal, ply.CalcSeqOverride
end

