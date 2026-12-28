-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/fly.lua
local tFly = Aeris.Fight.Config.Fly
local tEffects = tFly.Effects

local UP = Vector(0, 0, 1)
local DENY_SOUND = "buttons/button10.wav"

local TILT_RATE = 7
local YAW_RATE = 14
local TILT_EPSILON = 0.4
local FORWARD_LEAN = 9
local CLIMB_RATIO = 0.6
local MAX_CLIMB = 35
local MAX_DIVE = 60
local TURN_RATIO = 0.22
local MAX_BANK = 32
local STRAFE_BANK = 16
local MIN_PIVOT = 8
local MAX_PIVOT = 160

local WIND_SOUND = "vehicles/fast_windloop1.wav"
local WIND_START = 250
local WIND_VOLUME = 0.45
local WIND_PITCH = 70
local WIND_PITCH_RANGE = 45
local WIND_FADE = 0.25
local WIND_RATE = 5
local WIND_CRUISE = (tFly.CruiseSpeed - WIND_START) / (tFly.BoostSpeed - WIND_START)
local DIVE_VOLUME = 0.3
local DIVE_PITCH = 25
local DIVE_EPSILON = 0.05
local SHAKE_INTERVAL = 0.12
local SHAKE_TIME = 0.35
local SHAKE_FREQUENCY = 14

local STREAK_COUNT = 16
local STREAK_MATERIAL = Material("trails/laser")
local STREAK_AHEAD = 700
local STREAK_BEHIND = -120
local STREAK_MIN_RADIUS = 90
local STREAK_MAX_RADIUS = 280
local STREAK_LENGTH = 0.12
local STREAK_WIDTH = 1.6
local STREAK_ALPHA = 70

local colStreak = Color(255, 255, 255)
local tStreaks = {}
local tPivots = {}
local sndWind
local flWind, flDive, flRoll = 0, 0, 0
local flNextShake = 0
local vFlight = Vector()
local bToggleRequested = false
local cvEffects = CreateClientConVar("aeris_vol_effets", "1", true, false, "Effets visuels du vol (0 ou 1)", 0, 1)

function Aeris.Fight:HasFlyEffects()
	return cvEffects:GetBool()
end

function Aeris.Fight:RequestToggleFly()
	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or not pLocal:Alive() then return end
	if not pLocal:GetIsFlying() and not self:CanStartFlying(pLocal) then
		if self:PlayerCanFly(pLocal) then surface.PlaySound(DENY_SOUND) end
		return
	end

	bToggleRequested = true
end

hook.Add("CreateMove", "Aeris.Fight:Fly", function(cmd)
	if not bToggleRequested or cmd:CommandNumber() == 0 then return end

	bToggleRequested = false
	cmd:AddKey(Aeris.Fight.FlyButton)
end)

local function RegisterFlyBind()
	if not Aeris.Bind or not Aeris.Bind.RegisterAction then return end

	Aeris.Bind:RegisterAction("aeris_fly_toggle", function()
		Aeris.Fight:RequestToggleFly()
	end)
end

RegisterFlyBind()
hook.Add("Aeris:Loaded", "Aeris.Fight:FlyBind", RegisterFlyBind)

local function GetSmoothing(flRate)
	return 1 - math.exp(-flRate * FrameTime())
end

local function GetPivot(pPlayer)
	local sModel = pPlayer:GetModel()
	if not tPivots[sModel] then
		local vMins, vMaxs = pPlayer:GetModelRenderBounds()
		tPivots[sModel] = math.Clamp((vMins.z + vMaxs.z) / 2, MIN_PIVOT, MAX_PIVOT)
	end

	return tPivots[sModel] * pPlayer:GetModelScale()
end

