-- oink.industries
-- lua source: @marnal_heli_gun/sh_effects.lua
MarnalHeliGun = MarnalHeliGun or {}

local EXTERIOR_SOUND = "sw/ec665/giat30_loop.wav"
local INTERIOR_SOUND = "sw/ec665/giat30_int_loop.wav"
local IMPACT_SCALE = 0.4
local function silent() end

function MarnalHeliGun.SilentEmitter(vehicle, position)
local sound = vehicle:AddSoundEmitter(position, "", "")
if IsValid(sound) then
sound.Play = silent
sound.PlayOnce = silent
end
return sound
end

function MarnalHeliGun.Apply(bullet)
if bullet.MarnalHeliGunProfile then return bullet end
bullet.MarnalHeliGunProfile = true
bullet.TracerName = bullet.MarnalHeliTracer or "lvs_tracer_yellow"

bullet.SplashDamageEffect = ""

if bullet.MarnalHeliTracer == "lvs_tracer_autocannon" then return bullet end
local callback = bullet.Callback
local direction = bullet.Dir
bullet.Callback = function(attacker, trace, damage)
if callback then callback(attacker, trace, damage) end
if trace.HitSky then return end
local effect = EffectData()
effect:SetOrigin(trace.HitPos)
effect:SetNormal(trace.HitWorld and trace.HitNormal or direction)
effect:SetMagnitude(IMPACT_SCALE)
util.Effect("lvs_bullet_impact", effect)
end
return bullet
end

function MarnalHeliGun.Start(vehicle, controller)
if not IsValid(controller) then return end
local sound = controller.MarnalGunSound
if not IsValid(sound) then
sound = vehicle:AddSoundEmitter(vector_origin, EXTERIOR_SOUND, INTERIOR_SOUND)
if not IsValid(sound) then return end
sound:SetSoundLevel(95)
controller.MarnalGunSound = sound
controller:DeleteOnRemove(sound)
end
sound:Play()
end

function MarnalHeliGun.Shot(vehicle, controller, position)
MarnalHeliGun.Start(vehicle, controller)
local sound = controller.MarnalGunSound
if IsValid(sound) then sound:SetLocalPos(vehicle:WorldToLocal(position)) end
end

function MarnalHeliGun.Stop(controller)
if not IsValid(controller) then return end
local sound = controller.MarnalGunSound
if IsValid(sound) then sound:Stop() end
end

function MarnalHeliGun.GetDoorAim(controller)
return controller.MarnalDoorAim or angle_zero
end

function MarnalHeliGun.PoseDegrees(vehicle, name)
if SERVER then return vehicle:GetPoseParameter(name) end
local id = vehicle:LookupPoseParameter(name)
if not id or id < 0 then return 0 end
local low, high = vehicle:GetPoseParameterRange(id)
return Lerp(vehicle:GetPoseParameter(name), low, high)
end

function MarnalHeliGun.SetPose(vehicle, name, target)
local id = vehicle:LookupPoseParameter(name)
if not id or id < 0 then return end
local low, high = vehicle:GetPoseParameterRange(id)
vehicle.MarnalPoseTimes = vehicle.MarnalPoseTimes or {}
local time = CurTime()
local last = vehicle.MarnalPoseTimes[name]
local delta = last and math.Clamp(time - last, 0, 0.1) or FrameTime()
vehicle.MarnalPoseTimes[name] = time
local current = MarnalHeliGun.PoseDegrees(vehicle, name)
local value = math.ApproachAngle(current, math.Clamp(target, low, high), 120 * delta)
vehicle:SetPoseParameter(name, math.Clamp(value, low, high))
if CLIENT then vehicle:InvalidateBoneCache() end
end

