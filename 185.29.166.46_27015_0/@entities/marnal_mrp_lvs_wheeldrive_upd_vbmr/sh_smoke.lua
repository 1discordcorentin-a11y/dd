-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_upd_vbmr/sh_smoke.lua

local pivot = Vector(51.528816, -24.996199, 114.255074)
local pairsBySlot = {
{Vector(16.2491, -18.6577, -2.9858), Vector(16.0917, 18.8148, -3.2997)},
{Vector(20.4654, -14.2862, -2.9858), Vector(20.4575, 14.4406, -2.9786)},
{Vector(23.4714, -9.0073, -2.9858), Vector(23.6192, 8.7062, -2.9858)},
{Vector(24.9060, -3.5934, -2.9858), Vector(24.9822, 3.2584, -2.9858)}
}

local mouthAxes = {
{Vector(0.6408979, -0.7610662, 0.1001403), Vector(0.6211190, 0.7814078, 0.0601083)},
{Vector(0.8007611, -0.5905613, 0.1000951), Vector(0.7883070, 0.6086927, 0.0898071)},
{Vector(0.9196322, -0.3798481, 0.0999600), Vector(0.9357056, 0.3384467, 0.0995431)},
{Vector(0.9819659, -0.1603210, 0.1002006), Vector(0.9889128, 0.1098792, 0.0998902)},
}
local flight = SERVER and include("marnal_mrp/vehicles/sv_smoke_flight.lua")

function ENT:GriffonSmokeWeapon()
local weapon = {
Icon = Material("lvs/weapons/smoke_launcher.png"),
Ammo = #pairsBySlot,
Delay = 0.9,
HeatRateUp = 0,
HeatRateDown = 0,
UseableByAI = false
}

function weapon.Attack(handler)
if not SERVER then return end
local vehicle = handler:GetVehicle()
local remaining = handler:GetAmmo()
local slot = #pairsBySlot - remaining + 1
local mouths = pairsBySlot[slot]
if not IsValid(vehicle) or not mouths then return end
local sight = vehicle:GetAttachment(vehicle:LookupAttachment("muzzle_m2"))
if not sight then return end
local heading = Angle(0, vehicle:WorldToLocalAngles(sight.Ang).y, 0)
local mark, filter = flight.Aim(vehicle, sight)
local spawned = {}
for i, offset in ipairs(mouths) do
local localMouth = LocalToWorld(offset, angle_zero, pivot, heading)
local position = vehicle:LocalToWorld(localMouth)
local side = i == 1 and 1 or -1
local spread = math.Clamp(position:Distance(mark) * .045, 4, 24)
local target = mark + sight.Ang:Right() * (spread * side)
local axisTip = LocalToWorld(offset + mouthAxes[slot][i], angle_zero, pivot, heading)
local direction = (vehicle:LocalToWorld(axisTip) - position):GetNormalized()
local item = ents.Create("lvs_item_smoke")
if IsValid(item) then
item:SetPos(position)
item:SetAngles(direction:Angle())
item:SetOwner(vehicle)
item:Spawn()
item:SetModel("models/marnal/vehicules/mrp/griffon_smoke_cartridge.mdl")
if IsValid(item.TrailEntity) then item.TrailEntity:Remove() end
item.TrailEntity = util.SpriteTrail(item, 0, Color(120, 120, 120, 85), false,
1.5, 6, 0.13, 0.5 / (1.5 + 6), "trails/smoke")
item:Activate()
flight.Start(item, position, direction, target, filter, false)
spawned[#spawned + 1] = item
end
end
if #spawned ~= 2 then
for _, item in ipairs(spawned) do item:Remove() end
return
end
handler:TakeAmmo(1)
vehicle:SetNW2Int("GriffonSmokePairsSpent", #pairsBySlot - handler:GetAmmo())
vehicle:EmitSound("lvs/smokegrenade.wav")
end
return weapon
end

if SERVER then
function ENT:WeaponRestoreAmmo()
local changed = baseclass.Get("lvs_base").WeaponRestoreAmmo(self)
if changed then self:SetNW2Int("GriffonSmokePairsSpent", 0) end
return changed
end
end

