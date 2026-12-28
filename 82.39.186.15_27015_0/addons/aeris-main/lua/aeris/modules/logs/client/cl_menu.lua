-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/logs/client/cl_menu.lua
Aeris.Logs = Aeris.Logs or {}

local FONT_OFFSET = 4

local CONTENT_W = 1600
local CONTENT_H = 960
local BAR_H = 76
local PANEL_Y = 100
local PANEL_H = 860
local PANEL_PAD = 28
local PANEL_RADIUS = 30
local CATEGORIES_W = 360
local LOGS_X = 384
local LOGS_W = 1216
local TITLE_H = 70
local CATEGORY_H = 48
local ROW_GAP = 8
local ROW_HEADER_H = 38
local ROW_LINE_H = 24
local ROW_PAD = 14
local FILTER_H = 52
local SEARCH_W = 440
local PLAYER_W = 320
local CHIP_W = 78
local CHIP_GAP = 8
local MORE_H = 48
local CLOSE_SIZE = 56
local BADGE_H = 26
local MAX_BODY_LINES = 6
local SEARCH_DELAY = 0.5
local HOVER_SPEED = 10
local REQUEST_ID_BITS = 16
local SEND_COOLDOWN = 0.3

local PERIODS = {
	{label = "1 h", seconds = 3600},
	{label = "24 h", seconds = 86400},
	{label = "7 j", seconds = 604800},
	{label = "30 j", seconds = 2592000},
	{label = "Tout", seconds = 0},
}

local MAT_CLOSE = Material("aeris/close_icon.png", "smooth")
local MAT_GRADIENT_UP = Material("vgui/gradient-u")

local cWhite = Aeris:Color(255, 255, 255)
local cSurface = Aeris:Color(231, 242, 253)
local cInk = Aeris:Color(11, 34, 82)
local cText = Aeris:Color(24, 40, 59)
local cMuted = Aeris:Color(124, 146, 173)
local cBrand = Aeris:Color(28, 123, 236)
local cBrandLight = Aeris:Color(92, 177, 253)
local cSkyTop = Aeris:Color(91, 187, 246)
local cSkyBottom = Aeris:Color(25, 128, 244)
local cLow = Aeris:Color(229, 72, 77)
local cMid = Aeris:Color(242, 176, 30)
local cBorderField = Aeris:Color(223, 223, 223)
local cShadow = Aeris:Color(0, 0, 0, 255 * 0.2)

local LEVEL_COLORS = {
	info = cBrand,
	warn = cMid,
	error = cLow,
	critical = cLow,
}

local SEARCH_TIMER = "aeris/logs/search-debounce"
local SEND_TIMER = "aeris/logs/send-throttle"

local State = {
	categories = {},
	labels = {},
	category = "",
	search = "",
	player = "",
	period = 86400,
	rows = {},
	hasMore = false,
	loading = false,
	requestId = 0,
	nextSend = 0,
}

local vFrame

local function Font(iSize, sWeight)
	return Aeris:Font(iSize + FONT_OFFSET, sWeight)
end

local function TextWidth(sText, sFont)
	surface.SetFont(sFont)

	return (surface.GetTextSize(sText))
end

local function Ellipsis(sText, sFont, iMaxW)
	if TextWidth(sText, sFont) <= iMaxW then return sText end

	local iLength = utf8.len(sText) or #sText

	while iLength > 1 do
		iLength = iLength - 1
		local sShort = utf8.sub and utf8.sub(sText, 1, iLength) or string.sub(sText, 1, iLength)
		if TextWidth(sShort .. "…", sFont) <= iMaxW then return sShort .. "…" end
	end

	return "…"
end

local function Approach(flValue, bTarget)
	return Lerp(math.min(1, FrameTime() * HOVER_SPEED), flValue or 0, bTarget and 1 or 0)
end

local function DrawCard(r, x, y, w, h, cColor)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	RNDX.DrawShadows(r, x, y, w, h, cShadow, RY(10), RY(20))
	RNDX.Draw(r, x, y, w, h, cColor)
end

