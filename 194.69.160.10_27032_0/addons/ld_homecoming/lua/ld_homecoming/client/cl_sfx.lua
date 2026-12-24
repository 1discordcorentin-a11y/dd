-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/client/cl_sfx.lua
--[[ LD Homecoming · SFX (custom per-file + variance anti-redondance) ]]
LD_Homecoming = LD_Homecoming or {}
LD_Homecoming.SFX = LD_Homecoming.SFX or {}

local SFX = LD_Homecoming.SFX

--[[
	Fichiers attendus dans garrysmod/sound/ld_homecoming/

	boot_intro.wav   — ambiance hum (boucle du splash jusqu'a la fermeture UI)
	type_tick.wav    — machine a ecrire (chaque 2-3 caracteres)
	load_blip.wav    — fin d'une barre de chargement "OK"
	scan_hum.wav     — debut d'un scan / loader
	level_tick.wav   — compteur niveau qui monte / barre qui avance
	bar_done.wav     — niveau cible atteint
	grant_chime.wav  — chips de gains qui apparaissent
	page_whoosh.wav  — transition entre pages
	btn_next.wav     — clic SUIVANT
	success.wav      — page finale "bienvenue"
]]

local PATHS = {
	boot = { custom = "ld_homecoming/boot_intro.wav", stock = "buttons/button1.wav" },
	type = { custom = "ld_homecoming/type_tick.wav", stock = "buttons/button15.wav" },
	blip = { custom = "ld_homecoming/load_blip.wav", stock = "buttons/blip1.wav" },
	scan = { custom = "ld_homecoming/scan_hum.wav", stock = "buttons/button14.wav" },
	tick = { custom = "ld_homecoming/level_tick.wav", stock = "buttons/button14.wav" },
	done = { custom = "ld_homecoming/bar_done.wav", stock = "buttons/button9.wav" },
	grant = { custom = "ld_homecoming/grant_chime.wav", stock = "buttons/button3.wav" },
	page = { custom = "ld_homecoming/page_whoosh.wav", stock = "ui/buttonclick.wav" },
	next = { custom = "ld_homecoming/btn_next.wav", stock = "ui/buttonclickrelease.wav" },
	ok = { custom = "ld_homecoming/success.wav", stock = "buttons/button24.wav" },
}

-- Variance: frequent cues get pitch/vol jitter so they don't machine-gun identically
local VARIANCE = {
	type = { pitch = 0.14, vol = 0.22, skip = 0.08 }, -- sometimes skip a tick
	tick = { pitch = 0.10, vol = 0.18, skip = 0 },
	blip = { pitch = 0.06, vol = 0.10, skip = 0 },
	scan = { pitch = 0.05, vol = 0.08, skip = 0 },
	page = { pitch = 0.04, vol = 0.08, skip = 0 },
	next = { pitch = 0.03, vol = 0.06, skip = 0 },
	grant = { pitch = 0.04, vol = 0.08, skip = 0 },
	done = { pitch = 0.02, vol = 0.05, skip = 0 },
	ok = { pitch = 0.02, vol = 0.05, skip = 0 },
}

local _last = {}
local _lastRate = {}
local _bootChan = nil

local function HasCustom(relPath)
	return file.Exists("sound/" .. relPath, "GAME")
end

--[[ Random playback rate / volume; avoid repeating the exact same rate twice.
	@param id string
	@param baseVol number
	@return play boolean, vol number, rate number (1 = normal)
]]
local function Vary(id, baseVol)
	local v = VARIANCE[id]
	if not v then
		return true, math.Clamp(baseVol, 0, 1), 1
	end
	if v.skip > 0 and math.Rand(0, 1) < v.skip then
		return false, baseVol, 1
	end

	local rate = 1 + math.Rand(-v.pitch, v.pitch)
	-- nudge away from last rate so consecutive ticks don't twin
	local prev = _lastRate[id]
	if prev and math.abs(rate - prev) < 0.03 then
		rate = prev + (rate >= prev and 0.05 or -0.05)
	end
	rate = math.Clamp(rate, 0.82, 1.18)
	_lastRate[id] = rate

	local vol = baseVol * (1 + math.Rand(-v.vol, v.vol))
	vol = math.Clamp(vol, 0.05, 1)
	return true, vol, rate
end

--[[ Play a named cue with optional cooldown + anti-redundancy variance.
	@param id string key in PATHS
	@param vol number 0-1
	@param cooldown number seconds
]]
function SFX.Play(id, vol, cooldown)
	local def = PATHS[id]
	if not def then return end
	cooldown = cooldown or 0.04
	local now = CurTime()
	if (_last[id] or 0) + cooldown > now then return end
	_last[id] = now

	local ok, finalVol, rate = Vary(id, math.Clamp(tonumber(vol) or 0.35, 0, 1))
	if not ok then return end

	if HasCustom(def.custom) then
		sound.PlayFile("sound/" .. def.custom, "noplay noblock", function(chan)
			if not IsValid(chan) then return end
			chan:SetVolume(finalVol)
			if chan.SetPlaybackRate then
				chan:SetPlaybackRate(rate)
			end
			chan:Play()
		end)
	else
		-- Source pitch: 100 = normal
		local pitch = math.floor(100 * rate)
		local ply = LocalPlayer()
		if IsValid(ply) then
			ply:EmitSound(def.stock, 55, pitch, finalVol)
		else
			surface.PlaySound(def.stock)
		end
	end
end

--[[ Ambient hum: loop until StopBoot (end of homecoming UI).
	@param vol number 0-1
]]
function SFX.PlayBoot(vol)
	if IsValid(_bootChan) then return end
	vol = math.Clamp(tonumber(vol) or 0.35, 0, 1)
	local def = PATHS.boot
	if not HasCustom(def.custom) then return end
	sound.PlayFile("sound/" .. def.custom, "noplay noblock", function(chan)
		if not IsValid(chan) then return end
		if IsValid(_bootChan) then
			chan:Stop()
			return
		end
		_bootChan = chan
		chan:SetVolume(vol)
		if chan.EnableLooping then
			chan:EnableLooping(true)
		end
		chan:Play()
	end)
end

--[[ Stop ambient hum (fade then stop). ]]
function SFX.StopBoot()
	local chan = _bootChan
	_bootChan = nil
	if not IsValid(chan) then return end
	local startVol = chan:GetVolume() or 0.35
	local t0 = CurTime()
	local dur = 0.45
	hook.Add("Think", "LD_Homecoming_BootFade", function()
		if not IsValid(chan) then
			hook.Remove("Think", "LD_Homecoming_BootFade")
			return
		end
		local e = math.Clamp((CurTime() - t0) / dur, 0, 1)
		chan:SetVolume(startVol * (1 - e))
		if e >= 1 then
			chan:Stop()
			hook.Remove("Think", "LD_Homecoming_BootFade")
		end
	end)
end

function SFX.HasBoot()
	return HasCustom(PATHS.boot.custom)
end

