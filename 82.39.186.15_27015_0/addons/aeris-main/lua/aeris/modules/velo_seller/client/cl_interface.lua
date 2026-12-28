-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/client/cl_interface.lua
local CFG = Aeris.VeloSeller.Config
local cUI = CFG.UI
local UI = Aeris.NPC.UI
local COLORS = UI.Colors

local FRAME_H = 610
local GRID_COLS, GRID_ROWS = 3, 2
local CARD_W, CARD_H, CARD_GAP = 176, 196, 10
local VISUAL_H = 120
local GRID_Y = 52
local BUTTON_H = 44
local TINT_AMOUNT = 0.3
local LOCKED_ALPHA = 110

local CARD_MODEL = {
	fitMode = "full",
	distanceMult = 1.2,
	fovBase = 40,
	yaw = 35
}

local PREVIEW_MODEL = {
	distanceMult = 1.2,
	fovBase = 45,
	yaw = 35,
	interactive = true
}

local BOARD_MODEL = {
	distanceMult = 1.3,
	fovBase = 45,
	yaw = 35,
	interactive = true
}
local BOARD_MINS, BOARD_MAXS = Vector(-12, -12, -47), Vector(12, 12, 47)
local BOARD_TURN = Angle(-90, 180, 0)
local BOARD_LIGHT = 0.9

local function IsSkin(tEntry)
	return tEntry.kind == "skin"
end

local function HasInventoryItem(sClass)
	local tItems = Aeris.Inventory.Client.items

	return tItems ~= nil and (tItems[sClass] or 0) > 0
end

local function IsVehicleOwned(sVehicle)
	return HasInventoryItem(CFG.Vehicles[sVehicle].item)
end

local function IsOwned(tEntry)
	if IsSkin(tEntry) then return Aeris.VeloSeller.Owned[tEntry.id] == true end

	return HasInventoryItem(tEntry.class)
end

local function IsEquipped(tEntry)
	return IsSkin(tEntry) and Aeris.VeloSeller.Equipped[tEntry.vehicle] == tEntry.id
end

local function GetRarity(tEntry)
	return Aeris.Inventory.Draw.GetRarity(tEntry.rarity)
end

local function IsLocked(tEntry)
	return tEntry.price == nil and not IsOwned(tEntry)
end

local function BuildEntries()
	local tEntries = {}

	for _, tShop in ipairs(CFG.Items) do
		local tData = Aeris.Items[tShop.class]
		if tData then
			tEntries[#tEntries + 1] = {
				key = "item:" .. tShop.class,
				kind = "item",
				class = tShop.class,
				board = Aeris.Surf.Boards[tShop.class],
				vehicle = tShop.vehicle,
				color = tData.color,
				name = tData.name,
				rarity = tData.rarity,
				price = tShop.price,
				description = tData.description
			}
		end
	end

	for _, tSkin in ipairs(CFG.Skins) do
		tEntries[#tEntries + 1] = {
			key = "skin:" .. tSkin.id,
			kind = "skin",
			id = tSkin.id,
			vehicle = tSkin.vehicle,
			name = tSkin.name,
			rarity = tSkin.rarity,
			price = tSkin.price,
			color = tSkin.color,
			skin = tSkin,
			description = "Skin pour " .. CFG.Vehicles[tSkin.vehicle].label .. ". Les stats ne changent pas."
		}
	end

	return tEntries
end

local function MatchesFilter(tEntry, sFilter)
	if sFilter == "all" then return true end
	if sFilter == "owned" then return IsOwned(tEntry) end

	return tEntry.vehicle == sFilter
end

