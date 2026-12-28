-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_eggs.lua
local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local RIGHT_W = 560
local GAP = 24
local SCENE_H = 658
local CAROUSEL_SPEED = 9
local SIDE_OFFSET = 431
local SIDE_ALPHA = 0.85
local ROW_STAGGER = 0.06

local COLOR_SCENE_EDGE = Color(23, 84, 209)
local COLOR_SCENE_CENTER = Color(140, 209, 255)
local COLOR_DOT = Color(228, 238, 253)
local COLOR_UNLOCKED = Color(46, 173, 107)

local function GetPacks()
	return Aeris.Shop.Config.Packs
end

local function GetDefaultPack()
	local iBest, iBestPrice
	for i, tPack in ipairs(GetPacks()) do
		local iPrice = tonumber(tPack.price) or 0
		if Aeris.Shop:CanUsePack(LocalPlayer(), tPack) and (not iBestPrice or iPrice < iBestPrice) then
			iBest, iBestPrice = i, iPrice
		end
	end

	return iBest or 1
end

local function DrawEgg(RNDX, tPack, cx, iBottom, iBoxW, iBoxH, cColor, flAngle)
	local mEgg = UI.Mat("eggs/" .. (tPack.image or "farfadet"))
	local iMatW, iMatH = UI.MatSize(mEgg)

	local tCrop = tPack.crop or Aeris.Shop.Config.EggCrop
	local flCW, flCH, flCX, flCY = 1, 1, 0.5, 0.5
	if tCrop then
		flCW, flCH = tCrop.w / tCrop.ref, tCrop.h / tCrop.ref
		flCX, flCY = (tCrop.x + tCrop.w / 2) / tCrop.ref, (tCrop.y + tCrop.h / 2) / tCrop.ref
	end

	local flScale = math.min(iBoxW / (iMatW * flCW), iBoxH / (iMatH * flCH))
	local iW, iH = iMatW * flScale, iMatH * flScale
	local iVisW, iVisH = iW * flCW, iH * flCH

	surface.SetDrawColor(cColor)
	surface.SetMaterial(mEgg)
	surface.DrawTexturedRectRotated(cx + (0.5 - flCX) * iW, iBottom - iVisH / 2 + (0.5 - flCY) * iH, iW, iH, flAngle or 0)

	return iVisW, iVisH
end

UI.DrawEgg = DrawEgg

