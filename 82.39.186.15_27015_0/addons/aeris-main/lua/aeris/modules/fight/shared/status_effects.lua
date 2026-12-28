-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/status_effects.lua
Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Status = Aeris.Fight.Status or {}

local VULNERABLE_MULT = 1.25

function Aeris.Fight.Status.IsVulnerable(pPlayer)
	if not IsValid(pPlayer) then return false end
	return pPlayer.AerisVulnerableUntil and CurTime() < pPlayer.AerisVulnerableUntil
end

function Aeris.Fight.Status.GetDamageMultiplier(pPlayer)
	if Aeris.Fight.Status.IsVulnerable(pPlayer) then
		return VULNERABLE_MULT
	end

	return 1
end

function Aeris.Fight.Status.ApplyVulnerable(pPlayer, nDuration)
	if not SERVER or not IsValid(pPlayer) or not nDuration or nDuration <= 0 then return end
	if Aeris.Fight.IsUntouchable(pPlayer) or Aeris.Fight.IsDodging(pPlayer) then return end

	local nEnd = CurTime() + nDuration
	pPlayer.AerisVulnerableUntil = math.max(pPlayer.AerisVulnerableUntil or 0, nEnd)

	local sTimer = "Aeris.Fight:Vulnerable:" .. pPlayer:EntIndex()
	timer.Create(sTimer, nDuration, 1, function()
		if not IsValid(pPlayer) then return end
		if pPlayer.AerisVulnerableUntil and CurTime() >= pPlayer.AerisVulnerableUntil then
			pPlayer.AerisVulnerableUntil = nil
		end
	end)
end

function Aeris.Fight.Status.ApplyCantAttack(pPlayer, nDuration)
	if not SERVER or not IsValid(pPlayer) or not nDuration or nDuration <= 0 then return end

	pPlayer.cantAttack = math.max(pPlayer.cantAttack or 0, CurTime() + nDuration)
end

function Aeris.Fight.Status.IsDisabled(pPlayer)
	if pPlayer.AerisSleep or IsValid(pPlayer.AerisWaterPrisonVictim) then return true end
	if Aeris.Fight.Status.IsFrozen(pPlayer) then return true end

	return CurTime() < (pPlayer.AerisDazedUntil or 0)
end

function Aeris.Fight.Status.CanAttack(pPlayer)
	if not IsValid(pPlayer) or Aeris.Fight.Status.IsDisabled(pPlayer) then return false end

	return not pPlayer.cantAttack or CurTime() >= pPlayer.cantAttack
end

function Aeris.Fight.Status.IsFrozen(pPlayer)
	if not IsValid(pPlayer) then return false end
	return pPlayer.AerisFrozen and CurTime() < (pPlayer.AerisFrozen.endTime or 0)
end

function Aeris.Fight.Status.ClearFreeze(pPlayer)
	if not IsValid(pPlayer) or not pPlayer.AerisFrozen then return end

	local tState = pPlayer.AerisFrozen
	if tState.tickTimer then
		timer.Remove(tState.tickTimer)
	end

	if IsValid(tState.particle) then
		tState.particle:Remove()
	end

	if pPlayer.AerisFrozenStunned then
		pPlayer:RemoveStun()
		pPlayer.AerisFrozenStunned = nil
	end

	pPlayer:Freeze(false)
	pPlayer.AerisFrozen = nil
end

