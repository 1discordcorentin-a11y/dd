-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hairdresser/client/cl_interface.lua
local CFG = Aeris.Hairdresser.Config

local FRAME_H = 610
local GRID_COLS, GRID_ROWS = 3, 2
local PER_PAGE = GRID_COLS * GRID_ROWS
local CARD_W, CARD_H, CARD_GAP = 176, 152, 10
local VISUAL_H = 108
local SWATCH_SIZE, SWATCH_X = 28, 86
local BANGS_H = 34
local BUTTON_H = 44

local HEAD_CAM_DIR = Vector(1, 0, 0.05)
local HEAD_LOOK_UP = Vector(0, 0, 4)
local HEAD_FOV = 30
local CARD_YAW = 25
local PREVIEW_CAM_DIST = 36

local UI, COLORS

local function GetHeadView(ent, flDist)
	local vLookAt = Aeris.ModelView:GetTrainerHeadFocus(ent) + HEAD_LOOK_UP

	return vLookAt, vLookAt + HEAD_CAM_DIR * flDist
end

local function CopyHair(tHair)
	return {style = tHair.style, bangs = tHair.bangs, color = tHair.color, strands = tHair.strands}
end

local function UpdateDraft(tState)
	local tBase = LocalPlayer():GetTrainerDraft()
	tState.baseDraft = tBase
	if not tBase then return end

	local tSheet = table.Copy(Aeris.CharacterCreator:GetSheet(tBase))
	tState.current = Aeris.Hairdresser:GetHair(tSheet)
	tState.hair = tState.hair or CopyHair(tState.current)
	tState.price = Aeris.Hairdresser:GetPrice(tState.current, tState.hair)

	Aeris.Hairdresser:SetHair(tSheet, tState.hair)
	tSheet.objets.chapeau = nil
	tState.previewDraft = {za = tSheet, zaSlot = 1}
end

