-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/blackleg_4.lua
local ATTACK = {}
local Blackleg = Aeris.Fight.Blackleg

ATTACK.ID = "blackleg_4"
ATTACK.Name = "Frappe Atlas"
ATTACK.Description = "Une charge destructive qui fonce sur l'ennemi ciblé"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 2.5

ATTACK.Damage = 54
ATTACK.ChargeSpeed = 1200
ATTACK.GrabDistance = 120
ATTACK.LockRange = 800

local function FindGrabbed(pPlayer, eLocked)
	if Aeris.Fight.CanHitLocked(pPlayer, eLocked) then
		local vPath = eLocked:GetPos() - pPlayer:GetPos()

		return vPath:Length2D() < ATTACK.GrabDistance and eLocked
	end

	local tTrace = Aeris.Fight.SimpleTrace(pPlayer, 100, 50)
	local pTarget = tTrace and tTrace.Entity
	if not Aeris.Fight.IsTarget(pTarget) or Aeris.Fight.IsFriendly(pPlayer, pTarget) then return end

	local vPath = pTarget:GetPos() - pPlayer:GetPos()
	if vPath:Length() >= ATTACK.GrabDistance or pPlayer:GetForward():Dot(vPath:GetNormalized()) <= 0.3 then return end

	return pTarget
end

local function SlamPhase(pPlayer, pTarget, tAttackData)
	if not IsValid(pPlayer) or not IsValid(pTarget) then return end
	if Aeris.Fight.IsFriendly(pPlayer, pTarget) then return end

	tAttackData.phase = "slamming"

	Blackleg.DealDamage(pPlayer, pTarget, ATTACK.Damage)
	ParticleEffect("martialhit_spike", pTarget:GetPos() + Vector(0, 0, 50), Angle(0, 0, 0), pTarget)
	pTarget:EmitSound("aeris/combat/blackleg/attack_4_final.wav", 120, 70)

	if not pTarget:OnGround() then
		local vSlamForce = Vector(0, 0, -800) + pPlayer:GetForward() * 400
		pTarget:Velocity(vSlamForce, function()
			if not IsValid(pTarget) then return end

			pTarget.forcedViewAngle = nil
			pTarget:Animation("m_beaten_aerial_downtofloor_conect_tostand")

			if IsValid(pTarget) then
				ParticleEffect("dust_conquer_ring_little", pTarget:GetPos(), Angle(0, 0, 0), pTarget)
				pTarget:EmitSound("aeris/combat/blackleg/ground_1.wav", 80, 80)
			end
		end)
	else
		pTarget.forcedViewAngle = nil
	end

	timer.Simple(0.1, function()
		if IsValid(pPlayer) and not pPlayer:IsOnGround() then
			pPlayer:Velocity(Vector(0, 0, -300) + pPlayer:GetForward() * 200)
		end
	end)
end

local function AerialPhase(pPlayer, pTarget, tAttackData)
	if not IsValid(pPlayer) or not IsValid(pTarget) then return end
	if Aeris.Fight.IsFriendly(pPlayer, pTarget) then return end

	tAttackData.phase = "aerial"

	local vUpwardForce = Vector(0, 0, 600) + pPlayer:GetForward() * 200
	pPlayer:SetVelocity(vUpwardForce)
	pTarget:SetVelocity(vUpwardForce)

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")

	pTarget:Animation("m_beaten_spinblowoff_bound_loop", {
		rateFloat = 1,
		isLooped = true,
	})

	local sAerialTimer = "Aeris.Fight:Blackleg4:Aerial:" .. pPlayer:SteamID64()
	timer.Create(sAerialTimer, 0.05, 15, function()
		if not IsValid(pPlayer) or not IsValid(pTarget) or Aeris.Fight.IsFriendly(pPlayer, pTarget) then
			timer.Remove(sAerialTimer)
			return
		end

		local nDistance = pPlayer:GetPos():Distance(pTarget:GetPos())
		if nDistance > 100 and not pTarget.AerisDummy then
			local vDir = (pPlayer:GetPos() - pTarget:GetPos()):GetNormalized()
			pTarget:SetPos(pPlayer:GetPos() - vDir * 80)
		end
	end)

	timer.Simple(0.6, function()
		if not IsValid(pPlayer) or not IsValid(pTarget) then
			timer.Remove(sAerialTimer)
			return
		end

		timer.Remove(sAerialTimer)
		SlamPhase(pPlayer, pTarget, tAttackData)
	end)
