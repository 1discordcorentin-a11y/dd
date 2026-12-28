-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/frames/createticket.lua
local FRAME_W, FRAME_H = 600, 440
local PAD = 28
local REASON_Y, REASON_H = 136, 200
local BUTTON_H = 48

local function addReasonEntry(vFrame)
	local COLORS = Aeris.Settings.UI.Colors
	local iMaxLength = Aeris.Admin.Config.MaxTicketCaracters

	local vReason = vFrame:Add("DPanel")
	vReason:SetPos(RY(PAD), RY(REASON_Y))
	vReason:SetSize(RY(FRAME_W - PAD * 2), RY(REASON_H))

	local vEntry = vReason:Add("DTextEntry")
	vEntry:Dock(FILL)
	vEntry:DockMargin(RY(16), RY(14), RY(16), RY(36))
	vEntry:SetFont(Aeris:Font(18, "Medium"))
	vEntry:SetPlaceholderText("Exemple : je suis bloqué sous la map près du centre Pokémon.")
	vEntry:SetWrap(true)
	vEntry:SetMultiline(true)
	vEntry:SetDrawLanguageID(false)
	vEntry.Paint = function(self)
		local sValue = self:GetText()
		if sValue:Trim() ~= "" then
			return self:DrawTextEntryText(COLORS.Text, COLORS.Accent, COLORS.Text)
		end

		self:SetText(self:GetPlaceholderText())
		self:DrawTextEntryText(COLORS.Muted, COLORS.Accent, COLORS.Muted)
		self:SetText(sValue)
	end
	vEntry.OnChange = function(self)
		local sValue = self:GetText()
		if #sValue <= iMaxLength then return end

		self:SetText(sValue:sub(1, iMaxLength))
		self:SetCaretPos(#sValue)
		vReason.ErrorAt = RealTime()
	end

	vReason.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		local bError = self.ErrorAt and RealTime() - self.ErrorAt < 1
		RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card)
		if bError or vEntry:HasFocus() then
			RNDX.DrawOutlined(RY(14), 0, 0, w, h, bError and COLORS.Warning or COLORS.Accent, RY(2))
		end
		draw.SimpleText(#vEntry:GetText() .. "/" .. iMaxLength, Aeris:Font(15, "Bold"), w - RY(16), h - RY(12),
			bError and COLORS.Warning or COLORS.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end

	return vEntry
end

function Aeris.Admin:OpenTicketMenu(sReason)
	local UI = Aeris.Settings.UI
	local COLORS = UI.Colors

	if IsValid(self.vTicketMenu) then
		self.vTicketMenu:Remove()
	end

	local vFrame = UI.CreateFrame(RY(FRAME_W), RY(FRAME_H))
	self.vTicketMenu = vFrame
	vFrame:Center()

	local fnPaint = vFrame.Paint
	vFrame.Paint = function(self, w, h)
		fnPaint(self, w, h)
		draw.SimpleText("Faire un ticket", Aeris:Font(30, "Bold"), RY(PAD), RY(26), COLORS.Text)
		draw.SimpleText("Un membre du staff viendra t'aider.", Aeris:Font(17, "Medium"), RY(PAD), RY(59),
			COLORS.Muted)
		draw.SimpleText("EXPLIQUE TON PROBLÈME", Aeris:Font(16, "Bold"), RY(PAD + 4), RY(106), COLORS.Muted)
	end

	local vEntry = addReasonEntry(vFrame)
	if sReason and sReason ~= "" then
		vEntry:SetText(sReason:sub(1, Aeris.Admin.Config.MaxTicketCaracters))
		vEntry:SetCaretPos(#vEntry:GetText())
	end
	vEntry:RequestFocus()

	local vSubmit = UI.AddTextButton(vFrame, "Envoyer", true)
	vSubmit:SetPos(RY(PAD), RY(FRAME_H - PAD - BUTTON_H))
	vSubmit:SetSize(RY(FRAME_W - PAD * 2), RY(BUTTON_H))
	vSubmit.DoClick = function()
		if #vEntry:GetText() < 1 then
			notification.AddLegacy("La raison du ticket ne peut pas être vide", NOTIFY_ERROR, 5)
			return
		end

		net.Start("Aeris.Admin:SendTicket")
		net.WriteString(vEntry:GetText())
		net.SendToServer()
		vFrame:Remove()
	end
end

