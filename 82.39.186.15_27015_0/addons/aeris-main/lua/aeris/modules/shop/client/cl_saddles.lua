-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_saddles.lua
local RNDX = Aeris.Shop.UI.RNDX

local UI = Aeris.Shop.UI
local C = UI.Colors

local ENTER_STAGGER = 0.06
local AVATARS_PER_ROW = 8
local AVATAR_ROWS = 2
local LIST_COLUMNS = 12

local THEMES = {
	ground = {banner = "gold", color = C.gold, tag = "POKÉMON TERRESTRES"},
	swim = {banner = "blue", color = C.brand, tag = "POKÉMON MARINS"},
	fly = {banner = "purple", color = C.purple, tag = "POKÉMON VOLANTS"}
}

local function GetPokemons(sKind)
	local tIds = {}
	for sId, tMount in SortedPairs(Aeris.Montures.Config.Mounts) do
		if tMount.kind == sKind then
			tIds[#tIds + 1] = sId
		end
	end

	return tIds
end

local function PaintAvatars(tIds, x, y, w, vMore)
	local iGap = RY(8)
	local iSize = math.floor((w - iGap * (AVATARS_PER_ROW - 1)) / AVATARS_PER_ROW)
	local iMax = AVATARS_PER_ROW * AVATAR_ROWS

	for i = 1, math.min(#tIds, iMax) do
		local iX = x + (i - 1) % AVATARS_PER_ROW * (iSize + iGap)
		local iY = y + math.floor((i - 1) / AVATARS_PER_ROW) * (iSize + iGap)
		if i == iMax and vMore then
			vMore:SetPos(iX, iY)
			vMore:SetSize(iSize, iSize)
		else
			RNDX.Draw(iSize / 2, iX, iY, iSize, iSize, C.surface)
			Aeris.PokemonIcon:Draw(RNDX, tIds[i], iX + RY(2), iY + RY(2), iSize - RY(4), iSize - RY(4))
		end
	end
end

local function OpenPokemonList(tSaddle, tIds)
	local vOverlay = UI.CreateOverlay({
		light = true,
		skipLabel = "Fermer",
		onSkip = function(self) self:Close() end
	})
	if not vOverlay then return end

	vOverlay.OnMousePressed = function(self) self:Close() end

	local iPad, iTop = RY(32), RY(116)
	local iCellW, iCellH, iAvatar = RY(106), RY(116), RY(80)
	local iListW = iCellW * LIST_COLUMNS
	local iListH = math.ceil(#tIds / LIST_COLUMNS) * iCellH
	local iViewH = math.min(iListH, RY(820))

	local vPopup = vOverlay:Add("DPanel")
	vPopup:SetSize(iListW + iPad * 2, iTop + iViewH + iPad)
	vPopup:Center()
	vPopup.Paint = function(_, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h)
		UI.DrawPageTitle(iPad, iPad - RY(10), tSaddle.name, #tIds .. " Pokémon compatibles")
	end
	UI.AnimateIn(vPopup, 0)

	local vClose = UI.CreateButton(vPopup, {
		text = "Fermer",
		style = "secondary",
		icon = UI.Mat("icons/close"),
		onClick = function() vOverlay:Close() end
	})
	vClose:SetPos(vPopup:GetWide() - iPad - vClose:GetWide(), iPad - RY(6))

	local vScroll = vPopup:Add("DScrollPanel")
	vScroll:SetPos(iPad, iTop)
	vScroll:SetSize(iListW + RY(12), iViewH)
	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(4))
	vBar:SetHideButtons(true)
	vBar.Paint = nil
	vBar.btnGrip.Paint = function(_, w, h) RNDX.Draw(w / 2, 0, 0, w, h, C.border) end

	local vGrid = vScroll:Add("DPanel")
	vGrid:Dock(TOP)
	vGrid:SetTall(iListH)
	vGrid.Paint = function()
		for i, sId in ipairs(tIds) do
			local iX = (i - 1) % LIST_COLUMNS * iCellW + (iCellW - iAvatar) / 2
			local iY = math.floor((i - 1) / LIST_COLUMNS) * iCellH
			RNDX.Draw(iAvatar / 2, iX, iY, iAvatar, iAvatar, C.surface)
			Aeris.PokemonIcon:Draw(RNDX, sId, iX + RY(3), iY + RY(3), iAvatar - RY(6), iAvatar - RY(6))
			draw.SimpleText(
				Aeris.Config.Pokemons[sId].name,
				UI.Font(14, "SemiBold"),
				iX + iAvatar / 2,
				iY + iAvatar + RY(4),
				C.ink,
				TEXT_ALIGN_CENTER
			)
		end
	end
end

local function CreateMoreButton(vCard, tSaddle, tIds)
	local sText = "+" .. #tIds - AVATARS_PER_ROW * AVATAR_ROWS + 1

	local vMore = vCard:Add("Aeris:Button")
	vMore:SetText("")
	vMore.Hover = 0
	vMore.Paint = function(self, w, h)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)
		RNDX.Draw(w / 2, 0, 0, w, h, C.ink:Lerp(C.brandStrong, self.Hover))
		draw.SimpleText(
			sText,
			UI.Font(14, "SemiBold"),
			w / 2,
			h / 2,
			color_white,
			TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER
		)
	end
	vMore.DoClick = function() OpenPokemonList(tSaddle, tIds) end

	return vMore
end

local function BuySaddle(iOffer, tOffer, tSaddle)
	if Aeris.Shop:GetDiamonds() < tOffer.price then
		UI.Toast("Vous n'avez pas assez de diamants.", "icons/close", C.red)
		Aeris:PlaySound("error")
		return
	end

	Aeris.Modals:CreateModal({
		title = tSaddle.name,
		content = "Cet achat coûte " .. UI.FormatNumber(tOffer.price) .. " diamants.",
		type = "two-choices",
		confirm = "Confirmer",
		second_choice_text = "Annuler",
		callback = function()
			net.Start("Aeris.Shop:BuySaddle")
			net.WriteUInt(iOffer, 2)
			net.SendToServer()
		end
	})
end

local function CreateSaddleCard(vPage, iOffer, x, y, w, h)
	local tOffer = Aeris.Shop.Config.Saddles[iOffer]
	local tSaddle = Aeris.Montures.Config.Saddles[tOffer.kind]
	local tTheme = THEMES[tOffer.kind]
	local tIds = GetPokemons(tOffer.kind)
	local iPad, iContentX = RY(14), RY(36)
	local iBannerH, iIllu = RY(300), RY(236)
	local iContentW = w - iContentX * 2

	local tBanner = {
		theme = tTheme.banner, rays = RY(800), ballX = RY(470), ballY = RY(90), ballSize = RY(360),
		illustration = Argon:Material(tSaddle.icon), illuY = RY(32), illuW = iIllu, illuH = iIllu
	}

	local vCard = vPage:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)
	vCard.Hover = 0

	local bRest = #tIds > AVATARS_PER_ROW * AVATAR_ROWS
	local vMore = bRest and CreateMoreButton(vCard, tSaddle, tIds) or nil

	vCard.Paint = function(self)
		self.Hover = UI.Approach(self.Hover, (self:IsHovered() or self:IsChildHovered()) and 1 or 0, 8)
		tBanner.hover = self.Hover
		UI.DrawCard(RNDX, 0, 0, w, h)
		UI.DrawBanner(RNDX, self, iPad, iPad, w - iPad * 2, iBannerH, tBanner)

		local iY = iPad + iBannerH + RY(20)
		local _, iTagH = UI.DrawTag(RNDX, tTheme.tag, iContentX, iY, tTheme.color)
		iY = iY + iTagH + RY(8)

		local sTitleFont = UI.Font(36, "Bold")
		draw.SimpleText(tSaddle.name, sTitleFont, iContentX, iY, C.ink)
		iY = iY + draw.GetFontHeight(sTitleFont) + RY(4)
		iY = iY + UI.DrawWrapped(
			tSaddle.description,
			UI.Font(16, "Medium"),
			iContentX,
			iY,
			iContentW,
			C.textSoft,
			1.5
		) + RY(16)

		draw.SimpleText(#tIds .. " POKÉMON COMPATIBLES", UI.Font(13, "Bold"), iContentX, iY, C.muted)
		PaintAvatars(tIds, iContentX, iY + RY(26), iContentW, vMore)
	end

	local vButton = UI.CreateButton(vCard, {
		text = "Acheter",
		price = tOffer.price,
		x = iContentX,
		y = h - RY(82),
		w = iContentW,
		onClick = function() BuySaddle(iOffer, tOffer, tSaddle) end
	})
	vButton.Think = function(self)
		local bOwned = (Aeris.Inventory.Client.items[tSaddle.item] or 0) > 0
		local bAvailable = Aeris.Shop:AreSaddlesAvailable()
		local sBuy = bAvailable and "Acheter" or Aeris.Shop.Config.SaddlesSoonText
		self:SetEnabled(bAvailable and bOwned == false)
		self.Label = bOwned and "Possédée" or sBuy
		self.Price = bAvailable and bOwned == false and tOffer.price or nil
	end

	return vCard
end

Aeris.Shop:RegisterPage("saddles", function(vPage)
	local iX, iY, iW, iH = UI.ContentRect()
	local iGap, iTop = RY(24), RY(112)

	local vHeader = vPage:Add("DPanel")
	vHeader:SetPos(iX, iY)
	vHeader:SetSize(iW, RY(92))
	local vBack = UI.CreateBackButton(vHeader, RY(16), RY(20), function() Aeris.Shop:OpenPage("home", nil, -1) end)
	local iTitleX = RY(40) + vBack:GetWide()
	vHeader.Paint = function(_, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h)
		UI.DrawPageTitle(iTitleX, RY(14), "Selles", "Montez sur les Pokémon de votre équipe", 28)
	end
	UI.AnimateIn(vHeader, 0)

	local iCount = #Aeris.Shop.Config.Saddles
	local iCardW = math.floor((iW - iGap * (iCount - 1)) / iCount)
	for i = 1, iCount do
		local vCard = CreateSaddleCard(vPage, i, iX + (i - 1) * (iCardW + iGap), iY + iTop, iCardW, iH - iTop)
		UI.AnimateIn(vCard, i * ENTER_STAGGER)
	end
end)