function MarnalHeliGun.Fire(controller, bullet, vehicle)
local pending = controller.MarnalGunBurst
if pending then
pending[#pending + 1] = bullet
return
end
controller:LVSFireBullet(MarnalHeliGun.Apply(bullet))
MarnalHeliGun.Shot(vehicle or controller, controller, bullet.Src)
end

function MarnalHeliGun.Configure(weapon, vehicle, options)
if weapon.MarnalHeliGun then return end
weapon.MarnalHeliGun = true
weapon.MarnalGunOptions = options or {}
weapon.Ammo = 450
weapon.Delay = 0.08
weapon.HeatRateUp = 0.15
weapon.HeatRateDown = 0.15
weapon.Clip = nil
weapon.HeatIsClip = false
local attack = weapon.Attack
local finish = weapon.FinishAttack
weapon.Attack = function(controller)
local active = controller:GetActiveWeapon()
local ammo = controller:GetAmmo()
local pending = {}
controller.MarnalGunBurst = pending
local blocked = attack(controller)
controller.MarnalGunBurst = nil
if #pending > 0 then
active.MarnalMuzzleIndex = ((active.MarnalMuzzleIndex or 0) % #pending) + 1
active._CurAmmo = math.max(ammo - 1, 0)
controller:SetNWAmmo(active._CurAmmo)
MarnalHeliGun.Fire(controller, pending[active.MarnalMuzzleIndex], vehicle)
else
MarnalHeliGun.Stop(controller)
end
return blocked
end
weapon.FinishAttack = function(controller)
if finish then finish(controller) end
MarnalHeliGun.Stop(controller)
end
if CLIENT then
weapon.HudPaint = weapon.HudPaint or function(controller)
MarnalHeliHUD.PaintNativeSight(vehicle, controller, options or {})
end
weapon.CalcView = function(controller, player, pos, angles, fov, pod)
return MarnalHeliHUD.View(vehicle, controller, options or {}, player, pos, angles, fov, pod)
end
end
end

if SERVER then
hook.Add("StartCommand", "MarnalHelicopter.DoorAim", function(player, cmd)
local pod = player:GetVehicle()
if not IsValid(pod) or not pod.lvsGetWeapon then return end
local controller = pod:lvsGetWeapon()
if not IsValid(controller) or not controller.MarnalDoorStation then return end
if controller:GetDriver() ~= player then return end
local command = cmd:CommandNumber()
if command <= 0 then return end
local current = cmd:GetViewAngles()

if (current.p - current.p) ~= 0 or (current.y - current.y) ~= 0 then return end
local previous = controller.MarnalDoorInput
if controller.MarnalDoorDriver ~= player then
controller.MarnalDoorAim = Angle(0, 0, 0)
previous = nil
elseif command == controller.MarnalDoorCommand then
return
end
controller.MarnalDoorDriver = player
controller.MarnalDoorCommand = command
controller.MarnalDoorInput = current
if not previous or player:lvsKeyDown("FREELOOK") then return end
local aim = MarnalHeliGun.GetDoorAim(controller)


controller.MarnalDoorAim = Angle(
math.Clamp(aim.p + math.AngleDifference(current.p, previous.p), -22, 32),
math.Clamp(aim.y + math.AngleDifference(current.y, previous.y), -40, 40), 0)
end)
hook.Add("PlayerLeaveVehicle", "MarnalHelicopter.ResetDoorAim", function(player, pod)
if not pod.lvsGetWeapon then return end
local controller = pod:lvsGetWeapon()
if not IsValid(controller) or not controller.MarnalDoorStation then return end
controller.MarnalDoorDriver = nil
controller.MarnalDoorInput = nil
controller.MarnalDoorCommand = nil
controller.MarnalDoorAim = nil
end)
hook.Add("PlayerEnteredVehicle", "MarnalHelicopter.SeatView", function(player, pod)
timer.Simple(0, function()
if not IsValid(player) or not IsValid(pod) or player:GetVehicle() ~= pod then return end
local vehicle = player.lvsGetVehicle and player:lvsGetVehicle()
if not IsValid(vehicle) or not vehicle.MarnalHelicopterHUD then return end
pod:SetThirdPersonMode(pod:lvsGetPodIndex() == 1)
end)
end)
end

