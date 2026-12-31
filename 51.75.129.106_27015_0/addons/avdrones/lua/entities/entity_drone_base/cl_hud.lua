-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_base/cl_hud.lua
-- Author: Vyn
-- Created: 2020-02-14 03:12
-- Modified: 2020-02-17 02:31

local police = "AVDrones.SmallSmallFont"
local nuit, bord, ivoire = Color(11,20,40,245), Color(34,48,77), Color(243,239,227)
local orLogo, vert, alerte = Color(198,163,94), Color(126,224,174), Color(255,145,151)

function ENT:DrawHud()
	local offsetX = AVDrones.Config.Hud.OffsetX
	local offsetY = AVDrones.Config.Hud.OffsetY
	surface.SetFont("AVDrones.SmallSmallFont")

	local hudData = self:GetHudData()
	local boxW = AVDrones.Config.Hud.Weight

	local currentY = offsetY

	-- Une valeur lisible même si le joueur ne distingue pas la couleur de la jauge.
	local function jauge(label, valeur, maximum, teinte)
		local part = math.Clamp(valeur / math.max(maximum, 1), 0, 1)
		draw.RoundedBox(8, offsetX, currentY, boxW, 40, nuit)
		draw.SimpleText(label, police, offsetX + 10, currentY + 14, ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(math.floor(part * 100 + 0.5) .. " %", police, offsetX + boxW - 10, currentY + 14,
			part <= 0.2 and alerte or ivoire, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.RoundedBox(3, offsetX + 10, currentY + 27, boxW - 20, 6, bord)
		if part > 0 then
			draw.RoundedBox(3, offsetX + 10, currentY + 27, math.max(2, (boxW - 20) * part), 6, part <= 0.2 and alerte or teinte)
		end
		currentY = currentY + 45
	end
	jauge(AVDrones.Lang.Health, self:Health(), self:GetMaxHealth(), vert)
	if AVDrones.Config.Energy.Enabled then
		jauge(AVDrones.Lang.Energy, self:GetEnergy(), self:GetMaxEnergy(), orLogo)
	end

	if hudData and table.Count(hudData) > 0 then

		local _, lineHeight = surface.GetTextSize(hudData[1][1])

		local boxH = (lineHeight + 10) * table.Count(hudData) + 10
		draw.RoundedBox(4, offsetX, currentY, boxW, boxH, nuit)
		
		for k, v in pairs(hudData) do
			local varText = v[1]..": "
			local valueText = v[2]
			local varTextW, varTextH = surface.GetTextSize(varText)
			local textW, textH = surface.GetTextSize(varText..valueText)

			surface.SetTextColor(155, 164, 185)

			surface.SetTextPos(offsetX + boxW / 2 - textW / 2, currentY + 10 + (lineHeight + 10) * (k - 1))
			surface.DrawText(varText)

			surface.SetTextColor(v[3] or ivoire)

			surface.SetTextPos(offsetX + boxW / 2 - textW / 2 + varTextW, currentY + 10 + (lineHeight + 10) * (k - 1))
			surface.DrawText(valueText)
		end
		currentY = currentY + boxH + 5
	end

	draw.RoundedBox(4, offsetX, currentY, boxW, 40, nuit)
	AVDrones.ShowSignal(offsetX + (boxW / 2), currentY + 40 / 2)

	currentY = currentY + 45

	draw.DrawText(AVDrones.Lang.PressHelpKey, "AVDrones.SmallSmallFont", offsetX + boxW / 2, currentY, ivoire, TEXT_ALIGN_CENTER)

	if LocalPlayer():KeyDown(IN_SPEED) then
        self:DrawHelp()
    end
end
