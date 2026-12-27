-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_kamaz63968_cargo/shared.lua
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
local MARNAL_MATERIAL_1 = Material("marnal_mrp/vehicles/icons/airdrop.png")

ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] Kamaz-63968 (Cargo)"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/d33de019420593767dc015ac.mdl"

ENT.AITEAM = 1

ENT.MaxVelocity = 950
ENT.MaxVelocityReverse = 215
ENT.MaxHealth = 1500

ENT.EngineCurve = 0.45
ENT.EngineTorque = 116
ENT.EngineIdleRPM = 2500
ENT.EngineMaxRPM = 5000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(155,0,65)

--Pylons
ENT.Pylons = {
	Vector(0,0,68.3),
	Vector(-84,0,68.3),
}

function ENT:InitWeapons()
	local airdrop = {}
	airdrop.Icon = MARNAL_MATERIAL_1
	airdrop.Ammo = 2
	airdrop.Delay = 0.25
	airdrop.HeatRateUp = 0
	airdrop.HeatRateDown = 0
	airdrop.Attack = function( ent )
		local ammo = ent:GetAmmo()
				if istable( self.Cargo ) then
			local oldairdrop = self.Cargo[ammo]
			if not IsValid(oldairdrop) then return end
			local airdrop = ents.Create("lvs_item_ammocrate")
			if not IsValid(airdrop) then return end
			airdrop:SetPos(self:LocalToWorld(Vector(-180,0,60)))
			airdrop:SetAngles(oldairdrop:GetAngles())
			airdrop:Spawn()
			airdrop:Activate()
			oldairdrop:SetNoDraw(true)
			ent:TakeAmmo(1)
		end
	end
	self:AddWeapon( airdrop, 2 )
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
			{ pos = Vector(163,35.65,44), colorA = 150 },
			{ pos = Vector(163,-35.65,44), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(163,35.65,44), colorA = 150 },
			{ pos = Vector(163,-35.65,44), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(165.7,29.8,42), colorA = 150 },
			{ pos = Vector(165.7,-29.8,42), colorA = 150 },
			{ pos = Vector(160,-27.13,38), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(165.7,29.8,42), colorA = 150 },
			{ pos = Vector(165.7,-29.8,42), colorA = 150 },
			{ pos = Vector(160,-27.13,38), colorA = 150 },
		},
	},
	{
		Trigger = "fog",
		Sprites = {
			{ pos = Vector(157,33.7,113.7), colorA = 150 },
			{ pos = Vector(167.6,0,111.9), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(167.6,-3.43,111.9), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(167.6,3.43,111.9), colorG = 150, colorB = 0, colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(157,33.7,113.7), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-120.4,-25.5,38.25), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-120.4,25.5,38.25), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-120.4,-35.4,38.25), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-120.4,35.4,38.25), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(-120.4,-38.8,38.25), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-100.9,-45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-9.3,-45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(85.75,-45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.4,-47.15,48.55), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.4,-47.15,48.55), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.5,-29.8,43.65), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(-120.4,38.8,38.25), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-100.9,45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-9.3,45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(85.75,45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.5,29.8,43.65), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}
ENT.SteerSpeed = 1.95
ENT.SteerReturnSpeed = 6.0
ENT.FastSteerActiveVelocity = 445
ENT.FastSteerAngleClamp = 8
ENT.ThrottleRate = 2.05
ENT.MarnalDrivingCategory = "Camion"

