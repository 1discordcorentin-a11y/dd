-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/ticketrating.lua
local MAX_RATING = 5
local AUTO_CLOSE_DELAY = 60
local STAR_SIZE = 44
local STAR_GAP = 12
local PADDING = 30
local LIST_Y, STATS_W = 142, 360
local STAT_HEIGHT, REASON_Y = 62, 60
local STAR_PATH = "aeris/inventory_v2/star.png"

local tQueue = {}
local vRating, vRatings

local function paintRating(w, h, sSubtitle)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local Draw = Aeris.Inventory.Draw
	Draw.Shadow(RNDX, RY(20), 0, 0, w, h, Draw.Colors.shadowPanel, RY(6), RY(24))
	RNDX.Draw(RY(20), 0, 0, w, h, color_white)
	Draw.SectionHeader(RNDX, RY(PADDING), RY(PADDING), "Note ton ticket", sSubtitle)
end

local function drawStars(iCount, x, y, iSize, iGap, cEmpty)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	for i = 1, MAX_RATING do
		local cStar = i <= iCount and Aeris:Color(255, 196, 40) or cEmpty
		RNDX.DrawMaterial(0, x + (i - 1) * (iSize + iGap), y, iSize, iSize, cStar, Argon:Material(STAR_PATH))
	end
end

local openNext

local function answer(iTicket, iRating)
	net.Start("Aeris.Admin:RateTicket")
	net.WriteUInt(iTicket, 32)
	net.WriteUInt(iRating, 3)
	net.SendToServer()
	vRating:Remove()
end

local function createStars(iTicket)
	local iStep = RY(STAR_SIZE) + RY(STAR_GAP)
	local vStars = vRating:Add("DPanel")
	vStars:SetSize(iStep * MAX_RATING - RY(STAR_GAP), RY(STAR_SIZE))
	vStars:SetPos((vRating:GetWide() - vStars:GetWide()) / 2, RY(100))
	vStars.HoveredStar = 0
	vStars.Paint = function(self)
		drawStars(self.HoveredStar, 0, 0, RY(STAR_SIZE), RY(STAR_GAP), Aeris.Inventory.Draw.Colors.dashEmpty)
	end

	for i = 1, MAX_RATING do
		local vStar = vStars:Add("Aeris:Button")
		vStar:SetSize(iStep, RY(STAR_SIZE))
		vStar:SetPos((i - 1) * iStep, 0)
		vStar:SetText("")
		vStar.Paint = function() end
		vStar.Think = function(self)
			if self:IsHovered() then vStars.HoveredStar = i end
		end
		vStar.DoClick = function() answer(iTicket, i) end
	end
end

function openNext()
	if IsValid(vRating) or #tQueue == 0 then return end

	local tTicket = table.remove(tQueue, 1)
	local fCloseAt = RealTime() + AUTO_CLOSE_DELAY

	vRating = vgui.Create("Aeris:Frame")
	vRating:SetSize(RY(420), RY(230))
	vRating:SetPos((ScrW() - vRating:GetWide()) / 2, ScrH() - vRating:GetTall() - RY(120))
	vRating:MakePopup()
	vRating:SetKeyboardInputEnabled(false)
	vRating.Paint = function(_, w, h) paintRating(w, h, "Traité par " .. tTicket.staff) end
	vRating.OnRemove = function() timer.Simple(0, openNext) end

	local fnThink = vRating.Think
	vRating.Think = function(self)
		if RealTime() > fCloseAt then return self:Remove() end

		fnThink(self)
	end

	createStars(tTicket.id)

	local vSkip = vRating:Add("Aeris:Button")
	vSkip:SetSize(vRating:GetWide() - RY(PADDING) * 2, RY(36))
	vSkip:SetPos(RY(PADDING), RY(164))
	vSkip:SetText("")
	vSkip.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		local tColors = Aeris.Inventory.Draw.Colors
		RNDX.Draw(RY(10), 0, 0, w, h, self:IsHovered() and tColors.track or tColors.soft)
		draw.SimpleText("Passer", Aeris:Font(18, "Bold"), w / 2, h / 2, tColors.navy, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end
	vSkip.DoClick = function() answer(tTicket.id, 0) end
end

net.Receive("Aeris.Admin:RateTicket", function()
	tQueue[#tQueue + 1] = {id = net.ReadUInt(32), staff = net.ReadString()}
	openNext()
end)

local function createList(x, w)
	local UI = Aeris.Settings.UI
	local vScroll = UI.AddScroll(vRatings)
	vScroll:SetPos(x, RY(LIST_Y))
	vScroll:SetSize(w + UI.ScrollSpace(), vRatings:GetTall() - RY(LIST_Y + PADDING))

	return vScroll
end

local function addRow(vScroll, iHeight, fnPaint)
	local vRow = vScroll:Add("DPanel")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, 0, RY(8))
	vRow:SetTall(iHeight)
	vRow.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(14), 0, 0, w, h, Aeris.Settings.UI.Colors.Card)
		fnPaint(w, h)
	end
