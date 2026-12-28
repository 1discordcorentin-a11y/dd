-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/aura_polaire.lua
local ATTACK = {}

ATTACK.ID = "aura_polaire"
ATTACK.Name = "Poudreuse"
ATTACK.Description = "Une zone glaciale posée autour de soi qui blesse et fait glisser les ennemis"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice2.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Radius = 220
ATTACK.Duration = 5
ATTACK.TickDamage = 6
ATTACK.TickInterval = 0.5
ATTACK.SlideFriction = 0.4
ATTACK.SlideAccel = 1.1
ATTACK.SlideMaxSpeed = 200
ATTACK.Particle = "[4]_frozen_dragon"

local function GetGroundPos(pPlayer)
	local vOrigin = pPlayer:GetPos()
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY,
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vPos = GetGroundPos(pPlayer)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vPos)
	entParticle:SetAngles(Angle(0, 0, 0))
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local sndAura = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.AuraPolaire, true, 0.7, 200)
	local nEntIndex = entParticle:EntIndex()
	local sTimer = "Aeris.Fight:AuraPolaire:" .. nEntIndex
	local sHookSetup = "Aeris.Fight:AuraPolaire:Setup:" .. nEntIndex
	local sHookFinish = "Aeris.Fight:AuraPolaire:Finish:" .. nEntIndex
	local nEndTime = CurTime() + ATTACK.Duration
	local tSliding = {}

	local function ClearSlide(pTarget)
		if not IsValid(pTarget) then
			tSliding[pTarget] = nil
			return
		end

		tSliding[pTarget] = nil
		pTarget.AerisAuraPolaireVel = nil
	end

	local function StopAura()
		timer.Remove(sTimer)
		hook.Remove("SetupMove", sHookSetup)
		hook.Remove("FinishMove", sHookFinish)
		Aeris.Fight.StopLoopSound(sndAura)

		for pTarget in pairs(tSliding) do
			ClearSlide(pTarget)
		end

		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function ApplyIceVelocity(pTarget, mv)
		local vVel = mv:GetVelocity()
		local vIce = pTarget.AerisAuraPolaireVel
		if not vIce then
			vIce = Vector(vVel.x, vVel.y, 0)
			pTarget.AerisAuraPolaireVel = vIce
		end

		local aAng = mv:GetMoveAngles()
		local vForward = aAng:Forward()
		local vRight = aAng:Right()
		vForward.z = 0
		vRight.z = 0
		vForward:Normalize()
		vRight:Normalize()

		local vWish = vForward * mv:GetForwardSpeed() + vRight * mv:GetSideSpeed()
		vWish.z = 0

		local nWishSpeed = math.min(vWish:Length(), ATTACK.SlideMaxSpeed)
		if nWishSpeed > 0 then
			vWish:Normalize()
		end

		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)

		local nFT = FrameTime()
		local nSpeed = math.sqrt(vIce.x * vIce.x + vIce.y * vIce.y)

		if nSpeed > 0 then
			local nDrop = nSpeed * ATTACK.SlideFriction * nFT
			local nNewSpeed = math.max(nSpeed - nDrop, 0)
			local nScale = nNewSpeed / nSpeed
			vIce.x = vIce.x * nScale
			vIce.y = vIce.y * nScale
		end

		if nWishSpeed > 0 then
			local nCurrentSpeed = vIce.x * vWish.x + vIce.y * vWish.y
			local nAddSpeed = nWishSpeed - nCurrentSpeed
			if nAddSpeed > 0 then
				local nAccelSpeed = math.min(ATTACK.SlideAccel * nWishSpeed * nFT, nAddSpeed)
				vIce.x = vIce.x + vWish.x * nAccelSpeed
				vIce.y = vIce.y + vWish.y * nAccelSpeed
			end
		end

		nSpeed = math.sqrt(vIce.x * vIce.x + vIce.y * vIce.y)
		if nSpeed > ATTACK.SlideMaxSpeed then
			local nScale = ATTACK.SlideMaxSpeed / nSpeed
			vIce.x = vIce.x * nScale
			vIce.y = vIce.y * nScale
		end

		pTarget.AerisAuraPolaireVel = vIce
		mv:SetVelocity(Vector(vIce.x, vIce.y, vVel.z))
	end

	hook.Add("SetupMove", sHookSetup, function(pTarget, mv)
		if not IsValid(entParticle) or CurTime() >= nEndTime then
			StopAura()
			return
		end

		if not tSliding[pTarget] then return end
		if not IsValid(pTarget) or not pTarget:Alive() then
			ClearSlide(pTarget)
			return
		end
		if not pTarget:OnGround() then return end

		ApplyIceVelocity(pTarget, mv)
	end)

	hook.Add("FinishMove", sHookFinish, function(pTarget, mv)
		if not tSliding[pTarget] then return end

		local vIce = pTarget.AerisAuraPolaireVel
		if not vIce then return end
		if not IsValid(pTarget) or not pTarget:OnGround() then return end

		local vCur = mv:GetVelocity()
		mv:SetVelocity(Vector(vIce.x, vIce.y, vCur.z))
	end)

	local function TickAura()
		if not IsValid(entParticle) or CurTime() >= nEndTime then
			StopAura()
			return
		end

		local tInZone = {}

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

			tInZone[ent] = true

			if not tSliding[ent] then
				local vVel = ent:GetVelocity()
				ent.AerisAuraPolaireVel = Vector(vVel.x, vVel.y, 0)
				tSliding[ent] = true
			end

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.TickDamage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entParticle)
			dmg:SetDamageType(DAMAGE_BLEU)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
		end

		for pTarget in pairs(tSliding) do
			if not tInZone[pTarget] then
				ClearSlide(pTarget)
			end
		end
	end

	TickAura()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickAura)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

