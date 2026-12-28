-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/devlog/client/cl_menu.lua
local CFG = Aeris.Devlog.Config

local FRAME_H = 752
local PAGE_Y = 62
local MEDIA_RATIO = 9 / 16
local TITLE_Y, TEXT_Y, LINE_H = 16, 56, 27
local PAGER_BOTTOM = 14
local LIST_PAD = 12
local ROW_H, ROW_GAP = 60, 6
local ROW_PAD, DOT_SIZE = 14, 12
local UV_MARGIN = 0.0005
local FADE_TIME = 0.2
local HOVER_SPEED = 12

local COLOR_ROW_HOVER = Color(255, 255, 255, 255 * 0.18)
local COLOR_ROW_DATE = Color(225, 240, 255)

local function drawSheet(tPage, mSheet, flStart, w, h)
	local iColumns, iRows = CFG.Columns, CFG.Rows
	if tPage.still then iColumns, iRows = 1, 1 end

	local iFrame = math.floor((RealTime() - flStart) * CFG.FramesPerSecond) % (iColumns * iRows)
	local iColumn, iRow = iFrame % iColumns, math.floor(iFrame / iColumns)
	surface.SetDrawColor(color_white)
	surface.SetMaterial(mSheet)
	surface.DrawTexturedRectUV(0, 0, w, h, iColumn / iColumns + UV_MARGIN, iRow / iRows + UV_MARGIN,
		(iColumn + 1) / iColumns - UV_MARGIN, (iRow + 1) / iRows - UV_MARGIN)
end

