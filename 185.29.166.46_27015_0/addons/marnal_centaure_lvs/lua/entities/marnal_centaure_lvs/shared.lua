-- oink.industries
-- lua source: addons/marnal_centaure_lvs/lua/entities/marnal_centaure_lvs/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
ENT.Type = "anim"
ENT.Base = "lvs_base_wheeldrive"
ENT.PrintName = "Centaure — Gendarmerie"
ENT.Category = "Véhicules français"
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Gendarmerie"
ENT.SubCategory = "Gendarmerie"
ENT.Spawnable = true
ENT.MDL = "models/marnal/vehicules/centaure/chassis.mdl"
ENT.AITEAM = 2
ENT.SpawnNormalOffset = 14
-- Conduite LVS : rapport de masses chassis / roues proche des VBMR et VAB du serveur
-- (2 500 / 200), qui roulent proprement. Avec 14 500 kg pour des roues de 140 kg,
-- le solveur Source n'arrivait plus a tenir les contraintes de suspension.
ENT.PhysicsMass = 2550
ENT.MassCenterOverride = Vector(-2,0,42)
ENT.PhysicsInertia = Vector(3366,3366,2040)
ENT.EngineTorque = 250
ENT.EngineCurve = 0.3
ENT.MaxVelocity = 1120
ENT.MaxVelocityReverse = 275
ENT.TransGears = 5
ENT.TransGearsReverse = 1
ENT.MaxHealth = 1450
ENT.WheelPhysicsMass = 194
ENT.WheelBrakeForce = 418
ENT.WheelSideForce = 714
ENT.WheelDownForce = 479
ENT.SteerSpeed = 2.35
ENT.FastSteerActiveVelocity = 480
ENT.FastSteerAngleClamp = 9
ENT.FastSteerDeactivationDriftAngle = 22
ENT.SteerReturnSpeed = 7
ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(108,0,66)
ENT.EngineSounds = {
    {sound = "lvs/vehicles/sherman/eng_idle_loop.wav", Volume = .54, Pitch = 86, PitchMul = 21, SoundLevel = 75, SoundType = 1},
    {sound = "lvs/vehicles/sherman/eng_loop.wav", Volume = .70, Pitch = 75, PitchMul = 55, SoundLevel = 81, UseDoppler = true},
}
ENT.Lights = {
    {Trigger = "main", Sprites = {
        {pos=Vector(140,36,55),colorG=238,colorB=204}, {pos=Vector(140,-36,55),colorG=238,colorB=204}
    }, ProjectedTextures = {
        {pos=Vector(141,36,55),ang=Angle(5,0,0),shadows=false},
        {pos=Vector(141,-36,55),ang=Angle(5,0,0),shadows=false}
    }},
}
-- Roues elargies : seule la largeur (axe Y du modele de roue) change, le diametre reste celui d'origine.
ENT.CentaureEchelleRoue = Vector(1,1.22,1)
function ENT:InitWeapons()
    self:AddWeapon({
        Icon=Material("lvs/weapons/horn.png"), Ammo=-1, Delay=.5, UseableByAI=false,
        Attack=function() end,
        StartAttack=function(ent) if IsValid(ent.HornSND) then ent.HornSND:Play() end end,
        FinishAttack=function(ent) if IsValid(ent.HornSND) then ent.HornSND:Stop() end end,
    })
    local function poste(slot,icone,nom)
        self:AddWeapon({
            Icon=Material(MarnalPackChemins.Material(icone)), Ammo=slot==2 and 120 or 30, Delay=slot==2 and self.CentaureCycleVisuel or 4, UseableByAI=false,
            HeatRateUp=0,
            Attack=function(handler)
                local car=handler:GetVehicle()
                if not IsValid(car) then return end
                if slot==2 then
                    local turret=car:GetNW2Entity("CentaureTourelle")
                    if not IsValid(turret) then return end
                    turret:SetNW2Float("CentaureImpulsionCanon",CurTime())
                    turret:EmitSound("weapons/ar2/fire1.wav",82,96,.7)
                    local tip=turret:GetAttachment(turret:LookupAttachment("repere_mobile"))
                    if tip then
                        handler:LVSFireBullet({
                            Src=tip.Pos, Dir=tip.Ang:Forward(), Attacker=handler:GetDriver(),
                            Velocity=9000, Damage=16, HullSize=0,
                        })
                        handler:TakeAmmo(1)
                        local fx=EffectData()
                        fx:SetOrigin(tip.Pos)
                        fx:SetNormal(tip.Ang:Forward())
                        fx:SetEntity(turret)
                        util.Effect("lvs_muzzle",fx,true,true)
                    end
                end
            end,
            StartAttack=slot==3 and function(handler)
                local car=handler:GetVehicle()
                if IsValid(car) and CurTime()>=(car.ProchaineFumeeVisuelle or 0) and IsValid(car:LancerFumigene()) then
                    handler:TakeAmmo(1)
                end
            end or nil,
            HudPaint=function(ent,X,Y,ply)
                local base=ply:lvsGetVehicle()
                if IsValid(base) and base.DessinerPoste then base:DessinerPoste(slot,nom,ply) end
            end,
        },slot)
    end
    poste(2,"lvs/weapons/mg.png","MITRAILLEUSE")
    poste(3,"lvs/weapons/smoke_launcher.png","FUMIGÈNES")
end


ENT.CentaureElevationRepos = -2.60602

ENT.CentaureCycleVisuel = 0.21

ENT.CentaureGyrophares={
    {pos=Vector(31.47898,35.47758,119.31621),scale=0.57961},
    {pos=Vector(31.47861,0.02744,119.26464),scale=0.75586},
    {pos=Vector(31.47739,-35.82510,119.31562),scale=0.58163},
    {pos=Vector(-140.35500,-0.17000,134.03848),scale=0.77073},
}

