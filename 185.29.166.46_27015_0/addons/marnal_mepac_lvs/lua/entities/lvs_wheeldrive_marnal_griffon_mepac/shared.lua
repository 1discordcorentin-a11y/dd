-- oink.industries
-- lua source: addons/marnal_mepac_lvs/lua/entities/lvs_wheeldrive_marnal_griffon_mepac/shared.lua
ENT.Type = "anim"
ENT.Base = "lvs_base_wheeldrive"
ENT.PrintName = "VBMR Griffon MEPAC"
ENT.Category = "Véhicules français"
ENT.VehicleCategory = ENT.Category
ENT.VehicleSubCategory = "Véhicules"
ENT.Spawnable = true
ENT.Instructions = "Place 3 : Zoom LVS pour ouvrir la tablette. POWER démarre ou arrête le déploiement."
ENT.MarnalArtillery = true
ENT.ConsoleVehicleName = "MEPAC"
ENT.ConsoleTitle = "GRIFFON MEPAC  /  CONDUITE DE TIR"
ENT.ConsoleSectorOffset = 180
ENT.ConsoleSectorLabel = "ARRIÈRE"
ENT.ConsoleHalfArc = 135
ENT.ConsoleMaxMeters = 250
ENT.MDL = "models/marnal/vehicules/mepac/griffon_mepac.mdl"
ENT.AITEAM = 2
ENT.SpawnNormalOffset = 12

-- Conduite LVS : meme recette que les VBMR / VAB du serveur (chassis 2 500, roues 200),
-- adaptee au poids du MEPAC. L'ancien reglage (18 000 kg, moyeux de 1 200 kg et
-- contraintes ajoutees) faisait lutter le solveur Source contre la suspension LVS.
ENT.PhysicsMass = 3800
ENT.PhysicsInertia = Vector(5016,5016,3040)
ENT.EngineTorque = 500
ENT.EngineCurve = 0.3
ENT.TransGears = 4
ENT.TransGearsReverse = 1
ENT.MaxVelocity = 1050
ENT.MaxVelocityReverse = 265
ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.1
ENT.FastSteerActiveVelocity = 420
ENT.FastSteerAngleClamp = 9
ENT.FastSteerDeactivationDriftAngle = 18
ENT.WheelPhysicsMass = 289
ENT.WheelBrakeForce = 623
ENT.WheelSideForce = 1064
ENT.WheelDownForce = 714
ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(88, 0, 40)
ENT.EngineSounds = {
    {sound = "lvs/vehicles/sherman/eng_idle_loop.wav", Volume = .57, Pitch = 84,
        PitchMul = 24, SoundLevel = 76, SoundType = 1},
    {sound = "lvs/vehicles/sherman/eng_loop.wav", Volume = .78, Pitch = 67,
        PitchMul = 60, SoundLevel = 82, UseDoppler = true},
}

local leftLight = Vector(104.71, 40.58, 41.75)
local rightLight = Vector(104.71, -37.28, 41.79)
ENT.Lights = {
    {Trigger = "main", Sprites = {
        {pos = leftLight, colorG = 235, colorB = 200},
        {pos = rightLight, colorG = 235, colorB = 200},
    }, ProjectedTextures = {
        {pos = leftLight, ang = Angle(3, 0, 0), shadows = false},
        {pos = rightLight, ang = Angle(3, 0, 0), shadows = false},
    }},
}

-- Pod positions follow the cushions of the four visible chairs and account
-- for the different GMod driver and passenger poses.
ENT.SeatLayout = {
    {pos = Vector(-15.519, 31.924, 58.219), yaw = -90, exit = Vector(7.5, 104, 4)},
    {pos = Vector(-8.861, -28.637, 62.649), yaw = -90, exit = Vector(7.5, -104, 4)},
    {pos = Vector(-157.608, -15.032, 58.430), yaw = .0524, model = "models/marnal/vehicules/mepac/support_place3.mdl", exit = Vector(-228.4, -16, 4)},
}

-- The display is mounted on the chassis, facing the third seat.
local operator = ENT.SeatLayout[3]
local seatAngles = Angle(0, operator.yaw, 0)
ENT.ConsoleFootPosition = Vector(-157.62, 7.5, 43.13)
ENT.ConsoleMountPosition = ENT.ConsoleFootPosition + Vector(0, -10.53, 32.30)
ENT.ConsoleEyePosition = LocalToWorld(Vector(0, -12, 26), angle_zero, operator.pos, seatAngles)
ENT.ConsoleMountYaw = operator.yaw + 90

function ENT:OnSetupDataTables()
    self:AddDT("Float", "PresentationStart")
    self:AddDT("Entity", "GunnerSeat")
    self:AddDT("Bool", "Supports")
end

function ENT:InitWeapons()
    if not MarnalCaesar then return end
    self:AddWeapon({
        Icon = Material("marnal/vehicules/mrp/icons/shell_he"),
        Ammo = MarnalCaesar.Config.Ammo,
        UseableByAI = false,
        Attack = function() end,
        CalcView = function(_, ply, pos, angles, fov, pod)
            return MarnalCaesar.View(self, ply, pos, angles, fov, pod)
        end,
    }, 3)
end

