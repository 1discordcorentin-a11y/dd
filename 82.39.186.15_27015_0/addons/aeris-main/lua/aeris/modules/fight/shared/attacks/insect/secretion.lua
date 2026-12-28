-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/secretion.lua
local ATTACK = {}

ATTACK.ID = "secretion"
ATTACK.Name = "Sécrétion"
ATTACK.Description = "Une sécrétion toxique qui blesse et ralentit l'ennemi ciblé"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 25
ATTACK.Distance = 550
ATTACK.TargetTraceSize = 40
ATTACK.SlowMultiplier = 0.55
ATTACK.SlowDuration = 3.5
ATTACK.HitDelay = 0.5
ATTACK.BeamDuration = 0.75
ATTACK.EffectDuration = 3.5
ATTACK.HeightOffset = 50
ATTACK.BeamParticle = "[10]_light_beam_add_2_copy"
ATTACK.EffectParticle = "[26]_snake_catch"

PrecacheParticleSystem(ATTACK.BeamParticle)
PrecacheParticleSystem(ATTACK.EffectParticle)

local NET_BEAM = "Aeris.Fight:Secretion:Beam"

if SERVER then
	util.AddNetworkString(NET_BEAM)
end

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

local function GetHitTimerName(pAttacker, pTarget)
	return "Aeris.Fight:Secretion:Hit:" .. pAttacker:EntIndex() .. ":" .. pTarget:EntIndex()
end

local function BroadcastBeam(pAttacker, pTarget)
	net.Start(NET_BEAM)
		net.WriteEntity(pAttacker)
		net.WriteEntity(pTarget)
		net.WriteFloat(ATTACK.BeamDuration)
	net.Broadcast()
end

local function ApplyHit(pPlayer, pTarget, sndLoop)
	if not IsValid(pPlayer) or not IsValid(pTarget) or not pTarget:Alive() then return end

	if sndLoop then
		Aeris.Fight.StopLoopSound(sndLoop)
	end

	local vLocalPos = Vector(0, 0, ATTACK.HeightOffset)

	local entParticle = ents.Create("heal_entity")
	if IsValid(entParticle) then
		entParticle.AerisAttackType = ATTACK.Type
		entParticle:SetOwner(pPlayer)
		entParticle:SetPos(pTarget:LocalToWorld(vLocalPos))
		entParticle:SetAngles(angle_zero)
		entParticle:SetParent(pTarget)
		entParticle:SetLocalPos(vLocalPos)
		entParticle:SetParticle(ATTACK.EffectParticle)
		entParticle:Spawn()

		SafeRemoveEntityDelayed(entParticle, ATTACK.EffectDuration)
	end

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.Damage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(IsValid(entParticle) and entParticle or pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(pTarget:GetPos() + vLocalPos)
	pTarget:TakeDamageInfo(dmg)
	Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.SecretionHit, true, math.Rand(0.75, 1), math.random(90, 110))

	pTarget:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	BroadcastBeam(pPlayer, pTarget)
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.SecretionStart, true, 0.95, math.random(96, 104))
	local sndLoop = nil

	local sTimer = GetHitTimerName(pPlayer, pTarget)
	timer.Remove(sTimer)
	timer.Create(sTimer, ATTACK.HitDelay, 1, function()
		if not IsValid(pPlayer) or not pPlayer:Alive() then
			if sndLoop then
				Aeris.Fight.StopLoopSound(sndLoop)
			end

			return
		end
		if not IsValid(pTarget) or not pTarget:Alive() then
			if sndLoop then
				Aeris.Fight.StopLoopSound(sndLoop)
			end

			return
		end

		ApplyHit(pPlayer, pTarget, sndLoop)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("Secretion", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

if CLIENT then
	local tBeams = {}

	local function StopBeam(nId)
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

	local function GetBeamAnchor(pEnt)
		if not IsValid(pEnt) then return end

		return pEnt:WorldSpaceCenter()
	end

	local function UpdateBeamPoints(tBeam)
		if not IsValid(tBeam.fx) then return false end
		if not IsValid(tBeam.attacker) or not IsValid(tBeam.target) then return false end

		local vFrom = GetBeamAnchor(tBeam.attacker)
		local vTo = GetBeamAnchor(tBeam.target)
		if not vFrom or not vTo then return false end

		tBeam.fx:SetControlPoint(0, vFrom)
		tBeam.fx:SetControlPoint(1, vTo)

		if tBeam.fx.SetControlPointEntity then
			tBeam.fx:SetControlPointEntity(0, tBeam.attacker)
			tBeam.fx:SetControlPointEntity(1, tBeam.target)
		end

		return true
	end

	net.Receive(NET_BEAM, function()
		local pAttacker = net.ReadEntity()
		local pTarget = net.ReadEntity()
		local nDuration = net.ReadFloat()
		if not IsValid(pAttacker) or not IsValid(pTarget) then return end

		local nId = pAttacker:EntIndex() .. ":" .. pTarget:EntIndex()
		StopBeam(nId)

		local vFrom = GetBeamAnchor(pAttacker)
		local vTo = GetBeamAnchor(pTarget)
		if not vFrom or not vTo then return end

		local fx = CreateParticleSystemNoEntity(
			ATTACK.BeamParticle,
			(vFrom + vTo) * 0.5,
			(vTo - vFrom):Angle()
		)
		if not IsValid(fx) then return end

		fx:StartEmission()
		fx:SetShouldDraw(true)

		local tBeam = {
			fx = fx,
			attacker = pAttacker,
			target = pTarget,
			endTime = CurTime() + math.max(nDuration, ATTACK.HitDelay + 0.1)
		}
		tBeams[nId] = tBeam

		if not UpdateBeamPoints(tBeam) then
			StopBeam(nId)
		end
	end)

	hook.Add("Think", "Aeris.Fight:SecretionBeam", function()
		local nNow = CurTime()

		for nId, tBeam in pairs(tBeams) do
			if nNow >= tBeam.endTime or not UpdateBeamPoints(tBeam) then
				StopBeam(nId)
			end
		end
	end)
end

