-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/eau/cl_cinematique.lua
local CONFIG = include("aeris_arenes/eau/sh_epreuve.lua")

local SCENE = CONFIG.SCENE
local FOV = 60
local LOOK_OFFSET = Vector(0, 0, 56)
local FOLLOW_SMOOTH = 4
local BAR_FRACTION = 0.1
local STAIRS_IN = {fixed = Vector(-9386, -8196, -11556)}
local STAIRS_OUT = {fixed = Vector(-12136, -8216, -11246)}
local CORRIDOR = {fixed = Vector(-13436, -8326, -11086)}
local FOLLOW = {follow = Vector(130, 0, 60)}
local SHOTS = {
	[SCENE.WALK_IN] = {STAIRS_IN, STAIRS_IN},
	[SCENE.WALK_OUT] = {FOLLOW, STAIRS_OUT, STAIRS_OUT, CORRIDOR, CORRIDOR},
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
	return ply:GetNWInt("AerisAreneEauScene", SCENE.NONE)
end

local function wantedPosition(shot, ply)
	if shot.fixed then return shot.fixed end

	return ply:GetPos() + shot.follow
end

hook.Add("CalcView", "aeris/arenes/eau/cinematic-camera", function(ply)
	local scene = sceneOf(ply)
	local shots = SHOTS[scene]
	if scene == SCENE.HOLD and lastShot then
		return {origin = camPos, angles = (ply:GetPos() + LOOK_OFFSET - camPos):Angle(), fov = FOV, drawviewer = true}
	end

	if not shots then
		lastShot = nil

		return
	end

	local shot = shots[ply:GetNWInt("AerisAreneEauWaypoint", 1)] or shots[1]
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

hook.Add("HUDPaintBackground", "aeris/arenes/eau/letterbox", function()
	local scene = sceneOf(LocalPlayer())
	if scene == SCENE.NONE or scene == SCENE.PLAY then return end

	local w, h = ScrW(), ScrH()
	local bar = math.Round(h * BAR_FRACTION)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, w, bar)
	surface.DrawRect(0, h - bar, w, bar)
end)

hook.Add("HUDShouldDraw", "aeris/arenes/eau/hide-hud", function(name)
	if not HIDDEN_HUD[name] then return end
	if not IsValid(LocalPlayer()) then return end

	local scene = sceneOf(LocalPlayer())
	if scene == SCENE.NONE or scene == SCENE.PLAY then return end

	return false
end)

