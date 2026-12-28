-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/client/cl_fx.lua
local FX = Aeris.MiniEvents.FX or {}
Aeris.MiniEvents.FX = FX

local GLOW_SPRITE = "particle/particle_glow_04"
local STAR_SPRITE = "effects/yellowflare"
local DUST_SPRITES = {"particle/smokesprites_0001", "particle/smokesprites_0006", "particle/smokesprites_0010"}
local CHIP_SPRITES = {"effects/fleck_cement1", "effects/fleck_cement2"}
local MAX_PARTICLES = 1400
local EMITTER_LIFE = 12
local SEGMENTS = 48
local MIDDLE = 0.5
local SHOCK_TIME = 0.75
local GROUND_UP, GROUND_DOWN = 200, 400
local GRAVITY = Vector(0, 0, -600)
local PILLAR_LIFT = 20
local FLOOR_LIFT = 5
local LIGHT_OFFSET = 48000

local matGlow = CreateMaterial("aeris_mini_events_glow", "UnlitGeneric", {
	["$basetexture"] = GLOW_SPRITE,
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1,
})
local matStar = Material(STAR_SPRITE)
local matCoin = Material("aeris/coin.png", "smooth")
local shade = Color(255, 255, 255)
local waves = {}
local emitter
local emitterEnd = 0

local function getEmitter()
	if IsValid(emitter) and CurTime() < emitterEnd then
		emitterEnd = math.max(emitterEnd, CurTime() + EMITTER_LIFE)
		emitter:SetPos(EyePos())

		return emitter
	end

	if IsValid(emitter) then emitter:Finish() end
	emitter = ParticleEmitter(EyePos())
	emitterEnd = CurTime() + EMITTER_LIFE

	return emitter
end

function FX.Spawn(sMaterial, vPos, flLife, iAlpha, flStartSize, flEndSize)
	local oEmitter = getEmitter()
	if not IsValid(oEmitter) or oEmitter:GetNumActiveParticles() >= MAX_PARTICLES then return end

	local oParticle = oEmitter:Add(sMaterial, vPos)
	if not oParticle then return end

	oParticle:SetDieTime(flLife)
	oParticle:SetStartAlpha(iAlpha)
	oParticle:SetEndAlpha(0)
	oParticle:SetStartSize(flStartSize)
	oParticle:SetEndSize(flEndSize)

	return oParticle
end

local function tint(cColor, flPower)
	shade:SetUnpacked(cColor.r * flPower, cColor.g * flPower, cColor.b * flPower, 255)

	return shade
end

function FX.DrawGlow(vPos, flSize, cColor, flPower)
	render.SetMaterial(matGlow)
	render.DrawSprite(vPos, flSize, flSize, tint(cColor, flPower))
end

function FX.DrawFloorGlow(vPos, flSize, cColor, flPower)
	render.SetMaterial(matGlow)
	render.DrawQuadEasy(vPos + vector_up * FLOOR_LIFT, vector_up, flSize, flSize, tint(cColor, flPower), 0)
end

function FX.DrawStar(vPos, flSize, cColor)
	render.SetMaterial(matStar)
	render.DrawSprite(vPos, flSize, flSize, cColor)
end

function FX.DrawPillar(vPos, flHeight, flWidth, cColor, flPower)
	local vBase = vPos - Vector(0, 0, PILLAR_LIFT)
	render.SetMaterial(matGlow)
	for iLayer = 1, 2 do
		local flWide = iLayer == 1 and flWidth or flWidth * 0.35
		render.StartBeam(3)
			render.AddBeam(vBase, flWide, MIDDLE, tint(cColor, flPower * 0.8))
			render.AddBeam(vBase + Vector(0, 0, flHeight * 0.35), flWide, MIDDLE, tint(cColor, flPower * 0.45))
			render.AddBeam(vBase + Vector(0, 0, flHeight), flWide * 0.6, MIDDLE, tint(cColor, 0))
		render.EndBeam()
	end
end

function FX.BuildGroundRing(vCenter, flRadius, flLift)
	local tPoints = {}
	for i = 0, SEGMENTS do
		local flAngle = i / SEGMENTS * math.pi * 2
		local vPoint = vCenter + Vector(math.cos(flAngle), math.sin(flAngle), 0) * flRadius
		local tTrace = util.TraceLine({
			start = vPoint + Vector(0, 0, GROUND_UP),
			endpos = vPoint - Vector(0, 0, GROUND_DOWN),
			mask = MASK_SOLID_BRUSHONLY,
		})
		tPoints[i + 1] = tTrace.Hit and not tTrace.StartSolid and tTrace.HitPos or vPoint
		tPoints[i + 1].z = tPoints[i + 1].z + flLift
	end

	return tPoints
end

function FX.DrawGroundRing(tPoints, flWidth, cColor, flPower, flPart)
	local iCount = math.ceil(SEGMENTS * math.Clamp(flPart, 0, 1)) + 1
	if iCount < 2 then return end

	render.SetMaterial(matGlow)
	render.StartBeam(iCount)
	for i = 1, iCount do
		render.AddBeam(tPoints[i], flWidth, MIDDLE, tint(cColor, flPower))
	end
	render.EndBeam()
