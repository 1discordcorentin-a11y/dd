-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_police_terminal/cl_init.lua
include("shared.lua")

local SCREEN_POS = Vector(0.05, 0, 58.41)
local SCREEN_ANGLE = Angle(0, 90, 78)
local SCREEN_W, SCREEN_H = 1296, 832
local SCREEN_SCALE = 0.025
local DRAW_DISTANCE = 600
local ROTATION_TIME = 5
local DANGER_COLORS = {Color(92, 177, 253), Color(236, 184, 68), Color(255, 110, 110)}

local NAVY = Color(29, 42, 76)
local NAVY_LIGHT = Color(43, 61, 103)
local GOLD = Color(236, 184, 68)
local SOFT = Color(168, 188, 226)
local MAT_EMBLEM = Material("aeris/police/emblem.png", "smooth mips")

local function createFont(sName, iSize, sWeight)
	surface.CreateFont("Aeris:Police:" .. sName, {font = "Campton " .. sWeight, size = iSize, weight = 0})

	return "Aeris:Police:" .. sName
end

local FONT_TITLE = createFont("Title", 116, "ExtraBold")
local FONT_NAME = createFont("Name", 92, "Bold")
local FONT_TEXT = createFont("Text", 62, "SemiBold")

local function drawWanted()
	local tWanted = Aeris.Police.PublicWanted
	draw.RoundedBox(36, 60, 330, SCREEN_W - 120, 320, NAVY_LIGHT)

	if #tWanted == 0 then
		draw.SimpleText("Aucun avis de recherche", FONT_TEXT, SCREEN_W / 2, 490, SOFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local iShown = math.floor(CurTime() / ROTATION_TIME) % #tWanted + 1
	local tRow = tWanted[iShown]
	local iMaxW = SCREEN_W - 220
	draw.SimpleText("AVIS DE RECHERCHE  " .. iShown .. "/" .. #tWanted, FONT_TEXT, 110, 356, DANGER_COLORS[tRow.danger])
	draw.SimpleText(Aeris.Police.UI.Fit(tRow.name, FONT_NAME, iMaxW), FONT_NAME, 110, 424, color_white)
	draw.SimpleText(Aeris.Police.UI.Fit(tRow.reason, FONT_TEXT, iMaxW), FONT_TEXT, 110, 550, SOFT)
end

function ENT:Draw()
	self:DrawModel()

	local vEye = EyePos()
	if vEye:DistToSqr(self:GetPos()) > DRAW_DISTANCE ^ 2 then return end

	local vPos = self:LocalToWorld(SCREEN_POS)
	local aAng = self:LocalToWorldAngles(SCREEN_ANGLE)
	if (vEye - vPos):Dot(aAng:Up()) <= 0 then return end

	cam.Start3D2D(vPos - aAng:Forward() * SCREEN_W * SCREEN_SCALE / 2 + aAng:Right() * -SCREEN_H * SCREEN_SCALE / 2, aAng,
		SCREEN_SCALE)
		draw.RoundedBox(76, 0, 0, SCREEN_W, SCREEN_H, NAVY)
		surface.SetDrawColor(color_white)
		surface.SetMaterial(MAT_EMBLEM)
		surface.DrawTexturedRect(70, 50, 240, 240)
		draw.SimpleText("POKÉPOLICE", FONT_TITLE, 340, 70, color_white)
		draw.SimpleText("Poste d'accueil", FONT_TEXT, 344, 192, GOLD)
		drawWanted()

		local iPulse = 170 + math.sin(CurTime() * 3) * 85
		draw.SimpleText("Appuyez sur " .. string.upper(input.LookupBinding("+use") or "E"), FONT_TEXT, SCREEN_W / 2, 728,
			ColorAlpha(GOLD, iPulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

