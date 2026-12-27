-- oink.industries
-- lua source: addons/marnal_serval_lvs/lua/entities/marnal_serval_lvs/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
ENT.Type = "anim"
ENT.Base = "lvs_base_wheeldrive"
ENT.PrintName = "AMF – base roulante"
ENT.Category = "AMF – véhicules LVS"
ENT.VehicleCategory = "AMF – véhicules LVS"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.AITEAM = 2
ENT.SpawnNormalOffset = 24
ENT.EngineCurve = 0.25
ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.2
ENT.TransGears = 5
ENT.TransGearsReverse = 1
ENT.WheelPhysicsMass = 145
ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(48, 0, 28)

ENT.ServalDoors = {
    {name = "doorl", pos = Vector(-6,52,66), travel = -74, seat = 1},
    {name = "doorr", pos = Vector(-6,-51,66), travel = 74, seat = 2},
    {name = "doorb1", pos = Vector(-135,12,68), travel = -90, seat = 7},
    {name = "doorb2", pos = Vector(-135,-10,68), travel = 90, seat = 8},
}

function ENT:InitWeapons()
    self:AddWeapon({
        Name = "Klaxon", Icon = Material("lvs/weapons/horn.png"), Ammo = -1, Delay = 0.5,
        UseableByAI = false, Attack = function() end,
        StartAttack = function(vehicle)
            if IsValid(vehicle.ServalHorn) then vehicle.ServalHorn:Play() end
        end,
        FinishAttack = function(vehicle)
            if IsValid(vehicle.ServalHorn) then vehicle.ServalHorn:Stop() end
        end,
    })
    local spec = self.AMFDefinition and self.AMFDefinition.turret
    if not spec then return end
    for _, gun in ipairs(spec.guns) do
        local cannon = gun.name == "M811"
        local weapon = {
            Name = gun.name, Icon = Material(MarnalPackChemins.Material(cannon and "lvs/weapons/mc.png" or "lvs/weapons/mg.png")),
            Ammo = cannon and 90 or 400, Delay = cannon and 0.25 or 0.11, UseableByAI = false,
            OnThink = function(handler, active)
                local vehicle = handler:GetVehicle()
                if SERVER and active and IsValid(vehicle) then vehicle:AMFAimTurret(handler, gun) end
            end,
            HudPaint = function(handler)
                local vehicle = handler:GetVehicle()
                if not IsValid(vehicle) then return end
                local barrel = vehicle:GetNW2Entity("AMFBarrel")
                if not IsValid(barrel) then return end
                local tip = barrel:LocalToWorld(Vector(unpack(gun.muzzle)))
                local trace = util.TraceLine({start = tip, endpos = tip + barrel:GetForward() * 50000,
                    filter = vehicle:GetCrosshairFilterEnts()})
                local screen = trace.HitPos:ToScreen()
                if not screen.visible then return end
                vehicle:PaintCrosshairOuter(screen, color_white)
                vehicle:LVSPaintHitMarker(screen)
            end,
            FinishAttack = function(handler)
                local vehicle = handler:GetVehicle()
                if not IsValid(vehicle) or not IsValid(vehicle.ServalMGSound) then return end
                vehicle.ServalMGSound:Stop()
                vehicle.ServalMGSound:EmitSound("marnal_serval/m2hb_last.wav")
            end,
            Attack = function(handler)
                if not SERVER then return end
                local vehicle, driver = handler:GetVehicle(), handler:GetDriver()
                if not IsValid(vehicle) or not IsValid(driver) then return end
                local pod = vehicle.AMFGunnerSeat
                if not IsValid(pod) or pod:GetDriver() ~= driver then return end
                local barrel = vehicle.AMFParts[gun.part]
                if not IsValid(barrel) then return end
                local tip = barrel:LocalToWorld(Vector(unpack(gun.muzzle)))
                local chamber = barrel:LocalToWorld(Vector(unpack(gun.chamber)))
                local direction = (tip - chamber):GetNormalized()
                vehicle:LVSFireBullet({Src = tip, Dir = direction, Attacker = driver,
                    Damage = cannon and 55 or 19, Force = cannon and 65 or 28, HullSize = 0, Velocity = 9000,
                    Spread = Vector(.008,.008,.008), TracerName = cannon and "lvs_tracer_autocannon" or "lvs_tracer_yellow_small"})
                local fx = EffectData()
                fx:SetOrigin(tip)
                fx:SetNormal(direction)
                fx:SetEntity(barrel)
                util.Effect("lvs_muzzle", fx)
                net.Start("MarnalServalShotFX")
                    net.WriteEntity(vehicle)
                    net.WriteVector(tip)
                    net.WriteNormal(direction)
                net.SendPVS(tip)
                if IsValid(vehicle.ServalMGSound) then vehicle.ServalMGSound:Play() end
                handler:TakeAmmo(1)
            end,
        }
        self:AddWeapon(weapon, 2)
    end
end

ENT.PrintName = "VBMR-L Serval — Hornet"
ENT.Category = "Véhicules français"
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Spawnable = true
ENT.AMFDefinition = include("definition.lua")
ENT.MDL = ENT.AMFDefinition.body.model
ENT.PhysicsMass = 15000
ENT.EngineTorque = 900
ENT.MaxVelocity = 1200
ENT.FastSteerActiveVelocity = 370
ENT.FastSteerAngleClamp = 9
ENT.FastSteerDeactivationDriftAngle = 18
ENT.MaxHealth = 1500
ENT.SpawnNormalOffset = 10
ENT.EngineSounds = {
    {sound = "marnal_serval/gifu_idle.wav", Volume = .57, Pitch = 84,
        PitchMul = 24, SoundLevel = 76, SoundType = 1},
    {sound = "marnal_serval/gifu_high.wav", Volume = .78, Pitch = 67,
        PitchMul = 60, SoundLevel = 82, UseDoppler = true},
}
ENT.Lights = {
    {Trigger = "main", Sprites = {
        {pos = Vector(112, 39, 32), colorG = 235, colorB = 200},
        {pos = Vector(112, -37, 32), colorG = 235, colorB = 200},
    }, ProjectedTextures = {
        {pos = Vector(112, 39, 32), ang = Angle(3,0,0), shadows = false},
        {pos = Vector(112, -37, 32), ang = Angle(3,0,0), shadows = false},
    }},
    {Trigger = "brake", Sprites = {
        {pos = Vector(-148, 38, 48), colorG = 20, colorB = 12},
        {pos = Vector(-148, -36, 48), colorG = 20, colorB = 12},
    }},
}



ENT.MassCenterOverride = Vector(-14,1,39)
ENT.PhysicsInertia = Vector(30000, 30000, 20000)
ENT.WheelBrakeForce = 1875
ENT.WheelSideForce = 1500
ENT.WheelDownForce = 1500
ENT.MaxVelocityReverse = 265

