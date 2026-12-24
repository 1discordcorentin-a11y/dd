-- oink.industries
-- lua source: addons/ld_afk/lua/ld_afk/client/cl_ambience.lua
-- LD AFK · progressive abstract dread (visual + looping ambient)
-- Uses CreateSound (Source VFS) — sound.PlayFile/BASS cannot open addon-mounted files.
LD_AFK = LD_AFK or {}

local horrorT = 0
local horrorInt = 0
local lastHorrorInt = 0
local afkSince = 0
local wasAfk = false
local exitT = -1

local sndBg, sndWhisper
local sndFade = 0
local registered = false

local function registerSounds()
	if registered then return end
	registered = true

	local bg = LD_AFK.SoundBackground or "ld_afk/horror_whisper_background.mp3"
	local wh = LD_AFK.SoundWhisper or "ld_afk/horror_strange_whisper.mp3"

	sound.Add({
		name = "ld_afk.horror_bg",
		channel = CHAN_STATIC,
		volume = 1,
		level = 0,
		pitch = 100,
		sound = bg,
	})
	sound.Add({
		name = "ld_afk.horror_whisper",
		channel = CHAN_STATIC,
		volume = 1,
		level = 0,
		pitch = 100,
		sound = wh,
	})
end

local function ensurePatches()
	registerSounds()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	if not sndBg then
		sndBg = CreateSound(me, "ld_afk.horror_bg")
		if sndBg then sndBg:SetSoundLevel(0) end
	end
	if not sndWhisper then
		sndWhisper = CreateSound(me, "ld_afk.horror_whisper")
		if sndWhisper then sndWhisper:SetSoundLevel(0) end
	end
end

local function stopAll()
	if sndBg then sndBg:Stop() end
	if sndWhisper then sndWhisper:Stop() end
end

-- CSoundPatch has no native loop for script sounds; restart while AFK wants audio.
local function keepAlive(patch, vol)
	if not patch then return end
	vol = math.Clamp(vol or 0, 0, 1)
	if vol <= 0.01 then
		patch:ChangeVolume(0, 0)
		patch:Stop()
		return
	end
	-- IsPlaying is unreliable on some builds; Play() while already playing is safe enough
	if not patch:IsPlaying() then
		patch:PlayEx(vol, 100)
	else
		patch:ChangeVolume(vol, 0.05)
	end
end

local function updateAudio(playing, intensity, fadeOut)
	local bgMax = LD_AFK.SoundBackgroundVol or 0.55
	local whMax = LD_AFK.SoundWhisperVolMax or 0.7
	local bgFloor = LD_AFK.SoundBackgroundFloor or 0.55
	local want = playing and not fadeOut
	local targetFade = want and 1 or 0
	sndFade = Lerp(FrameTime() * (fadeOut and 5 or 3.5), sndFade, targetFade)

	if playing or sndFade > 0.01 then
		ensurePatches()
	end

	if sndFade < 0.02 and not playing then
		stopAll()
		return
	end

	local i = math.Clamp(intensity or 0, 0, 1)
	local bgVol = bgMax * (bgFloor + (1 - bgFloor) * i) * sndFade
	local whVol = whMax * (0.15 + 0.85 * i) * sndFade

	keepAlive(sndBg, bgVol)
	keepAlive(sndWhisper, whVol)
end

--- @return number 0..1 dread while AFK (abstract overlay + audio layer)
function LD_AFK.GetHorrorIntensity()
	return lastHorrorInt
end

local function computeIntensity(afk, exiting, exitEase)
	if not afk and not exiting then return 0 end
	if exiting then return lastHorrorInt * (1 - exitEase) end

	local ramp = LD_AFK.HorrorRamp or 120
	local t = afkSince > 0 and (CurTime() - afkSince) or 0
	local ramped = math.Clamp(t / ramp, 0, 1)
	ramped = ramped * ramped * (3 - 2 * ramped)

	local timeout = LD_AFK.Timeout or 300
	local idleExtra = math.max(0, LD_AFK.GetIdleTime(LocalPlayer()) - timeout)
	local idleBoost = math.Clamp(idleExtra / (timeout * 0.75), 0, 0.35)

	return math.Clamp(ramped + idleBoost, 0, 1)
end

hook.Add("InitPostEntity", "LD.AFK.Ambience", function()
	registerSounds()
end)

