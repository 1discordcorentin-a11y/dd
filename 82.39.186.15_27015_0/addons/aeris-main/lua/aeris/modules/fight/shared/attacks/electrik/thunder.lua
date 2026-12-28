-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/thunder.lua
local ATTACK = {}

ATTACK.ID = "thunder"
ATTACK.Name = "Boule Élek"
ATTACK.Description = "Une orbe foudroyante qui ralentit la cible et foudroie les ennemis autour d'elle"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 35
ATTACK.SpeedMult = 0.6
ATTACK.SlowDuration = 3
ATTACK.ChainRadius = 220
ATTACK.ChainDmg = 3
ATTACK.Range = 1200
ATTACK.Speed = 1200
ATTACK.Particle = "[11]_dial_thunder"
ATTACK.TargetTraceSize = 40

PrecacheParticleSystem(ATTACK.Particle)

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Range, ATTACK.TargetTraceSize)
end

local function Shock(pPlayer, eTarget, nDamage)
	local dmg = DamageInfo()
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(pPlayer)
	dmg:SetDamage(nDamage)
	dmg:SetDamageType(DMG_SHOCK)
	eTarget:TakeDamageInfo(dmg)
end

local function ApplyHit(pPlayer, eTarget)
	if not IsValid(pPlayer) or not IsValid(eTarget) or not eTarget:Alive() then return end

	Shock(pPlayer, eTarget, ATTACK.Damage)
	Aeris.Fight.Status.ApplyParalysisSlow(eTarget, ATTACK.SpeedMult, ATTACK.SlowDuration)

	for _, eOther in ipairs(Aeris.Fight.GetTargets()) do
		if eOther == eTarget or Aeris.Fight.IsFriendly(pPlayer, eOther) or not eOther:Alive() then continue end
		if eOther:GetPos():Distance(eTarget:GetPos()) > ATTACK.ChainRadius then continue end

		Shock(pPlayer, eOther, ATTACK.ChainDmg)
	end
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local eTarget = GetAimedTarget(pPlayer)
	if not IsValid(eTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	pPlayer:EmitSound("aeris/combat/divers/sfx_electricball_launch.wav", 75, 100, 0.8)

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

Aeris.Fight.RegisterTargetAimPreview("Thunder", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

