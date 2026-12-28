-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/client/zone.lua
local CAMP_CLASS = "ent_aeris_camp"
local SEGMENTS = 96
local LINE_WIDTH = 14
local GLOW_WIDTH = 130
local GLOW_ALPHA = 130
local FILL_ALPHA = 38
local FILL_RINGS = 6
local GROUND_LIFT = 3
local MAX_STEP = 90
local TRACE_HEIGHTS = {250, 700}
local TRACE_DEPTH = 900
local ZONE_DISTANCE = 3000
local PANEL_DISTANCE = 2200
local FADE_DISTANCE = 600

local COLOR_ZONE = Color(229, 40, 45)
local COLOR_DEAD = Color(124, 146, 173)

local MATERIAL_ZONE = CreateMaterial("aeris_camp_zone", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1,
})

local function findGround(vPoint)
	for _, fHeight in ipairs(TRACE_HEIGHTS) do
		local tTrace = util.TraceLine({
			start = vPoint + Vector(0, 0, fHeight),
			endpos = vPoint - Vector(0, 0, TRACE_DEPTH),
			mask = MASK_SOLID_BRUSHONLY,
		})
		if tTrace.Hit and not tTrace.StartSolid then
			return tTrace.HitPos + tTrace.HitNormal * GROUND_LIFT
		end
	end
end

local function buildCircle(vCenter, fRadius)
	local tPoints = {}
	for i = 0, SEGMENTS do
		local fAngle = i / SEGMENTS * math.pi * 2
		tPoints[i] = findGround(vCenter + Vector(math.cos(fAngle), math.sin(fAngle), 0) * fRadius)
	end

	return tPoints
end

local function addQuad(tVertices, tCorners)
	local vFirst = tCorners[1].pos
	for i = 2, 4 do
		if math.abs(tCorners[i].pos.z - vFirst.z) > MAX_STEP then return end
	end

	for _, iCorner in ipairs({1, 2, 3, 1, 3, 4}) do
		tVertices[#tVertices + 1] = tCorners[iCorner]
	end
end

local function addBand(tVertices, tOuter, tInner, cOuter, cInner)
	for i = 0, SEGMENTS - 1 do
		local vOuter, vOuterNext = tOuter[i], tOuter[i + 1]
		local vInner, vInnerNext = tInner[i], tInner[i + 1]
		if not vOuter or not vOuterNext or not vInner or not vInnerNext then continue end

		addQuad(tVertices, {
			{pos = vOuter, u = 0, v = 0, color = cOuter},
			{pos = vOuterNext, u = 1, v = 0, color = cOuter},
			{pos = vInnerNext, u = 1, v = 1, color = cInner},
			{pos = vInner, u = 0, v = 1, color = cInner},
		})
	end
end

local function addFill(tVertices, vCenter, tOuter, fRadius)
	local cFill = Color(255, 255, 255, FILL_ALPHA)

	for i = FILL_RINGS - 1, 0, -1 do
		local tInner = buildCircle(vCenter, fRadius * i / FILL_RINGS)
		addBand(tVertices, tOuter, tInner, cFill, cFill)
		tOuter = tInner
	end
end

function Aeris.Camps:BuildZoneMesh(vCenter, fRadius)
	local tOuter = buildCircle(vCenter, fRadius)
	local tLine = buildCircle(vCenter, fRadius - LINE_WIDTH)
	local tGlow = buildCircle(vCenter, fRadius - GLOW_WIDTH)
	local cGlow = Color(255, 255, 255, GLOW_ALPHA)
	local tVertices = {}

	addBand(tVertices, tOuter, tLine, color_white, color_white)
	addBand(tVertices, tLine, tGlow, cGlow, Color(255, 255, 255, FILL_ALPHA))
	addFill(tVertices, vCenter, tGlow, fRadius - GLOW_WIDTH)
	if #tVertices == 0 then return end

	local mZone = Mesh()
	mZone:BuildFromTriangles(tVertices)

	return mZone
end

local function buildZone(eCamp)
	eCamp.bZoneBuilt = true
	eCamp.mZone = Aeris.Camps:BuildZoneMesh(eCamp:GetPos(), eCamp:GetZoneRadius())
end

local function getFade(fDistance, fMaxDistance)
	return math.Clamp((fMaxDistance - fDistance) / FADE_DISTANCE, 0, 1)
end

local function drawZone(eCamp, fFade, bTooEasy)
	if not eCamp.bZoneBuilt and eCamp:GetZoneRadius() > 0 then
		buildZone(eCamp)
	end

	if not eCamp.mZone then return end

	local bActive = eCamp:GetAliveCount() > 0 and not bTooEasy
	local cZone = bActive and COLOR_ZONE or COLOR_DEAD
	local fPulse = bActive and 0.75 + 0.25 * math.sin(CurTime() * 2) or 0.5

	MATERIAL_ZONE:SetVector("$color", Vector(cZone.r / 255, cZone.g / 255, cZone.b / 255))
	MATERIAL_ZONE:SetFloat("$alpha", fFade * fPulse)
	render.SetMaterial(MATERIAL_ZONE)
	eCamp.mZone:Draw()
end

hook.Add("PostDrawTranslucentRenderables", "Aeris:Camps:Zone", function(bDepth, bSkybox)
	if bDepth or bSkybox or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	local vEye = EyePos()
	for _, eCamp in ipairs(Aeris.GetByClass(CAMP_CLASS)) do
		local fDistance = vEye:Distance(eCamp:GetPos())
		if fDistance > ZONE_DISTANCE then continue end

		local tDifficulty = Aeris.Camps:GetDifficulty(eCamp:GetMaxLevel())
		local bTooEasy = Aeris.Camps:IsAboveCap(LocalPlayer(), Aeris.Camps:GetLevelCap(eCamp:GetMaxLevel()))
		drawZone(eCamp, getFade(fDistance, ZONE_DISTANCE), bTooEasy)

		if fDistance < PANEL_DISTANCE then
			local fFade = getFade(fDistance, PANEL_DISTANCE)
			local cDanger = bTooEasy and COLOR_DEAD or tDifficulty.color
			local sDanger = bTooEasy and "Trop facile" or tDifficulty.name
			Aeris.Camps:DrawPanel(eCamp, cDanger, sDanger, fDistance, fFade)
		end
	end
end)