hook.Add("Think", "LD.AFK.Ambience", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local afk = LD_AFK.IsAFK(me)
	local menuOpen = gui.IsGameUIVisible()

	if afk and not wasAfk then
		afkSince = CurTime()
		exitT = -1
		-- Recreate patches on a fresh AFK in case the player entity changed
		sndBg, sndWhisper = nil, nil
		ensurePatches()
	end
	if not afk and wasAfk then
		exitT = 0
	end
	wasAfk = afk

	local exitDur = LD_AFK.ExitDuration or 1.15
	local exitingNow = exitT >= 0
	local exitEase = 0
	if exitingNow then
		exitT = exitT + FrameTime()
		local phase = math.Clamp(exitT / exitDur, 0, 1)
		local UI = _G.LDUI
		exitEase = (UI and UI.EaseOutCubic and UI.EaseOutCubic(phase)) or (1 - (1 - phase) ^ 3)
		if exitT >= exitDur then
			exitT = -1
			exitingNow = false
			if not afk then afkSince = 0 end
		end
	end

	LD_AFK._ClientExiting = exitingNow
	LD_AFK._ClientExitEase = exitEase

	horrorInt = computeIntensity(afk, exitingNow, exitEase)
	lastHorrorInt = horrorInt

	local playAudio = (afk or exitingNow) and not menuOpen
	local fadeOut = exitingNow and not afk
	updateAudio(playAudio, horrorInt, fadeOut)
end)

hook.Add("HUDPaint", "LD.AFK.Horror", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end
	if gui.IsGameUIVisible() then return end

	local afk = LD_AFK.IsAFK(me)
	local exiting = LD_AFK._ClientExiting == true
	if not afk and not exiting then return end

	local exitEase = LD_AFK._ClientExitEase or 0
	local i = computeIntensity(afk, exiting, exitEase)
	if i < 0.01 then return end

	local UI = _G.LDUI
	if not UI or not UI.C or not UI.S then return end

	horrorT = horrorT + FrameTime()
	local S, C, Mat = UI.S, UI.C, UI.Mat
	local sw, sh = ScrW(), ScrH()
	local t = horrorT

	surface.SetAlphaMultiplier(i)

	local edge = S(80 + i * 260)
	local voidA = math.floor(40 + i * 140)
	surface.SetDrawColor(8, 6, 8, voidA)
	if Mat and Mat.gradLeft then
		surface.SetMaterial(Mat.gradLeft)
		surface.DrawTexturedRect(0, 0, edge, sh)
		surface.SetMaterial(Mat.gradRight)
		surface.DrawTexturedRect(sw - edge, 0, edge, sh)
		surface.SetMaterial(Mat.gradUp)
		surface.DrawTexturedRect(0, 0, sw, edge)
		surface.SetMaterial(Mat.gradDown)
		surface.DrawTexturedRect(0, sh - edge, sw, edge)
	end

	surface.SetDrawColor(12, 10, 12, math.floor(18 + i * 55))
	surface.DrawRect(0, 0, sw, sh)

	if Mat and Mat.gradDown then
		local bandH = S(120 + i * 80)
		local drift = math.floor((math.sin(t * 0.19) * 0.5 + 0.5) * (sh - bandH))
		surface.SetMaterial(Mat.gradDown)
		surface.SetDrawColor(C.scpMist.r, C.scpMist.g, C.scpMist.b, math.floor((8 + i * 22)))
		surface.DrawTexturedRect(0, drift, sw, bandH)
		surface.SetMaterial(Mat.gradUp)
		surface.SetDrawColor(C.scpDeep.r, C.scpDeep.g, C.scpDeep.b, math.floor((6 + i * 18)))
		surface.DrawTexturedRect(0, sh - bandH - drift * 0.35, sw, bandH)
	end

	local grainStep = S(5)
	local seed = math.floor(t * 12)
	for y = 0, sh, grainStep do
		local n = (seed + y * 13) % 97
		if n > 88 - math.floor(i * 12) then
			surface.SetDrawColor(255, 248, 240, math.floor(6 + i * 28))
			surface.DrawRect(0, y, sw, 1)
		end
	end

	local beat = math.floor(t * (4 + i * 3))
	if (beat * 17) % 100 > 78 - math.floor(i * 8) then
		local yy = S(24) + ((beat * 53) % math.max(1, sh - S(48)))
		local hLine = (beat % 3 == 0) and S(2) or 1
		local ox = math.floor(((beat * 11) % 21 - 10) * i)
		surface.SetDrawColor(C.scpGlitch.r, C.scpGlitch.g, C.scpGlitch.b, math.floor(24 + i * 40))
		surface.DrawRect(ox, yy, sw, hLine)
	end

	local breathe = 0.5 + 0.5 * math.sin(t * 0.85)
	surface.SetDrawColor(0, 0, 0, math.floor((10 + breathe * 16) * i))
	local cw, ch = sw * 0.42, sh * 0.38
	surface.DrawRect(sw * 0.5 - cw * 0.5, sh * 0.5 - ch * 0.5, cw, ch)

	surface.SetAlphaMultiplier(1)
end)

hook.Add("ShutDown", "LD.AFK.Ambience", function()
	stopAll()
	sndBg, sndWhisper = nil, nil
end)

