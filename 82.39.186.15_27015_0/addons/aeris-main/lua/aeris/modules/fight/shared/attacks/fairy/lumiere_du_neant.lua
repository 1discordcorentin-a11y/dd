-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/lumiere_du_neant.lua
local ATTACK = {}

ATTACK.ID = "lumiere_du_neant"
ATTACK.Name = "Lumière du Néant"
ATTACK.Description = "Un faisceau de lumière continue qui inflige des dégâts devant soi"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 4.5
ATTACK.Range = 650
ATTACK.AngleRange = 45
ATTACK.Duration = 3
ATTACK.TickInterval = 0.25
ATTACK.ThinkInterval = 0.05
ATTACK.BeamWidth = 60
ATTACK.SlowMultiplier = 0.55
ATTACK.SlowDuration = 0.6
ATTACK.Fov = 105
ATTACK.FovTween = 0.3
ATTACK.ViewHeightBonus = 28
ATTACK.Particle = "[5]_blood_beam_burn"

PrecacheParticleSystem(ATTACK.Particle)

local NET_HUD = "Aeris.Fight:LumiereDuNeant:HUD"
local NET_BEAM = "Aeris.Fight:LumiereDuNeant:Beam"

if SERVER then
	util.AddNetworkString(NET_HUD)
	util.AddNetworkString(NET_BEAM)
end

