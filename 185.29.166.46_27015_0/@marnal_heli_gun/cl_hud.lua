-- oink.industries
-- lua source: @marnal_heli_gun/cl_hud.lua
MarnalHeliHUD = MarnalHeliHUD or {}
local HUD = MarnalHeliHUD
local ZERO = Angle()


function HUD.Muzzle(vehicle, controller, options)
local config = vehicle.MarnalConfig
vehicle:SetupBones()
local attachment = options.attachment and vehicle:GetAttachment(vehicle:LookupAttachment(options.attachment))
local position = attachment and attachment.Pos or vehicle:LocalToWorld(options.position or (options.positions and options.positions[1]) or vehicle:OBBCenter())
local direction = attachment and attachment.Ang:Forward() or vehicle:GetForward()
local aim
if attachment and options.axis == "negative_up" then direction = -attachment.Ang:Up() end
if attachment and options.axis == "right" then direction = attachment.Ang:Right() end
if options.yawPose then
local yaw = (options.baseYaw or 0) - MarnalHeliGun.PoseDegrees(vehicle, options.yawPose)
local pitch = -MarnalHeliGun.PoseDegrees(vehicle, options.pitchPose)
aim = vehicle:LocalToWorldAngles(Angle(pitch, yaw, 0))
direction = aim:Forward()
end
if not attachment and options.aim then direction = controller:GetAimVector() end
if config and config.turret and options.seat == 2 then
local aim = vehicle:GetMarnalTurretAim()
direction = vehicle:LocalToWorldAngles(aim):Forward()
if config.turret.pivot then
local localMuzzle = LocalToWorld(config.turret.muzzle, ZERO, config.turret.pivot, aim)
position = vehicle:LocalToWorld(localMuzzle)
end
end
return position, direction, aim, attachment
end

function HUD.PaintNativeSight(vehicle, controller, options)
local origin, direction = HUD.Muzzle(vehicle, controller, options)
local trace = util.TraceLine({
start = origin,
endpos = origin + direction * 500000,
filter = vehicle:GetCrosshairFilterEnts(),
})
local point = trace.HitPos:ToScreen()
vehicle:PaintCrosshairCenter(point)
vehicle:LVSPaintHitMarker(point)
end

function HUD.IsScoped(vehicle, player, pod)
return not pod:GetThirdPersonMode() and (player ~= vehicle:GetDriver() or player:lvsKeyDown("ZOOM"))
end

function HUD.View(vehicle, controller, options, player, pos, angles, fov, pod)
if not HUD.IsScoped(vehicle, player, pod) then
controller.MarnalViewFov = fov
return vehicle:LVSCalcView(player, pos, angles, fov, pod)
end
if options.directSight then
local muzzle, _, aim, attachment = HUD.Muzzle(vehicle, controller, options)
if not attachment or not aim then return vehicle:LVSCalcView(player, pos, angles, fov, pod) end
local offset = options.directSight
controller.MarnalViewOrigin = muzzle + aim:Forward() * offset.x + aim:Up() * offset.z
controller.MarnalViewAngle = player:lvsKeyDown("FREELOOK") and angles or aim
controller.MarnalViewFov = fov
return {origin = controller.MarnalViewOrigin, angles = controller.MarnalViewAngle,
fov = fov, drawviewer = false, znear = 1}
end
local change = (player:KeyDown(IN_BACK) and 1 or 0) - (player:KeyDown(IN_FORWARD) and 1 or 0)
controller.MarnalOpticFov = math.Clamp((controller.MarnalOpticFov or 35) + change * RealFrameTime() * 35, 15, 55)
controller.MarnalViewFov = Lerp(1 - math.exp(-RealFrameTime() * 12), controller.MarnalViewFov or fov, controller.MarnalOpticFov)
local origin, direction = HUD.Muzzle(vehicle, controller, options)
local viewAngle = direction:Angle()

controller.MarnalViewAngle = viewAngle
controller.MarnalViewOrigin = origin + direction * 8 + viewAngle:Up() * 3
return {origin = controller.MarnalViewOrigin, angles = viewAngle, fov = controller.MarnalViewFov, drawviewer = true, znear = 1}
end

local activeThermal
local resetThermal
hook.Add("Think", "MarnalHeliHUD.Thermal", function()
local player = LocalPlayer()
local pod = IsValid(player) and player:GetVehicle()

local vehicle = IsValid(pod) and player.lvsGetVehicle and player:lvsGetVehicle() or nil
local desired
if IsValid(vehicle) and vehicle.MarnalHelicopterHUD and HUD.IsScoped(vehicle, player, pod) then
local controller = pod:lvsGetWeapon()
if not IsValid(controller) and player == vehicle:GetDriver() then controller = vehicle end
local weapon = IsValid(controller) and controller:GetActiveWeapon()
if weapon and (weapon.MarnalGunOptions or weapon.MarnalOpticOptions) and vehicle.GetFLIR and vehicle:GetFLIR() then
desired = vehicle
end
end
if desired == activeThermal then return end
hook.Remove("RenderScene", "MarnalHeliHUD.ThermalScene")
hook.Remove("RenderScreenspaceEffects", "MarnalHeliHUD.ThermalScreen")
if resetThermal then resetThermal(activeThermal) end
activeThermal = desired
resetThermal = desired and desired.MarnalThermalReset
if not desired or not desired.MarnalThermalScene then return end
hook.Add("RenderScene", "MarnalHeliHUD.ThermalScene", desired.MarnalThermalScene)
hook.Add("RenderScreenspaceEffects", "MarnalHeliHUD.ThermalScreen", desired.MarnalThermalScreen)
end)

function HUD.Install(entity)
local initWeapons = entity.InitWeapons
entity.InitWeapons = function(vehicle, ...)
initWeapons(vehicle, ...)
for seat, weapons in pairs(vehicle.WEAPONS) do
if seat <= 1 then continue end
local options
for _, weapon in ipairs(weapons) do
if weapon.MarnalGunOptions then options = weapon.MarnalGunOptions break end
end
if not options then continue end
for _, weapon in ipairs(weapons) do
weapon.MarnalOpticOptions = options
weapon.HudPaint = weapon.HudPaint or function(controller)
HUD.PaintNativeSight(vehicle, controller, options)
end
weapon.CalcView = function(controller, player, pos, angles, fov, pod)
return HUD.View(vehicle, controller, options, player, pos, angles, fov, pod)
end
end
end
end
end

