-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/warn/client/cl_interface.lua
local FONT_OFFSET = 4

local CONTENT_W = 1824
local CONTENT_H = 1012
local BAR_H = 76
local PANEL_Y = 104
local PANEL_H = 908
local PANEL_PAD = 32
local PANEL_RADIUS = 35
local PANEL_TITLE_H = 100
local PLAYERS_X = 0
local PLAYERS_W = 520
local HISTORY_X = 548
local HISTORY_W = 796
local WARN_X = 1372
local WARN_W = 452
local ROW_H = 60
local WARN_ROW_H = 72
local ROW_GAP = 8
local SEARCH_H = 62
local STAT_H = 74
local BUTTON_H = 52
local CLOSE_SIZE = 56
local AVATAR_SIZE = 44
local DELETE_SIZE = 40
local CHIP_H = 34
local REASON_H = 128
local POPUP_W = 640
local POPUP_H = 520
local HOVER_SPEED = 10
local SECONDS_PER_DAY = 86400

local MAT_CLOSE = Material("aeris/close_icon.png", "smooth")
local MAT_GRADIENT_UP = Material("vgui/gradient-u")

local cWhite = Aeris:Color(255, 255, 255)
local cSurface = Aeris:Color(231, 242, 253)
local cInk = Aeris:Color(11, 34, 82)
local cText = Aeris:Color(24, 40, 59)
local cSoft = Aeris:Color(74, 101, 133)
local cMuted = Aeris:Color(124, 146, 173)
local cBrand = Aeris:Color(28, 123, 236)
local cBrandStrong = Aeris:Color(36, 103, 249)
local cBrandLight = Aeris:Color(92, 177, 253)
local cCyan = Aeris:Color(0, 192, 232)
local cTitleBlue = Aeris:Color(46, 157, 239)
local cSkyTop = Aeris:Color(91, 187, 246)
local cSkyBottom = Aeris:Color(25, 128, 244)
local cLow = Aeris:Color(229, 72, 77)
local cMid = Aeris:Color(242, 176, 30)
local cMidSoft = Aeris:Color(242, 176, 30, 255 * 0.14)
local cBorderField = Aeris:Color(223, 223, 223)
local cBorderSoft = Aeris:Color(0, 0, 0, 255 * 0.1)
local cShadow = Aeris:Color(0, 0, 0, 255 * 0.2)

local Config = Aeris.Warn.Config

local State = {
	players = {},
	target = nil,
	history = nil
}

local vFrame
local vPopup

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

local function FormatDate(iTime)
	return os.date("%d/%m/%Y à %H:%M", iTime)
end

local function ParseSteamID(sText)
	sText = string.Trim(sText)
	if string.match(sText, "^7656119%d+$") and #sText == 17 then return sText end
	if string.match(string.upper(sText), "^STEAM_%d:%d:%d+$") then return util.SteamIDTo64(string.upper(sText)) end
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

local function DrawPanelTitle(w, sTitle, sSubtitle)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local x = RY(PANEL_PAD)
	local y = RY(PANEL_PAD)

	RNDX.Draw(RY(3), x, y + RY(4), RY(6), RY(48), cBrand)
	draw.SimpleText(sTitle, Font(44, "ExtraBold"), x + RY(20), y - RY(4), cInk)
	draw.SimpleText(Ellipsis(sSubtitle, Font(18, "SemiBold"), w - RY(PANEL_PAD * 2 + 20)),
		Font(18, "SemiBold"), x + RY(20), y + RY(46), cTitleBlue)
end

local function SendNet(sName, fnWrite)
	net.Start(sName)
	if fnWrite then fnWrite() end
	net.SendToServer()
end

local function RequestHistory(sSteamID, sName)
	State.target = {steamid = sSteamID, name = sName or ""}
	State.history = nil

	SendNet("Aeris.Warn:History", function()
		net.WriteString(sSteamID)
	end)

	if IsValid(vFrame) then vFrame:Refresh() end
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

