-- oink.industries
-- lua source: @entities/marnal_mrp_sw_mi17md/sh_doorguns.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
ENT.Mi17Stations = {
{
side = 1, yaw = 90, index = 3,
seatPosition = Vector(91.5, 14, 48), seatAngle = Angle(0, 0, 0),
pivot = Vector(91.5, 40.5, 65),
seatSetter = "SetLeftGunnerSeat", gunSetter = "SetLeftDoorGun", gunGetter = "GetLeftDoorGun"
},
{
side = -1, yaw = -90, index = 4,
seatPosition = Vector(91.5, -14, 48), seatAngle = Angle(0, 180, 0),
pivot = Vector(91.5, -40.5, 65),
seatSetter = "SetRightGunnerSeat", gunSetter = "SetRightDoorGun", gunGetter = "GetRightDoorGun"
}
}

local muzzleOffset = Vector(19.34, 0, 1.29)

local gunnerEye = Vector(-17.5, 0, 4.15)

function ENT:GetDoorGunMuzzle(gun)
if not IsValid(gun) then return end
return {Pos = gun:LocalToWorld(muzzleOffset), Ang = gun:GetAngles()}
end

function ENT:UpdateDoorGun(weapon, station, gun)
local driver = weapon:GetDriver()
if IsValid(driver) and driver:lvsKeyDown("FREELOOK") then return false end
local aim = MarnalHeliGun.GetDoorAim(weapon)
gun:SetLocalAngles(Angle(aim.p, station.yaw + aim.y, 0))
return true
end

function ENT:InitDoorGuns()
for _, station in ipairs(self.Mi17Stations) do
self:AddWeapon({
Icon = Material("lvs/weapons/belt.png"),
Ammo = 250,
Delay = .08,
HeatRateUp = .25,
HeatRateDown = .25,
UseableByAI = false,
CalcView = function(weapon, ply, pos, angles, fov, pod)
local vehicle = weapon:GetVehicle()
if not IsValid(vehicle) or not IsValid(pod) then return end
local gun = vehicle[station.gunGetter](vehicle)
if pod:GetThirdPersonMode() or not IsValid(gun) then
return vehicle:LVSCalcView(ply, pos, angles, fov, pod)
end
return {
origin = gun:LocalToWorld(gunnerEye),
angles = ply:lvsKeyDown("FREELOOK") and angles or gun:GetAngles(),
fov = fov, znear = 1, drawviewer = false
}
end,
OnThink = function(weapon, active)
if not SERVER or not active or not IsValid(weapon:GetDriver()) then return end
local vehicle = weapon:GetVehicle()
if not IsValid(vehicle) then return end
local gun = vehicle[station.gunGetter](vehicle)
if IsValid(gun) then vehicle:UpdateDoorGun(weapon, station, gun) end
end,
Attack = function(weapon)
if not SERVER then return end
local vehicle = weapon:GetVehicle()
if not IsValid(vehicle) then return end
local gun = vehicle[station.gunGetter](vehicle)
if not IsValid(gun) or not vehicle:UpdateDoorGun(weapon, station, gun) then
MarnalHeliGun.Stop(weapon)
return
end
local muzzle = vehicle:GetDoorGunMuzzle(gun)
weapon:LVSFireBullet({
Src = muzzle.Pos,
Dir = muzzle.Ang:Forward(),
Spread = Vector(.015, .015, .015),
Force = 1300,
HullSize = 0,
Damage = 35,
Velocity = 30000,
Attacker = weapon:GetDriver(),
TracerName = "lvs_tracer_autocannon"
})
MarnalHeliGun.Shot(vehicle, weapon, muzzle.Pos)
local flash = EffectData()
flash:SetOrigin(muzzle.Pos)
flash:SetNormal(muzzle.Ang:Forward())
flash:SetEntity(vehicle)
util.Effect("lvs_muzzle", flash)
weapon:TakeAmmo(1)
end,
FinishAttack = function(weapon)
if SERVER then MarnalHeliGun.Stop(weapon) end
end,
HudPaint = function(weapon)
local vehicle = weapon:GetVehicle()
if not IsValid(vehicle) then return end
local muzzle = vehicle:GetDoorGunMuzzle(vehicle[station.gunGetter](vehicle))
if not muzzle then return end
local trace = util.TraceLine({
start = muzzle.Pos,
endpos = muzzle.Pos + muzzle.Ang:Forward() * 10000,
filter = vehicle:GetCrosshairFilterEnts(),
mask = MASK_SHOT
})
local screen = trace.HitPos:ToScreen()
vehicle:PaintCrosshairCenter(screen, color_white)
vehicle:LVSPaintHitMarker(screen)
end
}, station.index)
end
end

if not SERVER then return end

function ENT:SpawnDoorGunPart(model, pivot, orientation)
local part = ents.Create("prop_dynamic")
if not IsValid(part) then return NULL end
part:SetModel(MarnalPackChemins.Model("models/marnal/vehicules/mrp/mi17/" .. model .. ".mdl"))
part:SetPos(self:LocalToWorld(pivot))
part:SetAngles(self:LocalToWorldAngles(orientation))
part:SetKeyValue("solid", "0")
part:Spawn()
part:SetSolid(SOLID_NONE)
part:SetMoveType(MOVETYPE_NONE)
part:SetParent(self)
part:SetLocalPos(pivot)
part:SetLocalAngles(orientation)
part:SetOwner(self)
part.DoNotDuplicate = true
self:DeleteOnRemove(part)
return part
end

function ENT:SpawnDoorStation(station)
local seat = self:AddPassengerSeat(station.seatPosition, station.seatAngle)
if not IsValid(seat) then return end
seat:SetMaterial("marnal/vehicules/mrp/mi17/mi17_gunner_seat")
seat.ExitPos = Vector(91.5, station.side * 68, 12)
self[station.seatSetter](self, seat)
local target = ents.Create("marnal_mi17_window_target")
if IsValid(target) then
target:SetPos(self:LocalToWorld(Vector(88.5, station.side * 39, 58)))
target:SetAngles(self:GetAngles())
target:SetStationSeat(seat)
target:SetSide(station.side)
target:Spawn()
target:SetParent(self)
target:SetLocalPos(Vector(88.5, station.side * 39, 58))
target:SetLocalAngles(angle_zero)
self:DeleteOnRemove(target)
seat:DeleteOnRemove(target)
end
local weapon = seat:lvsGetWeapon()
if IsValid(weapon) then
weapon.MarnalDoorStation = true
weapon:UnlockAimVector()
end

local orientation = Angle(0, station.yaw, 0)
self:SpawnDoorGunPart("door_mount", station.pivot, orientation)
local gun = self:SpawnDoorGunPart("door_pkp", station.pivot, orientation)
if not IsValid(gun) then return end
self[station.gunSetter](self, gun)
end