end

function FX.Dust(vPos, iCount, flSpeed)
	local vLight = render.GetLightColor(vPos + Vector(0, 0, 40))
	local flTone = math.Clamp(60 + 170 * math.max(vLight.x, vLight.y, vLight.z), 50, 190)
	for i = 1, iCount do
		local flAngle = i / iCount * math.pi * 2
		local vAway = Vector(math.cos(flAngle), math.sin(flAngle), 0)
		local sSprite = DUST_SPRITES[math.random(#DUST_SPRITES)]
		local oDust = FX.Spawn(sSprite, vPos + vAway * 20, math.Rand(1.2, 2.4), 170, 26, math.Rand(90, 160))
		if not oDust then return end

		oDust:SetVelocity(vAway * flSpeed * math.Rand(0.6, 1.1) + Vector(0, 0, math.Rand(20, 110)))
		oDust:SetAirResistance(130)
		oDust:SetRoll(math.Rand(0, 360))
		oDust:SetRollDelta(math.Rand(-1, 1))
		oDust:SetColor(flTone, flTone * 0.92, flTone * 0.84)
	end
end

function FX.Chips(vPos, iCount, flSpeed)
	for _ = 1, iCount do
		local sSprite = CHIP_SPRITES[math.random(#CHIP_SPRITES)]
		local oChip = FX.Spawn(sSprite, vPos + Vector(0, 0, 12), math.Rand(1.2, 2.2), 255, math.Rand(4, 12), 2)
		if not oChip then return end

		oChip:SetVelocity(VectorRand(-1, 1) * flSpeed + Vector(0, 0, flSpeed * math.Rand(0.6, 1.5)))
		oChip:SetGravity(GRAVITY)
		oChip:SetCollide(true)
		oChip:SetBounce(0.35)
		oChip:SetRoll(math.Rand(0, 360))
		oChip:SetRollDelta(math.Rand(-9, 9))
		oChip:SetColor(74, 62, 56)
	end
end

function FX.Burst(vPos, iCount, cColor, flSpeed)
	for _ = 1, iCount do
		local oSpark = FX.Spawn(GLOW_SPRITE, vPos, math.Rand(0.6, 1.5), 255, math.Rand(6, 14), 0)
		if not oSpark then return end

		oSpark:SetVelocity(VectorRand(-1, 1) * flSpeed + Vector(0, 0, flSpeed * 0.6))
		oSpark:SetGravity(GRAVITY)
		oSpark:SetStartLength(math.Rand(16, 40))
		oSpark:SetEndLength(4)
		oSpark:SetColor(cColor.r, cColor.g, cColor.b)
	end
end

function FX.Coins(vPos, iCount)
	for _ = 1, iCount do
		local oCoin = FX.Spawn(matCoin, vPos, math.Rand(1.4, 2.6), 255, math.Rand(5, 9), 5)
		if not oCoin then return end

		oCoin:SetVelocity(VectorRand(-150, 150) + Vector(0, 0, math.Rand(260, 520)))
		oCoin:SetGravity(GRAVITY)
		oCoin:SetCollide(true)
		oCoin:SetBounce(0.45)
		oCoin:SetRoll(math.Rand(0, 360))
		oCoin:SetRollDelta(math.Rand(-8, 8))
	end
end

function FX.Light(iIndex, vPos, cColor, flSize, flBrightness)
	local tLight = DynamicLight(LIGHT_OFFSET + iIndex)
	if not tLight then return end

	tLight.pos = vPos
	tLight.r, tLight.g, tLight.b = cColor.r, cColor.g, cColor.b
	tLight.brightness = flBrightness
	tLight.size = flSize
	tLight.decay = 1000
	tLight.dietime = CurTime() + 0.2
end

function FX.Shockwave(vPos, flRadius, cColor, iDust)
	waves[#waves + 1] = {pos = Vector(vPos), radius = flRadius, color = cColor, start = CurTime()}
	if iDust > 0 then FX.Dust(vPos, iDust, flRadius) end
end

local function drawWave(tWave, flPart)
	local flEase = 1 - (1 - flPart) ^ 3
	render.SetMaterial(matGlow)
	render.StartBeam(SEGMENTS + 1)
	for i = 0, SEGMENTS do
		local flAngle = i / SEGMENTS * math.pi * 2
		local vAway = Vector(math.cos(flAngle), math.sin(flAngle), 0) * tWave.radius * flEase
		vAway.z = 10
		render.AddBeam(tWave.pos + vAway, Lerp(flPart, 40, 110), MIDDLE, tint(tWave.color, (1 - flPart) ^ 1.5))
	end
	render.EndBeam()
	FX.DrawGlow(tWave.pos + Vector(0, 0, 30), tWave.radius * 1.4, tWave.color, math.max(1 - flPart * 4, 0))
end

hook.Add("PostDrawTranslucentRenderables", "aeris/mini_events/draw-shockwaves", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for i = #waves, 1, -1 do
		local flPart = (CurTime() - waves[i].start) / SHOCK_TIME
		if flPart >= 1 then
			table.remove(waves, i)
		else
			drawWave(waves[i], flPart)
		end
	end
end)

