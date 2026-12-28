-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/client/cl_meteors.lua
local FX = Aeris.MiniEvents.FX
local KIND = Aeris.MiniEvents.Config.Kinds.meteores

local ROCK_MODEL = "models/props_junk/rock001a.mdl"
local ROCK_CLASS = "ent_aeris_rock"
local ROCK_SCALE = 5
local ROCK_GLOW = {3, 1.15, 0.45}
local NW_LANDED = "Aeris.MiniEvents:LandedAt"
local START_SIDE, START_HEIGHT = 2600, 4600
local TRAIL_POINTS, TRAIL_TIME = 12, 0.42
local MIDDLE = 0.5
local LATE_LIMIT = 1
local STEP_DISTANCE, MAX_STEPS = 48, 24
local SMOKE_LAG = 70
local EMBER_CHANCE = 0.4
local DETAIL_DISTANCE = 9000
local COOLING_TIME = 30
local RING_WIDTH, RING_RADIUS = 14, 150
local SHAKE, SHAKE_FREQUENCY, SHAKE_TIME, SHAKE_RADIUS = 11, 35, 0.9, 2600
local FIRE = "effects/fire_cloud1"
local SMOKES = {"particle/smokesprites_0002", "particle/smokesprites_0005", "particle/smokesprites_0009"}
local INCOMING = "weapons/mortar/mortar_shell_incomming1.wav"
local BLASTS = {
	"ambient/explosions/explode_1.wav",
	"ambient/explosions/explode_4.wav",
	"ambient/explosions/explode_8.wav",
}
local DEBRIS = "physics/concrete/boulder_impact_hard%d.wav"
local ORANGE, YELLOW, DEEP = Color(255, 120, 34), Color(255, 214, 140), Color(255, 62, 16)
local matTrail = Material("trails/laser")

local falling = {}
local rock

local function getPos(tMeteor, flTime)
	local flLeft = math.Clamp((tMeteor.at - flTime) / KIND.FallTime, 0, 1.3)

	return tMeteor.pos + tMeteor.away * flLeft
end

local function getRock()
	if not IsValid(rock) then
		rock = ClientsideModel(ROCK_MODEL, RENDERGROUP_OPAQUE)
		if not IsValid(rock) then return end

		rock:SetNoDraw(true)
	end

	return rock
end

local function drawRock(tMeteor, vPos)
	local eRock = getRock()
	if not eRock then return end

	eRock:SetModelScale(ROCK_SCALE)
	eRock:SetPos(vPos)
	eRock:SetAngles(Angle(CurTime() * 320, tMeteor.yaw, CurTime() * 190))
	eRock:SetupBones()
	render.SetColorModulation(ROCK_GLOW[1], ROCK_GLOW[2], ROCK_GLOW[3])
	render.SuppressEngineLighting(true)
	eRock:DrawModel()
	render.SuppressEngineLighting(false)
	render.SetColorModulation(1, 1, 1)
end

local function drawTrail(tMeteor, flWidth, flLength, cColor)
	render.StartBeam(TRAIL_POINTS)
	for i = 0, TRAIL_POINTS - 1 do
		local flPart = i / (TRAIL_POINTS - 1)
		local vPoint = getPos(tMeteor, CurTime() - flPart * flLength)
		local flFade = (1 - flPart) ^ 1.4
		render.AddBeam(
			vPoint, flWidth * (0.35 + 0.65 * (1 - flPart)), MIDDLE,
			Color(cColor.r * flFade, cColor.g * flFade, cColor.b * flFade, 255 * flFade)
		)
	end
	render.EndBeam()
end

local function drawWarning(tMeteor, flLeft)
	tMeteor.ring = tMeteor.ring or FX.BuildGroundRing(tMeteor.pos, RING_RADIUS, 6)
	local flNear = 1 - flLeft / KIND.FallTime
	FX.DrawGroundRing(tMeteor.ring, RING_WIDTH, ORANGE, 0.35 + 0.65 * flNear, 1)
	FX.DrawGlow(tMeteor.pos + Vector(0, 0, 12), 420 * flNear ^ 2, DEEP, flNear)
end

local function drawMeteor(tMeteor)
	local flLeft = tMeteor.at - CurTime()
	if flLeft <= 0 or flLeft > KIND.FallTime then return end

	local vPos = getPos(tMeteor, CurTime())
	local flFlicker = math.Rand(0.86, 1)
	render.SetMaterial(matTrail)
	drawTrail(tMeteor, 210, TRAIL_TIME, DEEP)
	drawTrail(tMeteor, 110, TRAIL_TIME * 0.75, ORANGE)
	drawTrail(tMeteor, 46, TRAIL_TIME * 0.45, YELLOW)
	FX.DrawGlow(vPos, 700 * flFlicker, ORANGE, 0.35)
	FX.DrawGlow(vPos, 330 * flFlicker, ORANGE, 1)
	drawRock(tMeteor, vPos)
	FX.DrawGlow(vPos, 150 * flFlicker, YELLOW, 0.75)
	drawWarning(tMeteor, flLeft)
end

