-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_lac.lua
local LAKE = AerisArenes.LAKE
local COURSES = AerisArenes.LAKE_COURSES
local DRAW_RANGE = 1400
local RING_MATERIAL = Material("sprites/light_glow02_add")
local MARKER_SIZE = 260
local MARKER_HEIGHT = 210
local HUD_Y = 40
local HUD_ICON = 60
local UNITS_PER_METER = 52

local names = {}
for name, course in pairs(COURSES) do names[course.id] = name end

local boards = {}
local runCourse, runStep, runStart

hook.Add("InitPostEntity", "aeris/arenes/request-lake-records", function()
	if game.GetMap() ~= AerisArenes.MAP then return end

	net.Start("aeris/arenes/lac/request")
	net.SendToServer()
end)

net.Receive("aeris/arenes/lac/records", function()
	local name = names[net.ReadUInt(2)]
	local board = {}
	for i = 1, net.ReadUInt(4) do
		board[i] = {name = net.ReadString(), time = string.format("%.1f s", net.ReadFloat())}
	end
	if name then boards[name] = board end
end)

net.Receive("aeris/arenes/lac/state", function()
	runCourse = names[net.ReadUInt(2)]
	runStep, runStart = net.ReadUInt(5), net.ReadFloat()
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/arenes/draw-lake", function(depth, skybox)
	if depth or skybox or not AerisArenes.CanDraw() then return end

	if not runCourse then
		local eyePos = EyePos()
		for name, course in pairs(COURSES) do
			local board = {pos = LAKE.buoys[name], style = course, action = course.action, rows = boards[name]}
			AerisArenes.DrawBoard(board, DRAW_RANGE, eyePos)
		end

		return
	end

	local point = LAKE[runCourse][runStep]
	render.SetMaterial(RING_MATERIAL)
	render.DrawSprite(point.pos + Vector(0, 0, MARKER_HEIGHT), MARKER_SIZE, MARKER_SIZE, COURSES[runCourse].color)
end)

local function drawPill(x, y, width, height)
	local RNDX, colors = Argon.RNDX, Aeris.HUD.Colors

	RNDX.DrawShadows(height * 0.5, x, y, width, height, colors.Shadow, RY(10), RY(24))
	RNDX.Draw(height * 0.5, x, y, width, height, colors.Panel)
end

local function drawTimer(course)
	local colors = Aeris.HUD.Colors
	local timeFont, stepFont = Aeris.HUD.Font(22, "Bold"), Aeris.HUD.Font(13, "Medium")
	local time = string.format("%.1f s", math.max(0, CurTime() - runStart))
	local progress = string.format("%s %d / %d", course.pointLabel, runStep, #LAKE[runCourse])
	local iconSize, padding = RY(HUD_ICON), RY(6)
	local height = iconSize + padding * 2
	local textWidth = math.max(Argon:GetTextWidth("000.0 s", timeFont), Argon:GetTextWidth(progress, stepFont))
	local width = padding + iconSize + RY(14) + textWidth + RY(28)
	local x, y = (ScrW() - width) * 0.5, RY(HUD_Y)
	local centerY, textX = y + height * 0.5, x + padding + iconSize + RY(14)

	drawPill(x, y, width, height)
	AerisArenes.DrawIcon(course, x + padding + iconSize * 0.5, centerY, iconSize)
	draw.SimpleText(time, timeFont, textX, centerY - RY(11), colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(progress, stepFont, textX, centerY + RY(15), colors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawMarker(course, point)
	local screen = (point.pos + Vector(0, 0, MARKER_HEIGHT)):ToScreen()
	if not screen.visible then return end

	local font = Aeris.HUD.Font(13, "Bold")
	local meters = math.floor(point.pos:Distance(EyePos()) / UNITS_PER_METER) .. " m"
	local height, badge = RY(34), RY(26)
	local width = height + Argon:GetTextWidth(meters, font) + RY(18)
	local x, y = screen.x - width * 0.5, screen.y - height * 0.5

	drawPill(x, y, width, height)
	Argon.RNDX.DrawCircle(x + height * 0.5, screen.y, badge, course.color)
	draw.SimpleText(runStep, font, x + height * 0.5, screen.y, Aeris.HUD.Colors.Ink, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
	draw.SimpleText(meters, font, x + height + RY(4), screen.y, Aeris.HUD.Colors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "aeris/arenes/draw-lake-timer", function()
	if not runCourse or not AerisArenes.CanDraw() then return end

	local course = COURSES[runCourse]
	drawTimer(course)
	drawMarker(course, LAKE[runCourse][runStep])
end)

