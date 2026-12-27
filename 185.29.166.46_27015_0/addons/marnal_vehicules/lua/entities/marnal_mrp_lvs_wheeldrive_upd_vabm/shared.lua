-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_upd_vabm/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "marnal_mrp_lvs_wheeldrive_upd_vab127"

ENT.PrintName = "VAB Med"

ENT.Category = "Véhicules français"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/77ca2aeb24e63ef39a0c10f0.mdl"

ENT.MaxHealth = 800

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Int", "DoorMode" )

end

function ENT:InitWeapons()
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/horn.png")
	weapon.Ammo = -1
	weapon.Delay = 0.5
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Stop()
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/driver_visor.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnThink = function( ent )
		local DoorMode = self:GetDoorMode()
		local TargetValue = DoorMode >= 1 and 1 or 0
		self.SDsm = isnumber( self.SDsm ) and (self.SDsm + math.Clamp((TargetValue - self.SDsm) * 5,-1,2) * FrameTime() ) or 0
		self:SetPoseParameter("windshield", self.SDsm )
	end

	weapon.StartAttack = function( ent )
		local T = CurTime()

		if (ent.NextDoor or 0) > T then return end

		local DoorMode = ent:GetDoorMode() + 1

		ent:SetDoorMode( DoorMode )
			
		if DoorMode == 1 then
		end
			
		if DoorMode == 2 then
			ent:SetDoorMode( 0 )
		end
	end
	self:AddWeapon( weapon )

end
ENT.MaxVelocity = 1010
ENT.MaxVelocityReverse = 265
ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.1
ENT.FastSteerActiveVelocity = 480
ENT.FastSteerAngleClamp = 9
ENT.ThrottleRate = 2.45
ENT.MarnalDrivingCategory = "Véhicule blindé de transport de troupe"