local function CreateStyleCard(vGrid, tState, iStyle)
	local tItem = Aeris.Hairdresser:GetStyles()[iStyle]

	local vCard = vGrid:Add("Aeris:Button")
	vCard:SetSize(RY(CARD_W), RY(CARD_H))
	vCard:SetText("")
	vCard.Paint = function(self, w, h)
		local bCurrent = tState.current.style == iStyle
		local iVisual = RY(VISUAL_H)
		UI.DrawCard(self, w, h, tState.hair.style == iStyle)
		Argon.RNDX.DrawMaterial(0, (w - iVisual) / 2, RY(6), iVisual, iVisual, color_white, Aeris.ZA.UI.Thumb(tItem.id))
		draw.SimpleText(tItem.name, Aeris:Font(19, "Bold"), w / 2, h - RY(19), bCurrent and COLORS.Brand or COLORS.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vCard.DoClick = function()
		tState.hair.style = iStyle
		if tItem.hasFront then tState.hair.bangs = 0 end
		UpdateDraft(tState)
	end

	return vCard
end

local function CreateLabel(vParent, sText, iY, iH)
	local vLabel = vParent:Add("DPanel")
	vLabel:SetPos(0, iY)
	vLabel:SetSize(RY(SWATCH_X), iH)
	vLabel.Paint = function(_, _, h)
		draw.SimpleText(sText, Aeris:Font(19, "SemiBold"), 0, h / 2, COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function CreateSwatches(vParent, tState, sKey, sLabel, iY, iW)
	local RNDX = Argon.RNDX
	local iSize = RY(SWATCH_SIZE)
	local tPalette = Aeris.ZA.PALETTES.cheveux
	local iStep = (iW - RY(SWATCH_X) - iSize) / (#tPalette - 1)
	CreateLabel(vParent, sLabel, iY, iSize)

	for i, cHair in ipairs(tPalette) do
		local vSwatch = vParent:Add("Aeris:Button")
		vSwatch:SetPos(RY(SWATCH_X) + (i - 1) * iStep, iY)
		vSwatch:SetSize(iSize, iSize)
		vSwatch:SetText("")
		vSwatch.Paint = function(self, w, h)
			local tColor = tState.hair[sKey]
			local bSelected = tColor[1] == cHair.r and tColor[2] == cHair.g and tColor[3] == cHair.b
			RNDX.DrawCircle(w / 2, h / 2, w - RY(4), cHair)
			RNDX.DrawCircleOutlined(w / 2, h / 2, w, (bSelected or self:IsHovered()) and COLORS.Brand or COLORS.Line,
				bSelected and RY(3) or RY(1))
		end
		vSwatch.DoClick = function()
			tState.hair[sKey] = {cHair.r, cHair.g, cHair.b}
			UpdateDraft(tState)
		end
	end
end

local function CreateBangs(vParent, tState, iY, iW)
	local iH, iGap = RY(BANGS_H), RY(8)
	local tBangs = Aeris.ZA.BANGS
	local iButtonW = (iW - RY(SWATCH_X) - iGap * (#tBangs - 1)) / #tBangs
	CreateLabel(vParent, "Frange", iY, iH)

	for i, sName in ipairs(tBangs) do
		local vButton = vParent:Add("Aeris:Button")
		vButton:SetPos(RY(SWATCH_X) + (i - 1) * (iButtonW + iGap), iY)
		vButton:SetSize(iButtonW, iH)
		vButton:SetText("")
		vButton.Paint = function(self, w, h)
			local bSelected = tState.hair.bangs == i - 1
			Argon.RNDX.Draw(RY(10), 0, 0, w, h, bSelected and COLORS.Brand or self:IsHovered() and COLORS.CardHover or COLORS.Surface)
			draw.SimpleText(sName, Aeris:Font(18, "Bold"), w / 2, h / 2, bSelected and color_white or COLORS.Brand,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vButton.DoClick = function()
			tState.hair.bangs = i - 1
			UpdateDraft(tState)
		end
	end
end

local function CreatePreviewModel(vContent, tState, iX, iW, iH)
	local vStage = UI.CreateStage(vContent, iX, 0, iW, iH, {
		model = Aeris.CharacterCreator:GetTrainerHeadModel(tState.previewDraft),
		settings = {yaw = CARD_YAW, interactive = true}
	})

	local vModel = vStage.vModel
	Aeris.CharacterCreator.BodyParts:HookModelPanel(vModel, function()
		return tState.previewDraft
	end)

	local fnLayout = vModel.LayoutEntity
	vModel.LayoutEntity = function(self, ent)
		fnLayout(self, ent)

		local vLookAt, vCamPos = GetHeadView(ent, PREVIEW_CAM_DIST)
		self:SetFOV(HEAD_FOV)
		Aeris.ModelView:StoreBaseCamera(self, vLookAt, vCamPos, HEAD_FOV)
		Aeris.ModelView:ApplyOrbitCamera(self)
	end
end

local function CreateBuyButton(vPreview, tState)
	local tIdle = {label = "Coiffure actuelle"}
	local tBuy = {label = "Payer"}

	local function Buy()
		net.Start("Aeris:Hairdresser:Buy")
		net.WriteEntity(tState.eNPC)
		Aeris.Hairdresser:WriteHair(tState.hair)
		net.SendToServer()
	end

	return UI.CreateButton(vPreview, function()
		if tState.price <= 0 then return tIdle end

		tBuy.price = tState.price
		tBuy.run = (LocalPlayer():getDarkRPVar("money") or 0) >= tState.price and Buy or nil

		return tBuy
	end)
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

	local vGrid = vContent:Add("DPanel")
	vGrid:SetSize(iGridW, iGridH)
	vGrid:SetPaintBackground(false)
	tState.vGrid = vGrid

	UI.CreatePagination(vContent, tState, 0, iGridH + RY(8), iGridW)
	CreateBangs(vContent, tState, iH - RY(SWATCH_SIZE * 2 + BANGS_H + 20), iGridW)
	CreateSwatches(vContent, tState, "color", "Cheveux", iH - RY(SWATCH_SIZE * 2 + 10), iGridW)
	CreateSwatches(vContent, tState, "strands", "Mèches", iH - RY(SWATCH_SIZE), iGridW)

	local iPreviewX = iGridW + RY(16)
	local iPreviewW = iW - iPreviewX
	CreatePreviewModel(vContent, tState, iPreviewX, iPreviewW, iH - RY(BUTTON_H + 10))

	local vBuy = CreateBuyButton(vContent, tState)
	vBuy:SetSize(iPreviewW, RY(BUTTON_H))
	vBuy:SetPos(iPreviewX, iH - RY(BUTTON_H))
end

function Aeris.Hairdresser:OpenInterface(eNPC)
	if not LocalPlayer():GetTrainerDraft() then
		notification.AddLegacy("Seuls les dresseurs peuvent changer de coiffure.", NOTIFY_ERROR, 4)
		surface.PlaySound("buttons/button10.wav")
		return
	end

	UI = Aeris.NPC.UI
	COLORS = UI.Colors

	local tStyles = {}
	for iStyle = 1, #self:GetStyles() do
		tStyles[iStyle] = iStyle
	end

	local tState = {eNPC = eNPC, perPage = PER_PAGE}
	UpdateDraft(tState)
	tState.page = math.ceil(tState.hair.style / PER_PAGE)

	function tState.CountItems()
		return #tStyles
	end

	function tState.RefreshGrid()
		UI.FillGrid(tState.vGrid, tState, tStyles, GRID_COLS, RY(CARD_GAP), "", function(vGrid, iStyle)
			return CreateStyleCard(vGrid, tState, iStyle)
		end)
	end

	local vFrame = UI.CreateFrame(self, FRAME_H, CFG.UI.title)
	vFrame.Tick = function()
		if LocalPlayer():GetTrainerDraft() ~= tState.baseDraft then UpdateDraft(tState) end
	end

	UI.CreateSidebar(vFrame, eNPC, CFG.UI.npc_model)
	CreateContent(vFrame, tState)
	tState.RefreshGrid()
end

