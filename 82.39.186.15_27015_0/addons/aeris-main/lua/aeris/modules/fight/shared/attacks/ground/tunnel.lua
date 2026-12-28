-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/tunnel.lua
local ATTACK = {}

ATTACK.ID = "tunnel"
ATTACK.Name = "Tunnel"
ATTACK.Description = "Un tunnel souterrain qui permet de se déplacer puis d'émerger en attaquant"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.7

ATTACK.Duration = 6
ATTACK.ScaleDuration = 0.35
ATTACK.HoleLifeTime = 1.5
ATTACK.HoleScale = 4.2
ATTACK.HoleFadeIn = 0.35
ATTACK.HoleFadeOut = 0.45
ATTACK.DiveUpForce = 350
ATTACK.DiveForwardForce = 320
ATTACK.DiveMaxTime = 0.8
ATTACK.ExitJumpForce = 500
ATTACK.ExitBumpForce = 280
ATTACK.ExitBumpPush = 180
ATTACK.TrailInterval = 0.12
ATTACK.TrailSpeedSqr = 80 * 80
ATTACK.Damage = 18
ATTACK.DamageRadius = 180
ATTACK.Gravity = 600
ATTACK.HoleModel = "models/aeris/combat/trou/trou.mdl"
ATTACK.ExitParticle = "[19]_rock_smash_copy"
ATTACK.ExitParticleDuration = 1
ATTACK.MudrockParticle = "mudrock_subjugate"
ATTACK.MudrockParticleDuration = 1
ATTACK.TrailParticle = "dust_dash"

local HOLE_MIN_SCALE = 0.01
local DIVE_SIM_STEP = 0.05
local DIVE_HULL_MINS = Vector(-16, -16, 0)
local DIVE_HULL_MAXS = Vector(16, 16, 48)

util.PrecacheModel(ATTACK.HoleModel)

if SERVER then
	util.AddNetworkString("Aeris.Fight:Tunnel")
end

