-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/tfa_snd_timescale.lua
local sv_cheats_cv = GetConVar("sv_cheats")
local host_timescale_cv = GetConVar("host_timescale")
local ts

local en_cvar = GetConVar("sv_tfa_soundscale")

-- SUNSET PERF 22/12/2026 : appele a chaque son du jeu, serveur et joueurs. Les champs de l'arme sont lus dans sa table, et la
-- vitesse du temps (4 lectures moteur, presque toujours 1) est relue une fois par instant. Meme resultat.
local GetTable = FindMetaTable("Entity").GetTable
local CurTime, GetTimeScale = CurTime, game.GetTimeScale
local instant = -1

hook.Add("EntityEmitSound", "zzz_TFA_EntityEmitSound", function(soundData)
	local ent = soundData.Entity
	local modified
	local weapon

	if ent:IsWeapon() then
		weapon = ent
	elseif ent:IsNPC() or ent:IsPlayer() then
		weapon = ent:GetActiveWeapon()
	end

	local t = weapon and IsValid(weapon) and GetTable(weapon)

	if t and (t.GonnaAdjuctPitch or t.GonnaAdjustVol) and t.IsTFAWeapon then
		if t.GonnaAdjuctPitch then
			soundData.Pitch = soundData.Pitch * t.RequiredPitch
			t.GonnaAdjuctPitch = false
			modified = true
		end

		if t.GonnaAdjustVol then
			soundData.Volume = soundData.Volume * t.RequiredVolume
			t.GonnaAdjustVol = false
			modified = true
		end
	end

	if not en_cvar then return modified end

	local maintenant = CurTime()

	if maintenant ~= instant then
		instant = maintenant
		ts = 1

		if en_cvar:GetBool() then
			ts = GetTimeScale()

			if sv_cheats_cv:GetBool() then
				ts = ts * host_timescale_cv:GetFloat()
			end

			if engine.GetDemoPlaybackTimeScale then
				ts = ts * engine.GetDemoPlaybackTimeScale()
			end
		end
	end

	if ts ~= 1 then
		soundData.Pitch = math.Clamp(soundData.Pitch * ts, 0, 255)
		return true
	end

	return modified
end)

