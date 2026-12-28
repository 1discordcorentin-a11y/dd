-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/tickethandler.lua
Aeris.Admin.Tickets = Aeris.Admin.Tickets or {}

local CARD_W, CARD_MARGIN = 320, 40
local LIST_Y, LIST_MAX_H, LIST_GAP = 372, 370, 10
local PAD = 12
local REASON_Y = 62
local BUTTON_GAP = 6

local function runCommand(tTicket, sCommand)
	if not IsValid(tTicket.player) then return end

	LocalPlayer():ConCommand("sam " .. sCommand .. " \"" .. tTicket.player:GetName() .. "\"")
end

local function sendTicketAction(sMessage, iTicketIndex)
	net.Start(sMessage)
	net.WriteUInt(iTicketIndex, 12)
	net.SendToServer()
end

local MOVE_BUTTONS = {
	{name = "Aller à", doClick = function(tTicket) runCommand(tTicket, "goto") end},
	{name = "Amener", doClick = function(tTicket) runCommand(tTicket, "bring") end},
	{name = "Renvoyer", doClick = function(tTicket) runCommand(tTicket, "return") end},
	{
		name = "Observer",
		canSee = function() return sam.command.get_command("spectate") end,
		doClick = function(tTicket) runCommand(tTicket, "spectate") end
	}
}

local STATE_BUTTONS = {
	{
		name = "Prendre",
		primary = true,
		canSee = function(tTicket) return not tTicket.taken end,
		doClick = function(_, iTicketIndex) sendTicketAction("Aeris.Admin:TakeTicket", iTicketIndex) end
	},
	{
		name = "Alerter",
		canSee = function(tTicket) return tTicket.takenBy == LocalPlayer() end,
		doClick = function(_, iTicketIndex) sendTicketAction("Aeris.Admin:TicketAlert", iTicketIndex) end
	},
	{
		name = "Fermer",
		primary = true,
		canSee = function(tTicket) return tTicket.taken end,
		doClick = function(_, iTicketIndex) sendTicketAction("Aeris.Admin:CloseTicket", iTicketIndex) end
	}
}

