-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mi17md/shared.lua
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Base = "lvs_base_helicopter"

ENT.PrintName = "Mi-17MD (Transport)"

ENT.Category = "Véhicules russes"

ENT.Spawnable           = true
ENT.AdminSpawnable      = false

ENT.HudColor = Color(0,255,0,150)
ENT.HudThirdPerson = true

ENT.MDL = "models/marnal/vehicules/mrp/mi17/cabin.mdl"

ENT.AITEAM = 1

ENT.MaxHealth = 3450
ENT.MaxHealthFuelTank = 300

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
        sound = "sw/mi8/rotor_loop_close.wav",
        sound_int = "sw/mi8/int_engine.wav",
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
        sound = "sw/mi8/rotor_loop_dist.wav",
        sound_int = "sw/mi8/rotor_loop_int.wav",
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

ENT.Mi17Armed = false
ENT.Mi17Mass = 1000

include("sh_doorguns.lua")

function ENT:OnSetupDataTables()
    self:AddDT("Bool", "Hatch")
    self:AddDT("Entity", "FuelTank")
    self:AddDT("Float", "RampMovedAt")
    self:AddDT("Float", "RampMovedFrom")
    if not self.Mi17Armed then return end
    self:AddDT("Entity", "LeftGunnerSeat")
    self:AddDT("Entity", "RightGunnerSeat")
    self:AddDT("Entity", "LeftDoorGun")
    self:AddDT("Entity", "RightDoorGun")
end

function ENT:GetCabinRampFraction(now)
    return math.Approach(self:GetRampMovedFrom(), self:GetHatch() and 1 or 0,
        math.max(0, now - self:GetRampMovedAt()) * .65)
end

function ENT:InitWeapons()
    self.WEAPONS = {[1] = {}}
    self:AddWeapon({
        Icon = Material("marnal_mrp/vehicles/icons/ramp.png"),
        UseableByAI = false,
        Ammo = -1,
        Delay = 1,
        HeatRateUp = 0,
        HeatRateDown = 0,
        StartAttack = function(weapon)
            local vehicle = weapon:GetVehicle()
            if SERVER and IsValid(vehicle) then
                vehicle:SetCabinRamp(not vehicle:GetHatch())
            end
        end
    })
    MarnalHeliFlares.Add(self, Vector(-120, 60, 60))
    if self.Mi17Armed then self:InitDoorGuns() end
    hook.Run("ParadoxMRP:HelicopterWeapons", self)
end