end

local function GrabAndLift(pPlayer, pTarget, tAttackData)
	if not IsValid(pPlayer) or not IsValid(pTarget) then return end
	if Aeris.Fight.IsFriendly(pPlayer, pTarget) then return end

	Blackleg.ClearStunnedEye(pTarget)
	Blackleg.ForceLookAt(pTarget, pPlayer)

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")

	local vDir = (pTarget:GetPos() - pPlayer:GetPos())
	vDir:Normalize()
	pTarget:SetVelocity(vDir * 600)
	pTarget:Animation("m_beaten_spinblowoff_bound_start")

	timer.Simple(0.65, function()
		if not IsValid(pPlayer) or not IsValid(pTarget) then return end

		ParticleEffect("martialhit_spike", pTarget:GetPos() + Vector(0, 0, 30), Angle(0, 0, 0), pTarget)
		pTarget:EmitSound("aeris/combat/blackleg/hit_" .. math.random(1, 3) .. "_v2.wav", 75, 100)
		AerialPhase(pPlayer, pTarget, tAttackData)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local tAttackData = {
		phase = "charging",
		target = nil,
		startPos = pPlayer:GetPos(),
		grabbed = false
	}

	local tInitialTrace = Aeris.Fight.SimpleTrace(pPlayer, 120, 40)
	local pInitialTarget = tInitialTrace and tInitialTrace.Entity

	if IsValid(pInitialTarget) and Aeris.Fight.IsTarget(pInitialTarget) and not Aeris.Fight.IsFriendly(pPlayer, pInitialTarget) then
		local nInitialDistance = pPlayer:GetPos():Distance(pInitialTarget:GetPos())

		if nInitialDistance < 80 then
			tAttackData.target = pInitialTarget
			tAttackData.grabbed = true
			tAttackData.phase = "grabbing"

			timer.Simple(0.2, function()
				if IsValid(pPlayer) and IsValid(pInitialTarget) then
					GrabAndLift(pPlayer, pInitialTarget, tAttackData)
				end
			end)

			return
		end
	end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")

	local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.LockRange)
	local sChargeTimer = "Aeris.Fight:Blackleg4:Charge:" .. pPlayer:SteamID64()
	timer.Simple(0.1, function()
		if not IsValid(pPlayer) then return end

		ParticleEffectAttach("dust_block_sharp_all", PATTACH_POINT_FOLLOW, pPlayer, 0)
		pPlayer:SimulateMovement(Vector(1, 0, 0), ATTACK.ChargeSpeed, 1.0)
		pPlayer:EmitSound("aeris/combat/blackleg/woosh_" .. math.random(1, 3) .. "_v2.wav", 120, 100)

		timer.Create(sChargeTimer, 0.05, 20, function()
			if not IsValid(pPlayer) or tAttackData.grabbed then
				timer.Remove(sChargeTimer)
				return
			end

			local pTarget = FindGrabbed(pPlayer, eLocked)
			if not pTarget then return end

			pPlayer:StopSimulateMovement()
			tAttackData.target = pTarget
			tAttackData.grabbed = true
			tAttackData.phase = "grabbing"

			timer.Remove(sChargeTimer)
			GrabAndLift(pPlayer, pTarget, tAttackData)
		end)
	end)

	timer.Simple(1.0, function()
		if IsValid(pPlayer) and not tAttackData.grabbed then
			timer.Remove(sChargeTimer)
			pPlayer:ResetAnimation()
			pPlayer:StopSimulateMovement()
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

