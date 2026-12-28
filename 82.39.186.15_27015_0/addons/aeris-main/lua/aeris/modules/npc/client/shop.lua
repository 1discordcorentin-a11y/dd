-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/npc/client/shop.lua
local UI = Aeris.NPC.UI
local COLORS = UI.Colors

local FRAME_H = 690
local FOOTER_H = 48
local ICON_SIZE = 44
local NAME_X = 66
local COUNT_X = 0.56
local PRICE_X = 0.7
local BUTTON_W, BUTTON_H = 112, 38
local STEP_SIZE = 30

local function GetItem(tEntry)
	return Aeris.Items[tEntry.classname] or tEntry.name and tEntry or nil
end

local function GetName(tEntry)
	local tItem = GetItem(tEntry)

	return tItem and tItem.name or tEntry.classname
end

local function CreateStep(vRow, sSign, iX, fnOnClick)
	local iSize = RY(STEP_SIZE)

	local vStep = vRow:Add("Aeris:Button")
	vStep:SetSize(iSize, iSize)
	vStep:SetPos(iX - iSize / 2, (vRow:GetTall() - iSize) / 2)
	vStep:SetText("")
	vStep.Paint = function(self, w, h)
		self.flHover = Lerp(FrameTime() * 12, self.flHover or 0, self:IsHovered() and 1 or 0)
		Argon.RNDX.Draw(RY(10), 0, 0, w, h, COLORS.Surface:Lerp(COLORS.Brand, self.flHover))
		draw.SimpleText(sSign, Aeris:Font(25, "Bold"), w / 2, h / 2, COLORS.Brand:Lerp(color_white, self.flHover),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vStep.DoClick = fnOnClick
end

local function CreateItemIcon(vRow, tItem)
	local iSize = RY(ICON_SIZE)
	local iX, iY = RY(8), (vRow:GetTall() - iSize) / 2
	if tItem.icon then
		local mIcon = Argon:Material(tItem.icon)

		return function()
			Argon.RNDX.DrawMaterial(0, iX, iY, iSize, iSize, color_white, mIcon)
		end
	end
	if not tItem.model then return function() end end

	local vModel = vRow:Add("ModelImage")
	vModel:SetPos(iX, iY)
	vModel:SetSize(iSize, iSize)
	vModel:SetModel(tItem.model)
	vModel:SetPaintedManually(true)

	return function()
		vModel:PaintManual()
	end
end

local function CreateRow(vList, tShop, tEntry, iIndex, iRowW, fnUpdateTotal)
	local tItem = GetItem(tEntry)
	if not tItem then return end

	local iCountX, iPriceX = iRowW * COUNT_X, iRowW * PRICE_X
	local sFont = Aeris:Font(23, "Bold")
	local sName = UI.Fit(tItem.name or tEntry.classname, sFont, iCountX - RY(STEP_SIZE * 2 + NAME_X + 20))
	local cRarity = tShop.GetRarity(tEntry.classname)
	local fnDrawIcon

	local vRow = UI.CreateRow(vList, iIndex, function(_, h)
		fnDrawIcon()
		Argon.RNDX.DrawCircle(RY(NAME_X), h / 2, RY(8), cRarity)
		draw.SimpleText(sName, sFont, RY(NAME_X + 14), h / 2, COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local iCount = tShop.GetCount(tEntry)
		draw.SimpleText("x" .. iCount, sFont, iCountX, h / 2, iCount > 0 and COLORS.Text or COLORS.Disabled,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.DrawPrice(tEntry.price, iPriceX, h / 2, sFont, COLORS.Text, RY(22))
	end)
	fnDrawIcon = CreateItemIcon(vRow, tItem)

	if tShop.AddCount then
		for sSign, iAmount in pairs({["-"] = -1, ["+"] = 1}) do
			CreateStep(vRow, sSign, iCountX + RY(42) * iAmount, function()
				tShop.AddCount(tEntry, iAmount)
				fnUpdateTotal()
			end)
		end
	end

	local tAction = {label = tShop.action}
	local function RunAction()
		tShop.Run(tEntry)
	end

	local vAction = UI.CreateButton(vRow, function()
		tAction.run = tShop.GetCount(tEntry) > 0 and RunAction or nil

		return tAction
	end)
	vAction:SetSize(RY(BUTTON_W), RY(BUTTON_H))
	vAction:SetPos(iRowW - RY(BUTTON_W), (vRow:GetTall() - RY(BUTTON_H)) / 2)
end

function UI.OpenShop(tModule, eNPC, tShop)
	local tUI = tModule.Config.UI
	local iMainX, iMainW = RY(UI.MAIN_X), RY(UI.MAIN_W)
	local iListY = RY(UI.CONTENT_Y - 12)
	local iFooterY = RY(FRAME_H - UI.PADDING - FOOTER_H)
	local iTotal = 0

	local vFrame = UI.CreateFrame(tModule, FRAME_H, tUI.title)
	UI.CreateSidebar(vFrame, eNPC, tUI.npc_model)

	local vList = UI.CreateScroll(vFrame)
	vList:SetPos(iMainX, iListY)
	vList:SetSize(iMainW, iFooterY - RY(12) - iListY)

	local tAllAction = {label = tShop.actionAll}
	local vTotal = UI.CreateTotal(vFrame, "Total", function() return iTotal end, tShop.GetTotalColor, function()
		tAllAction.run = iTotal > 0 and tShop.RunAll or nil

		return tAllAction
	end)
	vTotal:SetPos(iMainX, iFooterY)
	UI.SlideIn(vTotal, vFrame, 0.1, 0, 1)

	local tEntries = {}
	local function UpdateTotal()
		iTotal = 0
		for _, tEntry in ipairs(tEntries) do
			iTotal = iTotal + tEntry.price * tShop.GetCount(tEntry)
		end
	end

	function vFrame:RefreshList()
		vList:Clear()
		tEntries = tShop.GetEntries()
		table.sort(tEntries, function(a, b)
			return GetName(a) < GetName(b)
		end)
		UpdateTotal()

		for iIndex, tEntry in ipairs(tEntries) do
			CreateRow(vList, tShop, tEntry, iIndex, iMainW - RY(6 + 14), UpdateTotal)
		end
		if #tEntries > 0 or not tShop.empty then return end

		local vEmpty = UI.CreateText(vList, tShop.empty)
		vEmpty:Dock(TOP)
		vEmpty:DockMargin(0, RY(60), 0, 0)
		vEmpty:SetTall(RY(40))
	end
	vFrame:RefreshList()

	return vFrame
end

function UI.OpenBuyback(tModule, eNPC, tShop)
	tShop.action = "Vendre"
	tShop.actionAll = "Tout vendre"

	function tShop.GetCount(tEntry)
		return Aeris.Inventory.Client.items and Aeris.Inventory.Client.items[tEntry.classname] or 0
	end

	local vFrame = UI.OpenShop(tModule, eNPC, tShop)
	Aeris.Inventory:OnClientInventoryUpdated(function()
		if not IsValid(vFrame) or vFrame.bClosing then return end

		vFrame:RefreshList()
	end)
end

