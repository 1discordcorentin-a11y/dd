-- oink.industries
-- lua source: @marnal_heli_gun/sh_flares.lua

MarnalHeliFlares = MarnalHeliFlares or {}
local FLARES = MarnalHeliFlares
FLARES.Ammo = 64
FLARES.Speed = 700


function FLARES.Fire(vehicle, weapon, origin)
local lateral = vehicle:LocalToWorld(Vector(0, 1, 0)) - vehicle:GetPos()
local fired = 0
for _, side in ipairs({1, -1}) do
if weapon:GetAmmo() <= fired then break end
local pos = vehicle:LocalToWorld(Vector(origin.x, origin.y * side, origin.z))
if IsValid(vehicle:CreateFlare(pos, lateral * side, FLARES.Speed)) then fired = fired + 1 end
end
if fired == 0 then return end

vehicle:SetMissileNoTarget(1)
vehicle:EmitSound("sw/misc/flr_" .. math.random(1, 3) .. ".wav")
weapon:TakeAmmo(fired)
end


function FLARES.Add(vehicle, origin)
vehicle:AddWeapon({
Icon = Material("marnal_mrp/vehicles/icons/flares.png"),
Ammo = FLARES.Ammo,
Delay = 0.25,
HeatRateUp = 1.5,
HeatRateDown = 0.75,
UseableByAI = false,
Attack = function(weapon) FLARES.Fire(vehicle, weapon, origin) end,
})
end

