-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tips/client/menu.lua
local FONT_OFFSET = 4
local CONTENT_W, CONTENT_H = 1320, 760
local LIST_W, FORM_X, FORM_W = 760, 788, 532
local PAD = 32
local HEADER_H = 100
local ROW_H, ROW_GAP = 76, 10
local ICON_BUTTON = 40
local SEND_W = 104
local BUTTON_H = 52
local CHIP_H = 34
local TITLE_FIELD_Y, TITLE_FIELD_H = 164, 54
local TEXT_FIELD_Y, TEXT_FIELD_H = 270, 120
local ACTION_Y = 442
local HOVER_SPEED = 10

local MAT_CLOSE = Material("aeris/close_icon.png", "smooth")

local COLOR_OVERLAY = Color(11, 34, 82, 255 * 0.55)
local COLOR_SURFACE = Color(231, 242, 253)
local COLOR_INK = Color(11, 34, 82)
local COLOR_TEXT = Color(24, 40, 59)
local COLOR_SOFT = Color(74, 101, 133)
local COLOR_MUTED = Color(124, 146, 173)
local COLOR_BRAND = Color(28, 123, 236)
local COLOR_BRAND_HOVER = Color(66, 148, 246)
local COLOR_DANGER = Color(229, 72, 77)
local COLOR_BORDER = Color(223, 223, 223)
local COLOR_SHADOW = Color(0, 0, 0, 255 * 0.2)

local Config = Aeris.Tips.Config

local vFrame

local function Font(iSize, sWeight)
	return Aeris:Font(iSize + FONT_OFFSET, sWeight)
end

local function Approach(flValue, bTarget)
	return Lerp(math.min(1, FrameTime() * HOVER_SPEED), flValue or 0, bTarget and 1 or 0)
end

local function Ellipsis(sText, sFont, iMaxW)
	if Argon:GetTextWidth(sText, sFont) <= iMaxW then return sText end

	local iLength = utf8.len(sText) or 1
	while iLength > 1 do
		iLength = iLength - 1
		local sShort = string.sub(sText, 1, utf8.offset(sText, iLength + 1) - 1) .. "..."
		if Argon:GetTextWidth(sShort, sFont) <= iMaxW then return sShort end
	end

	return "..."
end

local function SendTipID(sMessage, iID)
	net.Start(sMessage)
	net.WriteUInt(iID, 32)
	net.SendToServer()
end

local function PaintCard(w, h, sTitle, sSubtitle)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	RNDX.DrawShadows(RY(28), 0, 0, w, h, COLOR_SHADOW, RY(10), RY(20))
	RNDX.Draw(RY(28), 0, 0, w, h, color_white)
	RNDX.Draw(RY(3), RY(PAD), RY(PAD + 2), RY(6), RY(48), COLOR_BRAND)
	draw.SimpleText(sTitle, Font(30, "ExtraBold"), RY(PAD + 20), RY(PAD - 2), COLOR_INK)
	draw.SimpleText(sSubtitle, Font(14, "SemiBold"), RY(PAD + 20), RY(PAD + 34), COLOR_MUTED)
end