local function addButtonRow(vTicket, tButtons, iTicketIndex, tTicket, iY)
	local tVisible = {}
	for _, tButton in ipairs(tButtons) do
		if not tButton.canSee or tButton.canSee(tTicket) then tVisible[#tVisible + 1] = tButton end
	end

	local iGap = RY(BUTTON_GAP)
	local iW = (RY(CARD_W - PAD * 2) - iGap * (#tVisible - 1)) / #tVisible
	local iH = 0
	for i, tButton in ipairs(tVisible) do
		local vButton = Aeris.Admin.AddHudButton(vTicket, tButton.name, tButton.primary == true)
		vButton:SetWide(iW)
		vButton:SetPos(RY(PAD) + (i - 1) * (iW + iGap), iY)
		vButton.DoClick = function() tButton.doClick(tTicket, iTicketIndex) end
		iH = vButton:GetTall()
	end

	return iY + iH + iGap
end

local function addTicket(vScroll, iTicketIndex, tTicket)
	local sFont = Aeris:Font(16, "Medium")
	local sReason = DarkRP.textWrap(tTicket.reason:gsub("%s+", " "), sFont, RY(CARD_W - PAD * 2))
	local _, iBreaks = sReason:gsub("\n", "")
	local sTime = "Créé à " .. os.date("%H:%M", tTicket.startTime)

	local vTicket = vScroll:Add("DPanel")
	vTicket:Dock(TOP)
	vTicket:DockMargin(0, 0, 0, RY(LIST_GAP))
	vTicket.Paint = function(_, w, h)
		local UI = Aeris.Police.UI
		local tColors = Aeris.HUD.Colors
		local sNameFont = Aeris:Font(19, "Bold")
		local sName = IsValid(tTicket.player) and tTicket.player:getDarkRPVar("rpname") or "Inconnu"

		Argon.RNDX.Draw(RY(18), 0, 0, w, h, tColors.Panel)
		local iTagW = tTicket.taken
			and Aeris.Admin.DrawPill("Pris", w - RY(PAD), RY(24), UI.Colors.greenSoft, UI.Colors.green)
			or Aeris.Admin.DrawPill("Non pris", w - RY(PAD), RY(24), UI.Colors.redSoft, UI.Colors.red)
		draw.SimpleText(UI.Fit(sName, sNameFont, w - RY(PAD * 2 + 8) - iTagW), sNameFont, RY(PAD), RY(12),
			tColors.Text)
		draw.SimpleText(sTime, Aeris:Font(14, "Medium"), RY(PAD), RY(36), tColors.Muted)
		draw.DrawText(sReason, sFont, RY(PAD), RY(REASON_Y), tColors.Text)
	end

	local iY = RY(REASON_Y + 10) + (iBreaks + 1) * draw.GetFontHeight(sFont)
	iY = addButtonRow(vTicket, MOVE_BUTTONS, iTicketIndex, tTicket, iY)
	iY = addButtonRow(vTicket, STATE_BUTTONS, iTicketIndex, tTicket, iY)
	vTicket:SetTall(iY + RY(PAD - BUTTON_GAP))

	return vTicket:GetTall() + RY(LIST_GAP)
end

local function getPriority(tTicket)
	if tTicket.takenBy == LocalPlayer() then return 1 end

	return tTicket.taken and 3 or 2
end

local function getSortedTickets()
	local tSorted = {}
	for iTicketIndex, tTicket in pairs(Aeris.Admin.Tickets) do
		tSorted[#tSorted + 1] = {index = iTicketIndex, ticket = tTicket, priority = getPriority(tTicket)}
	end

	table.sort(tSorted, function(a, b)
		if a.priority ~= b.priority then return a.priority < b.priority end

		return a.index < b.index
	end)

	return tSorted
end

function Aeris.Admin:ReloadTickets()
	if IsValid(self.vTickets) then
		self.vTickets:Remove()
	end
	if table.IsEmpty(self.Tickets) then return end

	local UI = Aeris.Settings.UI
	local vTickets = vgui.Create("DPanel")
	self.vTickets = vTickets
	vTickets:SetWide(RY(CARD_W) + UI.ScrollSpace())
	vTickets:SetPos(ScrW() - RY(CARD_W + CARD_MARGIN), RY(LIST_Y))
	vTickets:SetPaintBackground(false)
	vTickets:Hide()

	local vScroll = UI.AddScroll(vTickets)
	vScroll:Dock(FILL)

	local iTall = 0
	for _, tEntry in ipairs(getSortedTickets()) do
		iTall = iTall + addTicket(vScroll, tEntry.index, tEntry.ticket)
	end
	vTickets:SetTall(math.min(iTall, RY(LIST_MAX_H)))
end

net.Receive("Aeris.Admin:TicketCreated", function()
	local iTicketIndex = net.ReadUInt(12)
    local tTicket = net.ReadTable()
    Aeris.Admin.Tickets[iTicketIndex] = tTicket
	local iTicketCount = 0
	for _, tTicket in pairs(Aeris.Admin.Tickets) do
		if not tTicket.taken then
			iTicketCount = iTicketCount + 1
		end
	end
	if Aeris.Admin:IsOnDuty(LocalPlayer()) then
		notification.AddLegacy("Un nouveau ticket a été créé ("..iTicketCount.." tickets en attente)", NOTIFY_GENERIC, 5)
	end
	tTicket.startTime = os.time()
	Aeris.Admin:ReloadTickets()
end)

net.Receive("Aeris.Admin:TakeTicket", function()
	local iTicketIndex = net.ReadUInt(12)
	Aeris.Admin.Tickets[iTicketIndex].taken = true
	Aeris.Admin.Tickets[iTicketIndex].takenBy = net.ReadPlayer()
	Aeris.Admin:ReloadTickets()
end)

net.Receive("Aeris.Admin:CloseTicket", function()
	local iTicketIndex = net.ReadUInt(12)
	table.remove(Aeris.Admin.Tickets, iTicketIndex)
	Aeris.Admin:ReloadTickets()
end)

hook.Add("Think", "Aeris.Admin:HideTickets", function()
	if not IsValid(Aeris.Admin.vTickets) then return end
	Aeris.Admin.vTickets:SetVisible(Aeris.Admin:IsOnDuty(LocalPlayer()))
end)
