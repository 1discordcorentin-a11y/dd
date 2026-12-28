-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/marchand/client/interface.lua
local FRAME_H = 600
local GRID_COLS, GRID_GAP = 5, 10
local CARD_H = 206
local FOOTER_H = 48
local FALLBACK_MODEL = "models/Humans/Group01/male_07.mdl"

local UI, COLORS

local function Notify(sText)
	if DarkRP and DarkRP.notify then
		DarkRP.notify(LocalPlayer(), 1, 5, sText)
	end
end

local function FormatTime(iSeconds)
	return string.format("%02d:%02d:%02d", math.floor(iSeconds / 3600), math.floor(iSeconds % 3600 / 60), iSeconds % 60)
end

local function GetLiveCount(iSlot)
	local tLive = Aeris.Marchand.Client.stock[iSlot]

	return tLive and tLive.count or 0
end

local function CreateItemCard(vFrame, vGrid, iSlot, tSlot, tItem)
	local iPrice = tSlot.price or 0
	local iIcon = RY(88)
	local sNameFont, sPriceFont = Aeris:Font(20, "Bold"), Aeris:Font(22, "Bold")
	local sName = UI.Fit(tItem.name, sNameFont, vGrid.iCardW - RY(20))
	local iPriceW = UI.GetPriceWidth(iPrice, sPriceFont)

	local vCard = vGrid:Add("Aeris:Button")
	vCard:SetSize(vGrid.iCardW, RY(CARD_H))
	vCard:SetText("")
	vCard.Paint = function(self, w, h)
		local iCount = GetLiveCount(iSlot)
		UI.DrawCard(self, w, h, vFrame.iSelectedSlot == iSlot)
		Argon.RNDX.DrawMaterial(0, (w - iIcon) / 2, RY(26), iIcon, iIcon,
			ColorAlpha(color_white, iCount > 0 and 255 or 80), Argon:Material(tItem.icon))
		draw.SimpleText("x" .. iCount, Aeris:Font(19, "SemiBold"), w - RY(12), RY(18), COLORS.Soft, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_CENTER)
		draw.SimpleText(sName, sNameFont, w / 2, RY(140), COLORS.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.DrawPrice(iPrice, (w - iPriceW) / 2, RY(172), sPriceFont, UI.GetPriceColor(iPrice))
	end
	vCard.DoClick = function()
		if GetLiveCount(iSlot) > 0 then vFrame.iSelectedSlot = iSlot end
	end

	return vCard
end

local function CreateGrid(vFrame, iY)
	local iGap = RY(GRID_GAP)

	local vGrid = vFrame:Add("DPanel")
	vGrid:SetPos(RY(UI.MAIN_X), iY)
	vGrid:SetSize(RY(UI.MAIN_W), RY(CARD_H) * 2 + iGap)
	vGrid:SetPaintBackground(false)
	vGrid.iCardW = (vGrid:GetWide() - (GRID_COLS - 1) * iGap) / GRID_COLS
	UI.SlideIn(vGrid, vFrame, 0.08, 1, 0)

	function vFrame:RefreshStock()
		vGrid:Clear()

		local iOrder = 0
		for iSlot = 1, Aeris.Marchand.Config.MaxSlots do
			local tSlot = Aeris.Marchand.Client.stock[iSlot]
			local tItem = tSlot and Aeris.Items[tSlot.classname]
			if not tItem then continue end

			local vCard = CreateItemCard(self, vGrid, iSlot, tSlot, tItem)
			local iRow = math.floor(iOrder / GRID_COLS)
			vCard:SetPos(iOrder % GRID_COLS * (vGrid.iCardW + iGap), iRow * (RY(CARD_H) + iGap))
			iOrder = iOrder + 1
		end

		if self.iSelectedSlot and GetLiveCount(self.iSelectedSlot) <= 0 then
			self.iSelectedSlot = nil
		end
	end
	vFrame:RefreshStock()
end

local function SendBuy(eNPC, iSlot, iQuantity)
	if not IsValid(eNPC) then return end

	net.Start("Aeris:Marchand:Buy")
	net.WriteEntity(eNPC)
	net.WriteUInt(iSlot, 4)
	net.WriteUInt(iQuantity, 16)
	net.SendToServer()
end

local function BuyQuantity(vFrame, sQuantity, iPrice)
	local iQuantity = tonumber(sQuantity)
	if not iQuantity or iQuantity < 1 or iQuantity ~= math.floor(iQuantity) then
		Notify("Quantité invalide.")
		return
	end

	local tLive = Aeris.Marchand.Client.stock[vFrame.iSelectedSlot]
	if not tLive or (tLive.count or 0) <= 0 then
		Notify("Cet article n'est plus en stock.")
		return
	end

	iQuantity = math.min(iQuantity, tLive.count)
	if (LocalPlayer():getDarkRPVar("money") or 0) < (tLive.price or iPrice) * iQuantity then
		Notify("Vous n'avez pas assez d'argent.")
		return
	end

	SendBuy(vFrame.eNPC, vFrame.iSelectedSlot, iQuantity)
end

local function BuySelected(vFrame)
	if not vFrame.iSelectedSlot then
		Notify("Sélectionnez un article à acheter.")
		return
	end

	local tSlot = Aeris.Marchand.Client.stock[vFrame.iSelectedSlot]
	local iStock = tSlot and tSlot.count or 0
	if iStock <= 0 then
		Notify("Cet article n'est plus en stock.")
		return
	end

	if iStock <= 1 then
		SendBuy(vFrame.eNPC, vFrame.iSelectedSlot, 1)
		return
	end

	local tItem = Aeris.Items[tSlot.classname]
	Aeris.Modals:CreateModal({
		title = "Quantité",
		content = "Combien de \"" .. (tItem and tItem.name or tSlot.classname) .. "\" voulez-vous acheter ?",
		type = "textentry",
		placeholder = "Max. " .. iStock,
		confirm = "Acheter",
		callback = function(_, tCallbackData)
			BuyQuantity(vFrame, tCallbackData.entry_value, tSlot.price or 0)
		end
	})
end

function Aeris.Marchand:OpenMenu(eNPC)
	UI = Aeris.NPC.UI
	COLORS = UI.Colors
	self:RequestSync(eNPC)

	local iFooterY = RY(FRAME_H - UI.PADDING - FOOTER_H)
	local iMainX, iMainW, iBuyW = RY(UI.MAIN_X), RY(UI.MAIN_W), RY(170)

	local vFrame = UI.CreateFrame(self, FRAME_H, "Marchand itinérant")
	vFrame.eNPC = eNPC
	UI.CreateSidebar(vFrame, eNPC, FALLBACK_MODEL)
	CreateGrid(vFrame, RY(UI.CONTENT_Y))

	local vTimer = vFrame:Add("DPanel")
	vTimer:SetPos(iMainX, iFooterY)
	vTimer:SetSize(iMainW - iBuyW, RY(FOOTER_H))
	vTimer.Paint = function(_, _, h)
		local iIcon = RY(20)
		Argon.RNDX.DrawMaterial(0, RY(4), (h - iIcon) / 2, iIcon, iIcon, COLORS.Soft,
			Argon:Material("aeris/marchand/time.png"))
		draw.SimpleText("Prochain déplacement dans " .. FormatTime(self:GetRelocateRemaining()),
			Aeris:Font(20, "Medium"), RY(32), h / 2, COLORS.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	UI.SlideIn(vTimer, vFrame, 0.1, 0, 1)

	local vBuy = UI.CreateButton(vFrame, {label = "Acheter", run = function() BuySelected(vFrame) end})
	vBuy:SetPos(iMainX + iMainW - iBuyW, iFooterY)
	vBuy:SetSize(iBuyW, RY(FOOTER_H))
	UI.SlideIn(vBuy, vFrame, 0.1, 0, 1)
end

function Aeris.Marchand:CloseMenu()
	if IsValid(self.vInterface) then self.vInterface:Close() end
end

function Aeris.Marchand:IsMenuOpen()
	return IsValid(self.vInterface)
end