function Aeris.Fight.Status.ApplyFreeze(pPlayer, nDuration, pAttacker, eInflictor, nTickDamage, nTickInterval, sAttackType)
	if not SERVER or not IsValid(pPlayer) or not nDuration or nDuration <= 0 then return end
	if Aeris.Fight.IsUntouchable(pPlayer) or Aeris.Fight.IsDodging(pPlayer) then return end

	Aeris.Fight.Status.ClearFreeze(pPlayer)

	local nEndTime = CurTime() + nDuration
	local sTickTimer = "Aeris.Fight:FreezeTick:" .. pPlayer:EntIndex()

	pPlayer:Freeze(true)
	pPlayer.AerisFrozenStunned = true
	pPlayer:Stun()

	local tFrozen = {
		endTime = nEndTime,
		attacker = pAttacker,
		inflictor = eInflictor,
		tickDamage = nTickDamage or 8,
		tickInterval = nTickInterval or 0.5,
		attackType = sAttackType or "ice",
		tickTimer = sTickTimer,
	}
	pPlayer.AerisFrozen = tFrozen

	local function DealFreezeTick()
		if not IsValid(pPlayer) or not Aeris.Fight.Status.IsFrozen(pPlayer) then
			timer.Remove(sTickTimer)
			return
		end

		local tState = pPlayer.AerisFrozen
		local dmg = DamageInfo()
		dmg:SetDamage(tState.tickDamage)
		dmg:SetAttacker(IsValid(tState.attacker) and tState.attacker or pPlayer)
		dmg:SetInflictor(IsValid(tState.inflictor) and tState.inflictor or pPlayer)
		dmg:SetDamageType(DAMAGE_BLEU)
		dmg:SetDamagePosition(pPlayer:GetPos())
		pPlayer.AerisAcceptFreezeTick = true
		pPlayer:TakeDamageInfo(dmg)
		pPlayer.AerisAcceptFreezeTick = nil
	end

	DealFreezeTick()
	if not Aeris.Fight.Status.IsFrozen(pPlayer) then return end

	timer.Create(sTickTimer, pPlayer.AerisFrozen.tickInterval, 0, DealFreezeTick)

	timer.Simple(nDuration, function()
		if IsValid(pPlayer) and pPlayer.AerisFrozen == tFrozen then
			Aeris.Fight.Status.ClearFreeze(pPlayer)
		end
	end)
end

function Aeris.Fight.Status.IsBurning(pPlayer)
	if not IsValid(pPlayer) then return false end
	return pPlayer.AerisBurn and CurTime() < (pPlayer.AerisBurn.endTime or 0)
end

function Aeris.Fight.Status.ClearBurn(pPlayer)
	if not IsValid(pPlayer) or not pPlayer.AerisBurn then return end

	local tState = pPlayer.AerisBurn
	if tState.tickTimer then
		timer.Remove(tState.tickTimer)
	end

	pPlayer.AerisBurn = nil
end

