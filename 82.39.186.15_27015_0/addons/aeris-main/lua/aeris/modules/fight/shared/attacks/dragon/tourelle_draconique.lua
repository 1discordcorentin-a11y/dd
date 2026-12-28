-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/tourelle_draconique.lua
local ATTACK = {}

ATTACK.ID = "tourelle_draconique"
ATTACK.Name = "Tourelle draconique"
ATTACK.Description = "Une tourelle posée au-dessus de soi qui attaque un ennemi proche à la fois"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 5
ATTACK.Radius = 500
ATTACK.Duration = 8
ATTACK.TickInterval = 0.5
ATTACK.TurretHeightBonus = 120
ATTACK.TurretParticle = "[5]_blood_drain"
ATTACK.LaserParticle = "[5]_blood_beam_burn"
ATTACK.ImpactParticle = "[5]_blood_clouds_rain_impact_3"

PrecacheParticleSystem(ATTACK.TurretParticle)
PrecacheParticleSystem(ATTACK.LaserParticle)
PrecacheParticleSystem(ATTACK.ImpactParticle)

local NET_LASER = "Aeris.Fight:TourelleDraconique:Laser"

if SERVER then
	util.AddNetworkString(NET_LASER)
end

local function GetTurretSpawnPos(pPlayer)
	local vBonus = Vector(0, 0, ATTACK.TurretHeightBonus)

	if Aeris.Bones then
		local vOverhead = Aeris.Bones:GetDisplayOverheadPos(pPlayer)
		if vOverhead then
			return vOverhead + vBonus
		end
	end

	local iBoneId = pPlayer:LookupBone("ValveBiped.Bip01_Head1")
		or pPlayer:LookupBone("Head1")
		or pPlayer:LookupBone("head")
	if iBoneId then
		local vBonePos = pPlayer:GetBonePosition(iBoneId)
		if isvector(vBonePos) then
			return vBonePos + vBonus
		end
	end

	return pPlayer:EyePos() + vBonus
end

local function GetZonePos(pPlayer)
	local vOrigin = pPlayer:GetPos()
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

local function BroadcastLaser(pAttacker, vTurretPos, pTarget, nEndTime)
	net.Start(NET_LASER)
		net.WriteEntity(pAttacker)
		net.WriteBool(IsValid(pTarget))
		if IsValid(pTarget) then
			net.WriteVector(vTurretPos)
			net.WriteEntity(pTarget)
			net.WriteFloat(math.max(nEndTime - CurTime(), 0.1))
		end
	net.Broadcast()
end

local function StopTurret(pPlayer)
	local tState = IsValid(pPlayer) and pPlayer.AerisTourelleDraconique
	if not tState then return end

	if tState.timer then
		timer.Remove(tState.timer)
	end

	if tState.sndLoop then
		Aeris.Fight.StopLoopSound(tState.sndLoop)
	end

	if IsValid(tState.particle) then
		tState.particle:Remove()
	end

	BroadcastLaser(pPlayer, tState.turretPos, nil, 0)
	pPlayer.AerisTourelleDraconique = nil
end

local function FindLaserTarget(pPlayer, vZonePos, pCurrent)
	if IsValid(pCurrent)
		and pCurrent:Alive()
		and pCurrent:GetPos():DistToSqr(vZonePos) <= ATTACK.Radius * ATTACK.Radius
	then
		if not Aeris.Fight.IsValidDamageTarget or Aeris.Fight.IsValidDamageTarget(pCurrent) then
			return pCurrent
		end
	end

	local nRadiusSqr = ATTACK.Radius * ATTACK.Radius
	local pBest
	local nBestDist = math.huge

	for _, ent in ipairs(ents.FindInSphere(vZonePos, ATTACK.Radius)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
		if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(ent) then continue end

		local nDist = ent:GetPos():DistToSqr(vZonePos)
		if nDist > nRadiusSqr or nDist >= nBestDist then continue end

		nBestDist = nDist
		pBest = ent
	end

	return pBest
end

local function DealTickDamage(pPlayer, entParticle, pTarget)
	if not IsValid(pPlayer) or not IsValid(pTarget) then return end
	if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(pTarget) then return end

	pTarget:AddEFlags(EFL_NO_DAMAGE_FORCES)

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.Damage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(IsValid(entParticle) and entParticle or pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(pTarget:GetPos())
	pTarget:TakeDamageInfo(dmg)
	Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.ElectricImpact, true, math.Rand(0.65, 0.85), math.random(90, 110))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	StopTurret(pPlayer)
	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vTurretPos = GetTurretSpawnPos(pPlayer)
	local vZonePos = GetZonePos(pPlayer)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vTurretPos)
	entParticle:SetAngles(angle_zero)
	entParticle:SetParticle(ATTACK.TurretParticle)
	entParticle:Spawn()

	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.ElectricLoop, true, 0.75, 100)

	local sTimer = "Aeris.Fight:TourelleDraconique:" .. pPlayer:EntIndex()
	local nEndTime = CurTime() + ATTACK.Duration
	local pLaserTarget

	pPlayer.AerisTourelleDraconique = {
		particle = entParticle,
		turretPos = vTurretPos,
		zonePos = vZonePos,
		endTime = nEndTime,
		timer = sTimer,
		target = nil,
		sndLoop = sndLoop,
	}

	local function TickTurret()
		local tState = IsValid(pPlayer) and pPlayer.AerisTourelleDraconique
		if not tState then
			timer.Remove(sTimer)

			return
		end

		if not IsValid(pPlayer)
			or not pPlayer:Alive()
			or not IsValid(entParticle)
			or CurTime() >= nEndTime
		then
			StopTurret(pPlayer)

			return
		end

		local pNext = FindLaserTarget(pPlayer, vZonePos, pLaserTarget)
		if pNext ~= pLaserTarget then
			pLaserTarget = pNext
			tState.target = pNext
			BroadcastLaser(pPlayer, vTurretPos, pNext, nEndTime)
		end

		if IsValid(pLaserTarget) then
			DealTickDamage(pPlayer, entParticle, pLaserTarget)
		end
	end

	TickTurret()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickTurret)
