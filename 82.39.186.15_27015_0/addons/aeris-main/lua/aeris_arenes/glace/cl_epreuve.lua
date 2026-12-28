-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/glace/cl_epreuve.lua
local CONFIG = include("aeris_arenes/glace/sh_epreuve.lua")

local MARK_MODEL = "models/hunter/plates/plate1x1.mdl"
local MARK_MATERIAL = "models/debug/debugwhite"
local MARK_COLOR = Color(25, 45, 60)
local PLATE_SIZE = 47.45
local PLATE_THICKNESS = 3
local MARK_SCALE_Z = 0.3
local MARK_TOP = 0.6
local VOICE_TIME = 3.5
local COLOR_BOX = Color(250, 250, 250)
local COLOR_SHADOW = Color(0, 0, 0, 90)
local COLOR_INK = Color(30, 30, 30)
local DIALOG = {x = 0.16, y = 0.73, w = 0.68, h = 0.14, padding = 0.04}
local SHADOW_OFFSET = 0.004
local FOG_COLOR = Color(222, 233, 242)
local FOG_START = 0
local FOG_END = 650
local FOG_DENSITY = 0.88

local scrW, scrH = ScrW(), ScrH()
local marks = {}
local voice = {text = "", untilTime = 0}

local function createFonts()
	surface.CreateFont("AerisAreneGlace.Dialog", {font = "Roboto", size = math.Round(scrH * 0.031), weight = 600})
end
createFonts()

local function drawDialog(text)
	local x, y, w, h = scrW * DIALOG.x, scrH * DIALOG.y, scrW * DIALOG.w, scrH * DIALOG.h
	local radius = math.floor(h * 0.45)
	draw.RoundedBox(radius, x, y + scrH * SHADOW_OFFSET, w, h, COLOR_SHADOW)
	draw.RoundedBox(radius, x, y, w, h, COLOR_BOX)
	surface.SetFont("AerisAreneGlace.Dialog")
	local _, textH = surface.GetTextSize(text)
	draw.DrawText(text, "AerisAreneGlace.Dialog", x + scrW * DIALOG.padding, y + (h - textH) * 0.5, COLOR_INK)
end

net.Receive("aeris/arenes/glace/epreuve/voice", function()
	voice.text = CONFIG.VOICE[net.ReadUInt(4)] or ""
	voice.untilTime = RealTime() + VOICE_TIME
end)

local function createMark(field, hole)
	local width, depth = hole[2] - hole[1], hole[4] - hole[3]
	local mark = ClientsideModel(MARK_MODEL, RENDERGROUP_OPAQUE)
	mark:SetPos(Vector((hole[1] + hole[2]) * 0.5, (hole[3] + hole[4]) * 0.5,
		field.floor + MARK_TOP - PLATE_THICKNESS * 0.5 * MARK_SCALE_Z))
	mark:SetMaterial(MARK_MATERIAL)
	mark:SetColor(MARK_COLOR)
	mark:DrawShadow(false)
	local matrix = Matrix()
	matrix:Scale(Vector(width / PLATE_SIZE, depth / PLATE_SIZE, MARK_SCALE_Z))
	mark:EnableMatrix("RenderMultiply", matrix)
	local half = Vector(width, depth, PLATE_THICKNESS) * 0.5
	mark:SetRenderBounds(-half, half)

	return mark
end

net.Receive("aeris/arenes/glace/epreuve/hole", function()
	local f, i = net.ReadUInt(2), net.ReadUInt(5)
	local field = CONFIG.FIELDS[f]
	local key = f * 100 + i
	if not field or not field.holes[i] or IsValid(marks[key]) then return end

	marks[key] = createMark(field, field.holes[i])
end)

hook.Add("aeris/arenes/glace/transition-started", "aeris/arenes/glace/hide-holes", function(entering)
	if not entering then return end

	for _, mark in pairs(marks) do
		if IsValid(mark) then mark:Remove() end
	end
	marks = {}
end)

hook.Add("SetupWorldFog", "aeris/arenes/glace/blizzard", function()
	if AerisArenes.CurrentZone ~= "glace" then return end

	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(FOG_START)
	render.FogEnd(FOG_END)
	render.FogMaxDensity(FOG_DENSITY)
	render.FogColor(FOG_COLOR.r, FOG_COLOR.g, FOG_COLOR.b)

	return true
end)

hook.Add("HUDPaint", "aeris/arenes/glace/voice", function()
	if RealTime() > voice.untilTime then return end

	drawDialog(voice.text)
end)

hook.Add("OnScreenSizeChanged", "aeris/arenes/glace/voice-fonts", function()
	scrW, scrH = ScrW(), ScrH()
	createFonts()
end)

