-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/energy_ball.lua
local ATTACK = {}

ATTACK.ID = "energy_ball"
ATTACK.Name = "Éco-Sphère"
ATTACK.Description = "Une boule d'énergie végétale projetée qui blesse à l'impact"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 19
ATTACK.Range = 900
ATTACK.Speed = 900
ATTACK.TargetTraceSize = 40
ATTACK.Particle = "[10]_leaf_projectile"

PrecacheParticleSystem(ATTACK.Particle)

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Range, ATTACK.TargetTraceSize)
end

local function ApplyHit(pPlayer, eTarget)
	if not IsValid(pPlayer) or not IsValid(eTarget) or not eTarget:Alive() then return end

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.Damage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(eTarget:GetPos())
	eTarget:TakeDamageInfo(dmg)

	Aeris.Fight.PlaySound(eTarget, Aeris.Fight.Sounds.PlantHitA, true, math.Rand(0.75, 1), math.random(90, 110))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local eTarget = GetAimedTarget(pPlayer)
	if not IsValid(eTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PlantCastA, true, 0.95, math.random(96, 104))

	local vStart = pPlayer:GetShootPos() + pPlayer:GetAimVector() * 30
	local nTravel = vStart:Distance(eTarget:WorldSpaceCenter()) / ATTACK.Speed

	Aeris.Fight.SendTravelParticle(ATTACK.Particle, vStart, eTarget, nTravel)

	timer.Simple(nTravel, function()
		ApplyHit(pPlayer, eTarget)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("EnergyBall", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

