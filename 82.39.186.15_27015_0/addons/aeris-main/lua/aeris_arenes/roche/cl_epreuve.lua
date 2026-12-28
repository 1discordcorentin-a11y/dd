-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/roche/cl_epreuve.lua
local CONFIG = include("aeris_arenes/roche/sh_epreuve.lua")

local MARK_MODEL = "models/hunter/plates/plate1x1.mdl"
local MARK_MATERIAL = "models/debug/debugwhite"
local MARK_COLOR = Color(45, 35, 25)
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
local FOG_START = 0
local DARKNESS_RATE = 0.7
local VISION_CENTER_Y = 0.58
local MAT_VIGNETTE = Material("pokemon/circhester_roche/ui/vignette")
local SCENE_PLAY = CONFIG.SCENE.PLAY
local DARKNESS = CONFIG.DARKNESS
local colorModify = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
}
local darkness = 0
local dark = table.Copy(DARKNESS[0])

local scrW, scrH = ScrW(), ScrH()
local marks = {}
local voice = {text = "", untilTime = 0}

local function createFonts()
	surface.CreateFont("AerisAreneRoche.Dialog", {font = "Roboto", size = math.Round(scrH * 0.031), weight = 600})
end
createFonts()

local function drawDialog(text)
	local x, y, w, h = scrW * DIALOG.x, scrH * DIALOG.y, scrW * DIALOG.w, scrH * DIALOG.h
	local radius = math.floor(h * 0.45)
	draw.RoundedBox(radius, x, y + scrH * SHADOW_OFFSET, w, h, COLOR_SHADOW)
	draw.RoundedBox(radius, x, y, w, h, COLOR_BOX)
	surface.SetFont("AerisAreneRoche.Dialog")
	local _, textH = surface.GetTextSize(text)
	draw.DrawText(text, "AerisAreneRoche.Dialog", x + scrW * DIALOG.padding, y + (h - textH) * 0.5, COLOR_INK)
end

net.Receive("aeris/arenes/roche/epreuve/voice", function()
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

net.Receive("aeris/arenes/roche/epreuve/hole", function()
	local f, i = net.ReadUInt(2), net.ReadUInt(5)
	local field = CONFIG.FIELDS[f]
	local key = f * 100 + i
	if not field or not field.holes[i] or IsValid(marks[key]) then return end

	marks[key] = createMark(field, field.holes[i])
end)

hook.Add("aeris/arenes/roche/transition-started", "aeris/arenes/roche/hide-holes", function(entering)
	if not entering then return end

	for _, mark in pairs(marks) do
		if IsValid(mark) then mark:Remove() end
	end
	marks = {}
end)

local function darknessLevel(ply)
	if ply:GetNWInt("AerisAreneRocheScene", 0) ~= SCENE_PLAY then return 0 end

	local x, level = ply:GetPos().x, 0
	for i, field in ipairs(CONFIG.FIELDS) do
		if x <= field.xmax then level = i end
	end

	return level
end

local function blendDarkness(level)
	local low, high = math.floor(level), math.ceil(level)
	local t = level - low
	for key, value in pairs(DARKNESS[low]) do
		dark[key] = Lerp(t, value, DARKNESS[high][key])
	end
end

hook.Add("Think", "aeris/arenes/roche/darkness", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	darkness = math.Approach(darkness, darknessLevel(ply), DARKNESS_RATE * FrameTime())
	blendDarkness(darkness)
end)

hook.Add("SetupWorldFog", "aeris/arenes/roche/darkness", function()
	if game.GetMap() ~= CONFIG.MAP or dark.fogDensity <= 0 then return end

	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(FOG_START)
	render.FogEnd(dark.fogEnd)
	render.FogMaxDensity(dark.fogDensity)
	render.FogColor(0, 0, 0)

	return true
end)

hook.Add("RenderScreenspaceEffects", "aeris/arenes/roche/darkness", function()
	if darkness <= 0 then return end

	colorModify["$pp_colour_brightness"] = dark.brightness
	colorModify["$pp_colour_contrast"] = dark.contrast
	colorModify["$pp_colour_colour"] = dark.colour
	DrawColorModify(colorModify)
end)

hook.Add("HUDPaintBackground", "aeris/arenes/roche/darkness", function()
	if dark.vignette <= 0 then return end

	local size = scrH * dark.vision
	local x, y = scrW * 0.5 - size * 0.5, scrH * VISION_CENTER_Y - size * 0.5
	surface.SetDrawColor(0, 0, 0, dark.vignette)
	surface.SetMaterial(MAT_VIGNETTE)
	surface.DrawTexturedRect(x, y, size, size)
	draw.NoTexture()
	surface.DrawRect(0, 0, scrW, y)
	surface.DrawRect(0, y + size, scrW, scrH - y - size)
	surface.DrawRect(0, y, x, size)
	surface.DrawRect(x + size, y, scrW - x - size, size)
end)

hook.Add("HUDPaint", "aeris/arenes/roche/voice", function()
	if RealTime() > voice.untilTime then return end

	drawDialog(voice.text)
end)

hook.Add("OnScreenSizeChanged", "aeris/arenes/roche/voice-fonts", function()
	scrW, scrH = ScrW(), ScrH()
	createFonts()
end)