local function PaintScene(self, RNDX, w, h, tState)
	local tPacks = GetPacks()
	local cx = w / 2

	RNDX.Draw(RY(22), 0, 0, w, h, COLOR_SCENE_EDGE)
	RNDX.DrawMaterial(RY(22), -w * 0.1, -h * 0.25, w * 1.2, h * 1.5, COLOR_SCENE_CENTER, UI.Mat("glow"))

	local sx, sy = self:LocalToScreen(0, 0)
	render.SetScissorRect(sx, sy, sx + w, sy + h, true)
		UI.DrawRays(cx, RY(289), RY(1000), ColorAlpha(color_white, 255 * 0.6), RealTime() * 5)
		UI.DrawPokeball(RNDX, cx, RY(279), RY(700), C.white12)
	render.SetScissorRect(0, 0, 0, 0, false)

	RNDX.DrawMaterial(0, cx - RY(150), RY(369), RY(300), RY(56), ColorAlpha(color_white, 255 * 0.7), UI.Mat("glow"))

	tState.pos = UI.Approach(tState.pos, tState.index, CAROUSEL_SPEED)

	local sSideFont = UI.Font(18, "Bold")
	for i, tPack in ipairs(tPacks) do
		local flD = i - tState.pos
		local flAbs = math.abs(flD)
		if flAbs > 1.8 then continue end

		local flSide = math.min(flAbs, 1)
		local iBoxW = Lerp(flSide, RY(220), RY(140))
		local iBoxH = Lerp(flSide, RY(264), RY(168))
		local iBottom = Lerp(flSide, RY(403), RY(377))
		local flAlpha = Lerp(flSide, 1, SIDE_ALPHA) * math.Clamp(1.8 - flAbs, 0, 1)
		local flBob = (1 - flSide) * math.sin(RealTime() * 2) * RY(6)
		local flWobble = (1 - flSide) * math.sin(RealTime() * 1.3) * 3
		local flHover = (1 - flSide) * tState.hover
		local bLocked = not Aeris.Shop:CanUsePack(LocalPlayer(), tPack)
		local cEgg = bLocked and Color(150, 160, 180, 255 * flAlpha) or Color(255, 255, 255, 255 * flAlpha)

		DrawEgg(RNDX, tPack, cx + flD * RY(SIDE_OFFSET), iBottom + flBob, iBoxW * (1 + flHover * 0.06),
			iBoxH * (1 + flHover * 0.06), cEgg, flWobble)

		if flSide > 0.5 then
			local cLabel = ColorAlpha(color_white, 255 * 0.7 * flAlpha * (flSide - 0.5) * 2)
			draw.SimpleText(tPack.name, sSideFont, cx + flD * RY(SIDE_OFFSET), RY(391), cLabel,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end

	local iDotX = cx - (#tPacks * RY(18) + RY(20)) / 2
	for i = 1, #tPacks do
		local flActive = math.Clamp(1 - math.abs(i - tState.pos), 0, 1)
		local iDotW = Lerp(flActive, RY(10), RY(30))
		RNDX.Draw(RY(5), iDotX, RY(28), iDotW, RY(10), COLOR_DOT:Lerp(C.brandStrong, flActive))
		iDotX = iDotX + iDotW + RY(8)
	end

	local tPack = tPacks[tState.index]
	local iOwned = Aeris.Shop:GetOwnedPackAmount(tState.index)
	if iOwned > 0 then
		local sOwned = iOwned > 1 and iOwned .. " OEUFS POSSÉDÉS" or "1 OEUF POSSÉDÉ"
		Draw.Pill(RNDX, sOwned, UI.Font(13, "Bold"), RY(20), RY(20), RY(12), RY(6), color_white, C.ink)
	end

	local tPokemons = Aeris.Shop:GetPackPokemons(tPack)
	local sTag = #tPokemons .. " POKÉMON POSSIBLES"
	if not Aeris.Shop:CanUsePack(LocalPlayer(), tPack) then sTag = "RÉSERVÉ AUX VIP" end
	Draw.Pill(RNDX, sTag, UI.Font(13, "Bold"), cx, RY(546), RY(12), RY(6), color_white, C.brand, TEXT_ALIGN_CENTER)
	draw.SimpleText(tPack.name, UI.Font(40, "Bold"), cx, RY(578), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function CreateScene(vCard, tState, x, y, w, fnSelect)
	local vScene = vCard:Add("DButton")
	vScene:SetPos(x, y)
	vScene:SetSize(w, RY(SCENE_H))
	vScene:SetText("")
	vScene:SetCursor("arrow")

	vScene.Paint = function(self, sw, sh)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		local mx, my = self:CursorPos()
		local bOverEgg = self:IsHovered() and math.abs(mx - sw / 2) < RY(130) and my > RY(120) and my < RY(420)
		tState.hover = UI.Approach(tState.hover, bOverEgg and 1 or 0, 10)
		PaintScene(self, RNDX, sw, sh, tState)
	end

	local iArrow = RY(62)
	local vLeft = UI.CreateArrowButton(vScene, iArrow, true, function() fnSelect(tState.index - 1) end)
	vLeft:SetPos(RY(330), RY(298))

	local vRight = UI.CreateArrowButton(vScene, iArrow, false, function() fnSelect(tState.index + 1) end)
	vRight:SetPos(w - RY(330) - iArrow, RY(298))

	vScene.Think = function()
		vLeft:SetVisible(tState.index > 1)
		vRight:SetVisible(tState.index < #GetPacks())
	end

	vScene.OnMouseWheeled = function(_, iDelta)
		fnSelect(tState.index - iDelta)
	end

	return vScene
end

local function CreateQuantitySelector(vParent, tState, x, y)
	local RNDX = Argon.RNDX
	local tAmounts = Aeris.Shop.Config.AllowedAmounts
	local sFont = UI.Font(18, "Bold")
	local iOptW, iOptH, iPad = RY(52), RY(42), RY(4)

	local vSelector = vParent:Add("DPanel")
	vSelector:SetPos(x, y)
	vSelector:SetSize(iPad * 2 + #tAmounts * iOptW + (#tAmounts - 1) * iPad, iOptH + iPad * 2)
	vSelector.ActiveX = iPad

	vSelector.Paint = function(self, w, h)
		if not RNDX then return end

		RNDX.Draw(RY(16), 0, 0, w, h, color_white)

		local iTargetX = iPad
		for i, iAmount in ipairs(tAmounts) do
			if iAmount == tState.amount then iTargetX = iPad + (i - 1) * (iOptW + iPad) end
		end
		self.ActiveX = UI.Approach(self.ActiveX, iTargetX, 14)
		RNDX.Draw(RY(12), self.ActiveX, iPad, iOptW, iOptH, C.brand)
	end

	for i, iAmount in ipairs(tAmounts) do
		local vOption = vSelector:Add("Aeris:Button")
		vOption:SetPos(iPad + (i - 1) * (iOptW + iPad), iPad)
		vOption:SetSize(iOptW, iOptH)
		vOption:SetText("")
		vOption.Paint = function(self, w, h)
			local bActive = tState.amount == iAmount
			local cText = bActive and color_white or (self:IsHovered() and C.brand or C.ink)
			draw.SimpleText("×" .. iAmount, sFont, w / 2, h / 2, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vOption.DoClick = function()
			tState.amount = iAmount
			if tState.OnChange then tState.OnChange() end
		end
	end

	return vSelector
end

local function CreatePurchaseBar(vCard, tState, x, y, w, h)
	local RNDX = Argon.RNDX
	local bPokemon = UI.PlayerIsPokemon()

	local vBar = vCard:Add("DPanel")
	vBar:SetPos(x, y)
	vBar:SetSize(w, h)
	vBar.State = {}

	local function GetPack()
		return GetPacks()[tState.index]
	end

	local function CanOpenOwned()
		return bPokemon and Aeris.Shop:GetOwnedPackAmount(tState.index) >= tState.amount
	end

	vBar.Paint = function(self, bw, bh)
		if not RNDX then return end

		RNDX.Draw(RY(22), 0, 0, bw, bh, C.surface)
		draw.SimpleText("QUANTITÉ", UI.Font(13, "Bold"), RY(20), RY(16), C.muted)

		local iTotalX = self.TotalX or bw
		draw.SimpleText("TOTAL", UI.Font(13, "Bold"), iTotalX, bh / 2 - RY(26), C.muted, TEXT_ALIGN_RIGHT)

		if CanOpenOwned() then
			draw.SimpleText("Déjà possédé", UI.Font(18, "Bold"), iTotalX, bh / 2 + RY(14), C.green,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			return
		end

		local iTotal = UI.CountTo(self.State, "total", (tonumber(GetPack().price) or 0) * tState.amount)
		UI.DrawPrice(RNDX, iTotal, iTotalX, bh / 2 - RY(4), "blanc", TEXT_ALIGN_RIGHT)
	end

	CreateQuantitySelector(vBar, tState, RY(20), RY(38))

	local vPrimary
	local vGift = UI.CreateButton(vBar, {
		text = bPokemon and "Offrir" or "Offrir cet oeuf",
		style = bPokemon and "secondary" or "primary",
		icon = UI.Mat("icons/gift"),
		iconColor = bPokemon and C.gold or nil,
		onClick = function()
			Aeris.Shop:OpenGiftPopup({pack = tState.index, amount = tState.amount})
		end
	})

	if bPokemon then
		vPrimary = UI.CreateButton(vBar, {
			text = "Acheter et ouvrir",
			w = RY(250),
			onClick = function()
				if CanOpenOwned() then
					Aeris.Shop:OpenOwnedPack(tState.index, tState.amount)
				else
					Aeris.Shop:BuyPack(tState.index, tState.amount)
				end
			end
		})
	end

	local function Layout()
		local iX = w - RY(20)
		if IsValid(vPrimary) then
			iX = iX - vPrimary:GetWide()
			vPrimary:SetPos(iX, h / 2 - RY(26))
			iX = iX - RY(16)
		end

		iX = iX - vGift:GetWide()
		vGift:SetPos(iX, h / 2 - RY(26))
		vBar.TotalX = iX - RY(24)
	end

	tState.OnChange = function()
		local bUsable = Aeris.Shop:CanUsePack(LocalPlayer(), GetPack())
		vGift:SetEnabled(bUsable)

		if IsValid(vPrimary) then
			local iOwned = Aeris.Shop:GetOwnedPackAmount(tState.index)
			vPrimary.Label = CanOpenOwned() and "Ouvrir (" .. iOwned .. " possédés)" or "Acheter et ouvrir"
			vPrimary:SetEnabled(bUsable)
		end

		Layout()
	end

	vBar.Think = function(self)
		local iOwned = Aeris.Shop:GetOwnedPackAmount(tState.index)
		if iOwned == self.LastOwned then return end

		self.LastOwned = iOwned
		tState.OnChange()
	end

	tState.OnChange()

	return vBar
end

local function PaintPokemonRow(RNDX, tEntry, w, h, flFill, flMaxPercent)
	local tRarity = tEntry.rarity and UI.Rarities[tEntry.rarity] or UI.GetRarity(tEntry.percent, "eggs")
	local cRarity = tRarity.color
	local iAvatar = RY(64)
	local iAx, iAy = RY(12), h / 2 - iAvatar / 2

	RNDX.Draw(RY(18), 0, 0, w, h, ColorAlpha(cRarity, 255 * 0.1))
	RNDX.Draw(iAvatar / 2, iAx, iAy, iAvatar, iAvatar, cRarity)
	RNDX.Draw(iAvatar / 2, iAx + RY(3), iAy + RY(3), iAvatar - RY(6), iAvatar - RY(6), color_white)
	Aeris.PokemonIcon:Draw(RNDX, tEntry.id, iAx + RY(2), iAy + RY(1), iAvatar - RY(4), iAvatar - RY(4))

	local tPokemon = Aeris.Config.Pokemons[tEntry.id]
	local sName = tPokemon and tPokemon.name or tEntry.id
	local sNameFont = UI.Font(18, "Bold")
	local iTx = iAx + iAvatar + RY(14)
	local iTop = h / 2 - RY(22)

	draw.SimpleText(sName, sNameFont, iTx, iTop + RY(13), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local iPillX = iTx + Argon:GetTextWidth(sName, sNameFont) + RY(8)
	local iPillW = UI.DrawTag(RNDX, string.upper(tRarity.name), iPillX, iTop, cRarity, nil, 12)
	if Aeris.PC.UnlockedPokemons[tEntry.id] then
		UI.DrawTag(RNDX, "DÉJÀ DÉBLOQUÉ", iPillX + iPillW + RY(6), iTop, COLOR_UNLOCKED, nil, 12)
	end

	local sPercent = UI.FormatPercent(tEntry.percent)
	local sPercentFont = UI.Font(24, "Bold")
	draw.SimpleText(sPercent, sPercentFont, w - RY(14), h / 2, C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local iBarW = w - iTx - RY(90)
	local iBarY = iTop + RY(34)
	RNDX.Draw(RY(4), iTx, iBarY, iBarW, RY(8), color_white)
	RNDX.Draw(RY(4), iTx, iBarY, math.max(RY(8), iBarW * tEntry.percent / flMaxPercent * flFill), RY(8), cRarity)
end

local function CreateContentsCard(vPage, tState, x, y, w, h)
	local RNDX = Argon.RNDX
	local bPokemon = UI.PlayerIsPokemon()
	local iPad = RY(28)
	local iInfoH = bPokemon and 0 or RY(76)

	local vCard = vPage:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)

	vCard.Paint = function(_, cw, ch)
		if not RNDX then return end

		UI.DrawCard(RNDX, 0, 0, cw, ch)
		UI.Gradient(RNDX, RY(4), iPad, iPad, RY(8), RY(44), C.brand, C.brandStrong)
		draw.SimpleText("Pokémon à débloquer", UI.Font(26, "Bold"), iPad + RY(22), iPad - RY(4), C.ink)
		draw.SimpleText("Chances d'obtention pour un oeuf", UI.Font(16, "Medium"), iPad + RY(22), iPad + RY(30), C.textSoft)

		if bPokemon then return end

		local iBoxY = ch - iPad - iInfoH
		RNDX.Draw(RY(18), iPad, iBoxY, cw - iPad * 2, iInfoH, C.surface)
		RNDX.DrawCircle(iPad + RY(28), iBoxY + iInfoH / 2, RY(22), C.ink)
		RNDX.DrawMaterial(0, iPad + RY(17), iBoxY + iInfoH / 2 - RY(11), RY(22), RY(22), color_white, UI.Mat("icons/info"))
		UI.DrawWrapped("En tant que Dresseur, vous ne pouvez pas ouvrir d'oeuf : offrez-les aux joueurs Pokémon !",
			UI.Font(13, "SemiBold"), iPad + RY(52), iBoxY + RY(18), cw - iPad * 2 - RY(70), C.ink, 1.2)
	end

	local vScroll = vCard:Add("DScrollPanel")
	vScroll:SetPos(iPad, iPad + RY(72))
	vScroll:SetSize(w - iPad * 2, h - iPad * 2 - RY(72) - (iInfoH > 0 and iInfoH + RY(14) or 0))
	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(4))
	vBar:SetHideButtons(true)
	vBar.Paint = nil
	vBar.btnGrip.Paint = function(_, bw, bh) RNDX.Draw(bw / 2, 0, 0, bw, bh, C.border) end

	local function Rebuild()
		vScroll:Clear()

		local tPokemons = Aeris.Shop:GetPackPokemons(GetPacks()[tState.index])
		local flMax = tPokemons[1] and tPokemons[1].percent or 100
		local iRowH = RY(84)

		for i, tEntry in ipairs(tPokemons) do
			local vRow = vScroll:Add("DPanel")
			vRow:Dock(TOP)
			vRow:DockMargin(0, 0, RY(4), RY(14))
			vRow:SetTall(iRowH)
			vRow.Fill = 0
			vRow.Born = RealTime() + (i - 1) * ROW_STAGGER
			vRow:SetAlpha(0)
			vRow:AlphaTo(255, 0.3, (i - 1) * ROW_STAGGER)
			vRow.Paint = function(self, rw, rh)
				if not RNDX then return end
				if RealTime() > self.Born then self.Fill = UI.Approach(self.Fill, 1, 5) end

				PaintPokemonRow(RNDX, tEntry, rw, rh, self.Fill, flMax)
			end
		end
	end

	tState.OnPackChanged = Rebuild
	Rebuild()

	return vCard
end

Aeris.Shop:RegisterPage("eggs", function(vPage, tArgs)
	local RNDX = Argon.RNDX
	local x, y, w, h = UI.ContentRect()
	local bPokemon = UI.PlayerIsPokemon()
	local iRightW = RY(RIGHT_W)
	local iLeftW = w - iRightW - RY(GAP)
	local iPad = RY(14)
	local iPacks = #GetPacks()

	local tState = {
		index = math.Clamp(tArgs.pack or GetDefaultPack(), 1, iPacks),
		amount = tArgs.amount or 1,
		hover = 0
	}
	tState.pos = tState.index

	local function Select(iIndex)
		iIndex = math.Clamp(iIndex, 1, iPacks)
		if iIndex == tState.index then return end

		tState.index = iIndex
		Aeris:PlaySound("pc/click", 0.4)
		if tState.OnChange then tState.OnChange() end
		if tState.OnPackChanged then tState.OnPackChanged() end
	end

	local vCard = vPage:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(iLeftW, h)

	local sTitle = bPokemon and "Choisissez votre oeuf" or "Offrir un oeuf"
	local sSubtitle = bPokemon and "Chaque oeuf débloque un Pokémon jouable · " .. iPacks .. " oeufs disponibles"
		or "Offrez un oeuf : il débloquera un Pokémon jouable à son destinataire"

	local vBack = UI.CreateBackButton(vCard, iPad + RY(10), iPad + RY(6), function()
		Aeris.Shop:OpenPage("home", nil, -1)
	end)

	vCard.Paint = function(_, cw, ch)
		if not RNDX then return end

		UI.DrawCard(RNDX, 0, 0, cw, ch)
		UI.DrawPageTitle(vBack:GetX() + vBack:GetWide() + RY(14), iPad + RY(2), sTitle, sSubtitle)
	end

	UI.CreateCreatorCodeBar(vCard, iLeftW - iPad - RY(10), iPad + RY(9))

	local iSceneY = iPad + RY(74)
	CreateScene(vCard, tState, iPad, iSceneY, iLeftW - iPad * 2, Select)

	local iBarY = iSceneY + RY(SCENE_H) + RY(16)
	CreatePurchaseBar(vCard, tState, iPad, iBarY, iLeftW - iPad * 2, h - iBarY - iPad)

	local vContents = CreateContentsCard(vPage, tState, x + iLeftW + RY(GAP), y, iRightW, h)

	UI.AnimateIn(vCard, 0)
	UI.AnimateIn(vContents, 0.08)
end)

