-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/zone_de_poison.lua
local ATTACK = {}

ATTACK.ID = "zone_de_poison"
ATTACK.Name = "Purédpois"
ATTACK.Description = "Une zone toxique persistante qui empoisonne les ennemis à l'intérieur"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/poison/poison1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 5
ATTACK.ResidueDamage = 3
ATTACK.Radius = 200
ATTACK.WarmupDelay = 2
ATTACK.Duration = 10
ATTACK.ResidueDuration = 5
ATTACK.TickInterval = 0.5
ATTACK.SlowMultiplier = 0.85
ATTACK.Particle = "[9]_zone_de_poison"

local function GetGroundPos(pPlayer)
	local vOrigin = pPlayer:GetPos()
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PoisonCast, true, 0.95, math.random(96, 104))

	local vPos = GetGroundPos(pPlayer)
	local tSlowed = {}
	local tWasInZone = {}
	local tResidue = {}

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vPos)
	entParticle:SetAngles(Angle(0, 0, 0))
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.PoisonZoneLoop, true, 0.7, 100)
	local sTimer = "Aeris.Fight:ZoneDePoison:" .. entParticle:EntIndex()
	local sResiduePrefix = "Aeris.Fight:ZoneDePoison:Residue:" .. entParticle:EntIndex() .. ":"
	local nDamageStartTime = CurTime() + ATTACK.WarmupDelay
	local nEndTime = nDamageStartTime + ATTACK.Duration

	local function DealDamage(pTarget, nAmount)
		if not IsValid(pTarget) or not IsValid(pPlayer) then return end

		pTarget:AddEFlags(EFL_NO_DAMAGE_FORCES)

		local dmg = DamageInfo()
		dmg:SetDamage(nAmount)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(IsValid(entParticle) and entParticle or pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(pTarget:GetPos())
		pTarget:TakeDamageInfo(dmg)

		Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.PoisonHit, true, math.Rand(0.75, 1), math.random(90, 110))
	end

	local function ClearSlow(pTarget)
		if not IsValid(pTarget) then return end

		local sBoostID = tSlowed[pTarget]
		if sBoostID then
			pTarget:RemoveSpeedBoost(sBoostID)
			tSlowed[pTarget] = nil
		end
	end

	local function ClearAllSlows()
		for pTarget in pairs(tSlowed) do
			ClearSlow(pTarget)
		end
	end

	local function ClearResidue(pTarget)
		local sResidueTimer = tResidue[pTarget]
		if not sResidueTimer then return end

		timer.Remove(sResidueTimer)
		Aeris.Fight.UnregisterResidueTimer(pTarget, sResidueTimer)
		tResidue[pTarget] = nil
	end

	local function ApplyResidue(pTarget)
		if not Aeris.Fight.IsValidDamageTarget(pTarget) then return end

		ClearResidue(pTarget)

		local sResidueTimer = sResiduePrefix .. pTarget:EntIndex()
		local nResidueEnd = CurTime() + ATTACK.ResidueDuration
		tResidue[pTarget] = sResidueTimer
		Aeris.Fight.RegisterResidueTimer(pTarget, sResidueTimer)

		timer.Create(sResidueTimer, ATTACK.TickInterval, 0, function()
			if not Aeris.Fight.IsValidDamageTarget(pTarget)
				or not IsValid(pPlayer)
				or CurTime() >= nResidueEnd
			then
				timer.Remove(sResidueTimer)
				Aeris.Fight.UnregisterResidueTimer(pTarget, sResidueTimer)
				tResidue[pTarget] = nil

				return
			end

			DealDamage(pTarget, ATTACK.ResidueDamage)

			if not Aeris.Fight.IsValidDamageTarget(pTarget) then
				timer.Remove(sResidueTimer)
				Aeris.Fight.UnregisterResidueTimer(pTarget, sResidueTimer)
				tResidue[pTarget] = nil
			end
		end)
	end

	local function StopZone()
		timer.Remove(sTimer)
		ClearAllSlows()
		tWasInZone = {}
		Aeris.Fight.StopLoopSound(sndLoop)

		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function TickZone()
		if not IsValid(pPlayer) or not IsValid(entParticle) or CurTime() >= nEndTime then
			StopZone()

			return
		end

		if CurTime() < nDamageStartTime then
			tWasInZone = {}

			return
		end

		local tInZone = {}

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

			tInZone[ent] = true
			ClearResidue(ent)

			if not tSlowed[ent] then
				tSlowed[ent] = ent:AddSpeed(ATTACK.SlowMultiplier, entParticle)
			end

			DealDamage(ent, ATTACK.Damage)
		end

		for pTarget in pairs(tWasInZone) do
			if not tInZone[pTarget] then
				ClearSlow(pTarget)
				ApplyResidue(pTarget)
			end
		end

		for pTarget in pairs(tSlowed) do
			if not tInZone[pTarget] then
				ClearSlow(pTarget)
			end
		end

		tWasInZone = tInZone
	end

	TickZone()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickZone)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

