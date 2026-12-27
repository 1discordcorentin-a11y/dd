-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_caesar/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Artillerie"
ENT.SubCategory = "Artillerie"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] CAESAR — France"
ENT.MarnalArtillery = true
ENT.MarnalNation = "fr"
ENT.MarnalSkin = 0

ENT.Category = "Véhicules français"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false
ENT.SpawnNormalOffset = 40

ENT.MDL = "models/marnal/vehicules/mrp/062e7a85677fda84c7959bdb.mdl"
ENT.MDL_DESTROYED = "models/marnal/vehicules/mrp/8328df6a9a312acd38f10e16.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 885
ENT.MaxVelocityReverse = 200
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.35
ENT.EngineTorque = 90
ENT.EngineIdleRPM = 1500
ENT.EngineMaxRPM = 3000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "Supports" )
	self:AddDT( "Bool", "HowitzerActive" )
end

function ENT:InitWeapons()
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
	weapon.Icon = Material("marnal_mrp/vehicles/icons/supports.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.StartAttack = function( ent )
		if not IsValid(self.SupportEntR) or not IsValid(self.SupportEntL) then return end
		if self:GetSupports() then
			self:EmitSound("sw/misc/switch_off.mp3")
			self:SetSupports(false)
			if SERVER then
				MarnalCaesar.OnSupportsRetracted(self)
				MarnalCaesar.ApplySupportPhysics(self, false)
			end
		else
			self:EmitSound("sw/misc/switch_on.mp3")
			self:SetSupports(true)
			if SERVER then MarnalCaesar.ApplySupportPhysics(self, true) end
		end
	end
	self:AddWeapon( weapon )
	
	local howitzer={}
 howitzer.Icon=Material("marnal/vehicules/mrp/icons/shell_he") howitzer.Ammo=MarnalCaesar.Config.Ammo howitzer.Delay=.25
 howitzer.UseableByAI=false
 howitzer.Attack=function(ent) if SERVER then MarnalCaesar.Fire(self,ent) end end
 howitzer.OnThink=function(ent,active) if SERVER then MarnalCaesar.Update(self,ent,active) end end
 howitzer.HudPaint=function() MarnalCaesar.HUD(self) end
 howitzer.CalcView=function(ent,ply,pos,angles,fov,pod) return MarnalCaesar.View(self,ply,pos,angles,fov,pod) end
	self:AddWeapon( howitzer, 2 )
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
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-98.4,-38.65,27.85), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-98.4,38.65,27.85), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(-98.4,-41.65,27.85), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(181.6,-41,35.4), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(107.2,-45.4,36.85), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(-98.4,41.65,27.85), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(181.6,41,35.4), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(107.2,45.4,36.85), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}

if CLIENT then
    function ENT:NextWeapon()
        if LocalPlayer():GetVehicle() == self:GetGunnerSeat() then return end
        baseclass.Get("lvs_base").NextWeapon(self)
    end

    function ENT:PrevWeapon()
        if LocalPlayer():GetVehicle() == self:GetGunnerSeat() then return end
        baseclass.Get("lvs_base").PrevWeapon(self)
    end
end
ENT.SteerSpeed = 1.7
ENT.SteerReturnSpeed = 5.5
ENT.FastSteerActiveVelocity = 420
ENT.FastSteerAngleClamp = 7
ENT.ThrottleRate = 1.85
ENT.MarnalDrivingCategory = "Camion d’artillerie"