function Aeris.Fight.Status.ApplyBurn(pPlayer, nDuration, pAttacker, eInflictor, nTickDamage, nTickInterval, bImmediateTick)
	if not SERVER or not IsValid(pPlayer) or not nDuration or nDuration <= 0 then return end
	if Aeris.Fight.IsUntouchable(pPlayer) or Aeris.Fight.IsDodging(pPlayer) then return end
	if Aeris.Fight.IsWildPokemon(pPlayer) and Aeris.Fight.IsWildPokemon(pAttacker) then return end

	Aeris.Fight.Status.ClearBurn(pPlayer)

	local nEndTime = CurTime() + nDuration
	local sTickTimer = "Aeris.Fight:BurnTick:" .. pPlayer:EntIndex()

	local tBurn = {
		endTime = nEndTime,
		attacker = pAttacker,
		inflictor = eInflictor,
		tickDamage = nTickDamage or 10,
		tickInterval = nTickInterval or 0.5,
		tickTimer = sTickTimer,
	}
	pPlayer.AerisBurn = tBurn

	local function DealBurnTick()
		if not IsValid(pPlayer) or not Aeris.Fight.Status.IsBurning(pPlayer) then
			timer.Remove(sTickTimer)
			pPlayer.AerisBurn = nil

			return
		end

		local tState = pPlayer.AerisBurn
		local dmg = DamageInfo()
		dmg:SetDamage(tState.tickDamage * Aeris.Weather.GetBurnMultiplier(pPlayer:GetPos()))
		dmg:SetAttacker(IsValid(tState.attacker) and tState.attacker or pPlayer)
		dmg:SetInflictor(IsValid(tState.inflictor) and tState.inflictor or pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(pPlayer:GetPos())
		pPlayer.AerisBurnTick = true
		pPlayer:TakeDamageInfo(dmg)
		pPlayer.AerisBurnTick = nil
	end

	if bImmediateTick ~= false then
		DealBurnTick()
	end

	if not Aeris.Fight.Status.IsBurning(pPlayer) then return end

	timer.Create(sTickTimer, pPlayer.AerisBurn.tickInterval, 0, DealBurnTick)

	timer.Simple(nDuration, function()
		if IsValid(pPlayer) and pPlayer.AerisBurn == tBurn then
			Aeris.Fight.Status.ClearBurn(pPlayer)
		end
	end)
end

function Aeris.Fight.Status.ClearSleep(pPlayer)
	if not IsValid(pPlayer) or not pPlayer.AerisSleep then return end

	local tState = pPlayer.AerisSleep
	if tState.endTimer then
		timer.Remove(tState.endTimer)
	end

	if IsValid(tState.particle) then
		tState.particle:Remove()
	end

	if pPlayer.AerisSleepStunned then
		pPlayer:RemoveStun()
		pPlayer.AerisSleepStunned = nil
	end

	pPlayer:RemoveBlur()
	pPlayer.AerisSleep = nil
end

function Aeris.Fight.Status.ApplySleep(pPlayer, nDuration, pAttacker, sSleepParticle)
	if not SERVER or not IsValid(pPlayer) or not nDuration or nDuration <= 0 then return end
	if Aeris.Fight.IsUntouchable(pPlayer) or Aeris.Fight.IsDodging(pPlayer) then return end

	Aeris.Fight.Status.ClearSleep(pPlayer)

	local nEndTime = CurTime() + nDuration
	local aLockedAng = Angle(pPlayer:EyeAngles().p, pPlayer:EyeAngles().y, 0)

	pPlayer.AerisSleepStunned = true
	pPlayer:Stun()
	pPlayer:AddBlur(nDuration)

	local entParticle
	if sSleepParticle and sSleepParticle ~= "" then
		entParticle = ents.Create("heal_entity")
		if IsValid(entParticle) then
			local vSleepPos = Aeris.Bones:GetDisplayOverheadPos(pPlayer)
			entParticle.AerisAttackType = "psychic"
			entParticle:SetOwner(pPlayer)
			entParticle:SetPos(vSleepPos)
			entParticle:SetAngles(Angle(0, 0, 0))
			entParticle:SetParent(pPlayer)
			entParticle:SetLocalPos(Aeris.Bones:WorldToParentLocal(pPlayer, vSleepPos))
			entParticle:SetParticle(sSleepParticle)
			entParticle:Spawn()
		end
	end

	local sEndTimer = "Aeris.Fight:Sleep:" .. pPlayer:EntIndex()
	pPlayer.AerisSleep = {
		endTime = nEndTime,
		lockedAng = aLockedAng,
		particle = entParticle,
		endTimer = sEndTimer,
	}

	timer.Create(sEndTimer, nDuration, 1, function()
		if IsValid(pPlayer) then
			Aeris.Fight.Status.ClearSleep(pPlayer)
		end
	end)
end

function Aeris.Fight.Status.ClearPoison(pPlayer)
	Aeris.Fight.ClearResidueTimers(pPlayer)
end

function Aeris.Fight.Status.ApplyParalysis(pPlayer, nDuration, fnClear)
	local tParalysis = pPlayer.AerisParalysis or {}
	pPlayer.AerisParalysis = tParalysis
	tParalysis[fnClear] = true

	timer.Simple(nDuration, function()
		if not IsValid(pPlayer) or not tParalysis[fnClear] then return end

		tParalysis[fnClear] = nil
		if not next(tParalysis) then pPlayer.AerisParalysis = nil end
		fnClear()
	end)
end

function Aeris.Fight.Status.ApplyParalysisSlow(pPlayer, nMultiplier, nDuration)
	local sBoostID = pPlayer:AddSpeed(nMultiplier, nDuration)
	if not sBoostID then return end

	Aeris.Fight.Status.ApplyParalysis(pPlayer, nDuration, function()
		pPlayer:RemoveSpeedBoost(sBoostID)
	end)
end

function Aeris.Fight.Status.ClearParalysis(pPlayer)
	local tParalysis = pPlayer.AerisParalysis
	if not tParalysis then return end

	pPlayer.AerisParalysis = nil
	for fnClear in pairs(tParalysis) do
		tParalysis[fnClear] = nil
		fnClear()
	end
end

function Aeris.Fight.Status.ClearSpinView(pPlayer)
	if not IsValid(pPlayer) or not pPlayer.AerisSpinView then return end

	if pPlayer.AerisSpinView.timer then
		timer.Remove(pPlayer.AerisSpinView.timer)
	end

	pPlayer.AerisSpinView = nil

	if SERVER then
		net.Start("Aeris.Fight:ClearSpinView")
		net.Send(pPlayer)
	end
end

function Aeris.Fight.Status.ApplySpinView(pPlayer, nDuration, nYawSpeed, nPitchSpeed)
	if not SERVER or not IsValid(pPlayer) or not nDuration or nDuration <= 0 then return end
	if Aeris.Fight.IsWildPokemon(pPlayer) then return end
	if Aeris.Fight.IsUntouchable(pPlayer) or Aeris.Fight.IsDodging(pPlayer) then return end

	Aeris.Fight.Status.ClearSpinView(pPlayer)

	local sTimer = "Aeris.Fight:SpinView:" .. pPlayer:EntIndex()
	pPlayer.AerisSpinView = {
		endTime = CurTime() + nDuration,
		yawSpeed = nYawSpeed or 180,
		pitchSpeed = nPitchSpeed or 0,
		timer = sTimer,
	}

	net.Start("Aeris.Fight:SpinView")
		net.WriteFloat(nDuration)
		net.WriteFloat(nYawSpeed or 180)
		net.WriteFloat(nPitchSpeed or 0)
	net.Send(pPlayer)

	timer.Create(sTimer, nDuration, 1, function()
		if IsValid(pPlayer) then
			Aeris.Fight.Status.ClearSpinView(pPlayer)
		end
	end)
end

function Aeris.Fight.Status.ClampInSphere(vPos, vCenter, nRadius)
	local vDelta = vPos - vCenter
	vDelta.z = 0

	local nDist = vDelta:Length()
	if nDist <= nRadius or nDist == 0 then
		return vPos
	end

	return vCenter + vDelta:GetNormalized() * nRadius
end

if SERVER then
	util.AddNetworkString("Aeris.Fight:SpinView")
	util.AddNetworkString("Aeris.Fight:ClearSpinView")

	hook.Add("StartCommand", "Aeris.Fight:StatusSleep", function(pPlayer, tCmd)
		if not pPlayer.AerisSleep then return end

		tCmd:SetViewAngles(pPlayer.AerisSleep.lockedAng)
	end)

	local ATTACHED_EFFECTS = {heal_entity = true, stun_ent = true}

	function Aeris.Fight.Status.ClearAll(pPlayer)
		hook.Run("Aeris.Fight:ClearEffects", pPlayer)

		Aeris.Fight.Status.ClearFreeze(pPlayer)
		Aeris.Fight.Status.ClearBurn(pPlayer)
		Aeris.Fight.Status.ClearSleep(pPlayer)
		Aeris.Fight.Status.ClearSpinView(pPlayer)
		Aeris.Fight.Status.ClearPoison(pPlayer)
		Aeris.Fight.Status.ClearParalysis(pPlayer)
		pPlayer:ClearSpeedBoosts()
		pPlayer:Extinguish()
		pPlayer:RemoveDarkZoneEffect()
		pPlayer:RemoveWaterOverlay()
		pPlayer:SetNW2Int("Aeris:Shield", 0)
		pPlayer.AerisVulnerableUntil = nil
		pPlayer.cantAttack = nil
		pPlayer.forcedViewAngle = nil

		while (pPlayer.stunned or 0) > 0 do
			pPlayer:RemoveStun()
		end

		while (pPlayer.AerisBlurCount or 0) > 0 do
			pPlayer:RemoveBlur()
		end

		for _, eChild in ipairs(pPlayer:GetChildren()) do
			if ATTACHED_EFFECTS[eChild:GetClass()] then eChild:Remove() end
		end
	end

	hook.Add("PlayerDeath", "Aeris.Fight:StatusCleanup", Aeris.Fight.Status.ClearAll)
	hook.Add("PlayerSilentDeath", "Aeris.Fight:StatusCleanup", Aeris.Fight.Status.ClearAll)
	hook.Add("PlayerSpawn", "Aeris.Fight:StatusCleanup", Aeris.Fight.Status.ClearAll)
	hook.Add("Aeris:CharacterApplied", "Aeris.Fight:StatusCleanup", Aeris.Fight.Status.ClearAll)
	hook.Add("Aeris.PokemonCatch:PokemonFaint", "Aeris.Fight:StatusCleanup", Aeris.Fight.Status.ClearAll)

	hook.Add("PlayerDisconnected", "Aeris.Fight:StatusCleanup", function(pPlayer)
		Aeris.Fight.Status.ClearFreeze(pPlayer)
		Aeris.Fight.Status.ClearBurn(pPlayer)
		Aeris.Fight.Status.ClearSleep(pPlayer)
		Aeris.Fight.Status.ClearSpinView(pPlayer)
	end)

	hook.Add("EntityTakeDamage", "Aeris.Fight:SleepWake", function(eTarget, tDmg)
		if not Aeris.Fight.IsTarget(eTarget) then return end
		if not eTarget.AerisSleep then return end
		if tDmg:GetDamage() <= 0 then return end
		if Aeris.Fight.AreTeammates(tDmg:GetAttacker(), eTarget) then return end

		Aeris.Fight.Status.ClearSleep(eTarget)
	end)
end

if CLIENT then
	net.Receive("Aeris.Fight:SpinView", function()
		local nDuration = net.ReadFloat()
		local nYawSpeed = net.ReadFloat()
		local nPitchSpeed = net.ReadFloat()

		LocalPlayer().AerisSpinView = {
			endTime = CurTime() + nDuration,
			yawSpeed = nYawSpeed,
			pitchSpeed = nPitchSpeed,
			pitchVel = 0,
			nextPitchFlip = 0,
		}
	end)

	net.Receive("Aeris.Fight:ClearSpinView", function()
		LocalPlayer().AerisSpinView = nil
	end)

	hook.Add("CreateMove", "Aeris.Fight:SpinView", function(tCmd)
		local pLocal = LocalPlayer()
		local tSpin = pLocal.AerisSpinView
		if not tSpin then return end

		if CurTime() >= tSpin.endTime then
			pLocal.AerisSpinView = nil
			return
		end

		local aAngles = tCmd:GetViewAngles()
		aAngles.y = aAngles.y + tSpin.yawSpeed * FrameTime()

		if tSpin.pitchSpeed and tSpin.pitchSpeed > 0 then
			if CurTime() >= tSpin.nextPitchFlip then
				tSpin.nextPitchFlip = CurTime() + math.Rand(0.05, 0.12)
				tSpin.pitchVel = math.Rand(-tSpin.pitchSpeed, tSpin.pitchSpeed)
			end

			aAngles.p = math.Clamp(aAngles.p + tSpin.pitchVel * FrameTime(), -80, 80)
		end

		aAngles.r = 0
		tCmd:SetViewAngles(aAngles)
	end)
end

