-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/doux_baiser.lua
local ATTACK = {}

ATTACK.ID = "doux_baiser"
ATTACK.Name = "Voix Envoûtante"
ATTACK.Description = "Un charme féerique qui attire jusqu'à deux ennemis vers soi et les empêche d'attaquer"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 3.5

ATTACK.Range = 450
ATTACK.AngleRange = 30
ATTACK.Duration = 3.5
ATTACK.TickInterval = 0.25
ATTACK.ThinkInterval = 0.1
ATTACK.MaxTargets = 2
ATTACK.EffectDuration = 4
ATTACK.FollowDistance = 96
ATTACK.FollowSpeed = 220
ATTACK.FollowForwardMove = 10000
ATTACK.Particle = "passioncoeur3"
ATTACK.VictimParticle = "zpn_fireball_comp08_copy"
ATTACK.ParticleAngleOffset = Angle(0, 90, 0)

if SERVER then
	util.AddNetworkString("Aeris.Fight:DouxBaiser")
end

local function SyncBreathHUD(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start("Aeris.Fight:DouxBaiser")
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Send(pPlayer)
end

local function GetBreathTimerName(pPlayer)
	return "Aeris.Fight:DouxBaiser:" .. pPlayer:EntIndex()
end

local function GetCharmTimerName(pPlayer)
	return "Aeris.Fight:DouxBaiserCharm:" .. pPlayer:EntIndex()
end

local function GetParticleAngles(aEye)
	return aEye + ATTACK.ParticleAngleOffset
end

local function CountTable(t)
	local n = 0
	for _ in pairs(t) do
		n = n + 1
	end

	return n
end

local function ClearCharm(pTarget)
	if not IsValid(pTarget) or not pTarget.AerisDouxBaiser then return end

	local tState = pTarget.AerisDouxBaiser
	if tState.timer then
		timer.Remove(tState.timer)
	end

	if IsValid(tState.particle) then
		tState.particle:Remove()
	end

	pTarget.forcedViewAngle = nil
	pTarget.cantAttack = nil
	pTarget.AerisDouxBaiser = nil
end

local function ApplyCharm(pAttacker, pTarget)
	if not IsValid(pAttacker) or not IsValid(pTarget) or not pTarget:Alive() then return end
	if Aeris.Fight.IsTrainerPlayer and Aeris.Fight.IsTrainerPlayer(pTarget) then return end

	ClearCharm(pTarget)

	local sTimer = GetCharmTimerName(pTarget)
	local nEndTime = CurTime() + ATTACK.EffectDuration

	local entParticle = ents.Create("heal_entity")
	if IsValid(entParticle) then
		local vPos = Aeris.Bones:GetDisplayOverheadPos(pTarget)
		entParticle.AerisAttackType = ATTACK.Type
		entParticle:SetOwner(pAttacker)
		entParticle:SetPos(vPos)
		entParticle:SetAngles(angle_zero)
		entParticle:SetParent(pTarget)
		entParticle:SetLocalPos(Aeris.Bones:WorldToParentLocal(pTarget, vPos))
		entParticle:SetParticle(ATTACK.VictimParticle)
		entParticle:Spawn()
	end

	Aeris.Fight.Status.ApplyCantAttack(pTarget, ATTACK.EffectDuration)

	pTarget.AerisDouxBaiser = {
		attacker = pAttacker,
		endTime = nEndTime,
		particle = entParticle,
		timer = sTimer,
	}

	timer.Create(sTimer, ATTACK.EffectDuration, 1, function()
		if IsValid(pTarget) then
			ClearCharm(pTarget)
		end
	end)
end

local function StopBreath(pPlayer)
	local tState = IsValid(pPlayer) and pPlayer.AerisDouxBaiserBreath or nil
	local sTimer = tState and tState.timer or (IsValid(pPlayer) and GetBreathTimerName(pPlayer))

	if sTimer then
		timer.Remove(sTimer)
	end

	if not tState then return end

	if tState.sndLoop then
		Aeris.Fight.StopLoopSound(tState.sndLoop)
	end

	if IsValid(tState.particle) then
		tState.particle:Remove()
	end

	if IsValid(pPlayer) then
		pPlayer.AerisDouxBaiserBreath = nil
		SyncBreathHUD(pPlayer, false)
		Aeris.Fight:StartCooldown(pPlayer, ATTACK.ID, ATTACK.Cooldown)
	end
end

local function TryCharmTargets(pPlayer, tCharmed)
	local vOrigin = pPlayer:EyePos()
	local vDir = pPlayer:GetAimVector()
	local nConeCos = math.cos(math.rad(ATTACK.AngleRange))
	local tCandidates = {}

	for _, ent in ipairs(ents.FindInCone(vOrigin, vDir, ATTACK.Range, nConeCos)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
		if Aeris.Fight.IsTrainerPlayer and Aeris.Fight.IsTrainerPlayer(ent) then continue end
		if tCharmed[ent] then continue end

		tCandidates[#tCandidates + 1] = {
			player = ent,
			distSqr = vOrigin:DistToSqr(ent:EyePos()),
		}
	end

	table.sort(tCandidates, function(a, b)
		return a.distSqr < b.distSqr
	end)

	for _, tEntry in ipairs(tCandidates) do
		if CountTable(tCharmed) >= ATTACK.MaxTargets then break end

		local pTarget = tEntry.player
		tCharmed[pTarget] = true
		ApplyCharm(pPlayer, pTarget)
	end
end

local function StartBreath(pPlayer)
	local sTimer = GetBreathTimerName(pPlayer)
	local aStartAng = pPlayer:EyeAngles()
	local aParticleAng = GetParticleAngles(aStartAng)
	local nEndTime = CurTime() + ATTACK.Duration

	timer.Remove(sTimer)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pPlayer:EyePos())
	entParticle:SetAngles(aParticleAng)
	entParticle:SetParent(pPlayer)
	entParticle:SetAnglesParticle(aParticleAng)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.FairyKiss, true, 0.95, math.random(96, 104))
	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.PsychicLoopB, true, 0.45, 100)

	local tCharmed = {}
	pPlayer.AerisDouxBaiserBreath = {
		particle = entParticle,
		endTime = nEndTime,
		nextTick = CurTime(),
		timer = sTimer,
		charmed = tCharmed,
		sndLoop = sndLoop,
	}

	SyncBreathHUD(pPlayer, true, ATTACK.Duration)
	TryCharmTargets(pPlayer, tCharmed)
	pPlayer.AerisDouxBaiserBreath.nextTick = CurTime() + ATTACK.TickInterval

	timer.Create(sTimer, ATTACK.ThinkInterval, 0, function()
		local tState = IsValid(pPlayer) and pPlayer.AerisDouxBaiserBreath or nil
		if not tState then
			timer.Remove(sTimer)
			return
		end

		if not IsValid(pPlayer) or not pPlayer:Alive() or not pPlayer:KeyDown(IN_ATTACK) then
			StopBreath(pPlayer)
			return
		end

		if CurTime() >= tState.endTime then
			StopBreath(pPlayer)
			return
		end

		if not IsValid(tState.particle) then
			StopBreath(pPlayer)
			return
		end

		local aAng = GetParticleAngles(pPlayer:EyeAngles())
		tState.particle:SetPos(pPlayer:EyePos())
		tState.particle:SetAngles(aAng)
		tState.particle:SetAnglesParticle(aAng)

		local nNow = CurTime()
		if nNow < tState.nextTick then return end

		tState.nextTick = nNow + ATTACK.TickInterval
		TryCharmTargets(pPlayer, tState.charmed)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end
	if pPlayer.AerisDouxBaiserBreath then return false end

	StartBreath(pPlayer)
	return false
end

if SERVER then
	hook.Add("StartCommand", "Aeris.Fight:DouxBaiserCharm", function(pPlayer, tCmd)
		local tState = pPlayer.AerisDouxBaiser
		if not tState then return end

		local pAttacker = tState.attacker
		if not IsValid(pAttacker) or not pAttacker:Alive() or CurTime() >= (tState.endTime or 0) then
			ClearCharm(pPlayer)
			return
		end

		local vDir = pAttacker:GetPos() - pPlayer:GetPos()
		vDir.z = 0
		local nDist = vDir:Length()
		local aLook = nDist > 0 and vDir:Angle() or pPlayer:EyeAngles()
		aLook.p = math.Clamp(aLook.p, -15, 15)
		aLook.r = 0

		pPlayer.forcedViewAngle = aLook
		tCmd:SetViewAngles(aLook)
		tCmd:SetSideMove(0)
		tCmd:SetUpMove(0)
		tCmd:RemoveKey(IN_JUMP)
		tCmd:RemoveKey(IN_DUCK)
		tCmd:RemoveKey(IN_SPEED)
		tCmd:RemoveKey(IN_ATTACK)
		tCmd:RemoveKey(IN_ATTACK2)
		tCmd:RemoveKey(IN_RELOAD)
		tCmd:RemoveKey(IN_USE)

		if nDist > ATTACK.FollowDistance then
			tCmd:SetForwardMove(ATTACK.FollowForwardMove)
		else
			tCmd:SetForwardMove(0)
		end
	end)

	hook.Add("SetupMove", "Aeris.Fight:DouxBaiserCharm", function(pPlayer, mv)
		if not pPlayer.AerisDouxBaiser then return end

		mv:SetMaxSpeed(ATTACK.FollowSpeed)
		mv:SetMaxClientSpeed(ATTACK.FollowSpeed)
	end)

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:DouxBaiser", function(pPlayer)
		if pPlayer.AerisDouxBaiserBreath then
			StopBreath(pPlayer)
		end

		if pPlayer.AerisDouxBaiser then
			ClearCharm(pPlayer)
		end
	end)

	hook.Add("Aeris:Admin:DutyOn", "Aeris.Fight:DouxBaiser", ClearCharm)

	hook.Add("PlayerDisconnected", "Aeris.Fight:DouxBaiser", function(pPlayer)
		if pPlayer.AerisDouxBaiserBreath then
			StopBreath(pPlayer)
		end

		if pPlayer.AerisDouxBaiser then
			ClearCharm(pPlayer)
		end

		for _, pOther in ipairs(Aeris.Fight.GetTargets()) do
			local tCharm = pOther.AerisDouxBaiser
			if tCharm and tCharm.attacker == pPlayer then
				ClearCharm(pOther)
			end
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tBreathHUD

	net.Receive("Aeris.Fight:DouxBaiser", function()
		if not net.ReadBool() then
			tBreathHUD = nil
			return
		end

		tBreathHUD = {
			start = CurTime(),
			duration = net.ReadFloat(),
		}
	end)

	hook.Add("HUDPaint", "Aeris.Fight:DouxBaiser", function()
		if not Aeris.HUD.ShouldDraw() then return end
		if not tBreathHUD then return end

		local RNDX = Argon and Argon.RNDX
		if not RNDX then return end

		local nElapsed = CurTime() - tBreathHUD.start
		local nDuration = tBreathHUD.duration
		if nElapsed >= nDuration then
			tBreathHUD = nil
			return
		end

		local nLeft = nDuration - nElapsed
		local nFrac = math.Clamp(nLeft / nDuration, 0, 1)

		local mMat = Argon:Material("aeris/fight/effect_bar_hud.png")
		local iW, iH = RY(614), RY(22)
		local iX = ScrW() / 2 - iW / 2
		local iY = ScrH() - RY(100) - iH

		RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(0, 0, 0, 255 * 0.77), mMat)

		if nFrac > 0 then
			Argon:StencilMask(function()
				RNDX.Draw(0, iX, iY, iW * nFrac, iH, color_white)
			end, function()
				RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(233, 149, 224), mMat)
			end)
		end

		draw.SimpleText("Temps restant : " .. ATTACK.Name, Aeris:Font(22, "Medium"), iX, iY - RY(8), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(string.format("%.1fs", nLeft), Aeris:Font(22, "Medium"), iX + iW, iY - RY(8), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end)
end

