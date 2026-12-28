-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/marteau.lua
local ATTACK = {}

ATTACK.ID = "marteau"
ATTACK.Name = "Martobois"
ATTACK.Description = "Un marteau d'herbe qui frappe l'ennemi ciblé"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 3

ATTACK.Distance = 600
ATTACK.TargetTraceSize = 40
ATTACK.Damage = 35
ATTACK.HeightOffset = 50
ATTACK.ForwardOffset = 175
ATTACK.ModelScale = 2
ATTACK.GrowDuration = 1
ATTACK.SwingDuration = 0.35
ATTACK.RecoverDuration = 0.4
ATTACK.FadeDuration = 0.5
ATTACK.RestPitch = -40
ATTACK.HitPitch = 75
ATTACK.Entity = "plant_hammer"
ATTACK.Model = "models/aeris/combat/marteau/marteau.mdl"
ATTACK.HitParticle = "martialhit_spike"

util.PrecacheModel(ATTACK.Model)
PrecacheParticleSystem(ATTACK.HitParticle)

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	timer.Simple(0.35, function()
		if not IsValid(pPlayer) or not IsValid(pTarget) or not pTarget:Alive() then return end

		local ent = ents.Create(ATTACK.Entity)
		if not IsValid(ent) then return end

		local vDir = pTarget:GetPos() - pPlayer:GetPos()
		vDir.z = 0
		if vDir:IsZero() then
			vDir = pPlayer:GetAimVector()
			vDir.z = 0
		end
		vDir:Normalize()

		local aAng = vDir:Angle()
		aAng.p = ATTACK.RestPitch
		aAng.r = 0

		ent.AerisAttackType = ATTACK.Type
		ent:SetOwner(pPlayer)
		ent.TargetPlayer = pTarget
		ent.Damage = ATTACK.Damage
		ent.HeightOffset = ATTACK.HeightOffset
		ent.ForwardOffset = ATTACK.ForwardOffset
		ent.ModelScale = ATTACK.ModelScale
		ent.GrowDuration = ATTACK.GrowDuration
		ent.SwingDuration = ATTACK.SwingDuration
		ent.RecoverDuration = ATTACK.RecoverDuration
		ent.FadeDuration = ATTACK.FadeDuration
		ent.RestPitch = ATTACK.RestPitch
		ent.HitPitch = ATTACK.HitPitch
		ent.HitParticle = ATTACK.HitParticle
		ent.HammerModel = ATTACK.Model
		local vHammerPos = Aeris.Bones:GetHeadPos(pTarget, ATTACK.HeightOffset)
		if not vHammerPos then
			vHammerPos = pTarget:GetPos() + Vector(0, 0, 120)
		end
		ent:SetPos(vHammerPos - vDir * ATTACK.ForwardOffset)
		ent:SetAngles(aAng)
		ent:Spawn()
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("Marteau", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

