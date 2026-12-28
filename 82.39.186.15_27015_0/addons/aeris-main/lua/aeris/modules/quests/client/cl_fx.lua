-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/cl_fx.lua
local FX = {}
Aeris.Quests.FX = FX

local GLOW_SPRITE = "particle/particle_glow_04"
local DUST_SPRITES = {"particle/smokesprites_0001", "particle/smokesprites_0006", "particle/smokesprites_0010"}
local DROP_SPRITE = "effects/splash2"
local MIST_SPRITE = "particle/particle_smokegrenade"
local MAX_PARTICLES = 900
local EMITTER_LIFE = 10
local RING_SEGMENTS = 48
local RING_LIFT = 6
local MIDDLE = 0.5
local LIGHT_OFFSET = 52000
local GRAVITY = Vector(0, 0, -600)

local matGlow = CreateMaterial("aeris_quests_glow", "UnlitGeneric", {
	["$basetexture"] = GLOW_SPRITE,
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1,
})
local matStar = Material("effects/yellowflare")
local shade = Color(255, 255, 255)
local rings = {}
local emitter
local emitterEnd = 0

local function getEmitter()
	if IsValid(emitter) and CurTime() < emitterEnd then
		emitter:SetPos(EyePos())

		return emitter
	end

	if IsValid(emitter) then emitter:Finish() end
	emitter = ParticleEmitter(EyePos())
	emitterEnd = CurTime() + EMITTER_LIFE

	return emitter
end

local function tint(cColor, flPower)
	shade:SetUnpacked(cColor.r * flPower, cColor.g * flPower, cColor.b * flPower, 255)

	return shade
end

function FX.Spawn(sMaterial, vPos, flLife, iAlpha, flStartSize, flEndSize)
	local oEmitter = getEmitter()
	if IsValid(oEmitter) == false or oEmitter:GetNumActiveParticles() >= MAX_PARTICLES then return end

	local oParticle = oEmitter:Add(sMaterial, vPos)
	if not oParticle then return end

	oParticle:SetDieTime(flLife)
	oParticle:SetStartAlpha(iAlpha)
	oParticle:SetEndAlpha(0)
	oParticle:SetStartSize(flStartSize)
	oParticle:SetEndSize(flEndSize)

	return oParticle
end

function FX.DrawGlow(vPos, flSize, cColor, flPower)
	render.SetMaterial(matGlow)
	render.DrawSprite(vPos, flSize, flSize, tint(cColor, flPower))
end

function FX.DrawStar(vPos, flSize, cColor)
	render.SetMaterial(matStar)
	render.DrawSprite(vPos, flSize, flSize, cColor)
end

function FX.Burst(vPos, iCount, cColor, flSpeed)
	for _ = 1, iCount do
		local oSpark = FX.Spawn(GLOW_SPRITE, vPos, math.Rand(0.5, 1.3), 255, math.Rand(4, 10), 0)
		if not oSpark then return end

		oSpark:SetVelocity(VectorRand(-1, 1) * flSpeed + Vector(0, 0, flSpeed * 0.6))
		oSpark:SetGravity(GRAVITY)
		oSpark:SetStartLength(math.Rand(12, 30))
		oSpark:SetEndLength(3)
		oSpark:SetColor(cColor.r, cColor.g, cColor.b)
	end
end

function FX.Dust(vPos, iCount, flSpeed, cColor)
	for iDust = 1, iCount do
		local flAngle = iDust / iCount * math.pi * 2
		local vAway = Vector(math.cos(flAngle), math.sin(flAngle), 0)
		local sSprite = DUST_SPRITES[math.random(#DUST_SPRITES)]
		local oDust = FX.Spawn(sSprite, vPos + vAway * 8, math.Rand(0.8, 1.7), 150, 10, math.Rand(30, 60))
		if not oDust then return end

		oDust:SetVelocity(vAway * flSpeed * math.Rand(0.5, 1) + Vector(0, 0, math.Rand(20, 90)))
		oDust:SetAirResistance(140)
		oDust:SetRoll(math.Rand(0, 360))
		oDust:SetRollDelta(math.Rand(-1, 1))
		oDust:SetColor(cColor.r, cColor.g, cColor.b)
	end
end

function FX.Splash(vPos, iCount, flSpeed)
	for _ = 1, iCount do
		local vAway = Angle(0, math.Rand(0, 360), 0):Forward() * flSpeed * math.Rand(0.2, 0.7)
		local oDrop = FX.Spawn(DROP_SPRITE, vPos, math.Rand(0.4, 0.9), 230, math.Rand(3, 7), 2)
		if not oDrop then return end

		oDrop:SetVelocity(vAway + Vector(0, 0, flSpeed * math.Rand(0.5, 1.2)))
		oDrop:SetGravity(GRAVITY)
		oDrop:SetColor(240, 248, 255)
		local oMist = FX.Spawn(MIST_SPRITE, vPos, math.Rand(0.3, 0.6), 60, 6, math.Rand(18, 34))
		if not oMist then return end

		oMist:SetVelocity(vAway * 0.6 + Vector(0, 0, math.Rand(10, 50)))
		oMist:SetAirResistance(90)
		oMist:SetColor(240, 248, 255)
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

function FX.Ring(vPos, flRadius, cColor, flLife)
	rings[#rings + 1] = {pos = Vector(vPos), radius = flRadius, color = cColor, start = CurTime(), life = flLife}
end

local function drawRing(tRing, flPart)
	local flRadius = tRing.radius * (1 - (1 - flPart) ^ 3)
	render.SetMaterial(matGlow)
	render.StartBeam(RING_SEGMENTS + 1)
	for iSegment = 0, RING_SEGMENTS do
		local flAngle = iSegment / RING_SEGMENTS * math.pi * 2
		local vPoint = tRing.pos + Vector(math.cos(flAngle) * flRadius, math.sin(flAngle) * flRadius, RING_LIFT)
		render.AddBeam(vPoint, Lerp(flPart, 14, 34), MIDDLE, tint(tRing.color, (1 - flPart) ^ 1.4))
	end
	render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "aeris/quests/draw-rings", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for iRing = #rings, 1, -1 do
		local flPart = (CurTime() - rings[iRing].start) / rings[iRing].life
		if flPart >= 1 then
			table.remove(rings, iRing)
		else
			drawRing(rings[iRing], flPart)
		end
	end
end)

