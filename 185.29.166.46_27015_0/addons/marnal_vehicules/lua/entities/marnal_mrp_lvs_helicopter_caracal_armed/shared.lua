-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_helicopter_caracal_armed/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Base = "lvs_base_helicopter"

ENT.PrintName = "H225M Caracal (Armed)"

ENT.Category = "Véhicules français"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/1dc463327ddab7d83b029414.mdl"
ENT.GibModels = {
	"models/gibs/helicopter_brokenpiece_01.mdl",
	"models/gibs/helicopter_brokenpiece_02.mdl",
	"models/gibs/helicopter_brokenpiece_03.mdl",
	"models/combine_apc_destroyed_gib02.mdl",
	"models/combine_apc_destroyed_gib04.mdl",
	"models/combine_apc_destroyed_gib05.mdl",
	"models/props_c17/trappropeller_engine.mdl",
	"models/gibs/airboat_broken_engine.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 3450

ENT.MaxVelocity = 1500

ENT.ThrustUp = 1
ENT.ThrustDown = 0.8
ENT.ThrustRate = 1

ENT.ThrottleRateUp = 0.2
ENT.ThrottleRateDown = 0.2

ENT.TurnRatePitch = 0.75
ENT.TurnRateYaw = 1
ENT.TurnRateRoll = 0.75

ENT.ForceLinearDampingMultiplier = 1.5

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.EngineSounds = {
	{
		sound = "^tom/helicopteres/caracal/engine.wav",
		sound_int = "lvs/vehicles/helicopter/loop_interior.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 125,
		UseDoppler = true,
	},
	{
		sound = "^tom/helicopteres/caiman/engine.wav",
		sound_int = "",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 125,
		UseDoppler = true,
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Entity", "RightGunnerSeat" )
	self:AddDT( "Bool", "RearHatch" )
end

local magSight = Vector(-53, 0, 7.3)

local function isFreeLooking(weapon)
	local driver = weapon:GetDriver()
	return IsValid(driver) and driver:lvsKeyDown("FREELOOK")
end

function ENT:SetPoseParameterMGl( weapon )
	if isFreeLooking(weapon) then return end
	local Ang = MarnalHeliGun.GetDoorAim(weapon)
	MarnalHeliGun.SetPose(self, "mg_left_yaw", -Ang.y )
	MarnalHeliGun.SetPose(self, "mg_left_pitch", -Ang.p )
end

function ENT:SetPoseParameterMGr( weapon )
	if isFreeLooking(weapon) then return end
	local Ang = MarnalHeliGun.GetDoorAim(weapon)
	MarnalHeliGun.SetPose(self, "mg_right_yaw", -Ang.y )
	MarnalHeliGun.SetPose(self, "mg_right_pitch", -Ang.p )
end

function ENT:InitWeapons()

	local COLOR_RED = Color(255,0,0,255)
	local COLOR_WHITE = Color(255,255,255,255)
	self.LeftGunAngleRange = 30
	self.RightGunAngleRange = 30
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/belt.png")
	weapon.Ammo = -1
	weapon.Delay = 0.1
	weapon.HeatRateUp = 0.1
	weapon.HeatRateDown = 0.32
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_l" )
		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		if isFreeLooking(ent) then
			if IsValid( base.SNDTurretLeft ) then
				base.SNDTurretLeft:Stop()
			end

			return true
		else
			if IsValid( base.SNDTurretLeft ) then
				base.SNDTurretLeft:Play()
			end
		end

		local pitch = -MarnalHeliGun.PoseDegrees(base, "mg_left_pitch")
		local yaw = 90 - MarnalHeliGun.PoseDegrees(base, "mg_left_yaw")
		local direction = base:LocalToWorldAngles(Angle(pitch, yaw, 0)):Forward()

		local effectdata = EffectData()
		effectdata:SetOrigin( Muzzle.Pos )
		effectdata:SetNormal( direction )
		effectdata:SetEntity( base )
		util.Effect( "lvs_muzzle", effectdata )

		local bullet = {}
		bullet.Src = Muzzle.Pos
		bullet.Dir = direction
		bullet.Spread 	= Vector( 0.015,  0.015, 0 )
		bullet.MarnalHeliTracer = "lvs_tracer_autocannon"
		bullet.Force	= 1500
		bullet.HullSize 	= 7.5
		bullet.Damage	= 5
		bullet.Velocity = 30000	
		bullet.Attacker 	= ent:GetDriver()
		MarnalHeliGun.Fire(ent, bullet, self)

		ent:TakeAmmo()
	end
	weapon.StartAttack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not IsValid( base.SNDTurretLeft ) then return end

		base.SNDTurretLeft:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not IsValid( base.SNDTurretLeft ) then return end

		base.SNDTurretLeft:Stop()
	end
	weapon.OnOverheat = function( ent ) ent:EmitSound("weapons/ar2/ar2_reload_push.wav") end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		base:SetPoseParameterMGl( ent )
	end
	weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
		local base = ent:GetVehicle()

		if not IsValid( base ) then 
			return LVS:CalcView( ent, ply, pos, angles, fov, pod )
		end

		local TargetZoom = ply:lvsKeyDown( "ZOOM" ) and 1 or 0

		ent.smZoom = ent.smZoom and (ent.smZoom + (TargetZoom - ent.smZoom) * RealFrameTime() * 10) or 0

		if pod:GetThirdPersonMode() then
			pos = pos + base:GetUp() * 1
		else
			local ID = base:LookupAttachment( "muzzle_l" )
			local MG = base:GetAttachment( ID )

			if MG then
				pos = MG.Pos + MG.Ang:Forward() * (-60 - 4.5 * ent.smZoom) - MG.Ang:Right() * (10 - 1.5* ent.smZoom)
			end
		end

		return LVS:CalcView( base, ply, pos, angles, fov, pod )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local LeftGunInRange = ent:AngleBetweenNormal( ent:GetAimVector(), ent:GetForward() ) < base.LeftGunAngleRange

		local Col = LeftGunInRange and COLOR_WHITE or COLOR_RED

		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen() 

		base:PaintCrosshairCenter( Pos2D, Col )
		base:PaintCrosshairOuter( Pos2D, Col )
		base:LVSPaintHitMarker( Pos2D )
	end
	MarnalHeliGun.Configure(weapon, self, {attachment = "muzzle_l", yawPose = "mg_left_yaw", pitchPose = "mg_left_pitch", baseYaw = 90, directSight = magSight})
	self:AddWeapon( weapon, 3 )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/belt.png")
	weapon.Ammo = -1
	weapon.Delay = 0.1
	weapon.HeatRateUp = 0.1
	weapon.HeatRateDown = 0.32
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_r" )
		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		if isFreeLooking(ent) then
			if IsValid( base.SNDTurretRight ) then
				base.SNDTurretRight:Stop()
			end

			return true
		else
			if IsValid( base.SNDTurretRight ) then
				base.SNDTurretRight:Play()
			end
		end

		local pitch = -MarnalHeliGun.PoseDegrees(base, "mg_right_pitch")
		local yaw = -90 - MarnalHeliGun.PoseDegrees(base, "mg_right_yaw")
		local direction = base:LocalToWorldAngles(Angle(pitch, yaw, 0)):Forward()

		local effectdata = EffectData()
		effectdata:SetOrigin( Muzzle.Pos )
		effectdata:SetNormal( direction )
		effectdata:SetEntity( base )
		util.Effect( "lvs_muzzle", effectdata )

		local bullet = {}
		bullet.Src = Muzzle.Pos
		bullet.Dir = direction
		bullet.Spread 	= Vector( 0.015,  0.015, 0 )
		bullet.MarnalHeliTracer = "lvs_tracer_autocannon"
		bullet.Force	= 1500
		bullet.HullSize 	= 7.5
		bullet.Damage	= 5
		bullet.Velocity = 30000	
		bullet.Attacker 	= ent:GetDriver()
		MarnalHeliGun.Fire(ent, bullet, self)

		ent:TakeAmmo()
	end
	weapon.StartAttack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not IsValid( base.SNDTurretRight ) then return end

		base.SNDTurretRight:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not IsValid( base.SNDTurretRight ) then return end

		base.SNDTurretRight:Stop()
	end
	weapon.OnOverheat = function( ent ) ent:EmitSound("weapons/ar2/ar2_reload_push.wav") end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		base:SetPoseParameterMGr( ent )
	end
	weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
		local base = ent:GetVehicle()

		if not IsValid( base ) then 
			return LVS:CalcView( ent, ply, pos, angles, fov, pod )
		end

		local TargetZoom = ply:lvsKeyDown( "ZOOM" ) and 1 or 0

		ent.smZoom = ent.smZoom and (ent.smZoom + (TargetZoom - ent.smZoom) * RealFrameTime() * 10) or 0

		if pod:GetThirdPersonMode() then
			pos = pos + base:GetUp() * 1
		else
			local ID = base:LookupAttachment( "muzzle_r" )
			local MG = base:GetAttachment( ID )

			if MG then
				pos = MG.Pos + MG.Ang:Forward() * (60 + 4.5 * ent.smZoom) - MG.Ang:Right() * (10 - 1.5* ent.smZoom)
			end
		end

		return LVS:CalcView( base, ply, pos, angles, fov, pod )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local RightGunInRange = ent:AngleBetweenNormal( ent:GetAimVector(), ent:GetForward() ) < base.RightGunAngleRange

		local Col = RightGunInRange and COLOR_WHITE or COLOR_RED

		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen() 

		base:PaintCrosshairCenter( Pos2D, Col )
		base:PaintCrosshairOuter( Pos2D, Col )
		base:LVSPaintHitMarker( Pos2D )
	end
	MarnalHeliGun.Configure(weapon, self, {attachment = "muzzle_r", yawPose = "mg_right_yaw", pitchPose = "mg_right_pitch", baseYaw = -90, directSight = magSight})
	self:AddWeapon( weapon, 4 )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/gunship_reardoor.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.StartAttack = function( ent )
		local T = CurTime()

		if (ent.NextDoor or 0) > T then return end

		ent.NextDoor = T + 1

		local ToggleHatch = not ent:GetRearHatch()

		ent:SetRearHatch( ToggleHatch )
		
		if ToggleHatch then
			ent:EmitSound( "lvs/vehicles/laat/door_open.wav" )
		else
			ent:EmitSound( "lvs/vehicles/laat/door_close.wav" )
		end
	end

	self:AddWeapon( weapon )
	MarnalHeliFlares.Add( self, Vector(-110,60,60) )
	hook.Run( "ParadoxMRP:HelicopterWeapons", self )
end

ENT.MarnalHelicopterHUD = true

