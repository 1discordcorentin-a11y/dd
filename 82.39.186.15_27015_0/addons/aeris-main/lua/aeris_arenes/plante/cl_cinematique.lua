-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/plante/cl_cinematique.lua
local CONFIG = include("aeris_arenes/plante/sh_cinematique.lua")

local SCENE = CONFIG.SCENE
local FOV = 60
local LOOK_OFFSET = Vector(0, 0, 56)
local FOLLOW_SMOOTH = 4
local BAR_FRACTION = 0.1
local HIDDEN_HUD = {
	CHudHealth = true,
	CHudBattery = true,
	CHudAmmo = true,
	CHudSecondaryAmmo = true,
	CHudCrosshair = true,
	CHudWeaponSelection = true,
}

local lastCam, camPos

local function sceneOf(ply)
	return ply:GetNWInt("AerisArenePlante", SCENE.NONE)
end

local function ease(t)
	t = math.Clamp(t, 0, 1)

	return t * t * (3 - 2 * t)
end

local function timedView(step, elapsed)
	local t = ease(elapsed / step.time)
	local origin = LerpVector(t, step.from, step.to)

	return origin, LerpVector(t, step.lookFrom, step.lookTo)
end

local function walkView(cam, ply)
	local look = ply:GetPos() + LOOK_OFFSET
	local wanted = cam.fixed or ply:GetPos() + cam.follow
	if cam ~= lastCam or cam.fixed then
		camPos = wanted
	else
		camPos = LerpVector(math.min(1, FrameTime() * FOLLOW_SMOOTH), camPos, wanted)
	end
	lastCam = cam

	return camPos, look
end

hook.Add("CalcView", "aeris/arenes/plante/cinematique", function(ply)
	local steps = CONFIG.STEPS[sceneOf(ply)]
	if not steps then
		lastCam = nil

		return
	end

	local step = steps[ply:GetNWInt("AerisArenePlanteStep", 1)] or steps[1]
	local origin, look
	if step.time then
		lastCam = nil
		origin, look = timedView(step, CurTime() - ply:GetNWFloat("AerisArenePlanteStart"))
	else
		origin, look = walkView(step.cam, ply)
	end

	return {origin = origin, angles = (look - origin):Angle(), fov = FOV, drawviewer = true}
end)

hook.Add("HUDPaintBackground", "aeris/arenes/plante/cinematique", function()
	if sceneOf(LocalPlayer()) == SCENE.NONE then return end

	local w, h = ScrW(), ScrH()
	local bar = math.Round(h * BAR_FRACTION)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, w, bar)
	surface.DrawRect(0, h - bar, w, bar)
end)

hook.Add("HUDShouldDraw", "aeris/arenes/plante/cinematique", function(name)
	if not HIDDEN_HUD[name] then return end
	if not IsValid(LocalPlayer()) or sceneOf(LocalPlayer()) == SCENE.NONE then return end

	return false
end)