local function GetTiltTarget(pPlayer, flTurnRate)
	if not pPlayer:GetIsFlying() then return 0, 0 end

	local vVelocity = pPlayer:GetVelocity()
	local angYaw = Angle(0, pPlayer:EyeAngles().y, 0)
	local flForward = math.Clamp(vVelocity:Dot(angYaw:Forward()) / tFly.CruiseSpeed, -1, 1)
	local flSide = math.Clamp(vVelocity:Dot(angYaw:Right()) / tFly.CruiseSpeed, -1, 1)

	local flSlope = -math.deg(math.atan2(vVelocity.z, math.max(vVelocity:Length2D(), 1))) * CLIMB_RATIO
	local flPitch = math.Clamp(flSlope, -MAX_CLIMB, MAX_DIVE) * math.max(flForward, 0) + FORWARD_LEAN * flForward
	local flTurn = math.Clamp(-flTurnRate * TURN_RATIO, -MAX_BANK, MAX_BANK) * math.max(flForward, 0)

	return flPitch, math.Clamp(flTurn + flSide * STRAFE_BANK, -MAX_BANK, MAX_BANK)
end

local function UpdateTilt(pPlayer)
	local flYaw = pPlayer:EyeAngles().y
	local tTilt = pPlayer.AerisFlyTilt
	if not tTilt then
		tTilt = {pitch = 0, roll = 0, yaw = flYaw, frame = 0}
		pPlayer.AerisFlyTilt = tTilt
	end

	if tTilt.frame == FrameNumber() then return tTilt end
	tTilt.frame = FrameNumber()

	local flDiff = math.AngleDifference(flYaw, tTilt.yaw)
	local flPitch, flRoll = GetTiltTarget(pPlayer, flDiff * YAW_RATE)
	local flStep = GetSmoothing(TILT_RATE)
	tTilt.yaw = math.NormalizeAngle(tTilt.yaw + flDiff * GetSmoothing(YAW_RATE))
	tTilt.pitch = Lerp(flStep, tTilt.pitch, flPitch)
	tTilt.roll = Lerp(flStep, tTilt.roll, flRoll)

	return tTilt
end

function Aeris.Fight:ApplyFlyTilt(pPlayer)
	local bFlying = pPlayer:GetIsFlying()
	if not bFlying and not pPlayer.AerisFlyTilt then return false end

	local tTilt = UpdateTilt(pPlayer)
	if not bFlying and math.abs(tTilt.pitch) + math.abs(tTilt.roll) < TILT_EPSILON then
		pPlayer.AerisFlyTilt = nil
		return false
	end

	local angTilt = Angle(tTilt.pitch, tTilt.yaw, tTilt.roll)
	local flPivot = GetPivot(pPlayer)
	pPlayer:SetRenderAngles(angTilt)
	pPlayer:SetRenderOrigin(pPlayer:GetPos() + (UP - angTilt:Up()) * flPivot)
	pPlayer:InvalidateBoneCache()
	pPlayer:SetupBones()

	return true
end

hook.Add("PrePlayerDraw", "Aeris.Fight:Fly", function(pPlayer)
	if Aeris.Fight:ApplyFlyTilt(pPlayer) then pPlayer.AerisFlyTilted = true end
end)

hook.Add("PostPlayerDraw", "Aeris.Fight:Fly", function(pPlayer)
	if not pPlayer.AerisFlyTilted then return end

	pPlayer.AerisFlyTilted = nil
	pPlayer:SetRenderOrigin(nil)
end)

local function StopWind()
	if sndWind then sndWind:Stop() end
	sndWind = nil
	tStreaks = {}
end

local function GetFlyer(pLocal)
	if pLocal:GetIsFlying() then return pLocal end

	local pMount = Aeris.Montures:GetPokemon(pLocal)

	return pMount and pMount:GetIsFlying() and pMount or nil
end

local function GetBoost()
	return math.max((flWind - WIND_CRUISE) / (1 - WIND_CRUISE), 0)
end

local function GetViewRoll(pFlyer)
	local tTilt = pFlyer and pFlyer.AerisFlyTilt
	if not tTilt then return 0 end

	return tTilt.roll * math.cos(math.rad(LocalPlayer():EyeAngles().y - tTilt.yaw))
end

