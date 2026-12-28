-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/garde_large.lua
Aeris = Aeris or {}
Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.GardeLarges = Aeris.Fight.GardeLarges or {}

local ATTACK = {}

ATTACK.ID = "garde_large"
ATTACK.Name = "Garde Large"
ATTACK.Description = "Un bouclier de pierre défensif qui protège contre les attaques"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Range = 100
ATTACK.LifeTime = 6
ATTACK.Opacity = 170
ATTACK.YawOffset = 90
ATTACK.DamageMultiplier = 0.5
ATTACK.Entity = "garde_large"
ATTACK.Model = "models/aeris/combat/garde_large/garde_large.mdl"

util.PrecacheModel(ATTACK.Model)

local function GetGuardSpawn(pPlayer)
	if not IsValid(pPlayer) then return end

	local aFacing = Angle(0, pPlayer:EyeAngles().y, 0)
	local vPos = pPlayer:GetPos() + aFacing:Forward() * ATTACK.Range
	local aAng = Angle(0, aFacing.y + ATTACK.YawOffset, 0)

	return vPos, aAng
end

function Aeris.Fight.SegmentCrossesGardeLarge(entGarde, vStart, vEnd)
	return Aeris.Fight.SegmentCrossesSpellBlocker(entGarde, vStart, vEnd)
end

function Aeris.Fight.DoesProjectileCrossEnemyGarde(vStart, vEnd, pOwner)
	return Aeris.Fight.DoesProjectileCrossEnemySpellBlocker(vStart, vEnd, pOwner)
end

function Aeris.Fight.ApplyGardeLargeReduction(eTarget, tDmg, pAttacker, eInflictor)
	Aeris.Fight.ApplySpellBlockerDamage(eTarget, tDmg, pAttacker, eInflictor)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vPos, aAng = GetGuardSpawn(pPlayer)
	if not vPos then return end

	if IsValid(pPlayer.AerisGardeLargeEnt) then
		pPlayer.AerisGardeLargeEnt:Remove()
	end

	pPlayer:EmitSound("physics/concrete/concrete_block_impact_hard1.wav", 75, 90, 0.7)

	local ent = ents.Create(ATTACK.Entity)
	if not IsValid(ent) then return end

	ent.AerisAttackType = ATTACK.Type
	ent.LifeTime = ATTACK.LifeTime
	ent.Opacity = ATTACK.Opacity
	ent.DamageMultiplier = ATTACK.DamageMultiplier
	ent.Range = ATTACK.Range
	ent.YawOffset = ATTACK.YawOffset
	ent.Model = ATTACK.Model
	ent:SetOwner(pPlayer)
	ent:SetPos(vPos)
	ent:SetAngles(aAng)
	ent:Spawn()

	pPlayer.AerisGardeLargeEnt = ent
end

Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