local function DrawPanelTitle(sTitle, sSubtitle)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local x = RY(PANEL_PAD)
	local y = RY(PANEL_PAD)

	RNDX.Draw(RY(3), x, y + RY(4), RY(6), RY(40), cBrand)
	draw.SimpleText(sTitle, Font(34, "ExtraBold"), x + RY(20), y - RY(4), cInk)
	draw.SimpleText(sSubtitle, Font(16, "SemiBold"), x + RY(20), y + RY(38), cMuted)
end

local function CreateScroll(vParent)
	local RNDX = Argon.RNDX

	local vScroll = vParent:Add("DScrollPanel")
	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(4))
	vBar:SetHideButtons(true)
	vBar.Paint = nil
	vBar.btnGrip.Paint = function(_, w, h)
		if RNDX then RNDX.Draw(RY(2), 0, 0, w, h, cBorderField) end
	end
	Aeris.SetupSmoothScroll(vScroll, vBar)

	return vScroll
end

local function SplitLines(sBody)
	local tLines = string.Explode("\n", sBody)
	if #tLines <= MAX_BODY_LINES then return tLines end

	local tShort = {}

	for i = 1, MAX_BODY_LINES - 1 do
		tShort[i] = tLines[i]
	end
	tShort[MAX_BODY_LINES] = "…"

	return tShort
end

local function SendQuery(iOffset)
	local flWait = State.nextSend - RealTime()

	if flWait > 0 then
		timer.Create(SEND_TIMER, flWait, 1, function()
			SendQuery(iOffset)
		end)

		return
	end

	State.nextSend = RealTime() + SEND_COOLDOWN

	net.Start("Aeris.Logs:Query")
	net.WriteUInt(State.requestId, REQUEST_ID_BITS)
	net.WriteString(State.category)
	net.WriteString(State.search)
	net.WriteString(State.player)
	net.WriteUInt(State.period, 32)
	net.WriteUInt(iOffset, 32)
	net.SendToServer()
end

