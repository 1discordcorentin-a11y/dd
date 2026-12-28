-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/souffle_de_poison.lua
local ATTACK = {}

ATTACK.ID = "souffle_de_poison"
ATTACK.Name = "Éructation"
ATTACK.Description = "Un souffle toxique en cône qui blesse en continu les ennemis devant soi"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/poison/poison4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 8
ATTACK.Range = 450
ATTACK.AngleRange = 30
ATTACK.Duration = 2.5
ATTACK.TickInterval = 0.5
ATTACK.ThinkInterval = 0.1
ATTACK.MaxTurnDelta = 45
ATTACK.TurnSpeed = 28
ATTACK.Particle = "izox_salamandre_souffle"

if SERVER then
	util.AddNetworkString("Aeris.Fight:SouffleDePoison")
end

local function SyncBreathHUD(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start("Aeris.Fight:SouffleDePoison")
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Send(pPlayer)
end

local function GetTimerName(pPlayer)
	return "Aeris.Fight:SouffleDePoison:" .. pPlayer:EntIndex()
end

local function ClampAimAngles(aStart, aWant, nMaxDelta)
	local nYawDelta = math.NormalizeAngle(aWant.y - aStart.y)
	local nPitchDelta = aWant.p - aStart.p

	nYawDelta = math.Clamp(nYawDelta, -nMaxDelta, nMaxDelta)
	nPitchDelta = math.Clamp(nPitchDelta, -nMaxDelta, nMaxDelta)

	return Angle(aStart.p + nPitchDelta, aStart.y + nYawDelta, 0)
end

local function StepAimAngles(aCurrent, aTarget, nSpeed, nDelta)
	local nYawDiff = math.NormalizeAngle(aTarget.y - aCurrent.y)
	local nPitchDiff = aTarget.p - aCurrent.p
	local nMaxStep = nSpeed * nDelta

	nYawDiff = math.Clamp(nYawDiff, -nMaxStep, nMaxStep)
	nPitchDiff = math.Clamp(nPitchDiff, -nMaxStep, nMaxStep)

	return Angle(aCurrent.p + nPitchDiff, aCurrent.y + nYawDiff, 0)
end

local function StopBreath(pPlayer)
	local tState = IsValid(pPlayer) and pPlayer.AerisSouffleDePoison or nil
	local sTimer = tState and tState.timer or (IsValid(pPlayer) and GetTimerName(pPlayer))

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
		if pPlayer.AerisSouffleDePoisonStunned then
			pPlayer:RemoveStun()
			pPlayer.AerisSouffleDePoisonStunned = nil
		end

		pPlayer.AerisSouffleDePoison = nil
		SyncBreathHUD(pPlayer, false)
		Aeris.Fight:StartCooldown(pPlayer, ATTACK.ID, ATTACK.Cooldown)
	end
end

local function DealTickDamage(pPlayer, entParticle)
	local vOrigin = pPlayer:EyePos()
	local vDir = pPlayer:GetAimVector()
	local nConeCos = math.cos(math.rad(ATTACK.AngleRange))

	for _, ent in ipairs(ents.FindInCone(vOrigin, vDir, ATTACK.Range, nConeCos)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(entParticle)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:GetPos())
		ent:TakeDamageInfo(dmg)

		Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.PoisonHit, true, math.Rand(0.75, 1), math.random(90, 110))
	end
end

