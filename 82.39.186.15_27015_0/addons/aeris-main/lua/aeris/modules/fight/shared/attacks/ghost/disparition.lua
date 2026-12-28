-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/disparition.lua
local ATTACK = {}

ATTACK.ID = "disparition"
ATTACK.Name = "Hantise"
ATTACK.Description = "Disparaît dans une ombre, invisible et plus rapide, puis surgit en frappant tout autour"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 2.6

ATTACK.Damage = 45
ATTACK.ChargeTime = 3.95
ATTACK.PlayerChargeTime = 2.6
ATTACK.Shot = "around"
ATTACK.Ground = true
ATTACK.HitRadius = 79
ATTACK.HitDelay = 0.4
ATTACK.ZaParticle = "za0566"

ATTACK.CastSound = "aeris/attacks/za/za0566_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0566_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0566_hit.wav"

ATTACK.CloakDelay = 0.6
ATTACK.CloakDuration = 2.35
ATTACK.SpeedMultiplier = 1.75
ATTACK.Gravity = 0.45
ATTACK.JumpMultiplier = 1.2
ATTACK.EmergeSpeedMultiplier = 0.1

local function GetCloakTimer(pPlayer)
	return "Aeris.Fight:Disparition:" .. pPlayer:EntIndex()
end

local function SetPlayerCloaked(pPlayer, bCloaked)
	if not IsValid(pPlayer) then return end

	net.Start("Kojin:Fight:DrawWorldModel")
		net.WriteEntity(pPlayer)
		net.WriteBool(not bCloaked)
	net.SendPVS(pPlayer:GetPos())

	pPlayer:SetNoDraw(bCloaked)
end

local function EndCloak(pPlayer)
	local tCloak = pPlayer.AerisDisparition
	if not tCloak then return end

	pPlayer.AerisDisparition = nil
	pPlayer:RemoveSpeedBoost(tCloak.boost)
	pPlayer:SetJumpPower(tCloak.jump)
	pPlayer:SetGravity(1)
	pPlayer:GodDisable()
	SetPlayerCloaked(pPlayer, false)
end

local function StartCloak(pPlayer)
	if not Aeris.Fight:IsAbleToAttack(pPlayer) or not pPlayer:IsPlayer() then return end

	EndCloak(pPlayer)
	local tCloak = {jump = pPlayer:GetJumpPower(), boost = pPlayer:AddSpeed(ATTACK.SpeedMultiplier, ATTACK.CloakDuration)}
	pPlayer.AerisDisparition = tCloak
	pPlayer:SetJumpPower(tCloak.jump * ATTACK.JumpMultiplier)
	pPlayer:SetGravity(ATTACK.Gravity)
	pPlayer:GodEnable()
	SetPlayerCloaked(pPlayer, true)

	timer.Simple(ATTACK.PlayerChargeTime - ATTACK.CloakDelay, function()
		if IsValid(pPlayer) and pPlayer.AerisDisparition == tCloak then
			pPlayer:AddSpeed(ATTACK.EmergeSpeedMultiplier, ATTACK.HitDelay)
		end
	end)
	timer.Simple(ATTACK.CloakDuration, function()
		if IsValid(pPlayer) and pPlayer.AerisDisparition == tCloak then
			EndCloak(pPlayer)
		end
	end)
end

if SERVER then
	resource.AddFile("sound/aeris/attacks/za/za0566_quick.wav")

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:Disparition", function(pPlayer)
		timer.Remove(GetCloakTimer(pPlayer))
		EndCloak(pPlayer)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
	timer.Create(GetCloakTimer(pPlayer), ATTACK.CloakDelay, 1, function()
		StartCloak(pPlayer)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

