-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_chestopening.lua
local RNDX = Aeris.Shop.UI.RNDX

local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local Util = {}
Aeris.Shop.ChestUtil = Util

local STRIP_COUNT = 40
local TARGET_CARD = 34
local TICK_INTERVAL = 0.04
local MULTI_DURATION = 3.2
local HOLD_SINGLE = 1
local HOLD_MULTI = 0.9
local BUY_TIMEOUT = 6
local MAX_SUMMARY = 5
local SPIN_POWER = 4

local CARD_W = 166
local CARD_H = 198
local CARD_GAP = 18
local CARD_STEP = CARD_W + CARD_GAP

local WIN_W = 720
local WIN_H = 682

local tFailMessages = {
	not_enough_diamonds = "Vous n'avez pas assez de diamants.",
	inventory_full = "Votre inventaire est plein.",
	diamonds_loading = "Vos diamants sont encore en chargement.",
	invalid_amount = "Quantité invalide.",
	grant_failed = "Impossible d'ajouter la récompense à l'inventaire."
}

local tSparkles = {
	{-317, -234, 38, 0},
	{329, -188, 28, 1.7},
	{-356, 144, 26, 3.1},
	{359, 192, 24, 4.4},
	{-60, 330, 20, 5.2}
}

local tUpperMap = {
	["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["ô"] = "Ô", ["î"] = "Î", ["ç"] = "Ç", ["û"] = "Û"
}

UI.Themes.common = UI.Themes.common or {Color(176, 190, 208), Color(96, 118, 148)}
local tRarityThemes = {"common", "green", "blue", "purple", "gold"}

local cCardBg = Color(255, 255, 255, 255)
local cCardBorder = Color(255, 255, 255, 255)
local cHalo = Color(255, 255, 255, 255)
local cSpark = Color(255, 255, 255, 255)
local cBarFill = Color(255, 255, 255, 255)
local cLine = Color(255, 255, 255, 255 * 0.22)
local cBand = Color(255, 255, 255, 255 * 0.05)
local cOrange = C.gold

local tLootCache = {}
local tFitCache = {}
local bPending = false
local flPendingAt = 0
local tPendingOwned

local function setAlpha(cTarget, cBase, flAlpha)
	cTarget.r, cTarget.g, cTarget.b, cTarget.a = cBase.r, cBase.g, cBase.b, flAlpha
end

function Util.Upper(sText)
	return (string.upper(sText):gsub("[\195][\128-\191]", tUpperMap))
end

function Util.Fit(sText, sFont, iMaxW)
	if Argon:GetTextWidth(sText, sFont) <= iMaxW then return sText end

	local sKey = sFont .. iMaxW .. sText
	if tFitCache[sKey] then return tFitCache[sKey] end

	if not utf8.len(sText) then
		tFitCache[sKey] = sText
		return sText
	end

	local iLen = utf8.len(sText)
	local sCut = sText
	while iLen > 1 and Argon:GetTextWidth(sCut .. "…", sFont) > iMaxW do
		iLen = iLen - 1
		sCut = utf8.sub(sText, 1, iLen)
	end

	tFitCache[sKey] = sCut .. "…"

	return tFitCache[sKey]
end

function Util.GetWearDisplay(sClass)
	if not Aeris.Wardrobe or not Aeris.Wardrobe:IsLootClass(sClass) then return end

	return Aeris.Wardrobe:GetLootDisplay(sClass)
end

function Util.GetLoot(iChest)
	local tDraft = Aeris.Wardrobe and Aeris.Wardrobe:GetLocalDraft()
	local sCacheKey = iChest .. ":" .. (tDraft and tDraft.gender or "-")
	if tLootCache[sCacheKey] then return tLootCache[sCacheKey] end

	local tChest = Aeris.Shop.Config.Chests[iChest]
	local tList = {}

	for _, tLoot in ipairs(tChest and tChest.items or {}) do
		local sClass = Aeris.Shop:GetChestLootClass(tLoot)
		if not sClass then continue end

		local tItem = sClass and Aeris.Items and Aeris.Items[sClass]
		local flPercent = Aeris.Shop:GetChestLootPercent(tChest, tLoot)
		local tRarity, iRarity = UI.Rarities[tLoot.rarity], tLoot.rarity
		if not tRarity then tRarity, iRarity = UI.GetRarity(flPercent, "chests") end
		local tWear = Util.GetWearDisplay(sClass)

		tList[#tList + 1] = {
			classname = sClass,
			name = tWear and tWear.name or tItem and tItem.name or sClass or "?",
			model = tWear and tWear.model or tItem and tItem.model,
			percent = flPercent,
			rarity = tRarity,
			rarityIndex = iRarity
		}
	end

	table.sort(tList, function(a, b) return a.percent > b.percent end)
	tLootCache[sCacheKey] = tList

	return tList
end

function Util.FindLoot(iChest, sClass)
	for _, tLoot in ipairs(Util.GetLoot(iChest)) do
		if tLoot.classname == sClass then return tLoot end
	end
end

function Util.GetMaxRarity(iChest)
	local iMax = 1
	for _, tLoot in ipairs(Util.GetLoot(iChest)) do
		iMax = math.max(iMax, tLoot.rarityIndex)
	end

	return UI.Rarities[iMax], iMax
end

function Util.GetSlotName(sClass)
	local tWear = Util.GetWearDisplay(sClass)
	if tWear then return tWear.slotLabel and "Tenue · " .. tWear.slotLabel or "Tenue" end

	local tAcc = Aeris.ACC and Aeris.ACC.Config.Accessories[sClass]
	local sBone = tAcc and tAcc.base_config and tAcc.base_config.bone

	for _, tBone in ipairs(Aeris.ACC and Aeris.ACC.Config.Bones or {}) do
		if tBone.bone == sBone then return tBone.name end
	end

	return "Accessoire"
end

function Util.IsEquipped(sClass)
	return Aeris.ACC ~= nil and Aeris.ACC:HasAccessory(LocalPlayer(), sClass) ~= false
end

function Util.IsAccessory(sClass)
	return Aeris.ACC ~= nil and Aeris.ACC.Config.Accessories[sClass] ~= nil
end

function Util.CreateIconPool()
	return function(sModel, x, y, iSize)
		UI.DrawModelIcon(sModel, x, y, iSize)
	end
end

function Util.GetRarityTheme(iRarity)
	return tRarityThemes[iRarity] or "blue"
end


function Aeris.Shop:BuyChest(iChest, iAmount)
	local tChest = self.Config.Chests[iChest]
	if not tChest or not self:IsAllowedAmount(iAmount) then return end

	if bPending and RealTime() - flPendingAt < BUY_TIMEOUT then return end

	if self:GetDiamonds() < tChest.price * iAmount then
		UI.Toast(tFailMessages.not_enough_diamonds, "icons/close", C.red)
		Aeris:PlaySound("error")

		return
	end

	bPending = true
	flPendingAt = RealTime()
	tPendingOwned = Aeris.Inventory.Client.loaded and table.Copy(Aeris.Inventory.Client.items or {}) or nil

	net.Start("Aeris.Shop:BuyChest")
	net.WriteUInt(iChest, 8)
	net.WriteUInt(iAmount, 8)
	net.SendToServer()
end


local function buildStrip(tLoot, tReward)
	local tStrip = {}
	for i = 1, STRIP_COUNT do
		tStrip[i] = tLoot[math.random(#tLoot)]
	end
	tStrip[TARGET_CARD] = tReward

	return tStrip
end

local function drawLootCard(fnIcon, tLoot, cx, cy, flScale, flAlpha)
	local cw, ch = RY(CARD_W) * flScale, RY(CARD_H) * flScale
	local x, y = cx - cw / 2, cy - ch / 2
	local iRadius = RY(18) * flScale
	local iBorder = RY(3)

	Draw.Shadow(RNDX, iRadius, x, y, cw, ch, C.shadowCard, RY(6), RY(14))
	setAlpha(cCardBorder, tLoot.rarity.color, 255 * flAlpha)
	RNDX.Draw(iRadius, x, y, cw, ch, cCardBorder)
	setAlpha(cCardBg, C.white, 255 * (0.62 + 0.36 * flAlpha))
	RNDX.Draw(iRadius - iBorder, x + iBorder, y + iBorder, cw - iBorder * 2, ch - iBorder * 2, cCardBg)

	local iIcon = cw * 0.64
	fnIcon(tLoot.model, x + (cw - iIcon) / 2, y + ch * 0.07, iIcon)

	local sFont = UI.Font(11, "Bold")
	tLoot.cardName = tLoot.cardName or Util.Fit(tLoot.name, sFont, RY(CARD_W) - RY(16))
	draw.SimpleText(tLoot.cardName, sFont, cx, y + ch * 0.72, C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	setAlpha(cBarFill, tLoot.rarity.color, 255 * flAlpha)
	local iBarH = RY(22) * flScale
	local iBarY = y + ch * 0.8
	RNDX.Draw(RY(11) * flScale, x + cw * 0.2, iBarY, cw * 0.6, iBarH, cBarFill)

	tLoot.rarityLabel = tLoot.rarityLabel or Util.Upper(tLoot.rarity.name)
	draw.SimpleText(tLoot.rarityLabel, UI.Font(10, "Bold"), cx, iBarY + iBarH / 2, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawMarker(self, w, cy)
	local iHalf = RY(18)
	local iTop, iBottom = cy - RY(CARD_H) / 2 - RY(26), cy + RY(CARD_H) / 2 + RY(26)

	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawRect(w / 2 - RY(2), iTop, RY(4), iBottom - iTop)

	draw.NoTexture()
	surface.DrawPoly({{x = w / 2 - iHalf, y = iTop}, {x = w / 2 + iHalf, y = iTop}, {x = w / 2, y = iTop + RY(22)}})
	surface.DrawPoly({{x = w / 2 + iHalf, y = iBottom}, {x = w / 2 - iHalf, y = iBottom},
		{x = w / 2, y = iBottom - RY(22)}})
end

local function drawStrip(self, w, h)
	local cy = h * 0.5
	local iBandTop, iBandH = cy - RY(CARD_H) / 2 - RY(28), RY(CARD_H) + RY(56)
	local flRemaining = (1 - self.SpinEase) * (TARGET_CARD - 1) * RY(CARD_STEP)
	local flBase = w / 2 - self.Jitter + flRemaining

	RNDX.Draw(0, 0, iBandTop, w, iBandH, cBand)
	RNDX.Draw(0, 0, iBandTop, w, RY(2), cLine)
	RNDX.Draw(0, 0, iBandTop + iBandH - RY(2), w, RY(2), cLine)

	local flWinX = w / 2 - self.Jitter
	if self.WinGrow > 0.01 then
		local tWin = self.Strip[TARGET_CARD]
		for i = 3, 1, -1 do
			setAlpha(cHalo, tWin.rarity.color, 255 * 0.16 * self.WinGrow)
			RNDX.DrawCircle(flWinX, cy, RY(CARD_H) * (0.9 + i * 0.45) * self.WinGrow, cHalo)
		end
	end

	for i = 1, STRIP_COUNT do
		local cx = flBase + (i - TARGET_CARD) * RY(CARD_STEP)
		if cx < -RY(CARD_STEP) or cx > w + RY(CARD_STEP) then continue end

		local flNear = math.max(0, 1 - math.abs(cx - w / 2) / RY(CARD_STEP))
		local flScale = 1 + 0.05 * flNear
		if i == TARGET_CARD then flScale = flScale + 0.2 * self.WinGrow end

		drawLootCard(self.StripIcon, self.Strip[i], cx, cy, flScale, 0.72 + 0.28 * flNear)
	end

	drawMarker(self, w, cy)

	if self.WinGrow > 0.01 then
		for _, tSpark in ipairs(tSparkles) do
			local flTwinkle = math.sin(RealTime() * 3 + tSpark[4]) * 0.5 + 0.5
			setAlpha(cSpark, C.white, 255 * flTwinkle * self.WinGrow)
			UI.DrawSparkle(flWinX + RY(tSpark[1]) * 0.6, cy + RY(tSpark[2]) * 0.45, RY(tSpark[3]) * (0.5 + flTwinkle), cSpark, 0)
		end
	end
end

local function drawContents(self, w, h)
	local tLoot = self.Loot
	local iDiameter = RY(72)
	local iStep = math.min(RY(86), (w - RY(240)) / #tLoot)
	local iStart = w / 2 - (#tLoot - 1) * iStep / 2
	local iY = h * 0.918

	draw.SimpleText("CE COFFRE PEUT CONTENIR", UI.Font(12, "Bold"), w / 2, h * 0.711, C.white55,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	for i, tEntry in ipairs(tLoot) do
		local cx = iStart + (i - 1) * iStep
		RNDX.DrawCircle(cx, iY, iDiameter, tEntry.rarity.color)
		RNDX.DrawCircle(cx, iY, iDiameter - RY(6), C.surface)

		local iIcon = iDiameter * 0.66
		self.CircleIcon(tEntry.model, cx - iIcon / 2, iY - iIcon / 2, iIcon)

		draw.SimpleText(UI.FormatPercent(tEntry.percent), UI.Font(11, "Bold"), cx,
			iY + iDiameter / 2 + RY(14), tEntry.rarity.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function drawHeader(self, w, h)
	local sTag = Util.Upper(self.Chest.name) .. " · OUVERTURE " .. self.Index .. " / " .. #self.Rewards
	local sFont = UI.Font(13, "Bold")
	local iTextW = Argon:GetTextWidth(sTag, sFont)
	local iPillW, iPillH = iTextW + RY(36), RY(36)

	RNDX.Draw(iPillH / 2, w / 2 - iPillW / 2, h * 0.181 - iPillH / 2, iPillW, iPillH, C.white12)
	draw.SimpleText(sTag, sFont, w / 2, h * 0.181, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Ouverture en cours…", UI.Font(48, "Bold"), w / 2, h * 0.247, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("La roue ralentit… croisez les doigts !", UI.Font(16, "Medium"), w / 2,
		h * 0.311, C.white70, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawResultSparkles(self, w, h)
	local flAge = math.min(RealTime() - self.ResultAt, 1)

	for _, tSpark in ipairs(tSparkles) do
		local flTwinkle = math.sin(RealTime() * 2.4 + tSpark[4]) * 0.5 + 0.5
		setAlpha(cSpark, C.white, 255 * (0.35 + 0.65 * flTwinkle) * flAge)
		UI.DrawSparkle(w / 2 + RY(tSpark[1]), h / 2 + RY(tSpark[2]), RY(tSpark[3]) * (0.6 + 0.5 * flTwinkle), cSpark, 0)
	end
end


local function createCloseButton(vParent, fnClick)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(RY(52), RY(52))
	vButton:SetPos(RY(WIN_W) - RY(16) - RY(18) - RY(52), RY(16) + RY(18))
	vButton.Hover = 0
	vButton.Paint = function(self, w, h)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)
		Draw.Shadow(RNDX, RY(12), 0, 0, w, h, C.shadowCard, RY(3), RY(6))
		RNDX.Draw(RY(12), 0, 0, w, h, color_white)

		local iIcon = RY(18) * (1 + self.Hover * 0.12)
		RNDX.DrawMaterial(0, w / 2 - iIcon / 2, h / 2 - iIcon / 2, iIcon, iIcon, C.ink, UI.Mat("icons/close"))
	end
	vButton.DoClick = fnClick
end

local function drawRarityPill(x, y, tRarity, iRarity, sSuffix)
	local sFont = UI.Font(12, "Bold")
	local sText = Util.Upper(tRarity.name) .. (sSuffix or "")
	local iStar, iStarGap = RY(14), RY(6)
	local iStarsW = iRarity * iStar + (iRarity - 1) * iStarGap
	local iW, iH = RY(20) * 2 + iStarsW + RY(10) + Argon:GetTextWidth(sText, sFont), RY(34)

	x = x - iW / 2
	RNDX.Draw(iH / 2, x, y, iW, iH, tRarity.color)
	for i = 1, iRarity do
		UI.DrawSparkle(x + RY(20) + iStar / 2 + (i - 1) * (iStar + iStarGap), y + iH / 2, iStar, color_white, 0)
	end
	draw.SimpleText(sText, sFont, x + RY(20) + iStarsW + RY(10), y + iH / 2, color_white,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function buildColumns(tBest, tChest, iCount, iOwnedBefore)
	if iCount > 1 then return end

	local sCopies = "1"
	if iOwnedBefore ~= nil then
		sCopies = (iOwnedBefore + 1) .. (iOwnedBefore == 0 and " (nouveau)" or "")
	end

	local tCols = {
		{"Emplacement", Util.GetSlotName(tBest.classname)},
		{"Provenance", tChest.name},
		{"Exemplaires", sCopies}
	}

	return tCols
end

local function drawColumns(self, w, iY)
	local sLabelFont, sValueFont = UI.Font(12, "Medium"), UI.Font(17, "Bold")
	local iGap = RY(48)
	local tWidths, iTotal = {}, -iGap

	for i, tCol in ipairs(self.Columns) do
		tWidths[i] = math.max(Argon:GetTextWidth(tCol[1], sLabelFont), Argon:GetTextWidth(tCol[2], sValueFont))
		iTotal = iTotal + tWidths[i] + iGap
	end

	local iX = w / 2 - iTotal / 2
	for i, tCol in ipairs(self.Columns) do
		draw.SimpleText(tCol[1], sLabelFont, iX, iY, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(tCol[2], sValueFont, iX, iY + RY(24), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		iX = iX + tWidths[i] + iGap
	end
end

local function drawSummary(self, w, iY)
	local iSize, iGap = RY(86), RY(14)
	local iTotal = #self.Rewards * iSize + (#self.Rewards - 1) * iGap
	local iX = w / 2 - iTotal / 2

	for _, tReward in ipairs(self.Rewards) do
		RNDX.Draw(RY(16), iX, iY - iSize / 2, iSize, iSize, tReward.rarity.color)
		RNDX.Draw(RY(14), iX + RY(3), iY - iSize / 2 + RY(3), iSize - RY(6), iSize - RY(6), C.surface)
		self.Icons(tReward.model, iX + RY(10), iY - iSize / 2 + RY(10), iSize - RY(20))
		iX = iX + iSize + iGap
	end
end

local function showResult(vOverlay)
	local tRewards = vOverlay.Rewards
	local tBest = tRewards[1]
	for _, tReward in ipairs(tRewards) do
		if tReward.percent < tBest.percent then tBest = tReward end
	end

	local iCount = #tRewards
	local tChest = vOverlay.Chest
	local iOwnedBefore = vOverlay.OwnedBefore and (vOverlay.OwnedBefore[tBest.classname] or 0)
	local bNew = iOwnedBefore == 0
	local tColumns = buildColumns(tBest, tChest, iCount, iOwnedBefore)

	vOverlay.Stage = "result"
	vOverlay.ResultAt = RealTime()
	vOverlay.RaysColor = tBest.rarity.color
	Aeris:PlaySound("case_reward")

	local vWin = vOverlay:Add("DPanel")
	vWin:SetSize(RY(WIN_W), RY(WIN_H))
	vWin.BaseY = vOverlay:GetTall() / 2 - RY(WIN_H) / 2
	vWin:SetPos(vOverlay:GetWide() / 2 - RY(WIN_W) / 2, vWin.BaseY + RY(120))
	vWin:SetAlpha(0)
	vWin:AlphaTo(255, 0.25)
	vWin.Born = RealTime()
	vWin.Columns = tColumns
	vWin.Rewards = tRewards
	vWin.Icons = Util.CreateIconPool(vWin)
	vWin.Think = function(self)
		local flT = Draw.Progress(self.Born, 0.6)
		self:SetPos(self:GetX(), self.BaseY + (1 - Draw.EaseOutBack(flT)) * RY(120))
	end

	local iBannerH = RY(360)
	local sTitle = iCount > 1 and (iCount .. " COSMÉTIQUES OBTENUS !") or "COSMÉTIQUE OBTENU !"
	local sSuffix = " · " .. UI.FormatPercent(tBest.percent)

	vWin.Paint = function(self, w, h)
		Draw.Shadow(RNDX, RY(34), 0, 0, w, h, C.shadowCard, RY(8), RY(30))
		RNDX.Draw(RY(34), 0, 0, w, h, color_white)
		UI.DrawBanner(RNDX, self, RY(16), RY(16), w - RY(32), iBannerH, {
			theme = Util.GetRarityTheme(tBest.rarityIndex),
			radius = RY(24),
			rays = RY(1100)
		})

		if bNew then
			local iW = Argon:GetTextWidth("NOUVEAU", UI.Font(12, "Bold")) + RY(50)
			RNDX.Draw(RY(16), RY(34), RY(34), iW, RY(32), cOrange)
			UI.DrawSparkle(RY(52), RY(50), RY(14), color_white, 0)
			draw.SimpleText("NOUVEAU", UI.Font(12, "Bold"), RY(66), RY(50), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local iY = RY(16) + iBannerH
		draw.SimpleText(sTitle, UI.Font(13, "Bold"), w / 2, iY + RY(34), C.brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(tBest.name, UI.Font(38, "Bold"), w / 2, iY + RY(80), C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		drawRarityPill(w / 2, iY + RY(112), tBest.rarity, tBest.rarityIndex, iCount > 1 and sSuffix or nil)

		if self.Columns then
			drawColumns(self, w, iY + RY(172))
		else
			drawSummary(self, w, iY + RY(192))
		end
	end

	if tBest.model then
		local vModel = vWin:Add("DModelPanel")
		vModel:SetSize(RY(320), RY(320))
		vModel:SetPos(RY(WIN_W) / 2 - RY(160), RY(16) + iBannerH / 2 - RY(160))
		vModel:SetMouseInputEnabled(false)
		Draw.SetupModel(vModel, tBest.model)
	end

	createCloseButton(vWin, function() vOverlay:Close() end)

	local iBtnY = RY(WIN_H) - RY(24) - RY(52)
	local tWear = Util.GetWearDisplay(tBest.classname)
	local bWear = tWear ~= nil and tWear.slot ~= nil
	local bEquip = bWear or Util.IsAccessory(tBest.classname) and not Util.IsEquipped(tBest.classname)
	local iBtnW = bEquip and (RY(WIN_W) - RY(40) - RY(12)) / 2 or RY(WIN_W) - RY(40)

	local vReopen = UI.CreateButton(vWin, {
		text = iCount > 1 and ("Rouvrir ×" .. iCount) or "Rouvrir",
		style = "secondary",
		price = tChest.price * iCount,
		w = iBtnW,
		x = RY(20),
		y = iBtnY,
		onClick = function() Aeris.Shop:BuyChest(vOverlay.ChestIndex, iCount) end
	})

	if not bEquip then return end

	UI.CreateButton(vWin, {
		text = "Équiper maintenant",
		style = "primary",
		w = iBtnW,
		x = RY(20) + iBtnW + RY(12),
		y = iBtnY,
		onClick = function(self)
			if bWear then
				Aeris.Wardrobe:EquipItem(tWear.slot, tWear.index)
			else
				net.Start("Aeris:Inventory:Use")
				net.WriteString(tBest.classname)
				net.WriteUInt(1, 16)
				net.SendToServer()
			end

			self.Label = "Équipé"
			self:SetEnabled(false)
		end
	})
end


local function startSpin(vOverlay)
	local tReward = vOverlay.Rewards[vOverlay.Index]

	vOverlay.Stage = "spin"
	vOverlay.Strip = buildStrip(vOverlay.Loot, tReward)
	vOverlay.Jitter = math.Rand(-0.3, 0.3) * RY(CARD_W)
	vOverlay.SpinStart = RealTime()
	vOverlay.SpinEase = 0
	vOverlay.WinGrow = 0
	vOverlay.LastCard = 0
	vOverlay.RaysColor = tReward.rarity.color
	vOverlay.Duration = #vOverlay.Rewards == 1 and Aeris.Shop.Config.ChestsAnimationTime or MULTI_DURATION
	Aeris:PlaySound("case_open")
end

local function thinkOverlay(self)
	if self.Stage == "result" then return end

	local flNow = RealTime()

	if self.Stage == "spin" then
		local flT = math.Clamp((flNow - self.SpinStart) / self.Duration, 0, 1)
		self.SpinEase = 1 - (1 - flT) ^ SPIN_POWER

		local iCard = math.floor(self.SpinEase * (TARGET_CARD - 1) + 0.5)
		if iCard ~= self.LastCard and flNow - (self.LastTick or 0) > TICK_INTERVAL then
			self.LastTick = flNow
			Aeris:PlaySound("case_tick", 0.7, math.random(96, 104))
		end
		self.LastCard = iCard

		if flT >= 1 then
			self.Stage = "hold"
			self.HoldStart = flNow
			Aeris:PlaySound("case_reward", 0.5)
		end
	elseif self.Stage == "hold" then
		self.WinGrow = UI.Approach(self.WinGrow, 1, 8)

		local flHold = #self.Rewards == 1 and HOLD_SINGLE or HOLD_MULTI
		if flNow - self.HoldStart < flHold then return end

		if self.Index < #self.Rewards then
			self.Index = self.Index + 1
			startSpin(self)
		else
			showResult(self)
		end
	end
end

local function openChest(iChest, tRewards, tOwnedBefore)
	local tChest = Aeris.Shop.Config.Chests[iChest]
	if not tChest then return end

	local vOverlay = UI.CreateOverlay()
	if not vOverlay then return end

	vOverlay.ChestIndex = iChest
	vOverlay.Chest = tChest
	vOverlay.Rewards = tRewards
	vOverlay.Loot = Util.GetLoot(iChest)
	vOverlay.OwnedBefore = tOwnedBefore
	vOverlay.Index = 1
	vOverlay.StripIcon = Util.CreateIconPool(vOverlay)
	vOverlay.CircleIcon = Util.CreateIconPool(vOverlay)

	vOverlay.OnThink = thinkOverlay
	vOverlay.PaintContent = function(self, w, h)
		if self.Stage == "result" then
			drawResultSparkles(self, w, h)
			return
		end

		drawHeader(self, w, h)
		drawStrip(self, w, h)
		drawContents(self, w, h)
	end

	startSpin(vOverlay)
end

net.Receive("Aeris.Shop:BuyChestResult", function()
	bPending = false

	if not net.ReadBool() then
		local sReason = net.ReadString()
		UI.Toast(tFailMessages[sReason] or "Achat impossible.", "icons/close", C.red)
		Aeris:PlaySound("error")

		return
	end

	local iChest = net.ReadUInt(8)
	local iCount = net.ReadUInt(8)
	local tRewards = {}

	for _ = 1, iCount do
		local sClass = net.ReadString()
		local flChance = net.ReadFloat()
		local tLoot = Util.FindLoot(iChest, sClass)

		if tLoot then
			tRewards[#tRewards + 1] = tLoot
		else
			local tItem = Aeris.Items and Aeris.Items[sClass]
			tRewards[#tRewards + 1] = {
				classname = sClass,
				name = tItem and tItem.name or sClass,
				model = tItem and tItem.model,
				percent = flChance,
				rarity = UI.Rarities[1],
				rarityIndex = 1
			}
		end
	end

	if #tRewards == 0 then return end

	openChest(iChest, tRewards, tPendingOwned)
end)