local function StartBreath(pPlayer)
	local sTimer = GetTimerName(pPlayer)
	local aStartAng = pPlayer:EyeAngles()
	local nEndTime = CurTime() + ATTACK.Duration
	local nNextDamage = CurTime()

	timer.Remove(sTimer)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pPlayer:EyePos())
	entParticle:SetAngles(aStartAng)
	entParticle:SetParent(pPlayer)
	entParticle:SetAnglesParticle(aStartAng)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	pPlayer:SetLocalVelocity(vector_origin)
	pPlayer.AerisSouffleDePoisonStunned = true
	pPlayer:Stun()

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PoisonCast, true, 0.95, math.random(96, 104))

	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.PoisonBreathLoop, true, 0.7, 100)

	pPlayer.AerisSouffleDePoison = {
		particle = entParticle,
		sndLoop = sndLoop,
		startAng = aStartAng,
		currentAng = Angle(aStartAng.p, aStartAng.y, 0),
		endTime = nEndTime,
		nextDamage = nNextDamage,
		timer = sTimer,
		lastThink = CurTime(),
	}

	SyncBreathHUD(pPlayer, true, ATTACK.Duration)
	DealTickDamage(pPlayer, entParticle)
	pPlayer.AerisSouffleDePoison.nextDamage = CurTime() + ATTACK.TickInterval

	timer.Create(sTimer, ATTACK.ThinkInterval, 0, function()
		local tState = IsValid(pPlayer) and pPlayer.AerisSouffleDePoison or nil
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

		local nNow = CurTime()
		local nDelta = math.max(nNow - (tState.lastThink or nNow), ATTACK.ThinkInterval)
		tState.lastThink = nNow

		local aWanted = ClampAimAngles(tState.startAng, pPlayer:EyeAngles(), ATTACK.MaxTurnDelta)
		if Aeris.Fight.GetLockedTarget(pPlayer) then
			tState.currentAng = pPlayer:EyeAngles()
		else
			tState.currentAng = StepAimAngles(tState.currentAng, aWanted, ATTACK.TurnSpeed, nDelta)
		end
		pPlayer:SetEyeAngles(tState.currentAng)

		local aAng = pPlayer:EyeAngles()
		tState.particle:SetPos(pPlayer:EyePos())
		tState.particle:SetAngles(aAng)
		tState.particle:SetAnglesParticle(aAng)

		pPlayer:SetLocalVelocity(vector_origin)

		if nNow < tState.nextDamage then return end

		tState.nextDamage = nNow + ATTACK.TickInterval
		DealTickDamage(pPlayer, tState.particle)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end
	if pPlayer.AerisSouffleDePoison then return false end

	StartBreath(pPlayer)
	return false
end

if SERVER then
	hook.Add("StartCommand", "Aeris.Fight:SouffleDePoison", function(pPlayer, tCmd)
		if not pPlayer.AerisSouffleDePoison then return end

		tCmd:SetForwardMove(0)
		tCmd:SetSideMove(0)
		tCmd:SetUpMove(0)
		tCmd:RemoveKey(IN_JUMP)
		tCmd:RemoveKey(IN_DUCK)
		tCmd:RemoveKey(IN_SPEED)
	end)

	hook.Add("SetupMove", "Aeris.Fight:SouffleDePoison", function(pPlayer, mv)
		if not pPlayer.AerisSouffleDePoison then return end

		mv:SetVelocity(vector_origin)
	end)

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:SouffleDePoison", function(pPlayer)
		if pPlayer.AerisSouffleDePoison then
			StopBreath(pPlayer)
		end
	end)

	hook.Add("PlayerDisconnected", "Aeris.Fight:SouffleDePoison", StopBreath)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tBreathHUD

	net.Receive("Aeris.Fight:SouffleDePoison", function()
		if not net.ReadBool() then
			tBreathHUD = nil
			return
		end

		tBreathHUD = {
			start = CurTime(),
			duration = net.ReadFloat(),
		}
	end)

	hook.Add("HUDPaint", "Aeris.Fight:SouffleDePoison", function()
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
				RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(167, 97, 197), mMat)
			end)
		end

		draw.SimpleText("Temps restant : " .. ATTACK.Name, Aeris:Font(22, "Medium"), iX, iY - RY(8), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(string.format("%.1fs", nLeft), Aeris:Font(22, "Medium"), iX + iW, iY - RY(8), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end)
end

