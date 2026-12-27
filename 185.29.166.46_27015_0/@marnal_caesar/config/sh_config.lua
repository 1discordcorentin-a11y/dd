-- oink.industries
-- lua source: @marnal_caesar/config/sh_config.lua
MarnalCaesar = MarnalCaesar or {}
local radius = (ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)() == "rp_highland_marnalrp" and 15 * 52.5 or 15 / 0.0254
MarnalCaesar.Config = {
Ammo = 18,
Reload = 14,
Damage = 75,
VehicleDamage = 800,
BlastForce = 16000,
MetersPerUnit = 0.0254,
Radius = radius,
BlastVisualScale = .38,
BurstScale = 1,
PushRadiusRatio = 2,
PushSpeed = 620,
PushLift = 250,
CraterRadiusRatio = .25,
ImpactToleranceRatio = (2.5 / 0.0254) / radius,
MaxRange = 16384,
MinRange = 100 / 0.0254,
MaxSpeed = 10000,
MaxFlight = 45,
TraceStep = 0.04,
HullRadius = 3,
SolveInterval = 0.25,
Elevations = {60, 55, 65, 48, 40, 30, 20},
AimRate = 12,
AimTolerance = 1.25,
MaxTraverse = 25,
MaxPitch = 66,
RestElevation = 9.175,
MapSpeed = 1200,
MapDamping = 9,
MinZoom = 1250,
MaxZoom = 10000,
}

