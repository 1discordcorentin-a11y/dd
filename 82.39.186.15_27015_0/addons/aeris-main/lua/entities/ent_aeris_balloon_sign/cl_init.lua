-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_balloon_sign/cl_init.lua
include("shared.lua")

local DRAW_DISTANCE = 1400
local BOARD_CENTER = Vector(0, 0, 80)
local BOARD_DEPTH = 2.8
local SCALE = 0.1
local LINE_WIDTH, LINE_HEIGHT = 480, 5

local COLOR_LINE = Color(255, 255, 255, 60)
local COLOR_SOFT = Color(178, 200, 232)
local COLOR_GOLD = Color(255, 205, 90)

local function drawText(text, size, weight, y, color)
	Aeris.Balloon.DrawText(text, Aeris:Font(size, weight), 0, y, color, TEXT_ALIGN_CENTER)
end

local function drawBoard(title, status, detail, unit)
	drawText("TAXI VOLANT", 34, "SemiBold", -130 * unit, COLOR_SOFT)
	drawText(title, 82, "Bold", -56 * unit, color_white)
	surface.SetDrawColor(COLOR_LINE)
	surface.DrawRect(-LINE_WIDTH * unit / 2, 4 * unit, LINE_WIDTH * unit, LINE_HEIGHT * unit)
	drawText(status, 50, "Bold", 52 * unit, COLOR_GOLD)
	drawText(detail, 40, "Medium", 114 * unit, COLOR_SOFT)
end

function ENT:Draw()
	self:DrawModel()
	if self:GetPos():DistToSqr(EyePos()) > DRAW_DISTANCE ^ 2 or not Aeris.Balloon.GetMap() then return end

	local line, index = self:GetLine(), self:GetDock()
	local title = Aeris.Balloon.GetDock(line, 3 - index).label
	local status, detail = Aeris.Balloon.GetStatus(line, index)
	local unit = RY(1000) / 1000
	for side = 1, -1, -2 do
		local ang = self:GetAngles()
		ang:RotateAroundAxis(ang:Up(), side == 1 and 90 or -90)
		ang:RotateAroundAxis(ang:Forward(), 90)
		cam.Start3D2D(self:LocalToWorld(BOARD_CENTER + Vector(BOARD_DEPTH * side, 0, 0)), ang, SCALE / unit)
			drawBoard(title, status, detail, unit)
		cam.End3D2D()
	end
end