local function SyncTunnelHUD(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start("Aeris.Fight:Tunnel")
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Send(pPlayer)
end

local function GetTimerName(pPlayer)
	return "Aeris.Fight:Tunnel:" .. pPlayer:EntIndex()
end

local function GetTrailTimerName(pPlayer)
	return "Aeris.Fight:Tunnel:Trail:" .. pPlayer:EntIndex()
end

local function GetDiveTimerName(pPlayer)
	return "Aeris.Fight:Tunnel:Dive:" .. pPlayer:EntIndex()
end

local function GetGroundPos(vOrigin, pFilter)
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pFilter,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

local function SetPlayerCloaked(pPlayer, bCloaked)
	if not IsValid(pPlayer) then return end

	net.Start("Kojin:Fight:DrawWorldModel")
		net.WriteEntity(pPlayer)
		net.WriteBool(not bCloaked)
	net.SendPVS(pPlayer:GetPos())

	pPlayer:SetNoDraw(bCloaked)
end

local function GetHoleAnimTimer(ent)
	return "Aeris.Fight:TunnelHole:" .. ent:EntIndex()
end

local function AnimateHoleAlpha(ent, nFrom, nTo, nDuration, fnDone)
	if not IsValid(ent) then return end

	local sTimer = GetHoleAnimTimer(ent)
	local nStart = CurTime()

	timer.Remove(sTimer)
	timer.Create(sTimer, 0, 0, function()
		if not IsValid(ent) then
			timer.Remove(sTimer)

			return
		end

		local nT = math.Clamp((CurTime() - nStart) / math.max(nDuration, 0.01), 0, 1)
		ent:SetColor(Color(255, 255, 255, math.floor(Lerp(nT, nFrom, nTo))))

		if nT < 1 then return end

		timer.Remove(sTimer)
		if fnDone then
			fnDone(ent)
		end
	end)
end

local function StartHoleFadeOut(ent)
	if not IsValid(ent) or ent._fadingOut then return end

	ent._fadingOut = true
	timer.Remove("Aeris.Fight:TunnelHoleLife:" .. ent:EntIndex())

	local nAlpha = ent:GetColor().a or 255
	ent:SetModelScale(HOLE_MIN_SCALE, ATTACK.HoleFadeOut)
	AnimateHoleAlpha(ent, nAlpha, 0, ATTACK.HoleFadeOut, function(entHole)
		if IsValid(entHole) then
			entHole:Remove()
		end
	end)
end

local function SpawnHole(vPos, aAng)
	local ent = ents.Create("prop_dynamic")
	if not IsValid(ent) then return end

	ent:SetModel(ATTACK.HoleModel)
	ent:SetPos(vPos)
	ent:SetAngles(aAng or angle_zero)
	ent:Spawn()
	ent:SetSolid(SOLID_NONE)
	ent:SetMoveType(MOVETYPE_NONE)
	ent:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	ent:DrawShadow(false)
	ent:SetRenderMode(RENDERMODE_TRANSALPHA)
	ent:SetColor(Color(255, 255, 255, 0))
	ent:SetModelScale(HOLE_MIN_SCALE, 0)
	ent:SetModelScale(ATTACK.HoleScale, ATTACK.HoleFadeIn)

	AnimateHoleAlpha(ent, 0, 255, ATTACK.HoleFadeIn)

	timer.Create("Aeris.Fight:TunnelHoleLife:" .. ent:EntIndex(), ATTACK.HoleLifeTime, 1, function()
		StartHoleFadeOut(ent)
	end)

	return ent
end

local function PredictDiveLandPos(pPlayer, vDir)
	local vPos = pPlayer:GetPos() + Vector(0, 0, 8)
	local vVel = vDir * ATTACK.DiveForwardForce + Vector(0, 0, ATTACK.DiveUpForce)
	local vGravity = Vector(0, 0, -ATTACK.Gravity)
	local nTime = 0

	while nTime < ATTACK.DiveMaxTime do
		local vNext = vPos + vVel * DIVE_SIM_STEP
		local tTrace = util.TraceHull({
			start = vPos,
			endpos = vNext,
			mins = DIVE_HULL_MINS,
			maxs = DIVE_HULL_MAXS,
			filter = pPlayer,
			mask = MASK_PLAYERSOLID
		})

		if tTrace.Hit then
			return GetGroundPos(tTrace.HitPos, pPlayer)
		end

		vPos = vNext
		vVel = vVel + vGravity * DIVE_SIM_STEP
		nTime = nTime + DIVE_SIM_STEP

		if vVel.z > 0 then continue end

		local tGround = util.TraceLine({
			start = vPos + Vector(0, 0, 8),
			endpos = vPos - Vector(0, 0, 48),
			filter = pPlayer,
			mask = MASK_SOLID_BRUSHONLY
		})

		if tGround.Hit then
			return tGround.HitPos
		end
	end

	return GetGroundPos(vPos, pPlayer)
end

local function PlayDigSound(vPos, nPitch)
	Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.RockImpact, true, 0.85, nPitch or math.random(85, 100))
end

local function SetTunnelActive(pPlayer, bActive)
	if not IsValid(pPlayer) then return end

	pPlayer:SetNWBool("Aeris.Fight:Tunnel", bActive == true)
end

local function IsTunnelActive(pPlayer)
	if not IsValid(pPlayer) then return false end

	return pPlayer.AerisTunnelActive ~= nil or pPlayer:GetNWBool("Aeris.Fight:Tunnel", false)
end

local function PlayExitSmash(pPlayer, vPos)
	PrecacheParticleSystem(ATTACK.ExitParticle)

	local entFX = ents.Create("heal_entity")
	if not IsValid(entFX) then
		ParticleEffect(ATTACK.ExitParticle, vPos + Vector(0, 0, 2), angle_zero)

		return
	end

	entFX.AerisAttackType = ATTACK.Type
	entFX:SetOwner(pPlayer)
	entFX:SetPos(vPos + Vector(0, 0, 2))
	entFX:SetAngles(angle_zero)
	entFX:SetParticle(ATTACK.ExitParticle)
	entFX:Spawn()

	SafeRemoveEntityDelayed(entFX, ATTACK.ExitParticleDuration)

	return entFX
end

