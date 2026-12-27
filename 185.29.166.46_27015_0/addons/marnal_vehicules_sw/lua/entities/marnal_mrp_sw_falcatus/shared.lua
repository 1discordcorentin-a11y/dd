-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_falcatus/shared.lua
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
local MARNAL_MATERIAL_1 = Material("lvs/weapons/horn.png")
local MARNAL_MATERIAL_2 = Material("lvs/weapons/smoke_launcher.png")

ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] ZIL Falcatus"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/e2a35345ce5f759f675798aa.mdl"

ENT.AITEAM = 1

--damage system
ENT.DSArmorIgnoreForce = 500

ENT.MaxVelocity = 1130
ENT.MaxVelocityReverse = 305
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 125
ENT.EngineIdleRPM = 2500
ENT.EngineMaxRPM = 3000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = MARNAL_MATERIAL_1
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

	local smoke = {}
	smoke.Icon = MARNAL_MATERIAL_2
	smoke.Ammo = 8
	smoke.Delay = 0.5
	smoke.HeatRateUp = 0
	smoke.HeatRateDown = 0
	smoke.Attack = function( ent )
		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 8 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke1 ) then return end
		self.SNDSmoke1:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 1,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)

		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 8 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke1 ) then return end
		self.SNDSmoke1:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 1,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)
	end
	self:AddWeapon( smoke )
end

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/222/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 65,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/222/eng_loop.wav",
		Volume = 1,
		Pitch = 50,
		PitchMul = 100,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(99,-26,44), colorA = 150 },
			{ pos = Vector(99,26,44), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(99,-26,44), ang = Angle(0,0,0), colorA = 150 },
			{ pos = Vector(99,26,44), ang = Angle(0,0,0), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(99,-26,44), colorA = 150 },
			{ pos = Vector(99,26,44), colorA = 150 },
			{ pos = Vector(-2.35,-39.75,90.3), colorA = 150 },
			{ pos = Vector(-2.35,39.75,90.3), colorA = 150 },
			{ pos = Vector(-89,-48.5,87.6), colorA = 150 },
			{ pos = Vector(-89,48.5,87.6), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(99,-26,44), ang = Angle(0,0,0), colorA = 150 },
			{ pos = Vector(99,26,44), ang = Angle(0,0,0), colorA = 150 },
			{ pos = Vector(-2.35,-39.75,90.3), ang = Angle(0,-45,0), colorA = 150 },
			{ pos = Vector(-2.35,39.75,90.3), ang = Angle(0,45,0), colorA = 150 },
			{ pos = Vector(-89,-48.5,87.6), ang = Angle(0,-125,0), colorA = 150 },
			{ pos = Vector(-89,48.5,87.6), ang = Angle(0,125,0), colorA = 150 },
		},
	},
	{
		Trigger = "fog",
		Sprites = {
			{ pos = Vector(98.35,-10.55,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,-8.45,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,-6.325,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,-4.2,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,-2.1,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,0,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,10.55,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,8.45,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,6.325,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,4.2,56), width = 10, height = 10, colorA = 200 },
			{ pos = Vector(98.35,2.1,56), width = 10, height = 10, colorA = 200 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-102.7,18,33.6), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-102.7,-18,33.6), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-104.6,37,34.7), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-104.6,-37,34.7), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(101,-26.25,41), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(38.7,-40.75,49.65), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-94.3,-43.7,51), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-102.7,-22,33.7), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(101,26.25,41), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(38.7,40.75,49.65), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-94.3,43.7,51), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-102.7,22,33.7), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}
ENT.SteerSpeed = 3.0
ENT.SteerReturnSpeed = 8.1
ENT.FastSteerActiveVelocity = 540
ENT.FastSteerAngleClamp = 11
ENT.ThrottleRate = 3.05
ENT.MarnalDrivingCategory = "Véhicule léger blindé"