local function SyncBreathHUD(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start(NET_HUD)
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Send(pPlayer)
end

local function BroadcastBeam(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start(NET_BEAM)
		net.WriteEntity(pPlayer)
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Broadcast()
end

local function GetTimerName(pPlayer)
	return "Aeris.Fight:LumiereDuNeant:" .. pPlayer:EntIndex()
end

local function GetBeamOrigin(pPlayer)
	if Aeris.Bones then
		local vBreath = Aeris.Bones:GetBreathPos(pPlayer)
		if vBreath then return vBreath end
	end

	return pPlayer:EyePos()
end

local function GetBeamEnd(pPlayer)
	local vOrigin = GetBeamOrigin(pPlayer)
	local vDir = pPlayer:GetAimVector()
	local tTrace = util.TraceLine({
		start = vOrigin,
		endpos = vOrigin + vDir * ATTACK.Range,
		filter = pPlayer,
		mask = MASK_SHOT
	})

	return tTrace.HitPos, vOrigin, vDir
end

local function ClearSlows(tSlowed)
	if not tSlowed then return end

	for pTarget, sBoostID in pairs(tSlowed) do
		if IsValid(pTarget) and sBoostID then
			pTarget:RemoveSpeedBoost(sBoostID)
		end

		tSlowed[pTarget] = nil
	end
end

local function ApplySlow(pTarget, tSlowed)
	if tSlowed[pTarget] then
		pTarget:RemoveSpeedBoost(tSlowed[pTarget])
	end

	tSlowed[pTarget] = pTarget:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
end

local function RestoreAttackerView(pPlayer)
	if not IsValid(pPlayer) then return end

	if pPlayer.AerisLumiereViewOffset then
		pPlayer:SetViewOffset(pPlayer.AerisLumiereViewOffset)
		pPlayer.AerisLumiereViewOffset = nil
	end

	if pPlayer.AerisLumiereViewOffsetDucked then
		pPlayer:SetViewOffsetDucked(pPlayer.AerisLumiereViewOffsetDucked)
		pPlayer.AerisLumiereViewOffsetDucked = nil
	end

	pPlayer:SetFOV(0, ATTACK.FovTween)
end

local function ApplyAttackerView(pPlayer)
	pPlayer.AerisLumiereViewOffset = pPlayer:GetViewOffset()
	pPlayer.AerisLumiereViewOffsetDucked = pPlayer:GetViewOffsetDucked()

	local vBonus = Vector(0, 0, ATTACK.ViewHeightBonus)
	pPlayer:SetViewOffset(pPlayer.AerisLumiereViewOffset + vBonus)
	pPlayer:SetViewOffsetDucked(pPlayer.AerisLumiereViewOffsetDucked + vBonus)
	pPlayer:SetFOV(ATTACK.Fov, ATTACK.FovTween)
end

local function StopBeam(pPlayer)
	local tState = IsValid(pPlayer) and pPlayer.AerisLumiereDuNeant or nil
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

	ClearSlows(tState.slowed)

	if IsValid(pPlayer) then
		if pPlayer.AerisLumiereDuNeantStunned then
			pPlayer:RemoveStun()
			pPlayer.AerisLumiereDuNeantStunned = nil
		end

		RestoreAttackerView(pPlayer)
		pPlayer.AerisFightAttackType = nil
		pPlayer.AerisLumiereDuNeant = nil
		SyncBreathHUD(pPlayer, false)
		BroadcastBeam(pPlayer, false)
		Aeris.Fight:StartCooldown(pPlayer, ATTACK.ID, ATTACK.Cooldown)
	end
end

local function IsPlayerOnBeam(pTarget, vOrigin, vDir, vEnd)
	local vTarget = pTarget:WorldSpaceCenter()
	local vToTarget = vTarget - vOrigin
	local nAlong = vToTarget:Dot(vDir)
	if nAlong < 0 or nAlong > ATTACK.Range then return false end

	local nBeamLen = vOrigin:Distance(vEnd)
	if nAlong > nBeamLen + ATTACK.BeamWidth then return false end

	local vClosest = vOrigin + vDir * nAlong
	local nRadius = pTarget:BoundingRadius() * 0.5

	return vClosest:DistToSqr(vTarget) <= (ATTACK.BeamWidth + nRadius) ^ 2
end

local function DealTickDamage(pPlayer, entParticle, tSlowed)
	local vEnd, vOrigin, vDir = GetBeamEnd(pPlayer)
	local nConeCos = math.cos(math.rad(ATTACK.AngleRange))

	local tTargets = ents.FindInCone(vOrigin, vDir, ATTACK.Range, nConeCos)
	local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Range)
	if eLocked and not table.HasValue(tTargets, eLocked) then tTargets[#tTargets + 1] = eLocked end

	for _, ent in ipairs(tTargets) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
		if Aeris.Fight.IsTrainerPlayer and Aeris.Fight.IsTrainerPlayer(ent) then continue end
		if ent ~= eLocked and not IsPlayerOnBeam(ent, vOrigin, vDir, vEnd) then continue end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(IsValid(entParticle) and entParticle or pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:WorldSpaceCenter())
		ent:TakeDamageInfo(dmg)

		ApplySlow(ent, tSlowed)
	end
end

local function StartBeam(pPlayer)
	local sTimer = GetTimerName(pPlayer)
	local aStartAng = pPlayer:EyeAngles()
	local nEndTime = CurTime() + ATTACK.Duration

	timer.Remove(sTimer)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(GetBeamOrigin(pPlayer))
	entParticle:SetAngles(aStartAng)
	entParticle:SetParent(pPlayer)
	entParticle:SetAnglesParticle(aStartAng)
	entParticle:Spawn()
	entParticle:SetNoDraw(true)

	pPlayer:SetLocalVelocity(vector_origin)
	pPlayer.AerisLumiereDuNeantStunned = true
	pPlayer:Stun()
	pPlayer.AerisFightAttackType = ATTACK.Type
	ApplyAttackerView(pPlayer)

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	local sndLoop = Aeris.Fight.StartLoopSound(pPlayer, Aeris.Fight.Sounds.FairyBeamLoop, true, 0.75, 100)

	local tSlowed = {}
	pPlayer.AerisLumiereDuNeant = {
		particle = entParticle,
		endTime = nEndTime,
		nextDamage = CurTime(),
		timer = sTimer,
		slowed = tSlowed,
		sndLoop = sndLoop,
	}

	SyncBreathHUD(pPlayer, true, ATTACK.Duration)
	BroadcastBeam(pPlayer, true, ATTACK.Duration)
	DealTickDamage(pPlayer, entParticle, tSlowed)
	pPlayer.AerisLumiereDuNeant.nextDamage = CurTime() + ATTACK.TickInterval

	timer.Create(sTimer, ATTACK.ThinkInterval, 0, function()
		local tState = IsValid(pPlayer) and pPlayer.AerisLumiereDuNeant or nil
		if not tState then
			timer.Remove(sTimer)
			return
		end

		if not IsValid(pPlayer) or not pPlayer:Alive() or not pPlayer:KeyDown(IN_ATTACK) then
			StopBeam(pPlayer)
			return
		end

		if CurTime() >= tState.endTime then
			StopBeam(pPlayer)
			return
		end

		if not IsValid(tState.particle) then
			StopBeam(pPlayer)
			return
		end

		local nNow = CurTime()
		local aAng = pPlayer:EyeAngles()
		local vOrigin = GetBeamOrigin(pPlayer)
		tState.particle:SetPos(vOrigin)
		tState.particle:SetAngles(aAng)
		tState.particle:SetAnglesParticle(aAng)

		pPlayer:SetLocalVelocity(vector_origin)

		if nNow < tState.nextDamage then return end

		tState.nextDamage = nNow + ATTACK.TickInterval
		DealTickDamage(pPlayer, tState.particle, tState.slowed)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end
	if pPlayer.AerisLumiereDuNeant then return false end

	StartBeam(pPlayer)
	return false
end

if SERVER then
	hook.Add("StartCommand", "Aeris.Fight:LumiereDuNeant", function(pPlayer, tCmd)
		if not pPlayer.AerisLumiereDuNeant then return end

		tCmd:SetForwardMove(0)
		tCmd:SetSideMove(0)
		tCmd:SetUpMove(0)
		tCmd:RemoveKey(IN_JUMP)
		tCmd:RemoveKey(IN_DUCK)
		tCmd:RemoveKey(IN_SPEED)
	end)

	hook.Add("SetupMove", "Aeris.Fight:LumiereDuNeant", function(pPlayer, mv)
		if not pPlayer.AerisLumiereDuNeant then return end

		mv:SetVelocity(vector_origin)
	end)

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:LumiereDuNeant", function(pPlayer)
		if pPlayer.AerisLumiereDuNeant then
			StopBeam(pPlayer)
		end
	end)

	hook.Add("PlayerDisconnected", "Aeris.Fight:LumiereDuNeant", StopBeam)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tBreathHUD
	local tBeams = {}

	local function StopClientBeam(nId)
		local tBeam = tBeams[nId]
		if not tBeam then return end

		if IsValid(tBeam.fx) then
			if tBeam.fx.StopEmissionAndDestroyImmediately then
				tBeam.fx:StopEmissionAndDestroyImmediately()
			else
				tBeam.fx:StopEmission()
			end
		end

		tBeams[nId] = nil
	end

	local function GetBeamPoints(pAttacker)
		if not IsValid(pAttacker) then return end

		local vFrom = pAttacker:EyePos()
		if Aeris.Bones then
			vFrom = Aeris.Bones:GetBreathPos(pAttacker) or vFrom
		end

		local vDir = pAttacker:GetAimVector()
		local tTrace = util.TraceLine({
			start = vFrom,
			endpos = vFrom + vDir * ATTACK.Range,
			filter = pAttacker,
			mask = MASK_SHOT
		})

		return vFrom, tTrace.HitPos
	end

	local function UpdateBeamPoints(tBeam)
		if not IsValid(tBeam.fx) or not IsValid(tBeam.attacker) then return false end

		local vFrom, vTo = GetBeamPoints(tBeam.attacker)
		if not vFrom or not vTo then return false end

		tBeam.fx:SetControlPoint(0, vFrom)
		tBeam.fx:SetControlPoint(1, vTo)

		local aAng = (vTo - vFrom):Angle()
		if tBeam.fx.SetControlPointOrientation then
			tBeam.fx:SetControlPointOrientation(0, aAng:Forward(), aAng:Right(), aAng:Up())
			tBeam.fx:SetControlPointOrientation(1, aAng:Forward(), aAng:Right(), aAng:Up())
		end

		if tBeam.fx.SetControlPointEntity then
			tBeam.fx:SetControlPointEntity(0, tBeam.attacker)
		end

		return true
	end

	net.Receive(NET_HUD, function()
		if not net.ReadBool() then
			tBreathHUD = nil
			return
		end

		tBreathHUD = {
			start = CurTime(),
			duration = net.ReadFloat()
		}
	end)

	net.Receive(NET_BEAM, function()
		local pAttacker = net.ReadEntity()
		local bActive = net.ReadBool()
		if not IsValid(pAttacker) then return end

		local nId = pAttacker:EntIndex()
		StopClientBeam(nId)

		if not bActive then return end

		local nDuration = net.ReadFloat()
		local vFrom, vTo = GetBeamPoints(pAttacker)
		if not vFrom or not vTo then return end

		local fx = CreateParticleSystemNoEntity(
			ATTACK.Particle,
			(vFrom + vTo) * 0.5,
			(vTo - vFrom):Angle()
		)
		if not IsValid(fx) then return end

		fx:StartEmission()
		fx:SetShouldDraw(true)

		local tBeam = {
			fx = fx,
			attacker = pAttacker,
			endTime = CurTime() + math.max(nDuration, 0.1)
		}
		tBeams[nId] = tBeam

		if not UpdateBeamPoints(tBeam) then
			StopClientBeam(nId)
		end
	end)

	hook.Add("Think", "Aeris.Fight:LumiereDuNeantBeam", function()
		local nNow = CurTime()

		for nId, tBeam in pairs(tBeams) do
			if nNow >= tBeam.endTime or not UpdateBeamPoints(tBeam) then
				StopClientBeam(nId)
			end
		end
	end)

	hook.Add("HUDPaint", "Aeris.Fight:LumiereDuNeant", function()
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

		draw.SimpleText(
			"Temps restant : " .. ATTACK.Name,
			Aeris:Font(22, "Medium"),
			iX,
			iY - RY(8),
			color_white,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM
		)
		draw.SimpleText(
			string.format("%.1fs", nLeft),
			Aeris:Font(22, "Medium"),
			iX + iW,
			iY - RY(8),
			color_white,
			TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_BOTTOM
		)
	end)
end