local function CreateButton(vParent, sText, cColor, cHover)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton.sLabel = sText
	vButton.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		local bEnabled = not self.IsAllowed or self:IsAllowed()
		local cFill = bEnabled and (self:IsHovered() and cHover or cColor) or COLOR_BORDER
		RNDX.Draw(RY(12), 0, 0, w, h, cFill)
		draw.SimpleText(self.sLabel, Font(14, "Bold"), w / 2, h / 2, bEnabled and color_white or COLOR_MUTED,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return vButton
end

local function CreateCross(vParent, fnClick)
	local vCross = vParent:Add("Aeris:Button")
	vCross:SetText("")
	vCross:SetSize(RY(ICON_BUTTON), RY(ICON_BUTTON))
	vCross.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		self.flHover = Approach(self.flHover, self:IsHovered())
		local cIcon = self.flHover > 0.5 and COLOR_DANGER or COLOR_TEXT
		local iIcon = RY(14)
		RNDX.Draw(RY(10), 0, 0, w, h, color_white)
		RNDX.DrawOutlined(RY(10), 0, 0, w, h, self.flHover > 0.5 and COLOR_DANGER or COLOR_BORDER, RY(1))
		RNDX.DrawMaterial(0, (w - iIcon) / 2, (h - iIcon) / 2, iIcon, iIcon, cIcon, MAT_CLOSE)
	end
	vCross.DoClick = fnClick

	return vCross
end

local function CreateRow(vList, vForm, tTip)
	local vRow = vList:Add("Aeris:Button")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, RY(8), RY(ROW_GAP))
	vRow:SetTall(RY(ROW_H))
	vRow:SetText("")
	vRow.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.Draw(RY(16), 0, 0, w, h, COLOR_SURFACE)
		if vForm.iTipID == tTip.id or self:IsHovered() then
			RNDX.DrawOutlined(RY(16), 0, 0, w, h, COLOR_BRAND, RY(2))
		end

		local iTextW = w - RY(20 + 16 + SEND_W + 8 + ICON_BUTTON + 16)
		local sTitleFont, sTextFont = Font(15, "Bold"), Font(11, "Medium")
		draw.SimpleText(Ellipsis(tTip.title, sTitleFont, iTextW), sTitleFont, RY(20), h / 2, COLOR_TEXT,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(Ellipsis(tTip.text, sTextFont, iTextW), sTextFont, RY(20), h / 2 + RY(5), COLOR_MUTED)
	end
	vRow.DoClick = function()
		vForm:SetTip(tTip)
	end

	local vSend = CreateButton(vRow, "Envoyer", COLOR_BRAND, COLOR_BRAND_HOVER)
	vSend:SetSize(RY(SEND_W), RY(ICON_BUTTON))
	vSend.DoClick = function()
		SendTipID("Aeris.Tips:Send", tTip.id)
	end

	local vDelete = CreateCross(vRow, function()
		Derma_Query("Supprimer l'astuce « " .. tTip.title .. " » ?", "Astuces", "Supprimer", function()
			SendTipID("Aeris.Tips:Delete", tTip.id)
		end, "Annuler")
	end)

	vRow.PerformLayout = function(_, w, h)
		vDelete:SetPos(w - RY(16 + ICON_BUTTON), (h - vDelete:GetTall()) / 2)
		vSend:SetPos(w - RY(16 + ICON_BUTTON + 8 + SEND_W), (h - vSend:GetTall()) / 2)
	end
end

local function CreateListPanel(vParent)
	local vPanel = vParent:Add("DPanel")
	vPanel:SetSize(RY(LIST_W), RY(CONTENT_H))
	vPanel.Paint = function(_, w, h)
		local sCount = #Aeris.Tips.Custom .. " / " .. Config.MaxCustom
		PaintCard(w, h, "ASTUCES", sCount .. " · Clique sur une astuce pour la modifier")

		if #Aeris.Tips.Custom > 0 then return end

		draw.SimpleText("Aucune astuce perso pour le moment.", Font(16, "SemiBold"), w / 2, h / 2, COLOR_MUTED,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local vList = vPanel:Add("DScrollPanel")
	vList:SetPos(RY(PAD), RY(PAD + HEADER_H))
	vList:SetSize(RY(LIST_W - PAD * 2 + 8), RY(CONTENT_H - PAD * 2 - HEADER_H))

	local vBar = vList:GetVBar()
	vBar:SetWide(RY(4))
	vBar:SetHideButtons(true)
	vBar.Paint = nil
	vBar.btnGrip.Paint = function(_, w, h)
		if Argon.RNDX then Argon.RNDX.Draw(RY(2), 0, 0, w, h, COLOR_BORDER) end
	end
	Aeris.SetupSmoothScroll(vList, vBar)

	function vPanel:Refresh(vForm)
		vList:Clear()

		local bEditedExists = vForm.iTipID == 0
		for _, tTip in ipairs(Aeris.Tips.Custom) do
			CreateRow(vList, vForm, tTip)
			bEditedExists = bEditedExists or tTip.id == vForm.iTipID
		end

		if not bEditedExists then vForm:SetTip(nil) end
	end

	return vPanel
end

local function CreateField(vForm, sLabel, sPlaceholder, iMaxLength, iY, iH, bMultiline)
	local vBox = vForm:Add("DPanel")
	vBox:SetPos(RY(PAD), RY(iY))
	vBox:SetSize(RY(FORM_W - PAD * 2), RY(iH))

	local vEntry = vBox:Add("DTextEntry")
	vEntry:Dock(FILL)
	vEntry:DockMargin(RY(16), RY(bMultiline and 14 or 0), RY(16), RY(bMultiline and 14 or 0))
	vEntry:SetFont(Font(14, "Medium"))
	vEntry:SetMultiline(bMultiline)
	vEntry.Paint = function(self, _, h)
		if self:GetText() == "" then
			draw.SimpleText(sPlaceholder, self:GetFont(), RY(3), bMultiline and RY(2) or h / 2, COLOR_MUTED,
				TEXT_ALIGN_LEFT, bMultiline and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(COLOR_TEXT, COLOR_BRAND, COLOR_TEXT)
	end
	vEntry.IsInvalid = function(self)
		return string.Trim(self:GetText()) == "" or (utf8.len(self:GetText()) or 0) > iMaxLength
	end

	vBox.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.Draw(RY(14), 0, 0, w, h, COLOR_SURFACE)
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, vEntry:HasFocus() and COLOR_BRAND or COLOR_BORDER, RY(1))
	end

	vForm.tLabels[#vForm.tLabels + 1] = function(w)
		local iLength = utf8.len(vEntry:GetText()) or 0
		draw.SimpleText(sLabel, Font(13, "Bold"), RY(PAD), RY(iY - 28), COLOR_SOFT)
		draw.SimpleText(iLength .. "/" .. iMaxLength, Font(11, "Medium"), w - RY(PAD), RY(iY - 26),
			iLength > iMaxLength and COLOR_DANGER or COLOR_MUTED, TEXT_ALIGN_RIGHT)
	end

	return vEntry
end

local function CreateActionChips(vForm)
	local sFont = Font(13, "SemiBold")
	local tChoices = {{id = "", label = "Aucun"}}
	for sID, tAction in SortedPairs(Config.Actions) do
		tChoices[#tChoices + 1] = {id = sID, label = tAction.label}
	end

	local iX = RY(PAD)
	for _, tChoice in ipairs(tChoices) do
		local vChip = vForm:Add("Aeris:Button")
		vChip:SetText("")
		vChip:SetPos(iX, RY(ACTION_Y))
		vChip:SetSize(Argon:GetTextWidth(tChoice.label, sFont) + RY(30), RY(CHIP_H))
		iX = iX + vChip:GetWide() + RY(8)
		vChip.Paint = function(self, w, h)
			local RNDX = Argon.RNDX
			if not RNDX then return end

			local bActive = vForm.sActionID == tChoice.id
			RNDX.Draw(h / 2, 0, 0, w, h, bActive and COLOR_BRAND or COLOR_SURFACE)
			if self:IsHovered() and not bActive then
				RNDX.DrawOutlined(h / 2, 0, 0, w, h, COLOR_BRAND, RY(1))
			end
			draw.SimpleText(tChoice.label, sFont, w / 2, h / 2, bActive and color_white or COLOR_SOFT,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vChip.DoClick = function()
			vForm.sActionID = tChoice.id
		end
	end

	vForm.tLabels[#vForm.tLabels + 1] = function()
		draw.SimpleText("Menu ouvert avec la touche de l'astuce", Font(13, "Bold"), RY(PAD), RY(ACTION_Y - 28),
			COLOR_SOFT)
	end
end

local function CreateFormPanel(vParent)
	local vForm = vParent:Add("DPanel")
	vForm:SetPos(RY(FORM_X), 0)
	vForm:SetSize(RY(FORM_W), RY(CONTENT_H))
	vForm.tLabels = {}
	vForm.iTipID = 0
	vForm.sActionID = ""

	local vTitle = CreateField(vForm, "Titre", "Event ce soir !", Config.MaxTitle, TITLE_FIELD_Y, TITLE_FIELD_H, false)
	local vText = CreateField(vForm, "Message", "Rendez-vous à 21h au centre Pokémon.", Config.MaxText, TEXT_FIELD_Y,
		TEXT_FIELD_H, true)
	CreateActionChips(vForm)

	vForm.Paint = function(self, w, h)
		local bNew = self.iTipID == 0
		local sSubtitle = bNew and "Crée une astuce pour les joueurs" or "Astuce sélectionnée"
		PaintCard(w, h, bNew and "NOUVELLE" or "MODIFIER", sSubtitle)
		for _, fnLabel in ipairs(self.tLabels) do
			fnLabel(w)
		end
	end

	function vForm:SetTip(tTip)
		self.iTipID = tTip and tTip.id or 0
		self.sActionID = tTip and tTip.actionID or ""
		vTitle:SetText(tTip and tTip.title or "")
		vText:SetText(tTip and tTip.text or "")
	end

	local vSave = CreateButton(vForm, "Enregistrer", COLOR_BRAND, COLOR_BRAND_HOVER)
	vSave:SetPos(RY(PAD), RY(CONTENT_H - PAD - BUTTON_H))
	vSave:SetSize(RY(FORM_W - PAD * 2), RY(BUTTON_H))
	vSave.IsAllowed = function()
		return not vTitle:IsInvalid() and not vText:IsInvalid()
	end
	vSave.DoClick = function(self)
		if not self:IsAllowed() then return end

		net.Start("Aeris.Tips:Save")
		net.WriteUInt(vForm.iTipID, 32)
		net.WriteString(vTitle:GetText())
		net.WriteString(vText:GetText())
		net.WriteString(vForm.sActionID)
		net.SendToServer()
		vForm:SetTip(nil)
	end

	local vNew = CreateButton(vForm, "Annuler la modification", COLOR_MUTED, COLOR_SOFT)
	vNew:SetPos(RY(PAD), RY(CONTENT_H - PAD - BUTTON_H * 2 - 12))
	vNew:SetSize(RY(FORM_W - PAD * 2), RY(BUTTON_H))
	vNew:SetVisible(false)
	vNew.DoClick = function()
		vForm:SetTip(nil)
	end
	vForm.Think = function(self)
		vNew:SetVisible(self.iTipID ~= 0)
	end

	local vClose = CreateCross(vForm, function()
		vFrame:Remove()
	end)
	vClose:SetPos(RY(FORM_W - PAD - ICON_BUTTON), RY(PAD))

	return vForm
end

function Aeris.Tips:OpenMenu()
	if IsValid(vFrame) then vFrame:Remove() end

	vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:MakePopup()
	vFrame.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.Draw(0, 0, 0, w, h, color_white, RNDX.BLUR)
		RNDX.Draw(0, 0, 0, w, h, COLOR_OVERLAY)
	end

	local vContent = vFrame:Add("DPanel")
	vContent:SetSize(RY(CONTENT_W), RY(CONTENT_H))
	vContent:Center()
	vContent:SetPaintBackground(false)

	local vList = CreateListPanel(vContent)
	local vForm = CreateFormPanel(vContent)

	function vFrame:Refresh()
		vList:Refresh(vForm)
	end
	vFrame:Refresh()
end

net.Receive("Aeris.Tips:Sync", function()
	local tCustom = {}

	for i = 1, net.ReadUInt(8) do
		local tTip = {
			id = net.ReadUInt(32),
			title = net.ReadString(),
			text = net.ReadString(),
			actionID = net.ReadString(),
		}
		tCustom[i] = Aeris.Tips:Build(tTip)
	end

	Aeris.Tips.Custom = tCustom
	if IsValid(vFrame) then vFrame:Refresh() end
end)

net.Receive("Aeris.Tips:Open", function()
	Aeris.Tips:OpenMenu()
end)

