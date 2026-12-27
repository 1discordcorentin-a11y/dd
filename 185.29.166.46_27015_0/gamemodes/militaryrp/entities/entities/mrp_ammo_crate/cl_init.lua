-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_ammo_crate/cl_init.lua
include("shared.lua")

local DRAW_DIST_SQR = 260 * 260
local DEFAULT_MODEL_TOP = 28
local LABEL_CLEARANCE = 7
local LABEL_SCALE = 0.075

local PANEL_W = 296
local PANEL_HALF_W = 148
local PANEL_H = 54
local ACCENT_H = 3
local TITLE_Y = -37
local SUB_Y = -15

local LABEL_TITLE = "CAISSE DE MUNITIONS"
local LABEL_SUB = "[E] Recharger toutes vos armes"

local DRAW_ANG = Angle(0, 0, 90)
local COL_BG = Color(14, 19, 25, 232)
local COL_BORDER = Color(48, 61, 72, 220)
local COL_ACCENT_FALLBACK = Color(192, 204, 214)
local COL_TEXT = Color(242, 246, 249)
local COL_MUTED = Color(175, 191, 204)

local function resolveLabelOffset(ent)
	local model = ent:GetModel()

	if ent._mrpLabelOffset and ent._mrpLabelModel == model then
		return ent._mrpLabelOffset
	end

	local mins, maxs = ent:GetModelBounds()
	local cx = 0
	local cy = 0
	local cz = DEFAULT_MODEL_TOP + LABEL_CLEARANCE

	if mins and maxs and maxs.z > mins.z then
		cx = (mins.x + maxs.x) * 0.5
		cy = (mins.y + maxs.y) * 0.5
		cz = math.max(maxs.z, DEFAULT_MODEL_TOP) + LABEL_CLEARANCE
	end

	ent._mrpLabelModel = model
	ent._mrpLabelOffset = Vector(cx, cy, cz)

	return ent._mrpLabelOffset
end

local function resolveAccent()
	local colors = Paradox and Paradox.UI and Paradox.UI.Theme and Paradox.UI.Theme.colors

	if colors and colors.gold then
		return colors.gold
	end

	return COL_ACCENT_FALLBACK
end

function ENT:Draw()
	self:DrawModel()

	local viewer = LocalPlayer()

	if not IsValid(viewer) then
		return
	end

	local wep = viewer:GetActiveWeapon()

	if IsValid(wep) and wep:GetClass() == "gmod_camera" then
		return
	end

	local pos = self:GetPos()

	if viewer:GetPos():DistToSqr(pos) > DRAW_DIST_SQR then
		return
	end

	local labelPos = self:LocalToWorld(resolveLabelOffset(self))
	local eyePos = EyePos()
	local eyeAng = EyeAngles()
	local forward = eyeAng:Forward()
	local dx = labelPos.x - eyePos.x
	local dy = labelPos.y - eyePos.y
	local dz = labelPos.z - eyePos.z

	if dx * forward.x + dy * forward.y + dz * forward.z <= 0 then
		return
	end

	DRAW_ANG.y = eyeAng.y - 90

	local ui = Paradox and Paradox.UI
	local accent = resolveAccent()
	local fontTitle = ui and ui.GetFont and ui.GetFont("label14") or "DermaDefaultBold"
	local fontSub = ui and ui.GetFont and ui.GetFont("meta12") or "DermaDefault"

	cam.Start3D2D(labelPos, DRAW_ANG, LABEL_SCALE)
		surface.SetDrawColor(COL_BG)
		surface.DrawRect(-PANEL_HALF_W, -PANEL_H, PANEL_W, PANEL_H)
		surface.SetDrawColor(COL_BORDER)
		surface.DrawOutlinedRect(-PANEL_HALF_W, -PANEL_H, PANEL_W, PANEL_H, 1)
		surface.SetDrawColor(accent)
		surface.DrawRect(-PANEL_HALF_W, -PANEL_H, PANEL_W, ACCENT_H)
		draw.SimpleText(LABEL_TITLE, fontTitle, 0, TITLE_Y, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(LABEL_SUB, fontSub, 0, SUB_Y, COL_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