end

if SERVER then
	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:TourelleDraconique", function(pPlayer)
		if pPlayer.AerisTourelleDraconique then
			StopTurret(pPlayer)
		end
	end)

	hook.Add("PlayerDisconnected", "Aeris.Fight:TourelleDraconique", StopTurret)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tLasers = {}

	local function StopParticle(fx)
		if not IsValid(fx) then return end

		if fx.StopEmissionAndDestroyImmediately then
			fx:StopEmissionAndDestroyImmediately()
		else
			fx:StopEmission()
		end
	end

	local function StopLaser(nId)
		local tLaser = tLasers[nId]
		if not tLaser then return end

		StopParticle(tLaser.fx)
		StopParticle(tLaser.impact)
		tLasers[nId] = nil
	end

	local function UpdateLaserPoints(tLaser)
		if not IsValid(tLaser.fx) or not IsValid(tLaser.target) then return false end

		local vFrom = tLaser.turretPos
		local vTo = tLaser.target:WorldSpaceCenter()
		if not vFrom or not vTo then return false end

		tLaser.fx:SetControlPoint(0, vFrom)
		tLaser.fx:SetControlPoint(1, vTo)

		local aAng = (vTo - vFrom):Angle()
		if tLaser.fx.SetControlPointOrientation then
			tLaser.fx:SetControlPointOrientation(0, aAng:Forward(), aAng:Right(), aAng:Up())
			tLaser.fx:SetControlPointOrientation(1, aAng:Forward(), aAng:Right(), aAng:Up())
		end

		if tLaser.fx.SetControlPointEntity then
			tLaser.fx:SetControlPointEntity(1, tLaser.target)
		end

		if IsValid(tLaser.impact) then
			tLaser.impact:SetControlPoint(0, vTo)
			if tLaser.impact.SetControlPointEntity then
				tLaser.impact:SetControlPointEntity(0, tLaser.target)
			end
		end

		return true
	end

	local function StartLaser(nId, vTurretPos, pTarget, nDuration)
		if not IsValid(pTarget) then return end

		StopLaser(nId)

		local vTo = pTarget:WorldSpaceCenter()
		local aAng = (vTo - vTurretPos):Angle()
		local fx = CreateParticleSystemNoEntity(
			ATTACK.LaserParticle,
			(vTurretPos + vTo) * 0.5,
			aAng
		)
		if not IsValid(fx) then return end

		fx:StartEmission()
		fx:SetShouldDraw(true)

		local fxImpact = CreateParticleSystemNoEntity(ATTACK.ImpactParticle, vTo, aAng)
		if IsValid(fxImpact) then
			fxImpact:StartEmission()
			fxImpact:SetShouldDraw(true)
		end

		local tLaser = {
			fx = fx,
			impact = fxImpact,
			turretPos = vTurretPos,
			target = pTarget,
			endTime = CurTime() + math.max(nDuration, 0.1)
		}
		tLasers[nId] = tLaser

		if not UpdateLaserPoints(tLaser) then
			StopLaser(nId)
		end
	end

	net.Receive(NET_LASER, function()
		local pAttacker = net.ReadEntity()
		local bActive = net.ReadBool()
		local nId = IsValid(pAttacker) and pAttacker:EntIndex() or 0

		if not bActive then
			if nId > 0 then
				StopLaser(nId)
			end

			return
		end

		local vTurretPos = net.ReadVector()
		local pTarget = net.ReadEntity()
		local nDuration = net.ReadFloat()
		if nId <= 0 then return end

		if IsValid(pTarget) then
			StartLaser(nId, vTurretPos, pTarget, nDuration)

			return
		end

		local iTarget = isentity(pTarget) and pTarget:EntIndex() or 0
		if iTarget <= 0 then return end

		timer.Simple(0, function()
			local pResolved = Entity(iTarget)
			if IsValid(pResolved) then
				StartLaser(nId, vTurretPos, pResolved, nDuration)
			end
		end)
	end)

	hook.Add("Think", "Aeris.Fight:TourelleDraconiqueLaser", function()
		local nNow = CurTime()

		for nId, tLaser in pairs(tLasers) do
			if nNow >= tLaser.endTime or not UpdateLaserPoints(tLaser) then
				StopLaser(nId)
			end
		end
	end)
end