local function PlayMudrock(pPlayer, vPos)
	PrecacheParticleSystem(ATTACK.MudrockParticle)

	local entFX = ents.Create("heal_entity")
	if not IsValid(entFX) then
		ParticleEffect(ATTACK.MudrockParticle, vPos + Vector(0, 0, 2), angle_zero)

		return
	end

	entFX.AerisAttackType = ATTACK.Type
	entFX:SetOwner(pPlayer)
	entFX:SetPos(vPos + Vector(0, 0, 2))
	entFX:SetAngles(angle_zero)
	entFX:SetParticle(ATTACK.MudrockParticle)
	entFX:Spawn()

	SafeRemoveEntityDelayed(entFX, ATTACK.MudrockParticleDuration)

	return entFX
end

local function DealExitDamage(pPlayer, vPos, eInflictor)
	for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.DamageRadius)) do
		if not Aeris.Fight.IsValidDamageTarget(ent) then continue end
		if Aeris.Fight.IsFriendly(pPlayer, ent) then continue end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(IsValid(eInflictor) and eInflictor or pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:GetPos())
		ent:TakeDamageInfo(dmg)

		if not IsValid(ent) or not ent:Alive() then continue end

		local vAway = ent:GetPos() - vPos
		vAway.z = 0
		if vAway:Length2DSqr() < 1 then
			vAway = Angle(0, math.random(0, 360), 0):Forward()
		else
			vAway:Normalize()
		end

		local vBump = vAway * ATTACK.ExitBumpPush + Vector(0, 0, ATTACK.ExitBumpForce)
		local pTarget = ent

		timer.Simple(0, function()
			if not IsValid(pTarget) or not pTarget:Alive() or pTarget.AerisDummy then return end

			pTarget:SetGroundEntity(NULL)
			pTarget:SetPos(pTarget:GetPos() + Vector(0, 0, 8))
			pTarget:Velocity(vBump, nil, true)
		end)
	end
end

local function GetDiveDirection(pPlayer)
	local vVel = pPlayer:GetVelocity()
	local vDir = Vector(vVel.x, vVel.y, 0)

	if vDir:Length2DSqr() < (40 * 40) then
		vDir = Angle(0, pPlayer:EyeAngles().y, 0):Forward()
	end

	vDir.z = 0
	vDir:Normalize()

	return vDir
end

local function StopTrail(pPlayer)
	if not IsValid(pPlayer) then return end

	timer.Remove(GetTrailTimerName(pPlayer))
end

local function StartTrail(pPlayer)
	if not IsValid(pPlayer) then return end

	local sTimer = GetTrailTimerName(pPlayer)
	timer.Remove(sTimer)

	PrecacheParticleSystem(ATTACK.TrailParticle)

	timer.Create(sTimer, ATTACK.TrailInterval, 0, function()
		if not IsValid(pPlayer) or not pPlayer.AerisTunnelActive or not pPlayer:Alive() then
			timer.Remove(sTimer)

			return
		end

		if pPlayer.AerisTunnelActive.phase ~= "underground" then return end

		local vVel = pPlayer:GetVelocity()
		if vVel:Length2DSqr() < ATTACK.TrailSpeedSqr then return end

		ParticleEffect(ATTACK.TrailParticle, GetGroundPos(pPlayer:GetPos(), pPlayer) + Vector(0, 0, 2), angle_zero)
	end)
end

local function ClearDiveLock(pPlayer)
	if not IsValid(pPlayer) then return end

	timer.Remove(GetDiveTimerName(pPlayer))
	pPlayer.AerisTunnelDiving = nil
end

local ExitTunnel

local function CleanupTunnel(pPlayer, bStartCooldown)
	local tState = IsValid(pPlayer) and pPlayer.AerisTunnelActive or nil
	local sTimer = tState and tState.timer or (IsValid(pPlayer) and GetTimerName(pPlayer))

	if sTimer then
		timer.Remove(sTimer)
	end

	StopTrail(pPlayer)
	ClearDiveLock(pPlayer)

	if not IsValid(pPlayer) then return end

	local nScale = (tState and tState.scale) or pPlayer:GetModelScale()
	if nScale < 0.05 then
		nScale = 1
	end

	pPlayer:GodDisable()
	SetPlayerCloaked(pPlayer, false)
	pPlayer:SetModelScale(nScale, 0)
	pPlayer.AerisTunnelActive = nil
	SetTunnelActive(pPlayer, false)
	SyncTunnelHUD(pPlayer, false)

	if bStartCooldown then
		Aeris.Fight:StartCooldown(pPlayer, ATTACK.ID, ATTACK.Cooldown)
	end