end

local function addStat(vScroll, tStat)
	local COLORS = Aeris.Settings.UI.Colors
	local sAverage = string.format("%.2f / 5", tStat.average)
	addRow(vScroll, RY(STAT_HEIGHT), function(w, h)
		local sFont = Aeris:Font(18, "Bold")
		draw.SimpleText(Aeris.Police.UI.Fit(tStat.name, sFont, w - RY(130)), sFont, RY(16), h / 2, COLORS.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(sAverage, sFont, w - RY(16), h / 2 - RY(10), COLORS.AccentDark, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_CENTER)
		draw.SimpleText(tStat.total .. (tStat.total > 1 and " notes" or " note"), Aeris:Font(15, "Medium"),
			w - RY(16), h / 2 + RY(12), COLORS.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end)
end

local function addRating(vScroll, tRow, iWidth)
	local COLORS = Aeris.Settings.UI.Colors
	local sFont, sReasonFont = Aeris:Font(18, "Bold"), Aeris:Font(16, "Medium")
	local sHeader = tRow.player .. " pour " .. tRow.staff
	local sReason = DarkRP.textWrap(tRow.reason, sReasonFont, iWidth - RY(32))
	local _, iBreaks = sReason:gsub("\n", "")
	local sDate = os.date("%d/%m/%Y %H:%M", tRow.time)
	local iHeight = RY(REASON_Y + 12) + (iBreaks + 1) * draw.GetFontHeight(sReasonFont)

	addRow(vScroll, iHeight, function(w)
		draw.SimpleText(Aeris.Police.UI.Fit(sHeader, sFont, w - RY(170)), sFont, RY(16), RY(12), COLORS.Text)
		draw.SimpleText(sDate, Aeris:Font(14, "Medium"), RY(16), RY(36), COLORS.Muted)
		draw.DrawText(sReason, sReasonFont, RY(16), RY(REASON_Y), COLORS.Text)
		drawStars(tRow.rating, w - RY(136), RY(14), RY(20), RY(5), COLORS.Track)
	end)
end

local function openRatings(tStats, tRows)
	if IsValid(vRatings) then vRatings:Remove() end

	local UI = Aeris.Settings.UI
	local COLORS = UI.Colors
	local iListX = PADDING + STATS_W + 30
	vRatings = UI.CreateFrame(RY(1100), RY(720))
	vRatings:Center()

	local fnPaint = vRatings.Paint
	vRatings.Paint = function(self, w, h)
		fnPaint(self, w, h)
		draw.SimpleText("Notes des tickets", Aeris:Font(30, "Bold"), RY(PADDING), RY(26), COLORS.Text)
		draw.SimpleText("Moyenne par staff, puis les " .. #tRows .. " dernières notes.", Aeris:Font(17, "Medium"),
			RY(PADDING), RY(59), COLORS.Muted)
		draw.SimpleText("MOYENNE PAR STAFF", Aeris:Font(16, "Bold"), RY(PADDING + 4), RY(110), COLORS.Muted)
		draw.SimpleText("DERNIÈRES NOTES", Aeris:Font(16, "Bold"), RY(iListX + 4), RY(110), COLORS.Muted)
		if #tRows > 0 then return end

		draw.SimpleText("Aucune note pour l'instant", Aeris:Font(18, "Medium"), RY(iListX + 4), RY(LIST_Y + 10),
			COLORS.Muted)
	end

	local vStats = createList(RY(PADDING), RY(STATS_W))
	for _, tStat in ipairs(tStats) do
		addStat(vStats, tStat)
	end

	local iListW = vRatings:GetWide() - RY(iListX + PADDING)
	local vList = createList(RY(iListX), iListW)
	for _, tRow in ipairs(tRows) do
		addRating(vList, tRow, iListW)
	end
end

net.Receive("Aeris.Admin:TicketRatings", function()
	local tStats, tRows = {}, {}
	for i = 1, net.ReadUInt(8) do
		tStats[i] = {name = net.ReadString(), total = net.ReadUInt(16), average = net.ReadFloat()}
	end
	for i = 1, net.ReadUInt(8) do
		tRows[i] = {
			time = net.ReadUInt(32),
			staff = net.ReadString(),
			player = net.ReadString(),
			reason = net.ReadString():gsub("%s+", " "),
			rating = net.ReadUInt(3)
		}
	end

	openRatings(tStats, tRows)
end)