local function emitStep(tMeteor, vPos, vBack)
	local oFlame = FX.Spawn(SMOKES[math.random(#SMOKES)], vPos + VectorRand(-14, 14), math.Rand(0.3, 0.55), 235, 62, 12)
	if oFlame then
		oFlame:SetVelocity(vBack * 200 + VectorRand(-40, 40))
		oFlame:SetRoll(math.Rand(0, 360))
		oFlame:SetColor(255, math.random(120, 205), math.random(20, 70))
	end

	local sSmoke = SMOKES[math.random(#SMOKES)]
	local vSmoke = vPos + vBack * SMOKE_LAG + VectorRand(-20, 20)
	local oSmoke = FX.Spawn(sSmoke, vSmoke, math.Rand(1.8, 3), 150, 30, math.Rand(80, 125))
	if oSmoke then
		oSmoke:SetVelocity(VectorRand(-22, 22))
		oSmoke:SetRoll(math.Rand(0, 360))
		oSmoke:SetRollDelta(math.Rand(-0.6, 0.6))
		oSmoke:SetColor(82, 70, 64)
	end
	if math.random() > EMBER_CHANCE then return end

	local oEmber = FX.Spawn("particle/particle_glow_04", vPos, math.Rand(0.8, 1.7), 255, math.Rand(6, 14), 0)
	if not oEmber then return end

	oEmber:SetVelocity(VectorRand(-190, 190) + vBack * 160)
	oEmber:SetGravity(Vector(0, 0, -320))
	oEmber:SetColor(255, math.random(110, 190), 50)
end

local function emitFire(tMeteor)
	if tMeteor.at - CurTime() > KIND.FallTime or tMeteor.pos:DistToSqr(EyePos()) > DETAIL_DISTANCE ^ 2 then return end

	local vPos = getPos(tMeteor, CurTime())
	local vBack = tMeteor.away:GetNormalized()
	tMeteor.last = tMeteor.last or vPos
	local iSteps = math.min(math.floor(tMeteor.last:Distance(vPos) / STEP_DISTANCE), MAX_STEPS)
	if iSteps == 0 then return end

	for i = 1, iSteps do
		emitStep(tMeteor, LerpVector(i / iSteps, tMeteor.last, vPos), vBack)
	end
	tMeteor.last = vPos
end

local function explode(tMeteor)
	local vPos = tMeteor.pos
	FX.Shockwave(vPos, 560, ORANGE, 34)
	FX.Chips(vPos, 46, 260)
	FX.Burst(vPos + Vector(0, 0, 14), 44, ORANGE, 380)
	for _ = 1, 16 do
		local oFire = FX.Spawn(FIRE, vPos + VectorRand(-40, 40), math.Rand(0.4, 0.9), 255, math.Rand(60, 110), 20)
		if not oFire then break end

		oFire:SetVelocity(VectorRand(-170, 170) + Vector(0, 0, math.Rand(80, 320)))
		oFire:SetRoll(math.Rand(0, 360))
		oFire:SetColor(255, 170, 100)
	end

	util.Decal("Scorch", vPos + Vector(0, 0, 20), vPos - Vector(0, 0, 40))
	util.ScreenShake(vPos, SHAKE, SHAKE_FREQUENCY, SHAKE_TIME, SHAKE_RADIUS)
	sound.Play(BLASTS[math.random(#BLASTS)], vPos, 110, math.random(85, 100), 1)
	sound.Play(DEBRIS:format(math.random(4)), vPos, 95, 75, 1)
end

net.Receive("Aeris.MiniEvents:Meteor", function()
	local vPos, flImpact = net.ReadVector(), net.ReadFloat()
	local flYaw = net.ReadUInt(8) / 255 * 360
	local flRad = math.rad(flYaw)

	falling[#falling + 1] = {
		pos = vPos,
		at = flImpact,
		yaw = flYaw,
		away = Vector(math.cos(flRad) * START_SIDE, math.sin(flRad) * START_SIDE, START_HEIGHT),
	}
	sound.Play(INCOMING, vPos, 95, math.random(80, 95), 0.8)
end)

hook.Add("Think", "aeris/mini_events/update-meteors", function()
	for i = #falling, 1, -1 do
		local tMeteor = falling[i]
		local flLate = CurTime() - tMeteor.at
		if flLate < 0 then
			emitFire(tMeteor)
			if flLate > -KIND.FallTime * 0.5 then FX.Light(i, getPos(tMeteor, CurTime()), ORANGE, 1100, 3) end
			continue
		end

		table.remove(falling, i)
		if flLate < LATE_LIMIT then explode(tMeteor) end
	end
	if #falling == 0 and IsValid(rock) then rock:Remove() end
end)

local function drawLanded(eRock, flAge)
	local flHeat = 1 - flAge / COOLING_TIME
	local flBreath = 0.8 + 0.2 * math.sin(CurTime() * 3 + eRock:EntIndex())
	local vCenter = eRock:WorldSpaceCenter()
	local flPower = 0.25 + 0.75 * math.max(flHeat, 0) ^ 1.5
	FX.DrawFloorGlow(eRock:GetPos(), 260 * flBreath, ORANGE, flPower)
	FX.DrawGlow(vCenter + Vector(0, 0, 14), 90 * flBreath, ORANGE, flPower * 0.6)
	if flHeat <= 0 or CurTime() < (eRock.flNextSmoke or 0) then return end

	eRock.flNextSmoke = CurTime() + 0.12
	local oSmoke = FX.Spawn(SMOKES[math.random(#SMOKES)], vCenter, 2.4, 110 * flHeat, 10, 58)
	if not oSmoke then return end

	oSmoke:SetVelocity(Vector(math.Rand(-8, 14), math.Rand(-8, 8), math.Rand(45, 80)))
	oSmoke:SetRoll(math.Rand(0, 360))
	oSmoke:SetColor(92, 82, 78)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/mini_events/draw-meteors", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for _, tMeteor in ipairs(falling) do
		drawMeteor(tMeteor)
	end

	local tEvent = Aeris.MiniEvents.Current
	if not tEvent or tEvent.id ~= "meteores" then return end

	for _, eRock in ipairs(Aeris.GetByClass(ROCK_CLASS)) do
		local flLanded = eRock:GetNWFloat(NW_LANDED, 0)
		if flLanded > 0 and not eRock:IsDormant() then drawLanded(eRock, CurTime() - flLanded) end
	end
end)

