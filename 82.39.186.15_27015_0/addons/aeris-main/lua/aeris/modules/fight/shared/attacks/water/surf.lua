-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/water/surf.lua
local ATTACK = {}

ATTACK.ID = "surf"
ATTACK.Name = "Surf"
ATTACK.Description = "Une grande vague qui déferle devant soi, blesse et emporte les ennemis sur son passage"
ATTACK.Type = "water"
ATTACK.Icon = "aeris/attacks/tidal_wave/icone.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Damage = 50
ATTACK.PushForce = 480
ATTACK.LiftForce = 240
ATTACK.Length = 900
ATTACK.StartDistance = 90

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Length)
	local aFacing = Angle(0, pPlayer:EyeAngles().y, 0)
	local eWave = ents.Create("ent_aeris_tidal_wave")
	if eLocked then
		local vPath = eLocked:GetPos() - pPlayer:GetPos()
		local vMeeting = vPath + eLocked:GetVelocity() * vPath:Length2D() / eWave.Speed
		aFacing.y = vMeeting:Angle().y
	end
	local tFront = util.TraceLine({
		start = pPlayer:WorldSpaceCenter(),
		endpos = pPlayer:WorldSpaceCenter() + aFacing:Forward() * ATTACK.StartDistance,
		mask = MASK_NPCWORLDSTATIC,
	})
	local vAhead = aFacing:Forward() * ATTACK.StartDistance * tFront.Fraction * 0.8
	local vStart = eWave:FindSurface(pPlayer:GetPos() + vAhead)
	if not vStart then
		eWave:Remove()

		return nil, true
	end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	eWave.AerisAttackType = ATTACK.Type
	eWave.Damage = ATTACK.Damage
	eWave.PushForce = ATTACK.PushForce
	eWave.LiftForce = ATTACK.LiftForce
	eWave.MaxLength = ATTACK.Length
	eWave.eLocked = eLocked
	eWave:SetOwner(pPlayer)
	eWave:SetPos(vStart)
	eWave:SetAngles(aFacing)
	eWave:Spawn()
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

