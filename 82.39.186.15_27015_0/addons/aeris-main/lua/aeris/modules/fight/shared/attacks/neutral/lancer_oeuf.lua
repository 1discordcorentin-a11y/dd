-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/lancer_oeuf.lua
local ATTACK = {}

ATTACK.ID = "lancer_oeuf"
ATTACK.Name = "Bombe Œuf"
ATTACK.Description = "Un oeuf explosif lancé qui blesse les ennemis à l'impact"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal2.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 0.35

ATTACK.Damage = 26
ATTACK.Radius = 120
ATTACK.Charges = 3
ATTACK.ThrowRange = 900
ATTACK.ThrowSpeed = 400
ATTACK.ThrowDurationMin = 0.55
ATTACK.ThrowDurationMax = 1.2
ATTACK.ArcHeightMin = 55
ATTACK.ArcHeightMax = 190
ATTACK.ArcHeightScale = 0.34
ATTACK.SpinSpeed = 540
ATTACK.HitRadius = 18
ATTACK.LifeTime = 5
ATTACK.Model = "models/aeris/combat/oeuf/oeuf.mdl"
ATTACK.Material = "models/debug/debugwhite"
ATTACK.Scale = 1.25
ATTACK.ExplosionParticle = "nui_lifefiber_bomb_helpers_2"
ATTACK.Entity = "egg_projectile"

ATTACK.ShowEyePos = true
ATTACK.AimCircleSize = 100

PrecacheParticleSystem(ATTACK.ExplosionParticle)

local function GetThrowStart(pPlayer)
	local iAttachment = pPlayer:LookupAttachment("anim_attachment_RH")
	if iAttachment and iAttachment > 0 then
		local tData = pPlayer:GetAttachment(iAttachment)
		if tData then
			return tData.Pos
		end
	end

	return pPlayer:GetShootPos() + pPlayer:GetAimVector() * 12 + pPlayer:GetRight() * 6 - Vector(0, 0, 4)
end

local function GetAimPos(pPlayer)
	if not IsValid(pPlayer) then return end

	local vEye = pPlayer:GetShootPos()
	local nMaxRadius = ATTACK.ThrowRange or 900
	local tEyeTrace = util.TraceLine({
		start = vEye,
		endpos = vEye + pPlayer:GetAimVector() * nMaxRadius,
		filter = pPlayer,
		mask = MASK_SOLID
	})

	local vTarget = tEyeTrace.HitPos
	local vPlayer = pPlayer:GetPos()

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

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end

	local vTarget = GetAimPos(pPlayer)
	if not vTarget then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.EggThrow, true, 0.95, math.random(96, 104))

	local vStart = GetThrowStart(pPlayer)
	local ent = ents.Create(ATTACK.Entity)
	if not IsValid(ent) then return false end

	ent.AerisAttackType = ATTACK.Type
	ent.Damage = ATTACK.Damage
	ent.Radius = ATTACK.Radius
	ent.EggModel = ATTACK.Model
	ent.EggMaterial = ATTACK.Material
	ent.EggScale = ATTACK.Scale
	ent.ExplosionParticle = ATTACK.ExplosionParticle
	ent.HitRadius = ATTACK.HitRadius
	ent.LifeTime = ATTACK.LifeTime
	ent.ThrowSpeed = ATTACK.ThrowSpeed
	ent.ThrowDurationMin = ATTACK.ThrowDurationMin
	ent.ThrowDurationMax = ATTACK.ThrowDurationMax
	ent.ArcHeightMin = ATTACK.ArcHeightMin
	ent.ArcHeightMax = ATTACK.ArcHeightMax
	ent.ArcHeightScale = ATTACK.ArcHeightScale
	ent.SpinSpeed = ATTACK.SpinSpeed

	ent:SetOwner(pPlayer)
	ent:SetPos(vStart)
	ent:Spawn()
	ent.eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.ThrowRange)
	ent:Launch(pPlayer, vStart, vTarget)

	if Aeris.Fight:ConsumeAttackCharge(pPlayer, ATTACK.ID) then
		return false
	end
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local mCircleZone = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")
	local nTrajectorySegments = 36

	local function CalcArcPosition(vStart, vEnd, nHeight, nT)
		local vPos = LerpVector(nT, vStart, vEnd)
		vPos.z = vPos.z + (4 * nT * (1 - nT) * nHeight)

		return vPos
	end

	local function GetArcHeight(vStart, vEnd)
		local nDist = vStart:Distance(vEnd)

		return math.Clamp(
			nDist * (ATTACK.ArcHeightScale or 0.34),
			ATTACK.ArcHeightMin or 55,
			ATTACK.ArcHeightMax or 190
		)
	end

	hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:LancerOeufAim", function(bDepth, bSkybox)
		if bDepth or bSkybox then return end

		local pLocal = LocalPlayer()
		if not IsValid(pLocal) or not pLocal:Alive() then return end

		local eWep = pLocal:GetActiveWeapon()
		if not IsValid(eWep) or eWep:GetClass() ~= "aeris_fight_base" then return end
		if pLocal:GetFightSelectedAttack() ~= ATTACK.ID then return end

		local vPos, vNormal = GetAimPos(pLocal)
		if not vPos then return end

		local vStart = GetThrowStart(pLocal)
		local nHeight = GetArcHeight(vStart, vPos)
		local nPulse = 120 + math.sin(CurTime() * 3) * 25
		local cBeam = Color(255, 255, 255, nPulse)

		render.SetColorMaterial()

		for i = 0, nTrajectorySegments - 1 do
			local nT1 = i / nTrajectorySegments
			local nT2 = (i + 1) / nTrajectorySegments
			local vPos1 = CalcArcPosition(vStart, vPos, nHeight, nT1)
			local vPos2 = CalcArcPosition(vStart, vPos, nHeight, nT2)

			render.DrawBeam(vPos1, vPos2, 4, 0, 1, cBeam)
		end

		render.DrawWireframeSphere(vPos, 8, 12, 12, cBeam, true)

		if vNormal.z < 0.35 then
			vNormal = vector_up
		end

		render.SetMaterial(mCircleZone)
		render.DrawQuadEasy(vPos + vNormal * 2, vNormal, ATTACK.AimCircleSize, ATTACK.AimCircleSize, color_white)
	end)
end