local function CreatePlayerRow(vList, tRow)
	local RNDX = Argon.RNDX

	local vRow = vList:Add("Aeris:Button")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, RY(8), RY(ROW_GAP))
	vRow:SetTall(RY(ROW_H))
	vRow:SetText("")

	local sSteamID = util.SteamIDFrom64(tRow.steamid)
	local sInitial = utf8.sub and utf8.sub(tRow.name, 1, 1) or string.sub(tRow.name, 1, 1)
	local sBadge = tRow.count == nil and "Hors ligne"
		or tRow.count == 0 and "Aucun"
		or tRow.count .. (tRow.count > 1 and " warns" or " warn")

	vRow.Paint = function(self, w, h)
		if not RNDX then return end

		local bSelected = State.target and State.target.steamid == tRow.steamid
		self.flHover = Approach(self.flHover, self:IsHovered())

		RNDX.Draw(RY(16), 0, 0, w, h, bSelected and cWhite or cSurface)
		if bSelected then
			RNDX.DrawOutlined(RY(16), 0, 0, w, h, cBrand, RY(2))
		elseif self.flHover > 0.01 then
			RNDX.DrawOutlined(RY(16), 0, 0, w, h, ColorAlpha(cBrandLight, 255 * self.flHover), RY(2))
		end

		local iAvatarX = RY(16) + RY(AVATAR_SIZE) / 2
		RNDX.DrawCircle(iAvatarX, h / 2, RY(AVATAR_SIZE), cBrandLight)
		draw.SimpleText(string.upper(sInitial), Font(18, "Bold"), iAvatarX, h / 2, cWhite,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local sFont = Font(13, "Bold")
		local iBadgeW = TextWidth(sBadge, sFont) + RY(20)
		local iBadgeH = RY(24)
		local iBadgeX = w - RY(16) - iBadgeW
		local bWarned = (tRow.count or 0) > 0
		RNDX.Draw(iBadgeH / 2, iBadgeX, h / 2 - iBadgeH / 2, iBadgeW, iBadgeH,
			bWarned and cLow or (bSelected and cSurface or cWhite))
		draw.SimpleText(sBadge, sFont, iBadgeX + iBadgeW / 2, h / 2, bWarned and cWhite or cMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local iTextX = RY(16 + AVATAR_SIZE + 12)
		local iTextW = iBadgeX - iTextX - RY(8)
		draw.SimpleText(Ellipsis(tRow.name, Font(16, "Bold"), iTextW), Font(16, "Bold"), iTextX, h / 2 - RY(2),
			cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(sSteamID, Font(12, "Medium"), iTextX, h / 2 + RY(2), cMuted)
	end
	vRow.DoClick = function()
		RequestHistory(tRow.steamid, tRow.name)
	end
end

local function GetPlayerRows(sFilter)
	local tRows = {}
	local bTargetListed = false
	sFilter = string.lower(string.Trim(sFilter or ""))

	for _, tPlayer in ipairs(State.players) do
		local pPlayer = tPlayer.player
		if not IsValid(pPlayer) then continue end

		local tRow = {steamid = pPlayer:SteamID64(), name = pPlayer:Nick(), count = tPlayer.count}
		local sHaystack = string.lower(tRow.name .. " " .. pPlayer:SteamID() .. " " .. tRow.steamid)
		if State.target and State.target.steamid == tRow.steamid then bTargetListed = true end
		if sFilter ~= "" and not string.find(sHaystack, sFilter, 1, true) then continue end

		tRows[#tRows + 1] = tRow
	end

	table.sort(tRows, function(a, b)
		return string.lower(a.name) < string.lower(b.name)
	end)

	if State.target and not bTargetListed then
		local sName = State.target.name ~= "" and State.target.name or util.SteamIDFrom64(State.target.steamid)
		table.insert(tRows, 1, {steamid = State.target.steamid, name = sName})
	end

	return tRows
end

local function CreatePlayersPanel(vParent)
	local RNDX = Argon.RNDX

	local vPanel = vParent:Add("DPanel")
	vPanel:SetPos(RY(PLAYERS_X), RY(PANEL_Y))
	vPanel:SetSize(RY(PLAYERS_W), RY(PANEL_H))
	vPanel.Paint = function(_, w, h)
		DrawCard(RY(PANEL_RADIUS), 0, 0, w, h, cWhite)
		DrawPanelTitle(w, "JOUEURS", "En ligne, ou hors ligne par SteamID (Entrée)")

		local iCount = #State.players
		draw.SimpleText(iCount .. " joueur" .. (iCount > 1 and "s" or "") .. " en ligne", Font(14, "SemiBold"),
			RY(PANEL_PAD), h - RY(PANEL_PAD), cMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	local vSearchBox = vPanel:Add("DPanel")
	vSearchBox:SetPos(RY(PANEL_PAD), RY(PANEL_PAD + PANEL_TITLE_H))
	vSearchBox:SetSize(RY(PLAYERS_W - PANEL_PAD * 2), RY(SEARCH_H))

	local vSearch = vSearchBox:Add("DTextEntry")
	vSearch:Dock(FILL)
	vSearch:DockMargin(RY(22), 0, RY(22), 0)
	vSearch:SetFont(Font(18, "Medium"))
	vSearch.Paint = function(self, w, h)
		if self:GetText() == "" then
			draw.SimpleText("Nom ou SteamID...", self:GetFont(), RY(3), h / 2, cMuted, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(cText, cBrand, cText)
	end

	vSearchBox.Paint = function(_, w, h)
		if not RNDX then return end

		RNDX.Draw(h / 2, 0, 0, w, h, cSurface)
		if vSearch:HasFocus() then RNDX.DrawOutlined(h / 2, 0, 0, w, h, cBrand, RY(2)) end
	end

	local iListY = RY(PANEL_PAD + PANEL_TITLE_H + SEARCH_H + 20)
	local vList = CreateScroll(vPanel)
	vList:SetPos(RY(PANEL_PAD), iListY)
	vList:SetSize(RY(PLAYERS_W - PANEL_PAD * 2) + RY(8), RY(PANEL_H) - iListY - RY(PANEL_PAD + 32))

	function vPanel:Refresh()
		vList:Clear()

		for _, tRow in ipairs(GetPlayerRows(vSearch:GetText())) do
			CreatePlayerRow(vList, tRow)
		end
	end

	vSearch.OnChange = function()
		vPanel:Refresh()
	end
	vSearch.OnEnter = function(self)
		local sSteamID = ParseSteamID(self:GetText())
		if not sSteamID then return end

		self:SetText("")
		RequestHistory(sSteamID)
	end

	return vPanel
end

local function CreateWarnRow(vList, tWarn, iNumber)
	local RNDX = Argon.RNDX

	local vRow = vList:Add("DPanel")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, RY(8), RY(12))
	vRow:SetTall(RY(WARN_ROW_H))
	vRow:SetTooltip(tWarn.reason)

	local sMeta = "Par " .. tWarn.admin .. " · " .. FormatDate(tWarn.time)
	local sNumber = "#" .. iNumber
	local bCanRemove = Aeris.Warn:CanRemove(LocalPlayer())
	local iActionW = bCanRemove and RY(DELETE_SIZE + 12) or 0

	vRow.Paint = function(_, w, h)
		if not RNDX then return end

		RNDX.Draw(RY(16), 0, 0, w, h, cSurface)
		RNDX.Draw(RY(12), RY(16), h / 2 - RY(20), RY(40), RY(40), cWhite)
		draw.SimpleText(sNumber, Font(16, "Bold"), RY(36), h / 2, tWarn.active and cLow or cMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local iTextX = RY(72)
		local iTextW = w - iTextX - iActionW - RY(20)
		if not tWarn.active then
			local sFont = Font(13, "Bold")
			local iBadgeW = TextWidth("Expiré", sFont) + RY(20)
			local iBadgeH = RY(24)
			local iBadgeX = w - iActionW - RY(16) - iBadgeW
			RNDX.Draw(iBadgeH / 2, iBadgeX, h / 2 - iBadgeH / 2, iBadgeW, iBadgeH, cMuted)
			draw.SimpleText("Expiré", sFont, iBadgeX + iBadgeW / 2, h / 2, cWhite, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
			iTextW = iTextW - iBadgeW - RY(8)
		end
		draw.SimpleText(Ellipsis(tWarn.reason, Font(18, "Bold"), iTextW), Font(18, "Bold"), iTextX, h / 2 + RY(1),
			tWarn.active and cText or cMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(sMeta, Font(14, "SemiBold"), iTextX, h / 2 + RY(3), cMuted)
	end

	if not bCanRemove then return end

	local vDelete = vRow:Add("Aeris:Button")
	vDelete:SetSize(RY(DELETE_SIZE), RY(DELETE_SIZE))
	vDelete:SetText("")
	vDelete:SetTooltip("Retirer cet avertissement")
	vRow.PerformLayout = function(_, w, h)
		vDelete:SetPos(w - RY(16 + DELETE_SIZE), h / 2 - vDelete:GetTall() / 2)
	end
	vDelete.Paint = function(self, w, h)
		if not RNDX then return end

		self.flHover = Approach(self.flHover, self:IsHovered())
		RNDX.Draw(RY(8), 0, 0, w, h, cWhite)
		RNDX.DrawOutlined(RY(8), 0, 0, w, h, self.flHover > 0.5 and cLow or cBorderSoft, RY(1))
		RNDX.DrawMaterial(0, w / 2 - RY(7), h / 2 - RY(7), RY(14), RY(14), self.flHover > 0.5 and cLow or cText,
			MAT_CLOSE)
	end
	vDelete.DoClick = function()
		SendNet("Aeris.Warn:Remove", function()
			net.WriteUInt(tWarn.id, 32)
			net.WriteString(State.target.steamid)
		end)
	end
end

local function GetHistoryStats()
	local tHistory = State.history or {}
	local iActive = 0

	for _, tWarn in ipairs(tHistory) do
		if tWarn.active then iActive = iActive + 1 end
	end

	local sLast = tHistory[1] and os.date("%d/%m/%Y", tHistory[1].time) or "—"

	return {
		{label = "Warns actifs", value = tostring(iActive), color = iActive > 0 and cLow or cText},
		{label = "Dernier warn", value = sLast, color = cText},
		{label = "Total historique", value = tostring(#tHistory), color = cText}
	}
end

local function CreateHistoryPanel(vParent)
	local RNDX = Argon.RNDX

	local vPanel = vParent:Add("DPanel")
	vPanel:SetPos(RY(HISTORY_X), RY(PANEL_Y))
	vPanel:SetSize(RY(HISTORY_W), RY(PANEL_H))
	vPanel.Paint = function(_, w, h)
		DrawCard(RY(PANEL_RADIUS), 0, 0, w, h, cWhite)

		local tTarget = State.target
		DrawPanelTitle(w, "HISTORIQUE", tTarget and "Avertissements de " .. (tTarget.name ~= "" and tTarget.name
			or util.SteamIDFrom64(tTarget.steamid)) or "Aucun joueur sélectionné")

		if not tTarget then
			draw.SimpleText("Sélectionne un joueur dans la liste.", Font(18, "SemiBold"), w / 2, h / 2, cMuted,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		local tStats = GetHistoryStats()
		local iGap = RY(12)
		local iStatW = (w - RY(PANEL_PAD * 2) - iGap * (#tStats - 1)) / #tStats
		local iStatY = RY(PANEL_PAD + PANEL_TITLE_H)
		for i, tStat in ipairs(tStats) do
			local x = RY(PANEL_PAD) + (i - 1) * (iStatW + iGap)
			if RNDX then RNDX.Draw(RY(16), x, iStatY, iStatW, RY(STAT_H), cSurface) end
			draw.SimpleText(tStat.label, Font(13, "Bold"), x + RY(16), iStatY + RY(14), cMuted)
			draw.SimpleText(tStat.value, Font(18, "Bold"), x + RY(16), iStatY + RY(36), tStat.color)
		end

		local sEmpty = State.history == nil and "Chargement..." or #State.history == 0 and "Aucun avertissement."
		if sEmpty then
			draw.SimpleText(sEmpty, Font(18, "SemiBold"), w / 2, h / 2, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		local sHint = Aeris.Warn:CanRemove(LocalPlayer()) and "La croix retire un warn. " or ""
		draw.SimpleText(sHint .. "Expiration après " .. Config.ExpireDays .. " jours.",
			Font(14, "SemiBold"), RY(PANEL_PAD), h - RY(PANEL_PAD) - RY(BUTTON_H) / 2, cMuted, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
	end

	local iListY = RY(PANEL_PAD + PANEL_TITLE_H + STAT_H + 24)
	local vList = CreateScroll(vPanel)
	vList:SetPos(RY(PANEL_PAD), iListY)
	vList:SetSize(RY(HISTORY_W - PANEL_PAD * 2) + RY(8), RY(PANEL_H) - iListY - RY(PANEL_PAD + BUTTON_H + 24))

	local vClear = vPanel:Add("Aeris:Button")
	vClear:SetText("")
	vClear:SetSize(RY(150), RY(BUTTON_H))
	vClear:SetPos(RY(HISTORY_W - PANEL_PAD - 150), RY(PANEL_H - PANEL_PAD - BUTTON_H))
	vClear.Paint = function(self, w, h)
		if not RNDX then return end

		self.flHover = Approach(self.flHover, self:IsHovered())
		RNDX.Draw(RY(12), 0, 0, w, h, cWhite)
		RNDX.DrawOutlined(RY(12), 0, 0, w, h, self.flHover > 0.5 and cLow or cBorderField, RY(2))
		draw.SimpleText("Tout effacer", Font(18, "Bold"), w / 2, h / 2, self.flHover > 0.5 and cLow or cText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vClear.DoClick = function()
		local tTarget = State.target
		if not tTarget then return end

		Derma_Query("Effacer tout l'historique de " .. (tTarget.name ~= "" and tTarget.name or "ce joueur") .. " ?",
			"Avertissements", "Effacer", function()
				SendNet("Aeris.Warn:Clear", function()
					net.WriteString(tTarget.steamid)
				end)
			end, "Annuler")
	end

	function vPanel:Refresh()
		vList:Clear()
		vClear:SetVisible(Aeris.Warn:CanRemove(LocalPlayer()) and State.history ~= nil and #State.history > 0)

		local tHistory = State.history or {}
		for i, tWarn in ipairs(tHistory) do
			CreateWarnRow(vList, tWarn, #tHistory - i + 1)
		end
	end

	return vPanel
end

local function CreateReasonChips(vPanel, vEntry, y)
	local RNDX = Argon.RNDX

	local vChips = vPanel:Add("DPanel")
	vChips:SetPos(RY(PANEL_PAD), y)
	vChips:SetPaintBackground(false)

	local sFont = Font(14, "SemiBold")
	local iMaxW = RY(WARN_W - PANEL_PAD * 2)
	local iGap = RY(8)
	local x, iRowY = 0, 0
	for _, sReason in ipairs(Config.QuickReasons) do
		local iChipW = TextWidth(sReason, sFont) + RY(32)
		if x > 0 and x + iChipW > iMaxW then
			x = 0
			iRowY = iRowY + RY(CHIP_H) + iGap
		end

		local vChip = vChips:Add("Aeris:Button")
		vChip:SetText("")
		vChip:SetPos(x, iRowY)
		vChip:SetSize(iChipW, RY(CHIP_H))
		x = x + iChipW + iGap
		vChip.Paint = function(self, w, h)
			if not RNDX then return end

			local bActive = string.Trim(vEntry:GetText()) == sReason
			RNDX.Draw(h / 2, 0, 0, w, h, bActive and cBrand or cWhite)
			if not bActive then
				RNDX.DrawOutlined(h / 2, 0, 0, w, h, self:IsHovered() and cBrandLight or cBorderField, RY(1))
			end
			draw.SimpleText(sReason, sFont, w / 2, h / 2, bActive and cWhite or cSoft, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
		end
		vChip.DoClick = function()
			vEntry:SetText(sReason)
		end
	end

	vChips:SetSize(iMaxW, iRowY + RY(CHIP_H))

	return vChips
end

local function CreateWarnPanel(vParent)
	local RNDX = Argon.RNDX

	local vPanel = vParent:Add("DPanel")
	vPanel:SetPos(RY(WARN_X), RY(PANEL_Y))
	vPanel:SetSize(RY(WARN_W), RY(PANEL_H))

	local iChipsY = RY(PANEL_PAD + PANEL_TITLE_H + 28)

	local vEntry = vPanel:Add("DTextEntry")
	vEntry:SetFont(Font(16, "Medium"))
	vEntry:SetMultiline(true)
	vEntry:SetPaintBackground(false)
	vEntry.OnChange = function(self)
		local sValue = self:GetText()
		if #sValue <= Config.MaxReasonLength then return end

		self:SetText(string.sub(sValue, 1, Config.MaxReasonLength))
		self:SetCaretPos(Config.MaxReasonLength)
	end
	vEntry.Paint = function(self, w, h)
		if self:GetText() == "" then
			draw.SimpleText("Raison de l'avertissement...", self:GetFont(), RY(3), RY(2), cMuted)
		end
		self:DrawTextEntryText(cText, cBrand, cText)
	end

	local vChips = CreateReasonChips(vPanel, vEntry, iChipsY)
	local iReasonLabelY = iChipsY + vChips:GetTall() + RY(24)
	local iReasonY = iReasonLabelY + RY(28)
	vEntry:SetPos(RY(PANEL_PAD + 16), iReasonY + RY(14))
	vEntry:SetSize(RY(WARN_W - PANEL_PAD * 2 - 32), RY(REASON_H - 28))

	vPanel.Paint = function(_, w, h)
		DrawCard(RY(PANEL_RADIUS), 0, 0, w, h, cWhite)

		local tTarget = State.target
		DrawPanelTitle(w, "AVERTIR", tTarget and (tTarget.name ~= "" and tTarget.name .. " · " or "")
			.. util.SteamIDFrom64(tTarget.steamid) or "Aucun joueur sélectionné")

		draw.SimpleText("Raison rapide", Font(13, "Bold"), RY(PANEL_PAD), iChipsY - RY(28), cSoft)
		draw.SimpleText("Raison", Font(13, "Bold"), RY(PANEL_PAD), iReasonLabelY, cSoft)

		local iFieldW = w - RY(PANEL_PAD * 2)
		if RNDX then
			RNDX.Draw(RY(16), RY(PANEL_PAD), iReasonY, iFieldW, RY(REASON_H), cSurface)
			RNDX.DrawOutlined(RY(16), RY(PANEL_PAD), iReasonY, iFieldW, RY(REASON_H),
				vEntry:HasFocus() and cBrand or cBorderField, RY(1))
		end
		draw.SimpleText(#vEntry:GetText() .. "/" .. Config.MaxReasonLength, Font(12, "Medium"),
			RY(PANEL_PAD) + iFieldW - RY(12), iReasonY + RY(REASON_H) - RY(8), cMuted, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_BOTTOM)

		draw.SimpleText("Les warns expirent après " .. Config.ExpireDays .. " jours.", Font(12, "Medium"),
			RY(PANEL_PAD), iReasonY + RY(REASON_H + 16), cMuted)
	end

	local vSubmit = vPanel:Add("Aeris:Button")
	vSubmit:SetText("")
	vSubmit:SetPos(RY(PANEL_PAD), RY(PANEL_H - PANEL_PAD - BUTTON_H))
	vSubmit:SetSize(RY(WARN_W - PANEL_PAD * 2), RY(BUTTON_H))
	vSubmit.Paint = function(self, w, h)
		if not RNDX then return end

		local bEnabled = State.target ~= nil and string.Trim(vEntry:GetText()) ~= ""
		self.flHover = Approach(self.flHover, bEnabled and self:IsHovered())
		RNDX.Draw(RY(12), 0, 0, w, h, bEnabled and cBrandStrong:Lerp(cBrand, self.flHover) or cBorderField)
		draw.SimpleText("Avertir le joueur", Font(20, "Bold"), w / 2, h / 2, bEnabled and cWhite or cMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vSubmit.DoClick = function()
		local sReason = string.Trim(vEntry:GetText())
		if not State.target or sReason == "" then return end

		SendNet("Aeris.Warn:Add", function()
			net.WriteString(State.target.steamid)
			net.WriteString(sReason)
		end)
		vEntry:SetText("")
	end

	return vPanel
end

local function CreateTopBar(vParent)
	local RNDX = Argon.RNDX

	local vTitle = vParent:Add("DPanel")
	vTitle:SetPos(0, 0)
	vTitle:SetSize(RY(560), RY(BAR_H))
	vTitle.Paint = function(_, w, h)
		DrawCard(h / 2, 0, 0, w, h, cWhite)
		if RNDX then RNDX.DrawCircle(RY(42), h / 2, RY(44), cLow) end
		draw.SimpleText("!", Font(22, "ExtraBold"), RY(42), h / 2, cWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Avertissements", Font(22, "Bold"), RY(76), h / 2 + RY(2), cInk, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM)
		draw.SimpleText("Panel staff · !warn ou menu staff", Font(14, "SemiBold"), RY(76), h / 2 + RY(2), cMuted)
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

	local vContent = vFrame:Add("DPanel")
	vContent:SetSize(RY(CONTENT_W), RY(CONTENT_H))
	vContent:Center()
	vContent:SetPaintBackground(false)

	CreateTopBar(vContent)
	local vPlayers = CreatePlayersPanel(vContent)
	local vHistory = CreateHistoryPanel(vContent)
	CreateWarnPanel(vContent)

	function vFrame:Refresh()
		vPlayers:Refresh()
		vHistory:Refresh()
	end
end

function Aeris.Warn:OpenMenu(pTarget)
	SendNet("Aeris.Warn:Open", function()
		net.WriteString(IsValid(pTarget) and pTarget:SteamID64() or "")
	end)
end

net.Receive("Aeris.Warn:Open", function()
	State.players = {}

	for i = 1, net.ReadUInt(8) do
		State.players[i] = {player = net.ReadEntity(), count = net.ReadUInt(8)}
	end

	local sTarget = net.ReadString()
	if sTarget ~= "" and not (State.target and State.target.steamid == sTarget) then
		State.target = {steamid = sTarget, name = ""}
		State.history = nil
	end

	if not IsValid(vFrame) then
		if sTarget == "" then
			State.target = nil
			State.history = nil
		end
		CreateFrame()
	end

	vFrame:Refresh()
end)

net.Receive("Aeris.Warn:History", function()
	local sSteamID = net.ReadString()
	local sName = net.ReadString()
	local tHistory = {}

	for i = 1, net.ReadUInt(8) do
		tHistory[i] = {
			id = net.ReadUInt(32),
			reason = net.ReadString(),
			admin = net.ReadString(),
			time = net.ReadUInt(32),
			active = net.ReadBool()
		}
	end

	if State.target and State.target.steamid ~= sSteamID then return end

	State.target = {steamid = sSteamID, name = sName}
	State.history = tHistory

	if IsValid(vFrame) then vFrame:Refresh() end
end)

local function OpenWarnPopup(sReason, sAdmin, iTime, iActive)
	local RNDX = Argon.RNDX

	if IsValid(vPopup) then vPopup:Remove() end

	vPopup = vgui.Create("Aeris:Frame")
	vPopup:SetSize(RY(POPUP_W), RY(POPUP_H))
	vPopup:Center()
	vPopup:MakePopup()
	Aeris:DrawBackground(vPopup, true)

	local sFont = Font(18, "Bold")
	local tLines = {}
	local iMaxW = RY(POPUP_W - 96)
	for _, sWord in ipairs(string.Explode(" ", sReason)) do
		local sLine = tLines[#tLines]
		if sLine and TextWidth(sLine .. " " .. sWord, sFont) <= iMaxW then
			tLines[#tLines] = sLine .. " " .. sWord
		else
			tLines[#tLines + 1] = sWord
		end
	end

	local sCount = iActive .. (iActive > 1 and "ᵉ avertissement actif" or "er avertissement actif")
	local sExpire = "Expire le " .. os.date("%d/%m/%Y", iTime + Config.ExpireDays * SECONDS_PER_DAY)

	vPopup.Paint = function(_, w, h)
		DrawCard(RY(PANEL_RADIUS), 0, 0, w, h, cWhite)
		if not RNDX then return end

		RNDX.DrawCircle(w / 2, RY(76), RY(88), cLow)
		draw.SimpleText("!", Font(44, "ExtraBold"), w / 2, RY(76), cWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Vous avez reçu un avertissement", Font(22, "Bold"), w / 2, RY(140), cInk, TEXT_ALIGN_CENTER)
		draw.SimpleText("Un membre du staff vous a averti.", Font(14, "SemiBold"), w / 2, RY(174), cMuted,
			TEXT_ALIGN_CENTER)

		local iLineH = RY(24)
		local iBoxH = RY(78) + #tLines * iLineH
		RNDX.Draw(RY(16), RY(32), RY(212), w - RY(64), iBoxH, cSurface)
		draw.SimpleText("Raison", Font(13, "Bold"), RY(48), RY(226), cMuted)
		for i, sLine in ipairs(tLines) do
			draw.SimpleText(sLine, sFont, RY(48), RY(226) + RY(20) + (i - 1) * iLineH, cText)
		end
		draw.SimpleText("Par " .. sAdmin .. " · " .. FormatDate(iTime), Font(14, "SemiBold"), RY(48),
			RY(212) + iBoxH - RY(16), cMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		local iCountY = RY(212) + iBoxH + RY(20)
		RNDX.Draw(RY(16), RY(32), iCountY, w - RY(64), RY(56), cMidSoft)
		draw.SimpleText(sCount, Font(18, "Bold"), RY(48), iCountY + RY(28), cText, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		draw.SimpleText(sExpire, Font(14, "SemiBold"), w - RY(48), iCountY + RY(28), cMid, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_CENTER)
	end

	local iExtraH = math.max(0, #tLines - 1) * RY(24)
	vPopup:SetTall(RY(POPUP_H) + iExtraH)
	vPopup:Center()

	local vOk = vPopup:Add("Aeris:Button")
	vOk:SetText("")
	vOk:SetSize(RY(POPUP_W - 64), RY(BUTTON_H))
	vOk:SetPos(RY(32), vPopup:GetTall() - RY(32 + BUTTON_H))
	vOk.Paint = function(self, w, h)
		if not RNDX then return end

		self.flHover = Approach(self.flHover, self:IsHovered())
		RNDX.Draw(RY(12), 0, 0, w, h, cBrandStrong:Lerp(cBrand, self.flHover))
		draw.SimpleText("J'ai compris", Font(20, "Bold"), w / 2, h / 2, cWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vOk.DoClick = function()
		vPopup:Remove()
	end
end

net.Receive("Aeris.Warn:Notify", function()
	local sReason = net.ReadString()
	local sAdmin = net.ReadString()
	local iTime = net.ReadUInt(32)
	local iActive = net.ReadUInt(8)

	OpenWarnPopup(sReason, sAdmin, iTime, iActive)
end)

