-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/vague_endormissement.lua
local ATTACK = {}

ATTACK.ID = "vague_endormissement"
ATTACK.Name = "Hypnose"
ATTACK.Description = "Une vague psychique qui endort les ennemis autour de soi"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic1.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Radius = 320
ATTACK.Duration = 4
ATTACK.Particle = "[6]Yokushin_Paresse"
ATTACK.SleepParticle = "_modifier_sleep_tag"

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

	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.SleepCast, true, 0.95, math.random(96, 104))
	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.SleepCast, true, 0.65, 100)

	for _, ent in ipairs(ents.FindInSphere(pPlayer:GetPos(), ATTACK.Radius)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
		if Aeris.Fight.IsImmuneToPsychicEffects(ent) then continue end

		Aeris.Fight.Status.ApplySleep(ent, ATTACK.Duration, pPlayer, ATTACK.SleepParticle)
	end

	timer.Simple(ATTACK.Duration, function()
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

