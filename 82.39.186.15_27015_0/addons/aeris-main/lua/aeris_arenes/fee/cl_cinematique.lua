-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/fee/cl_cinematique.lua
local CONFIG = include("aeris_arenes/fee/sh_epreuve.lua")

local SCENE = CONFIG.SCENE
local FOV = 60
local LOOK_OFFSET = Vector(0, 0, 56)
local FOLLOW_SMOOTH = 4
local BAR_FRACTION = 0.1
local QUIZ_OFFSET = Vector(230, 0, 20)
local QUIZ_DRIFT = 60
local QUIZ_DRIFT_SPEED = 0.25
local STAIRS = {fixed = Vector(10674, -3936, -10906)}
local FOLLOW = {follow = Vector(110, 0, 50)}
local SHOTS = {
	[SCENE.WALK_IN] = {STAIRS, STAIRS, {fixed = Vector(10784, -2926, -10896)}},
	[SCENE.QUIZ] = {{quiz = true}},
	[SCENE.WALK_OUT] = {{fixed = Vector(10784, -2386, -10896)}, FOLLOW, FOLLOW, FOLLOW},
}
local HIDDEN_HUD = {
	CHudHealth = true,
	CHudBattery = true,
	CHudAmmo = true,
	CHudSecondaryAmmo = true,
	CHudCrosshair = true,
	CHudWeaponSelection = true,
}

local lastShot, camPos

local function sceneOf(ply)
	return ply:GetNWInt("AerisAreneFeeScene", SCENE.NONE)
end

local function wantedPosition(shot, ply)
	if shot.fixed then return shot.fixed end
	if shot.follow then return ply:GetPos() + shot.follow end

	local drift = Vector(0, math.sin(RealTime() * QUIZ_DRIFT_SPEED) * QUIZ_DRIFT, 0)

	return CONFIG.SPOT + QUIZ_OFFSET + drift
end

hook.Add("CalcView", "aeris/arenes/fee/cinematic-camera", function(ply)
	local scene = sceneOf(ply)
	local shots = SHOTS[scene]
	if scene == SCENE.HOLD and lastShot then
		return {origin = camPos, angles = (ply:GetPos() + LOOK_OFFSET - camPos):Angle(), fov = FOV, drawviewer = true}
	end

	if not shots then
		lastShot = nil

		return
	end

	local shot = shots[ply:GetNWInt("AerisAreneFeeWaypoint", 1)] or shots[1]
	local wanted = wantedPosition(shot, ply)
	if shot ~= lastShot or not shot.follow then
		camPos = wanted
	else
		camPos = LerpVector(math.min(1, FrameTime() * FOLLOW_SMOOTH), camPos, wanted)
	end
	lastShot = shot

	return {
		origin = camPos,
		angles = (ply:GetPos() + LOOK_OFFSET - camPos):Angle(),
		fov = FOV,
		drawviewer = true,
	}
end)

hook.Add("HUDPaintBackground", "aeris/arenes/fee/letterbox", function()
	if sceneOf(LocalPlayer()) == SCENE.NONE then return end

	local w, h = ScrW(), ScrH()
	local bar = math.Round(h * BAR_FRACTION)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, w, bar)
	surface.DrawRect(0, h - bar, w, bar)
end)

hook.Add("HUDShouldDraw", "aeris/arenes/fee/hide-hud", function(name)
	if not HIDDEN_HUD[name] then return end
	if not IsValid(LocalPlayer()) or sceneOf(LocalPlayer()) == SCENE.NONE then return end

	return false
end)

