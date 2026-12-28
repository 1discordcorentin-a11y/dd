-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/aile_explosion.lua
local ATTACK = {}

ATTACK.ID = "aile_explosion"
ATTACK.Name = "Vent Mauvais"
ATTACK.Description = "Une explosion d'ailes spectrales qui blesse les ennemis autour de soi"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.Radius = 350
ATTACK.Particle = "izox_mugen_aile_explosion"
ATTACK.ParticleDuration = 2

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.AileExplosion, true, 0.95, math.random(96, 104))
	local vPos = pPlayer:GetPos()

	PrecacheParticleSystem(ATTACK.Particle)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vPos + Vector(0, 0, 40))
	entParticle:SetAngles(angle_zero)
	entParticle:SetParent(pPlayer)
	entParticle:SetLocalPos(Vector(0, 0, 40))
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	timer.Simple(ATTACK.ParticleDuration, function()
		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end)

	for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(entParticle)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:GetPos())
		ent:TakeDamageInfo(dmg)

		Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.GhostImpactB, true, math.Rand(0.75, 1), math.random(90, 110))
	end
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

