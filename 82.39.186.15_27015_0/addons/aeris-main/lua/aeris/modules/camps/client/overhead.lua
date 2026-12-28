-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/client/overhead.lua
local WILD_CLASS = "ent_aeris_wild_pokemon"
local MIMIC_CLASS = "ent_aeris_mimic"
local RIVAL_CLASS = "ent_aeris_rival_pokemon"
local DRAW_DISTANCE = 1500
local EMBLEM_DISTANCE = 3000
local EMBLEM_FADE_DISTANCE = 300
local MIN_SCALE = 0.12
local MAX_SCALE = 0.7
local MAX_EMBLEM_SCALE = 0.9
local SCALE_PER_UNIT = 0.00045
local NAME_OFFSET = 100
local RESPAWN_LIFT = Vector(0, 0, 60)
local COLOR_WARNING = Color(229, 72, 77)
local WARNING_OFFSET = -150
local COLOR_TIMER = Color(255, 190, 80)
local WILD_LABEL = "Sauvage - "
local LABEL_DISTANCE = 800
local EMBLEM_SIZE = 60
local EMBLEM_BORDER = 6
local EMBLEM_GAP = 8
local LEVEL_PLATE_TOP = 87
local COLOR_EMBLEM = Color(229, 72, 77)
local COLOR_EMBLEM_WHITE = Color(255, 255, 255)
local PAW_PADS = {
	{x = -10, y = 0, w = 20, h = 17, radius = 8},
	{x = -22, y = -9, w = 9, h = 13, radius = 4.5},
	{x = -11.5, y = -20, w = 10, h = 15, radius = 5},
	{x = 1.5, y = -20, w = 10, h = 15, radius = 5},
	{x = 13, y = -9, w = 9, h = 13, radius = 4.5},
}

local function getScale(fDistance, fMaxScale)
	return math.Clamp(fDistance * SCALE_PER_UNIT, MIN_SCALE, fMaxScale)
end

local function drawEmblem(vPos, aRender, fScale, iAlpha)
	local RNDX = Argon.RNDX
	COLOR_EMBLEM.a = iAlpha
	COLOR_EMBLEM_WHITE.a = iAlpha

	cam.Start3D2D(vPos, aRender, fScale)
		RNDX.DrawCircle(0, 0, EMBLEM_SIZE, COLOR_EMBLEM_WHITE)
		RNDX.DrawCircle(0, 0, EMBLEM_SIZE - EMBLEM_BORDER, COLOR_EMBLEM)

		for _, tPad in ipairs(PAW_PADS) do
			RNDX.Draw(tPad.radius, tPad.x, tPad.y, tPad.w, tPad.h, COLOR_EMBLEM_WHITE)
		end
	cam.End3D2D()
end

local function drawFar(eWild, aRender, fDistance)
	local fFade = math.min((EMBLEM_DISTANCE - fDistance) / EMBLEM_FADE_DISTANCE, 1)
	local fScale = getScale(fDistance, MAX_EMBLEM_SCALE)

	drawEmblem(Aeris.Bones:GetDisplayOverheadPos(eWild), aRender, fScale, 255 * fFade)
end

local function drawNear(eWild, aRender, sFont, fDistance)
	local fScale = getScale(fDistance, MAX_SCALE)
	local sLabel = fDistance < LABEL_DISTANCE and (eWild.OverheadLabel or WILD_LABEL) or nil
	local vPos = Aeris.Bones:GetDisplayOverheadPos(eWild) + Vector(0, 0, NAME_OFFSET * (fScale - MIN_SCALE))
	local fEmblemLift = RY(LEVEL_PLATE_TOP) + EMBLEM_GAP + EMBLEM_SIZE / 2

	cam.Start3D2D(vPos, aRender, fScale)
		Aeris.HUD.DrawOverheadText(eWild:Nick(), sFont, NAME_OFFSET, color_white, TEXT_ALIGN_BOTTOM)
		Aeris.HUD.DrawPokemonStats(
			eWild:GetCurrentHP(), math.max(eWild:GetFullHP(), 1), eWild:GetPokemonLevel(), sLabel
		)

		if eWild:GetCastAt() > CurTime() then
			draw.SimpleTextOutlined(
				"!", Aeris:Font(140, "Bold"), 0, WARNING_OFFSET, COLOR_WARNING, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3,
				color_white
			)
		end
	cam.End3D2D()

	drawEmblem(vPos + Vector(0, 0, fEmblemLift * fScale), aRender, fScale, 255)
end

local function drawAlive(eWild, aRender, sFont, fDistance)
	if eWild:IsDormant() or fDistance > EMBLEM_DISTANCE then return end
	if Aeris.HUD.IsBehindView(eWild:GetPos(), EyePos()) then return end
	if fDistance > DRAW_DISTANCE then return drawFar(eWild, aRender, fDistance) end

	drawNear(eWild, aRender, sFont, fDistance)
end

local function drawRespawn(eWild, aRender, sFont, fScale)
	if eWild:GetRespawnAt() == math.huge then return end

	local iRemaining = math.max(0, math.ceil(eWild:GetRespawnAt() - CurTime()))
	local sTime = string.FormattedTime(iRemaining, "%02i:%02i")

	cam.Start3D2D(eWild:GetHomePos() + RESPAWN_LIFT, aRender, fScale)
		Aeris.HUD.DrawOverheadText(eWild:Nick(), sFont, 0, color_white, TEXT_ALIGN_BOTTOM)
		Aeris.HUD.DrawOverheadText("Réapparaît dans " .. sTime, sFont, 0, COLOR_TIMER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "Aeris:Camps:Overhead", function(_, bSkybox)
	if bSkybox or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	local vEye = EyePos()
	local aRender = Angle(0, EyeAngles().y - 90, 90)
	local sFont = Aeris:Font(48, "SemiBold")

	for _, eWild in ipairs(Aeris.GetByClass(WILD_CLASS)) do
		if eWild:IsStanding() then
			drawAlive(eWild, aRender, sFont, vEye:Distance(eWild:GetPos()))
			continue
		end

		local fDistance = vEye:Distance(eWild:GetHomePos())
		if fDistance > DRAW_DISTANCE or Aeris.HUD.IsBehindView(eWild:GetHomePos(), vEye) then continue end

		drawRespawn(eWild, aRender, sFont, getScale(fDistance, MAX_SCALE))
	end

	for _, eMimic in ipairs(Aeris.GetByClass(MIMIC_CLASS)) do
		if eMimic:IsFighting() then
			drawAlive(eMimic, aRender, sFont, vEye:Distance(eMimic:GetPos()))
		end
	end

	for _, eRival in ipairs(Aeris.GetByClass(RIVAL_CLASS)) do
		if eRival:IsStanding() then
			drawAlive(eRival, aRender, sFont, vEye:Distance(eRival:GetPos()))
		end
	end
end)

