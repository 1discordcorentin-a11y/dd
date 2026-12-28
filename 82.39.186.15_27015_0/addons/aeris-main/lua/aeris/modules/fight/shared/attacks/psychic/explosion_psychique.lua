-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/explosion_psychique.lua
local ATTACK = {}

ATTACK.ID = "explosion_psychique"
ATTACK.Name = "Dissonance Psy"
ATTACK.Description = "Une zone psychique qui blesse, ralentit et brouille les ennemis"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic3.png"
ATTACK.Cooldown = 18
ATTACK.AttackDuration = 1

ATTACK.Radius = 380
ATTACK.Duration = 5
ATTACK.TickInterval = 0.5
ATTACK.Damage = 6
ATTACK.SlowMultiplier = 0.55
ATTACK.BlurAlpha = 110
ATTACK.Particle = "[10]Yokushin_Ult_Explode"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pPlayer:GetPos())
	entParticle:SetAngles(Angle(0, 0, 0))
	entParticle:SetParent(pPlayer)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PsychicCastB, true, 0.95, math.random(96, 104))
	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.PsychicLoopB, true, 0.7, 100)

	local sTimer = "Aeris.Fight:ExplosionPsychique:" .. pPlayer:EntIndex()
	local nEndTime = CurTime() + ATTACK.Duration
	local tSlowed = {}
	local tSilenced = {}
	local tBlurred = {}

	local function ClearTarget(pTarget)
		if not IsValid(pTarget) then return end

		local sBoostID = tSlowed[pTarget]
		if sBoostID then
			pTarget:RemoveSpeedBoost(sBoostID)
			tSlowed[pTarget] = nil
		end

		if tSilenced[pTarget] then
			pTarget.cantAttack = nil
			tSilenced[pTarget] = nil
		end

		if tBlurred[pTarget] then
			pTarget:RemoveBlur()
			tBlurred[pTarget] = nil
		end
	end

	local function StopExplosion()
		timer.Remove(sTimer)
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
		for pTarget in pairs(tSlowed) do
			ClearTarget(pTarget)
		end
		for pTarget in pairs(tSilenced) do
			ClearTarget(pTarget)
		end
		for pTarget in pairs(tBlurred) do
			ClearTarget(pTarget)
		end
		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function TickExplosion()
		if not IsValid(pPlayer) or not pPlayer:Alive() or not IsValid(entParticle) or CurTime() >= nEndTime then
			StopExplosion()
			return
		end

		local vCenter = pPlayer:GetPos()
		local tInZone = {}

		for _, ent in ipairs(ents.FindInSphere(vCenter, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
			if Aeris.Fight.IsImmuneToPsychicEffects(ent) then continue end

			tInZone[ent] = true

			if not tSlowed[ent] then
				tSlowed[ent] = ent:AddSpeed(ATTACK.SlowMultiplier, entParticle)
			end

			if not tSilenced[ent] then
				Aeris.Fight.Status.ApplyCantAttack(ent, ATTACK.Duration)
				Aeris.Fight.Status.ApplyVulnerable(ent, ATTACK.Duration)
				tSilenced[ent] = true
			end

			if not tBlurred[ent] then
				ent:AddBlur(ATTACK.Duration, ATTACK.BlurAlpha)
				tBlurred[ent] = true
			end

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entParticle)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
			Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.PsychicBurstB, true, math.Rand(0.65, 0.85), math.random(90, 110))
		end

		for pTarget in pairs(tSlowed) do
			if not tInZone[pTarget] then
				ClearTarget(pTarget)
			end
		end

		for pTarget in pairs(tSilenced) do
			if not tInZone[pTarget] then
				ClearTarget(pTarget)
			end
		end

		for pTarget in pairs(tBlurred) do
			if not tInZone[pTarget] then
				ClearTarget(pTarget)
			end
		end
	end

	TickExplosion()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickExplosion)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

