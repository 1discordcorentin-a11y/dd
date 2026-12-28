-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_panneaux.lua
local CARD_BOTTOM = Vector(0, 0, 76)
local MIN_SCALE = 0.3
local MAX_SCALE = 0.6
local SCALE_PER_UNIT = 0.0015
local FADE_DISTANCE = 300
local ICON_SIZE = 64
local ICON_PADDING = 12
local ROW_HEIGHT = 32
local ROW_GAP = 4
local MEDAL_SIZE = 24
local DISC_RADIUS = 44
local DISC_SCALE = 0.1
local DISC_LIFT = 2
local DISC_SPIN = 40
local PULSE_TIME = 2.4
local DISC_FILL_ALPHA = 0.25
local GROUND_UP = Vector(0, 0, 40)
local GROUND_DOWN = Vector(0, 0, 120)
local MAX_GROUND_GAP = 4
local MEDALS = {Color(242, 176, 30), Color(158, 173, 191), Color(201, 128, 74)}

local grounds = {}

function AerisArenes.CanDraw()
	return game.GetMap() == AerisArenes.MAP and Argon ~= nil and Argon.RNDX ~= nil and Aeris ~= nil
		and Aeris.HUD ~= nil and Aeris.HUD.Colors ~= nil and Aeris.HUD.ShouldDraw()
end

function AerisArenes.DrawIcon(style, centerX, centerY, size)
	local RNDX = Argon.RNDX
	local iconSize = size - RY(ICON_PADDING) * 2

	RNDX.DrawCircle(centerX, centerY, size, Aeris.HUD.Colors.Surface)
	RNDX.DrawMaterial(0, centerX - iconSize * 0.5, centerY - iconSize * 0.5, iconSize, iconSize, color_white,
		Argon:Material(style.icon))
	RNDX.DrawCircleOutlined(centerX, centerY, size, style.color, RY(4))
end

