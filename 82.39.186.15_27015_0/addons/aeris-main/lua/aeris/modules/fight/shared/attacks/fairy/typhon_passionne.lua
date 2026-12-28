-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/typhon_passionne.lua
local ATTACK = {}

ATTACK.ID = "typhon_passionne"
ATTACK.Name = "Vent Féérique"
ATTACK.Description = "Une zone féerique qui blesse et ralentit les ennemis à l'intérieur"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 6
ATTACK.Radius = 220
ATTACK.PlaceRadius = 700
ATTACK.Duration = 6
ATTACK.TickInterval = 0.5
ATTACK.SlowMultiplier = 0.55
ATTACK.Particle = "[11]_neige_tornado"

ATTACK.ShowEyePos = true
ATTACK.AimCircleSize = 160

PrecacheParticleSystem(ATTACK.Particle)

local function GetTornadoPos(pPlayer)
	if not IsValid(pPlayer) then return end

	local tEyeTrace = pPlayer:GetEyeTrace()
	local vTarget = tEyeTrace.HitPos
	local vPlayer = pPlayer:GetPos()
	local nMaxRadius = ATTACK.PlaceRadius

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
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local vPos = GetTornadoPos(pPlayer)
	if not vPos then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PsychicCast, true, 0.95, math.random(96, 104))

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vPos)
	entParticle:SetAngles(angle_zero)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.WindLoop, true, 0.75, 100)

	local tSlowed = {}
	local sTimer = "Aeris.Fight:TyphonPassionne:" .. entParticle:EntIndex()
	local nEndTime = CurTime() + ATTACK.Duration

	local function ClearSlow(pTarget)
		if not IsValid(pTarget) then return end

		local sBoostID = tSlowed[pTarget]
		if sBoostID then
			pTarget:RemoveSpeedBoost(sBoostID)
			tSlowed[pTarget] = nil
		end
	end

	local function ClearAllSlows()
		for pTarget in pairs(tSlowed) do
			ClearSlow(pTarget)
		end
	end

	local function StopTornado()
		timer.Remove(sTimer)
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
		ClearAllSlows()

		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function TickTornado()
		if not IsValid(pPlayer) or not IsValid(entParticle) or CurTime() >= nEndTime then
			StopTornado()

			return
		end

		local tInZone = {}

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
			if Aeris.Fight.IsTrainerPlayer and Aeris.Fight.IsTrainerPlayer(ent) then continue end
			if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(ent) then continue end

			tInZone[ent] = true

			if not tSlowed[ent] then
				tSlowed[ent] = ent:AddSpeed(ATTACK.SlowMultiplier, entParticle)
			end

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entParticle)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
			Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.PsychicBurst, true, math.Rand(0.65, 0.85), math.random(90, 110))
		end

		for pTarget in pairs(tSlowed) do
			if not tInZone[pTarget] then
				ClearSlow(pTarget)
			end
		end
	end

	if Aeris.Fight.Debug then
		pPlayer.AerisFightDebugShapes = {{
			type = "sphere",
			pos = vPos,
			radius = ATTACK.Radius,
			duration = ATTACK.Duration,
			color = Aeris.Fight.Debug.GetTypeColor(ATTACK.Type)
		}}
	end

	TickTornado()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickTornado)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local mCircleZone = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")

	hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:TyphonPassionneAim", function(bDepth, bSkybox)
		if bDepth or bSkybox then return end

		local pLocal = LocalPlayer()
		if not IsValid(pLocal) or not pLocal:Alive() then return end

		local eWep = pLocal:GetActiveWeapon()
		if not IsValid(eWep) or eWep:GetClass() ~= "aeris_fight_base" then return end
		if pLocal:GetFightSelectedAttack() ~= ATTACK.ID then return end

		local vPos, vNormal = GetTornadoPos(pLocal)
		if not vPos then return end

		if vNormal.z < 0.35 then
			vNormal = vector_up
		end

		render.SetMaterial(mCircleZone)
		render.DrawQuadEasy(vPos + vNormal * 2, vNormal, ATTACK.AimCircleSize, ATTACK.AimCircleSize, color_white)
	end)
end

