-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/eclosion_impact.lua
local ATTACK = {}

ATTACK.ID = "eclosion_impact"
ATTACK.Name = "Châtiment"
ATTACK.Description = "Un impact spectral qui explose et blesse les ennemis proches"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost1.png"
ATTACK.Cooldown = 1
ATTACK.AttackDuration = 1

ATTACK.Damage = 15
ATTACK.Radius = 120
ATTACK.MaxRange = 2500
ATTACK.ParticleDuration = 5
ATTACK.Particle = "[0]_mugen_eclosion_add_d_copy"

local function GetAimImpact(pPlayer)
	local vEye = pPlayer:GetShootPos()

	return util.TraceLine({
		start = vEye,
		endpos = vEye + pPlayer:GetAimVector() * ATTACK.MaxRange,
		filter = pPlayer,
		mask = MASK_SHOT
	})
end

local function SpawnImpact(pPlayer, vPos)
	PrecacheParticleSystem(ATTACK.Particle)

	local entFX = ents.Create("heal_entity")
	if not IsValid(entFX) then
		ParticleEffect(ATTACK.Particle, vPos, angle_zero)

		return
	end

	entFX.AerisAttackType = ATTACK.Type
	entFX:SetOwner(pPlayer)
	entFX:SetPos(vPos)
	entFX:SetAngles(angle_zero)
	entFX:SetParticle(ATTACK.Particle)
	entFX:Spawn()

	SafeRemoveEntityDelayed(entFX, ATTACK.ParticleDuration)

	return entFX
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.MaxRange)
	timer.Simple(0.2, function()
		if not IsValid(pPlayer) or not pPlayer:Alive() then return end

		local tTrace = GetAimImpact(pPlayer)
		local vPos = Aeris.Fight.CanHitLocked(pPlayer, eLocked) and eLocked:WorldSpaceCenter() or tTrace.HitPos
		Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.GhostCastC, true, 0.95, math.random(96, 104))
		Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.GhostImpactA, true, 0.9, math.random(94, 106))
		local entFX = SpawnImpact(pPlayer, vPos)

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(IsValid(entFX) and entFX or pPlayer)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

