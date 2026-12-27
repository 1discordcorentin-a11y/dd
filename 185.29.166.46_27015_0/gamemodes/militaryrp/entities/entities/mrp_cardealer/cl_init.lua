-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_cardealer/cl_init.lua
include("shared.lua")

local COL_BG = Color(16, 22, 29, 228)
local COL_ACCENT = Color(85, 173, 255)
local COL_TEXT = Color(242, 246, 249)
local COL_MUTED = Color(175, 191, 204)
local COL_WARN = Color(240, 180, 76)
local VEC_OFFSET = Vector(0, 0, 82)
local MAX_DIST_SQR = 360 * 360
local DRAW_ANG = Angle(0, 0, 90)
local DRAW_POS = Vector(0, 0, 0)

function ENT:Draw()
	self:DrawModel()

	local viewer = LocalPlayer()

	if not IsValid(viewer) then return end

	local pos = self:GetPos()

	if viewer:GetPos():DistToSqr(pos) > MAX_DIST_SQR then return end

	local eyePos = EyePos()
	local eyeAng = EyeAngles()
	local forward = eyeAng:Forward()
	local dx = pos.x - eyePos.x
	local dy = pos.y - eyePos.y
	local dz = (pos.z + VEC_OFFSET.z) - eyePos.z

	if dx * forward.x + dy * forward.y + dz * forward.z <= 0 then return end

	DRAW_ANG.y = eyeAng.y - 90
	DRAW_POS.x = pos.x
	DRAW_POS.y = pos.y
	DRAW_POS.z = pos.z + VEC_OFFSET.z

	local colors = Paradox.UI and Paradox.UI.Theme and Paradox.UI.Theme.colors
	local accent = colors and colors.gold or COL_ACCENT
	local textCol = colors and colors.text or COL_TEXT
	local mutedCol = colors and colors.muted or COL_MUTED
	local warnCol = colors and colors.warning or COL_WARN
	local label = self:GetDealerLabel()

	if label == "" then
		label = "CONCESSIONNAIRE"
	end

	local dealerFaction = self:GetDealerFaction()
	local char = viewer.GetChar and viewer:GetChar()
	local playerFaction = char and char.GetFaction and char:GetFaction() or ""
	local otherFaction = dealerFaction ~= "" and playerFaction ~= "" and dealerFaction ~= playerFaction
	local missingChar = dealerFaction ~= "" and playerFaction == ""
	local subText = otherFaction and "Réservé à la faction adverse"
		or (not missingChar and "[E] Ouvrir le concessionnaire" or "")
	local subCol = otherFaction and warnCol or mutedCol

	local fontTitle = Paradox.UI and Paradox.UI.GetFont("label14") or "DermaDefaultBold"
	local fontSub = Paradox.UI and Paradox.UI.GetFont("meta12") or "DermaDefault"

	cam.Start3D2D(DRAW_POS, DRAW_ANG, 0.09)
		surface.SetDrawColor(COL_BG)
		surface.DrawRect(-140, -54, 280, 54)
		surface.SetDrawColor(accent)
		surface.DrawRect(-140, -54, 280, 3)

		if subText ~= "" then
			draw.SimpleText(label, fontTitle, 0, -36, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(subText, fontSub, 0, -15, subCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(label, fontTitle, 0, -26, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