end

local function BeginUnderground(pPlayer)
	local tState = IsValid(pPlayer) and pPlayer.AerisTunnelActive or nil
	if not tState or tState.phase ~= "diving" then return end

	ClearDiveLock(pPlayer)

	local vPos = tState.landPos or GetGroundPos(pPlayer:GetPos(), pPlayer)
	pPlayer:SetPos(vPos)
	pPlayer:SetLocalVelocity(vector_origin)
	PlayMudrock(pPlayer, vPos)
	PlayDigSound(vPos, math.random(80, 95))

	tState.phase = "underground"
	tState.endTime = CurTime() + ATTACK.Duration

	SetPlayerCloaked(pPlayer, true)
	StartTrail(pPlayer)
	SyncTunnelHUD(pPlayer, true, ATTACK.Duration)

	timer.Create(tState.timer, ATTACK.Duration, 1, function()
		if not IsValid(pPlayer) then return end
		if not pPlayer.AerisTunnelActive then return end

		ExitTunnel(pPlayer)
	end)
end

ExitTunnel = function(pPlayer)
	local tState = IsValid(pPlayer) and pPlayer.AerisTunnelActive or nil
	if not tState then return end
	if tState.phase == "diving" then return end

	timer.Remove(tState.timer)
	StopTrail(pPlayer)
	ClearDiveLock(pPlayer)

	if not IsValid(pPlayer) then return end

	local nScale = tState.scale or 1
	local vPos = GetGroundPos(pPlayer:GetPos(), pPlayer)
	local aAng = Angle(0, pPlayer:EyeAngles().y, 0)

	SpawnHole(vPos, aAng)
	local entFX = PlayExitSmash(pPlayer, vPos)
	PlayMudrock(pPlayer, vPos)
	PlayDigSound(vPos, math.random(95, 110))
	DealExitDamage(pPlayer, vPos, entFX)

	pPlayer:GodDisable()
	SetPlayerCloaked(pPlayer, false)
	pPlayer:SetModelScale(0.01, 0)
	pPlayer:SetModelScale(nScale, ATTACK.ScaleDuration)
	pPlayer:SetLocalVelocity(Vector(0, 0, ATTACK.ExitJumpForce))

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	pPlayer.AerisTunnelActive = nil
	SetTunnelActive(pPlayer, false)
	SyncTunnelHUD(pPlayer, false)
	Aeris.Fight:StartCooldown(pPlayer, ATTACK.ID, ATTACK.Cooldown)
end

