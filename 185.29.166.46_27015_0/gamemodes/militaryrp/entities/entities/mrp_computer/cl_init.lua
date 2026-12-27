-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_computer/cl_init.lua
include("shared.lua")

local DRAW_DIST_SQR = 260 * 260
local DEFAULT_MODEL_TOP = 28
local LABEL_CLEARANCE = 7
local LABEL_SCALE = 0.075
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

local function resolveAccent(factionID)
	local palettes = ParadoxMRP and ParadoxMRP.Palettes

	if factionID ~= "" and palettes and palettes.GetFactionPreviewColors then
		local preview = palettes.GetFactionPreviewColors(factionID)

		if preview and preview.gold then
			return preview.gold
		end
	end

	local faction = factionID ~= "" and ParadoxMRP and ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)

	if faction and faction.color then
		return faction.color
	end

	local colors = Paradox.UI and Paradox.UI.Theme and Paradox.UI.Theme.colors

	return colors and colors.gold or COL_ACCENT_FALLBACK
end

function ENT:Draw()
	self:DrawModel()

	local viewer = LocalPlayer()

	if not IsValid(viewer) then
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

	local label = self:GetStationLabel()

	if label == "" then
		label = "COMMON COMPUTER"
	end

	local factionID = self:GetFactionID()

	if factionID == "" then
		local char = viewer.GetChar and viewer:GetChar()
		factionID = char and char.GetFaction and char:GetFaction() or ""
	end

	local accent = resolveAccent(factionID)
	local fontTitle = Paradox.UI and Paradox.UI.GetFont("label14") or "DermaDefaultBold"
	local fontSub = Paradox.UI and Paradox.UI.GetFont("meta12") or "DermaDefault"

	cam.Start3D2D(labelPos, DRAW_ANG, LABEL_SCALE)
		surface.SetDrawColor(COL_BG)
		surface.DrawRect(-140, -54, 280, 54)
		surface.SetDrawColor(COL_BORDER)
		surface.DrawOutlinedRect(-140, -54, 280, 54, 1)
		surface.SetDrawColor(accent)
		surface.DrawRect(-140, -54, 280, 3)
		draw.SimpleText(label, fontTitle, 0, -37, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("[E] Ouvrir le poste tactique", fontSub, 0, -15, COL_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