local function GetFilteredItems(tState)
	local tFiltered = {}

	for _, tEntry in ipairs(tState.entries) do
		local bSearch = tState.search == "" or string.find(string.lower(tEntry.name), tState.search, 1, true)
		if bSearch and MatchesFilter(tEntry, tState.filter) then
			tFiltered[#tFiltered + 1] = tEntry
		end
	end

	return tFiltered
end

local function DrawBoard(vModel, ent)
	local mBoard = Matrix()
	mBoard:SetAngles(ent:GetAngles())
	mBoard:Rotate(BOARD_TURN)
	for iSide = BOX_FRONT, BOX_BOTTOM do
		render.SetModelLighting(iSide, BOARD_LIGHT, BOARD_LIGHT, BOARD_LIGHT)
	end
	Aeris.Surf:DrawBoard(vModel.tBoard, mBoard)

	return false
end

local function ApplySkin(vModel, tEntry)
	if not IsValid(vModel.Entity) then return end

	vModel.tBoard = tEntry.board
	if tEntry.board then
		vModel.PreDrawModel = DrawBoard

		return
	end

	Aeris.VeloSeller:SetSkin(vModel.Entity, Aeris.VeloSeller:GetSkinPaths(tEntry.skin))
	vModel.PreDrawModel = function(_, ent) Aeris.VeloSeller.PushSkin(ent) end
	vModel.PostDrawModel = function(_, ent) Aeris.VeloSeller.PopSkin(ent) end
end

local function DrawState(sText, iX, iCenterY, cText)
	draw.SimpleText(sText, Aeris:Font(19, "SemiBold"), iX, iCenterY, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function DrawCardState(tEntry, iX, iCenterY)
	if IsEquipped(tEntry) then
		DrawState("Équipé", iX, iCenterY, COLORS.Brand)
	elseif IsOwned(tEntry) then
		DrawState("Possédé", iX, iCenterY, COLORS.Good)
	elseif tEntry.price then
		UI.DrawPrice(tEntry.price, iX, iCenterY, Aeris:Font(21, "Bold"), UI.GetPriceColor(tEntry.price))
	else
		DrawState("Coffre", iX, iCenterY, COLORS.Chest)
	end
end

local function CreateItemCard(vGrid, tEntry, tState)
	local bLocked = IsLocked(tEntry)
	local cRarity = GetRarity(tEntry).color
	local iPad, iVisual = RY(14), RY(VISUAL_H)
	local sFont = Aeris:Font(21, "Bold")
	local sName = UI.Fit(tEntry.name, sFont, RY(CARD_W - 18) - iPad * 2)

	local vCard = vGrid:Add("Aeris:Button")
	vCard:SetSize(RY(CARD_W), RY(CARD_H))
	vCard:SetText("")
	vCard.Paint = function(self, w, h)
		UI.DrawCard(self, w, h, tState.sel == tEntry)
		draw.SimpleText(sName, sFont, iPad, h - RY(48), bLocked and COLORS.Soft or COLORS.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		Argon.RNDX.DrawCircle(w - iPad - RY(4), h - RY(48), RY(8), cRarity)
		DrawCardState(tEntry, iPad, h - RY(23))
	end
	vCard.DoClick = function()
		tState.Select(tEntry)
	end

	if tEntry.board then
		local vIcon = vCard:Add("DPanel")
		vIcon:SetSize(iVisual, iVisual)
		vIcon:SetPos((RY(CARD_W) - iVisual) / 2, RY(8))
		vIcon:SetMouseInputEnabled(false)
		vIcon.Paint = function(_, w, h)
			Argon.RNDX.DrawMaterial(0, 0, 0, w, h, color_white, Argon:Material(tEntry.board.icon))
		end

		return vCard
	end

	local vModel = Aeris.ModelView:SetupPanel(vCard, {
		model = CFG.Vehicles[tEntry.vehicle].model,
		settings = CARD_MODEL,
		key = "vModel",
		size = {iVisual, iVisual},
		pos = {(RY(CARD_W) - iVisual) / 2, RY(8)}
	})
	vModel:SetMouseInputEnabled(false)
	if bLocked then vModel:SetAlpha(LOCKED_ALPHA) end
	ApplySkin(vModel, tEntry)

	return vCard
end

local function GetPreviewAction(tState)
	local tEntry = tState.sel
	if not tEntry then
		return {label = "Sélectionnez un article"}
	end

	local V = Aeris.VeloSeller
	local bOwned = IsOwned(tEntry)

	if not IsSkin(tEntry) then
		if bOwned then
			return {label = "Déjà possédé"}
		end

		return {
			label = "Acheter",
			price = tEntry.price,
			run = (LocalPlayer():getDarkRPVar("money") or 0) >= tEntry.price
				and function() V:BuyItem(tState.eNPC, tEntry.class) end or nil
		}
	end

	if IsEquipped(tEntry) then
		return {
			label = "Retirer le skin",
			danger = true,
			run = function() V:Equip(tState.eNPC, tEntry.vehicle, "") end
		}
	end

	if not IsVehicleOwned(tEntry.vehicle) then
		return {label = "Achetez d'abord " .. CFG.Vehicles[tEntry.vehicle].need}
	end

	if bOwned then
		return {
			label = "Équiper",
			run = function() V:Equip(tState.eNPC, tEntry.vehicle, tEntry.id) end
		}
	end

	if not tEntry.price then
		return {label = "Dans les coffres"}
	end

	return {
		label = "Acheter",
		price = tEntry.price,
		run = (LocalPlayer():getDarkRPVar("money") or 0) >= tEntry.price
			and function() V:BuySkin(tState.eNPC, tEntry.id) end or nil
	}
end

local function SetPreviewModel(tState)
	local vModel = tState.vStage.vModel
	if not tState.sel then return end

	local tSettings = tState.sel.board and BOARD_MODEL or PREVIEW_MODEL
	Aeris.ModelView:ApplyModel(vModel, CFG.Vehicles[tState.sel.vehicle].model, tSettings)
	local vMin, vMax = vModel.Entity:GetRenderBounds()
	if tState.sel.board then vMin, vMax = BOARD_MINS, BOARD_MAXS end
	local vLookAt, vCamPos, iFov = Aeris.ModelView:ComputeHudCameraFromBounds(vMin, vMax, tSettings)
	vModel:SetFOV(iFov)
	Aeris.ModelView:StoreBaseCamera(vModel, vLookAt, vCamPos, iFov)
	Aeris.ModelView:ApplyOrbitCamera(vModel)
	vModel.bFitted = true
	ApplySkin(vModel, tState.sel)
end

local function CreatePreview(vContent, tState, iX, iW, iH)
	local iStageH = RY(270)
	local sFont = Aeris:Font(19, "Medium")

	tState.vStage = UI.CreateStage(vContent, iX, RY(GRID_Y), iW, iStageH, {settings = PREVIEW_MODEL}, function()
		return tState.sel and tState.sel.color
	end)

	local vText = vContent:Add("DPanel")
	vText:SetPos(iX, RY(GRID_Y) + iStageH + RY(12))
	vText:SetSize(iW, iH - RY(GRID_Y + BUTTON_H + 22) - iStageH)
	vText.Paint = function(_, w)
		local tEntry = tState.sel
		if not tEntry then return end

		local sText = IsSkin(tEntry) and "Skin " .. CFG.Vehicles[tEntry.vehicle].label or tEntry.description
		draw.DrawText(DarkRP.textWrap(sText, sFont, w), sFont, 0, 0, COLORS.Soft)
	end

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

	UI.CreateDropdown(vContent, 0, 0, RY(200), RY(UI.BAR_H), CFG.Filters, function(sId)
		tState.filter = sId
		tState.page = 1
		tState.RefreshGrid()
	end)
	UI.CreateSearch(vContent, RY(210), 0, RY(230), RY(UI.BAR_H), "Rechercher...", function(sSearch)
		tState.search = string.lower(sSearch)
		tState.page = 1
		tState.RefreshGrid(false)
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

function Aeris.VeloSeller:OpenInterface(eNPC)
	self:RequestOwned()
	Aeris.Inventory:RequestSync()

	local tState = {
		eNPC = eNPC,
		page = 1,
		perPage = cUI.per_page,
		filter = "all",
		search = "",
		entries = BuildEntries()
	}

	function tState.CountItems()
		return #GetFilteredItems(tState)
	end

	function tState.RefreshGrid(bAnimate)
		UI.FillGrid(tState.vGrid, tState, GetFilteredItems(tState), GRID_COLS, RY(CARD_GAP),
			"Aucun article ne correspond à ces filtres.", function(vGrid, tEntry)
				return CreateItemCard(vGrid, tEntry, tState)
			end, bAnimate)
	end

	function tState.Select(tEntry)
		tState.sel = tEntry
		SetPreviewModel(tState)
	end

	local vFrame = UI.CreateFrame(self, FRAME_H, cUI.title)
	UI.CreateSidebar(vFrame, eNPC, cUI.npc_model, UI.OpenChests(vFrame))
	CreateContent(vFrame, tState)

	tState.Select(tState.entries[1])
	tState.RefreshGrid()

	self.RefreshInterface = function()
		if not IsValid(vFrame) or vFrame.bClosing then return end

		tState.RefreshGrid(false)
	end
end