local function EnterTunnel(pPlayer)
	local sTimer = GetTimerName(pPlayer)
	local sDiveTimer = GetDiveTimerName(pPlayer)
	local nScale = pPlayer:GetModelScale()
	local vDir = GetDiveDirection(pPlayer)
	local vLandPos = PredictDiveLandPos(pPlayer, vDir)
	local aAng = Angle(0, pPlayer:EyeAngles().y, 0)

	timer.Remove(sTimer)
	timer.Remove(sDiveTimer)
	StopTrail(pPlayer)

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	SpawnHole(vLandPos, aAng)
	PlayDigSound(vLandPos, math.random(90, 105))

	pPlayer:GodEnable()
	pPlayer:SetModelScale(0.01, ATTACK.ScaleDuration)
	pPlayer:SetLocalVelocity(vDir * ATTACK.DiveForwardForce + Vector(0, 0, ATTACK.DiveUpForce))

	pPlayer.AerisTunnelDiving = true
	SetTunnelActive(pPlayer, true)
	pPlayer.AerisTunnelActive = {
		timer = sTimer,
		scale = nScale,
		phase = "diving",
		wasAirborne = false,
		diveStart = CurTime(),
		landPos = vLandPos
	}

	timer.Create(sDiveTimer, 0.05, 0, function()
		if not IsValid(pPlayer) or not pPlayer:Alive() then
			CleanupTunnel(pPlayer, true)

			return
		end

		local tState = pPlayer.AerisTunnelActive
		if not tState or tState.phase ~= "diving" then
			timer.Remove(sDiveTimer)

			return
		end

		if not pPlayer:OnGround() then
			tState.wasAirborne = true
		end

		local nElapsed = CurTime() - tState.diveStart
		local bLanded = tState.wasAirborne and pPlayer:OnGround()
		local bTimeout = nElapsed >= ATTACK.DiveMaxTime

		if not bLanded and not bTimeout then return end

		BeginUnderground(pPlayer)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end

	local tState = pPlayer.AerisTunnelActive
	if tState then
		if tState.phase == "diving" then
			return false
		end

		ExitTunnel(pPlayer)

		return false
	end

	EnterTunnel(pPlayer)

	return false
end

local fnCanAttack = Aeris.Fight.Status and Aeris.Fight.Status.CanAttack
if fnCanAttack and not Aeris.Fight.Status._TunnelCanAttackWrapped then
	Aeris.Fight.Status._TunnelCanAttackWrapped = true

	function Aeris.Fight.Status.CanAttack(pPlayer)
		if IsValid(pPlayer) and pPlayer.AerisTunnelActive then
			local tState = pPlayer.AerisTunnelActive
			if tState.phase == "underground" and pPlayer:GetFightSelectedAttack() == ATTACK.ID then
				return true
			end

			return false
		end

		return fnCanAttack(pPlayer)
	end
end

if SERVER then
	hook.Add("StartCommand", "Aeris.Fight:Tunnel", function(pPlayer, tCmd)
		if not pPlayer.AerisTunnelDiving then return end

		tCmd:SetForwardMove(0)
		tCmd:SetSideMove(0)
		tCmd:SetUpMove(0)
		tCmd:RemoveKey(IN_JUMP)
		tCmd:RemoveKey(IN_DUCK)
		tCmd:RemoveKey(IN_SPEED)
	end)

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:Tunnel", function(pPlayer)
		if pPlayer.AerisTunnelActive then
			CleanupTunnel(pPlayer, true)
		end
	end)

	hook.Add("PlayerDisconnected", "Aeris.Fight:Tunnel", function(pPlayer)
		if pPlayer.AerisTunnelActive then
			CleanupTunnel(pPlayer, false)
		end
	end)
end

hook.Add("PlayerFootstep", "Aeris.Fight:Tunnel", function(pPlayer)
	if IsTunnelActive(pPlayer) then
		return true
	end
end)

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tTunnelHUD

	net.Receive("Aeris.Fight:Tunnel", function()
		if not net.ReadBool() then
			tTunnelHUD = nil

			return
		end

		tTunnelHUD = {
			start = CurTime(),
			duration = net.ReadFloat()
		}
	end)

	hook.Add("HUDPaint", "Aeris.Fight:Tunnel", function()
		if not Aeris.HUD.ShouldDraw() then return end
		if not tTunnelHUD then return end

		local RNDX = Argon and Argon.RNDX
		if not RNDX then return end

		local nElapsed = CurTime() - tTunnelHUD.start
		local nDuration = tTunnelHUD.duration
		if nElapsed >= nDuration then
			tTunnelHUD = nil

			return
		end

		local nLeft = nDuration - nElapsed
		local nFrac = math.Clamp(nLeft / nDuration, 0, 1)

		local mMat = Argon:Material("aeris/fight/effect_bar_hud.png")
		local iW, iH = RY(614), RY(22)
		local iX = ScrW() / 2 - iW / 2
		local iY = ScrH() - RY(100) - iH

		RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(0, 0, 0, 255 * 0.77), mMat)

		if nFrac > 0 then
			Argon:StencilMask(function()
				RNDX.Draw(0, iX, iY, iW * nFrac, iH, color_white)
			end, function()
				RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(196, 148, 72), mMat)
			end)
		end

		draw.SimpleText(
			"Temps restant : " .. ATTACK.Name,
			Aeris:Font(22, "Medium"),
			iX,
			iY - RY(8),
			color_white,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM
		)
		draw.SimpleText(
			string.format("%.1fs", nLeft),
			Aeris:Font(22, "Medium"),
			iX + iW,
			iY - RY(8),
			color_white,
			TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_BOTTOM
		)
		draw.SimpleText(
			"Clic gauche pour sortir",
			Aeris:Font(22, "Medium"),
			ScrW() / 2,
			iY + iH + RY(10),
			color_white,
			TEXT_ALIGN_CENTER,
			TEXT_ALIGN_TOP
		)
	end)
end