local function drawKey(x, centerY)
	local font = Aeris.HUD.Font(14, "Bold")
	local key = (input.LookupBinding("+use") or "e"):upper()
	local height = RY(26)
	local width = math.max(height, Argon:GetTextWidth(key, font) + RY(14))

	Argon.RNDX.Draw(RY(8), x, centerY - height * 0.5, width, height, Aeris.HUD.Colors.Brand)
	draw.SimpleText(key, font, x + width * 0.5, centerY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return width
end

local function rowsWidth(rows, font)
	local width = 0
	for _, row in ipairs(rows) do
		width = math.max(width, Argon:GetTextWidth(row.name, font) + Argon:GetTextWidth(row.time, font))
	end

	return width + RY(MEDAL_SIZE + 60)
end

local function drawRow(rank, row, x, y, width, font)
	local RNDX, colors = Argon.RNDX, Aeris.HUD.Colors
	local height, medalSize = RY(ROW_HEIGHT), RY(MEDAL_SIZE)
	local centerY = y + height * 0.5
	local medal = MEDALS[rank]

	RNDX.Draw(height * 0.5, x, y, width, height, colors.Surface)
	RNDX.DrawCircle(x + height * 0.5, centerY, medalSize, medal or color_white)
	draw.SimpleText(rank, Aeris.HUD.Font(10, "Bold"), x + height * 0.5, centerY, medal and color_white or colors.Muted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(row.name, font, x + height + RY(6), centerY, colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(row.time, font, x + width - RY(14), centerY, colors.Brand, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawCard(style, action, rows)
	local colors = Aeris.HUD.Colors
	local titleFont, actionFont = Aeris.HUD.Font(22, "Bold"), Aeris.HUD.Font(16, "SemiBold")
	local rowFont = Aeris.HUD.Font(13, "Bold")
	local padding, gap, iconSize = RY(14), RY(14), RY(ICON_SIZE)
	local textWidth = math.max(Argon:GetTextWidth(style.label, titleFont),
		Argon:GetTextWidth(action, actionFont) + RY(60))
	local innerWidth = iconSize + gap + textWidth + RY(10)
	local headerHeight = iconSize + padding * 2
	local height = headerHeight

	if #rows > 0 then
		innerWidth = math.max(innerWidth, rowsWidth(rows, rowFont))
		height = height + #rows * RY(ROW_HEIGHT + ROW_GAP) - RY(ROW_GAP) + padding
	end

	local width = innerWidth + padding * 2
	local x, y = -width * 0.5, -height
	local centerY = y + headerHeight * 0.5
	local textX = x + padding + iconSize + gap

	Argon.RNDX.Draw(RY(22), x, y, width, height, colors.Panel)
	AerisArenes.DrawIcon(style, x + padding + iconSize * 0.5, centerY, iconSize)
	draw.SimpleText(style.label, titleFont, textX, centerY - RY(15), colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local keyWidth = drawKey(textX, centerY + RY(17))
	draw.SimpleText(action, actionFont, textX + keyWidth + RY(8), centerY + RY(17), colors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)

	for rank, row in ipairs(rows) do
		local rowY = y + headerHeight + (rank - 1) * RY(ROW_HEIGHT + ROW_GAP)
		drawRow(rank, row, x + padding, rowY, innerWidth, rowFont)
	end
end

local function groundAt(pos)
	local key = tostring(pos)
	if grounds[key] then return grounds[key] end

	local trace = util.TraceLine({
		start = pos + GROUND_UP,
		endpos = pos - GROUND_DOWN,
		mask = MASK_NPCWORLDSTATIC
	})
	local isGround = trace.Hit and not trace.StartSolid and pos.z - trace.HitPos.z < MAX_GROUND_GAP
	local normal = isGround and trace.HitNormal or vector_up
	local angles = normal:Angle()
	angles:RotateAroundAxis(angles:Right(), -90)
	grounds[key] = {pos = (isGround and trace.HitPos or pos) + normal * DISC_LIFT, normal = normal, angles = angles}

	return grounds[key]
end

local function drawDisc(pos, style, spins, fade)
	local RNDX = Argon.RNDX
	local ground = groundAt(pos)
	local size = DISC_RADIUS * 2 / DISC_SCALE
	local pulse = CurTime() / PULSE_TIME % 1
	local angles = Angle(ground.angles)
	if spins then angles:RotateAroundAxis(ground.normal, CurTime() * DISC_SPIN % 360) end

	cam.Start3D2D(ground.pos, angles, DISC_SCALE)
		surface.SetAlphaMultiplier(fade * DISC_FILL_ALPHA)
		RNDX.DrawCircle(0, 0, size, style.color)
		surface.SetAlphaMultiplier(fade)
		RNDX.DrawCircleOutlined(0, 0, size, style.color, 24)
		if spins then
			local iconSize = size * 0.78
			RNDX.DrawMaterial(0, -iconSize * 0.5, -iconSize * 0.5, iconSize, iconSize, color_white,
				Argon:Material(style.icon))
		end
		surface.SetAlphaMultiplier(fade * (1 - pulse))
		RNDX.DrawCircleOutlined(0, 0, size * (1 + pulse * 0.5), style.color, 12)
	cam.End3D2D()
	surface.SetAlphaMultiplier(1)
end

function AerisArenes.DrawBoard(board, maxDistance, eyePos)
	local distance = eyePos:Distance(board.pos)
	if distance > maxDistance then return end

	local fade = math.Clamp((maxDistance - distance) / FADE_DISTANCE, 0, 1)
	drawDisc(board.pos, board.style, board.spins, fade)

	local scale = math.Clamp(distance * SCALE_PER_UNIT, MIN_SCALE, MAX_SCALE) / RY(1)
	surface.SetAlphaMultiplier(fade)
	cam.Start3D2D(board.pos + CARD_BOTTOM, Angle(0, EyeAngles().y - 90, 90), scale)
		drawCard(board.style, board.action, board.rows or {})
	cam.End3D2D()
	surface.SetAlphaMultiplier(1)
end

