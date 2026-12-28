-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/blackleg_7.lua
local ATTACK = {}
local Blackleg = Aeris.Fight.Blackleg

ATTACK.ID = "blackleg_7"
ATTACK.Name = "Pied Sauté"
ATTACK.Description = "Un dash explosif qui inflige des dégâts à l'arrivée"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.8

ATTACK.Damage = 54
ATTACK.Distance = 800
ATTACK.Radius = 150
ATTACK.ArcDuration = 0.75

local function SweepHull(pPlayer, vStart, vEnd)
	local vMins, vMaxs = pPlayer:GetHull()

	return util.TraceHull({
		start = vStart,
		endpos = vEnd,
		mins = vMins,
		maxs = vMaxs,
		mask = MASK_PLAYERSOLID,
		filter = function(eEnt) return not eEnt:IsPlayer() and not Aeris.Fight.IsWildPokemon(eEnt) end,
	})
end

local function ComputeArcHeight(pPlayer, vStartPos, vTargetPos)
	local nHeight = math.max((vTargetPos - vStartPos):Length2D() * 0.6, 150)
	local vOrigin = pPlayer:GetPos()

	return nHeight * SweepHull(pPlayer, vOrigin, vOrigin + Vector(0, 0, nHeight)).Fraction
end

local function ComputeTargetPos(pPlayer)
	local tTrace = util.TraceLine({
		start = pPlayer:EyePos(),
		endpos = pPlayer:EyePos() + pPlayer:GetAimVector() * 3000,
		filter = pPlayer
	})

	if not tTrace.Hit then return end

	local vTargetPos = tTrace.HitPos
	local vStartPos = pPlayer:GetPos()
	local nDistance = vStartPos:Distance(vTargetPos)

	if nDistance > ATTACK.Distance then
		local vDirection = (vTargetPos - vStartPos):GetNormalized()
		vTargetPos = vStartPos + vDirection * ATTACK.Distance

		local tGroundTrace = util.TraceLine({
			start = vTargetPos + Vector(0, 0, 100),
			endpos = vTargetPos - Vector(0, 0, 500),
			filter = pPlayer
		})

		if tGroundTrace.Hit then
			vTargetPos = tGroundTrace.HitPos + Vector(0, 0, 10)
		end
	end

	return vStartPos, vTargetPos
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local vStartPos, vTargetPos = ComputeTargetPos(pPlayer)
	local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Distance)
	if eLocked then
		vStartPos, vTargetPos = pPlayer:GetPos(), eLocked:GetPos()
	end
	if not vStartPos or not vTargetPos then return false, true end

	pPlayer.blackleg_7_dashData = {
		start = vStartPos,
		target = vTargetPos,
		eLocked = eLocked,
		arcHeight = ComputeArcHeight(pPlayer, vStartPos, vTargetPos),
		duration = ATTACK.ArcDuration,
		startTime = CurTime(),
	}

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")
	pPlayer:SetMoveType(MOVETYPE_NONE)
end

if SERVER then
	local function RestoreMovement(pPlayer)
		if not IsValid(pPlayer) or not pPlayer:Alive() or pPlayer.blackleg_7_dashData then return end

		pPlayer:SetMoveType(MOVETYPE_WALK)
	end

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:Blackleg7", function(pPlayer)
		if not pPlayer.blackleg_7_dashData then return end

		pPlayer.blackleg_7_dashData = nil
		RestoreMovement(pPlayer)
	end)

	hook.Add("Move", "Aeris.Fight:Blackleg7", function(pPlayer, tMove)
		if not pPlayer.blackleg_7_dashData then return end

		local tDashData = pPlayer.blackleg_7_dashData
		if Aeris.Fight.CanHitLocked(pPlayer, tDashData.eLocked) then
			tDashData.target = tDashData.eLocked:GetPos()
		end

		local nElapsed = CurTime() - tDashData.startTime
		local nProgress = math.Clamp(nElapsed / tDashData.duration, 0, 1)

		local vLerpPos = LerpVector(nProgress, tDashData.start, tDashData.target)
		local nArcProgress = math.sin(nProgress * math.pi)
		vLerpPos.z = vLerpPos.z + nArcProgress * tDashData.arcHeight

		local tSweep = SweepHull(pPlayer, tMove:GetOrigin(), vLerpPos)
		local vLanding = tSweep.HitPos
		tMove:SetOrigin(vLanding)
		tMove:SetVelocity(Vector(0, 0, 0))

		if nProgress >= 0.6 and not tDashData.animationChanged then
			tDashData.animationChanged = true
			Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")
		end

		if nProgress >= 1 or tSweep.Hit then
			for _, pTarget in pairs(ents.FindInSphere(vLanding, ATTACK.Radius)) do
				if IsValid(pTarget) and Aeris.Fight.IsTarget(pTarget) and not Aeris.Fight.IsFriendly(pPlayer, pTarget) and pTarget:Alive() then
					Blackleg.DealDamage(pPlayer, pTarget, ATTACK.Damage)
					Blackleg.PlayRandomHitSound(pTarget)
				end
			end

			local tParticleTrace = util.TraceLine({
				start = vLanding,
				endpos = vLanding - Vector(0, 0, 500),
				filter = pPlayer
			})

			if tParticleTrace.Hit then
				timer.Simple(0, function()
					ParticleEffect("[10]_blackleg_ground", tParticleTrace.HitPos, Angle(0, 0, 0))
				end)
			end

			pPlayer:EmitSound("aeris/combat/epeiste/ground_1.wav", 80, 100)

			pPlayer.blackleg_7_dashData = nil

			timer.Simple(0.1, function() RestoreMovement(pPlayer) end)
		end

		return true
	end)
end

if CLIENT then
	local function GetTrajectoryStartPos(pPlayer)
		local vStartPos = pPlayer:GetPos()
		local iBoneId = pPlayer:LookupBone("ValveBiped.Bip01_Head1")

		if iBoneId then
			local vBonePos = pPlayer:GetBonePosition(iBoneId)
			if vBonePos then
				vStartPos = vBonePos
			end
		end

		return vStartPos
	end

	hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:Blackleg7:Trajectory", function()
		local pLocal = LocalPlayer()
		if not IsValid(pLocal) or not pLocal:Alive() then return end

		local eWep = pLocal:GetActiveWeapon()
		if not IsValid(eWep) or eWep:GetClass() ~= "aeris_fight_base" then return end
		if pLocal:GetFightSelectedAttack() ~= ATTACK.ID then return end

		local vStartPos, vTargetPos = ComputeTargetPos(pLocal)
		if not vStartPos or not vTargetPos then return end

		vStartPos = GetTrajectoryStartPos(pLocal)

		local nArcHeight = ComputeArcHeight(pLocal, vStartPos, vTargetPos)
		local nSegments = 40

		render.SetColorMaterial()

		for i = 0, nSegments do
			local nProgress = i / nSegments
			local nNextProgress = math.min((i + 1) / nSegments, 1)

			local vPos1 = LerpVector(nProgress, vStartPos, vTargetPos)
			local vPos2 = LerpVector(nNextProgress, vStartPos, vTargetPos)

			vPos1.z = vPos1.z + math.sin(nProgress * math.pi) * nArcHeight
			vPos2.z = vPos2.z + math.sin(nNextProgress * math.pi) * nArcHeight

			local nAlpha = 120 + math.sin(CurTime() * 3) * 20
			render.DrawBeam(vPos1, vPos2, 5, 0, 1, Color(255, 255, 255, nAlpha))
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