local function RequestLogs(bAppend)
	State.loading = true
	State.requestId = (State.requestId + 1) % 2 ^ REQUEST_ID_BITS
	if not bAppend then State.rows = {} end

	SendQuery(bAppend and #State.rows or 0)

	if IsValid(vFrame) then vFrame:Refresh() end
end

local function RequestLogsDebounced()
	timer.Create(SEARCH_TIMER, SEARCH_DELAY, 1, function()
		RequestLogs(false)
	end)
end

local function CreateCategoryButton(vList, sId, sLabel)
	local RNDX = Argon.RNDX

	local vButton = vList:Add("Aeris:Button")
	vButton:Dock(TOP)
	vButton:DockMargin(0, 0, RY(8), RY(ROW_GAP))
	vButton:SetTall(RY(CATEGORY_H))
	vButton:SetText("")
	vButton.Paint = function(self, w, h)
		if not RNDX then return end

		local bSelected = State.category == sId
		self.flHover = Approach(self.flHover, self:IsHovered())

		RNDX.Draw(RY(14), 0, 0, w, h, bSelected and cBrand or cSurface)
		if not bSelected and self.flHover > 0.01 then
			RNDX.DrawOutlined(RY(14), 0, 0, w, h, ColorAlpha(cBrandLight, 255 * self.flHover), RY(2))
		end

		local sFont = Font(16, "Bold")
		draw.SimpleText(Ellipsis(sLabel, sFont, w - RY(32)), sFont, RY(16), h / 2, bSelected and cWhite or cText,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	vButton.DoClick = function()
		State.category = sId
		RequestLogs(false)
	end
end

local function CreateCategoriesPanel(vParent)
	local vPanel = vParent:Add("DPanel")
	vPanel:SetPos(0, RY(PANEL_Y))
	vPanel:SetSize(RY(CATEGORIES_W), RY(PANEL_H))
	vPanel.Paint = function(_, w, h)
		DrawCard(RY(PANEL_RADIUS), 0, 0, w, h, cWhite)
		DrawPanelTitle("CATÉGORIES", "Filtrer par type d'action")
	end

	local iListY = RY(PANEL_PAD + TITLE_H)
	local vList = CreateScroll(vPanel)
	vList:SetPos(RY(PANEL_PAD), iListY)
	vList:SetSize(RY(CATEGORIES_W - PANEL_PAD * 2) + RY(8), RY(PANEL_H) - iListY - RY(PANEL_PAD))

	CreateCategoryButton(vList, "", "Toutes les catégories")

	for _, tCategory in ipairs(State.categories) do
		CreateCategoryButton(vList, tCategory.id, tCategory.label)
	end
end

local function CreateTextEntry(vParent, x, w, sPlaceholder, fnChange)
	local RNDX = Argon.RNDX

	local vBox = vParent:Add("DPanel")
	vBox:SetPos(x, RY(PANEL_PAD + TITLE_H))
	vBox:SetSize(w, RY(FILTER_H))

	local vEntry = vBox:Add("DTextEntry")
	vEntry:Dock(FILL)
	vEntry:DockMargin(RY(20), 0, RY(20), 0)
	vEntry:SetFont(Font(16, "Medium"))
	vEntry:SetUpdateOnType(true)
	vEntry.Paint = function(self, _, h)
		if self:GetText() == "" then
			draw.SimpleText(sPlaceholder, self:GetFont(), RY(3), h / 2, cMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(cText, cBrand, cText)
	end
	vEntry.OnValueChange = function(self)
		fnChange(string.Trim(self:GetText()))
	end

	vBox.Paint = function(_, bw, bh)
		if not RNDX then return end

		RNDX.Draw(bh / 2, 0, 0, bw, bh, cSurface)
		if vEntry:HasFocus() then RNDX.DrawOutlined(bh / 2, 0, 0, bw, bh, cBrand, RY(2)) end
	end
end

local function CreatePeriodChip(vParent, x, tPeriod)
	local RNDX = Argon.RNDX

	local vChip = vParent:Add("Aeris:Button")
	vChip:SetPos(x, RY(PANEL_PAD + TITLE_H))
	vChip:SetSize(RY(CHIP_W), RY(FILTER_H))
	vChip:SetText("")
	vChip.Paint = function(_, w, h)
		if not RNDX then return end

		local bSelected = State.period == tPeriod.seconds
		RNDX.Draw(h / 2, 0, 0, w, h, bSelected and cBrand or cSurface)
		draw.SimpleText(tPeriod.label, Font(15, "Bold"), w / 2, h / 2, bSelected and cWhite or cText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vChip.DoClick = function()
		State.period = tPeriod.seconds
		RequestLogs(false)
	end
end

local function CreateLogRow(vList, tRow)
	local RNDX = Argon.RNDX

	local tLines = SplitLines(tRow.body)
	local sCategory = State.labels[tRow.category] or tRow.category
	local sDate = os.date("%d/%m/%Y %H:%M:%S", tRow.time)
	local cLevel = LEVEL_COLORS[tRow.level] or cBrand

	local vRow = vList:Add("Aeris:Button")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, RY(8), RY(ROW_GAP))
	vRow:SetTall(RY(ROW_HEADER_H + ROW_PAD * 2) + #tLines * RY(ROW_LINE_H))
	vRow:SetText("")
	vRow:SetTooltip("Clic droit : copier\n\n" .. tRow.body)
	vRow.ClickSound = false
	vRow.Paint = function(self, w, h)
		if not RNDX then return end

		self.flHover = Approach(self.flHover, self:IsHovered())

		RNDX.Draw(RY(14), 0, 0, w, h, cSurface)
		RNDX.Draw(RY(3), RY(8), RY(10), RY(5), h - RY(20), cLevel)
		if self.flHover > 0.01 then
			RNDX.DrawOutlined(RY(14), 0, 0, w, h, ColorAlpha(cBrandLight, 255 * self.flHover), RY(2))
		end

		local x = RY(ROW_PAD + 12)
		local y = RY(ROW_PAD)
		local sBadgeFont = Font(13, "Bold")
		local iBadgeW = TextWidth(sCategory, sBadgeFont) + RY(20)

		draw.SimpleText(sDate, Font(14, "SemiBold"), w - RY(ROW_PAD), y + RY(BADGE_H) / 2, cMuted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		RNDX.Draw(RY(BADGE_H) / 2, x, y, iBadgeW, RY(BADGE_H), cWhite)
		draw.SimpleText(sCategory, sBadgeFont, x + iBadgeW / 2, y + RY(BADGE_H) / 2, cBrand, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		draw.SimpleText(tRow.title, Font(18, "Bold"), x + iBadgeW + RY(12), y + RY(BADGE_H) / 2, cInk,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local sFont = Font(15, "Medium")
		local iMaxW = w - x - RY(ROW_PAD)
		local iLineY = y + RY(ROW_HEADER_H)

		for i, sLine in ipairs(tLines) do
			draw.SimpleText(Ellipsis(sLine, sFont, iMaxW), sFont, x, iLineY + (i - 1) * RY(ROW_LINE_H), cText)
		end
	end
	vRow.DoRightClick = function()
		SetClipboardText(string.format("[%s] %s · %s\n%s", sDate, sCategory, tRow.title, tRow.body))
		surface.PlaySound("buttons/button14.wav")
	end
end

local function CreateMoreButton(vList)
	local RNDX = Argon.RNDX

	local vMore = vList:Add("Aeris:Button")
	vMore:Dock(TOP)
	vMore:DockMargin(0, RY(4), RY(8), RY(ROW_GAP))
	vMore:SetTall(RY(MORE_H))
	vMore:SetText("")
	vMore.Paint = function(_, w, h)
		if not RNDX then return end

		RNDX.Draw(h / 2, 0, 0, w, h, cBrand)
		draw.SimpleText(State.loading and "Chargement…" or "Charger plus", Font(16, "Bold"), w / 2, h / 2, cWhite,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vMore.DoClick = function()
		if State.loading then return end

		RequestLogs(true)
	end
end

local function GetEmptyText()
	if State.loading then return "Chargement…" end

	return "Aucun log pour ces filtres."
end

local function CreateLogsPanel(vParent)
	local vPanel = vParent:Add("DPanel")
	vPanel:SetPos(RY(LOGS_X), RY(PANEL_Y))
	vPanel:SetSize(RY(LOGS_W), RY(PANEL_H))
	vPanel.Paint = function(_, w, h)
		DrawCard(RY(PANEL_RADIUS), 0, 0, w, h, cWhite)
		DrawPanelTitle("JOURNAL", "Survol : détail complet · Clic droit : copier")

		local iCount = #State.rows
		draw.SimpleText(iCount .. " entrée" .. (iCount > 1 and "s" or "") .. " affichée" .. (iCount > 1 and "s" or ""),
			Font(14, "SemiBold"), w - RY(PANEL_PAD), RY(PANEL_PAD + 10), cMuted, TEXT_ALIGN_RIGHT)

		if iCount > 0 then return end

		draw.SimpleText(GetEmptyText(), Font(18, "SemiBold"), w / 2, h / 2, cMuted, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end

	local iFilterX = RY(PANEL_PAD)
	CreateTextEntry(vPanel, iFilterX, RY(SEARCH_W), "Rechercher (texte, objet, commande)…", function(sText)
		State.search = sText
		RequestLogsDebounced()
	end)

	iFilterX = iFilterX + RY(SEARCH_W + CHIP_GAP * 2)
	CreateTextEntry(vPanel, iFilterX, RY(PLAYER_W), "Joueur (nom ou SteamID)…", function(sText)
		State.player = sText
		RequestLogsDebounced()
	end)

	iFilterX = iFilterX + RY(PLAYER_W + CHIP_GAP * 2)
	for i, tPeriod in ipairs(PERIODS) do
		CreatePeriodChip(vPanel, iFilterX + (i - 1) * RY(CHIP_W + CHIP_GAP), tPeriod)
	end

	local iListY = RY(PANEL_PAD + TITLE_H + FILTER_H + 20)
	local vList = CreateScroll(vPanel)
	vList:SetPos(RY(PANEL_PAD), iListY)
	vList:SetSize(RY(LOGS_W - PANEL_PAD * 2) + RY(8), RY(PANEL_H) - iListY - RY(PANEL_PAD))

	function vPanel:Refresh()
		vList:Clear()

		for _, tRow in ipairs(State.rows) do
			CreateLogRow(vList, tRow)
		end

		if State.hasMore then CreateMoreButton(vList) end
	end

	return vPanel
end

local function CreateTopBar(vParent)
	local RNDX = Argon.RNDX

	local vTitle = vParent:Add("DPanel")
	vTitle:SetPos(0, 0)
	vTitle:SetSize(RY(520), RY(BAR_H))
	vTitle.Paint = function(_, w, h)
		DrawCard(h / 2, 0, 0, w, h, cWhite)
		if RNDX then RNDX.DrawCircle(RY(42), h / 2, RY(44), cBrand) end
		draw.SimpleText("≡", Font(22, "ExtraBold"), RY(42), h / 2, cWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Logs serveur", Font(22, "Bold"), RY(76), h / 2 + RY(2), cInk, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM)
		draw.SimpleText("Panel staff · !logs", Font(14, "SemiBold"), RY(76), h / 2 + RY(2), cMuted)
	end

	local vClose = vParent:Add("Aeris:Button")
	vClose:SetText("")
	vClose:SetSize(RY(CLOSE_SIZE), RY(CLOSE_SIZE))
	vClose:SetPos(RY(CONTENT_W - CLOSE_SIZE), RY(BAR_H - CLOSE_SIZE) / 2)
	vClose.ClickSound = false
	vClose.Paint = function(_, w, h)
		DrawCard(RY(12), 0, 0, w, h, cWhite)
		if RNDX then RNDX.DrawMaterial(0, w / 2 - RY(9), h / 2 - RY(9), RY(18), RY(18), cInk, MAT_CLOSE) end
	end
	vClose.DoClick = function()
		if IsValid(vFrame) then vFrame:Remove() end
	end
end

local function CreateFrame()
	if IsValid(vFrame) then vFrame:Remove() end

	vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:MakePopup()
	vFrame.Paint = function(_, w, h)
		surface.SetDrawColor(cSkyBottom)
		surface.DrawRect(0, 0, w, h)
		surface.SetMaterial(MAT_GRADIENT_UP)
		surface.SetDrawColor(cSkyTop)
		surface.DrawTexturedRect(0, 0, w, h)
	end
	vFrame.OnRemove = function()
		timer.Remove(SEARCH_TIMER)
		timer.Remove(SEND_TIMER)
	end

	local vContent = vFrame:Add("DPanel")
	vContent:SetSize(RY(CONTENT_W), RY(CONTENT_H))
	vContent:Center()
	vContent:SetPaintBackground(false)

	CreateTopBar(vContent)
	CreateCategoriesPanel(vContent)
	local vLogs = CreateLogsPanel(vContent)

	function vFrame:Refresh()
		vLogs:Refresh()
	end
end

local function ReadRows()
	local tRows = {}
	local iCount = net.ReadUInt(8)

	for i = 1, iCount do
		tRows[i] = {
			time = net.ReadUInt(32),
			category = net.ReadString(),
			level = net.ReadString(),
			title = net.ReadString(),
			body = net.ReadString(),
		}
	end

	return tRows
end

function Aeris.Logs:OpenMenu()
	net.Start("Aeris.Logs:Open")
	net.SendToServer()
end

concommand.Add("aeris_logs", function()
	Aeris.Logs:OpenMenu()
end)

net.Receive("Aeris.Logs:Open", function()
	State.categories = {}
	State.labels = {}

	local iCount = net.ReadUInt(8)

	for i = 1, iCount do
		local sId = net.ReadString()
		local sLabel = net.ReadString()

		State.categories[i] = {id = sId, label = sLabel}
		State.labels[sId] = sLabel
	end

	State.search = ""
	State.player = ""

	CreateFrame()
	RequestLogs(false)
end)

net.Receive("Aeris.Logs:Query", function()
	local iRequestId = net.ReadUInt(REQUEST_ID_BITS)
	if iRequestId ~= State.requestId then return end

	net.ReadUInt(32)
	State.hasMore = net.ReadBool()
	State.loading = false

	for _, tRow in ipairs(ReadRows()) do
		State.rows[#State.rows + 1] = tRow
	end

	if IsValid(vFrame) then vFrame:Refresh() end
end)

