-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/feu/cl_epreuve.lua
local CONFIG = include("aeris_arenes/feu/sh_epreuve.lua")

local SCENE = CONFIG.SCENE
local SOUND_FINISH = "pokemon/motostoke_feu/arrivee.wav"
local SOUND_SCORE = "pokemon/motostoke_feu/capture_ok.wav"
local TITLE = "Mission de l’Arène du type Feu"
local HINT = "Clic gauche : attaquer      Clic droit : lancer une Poké Ball"
local FINISHED = "Mission accomplie !"
local RESULT_TEXT = {
	"Pokémon vaincu ! +%d point",
	"Pokémon capturé ! +%d points",
	"Le Pokémon est retourné dans les hautes herbes...",
}
local POPUP_TIME = 2.5
local FINISH_TIME = 3
local PANEL_TOP = 0.04
local PANEL_WIDTH = 0.36
local PANEL_HEIGHT = 0.095
local HINT_BOTTOM = 0.06
local COLOR_PANEL = Color(150, 30, 30, 225)
local COLOR_PANEL_EDGE = Color(240, 140, 40, 255)
local COLOR_TEXT = Color(255, 255, 255)
local COLOR_SHADOW = Color(0, 0, 0, 200)
local COLOR_BOARD = Color(15, 10, 10, 255)
local COLOR_DIGITS = Color(255, 150, 40)
local BOARD_SCALE = 0.1
local BOARD_DISTANCE = 2500
local BOARD_ANGLES = Angle(0, 90, 90)
local BOARD_OFFSET = Vector(0.6, 0, 0)

local popup, popupAt, finishedAt

local function createFonts()
	local h = ScrH()
	surface.CreateFont("AerisAreneFeu.Title", {font = "Roboto", size = math.Round(h * 0.026), weight = 700})
	surface.CreateFont("AerisAreneFeu.Text", {font = "Roboto", size = math.Round(h * 0.024), weight = 500})
	surface.CreateFont("AerisAreneFeu.Big", {font = "Roboto", size = math.Round(h * 0.06), weight = 800})
	surface.CreateFont("AerisAreneFeu.Board", {font = "Roboto", size = 260, weight = 800})
	surface.CreateFont("AerisAreneFeu.BoardSmall", {font = "Roboto", size = 70, weight = 700})
end
createFonts()
hook.Add("OnScreenSizeChanged", "aeris/arenes/feu/fonts", createFonts)

local function remainingText(points)
	local left = CONFIG.POINTS_TO_WIN - points
	if left <= 1 then return string.format("Plus que %d point avant la victoire !", left) end

	return string.format("Plus que %d points avant la victoire !", left)
end

local function shadowText(text, font, x, y, color, alignX)
	draw.SimpleText(text, font, x + 2, y + 2, COLOR_SHADOW, alignX, TEXT_ALIGN_CENTER)
	draw.SimpleText(text, font, x, y, color, alignX, TEXT_ALIGN_CENTER)
end

local function drawPanel(w, h, points)
	local pw, ph = w * PANEL_WIDTH, h * PANEL_HEIGHT
	local x, y = (w - pw) * 0.5, h * PANEL_TOP
	draw.RoundedBox(8, x - 3, y - 3, pw + 6, ph + 6, COLOR_PANEL_EDGE)
	draw.RoundedBox(8, x, y, pw, ph, COLOR_PANEL)
	shadowText(TITLE, "AerisAreneFeu.Title", w * 0.5, y + ph * 0.3, COLOR_TEXT, TEXT_ALIGN_CENTER)
	shadowText(remainingText(points), "AerisAreneFeu.Text", w * 0.5, y + ph * 0.7, COLOR_TEXT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "aeris/arenes/feu/hud", function()
	local ply = LocalPlayer()
	if ply:GetNWInt("AerisAreneFeuScene", SCENE.NONE) ~= SCENE.PLAY then return end

	local w, h = ScrW(), ScrH()
	drawPanel(w, h, ply:GetNWInt("AerisAreneFeuPoints", 0))
	shadowText(HINT, "AerisAreneFeu.Text", w * 0.5, h * (1 - HINT_BOTTOM), COLOR_TEXT, TEXT_ALIGN_CENTER)
	if popup and RealTime() - popupAt < POPUP_TIME then
		shadowText(popup, "AerisAreneFeu.Title", w * 0.5, h * 0.3, COLOR_PANEL_EDGE, TEXT_ALIGN_CENTER)
	end
	if finishedAt and RealTime() - finishedAt < FINISH_TIME then
		shadowText(FINISHED, "AerisAreneFeu.Big", w * 0.5, h * 0.42, COLOR_PANEL_EDGE, TEXT_ALIGN_CENTER)
	end
end)

net.Receive("aeris/arenes/feu/epreuve/score", function()
	local result = net.ReadUInt(2)
	local gained = net.ReadUInt(2)
	popup, popupAt = string.format(RESULT_TEXT[result], gained), RealTime()
	if gained > 0 then surface.PlaySound(SOUND_SCORE) end
end)

net.Receive("aeris/arenes/feu/epreuve/finish", function()
	finishedAt = RealTime()
	surface.PlaySound(SOUND_FINISH)
end)

hook.Add("PostDrawOpaqueRenderables", "aeris/arenes/feu/score-board", function(_, skybox)
	if skybox or game.GetMap() ~= CONFIG.MAP then return end
	if EyePos():DistToSqr(CONFIG.SCORE_PANEL) > BOARD_DISTANCE * BOARD_DISTANCE then return end

	local pw, ph = CONFIG.SCORE_PANEL_SIZE[1] / BOARD_SCALE, CONFIG.SCORE_PANEL_SIZE[2] / BOARD_SCALE
	local points = LocalPlayer():GetNWInt("AerisAreneFeuPoints", 0)
	cam.Start3D2D(CONFIG.SCORE_PANEL + BOARD_OFFSET, BOARD_ANGLES, BOARD_SCALE)
		surface.SetDrawColor(COLOR_BOARD)
		surface.DrawRect(-pw * 0.5, -ph * 0.5, pw, ph)
		draw.SimpleText("CHALLENGER", "AerisAreneFeu.BoardSmall", -pw * 0.45, 0, COLOR_DIGITS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(points .. " / " .. CONFIG.POINTS_TO_WIN, "AerisAreneFeu.Board", pw * 0.45, 0, COLOR_DIGITS,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end)

