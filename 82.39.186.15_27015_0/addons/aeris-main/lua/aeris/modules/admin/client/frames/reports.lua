-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/frames/reports.lua
local BACK_SIZE = 34
local COUNT_Y, COUNT_H, COUNT_GAP = 44, 44, 6
local TALL = 94
local MAT_BACK = "aeris/phone/icons/back.png"

local function countReports()
	local iTaken, iTotal = 0, 0
	for _, tReport in pairs(Aeris.Admin.Tickets) do
		iTotal = iTotal + 1
		if tReport.taken then iTaken = iTaken + 1 end
	end

	return iTaken, iTotal - iTaken
end

local function paintCount(sText, x, w, cBack, cText)
	Aeris.Police.UI.Box(RY(12), x, RY(COUNT_Y), w, RY(COUNT_H), cBack)
	draw.SimpleText(sText, Aeris:Font(17, "Bold"), x + w / 2, RY(COUNT_Y + COUNT_H / 2), cText, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

function Aeris.Admin:CreateReportsList(vParent)
	vParent:Clear()
	vParent:SetTall(RY(TALL))

	local vContent = vParent:Add("DPanel")
	vContent:Dock(FILL)
	vContent.Paint = function(_, w)
		local tColors = Aeris.Police.UI.Colors
		local iTaken, iWaiting = countReports()
		local iCountW = (w - RY(COUNT_GAP)) / 2

		draw.SimpleText("Gestion des reports", Aeris:Font(18, "Bold"), RY(BACK_SIZE + 12), RY(BACK_SIZE / 2),
			Aeris.HUD.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		paintCount("Pris : " .. iTaken, 0, iCountW, tColors.greenSoft, tColors.green)
		paintCount("Non pris : " .. iWaiting, iCountW + RY(COUNT_GAP), iCountW, tColors.redSoft, tColors.red)
	end

	local vReturn = Aeris.Settings.UI.AddIconButton(vContent, MAT_BACK, RY(BACK_SIZE), RY(18))
	vReturn.DoClick = function()
		Aeris.Admin:CreateActionsList(vParent)
	end
end

