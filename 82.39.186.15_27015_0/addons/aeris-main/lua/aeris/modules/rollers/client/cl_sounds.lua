-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/client/cl_sounds.lua
local tConfig = Aeris.Rollers.Config

local PERCENT = 100

local tStates = {}

local function stopSound(tState, sKey, flFade)
	local snd = tState[sKey]
	if not snd then return end

	tState[sKey] = nil
	for _, patch in ipairs(istable(snd) and snd or {snd}) do
		if flFade > 0 then
			patch:FadeOut(flFade)
		else
			patch:Stop()
		end
	end
end

local function removeState(ply)
	local tState = tStates[ply]
	if not tState then return end

	stopSound(tState, "loop", 0)
	stopSound(tState, "brake", 0)
	tStates[ply] = nil
end

local function canSound(ply, vEye)
	if ply:IsDormant() or ply:Alive() == false then return false end
	if Aeris.Rollers:IsActive(ply) == false then return false end

	local flMaxSqr = tConfig.SoundMaxDistance * tConfig.SoundMaxDistance

	return ply:GetPos():DistToSqr(vEye) <= flMaxSqr
end

local function updateLoop(ply, tState)
	local flSpeed = ply:GetVelocity():Length2D()
	local bRolling = ply:IsOnGround()
		and Aeris.Rollers:IsBraking(ply) == false
		and flSpeed > tConfig.SoundLoopMinSpeed

	if bRolling == false then
		stopSound(tState, "loop", tConfig.SoundLoopFade)

		return
	end

	local flRatio = math.Clamp(
		(flSpeed - tConfig.SoundLoopMinSpeed) / (tConfig.SoundLoopMaxSpeed - tConfig.SoundLoopMinSpeed), 0, 1
	)
	local flVolume = Lerp(flRatio, tConfig.SoundLoopVolumeMin, tConfig.SoundLoopVolumeMax)
	local flPitch = Lerp(flRatio, tConfig.SoundLoopPitchMin, tConfig.SoundLoopPitchMax)

	local tLayers = tState.loop
	if not tLayers then
		tLayers = {}
		for _ = 1, tConfig.SoundLoopLayers do
			local snd = CreateSound(ply, tConfig.SoundLoop)
			if not snd then break end

			snd:SetSoundLevel(tConfig.SoundLevel)
			snd:PlayEx(0, flPitch)
			tLayers[#tLayers + 1] = snd
		end

		if #tLayers == 0 then return end
		tState.loop = tLayers
	end

	for _, snd in ipairs(tLayers) do
		snd:ChangeVolume(flVolume, tConfig.SoundLoopSmooth)
		snd:ChangePitch(flPitch, tConfig.SoundLoopSmooth)
	end
end

local function updateJump(ply, tState, flNow)
	local bGround = ply:IsOnGround()
	local bTakeoff = tState.ground and bGround == false and ply:GetVelocity().z >= tConfig.SoundJumpMinVelZ
	tState.ground = bGround

	if bTakeoff == false or tState.jumpNext > flNow then return end

	tState.jumpNext = flNow + tConfig.SoundJumpCooldown
	ply:EmitSound(tConfig.SoundJump, tConfig.SoundLevel, PERCENT, tConfig.SoundJumpVolume)
end

local function updateBrake(ply, tState)
	local bBraking = Aeris.Rollers:IsBraking(ply)
	if bBraking == tState.braking then return end

	tState.braking = bBraking
	if bBraking == false then
		stopSound(tState, "brake", tConfig.SoundBrakeFade)

		return
	end

	local snd = CreateSound(ply, tConfig.SoundBrake)
	if not snd then return end

	snd:SetSoundLevel(tConfig.SoundLevel)
	snd:PlayEx(tConfig.SoundBrakeVolume, PERCENT)
	tState.brake = snd
end

hook.Add("Think", "Aeris.Rollers:Sounds", function()
	if tConfig.SoundsEnabled == false then
		for ply in pairs(tStates) do
			removeState(ply)
		end

		return
	end

	local flNow = CurTime()
	local vEye = EyePos()

	for _, ply in player.Iterator() do
		if canSound(ply, vEye) == false then
			removeState(ply)

			continue
		end

		local tState = tStates[ply]
		if not tState then
			tState = {ground = false, braking = false, jumpNext = 0}
			tStates[ply] = tState
			tState.ground = ply:IsOnGround()
			tState.braking = Aeris.Rollers:IsBraking(ply)
		end

		updateJump(ply, tState, flNow)
		updateBrake(ply, tState)
		updateLoop(ply, tState)
	end
end)

hook.Add("EntityRemoved", "Aeris.Rollers:Sounds", function(ent)
	if tStates[ent] then
		removeState(ent)
	end
end)

hook.Add("ShutDown", "Aeris.Rollers:Sounds", function()
	for ply in pairs(tStates) do
		removeState(ply)
	end
end)

for _, sPath in ipairs({tConfig.SoundLoop, tConfig.SoundJump, tConfig.SoundBrake}) do
	util.PrecacheSound(sPath)
end