local function UpdateFlight(pFlyer)
	vFlight = pFlyer and pFlyer:GetVelocity() or vector_origin

	local flStep = GetSmoothing(WIND_RATE)
	local flDiveRange = tEffects.DiveFull - tEffects.DiveStart
	local flWindTarget = math.Clamp((vFlight:Length() - WIND_START) / (tFly.BoostSpeed - WIND_START), 0, 1)
	flWind = Lerp(flStep, flWind, flWindTarget)
	flDive = Lerp(flStep, flDive, math.Clamp((-vFlight.z - tEffects.DiveStart) / flDiveRange, 0, 1))
	flRoll = Lerp(flStep, flRoll, GetViewRoll(pFlyer))
end

local function ShakeDive()
	if flDive < DIVE_EPSILON or flNextShake > CurTime() or not Aeris.Fight:HasFlyEffects() then return end

	flNextShake = CurTime() + SHAKE_INTERVAL
	util.ScreenShake(EyePos(), tEffects.DiveShake * flDive, SHAKE_FREQUENCY, SHAKE_TIME, 0, true)
end

function Aeris.Fight:GetFlyCameraPull()
	return self:HasFlyEffects() and 1 + tEffects.CameraPull * flWind ^ 2 or 1
end

function Aeris.Fight:GetFlyCameraRoll()
	return self:HasFlyEffects() and flRoll * tEffects.CameraBank or 0
end

function Aeris.Fight:GetFlyFov()
	if not self:HasFlyEffects() then return 0 end

	local flMountFov = Aeris.Montures:GetPokemon(LocalPlayer()) and tFly.FovBonus * GetBoost() or 0

	return flMountFov + tEffects.DiveFov * flDive
end

hook.Add("Think", "Aeris.Fight:FlyWind", function()
	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	UpdateFlight(GetFlyer(pLocal))
	ShakeDive()
	if flWind < 0.01 then
		if sndWind then StopWind() end
		return
	end

	if not sndWind then
		sndWind = CreateSound(pLocal, WIND_SOUND)
		sndWind:PlayEx(0, WIND_PITCH)
	end

	sndWind:ChangeVolume(flWind * WIND_VOLUME + flDive * DIVE_VOLUME, WIND_FADE)
	sndWind:ChangePitch(WIND_PITCH + WIND_PITCH_RANGE * flWind + DIVE_PITCH * flDive, WIND_FADE)
end)

local function SpawnStreak(vEye, angFlight, flDepth)
	local flTurn = math.Rand(0, math.pi * 2)
	local flRadius = math.Rand(STREAK_MIN_RADIUS, STREAK_MAX_RADIUS)

	return vEye + angFlight:Forward() * flDepth
		+ angFlight:Right() * math.cos(flTurn) * flRadius
		+ angFlight:Up() * math.sin(flTurn) * flRadius
end

hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:FlyWind", function(_, bSkybox)
	local flStrength = GetBoost()
	if bSkybox or flStrength <= 0 or not Aeris.Fight:HasFlyEffects() then return end

	local vEye = EyePos()
	local angFlight = vFlight:Angle()
	local vForward = angFlight:Forward()
	render.SetMaterial(STREAK_MATERIAL)

	for i = 1, STREAK_COUNT do
		local vStreak = tStreaks[i]
		local flDepth = vStreak and (vStreak - vEye):Dot(vForward)
		if not vStreak or flDepth < STREAK_BEHIND or flDepth > STREAK_AHEAD then
			vStreak = SpawnStreak(vEye, angFlight, vStreak and STREAK_AHEAD * 0.9 or math.Rand(0, STREAK_AHEAD))
			tStreaks[i] = vStreak
			flDepth = STREAK_AHEAD
		end

		colStreak.a = STREAK_ALPHA * (flStrength + flDive) * (1 - math.Clamp(flDepth / STREAK_AHEAD, 0, 1))
		render.DrawBeam(vStreak, vStreak + vFlight * STREAK_LENGTH, STREAK_WIDTH, 0, 1, colStreak)
	end
end)

