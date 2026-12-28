-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_cosmetics.lua
local RNDX = Aeris.Shop.UI.RNDX

local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local LEFT_W = 1200
local COLUMN_GAP = 24
local GRID_PAD = 29
local GRID_TOP = 113
local GRID_GAP = 18
local CARD_H = 371
local BANNER_W = 220
local MAX_CHESTS = 4
local MAX_ITEMS = 14
local ROW_H = 46
local ROW_STEP = 52
local ROW_RADIUS = 12
local LIST_TOP = 401
local ENTER_STAGGER = 0.07
local OPEN_MULTI = 5

local cTint = {}
for i, tRarity in ipairs(UI.Rarities) do
	cTint[i] = ColorAlpha(tRarity.color, 255 * 0.14)
end

local cShadowText = Color(11, 34, 82, 255 * 0.25)

local function getChests()
	return Aeris.Shop.Config.Chests or {}
end

local function drawBackground(self, w, h)
	UI.DrawCard(RNDX, 0, 0, w, h)
end

local function createChestCard(vParent, tState, iChest, x, y, w)
	local tChest = getChests()[iChest]
	local tMaxRarity = Aeris.Shop.ChestUtil.GetMaxRarity(iChest)
	local iCount = #Aeris.Shop.ChestUtil.GetLoot(iChest)
	local sFontName = UI.Font(28, "Bold")
	local sFontMeta = UI.Font(15, "Medium")
	local sFontPill = UI.Font(13, "Bold")
	local sFontSee = UI.Font(16, "Bold")
	local mChest = UI.Mat("chests/" .. tChest.image)
	local cBrand = ColorAlpha(C.brandStrong, 0)
	local cSurface = ColorAlpha(C.surface, 0)

	local vCard = vParent:Add("Aeris:Button")
	vCard:SetText("")
	vCard:SetPos(x, y)
	vCard:SetSize(w, RY(CARD_H))
	vCard.Hover = 0
	vCard.Sel = 0

	vCard.Paint = function(self, w, h)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)
		self.Sel = UI.Approach(self.Sel, tState.sel == iChest and 1 or 0, 14)

		local iRadius = RY(24)
		RNDX.Draw(iRadius, 0, 0, w, h, C.border)
		RNDX.Draw(iRadius - 1, 1, 1, w - 2, h - 2, color_white)

		if self.Sel > 0.01 then
			cBrand.a, cSurface.a = 255 * self.Sel, 255 * self.Sel
			RNDX.Draw(iRadius, 0, 0, w, h, cBrand)
			RNDX.Draw(iRadius - RY(2), RY(2), RY(2), w - RY(4), h - RY(4), cSurface)
		elseif self.Hover > 0.01 then
			cSurface.a = 255 * 0.5 * self.Hover
			RNDX.Draw(iRadius, 0, 0, w, h, cSurface)
		end

		local iBannerH = h - RY(28)
		UI.DrawBanner(RNDX, self, RY(14), RY(14), RY(BANNER_W), iBannerH, {
			theme = tChest.theme,
			radius = RY(18),
			hover = self.Hover,
			rays = RY(520)
		})

		local iMatW, iMatH = UI.MatSize(mChest)
		local iChestW = RY(196) * (1 + self.Hover * 0.04)
		local iChestH = iChestW * iMatH / iMatW
		local flBob = math.sin(RealTime() * 1.6 + iChest) * RY(4)
		RNDX.DrawMaterial(0, RY(14) + (RY(BANNER_W) - iChestW) / 2, RY(14) + (iBannerH - iChestH) / 2 + flBob,
			iChestW, iChestH, color_white, mChest)

		local iTextX = RY(14) + RY(BANNER_W) + RY(24)
		UI.DrawTag(RNDX, "JUSQU'À " .. Aeris.Shop.ChestUtil.Upper(tMaxRarity.name), iTextX, RY(20), tMaxRarity.color, nil, 13)
		draw.SimpleText(tChest.name, sFontName, iTextX, RY(66), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(iCount .. " cosmétiques · " .. (tChest.subtitle or ""), sFontMeta, iTextX, RY(120), C.textSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local iBottom = h - RY(18) - RY(26)
		UI.DrawPrice(RNDX, tChest.price, iTextX - RY(8), iBottom - RY(17), "clair")

		if self.Sel > 0.5 then
			local sText = "SÉLECTIONNÉ"
			local iPillW = Argon:GetTextWidth(sText, sFontPill) + RY(52)
			local iPillX = w - RY(18) - iPillW
			RNDX.Draw(RY(17), iPillX, iBottom - RY(17), iPillW, RY(34), C.brandStrong)
			RNDX.DrawMaterial(0, iPillX + RY(14), iBottom - RY(6), RY(14), RY(11), color_white, UI.Mat("icons/check"))
			draw.SimpleText(sText, sFontPill, iPillX + RY(34), iBottom, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			local iSeeW, iSeeH = RY(86), RY(48)
			local iSeeX = w - RY(18) - iSeeW
			Draw.Shadow(RNDX, RY(12), iSeeX, iBottom - iSeeH / 2, iSeeW, iSeeH, C.shadowCard, RY(3), RY(5))
			RNDX.Draw(RY(12), iSeeX, iBottom - iSeeH / 2, iSeeW, iSeeH, C.border)
			RNDX.Draw(RY(11), iSeeX + 1, iBottom - iSeeH / 2 + 1, iSeeW - 2, iSeeH - 2, color_white)
			draw.SimpleText("Voir", sFontSee, iSeeX + iSeeW / 2, iBottom, C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	vCard.DoClick = function()
		if tState.sel == iChest then return end

		tState.select(iChest)
	end

	return vCard
end

local function createLootRow(vList, tState, tLoot, iIndex, x, y, w)
	local sFontName = UI.Font(13, "Bold")
	local sFontPercent = UI.Font(13, "Bold")
	local cName = tLoot.rarityIndex == 1 and C.textSoft or tLoot.rarity.color
	local sPercent = UI.FormatPercent(tLoot.percent)

	local vRow = vList:Add("Aeris:Button")
	vRow:SetText("")
	vRow:SetPos(x, y)
	vRow:SetSize(w, RY(ROW_H))
	vRow.Hover = 0

	vRow.Paint = function(self, w, h)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)

		RNDX.Draw(RY(ROW_RADIUS), 0, 0, w, h, cTint[tLoot.rarityIndex])
		if tState.item == iIndex then
			RNDX.DrawOutlined(RY(ROW_RADIUS), 0, 0, w, h, tLoot.rarity.color, RY(2))
		elseif self.Hover > 0.01 then
			RNDX.DrawOutlined(RY(ROW_RADIUS), 0, 0, w, h, cTint[tLoot.rarityIndex], RY(2))
		end

		UI.DrawModelIcon(tLoot.model, RY(10), h / 2 - RY(18), RY(36))
		tLoot.rowName = tLoot.rowName or Aeris.Shop.ChestUtil.Fit(tLoot.name, sFontName, w - RY(120))
		draw.SimpleText(tLoot.rowName, sFontName, RY(54), h / 2, cName, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(sPercent, sFontPercent, w - RY(14), h / 2, C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	vRow.DoClick = function()
		tState.setItem(iIndex)
	end
end

local function buildPreview(vRight, tState, w)
	local iBannerH = RY(300)
	local sFontName = UI.Font(18, "Bold")
	local sFontPill = UI.Font(12, "Bold")

	local vModel = vRight:Add("DModelPanel")
	vModel:SetSize(RY(230), RY(230))
	vModel:SetPos(w / 2 - RY(115), RY(26))
	vModel:SetMouseInputEnabled(false)
	tState.vModel = vModel

	local function stepItem(iStep)
		local iCount = #Aeris.Shop.ChestUtil.GetLoot(tState.sel)
		tState.setItem((tState.item - 1 + iStep) % iCount + 1)
	end

	local iArrow = RY(60)
	local vLeft = UI.CreateArrowButton(vRight, iArrow, true, function() stepItem(-1) end)
	vLeft:SetPos(RY(30), RY(14) + iBannerH / 2 - iArrow / 2)
	local vNext = UI.CreateArrowButton(vRight, iArrow, false, function() stepItem(1) end)
	vNext:SetPos(w - RY(30) - iArrow, RY(14) + iBannerH / 2 - iArrow / 2)

	return function(tLoot, tChest)
		UI.DrawBanner(RNDX, vRight, RY(14), RY(14), w - RY(28), iBannerH, {
			theme = tChest.theme,
			radius = RY(22),
			rays = RY(1100)
		})

		if not tLoot then return end

		draw.SimpleText(tLoot.name, sFontName, w / 2, RY(14) + iBannerH - RY(60), color_white, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		Draw.Pill(RNDX, Aeris.Shop.ChestUtil.Upper(tLoot.rarity.name) .. " · " .. UI.FormatPercent(tLoot.percent),
			sFontPill, w / 2, RY(14) + iBannerH - RY(40), RY(14), RY(7), tLoot.rarity.color, color_white,
			TEXT_ALIGN_CENTER)
	end
end

Aeris.Shop:RegisterPage("chests", function(vPage, tArgs)
	local Util = Aeris.Shop.ChestUtil
	local tChests = getChests()
	local iX, iY, iW, iH = UI.ContentRect()
	local iRightW = iW - RY(LEFT_W) - RY(COLUMN_GAP)
	local tState = {sel = math.Clamp(tonumber(tArgs.chest) or 1, 1, math.max(#tChests, 1)), item = 1}

	local vLeft = vPage:Add("DPanel")
	vLeft:SetPos(iX, iY)
	vLeft:SetSize(RY(LEFT_W), iH)
	vLeft.Paint = function(self, w, h)
		drawBackground(self, w, h)
		UI.DrawPageTitle(RY(178), RY(26), "Coffres cosmétiques", "Chaque coffre contient un cosmétique aléatoire")
	end

	UI.CreateBackButton(vLeft, RY(28), RY(30), function() Aeris.Shop:OpenPage("home", nil, -1) end)

	local iCardW = (RY(LEFT_W) - RY(GRID_PAD) * 2 - RY(GRID_GAP)) / 2
	for i = 1, math.min(#tChests, MAX_CHESTS) do
		local iCol, iRow = (i - 1) % 2, math.floor((i - 1) / 2)
		local vCard = createChestCard(vLeft, tState, i, RY(GRID_PAD) + iCol * (iCardW + RY(GRID_GAP)),
			RY(GRID_TOP) + iRow * (RY(CARD_H) + RY(GRID_GAP)), iCardW)
		if UI.AnimateIn then UI.AnimateIn(vCard, (i - 1) * ENTER_STAGGER) end
	end

	local vRight = vPage:Add("DPanel")
	vRight:SetPos(iX + RY(LEFT_W) + RY(COLUMN_GAP), iY)
	vRight:SetSize(iRightW, iH)
	if UI.AnimateIn then UI.AnimateIn(vRight, ENTER_STAGGER) end

	local fnDrawPreview = buildPreview(vRight, tState, iRightW)
	local sFontTitle = UI.Font(24, "Bold")
	local sFontMeta = UI.Font(14, "Medium")

	vRight.Paint = function(self, w, h)
		drawBackground(self, w, h)

		local tChest = tChests[tState.sel]
		if not tChest then return end

		fnDrawPreview(Util.GetLoot(tState.sel)[tState.item], tChest)

		draw.SimpleText(tChest.name, sFontTitle, RY(28), RY(340), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(#Util.GetLoot(tState.sel) .. " cosmétiques possibles", sFontMeta, RY(28), RY(372), C.textSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.DrawPrice(RNDX, tChest.price, w - RY(28), RY(332), "clair", TEXT_ALIGN_RIGHT)
	end

	local vList = vRight:Add("DPanel")
	vList:SetPos(0, RY(LIST_TOP))
	vList:SetSize(iRightW, iH - RY(LIST_TOP) - RY(100))
	vList:SetPaintBackground(false)

	local function rebuildList()
		vList:Clear()

		local iColW = (iRightW - RY(28) * 2 - RY(8)) / 2
		for i, tLoot in ipairs(Util.GetLoot(tState.sel)) do
			if i > MAX_ITEMS then break end

			local iCol, iRow = (i - 1) % 2, math.floor((i - 1) / 2)
			createLootRow(vList, tState, tLoot, i, RY(28) + iCol * (iColW + RY(8)), iRow * RY(ROW_STEP), iColW)
		end
	end

	function tState.setItem(iIndex)
		tState.item = iIndex

		local tLoot = Util.GetLoot(tState.sel)[iIndex]
		if tLoot and tLoot.model then Draw.SetupModel(tState.vModel, tLoot.model) end
	end

	function tState.select(iChest)
		tState.sel = iChest
		rebuildList()
		tState.setItem(1)
	end

	local iBtnY = iH - RY(24) - RY(52)
	local iMultiW = RY(160)

	UI.CreateButton(vRight, {
		text = "Ouvrir ×" .. OPEN_MULTI,
		style = "secondary",
		w = iMultiW,
		x = RY(28),
		y = iBtnY,
		onClick = function() Aeris.Shop:BuyChest(tState.sel, OPEN_MULTI) end
	})

	UI.CreateButton(vRight, {
		text = "Ouvrir le coffre",
		style = "primary",
		w = iRightW - RY(56) - iMultiW - RY(12),
		x = RY(28) + iMultiW + RY(12),
		y = iBtnY,
		onClick = function() Aeris.Shop:BuyChest(tState.sel, 1) end
	})

	tState.select(tState.sel)
end)

