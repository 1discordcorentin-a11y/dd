-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_rock/cl_init.lua
include("shared.lua")

local HP_HIDE_DELAY = 3
local BAR_WIDTH, BAR_HEIGHT = 220, 28
local BAR_X = -BAR_WIDTH / 2
local BAR_PADDING = 4
local BAR_LIFT = 14
local BAR_SCALE = 0.1
local BAR_BACK = Color(0, 0, 0, 160)
local BAR_BORDER = Color(255, 255, 255, 40)
local NAME_SHADOW = Color(0, 0, 0, 180)

local function drawBar(frac, color)
	local fillWidth = math.floor((BAR_WIDTH - BAR_PADDING * 2) * frac)
	local fillHeight = BAR_HEIGHT - BAR_PADDING * 2
	local RNDX = Argon and Argon.RNDX
	if RNDX then
		RNDX.Draw(10, BAR_X, 0, BAR_WIDTH, BAR_HEIGHT, BAR_BACK)
		RNDX.DrawOutlined(10, BAR_X, 0, BAR_WIDTH, BAR_HEIGHT, BAR_BORDER, 3)
		RNDX.Draw(10, BAR_X + BAR_PADDING, BAR_PADDING, fillWidth, fillHeight, color)
		return
	end

	surface.SetDrawColor(BAR_BACK)
	surface.DrawRect(BAR_X, 0, BAR_WIDTH, BAR_HEIGHT)
	surface.SetDrawColor(color)
	surface.DrawRect(BAR_X + BAR_PADDING, BAR_PADDING, fillWidth, fillHeight)
end

function ENT:Draw()
	self:DrawModel()

	if CurTime() - self:GetLastHitTime() > HP_HIDE_DELAY then return end

	local ore = Aeris.Farm.Rocks.Ores[self:GetOreType()]
	if not ore then return end

	local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + BAR_LIFT)
	local item = Aeris.Items[ore.item]
	cam.Start3D2D(pos, Angle(0, EyeAngles().y - 90, 90), BAR_SCALE)
		draw.SimpleTextOutlined(item.name, Aeris:Font(30, "Bold"), 0, -6, color_white, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_BOTTOM, 1, NAME_SHADOW)
		drawBar(math.Clamp(self:GetRockHP() / Aeris.Farm.Rocks.Settings.hits, 0, 1), ore.color)
	cam.End3D2D()
end