local function createPage(vFrame)
	local UI = Aeris.NPC.UI
	local RNDX = Argon.RNDX
	local iMediaH = RY(UI.MAIN_W * MEDIA_RATIO)
	local tPage, mSheet, tLines, flStart

	local vPage = vFrame:Add("DPanel")
	vPage:SetPos(RY(UI.MAIN_X), RY(PAGE_Y))
	vPage:SetSize(RY(UI.MAIN_W), vFrame:GetTall() - RY(PAGE_Y + PAGER_BOTTOM * 2 + UI.PAGE_BTN))
	vPage.Paint = function(_, w)
		RNDX.Draw(RY(18), 0, 0, w, iMediaH, UI.Colors.Surface)
		if mSheet:IsError() then
			draw.SimpleText("Image indisponible", Aeris:Font(22, "Medium"), w / 2, iMediaH / 2, UI.Colors.Soft,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			Argon:StencilMask(function()
				RNDX.Draw(RY(18), 0, 0, w, iMediaH, color_white)
			end, function()
				drawSheet(tPage, mSheet, flStart, w, iMediaH)
			end)
		end

		draw.SimpleText(tPage.title, Aeris:Font(30, "Bold"), 0, iMediaH + RY(TITLE_Y), UI.Colors.Text)
		draw.SimpleText(tPage.date, Aeris:Font(19, "SemiBold"), w, iMediaH + RY(TITLE_Y + 8), UI.Colors.Brand,
			TEXT_ALIGN_RIGHT)
		for iLine, sLine in ipairs(tLines) do
			draw.SimpleText(sLine, Aeris:Font(21, "Medium"), 0, iMediaH + RY(TEXT_Y + (iLine - 1) * LINE_H),
				UI.Colors.Soft)
		end
	end

	function vPage:Show(tNewPage)
		tPage = tNewPage
		mSheet = Argon:Material(CFG.Folder .. tPage.file)
		tLines = Aeris.Police.UI.Wrap(tPage.text, Aeris:Font(21, "Medium"), self:GetWide())
		flStart = RealTime()
		self:SetAlpha(0)
		self:AlphaTo(255, FADE_TIME)
	end

	return vPage
end

local function createRow(vList, iPage, tState)
	local UI = Aeris.NPC.UI
	local RNDX = Argon.RNDX
	local tPage = CFG.Pages[iPage]
	local flSelected, flHover = 0, 0

	local vRow = vList:Add("Aeris:Button")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, 0, RY(ROW_GAP))
	vRow:SetTall(RY(ROW_H))
	vRow:SetText("")
	vRow.ClickSound = "common_tab"
	vRow.Paint = function(self, w, h)
		local flDelta = math.min(1, FrameTime() * HOVER_SPEED)
		flSelected = Lerp(flDelta, flSelected, tState.page == iPage and 1 or 0)
		flHover = Lerp(flDelta, flHover, self:IsHovered() and 1 or 0)
		RNDX.Draw(RY(14), 0, 0, w, h, ColorAlpha(COLOR_ROW_HOVER, COLOR_ROW_HOVER.a * flHover))
		RNDX.Draw(RY(14), 0, 0, w, h, ColorAlpha(color_white, 255 * flSelected))

		local sFont = Aeris:Font(20, "Bold")
		draw.SimpleText(UI.Fit(tPage.title, sFont, w - RY(ROW_PAD * 2 + DOT_SIZE)), sFont, RY(ROW_PAD), h / 2 + RY(1),
			color_white:Lerp(UI.Colors.Brand, flSelected), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(tPage.date, Aeris:Font(16, "Medium"), RY(ROW_PAD), h / 2 + RY(3),
			COLOR_ROW_DATE:Lerp(UI.Colors.Soft, flSelected))

		if iPage > tState.iNew or tState.tViewed[iPage] then return end

		RNDX.DrawCircle(w - RY(ROW_PAD), h / 2, RY(DOT_SIZE + 4), color_white)
		RNDX.DrawCircle(w - RY(ROW_PAD), h / 2, RY(DOT_SIZE), UI.Colors.Danger)
	end
	vRow.DoClick = function()
		tState.page = iPage
		tState.RefreshGrid()
	end

	return vRow
end

local function createList(vFrame, tState)
	local UI = Aeris.NPC.UI
	local RNDX = Argon.RNDX

	local vSide = vFrame:Add("DPanel")
	vSide:SetPos(RY(UI.PADDING), 0)
	vSide:SetSize(RY(UI.SIDE_W), vFrame:GetTall() - RY(UI.PADDING))
	vSide.Paint = function(_, w, h)
		RNDX.DrawShadows(RY(20), 0, 0, w, h, Aeris.HUD.Colors.Shadow, RY(10), RY(24))
		UI.DrawSky(RY(20), 0, 0, w, h)
		RNDX.DrawOutlined(RY(20), 0, 0, w, h, color_white, RY(4))
	end

	local vList = Aeris.Police.UI.Scroll(vSide)
	vList:Dock(FILL)
	vList:DockMargin(RY(LIST_PAD), RY(LIST_PAD), RY(LIST_PAD), RY(LIST_PAD))
	vList.tRows = {}
	for iPage in ipairs(CFG.Pages) do
		vList.tRows[iPage] = createRow(vList, iPage, tState)
	end
	UI.SlideIn(vSide, vFrame, 0.05, -1, 0)

	return vList
end

function Aeris.Devlog:OpenMenu()
	if not Argon.RNDX then return end
	if Aeris.Epreuve.IsInTrial(LocalPlayer()) then
		notification.AddLegacy("Impossible pendant une épreuve ou un donjon.", NOTIFY_ERROR, 4)
		return
	end

	local UI = Aeris.NPC.UI
	local tState = {page = 1, perPage = 1, iNew = self:CountNew(), tViewed = {}}
	self:MarkSeen()

	local vFrame = UI.CreateFrame(self, FRAME_H, "Nouveautés")
	vFrame.Tick = function(frame)
		if not input.IsKeyDown(KEY_ESCAPE) then return end

		frame:Close()
		gui.HideGameUI()
		if IsValid(Aeris.Escape.vMainFrame) then Aeris.Escape.vMainFrame:Remove() end
	end

	local vList = createList(vFrame, tState)
	local vPage = createPage(vFrame)

	tState.CountItems = function()
		return #CFG.Pages
	end
	tState.RefreshGrid = function()
		tState.tViewed[tState.page] = true
		vPage:Show(CFG.Pages[tState.page])

		local vRow = vList.tRows[tState.page]
		vList:SetScrollTarget(vRow:GetY() + (vRow:GetTall() - vList:GetTall()) / 2)
	end
	vPage:Show(CFG.Pages[1])
	tState.tViewed[1] = true

	UI.CreatePagination(vFrame, tState, RY(UI.MAIN_X), vFrame:GetTall() - RY(PAGER_BOTTOM + UI.PAGE_BTN),
		RY(UI.MAIN_W))
end

