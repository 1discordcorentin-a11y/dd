-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hdv/client/sell_dialog.lua
local CFG = Aeris.HDV.Config
local tMat = CFG.Materials

local POP_W, POP_H = 600, 396
local PAD = 26
local ITEM_W = 210
local FIELD_H = 48
local FIELD_BTN = 34
local LABEL_H = 26
local ROW_GAP = 14
local PRICE_MAX = 999999999
local PRICE_STEP = 50
local QUANTITY_MAX = 65535

local UI, COLORS

local function GetItem(tEntry)
	return tEntry and Aeris.Items and Aeris.Items[tEntry.classname]
end

local function GetItemName(tEntry)
	local tItem = GetItem(tEntry)

	return tItem and tItem.name or tEntry.classname
end

local function DrawIcon(tEntry, iX, iY, iSize)
	local tItem = GetItem(tEntry)
	if not tItem or not tItem.icon then return end

	Argon.RNDX.DrawMaterial(0, iX, iY, iSize, iSize, color_white, Argon:Material(tItem.icon))
end

local function CreateItemList(vPop, tState, iX, iY, iW)
	local iRowH = RY(44)

	local vMenu = vPop:Add("DPanel")
	vMenu:SetPos(iX, iY)
	vMenu:SetSize(iW, math.min(RY(230), #tState.items * iRowH + RY(12)))
	vMenu:SetZPos(300)
	vMenu:DockPadding(RY(6), RY(6), RY(6), RY(6))
	vMenu.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(16), 0, 0, w, h, color_white)
		Argon.RNDX.DrawOutlined(RY(16), 0, 0, w, h, COLORS.CardHover, RY(2))
	end

	local vScroll = UI.CreateScroll(vMenu)
	vScroll:Dock(FILL)

	for iIndex, tEntry in ipairs(tState.items) do
		local sFont = Aeris:Font(19, "Bold")
		local sName = UI.Fit(GetItemName(tEntry), sFont, iW - RY(100))

		local vRow = vScroll:Add("Aeris:Button")
		vRow:Dock(TOP)
		vRow:SetTall(iRowH)
		vRow:SetText("")
		vRow.Paint = function(self, w, h)
			local bSelected = iIndex == tState.selected
			if bSelected or self:IsHovered() then Argon.RNDX.Draw(RY(12), 0, 0, w, h, COLORS.Surface) end
			DrawIcon(tEntry, RY(6), h / 2 - RY(15), RY(30))
			draw.SimpleText(sName, sFont, RY(44), h / 2, bSelected and COLORS.Brand or COLORS.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("x" .. tEntry.count, sFont, w - RY(8), h / 2, COLORS.Soft, TEXT_ALIGN_RIGHT,
				TEXT_ALIGN_CENTER)
		end
		vRow.DoClick = function()
			tState.selected = iIndex
			tState.quantity = 1
			vMenu:Remove()
		end
	end

	return vMenu
end

local function CreatePicker(vPop, tState, iX, iY, iW, iH)
	local sFont = Aeris:Font(22, "Bold")

	local vPick = vPop:Add("Aeris:Button")
	tState.vPick = vPick
	vPick:SetPos(iX, iY)
	vPick:SetSize(iW, iH)
	vPick:SetText("")
	vPick.Paint = function(_, w, h)
		local tEntry = tState.items[tState.selected]
		UI.DrawSky(RY(16), 0, 0, w, h)
		if not tEntry then
			draw.SimpleText("Inventaire vide", sFont, w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		local iIcon = RY(112)
		DrawIcon(tEntry, (w - iIcon) / 2, (h - iIcon) / 2 - RY(14), iIcon)
		draw.SimpleText(UI.Fit(GetItemName(tEntry), sFont, w - RY(24)), sFont, w / 2, h - RY(30), color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if #tState.items > 1 then
			Argon.RNDX.DrawMaterial(0, w - RY(30), RY(16), RY(16), RY(16), color_white, tMat.icon_dropdown)
		end
	end
	vPick.DoClick = function()
		if #tState.items <= 1 then return end
		if IsValid(tState.vItemList) then
			tState.vItemList:Remove()
			return
		end

		tState.vItemList = CreateItemList(vPop, tState, iX, iY + RY(44), RY(300))
	end
end

local function CreateNumberEntry(vField, iX, iW, fnGet, fnSet)
	local vEntry = vField:Add("DTextEntry")
	vEntry:SetPos(iX, RY(FIELD_H - FIELD_BTN) / 2)
	vEntry:SetSize(iW, RY(FIELD_BTN))
	vEntry:SetNumeric(true)
	vEntry:SetFont(Aeris:Font(25, "Bold"))
	vEntry:SetPaintBackground(false)
	vEntry:SetDrawLanguageID(false)
	vEntry:SetText(tostring(fnGet()))
	vEntry.Paint = function(self)
		self:DrawTextEntryText(COLORS.Text, Aeris.HUD.Colors.BrandLight, COLORS.Text)
	end
	vEntry.OnChange = function(self)
		local iValue = tonumber(self:GetText())
		if iValue then fnSet(math.floor(iValue)) end
	end
	vEntry.OnLoseFocus = function(self)
		self:SetText(tostring(fnGet()))
	end
	vEntry.Think = function(self)
		if self:HasFocus() then return end

		local sValue = tostring(fnGet())
		if self:GetText() ~= sValue then self:SetText(sValue) end
	end
end

local function CreateNumberField(vPop, tField)
	local RNDX = Argon.RNDX
	local iW, iH = tField.w, RY(FIELD_H)
	local iBtn = RY(FIELD_BTN)
	local iBtnPad = (iH - iBtn) / 2
	local iEntryX = iBtn + iBtnPad * 2 + (tField.coin and RY(30) or 0)

	local vField = vPop:Add("DPanel")
	vField:SetPos(tField.x, tField.y)
	vField:SetSize(iW, iH)
	vField.Paint = function(_, w, h)
		RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card)
		if tField.coin then
			RNDX.DrawMaterial(0, iEntryX - RY(28), h / 2 - RY(12), RY(24), RY(24), color_white, tMat.coin)
		end
	end

	local function AddStep(sSign, iX, iAmount)
		local vStep = vField:Add("Aeris:Button")
		vStep:SetPos(iX, iBtnPad)
		vStep:SetSize(iBtn, iBtn)
		vStep:SetText("")
		vStep.ClickSound = "common_item_count"
		vStep.Paint = function(self, w, h)
			local bHover = self:IsHovered()
			RNDX.Draw(RY(10), 0, 0, w, h, bHover and COLORS.Brand or color_white)
			draw.SimpleText(sSign, Aeris:Font(25, "Bold"), w / 2, h / 2, bHover and color_white or COLORS.Brand,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vStep.DoClick = function()
			tField.Set(tField.Get() + iAmount)
		end
	end
	AddStep("-", iBtnPad, -tField.step)
	AddStep("+", iW - iBtn - iBtnPad, tField.step)
	CreateNumberEntry(vField, iEntryX, iW - iEntryX - iBtn - iBtnPad * 2, tField.Get, tField.Set)
end

local function CreateDurations(vPop, tState, iX, iY, iW, iH)
	local iGap = RY(8)
	local iBtnW = (iW - (#CFG.Durations - 1) * iGap) / #CFG.Durations

	for iIndex, tDuration in ipairs(CFG.Durations) do
		local vDuration = vPop:Add("Aeris:Button")
		vDuration:SetPos(iX + (iIndex - 1) * (iBtnW + iGap), iY)
		vDuration:SetSize(iBtnW, iH)
		vDuration:SetText("")
		vDuration.Paint = function(self, w, h)
			local bActive = tState.duration == iIndex
			local cFill = self:IsHovered() and COLORS.CardHover or COLORS.Card
			Argon.RNDX.Draw(RY(14), 0, 0, w, h, bActive and COLORS.Brand or cFill)
			draw.SimpleText(tDuration.label, Aeris:Font(22, "Bold"), w / 2, h / 2 - RY(10),
				bActive and color_white or COLORS.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Frais : " .. tDuration.fee, Aeris:Font(18, "Medium"), w / 2, h / 2 + RY(11),
				bActive and color_white or COLORS.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vDuration.DoClick = function()
			tState.duration = iIndex
		end
	end
end

local function SendListing(vOverlay, tState)
	local tEntry = tState.items[tState.selected]
	local tDuration = CFG.Durations[tState.duration]
	if (LocalPlayer():getDarkRPVar("money") or 0) < tDuration.fee then
		if DarkRP.notify then
			DarkRP.notify(LocalPlayer(), 1, 5, "Vous n'avez pas assez d'argent pour les frais de mise en vente.")
		end
		return
	end

	Aeris.HDV.SendAction("Aeris:HDV:AddListing", function()
		net.WriteString(tEntry.classname)
		net.WriteUInt(tState.quantity, 16)
		net.WriteUInt(tState.price, 32)
		net.WriteUInt(tDuration.hours, 8)
	end)
	vOverlay:Remove()
end

local function CreateOverlay()
	local vOverlay = vgui.Create("EditablePanel")
	vOverlay:SetSize(ScrW(), ScrH())
	vOverlay:MakePopup()
	vOverlay:SetZPos(500)
	vOverlay:SetAlpha(0)
	vOverlay:AlphaTo(255, 0.18, 0)
	vOverlay.Paint = function(_, w, h)
		surface.SetDrawColor(0, 0, 0, 160)
		surface.DrawRect(0, 0, w, h)
	end
	vOverlay.OnMousePressed = function(self, iCode)
		if iCode == MOUSE_LEFT then self:Remove() end
	end

	return vOverlay
end

function Aeris.HDV.OpenSellDialog()
	if IsValid(Aeris.HDV.vSellDialog) then Aeris.HDV.vSellDialog:Remove() end

	UI = Aeris.NPC.UI
	COLORS = UI.Colors

	local tState = {items = Aeris.HDV.GetSellableItems(), selected = 1, price = 100, quantity = 1, duration = 1}
	local iTop, iPad = RY(21), RY(PAD)
	local iPopW, iPopH = RY(POP_W), RY(POP_H) + iTop
	local iBodyY = iTop + RY(38)
	local iFieldX = iPad + RY(ITEM_W) + RY(20)
	local iFieldW = iPopW - iFieldX - iPad
	local iBlockH = RY(LABEL_H + FIELD_H + ROW_GAP)
	local iButtonY = iPopH - iPad - RY(48)

	local vOverlay = CreateOverlay()
	Aeris.HDV.vSellDialog = vOverlay

	local vPop = vOverlay:Add("EditablePanel")
	vPop:SetSize(iPopW, iPopH)
	vPop:Center()
	vPop.OnMousePressed = function() end
	vPop.Paint = function(_, w, h)
		local tEntry = tState.items[tState.selected]
		Argon.RNDX.Draw(RY(24), 0, iTop, w, h - iTop, COLORS.Panel)
		UI.DrawName("Mettre en vente", iPad, 0, 25, iTop * 2)

		local tLabels = {"Prix unitaire", "Quantité (max. " .. (tEntry and tEntry.count or 0) .. ")", "Durée"}
		for iLabel, sLabel in ipairs(tLabels) do
			draw.SimpleText(sLabel, Aeris:Font(20, "SemiBold"), iFieldX + RY(2),
				iBodyY + (iLabel - 1) * iBlockH + RY(9), COLORS.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	vPop.Think = function()
		local vList = tState.vItemList
		if not IsValid(vList) or not input.IsMouseDown(MOUSE_LEFT) or tState.vPick:IsHovered() then return end

		local iMouseX, iMouseY = vList:CursorPos()
		local bInside = iMouseX >= 0 and iMouseY >= 0 and iMouseX <= vList:GetWide() and iMouseY <= vList:GetTall()
		if not bInside then vList:Remove() end
	end

	CreatePicker(vPop, tState, iPad, iBodyY, RY(ITEM_W), iButtonY - RY(16) - iBodyY)
	CreateNumberField(vPop, {
		x = iFieldX,
		y = iBodyY + RY(LABEL_H),
		w = iFieldW,
		step = PRICE_STEP,
		coin = true,
		Get = function() return tState.price end,
		Set = function(iValue) tState.price = math.Clamp(iValue, 1, PRICE_MAX) end
	})
	CreateNumberField(vPop, {
		x = iFieldX,
		y = iBodyY + iBlockH + RY(LABEL_H),
		w = iFieldW,
		step = 1,
		Get = function() return tState.quantity end,
		Set = function(iValue)
			local tEntry = tState.items[tState.selected]
			tState.quantity = math.Clamp(iValue, 1, math.min(tEntry and tEntry.count or 1, QUANTITY_MAX))
		end
	})

	local iDurationY = iBodyY + iBlockH * 2 + RY(LABEL_H)
	CreateDurations(vPop, tState, iFieldX, iDurationY, iFieldW, iButtonY - RY(16) - iDurationY)

	local tSubmit = {label = "Mettre en vente"}
	tSubmit.run = tState.items[1] and function() SendListing(vOverlay, tState) end or nil

	local vSubmit = UI.CreateButton(vPop, function()
		local iFee = CFG.Durations[tState.duration].fee
		tSubmit.price = iFee > 0 and iFee or nil

		return tSubmit
	end)
	vSubmit:SetSize(iPopW - iPad * 2, RY(48))
	vSubmit:SetPos(iPad, iButtonY)

	local vClose = UI.CreateCloseButton(vPop, function() vOverlay:Remove() end)
	vClose:SetPos(iPopW - iPad - vClose:GetWide(), iTop - vClose:GetTall() / 2)
end

