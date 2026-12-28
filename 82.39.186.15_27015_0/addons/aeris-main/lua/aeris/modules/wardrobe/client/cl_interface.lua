-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/wardrobe/client/cl_interface.lua
local CFG = Aeris.Wardrobe.Config
local cUI = CFG.UI
local UI = Aeris.NPC.UI
local COLORS = UI.Colors

local TAB_SHOP, TAB_WARDROBE = 1, 2

local FRAME_H = 610
local GRID_COLS, GRID_ROWS = 3, 2
local CARD_W, CARD_H, CARD_GAP = 176, 196, 10
local VISUAL_H = 120
local GRID_Y = 52
local BUTTON_H = 44
local SWATCH_COLS, SWATCH_SIZE, SWATCH_GAP = 8, 26, 6

local PREVIEW_CAMERA = {yaw = 35, interactive = true}
local PREVIEW_FOV = 35
local PREVIEW_LOOK = Vector(0, 0, 35)
local PREVIEW_POS = Vector(40, 40, 42)

local function GetOrigin(tItem)
	return tItem.source or "free"
end

local function IsItemOwned(tItem)
	return tItem.source == nil or Aeris.Wardrobe:IsOwned(tItem.slot, tItem.index)
end

local function GetSlotFilters()
	local tFilters = {{id = "all", label = "Toutes les pièces"}}
	for _, tSlot in ipairs(Aeris.Wardrobe:GetSlots()) do
		tFilters[#tFilters + 1] = {id = tSlot.id, label = tSlot.label}
	end

	return tFilters
end

local function BuildShopItems()
	return Aeris.Wardrobe:GetItems(function(tItem) return tItem.source ~= nil end)
end

local function BuildWardrobeItems()
	return Aeris.Wardrobe:GetItems(IsItemOwned)
end

local function MatchesOrigin(tItem, sFilter)
	if sFilter == "all" then return true end
	if sFilter == "missing" then return not IsItemOwned(tItem) end

	return GetOrigin(tItem) == sFilter
end

local function GetFilteredItems(tState)
	local tAll = tState.tab == TAB_SHOP and tState.shopItems or tState.wardrobeItems
	local tFiltered = {}

	for _, tItem in ipairs(tAll) do
		local bSlot = tState.slotFilter == "all" or tItem.slot == tState.slotFilter
		if bSlot and MatchesOrigin(tItem, tState.originFilter[tState.tab]) then
			tFiltered[#tFiltered + 1] = tItem
		end
	end

	return tFiltered
end

local function DrawItemVisual(tItem, x, y, iSize)
	Argon.RNDX.DrawMaterial(0, x, y, iSize, iSize, color_white, Aeris.ZA.UI.Thumb(tItem.id))
end

local function DrawState(sText, iX, iCenterY, cText)
	draw.SimpleText(sText, Aeris:Font(19, "SemiBold"), iX, iCenterY, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function DrawCardState(tItem, tState, x, cy)
	if Aeris.Wardrobe:IsEquipped(tItem.slot, tItem.index) then
		DrawState("Équipée", x, cy, COLORS.Brand)
		return
	end

	local sOrigin = GetOrigin(tItem)

	if tState.tab == TAB_WARDROBE then
		if sOrigin == "free" then
			DrawState("Base", x, cy, COLORS.Soft)
		elseif sOrigin == "shop" then
			DrawState("Achetée", x, cy, COLORS.Good)
		else
			DrawState("Coffre", x, cy, COLORS.Chest)
		end

		return
	end

	if IsItemOwned(tItem) then
		DrawState("Possédée", x, cy, COLORS.Good)
	elseif sOrigin == "shop" then
		local iPrice = Aeris.Wardrobe:GetPrice(tItem.slot)
		UI.DrawPrice(iPrice, x, cy, Aeris:Font(21, "Bold"), UI.GetPriceColor(iPrice))
	else
		DrawState("Coffre", x, cy, COLORS.Chest)
	end
end

local function CreateItemCard(vGrid, tItem, tState)
	local sKey = Aeris.Wardrobe:GetKey(tItem.slot, tItem.index)
	local sName = Aeris.Wardrobe:GetItemName(tItem.slot, tItem.index)

	local vCard = vGrid:Add("Aeris:Button")
	vCard:SetSize(RY(CARD_W), RY(CARD_H))
	vCard:SetText("")
	vCard.Paint = function(self, w, h)
		local iPad, iVisual = RY(14), RY(VISUAL_H)
		UI.DrawCard(self, w, h, tState.selKey == sKey)
		DrawItemVisual(tItem, (w - iVisual) / 2, RY(8), iVisual)
		draw.SimpleText(sName, Aeris:Font(21, "Bold"), iPad, h - RY(48), COLORS.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		DrawCardState(tItem, tState, iPad, h - RY(23))
	end
	vCard.DoClick = function()
		tState.Select(tItem)
	end

	return vCard
end

local function GetPreviewAction(tState)
	local tItem = tState.sel
	if not tItem then
		return {label = "Sélectionnez une tenue"}
	end

	local W = Aeris.Wardrobe
	local sSlot, iIndex = tItem.slot, tItem.index

	if W:IsEquipped(sSlot, iIndex) and tState.hasNewColor then
		return {
			label = "Changer la couleur",
			run = function() W:EquipItem(sSlot, iIndex, tState.color) end
		}
	end

	if W:IsEquipped(sSlot, iIndex) then
		if not W:IsOptionalSlot(sSlot) then
			return {label = "Équipée"}
		end

		return {
			label = "Retirer",
			danger = true,
			run = function() W:EquipItem(sSlot, 0) end
		}
	end

	if IsItemOwned(tItem) then
		return {
			label = "Équiper",
			run = function() W:EquipItem(sSlot, iIndex, tState.color) end
		}
	end

	if tItem.source ~= "shop" then
		return {label = "Dans les coffres"}
	end

	local iPrice = W:GetPrice(sSlot)
	local bAfford = (LocalPlayer():getDarkRPVar("money") or 0) >= iPrice

	return {
		label = "Acheter",
		price = iPrice,
		run = bAfford and function() W:Buy(tState.eNPC, sSlot, iIndex) end or nil
	}
end

local function UpdatePreviewDraft(tState)
	local tBase = Aeris.Wardrobe:GetLocalDraft()
	tState.baseDraft = tBase
	if not tBase then return end

	local tSheet = table.Copy(Aeris.CharacterCreator:GetSheet(tBase))
	if tState.sel then
		Aeris.Wardrobe:Wear(tSheet, tState.sel.slot, tState.sel.index, tState.color)
	end

	tState.previewDraft = {za = tSheet, zaSlot = 1}
end

local function CreateSwatches(vContent, tState, iX, iY, iW)
	local iSize = RY(SWATCH_SIZE)
	local iStep = (iW - iSize) / (SWATCH_COLS - 1)

	for i, cInk in ipairs(Aeris.ZA.PALETTES.tissu) do
		local vSwatch = vContent:Add("Aeris:Button")
		vSwatch:SetPos(iX + (i - 1) % SWATCH_COLS * iStep, iY + math.floor((i - 1) / SWATCH_COLS) * RY(SWATCH_SIZE + SWATCH_GAP))
		vSwatch:SetSize(iSize, iSize)
		vSwatch:SetText("")
		vSwatch.Paint = function(self, w, h)
			local tColor = tState.color
			local bSelected = tColor and tColor[1] == cInk.r and tColor[2] == cInk.g and tColor[3] == cInk.b
			Argon.RNDX.DrawCircle(w / 2, h / 2, w - RY(4), cInk)
			Argon.RNDX.DrawCircleOutlined(w / 2, h / 2, w, (bSelected or self:IsHovered()) and COLORS.Brand or COLORS.Line,
				bSelected and RY(3) or RY(1))
		end
		vSwatch.DoClick = function()
			tState.color, tState.hasNewColor = {cInk.r, cInk.g, cInk.b}, true
			UpdatePreviewDraft(tState)
		end
	end
end

local function CreatePreview(vContent, tState, iX, iW, iH)
	local iSwatchH = RY(SWATCH_SIZE * 2 + SWATCH_GAP + 10)
	local iStageH = iH - RY(GRID_Y + BUTTON_H + 10) - iSwatchH
	CreateSwatches(vContent, tState, iX, RY(GRID_Y) + iStageH + RY(10), iW)

	local vStage = UI.CreateStage(vContent, iX, RY(GRID_Y), iW, iStageH, {
		model = Aeris.CharacterCreator:GetTrainerHeadModel(Aeris.Wardrobe:GetLocalDraft()),
		settings = PREVIEW_CAMERA
	})
	Aeris.CharacterCreator.BodyParts:HookModelPanel(vStage.vModel, function()
		return tState.previewDraft
	end)
	vStage.vModel:SetFOV(PREVIEW_FOV)
	Aeris.ModelView:StoreBaseCamera(vStage.vModel, PREVIEW_LOOK, PREVIEW_POS, PREVIEW_FOV)
	Aeris.ModelView:ApplyOrbitCamera(vStage.vModel)

	local vAction = UI.CreateButton(vContent, function()
		return GetPreviewAction(tState)
	end)
	vAction:SetSize(iW, RY(BUTTON_H))
	vAction:SetPos(iX, iH - RY(BUTTON_H))
end

local function CreateContent(vFrame, tState)
	local iW, iH = RY(UI.MAIN_W), RY(FRAME_H - UI.PADDING - UI.CONTENT_Y)
	local iGridW = GRID_COLS * RY(CARD_W) + (GRID_COLS - 1) * RY(CARD_GAP)
	local iGridH = GRID_ROWS * RY(CARD_H) + (GRID_ROWS - 1) * RY(CARD_GAP)

	local vContent = vFrame:Add("DPanel")
	vContent:SetPos(RY(UI.MAIN_X), RY(UI.CONTENT_Y))
	vContent:SetSize(iW, iH)
	vContent:SetPaintBackground(false)
	UI.SlideIn(vContent, vFrame, 0.08, 0, 0.6)

	UI.CreateDropdown(vContent, iW - RY(190 + 10 + 200), 0, RY(190), RY(UI.BAR_H), GetSlotFilters(), function(sId)
		tState.slotFilter = sId
		tState.page = 1
		tState.RefreshGrid()
	end)
	tState.vOriginFilter = UI.CreateDropdown(vContent, iW - RY(200), 0, RY(200), RY(UI.BAR_H), CFG.ShopFilters,
		function(sId)
			tState.originFilter[tState.tab] = sId
			tState.page = 1
			tState.RefreshGrid()
		end)

	local vGrid = vContent:Add("DPanel")
	vGrid:SetPos(0, RY(GRID_Y))
	vGrid:SetSize(iGridW, iGridH)
	vGrid:SetPaintBackground(false)
	tState.vGrid = vGrid

	UI.CreatePagination(vContent, tState, 0, iH - RY(UI.PAGE_BTN), iGridW)

	local iPreviewX = iGridW + RY(16)
	CreatePreview(vContent, tState, iPreviewX, iW - iPreviewX, iH)
end

local function FindEquippedItem(tItems)
	for _, tItem in ipairs(tItems) do
		if Aeris.Wardrobe:IsEquipped(tItem.slot, tItem.index) then return tItem end
	end

	return tItems[1]
end

function Aeris.Wardrobe:OpenInterface(eNPC)
	if not self:GetLocalDraft() then
		notification.AddLegacy("Seuls les dresseurs peuvent changer de tenue.", NOTIFY_ERROR, 4)
		surface.PlaySound("buttons/button10.wav")
		return
	end

	self:RequestOwned()

		local tState = {
		eNPC = eNPC,
		tab = TAB_SHOP,
		page = 1,
		perPage = cUI.per_page,
		slotFilter = "all",
		originFilter = {"all", "all"},
		shopItems = BuildShopItems(),
		wardrobeItems = BuildWardrobeItems()
	}

	function tState.CountItems()
		return #GetFilteredItems(tState)
	end

	function tState.RefreshGrid(bAnimate)
		UI.FillGrid(tState.vGrid, tState, GetFilteredItems(tState), GRID_COLS, RY(CARD_GAP),
			"Aucune tenue ne correspond à ces filtres.", function(vGrid, tItem)
				return CreateItemCard(vGrid, tItem, tState)
			end, bAnimate)
	end

	function tState.Select(tItem)
		tState.sel = tItem
		tState.selKey = tItem and self:GetKey(tItem.slot, tItem.index)
		tState.color, tState.hasNewColor = nil, false
		if tItem and self:IsEquipped(tItem.slot, tItem.index) then
			tState.color = Aeris.CharacterCreator:GetSheet(self:GetLocalDraft()).teintes[tItem.slot]
		end
		UpdatePreviewDraft(tState)
	end

	function tState.SwitchTab(iTab)
		if tState.tab == iTab then return end

		tState.tab = iTab
		tState.page = 1
		tState.originFilter[iTab] = "all"
		tState.vOriginFilter:SetOptions(iTab == TAB_SHOP and CFG.ShopFilters or CFG.WardrobeFilters)
		tState.Select(FindEquippedItem(GetFilteredItems(tState)))
		tState.RefreshGrid()
	end

	local vFrame = UI.CreateFrame(self, FRAME_H, cUI.title)
	vFrame.Tick = function()
		if self:GetLocalDraft() ~= tState.baseDraft then
			tState.Select(tState.sel)
		end
	end

	tState.Select(FindEquippedItem(tState.shopItems))
	UI.CreateSidebar(vFrame, eNPC, cUI.npc_model, UI.OpenChests(vFrame))
	CreateContent(vFrame, tState)
	UI.CreateTabBar(vFrame, {"Boutique", "Garde-robe"}, function() return tState.tab end, tState.SwitchTab)
	tState.RefreshGrid()

	self.RefreshInterface = function()
		if not IsValid(vFrame) or vFrame.bClosing then return end

		tState.wardrobeItems = BuildWardrobeItems()
		tState.RefreshGrid(false)
	end
end

function Aeris.Wardrobe:CloseInterface()
	if IsValid(self.vInterface) then
		self.vInterface:Close()
	end
end

