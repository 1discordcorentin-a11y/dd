-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bosses/client/portal.lua
local PORTAL_CLASS = "ent_aeris_boss_portal"
local ZONE_DISTANCE = 3000
local PANEL_DISTANCE = 2200
local FADE_DISTANCE = 600
local PANEL_NEAR, PANEL_FAR = 200, 700
local PANEL_NEAR_LIFT, PANEL_FAR_LIFT = 110, 180
local MIN_SCALE = 0.32
local MAX_SCALE = 1.6
local SCALE_PER_UNIT = 0.0016
local SIGHT_DELAY = 0.1
local SIGHT_FADE = 5
local GLOW_SIZE = 260
local GLOW_LIFT = Vector(0, 0, 70)

local STATES = Aeris.Bosses.States

local MATERIAL_ZONE = CreateMaterial("aeris_boss_zone", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1,
})
local MATERIAL_GLOW = Material("sprites/light_glow02_add")

local function getFade(fDistance, fMaxDistance)
	return math.Clamp((fMaxDistance - fDistance) / FADE_DISTANCE, 0, 1)
end

local function drawZone(ePortal, cState, fFade)
	if not ePortal.bZoneBuilt then
		ePortal.bZoneBuilt = true
		ePortal.mZone = Aeris.Camps:BuildZoneMesh(ePortal:GetPos(), Aeris.Bosses.Config.ZoneRadius)
	end

	local fPulse = 0.75 + 0.25 * math.sin(CurTime() * 3)

	render.SetMaterial(MATERIAL_GLOW)
	local fGlow = GLOW_SIZE * fPulse
	render.DrawSprite(ePortal:GetPos() + GLOW_LIFT, fGlow, fGlow, ColorAlpha(cState, 255 * fFade))

	if not ePortal.mZone then return end

	MATERIAL_ZONE:SetVector("$color", Vector(cState.r / 255, cState.g / 255, cState.b / 255))
	MATERIAL_ZONE:SetFloat("$alpha", fFade * fPulse)
	render.SetMaterial(MATERIAL_ZONE)
	ePortal.mZone:Draw()
end

local tSight = {mask = MASK_OPAQUE, filter = function() return false end}

local function canSee(vEye, vTarget)
	tSight.start = vEye
	tSight.endpos = vTarget

	return not util.TraceLine(tSight).Hit
end

local function getSight(ePortal, vEye, vCenter, vSide)
	if (ePortal.fNextSight or 0) <= RealTime() then
		ePortal.fNextSight = RealTime() + SIGHT_DELAY
		ePortal.bInSight = canSee(vEye, vCenter) or canSee(vEye, vCenter - vSide) or canSee(vEye, vCenter + vSide)
	end
	ePortal.fSight = math.Approach(ePortal.fSight or 0, ePortal.bInSight and 1 or 0, FrameTime() * SIGHT_FADE)

	return ePortal.fSight
end

local function drawPanel(ePortal, tBoss, vEye, fDistance)
	local tCard = Aeris.Bosses:GetPortalCard(ePortal, tBoss)
	local fScale = math.Clamp(fDistance * SCALE_PER_UNIT, MIN_SCALE, MAX_SCALE)
	local fLift = math.Clamp(math.Remap(fDistance, PANEL_NEAR, PANEL_FAR, PANEL_NEAR_LIFT, PANEL_FAR_LIFT),
		PANEL_NEAR_LIFT, PANEL_FAR_LIFT)
	local aEye = EyeAngles()
	local aPanel = Angle(0, aEye.y - 90, 90 - aEye.p)
	local vTop = ePortal:GetPos() + Vector(0, 0, fLift + tCard.h * fScale)
	local vCenter = vTop + aPanel:Right() * (tCard.h * fScale / 2)
	local fAlpha = getFade(fDistance, PANEL_DISTANCE) * getSight(ePortal, vEye, vCenter,
		aPanel:Forward() * (tCard.w * fScale / 2))
	if fAlpha <= 0 then return end

	surface.SetAlphaMultiplier(fAlpha)
	cam.IgnoreZ(true)
	cam.Start3D2D(vTop, aPanel, fScale)
		Aeris.Bosses:DrawPortalCard(tCard)
	cam.End3D2D()
	cam.IgnoreZ(false)
	surface.SetAlphaMultiplier(1)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/bosses/draw-portals", function(bDepth, bSkybox)
	if bDepth or bSkybox or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	local vEye = EyePos()
	for _, ePortal in ipairs(Aeris.GetByClass(PORTAL_CLASS)) do
		local tBoss = ePortal:GetBossConfig()
		if ePortal:GetState() == STATES.Hidden then continue end

		local fDistance = vEye:Distance(ePortal:GetPos())
		if not tBoss or fDistance > ZONE_DISTANCE then continue end

		local cState = Aeris.Bosses:GetStateColor(ePortal:GetState())
		drawZone(ePortal, cState, getFade(fDistance, ZONE_DISTANCE))

		if fDistance < PANEL_DISTANCE then
			drawPanel(ePortal, tBoss, vEye, fDistance)
		end
	end
end)

