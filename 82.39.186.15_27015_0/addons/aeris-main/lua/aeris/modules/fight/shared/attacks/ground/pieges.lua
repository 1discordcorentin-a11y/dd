-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/pieges.lua
local ATTACK = {}

ATTACK.ID = "pieges"
ATTACK.Name = "Pièges"
ATTACK.Description = "Des pièges placés au sol qui étourdissent les ennemis qui marchent dessus"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground2.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 15
ATTACK.StunDuration = 1.5
ATTACK.Radius = 25
ATTACK.LifeTime = 20
ATTACK.Charges = 3
ATTACK.PlaceRadius = 250
ATTACK.MinPlaceDistance = 100
ATTACK.FadeDuration = 0.75

ATTACK.ShowEyePos = true
ATTACK.Entity = "ground_trap"
ATTACK.AimCircleSize = 80

local COLOR_AIM_OK = Color(255, 255, 255)
local COLOR_AIM_BLOCKED = Color(255, 80, 80)

local function GetTrapPos(pPlayer)
	if not IsValid(pPlayer) then return end

	local tEyeTrace = pPlayer:GetEyeTrace()
	local vTarget = tEyeTrace.HitPos
	local vPlayer = pPlayer:GetPos()
	local nMaxRadius = ATTACK.PlaceRadius or 600

	if vTarget:Distance(vPlayer) > nMaxRadius then
		vTarget = vPlayer + (vTarget - vPlayer):GetNormalized() * nMaxRadius
	end

	local tDown = util.TraceLine({
		start = vTarget + Vector(0, 0, 100),
		endpos = vTarget - Vector(0, 0, 500),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tDown.Hit then
		return tDown.HitPos, tDown.HitNormal
	end

	return vTarget, vector_up
end

local function PruneTraps(pPlayer)
	pPlayer.AerisGroundTraps = pPlayer.AerisGroundTraps or {}

	for i = #pPlayer.AerisGroundTraps, 1, -1 do
		if not IsValid(pPlayer.AerisGroundTraps[i]) then
			table.remove(pPlayer.AerisGroundTraps, i)
		end
	end
end

local function RegisterTrap(pPlayer, ent)
	PruneTraps(pPlayer)
	pPlayer.AerisGroundTraps[#pPlayer.AerisGroundTraps + 1] = ent
end

local function IsTrapTooClose(pPlayer, vPos)
	local nMinDistSqr = ATTACK.MinPlaceDistance * ATTACK.MinPlaceDistance

	if SERVER then
		PruneTraps(pPlayer)

		for _, ent in ipairs(pPlayer.AerisGroundTraps) do
			if ent:GetPos():DistToSqr(vPos) < nMinDistSqr then
				return true
			end
		end

		return false
	end

	for _, ent in ipairs(ents.FindByClass(ATTACK.Entity)) do
		if IsValid(ent) and ent:GetOwner() == pPlayer and ent:GetPos():DistToSqr(vPos) < nMinDistSqr then
			return true
		end
	end

	return false
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end

	local vPos = GetTrapPos(pPlayer)
	if not vPos then return false end
	if IsTrapTooClose(pPlayer, vPos) then return false, true end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local ent = ents.Create(ATTACK.Entity)
	if not IsValid(ent) then return false end

	ent.AerisAttackType = ATTACK.Type
	ent:SetOwner(pPlayer)
	ent:SetPos(vPos)
	ent:SetAngles(Angle(0, pPlayer:EyeAngles().y, 0))
	ent.Radius = ATTACK.Radius
	ent.Damage = ATTACK.Damage
	ent.StunDuration = ATTACK.StunDuration
	ent.LifeTime = ATTACK.LifeTime
	ent.FadeDuration = ATTACK.FadeDuration
	ent:Spawn()

	ent:SetModelScale(1.2, 0)

	RegisterTrap(pPlayer, ent)

	if Aeris.Fight:ConsumeAttackCharge(pPlayer, ATTACK.ID) then
		return false
	end
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local mCircleZone = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")

	hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:PiegesAim", function(bDepth, bSkybox)
		if bDepth or bSkybox then return end

		local pLocal = LocalPlayer()
		if not IsValid(pLocal) or not pLocal:Alive() then return end

		local eWep = pLocal:GetActiveWeapon()
		if not IsValid(eWep) or eWep:GetClass() ~= "aeris_fight_base" then return end
		if pLocal:GetFightSelectedAttack() ~= ATTACK.ID then return end

		local vPos, vNormal = GetTrapPos(pLocal)
		if not vPos then return end

		if vNormal.z < 0.35 then
			vNormal = vector_up
		end

		local cAim = IsTrapTooClose(pLocal, vPos) and COLOR_AIM_BLOCKED or COLOR_AIM_OK

		render.SetMaterial(mCircleZone)
		render.DrawQuadEasy(vPos + vNormal * 2, vNormal, ATTACK.AimCircleSize, ATTACK.AimCircleSize, cAim)
	end)
end

