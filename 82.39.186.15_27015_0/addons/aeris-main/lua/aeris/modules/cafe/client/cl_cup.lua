-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cafe/client/cl_cup.lua
local CFG = Aeris.Cafe.Config

local AXIS = Vector(0, -0.89, 0)
local LIQUID_TOP, LIQUID_BOTTOM = 2.1, -2
local LIQUID_RADIUS, LIQUID_CORE = 2.05, 1.5
local LIQUID_SIDES = 24
local LIGHT_GAIN, LIGHT_MIN = 1.6, 0.18
local STEAM_PUFFS = 4
local STEAM_SPEED, STEAM_RISE = 0.4, 7
local STEAM_SWAY, STEAM_ALPHA = 0.7, 60
local STEAM_DISTANCE = 600 * 600
local PORCELAIN = "models/debug/debugwhite"

local MAT_LIQUID = CreateMaterial("aeris_cafe_liquid", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$nocull"] = 1
})
local MAT_STEAM = Material("particle/particle_smokegrenade1")

local eCup

local function getCup()
	if IsValid(eCup) == false then
		eCup = ClientsideModel(CFG.CupModel, RENDERGROUP_OTHER)
		eCup:SetNoDraw(true)
		eCup:SetMaterial(PORCELAIN)
	end

	return eCup
end

local function getLight(vPos)
	local vLight = render.GetLightColor(vPos) * LIGHT_GAIN

	return math.Clamp(vLight.x, LIGHT_MIN, 1), math.Clamp(vLight.y, LIGHT_MIN, 1), math.Clamp(vLight.z, LIGHT_MIN, 1)
end

local function drawDisc(mCup, flHeight, flRadius, cCenter, cBorder, flRed, flGreen, flBlue)
	local vCenter = mCup * (AXIS + Vector(0, 0, flHeight))
	local vX, vY = mCup:GetForward() * flRadius, mCup:GetRight() * flRadius

	mesh.Begin(MATERIAL_TRIANGLES, LIQUID_SIDES)
	for i = 1, LIQUID_SIDES do
		local flFrom, flTo = (i - 1) / LIQUID_SIDES * math.pi * 2, i / LIQUID_SIDES * math.pi * 2
		mesh.Position(vCenter)
		mesh.Color(cCenter.r * flRed, cCenter.g * flGreen, cCenter.b * flBlue, 255)
		mesh.AdvanceVertex()
		mesh.Position(vCenter + vX * math.cos(flFrom) + vY * math.sin(flFrom))
		mesh.Color(cBorder.r * flRed, cBorder.g * flGreen, cBorder.b * flBlue, 255)
		mesh.AdvanceVertex()
		mesh.Position(vCenter + vX * math.cos(flTo) + vY * math.sin(flTo))
		mesh.Color(cBorder.r * flRed, cBorder.g * flGreen, cBorder.b * flBlue, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()
end

function Aeris.Cafe:DrawSteam(vTop, flStrength)
	if EyePos():DistToSqr(vTop) > STEAM_DISTANCE then return end

	render.SetMaterial(MAT_STEAM)
	for i = 1, STEAM_PUFFS do
		local flLife = (CurTime() * STEAM_SPEED + i / STEAM_PUFFS) % 1
		local flSway = CurTime() * 1.7 + i * 2.4 + flLife * 3
		local vPuff = vTop + Vector(math.sin(flSway), math.cos(flSway * 0.8), 0) * STEAM_SWAY
		vPuff.z = vPuff.z + flLife * STEAM_RISE
		local flSize = Lerp(flLife, 2, 5)
		local flAlpha = math.sin(flLife * math.pi) * STEAM_ALPHA * flStrength
		render.DrawSprite(vPuff, flSize, flSize, Color(255, 255, 255, flAlpha))
	end
end

function Aeris.Cafe:DrawCup(vPos, aCup, sDrink, flLevel)
	local tDrink = CFG.DrinksByClass[sDrink]
	if not tDrink then return end

	local mCup = Matrix()
	mCup:SetAngles(aCup)
	mCup:SetTranslation(vPos)
	mCup:SetTranslation(mCup * -AXIS)

	local eModel = getCup()
	eModel:SetPos(mCup:GetTranslation())
	eModel:SetAngles(aCup)
	eModel:SetupBones()
	render.SetColorModulation(tDrink.cup.r / 255, tDrink.cup.g / 255, tDrink.cup.b / 255)
	eModel:DrawModel()
	render.SetColorModulation(1, 1, 1)
	if flLevel <= 0 then return end

	local flHeight = Lerp(flLevel, LIQUID_BOTTOM, LIQUID_TOP)
	local flRed, flGreen, flBlue = getLight(vPos)
	render.SetMaterial(MAT_LIQUID)
	drawDisc(mCup, flHeight, LIQUID_RADIUS, tDrink.edge, tDrink.edge, flRed, flGreen, flBlue)
	drawDisc(mCup, flHeight + 0.03, LIQUID_CORE, tDrink.liquid, tDrink.liquid, flRed, flGreen, flBlue)
	self:DrawSteam(mCup * (AXIS + Vector(0, 0, LIQUID_TOP)), flLevel)
end

