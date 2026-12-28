-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/griffes.lua
local ATTACK = {}

ATTACK.ID = "griffes_neutral"
ATTACK.Name = "Griffes"
ATTACK.Description = "Des griffes rapides qui lacèrent l'ennemi en mêlée"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 3
ATTACK.Range = 100
ATTACK.Duration = 1.2
ATTACK.TickInterval = 0.15
ATTACK.HeightOffset = 40
ATTACK.AimSize = 24
ATTACK.Particle = "[10]_jabura_barage_add_copy"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end

	local pTarget = Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Range, ATTACK.AimSize)
	if not IsValid(pTarget) then return false, true end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")
	pPlayer:EmitSound("physics/flesh/flesh_impact_bullet1.wav", 75, 120, 0.6)

	local vLocalPos = Vector(0, 0, ATTACK.HeightOffset)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return false end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pTarget:LocalToWorld(vLocalPos))
	entParticle:SetAngles(angle_zero)
	entParticle:SetParent(pTarget)
	entParticle:SetLocalPos(vLocalPos)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local sTimer = "Aeris.Fight:Griffes:" .. ATTACK.ID .. ":" .. pPlayer:EntIndex()
	local nEndTime = CurTime() + ATTACK.Duration

	local function StopClaws()
		timer.Remove(sTimer)
		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function TickClaws()
		if not IsValid(pPlayer)
			or not pPlayer:Alive()
			or not IsValid(pTarget)
			or not pTarget:Alive()
			or not IsValid(entParticle)
			or CurTime() >= nEndTime
		then
			StopClaws()
			return
		end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(entParticle)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(pTarget:GetPos() + Vector(0, 0, 40))
		pTarget:TakeDamageInfo(dmg)
		if Aeris.Fight.IsDodging(pTarget) then return StopClaws() end

		ParticleEffect(
			"martialhit_glow",
			pTarget:GetPos() + Vector(0, 0, math.random(30, 60)),
			Angle(0, 0, 0),
			pTarget
		)
		pTarget:EmitSound(
			"physics/flesh/flesh_impact_bullet" .. math.random(1, 5) .. ".wav",
			70,
			math.random(110, 130),
			0.45
		)
	end

	TickClaws()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickClaws)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

