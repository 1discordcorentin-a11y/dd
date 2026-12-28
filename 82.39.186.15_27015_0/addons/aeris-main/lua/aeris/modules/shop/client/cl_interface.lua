-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_interface.lua
local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local CARD_PAD = 14
local ENTER_STAGGER = 0.07
local AVATAR_COUNT = 5

local function AnimateIn(vPanel, flDelay)
	local iX, iY = vPanel:GetPos()
	vPanel:SetPos(iX, iY + RY(30))
	vPanel:SetAlpha(0)
	vPanel:MoveTo(iX, iY, 0.45, flDelay, 0.3)
	vPanel:AlphaTo(255, 0.35, flDelay)
end

UI.AnimateIn = AnimateIn

local function GetAllEggPokemons()
	local tChances = {}
	for _, tPack in ipairs(Aeris.Shop.Config.Packs) do
		for _, tEntry in ipairs(Aeris.Shop:GetPackPokemons(tPack)) do
			tChances[tEntry.id] = math.min(tChances[tEntry.id] or 100, tEntry.percent)
		end
	end

	local tList = {}
	for sId, flPercent in pairs(tChances) do
		tList[#tList + 1] = {id = sId, percent = flPercent}
	end
	table.sort(tList, function(a, b) return a.percent < b.percent end)

	return tList
end

local function GetMinPrice(tList)
	local iMin
	for _, tEntry in ipairs(tList) do
		iMin = math.min(iMin or math.huge, tonumber(tEntry.price) or 0)
	end

	return iMin or 0
end

local function CountCosmetics()
	local tSeen, iCount = {}, 0
	for _, tChest in ipairs(Aeris.Shop.Config.Chests) do
		for _, tLoot in ipairs(tChest.items or {}) do
			local sClass = Aeris.Shop:GetChestLootClass(tLoot)
			if sClass and not tSeen[sClass] then
				tSeen[sClass] = true
				iCount = iCount + 1
			end
		end
	end

	return iCount
end

local function CreateHomeCard(vParent, tOpts)
	local RNDX = Argon.RNDX

	local vCard = vParent:Add("DPanel")
	vCard:SetPos(tOpts.x, tOpts.y)
	vCard:SetSize(tOpts.w, tOpts.h)
	vCard.Hover = 0

	local bHorizontal = tOpts.horizontal
	local iBannerW = bHorizontal and tOpts.bannerW or tOpts.w - RY(CARD_PAD) * 2
	local iBannerH = bHorizontal and tOpts.h - RY(CARD_PAD) * 2 or tOpts.bannerH
	local iContentX = bHorizontal and RY(CARD_PAD) + iBannerW + RY(22) or RY(CARD_PAD) + RY(22)
	local iContentY = bHorizontal and RY(CARD_PAD) + RY(22) or RY(CARD_PAD) + iBannerH + (tOpts.contentTop or RY(22))
	local iContentW = tOpts.w - iContentX - RY(CARD_PAD) - RY(22)

	vCard.Paint = function(self, w, h)
		if not RNDX then return end

		self.Hover = UI.Approach(self.Hover, (self:IsHovered() or self:IsChildHovered()) and 1 or 0, 8)
		UI.DrawCard(RNDX, 0, 0, w, h)

		local tBanner = tOpts.banner
		tBanner.hover = self.Hover
		UI.DrawBanner(RNDX, self, RY(CARD_PAD), RY(CARD_PAD), iBannerW, iBannerH, tBanner)

		local iY = iContentY
		local _, iTagH = UI.DrawTag(RNDX, tOpts.tag, iContentX, iY, tOpts.tagColor)
		iY = iY + iTagH + RY(10)

		local sTitleFont = UI.Font(tOpts.titleSize, "Bold")
		local iTitleX = iContentX
		for _, tPart in ipairs(tOpts.title) do
			draw.SimpleText(tPart[1], sTitleFont, iTitleX, iY, tPart[2] or C.ink)
			iTitleX = iTitleX + Argon:GetTextWidth(tPart[1], sTitleFont)
		end
		iY = iY + draw.GetFontHeight(sTitleFont) + RY(6)

		iY = iY + UI.DrawWrapped(tOpts.description, UI.Font(16, "Medium"), iContentX, iY, iContentW, C.textSoft, 1.5) + RY(10)

		if tOpts.paintExtra then tOpts.paintExtra(self, RNDX, iContentX, iY, iContentW) end

		local iFootY = h - RY(CARD_PAD) - RY(66)
		if tOpts.soonText then
			draw.SimpleText(tOpts.soonText, UI.Font(18, "Bold"), iContentX, iFootY + RY(20), tOpts.tagColor)
			return
		end

		draw.SimpleText("À partir de", UI.Font(12, "Medium"), iContentX, iFootY, C.muted)
		UI.DrawPrice(RNDX, tOpts.price, iContentX, iFootY + RY(20), "clair")
	end

	local vButton = UI.CreateButton(vCard, {
		text = tOpts.button,
		icon = tOpts.buttonIcon,
		onClick = tOpts.onClick
	})
	vButton:SetPos(tOpts.w - RY(CARD_PAD) - RY(22) - vButton:GetWide(), tOpts.h - RY(CARD_PAD) - RY(60))

	return vCard
end

local function PaintEggAvatars(RNDX, x, y)
	draw.SimpleText("POKÉMON À DÉBLOQUER", UI.Font(13, "Bold"), x, y, C.muted)

	local tPokemons = GetAllEggPokemons()
	local iSize, iGap = RY(64), RY(10)
	local iY = y + RY(26)

	for i = 1, math.min(#tPokemons, AVATAR_COUNT) do
		local tEntry = tPokemons[i]
		local tRarity = tEntry.rarity and UI.Rarities[tEntry.rarity] or UI.GetRarity(tEntry.percent, "eggs")
		local iX = x + (i - 1) * (iSize + iGap)
		local flBob = math.sin(RealTime() * 2 + i) * RY(1.5)

		RNDX.Draw(iSize / 2, iX, iY, iSize, iSize, tRarity.color)
		RNDX.Draw(iSize / 2, iX + RY(3), iY + RY(3), iSize - RY(6), iSize - RY(6), C.surface)
		Aeris.PokemonIcon:Draw(RNDX, tEntry.id, iX + RY(2), iY + RY(1) + flBob, iSize - RY(4), iSize - RY(4))
	end

	local iRest = #tPokemons - AVATAR_COUNT
	if iRest <= 0 then return end

	local iX = x + AVATAR_COUNT * (iSize + iGap)
	RNDX.Draw(iSize / 2, iX, iY, iSize, iSize, C.ink)
	draw.SimpleText("+" .. iRest, UI.Font(14, "SemiBold"), iX + iSize / 2, iY + iSize / 2,
		color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PaintInfoPills(RNDX, x, y, tTexts)
	local sFont = UI.Font(13, "Bold")
	for _, sText in ipairs(tTexts) do
		local w = Draw.Pill(RNDX, sText, sFont, x, y, RY(12), RY(6), C.surface, C.ink)
		x = x + w + RY(8)
	end
end

local function GetCosmeticsPills()
	local tChests = Aeris.Shop.Config.Chests
	local tLast = tChests[#tChests]

	return {
		#tChests .. " coffres",
		CountCosmetics() .. " cosmétiques",
		tLast and "Nouveau : " .. tLast.name or nil
	}
end

local function CreateCosmeticsCard(vPage, x, y, w, h)
	return CreateHomeCard(vPage, {
		x = x, y = y, w = w, h = h,
		horizontal = true, bannerW = RY(380),
		banner = {
			theme = "gold", rays = RY(533), raysX = RY(190), raysY = RY(205), ballX = RY(318),
			ballY = RY(123), ballSize = RY(451),
			illustration = "chest", illuX = RY(28), illuY = RY(89), illuW = RY(323), illuH = RY(252)
		},
		tag = "TENUES & ACCESSOIRES", tagColor = C.gold,
		title = {{"Cosmétiques"}}, titleSize = 36,
		description = "Ouvrez des coffres remplis de surprises : chapeaux, lunettes, accessoires… Affichez votre style !",
		paintExtra = function(_, RNDX, iX, iY) PaintInfoPills(RNDX, iX, iY, GetCosmeticsPills()) end,
		price = GetMinPrice(Aeris.Shop.Config.Chests),
		button = "Voir les coffres",
		onClick = function() Aeris.Shop:OpenPage("chests") end
	})
end

local function BuildHomePokemon(vPage, x, y, w, h)
	local iGap = RY(24)
	local iEggW = math.floor((w - iGap) / 2)
	local iColX = x + iEggW + iGap
	local iColW = w - iEggW - iGap
	local iCosmH = math.floor((h - iGap) / 2)
	local iServiceW = math.floor((iColW - iGap) / 2)
	local iServiceY = y + iCosmH + iGap
	local tStats = Aeris.Shop.Config.StatsOffers

	local tCards = {
		CreateHomeCard(vPage, {
			x = x, y = y, w = iEggW, h = h,
			bannerH = RY(470),
			banner = {
				theme = "blue", rays = RY(1134), ballX = RY(801), ballY = RY(141), ballSize = RY(517),
				illustration = "eggs", illuY = RY(24), illuW = RY(480), illuH = RY(360)
			},
			tag = "DÉBLOQUEZ DES POKÉMON JOUABLES", tagColor = C.brand,
			title = {{"Oeufs "}, {"Pokémon", C.brand}}, titleSize = 44,
			description = "Chaque oeuf débloque un nouveau Pokémon que vous pourrez incarner. Pour vous… ou à offrir à un ami !",
			paintExtra = function(_, RNDX, iX, iY) PaintEggAvatars(RNDX, iX, iY + RY(8)) end,
			price = GetMinPrice(Aeris.Shop.Config.Packs),
			button = "Choisir un oeuf",
			onClick = function() Aeris.Shop:OpenPage("eggs") end
		}),
		CreateCosmeticsCard(vPage, iColX, y, iColW, iCosmH),
		CreateHomeCard(vPage, {
			x = iColX, y = iServiceY, w = iServiceW, h = h - iCosmH - iGap,
			bannerH = RY(150), contentTop = RY(16),
			banner = {
				theme = "green", rays = RY(533), raysY = RY(95), ballX = RY(381), ballY = RY(57), ballSize = RY(209),
				illustration = "rerolls", illuX = RY(87), illuY = RY(8), illuW = RY(236), illuH = RY(142)
			},
			tag = "NATURE & IV", tagColor = C.green,
			title = {{"Rerolls"}}, titleSize = 28,
			description = "Relancez nature ou IV pour révéler tout votre potentiel.",
			price = math.min(tStats.reroll_nature, tStats.reroll_iv),
			button = "Relancer",
			onClick = function() Aeris.Shop:OpenPage("rerolls") end
		}),
		CreateHomeCard(vPage, {
			x = iColX + iServiceW + iGap, y = iServiceY, w = iColW - iServiceW - iGap, h = h - iCosmH - iGap,
			bannerH = RY(150), contentTop = RY(16),
			banner = {
				theme = "purple", rays = RY(533), raysY = RY(95), ballX = RY(381), ballY = RY(57), ballSize = RY(209),
				illustration = "reset", illuX = RY(110), illuY = RY(8), illuW = RY(190), illuH = RY(142)
			},
			tag = "POINTS D'EFFORT", tagColor = C.purple,
			title = {{"Reset EV"}}, titleSize = 28,
			description = "Remettez vos EV à zéro et repartez sur une nouvelle build.",
			price = tStats.reset_ev_all,
			button = "Réinitialiser",
			onClick = function() Aeris.Shop:OpenPage("reset") end
		})
	}

	for i, vCard in ipairs(tCards) do
		AnimateIn(vCard, (i - 1) * ENTER_STAGGER)
	end
end

local function BuildHomeTrainer(vPage, x, y, w, h)
	local iGap = RY(24)
	local iCardW = math.floor((w - iGap) / 2)
	local iColX = x + iCardW + iGap
	local iColW = w - iCardW - iGap
	local iRowH = math.floor((h - iGap) / 2)
	local tSaddles = Aeris.Shop.Config.Saddles

	local tCards = {
		CreateHomeCard(vPage, {
			x = x, y = y, w = iCardW, h = h,
			bannerH = RY(470),
			banner = {
				theme = "blue", rays = RY(1134), ballX = RY(801), ballY = RY(141), ballSize = RY(517),
				illustration = "eggs", illuY = RY(24), illuW = RY(480), illuH = RY(360)
			},
			tag = "À OFFRIR AUX JOUEURS POKÉMON", tagColor = C.brand,
			title = {{"Oeufs "}, {"Pokémon", C.brand}}, titleSize = 44,
			description = "Offrez des oeufs à vos amis Pokémon : chaque oeuf leur débloque un nouveau Pokémon jouable.",
			paintExtra = function(_, RNDX, iX, iY) PaintEggAvatars(RNDX, iX, iY + RY(8)) end,
			price = GetMinPrice(Aeris.Shop.Config.Packs),
			button = "Offrir un oeuf",
			buttonIcon = UI.Mat("icons/gift"),
			onClick = function() Aeris.Shop:OpenPage("eggs") end
		}),
		CreateCosmeticsCard(vPage, iColX, y, iColW, iRowH),
		CreateHomeCard(vPage, {
			x = iColX, y = y + iRowH + iGap, w = iColW, h = h - iRowH - iGap,
			horizontal = true, bannerW = RY(380),
			banner = {
				theme = "purple", rays = RY(533), raysX = RY(190), raysY = RY(205), ballX = RY(318),
				ballY = RY(123), ballSize = RY(451),
				illustration = Argon:Material(Aeris.Montures.Config.Saddles.fly.icon),
				illuY = RY(75), illuW = RY(280), illuH = RY(280)
			},
			tag = "MONTURES", tagColor = C.purple,
			title = {{"Selles"}}, titleSize = 36,
			description = "Montez sur les Pokémon de votre équipe : sur terre, dans l'eau ou dans les airs.",
			paintExtra = function(_, RNDX, iX, iY)
				PaintInfoPills(RNDX, iX, iY, {#tSaddles .. " selles", table.Count(Aeris.Montures.Config.Mounts) .. " Pokémon"})
			end,
			price = GetMinPrice(tSaddles),
			soonText = Aeris.Shop:AreSaddlesAvailable() == false and Aeris.Shop.Config.SaddlesSoonText or nil,
			button = "Voir les selles",
			onClick = function() Aeris.Shop:OpenPage("saddles") end
		})
	}

	for i, vCard in ipairs(tCards) do
		AnimateIn(vCard, (i - 1) * ENTER_STAGGER)
	end
end

Aeris.Shop:RegisterPage("home", function(vPage)
	local x, y, w, h = UI.ContentRect()

	if UI.PlayerIsPokemon() then
		BuildHomePokemon(vPage, x, y, w, h)
	else
		BuildHomeTrainer(vPage, x, y, w, h)
	end
end)

local function CreateRewardsButton(vContent)
	local vButton = UI.CreateButton(vContent, {
		text = "Récompense du jour",
		style = "secondary",
		icon = UI.Mat("icons/gift"),
		iconColor = C.brandStrong,
		x = RY(48), y = RY(47), h = RY(62),
		onClick = function() Aeris.Rewards:OpenMenu() end
	})
	vButton.PaintOver = function(_, w)
		if Aeris.Rewards:HasPending() then Aeris:DrawAlertBadge(w - RY(6), RY(8)) end
	end
end

local function CreateShopInterface(vContent)
	local vRoot = vContent:Add("DPanel")
	vRoot:SetSize(vContent:GetSize())
	vRoot:SetPaintBackground(false)
	Aeris.Shop.vRoot = vRoot
	vRoot.OnRemove = function() Aeris:PlaySound("shop_out", 0.4) end
	Aeris:PlaySound("shop_in", 0.4)

	UI.CreateDiamondBalance(vContent)
	CreateRewardsButton(vContent)
	Aeris.Shop:RequestSyncPacks()

	local tPending = Aeris.Shop.PendingPage
	Aeris.Shop.PendingPage = nil
	Aeris.Shop:OpenPage(tPending and tPending.page or "home", tPending and tPending.args)
end

function Aeris.Shop:OpenShop(sPage, tArgs)
	if self:GetRoot() and IsValid(Aeris.vMainFrame) then
		self:OpenPage(sPage or "home", tArgs)
		return
	end

	self.PendingPage = {page = sPage or "home", args = tArgs}
	Aeris:OpenMainFrame("shop")
end


local CREATOR_CODE_RESULTS = {
	applied = {text = "Code %s appliqué : merci pour votre soutien !"},
	removed = {text = "Code créateur retiré."},
	invalid = {text = "Ce code créateur n'existe pas.", error = true},
	own_code = {text = "Vous ne pouvez pas utiliser votre propre code.", error = true}
}

net.Receive("Aeris.Shop:CreatorCodeResult", function()
	local tResult = CREATOR_CODE_RESULTS[net.ReadString()]
	local sCode = net.ReadString()
	if not tResult then return end

	if tResult.error then
		UI.Toast(tResult.text, "icons/close", C.red)
		return
	end

	UI.Toast(tResult.text:format(sCode))
end)

function Aeris.Shop:GetCreatorCode()
	local sCode = LocalPlayer():GetNWString("AerisCreatorCode", "")

	return sCode ~= "" and sCode or nil
end

function UI.CreateCreatorCodeBar(vParent, x, y)
	local RNDX = Argon.RNDX
	local sLabelFont = UI.Font(13, "SemiBold")
	local sEntryFont = UI.Font(16, "Bold")
	local sShareFont = UI.Font(12, "Bold")
	local iH, iPad = RY(46), RY(6)
	local iLabelW = Argon:GetTextWidth("Code créateur", sLabelFont)
	local iEntryW, iCheck = RY(140), iH - iPad * 2
	local sShare = Aeris.Shop.Config.CreatorCodePercent .. " % au créateur"
	local iShareW = Argon:GetTextWidth(sShare, sShareFont)
	local iEntryX = RY(14) + iLabelW + RY(10)
	local iW = iEntryX + iEntryW + RY(8) + iCheck + RY(12) + iShareW + RY(14)

	local vBar = vParent:Add("DPanel")
	vBar:SetPos(x - iW, y)
	vBar:SetSize(iW, iH)

	vBar.Paint = function(_, w, h)
		if not RNDX then return end

		RNDX.Draw(RY(14), 0, 0, w, h, C.surface)
		draw.SimpleText("Code créateur", sLabelFont, RY(14), h / 2, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		RNDX.Draw(RY(10), iEntryX, iPad, iEntryW, h - iPad * 2, color_white)

		local bApplied = Aeris.Shop:GetCreatorCode() ~= nil
		local cShare = bApplied and C.green or C.muted
		draw.SimpleText(sShare, sShareFont, w - RY(14), h / 2, cShare, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local vEntry = vBar:Add("DTextEntry")
	vEntry:SetPos(iEntryX + RY(10), iPad)
	vEntry:SetSize(iEntryW - RY(20), iH - iPad * 2)
	vEntry:SetFont(sEntryFont)
	vEntry:SetText(Aeris.Shop:GetCreatorCode() or "")
	vEntry:SetPlaceholderText("CODE")
	vEntry:SetTextColor(C.ink)
	vEntry:SetCursorColor(C.ink)
	vEntry:SetPaintBackground(false)
	vEntry:SetUpdateOnType(true)
	vEntry.AllowInput = function(_, sChar)
		return #vEntry:GetValue() >= 32 or not string.match(sChar, "[%w_%-]")
	end

	local vConfirm = vBar:Add("Aeris:Button")
	vConfirm:SetPos(iEntryX + iEntryW + RY(8), iPad)
	vConfirm:SetSize(iCheck, iCheck)
	vConfirm:SetText("")
	vConfirm.Hover = 0
	vConfirm.Paint = function(self, w, h)
		if not RNDX then return end

		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)
		local sCurrent = Aeris.Shop:GetCreatorCode() or ""
		local bApplied = sCurrent ~= "" and string.upper(vEntry:GetValue()) == sCurrent
		local cBg = bApplied and C.green or C.brandStrong
		RNDX.Draw(RY(10), 0, 0, w, h, cBg)
		RNDX.Draw(RY(10), 0, 0, w, h, ColorAlpha(color_white, 255 * 0.15 * self.Hover))
		RNDX.DrawMaterial(0, w / 2 - RY(8), h / 2 - RY(6), RY(16), RY(12), color_white, UI.Mat("icons/check"))
	end
	vConfirm.DoClick = function()
		net.Start("Aeris.Shop:SetCreatorCode")
		net.WriteString(vEntry:GetValue())
		net.SendToServer()
	end
	vEntry.OnEnter = vConfirm.DoClick

	return vBar
end

Aeris.tMainFrameTabs = Aeris.tMainFrameTabs or {}
Aeris.tMainFrameTabs["shop"] = {
	name = "Boutique",
	icon = "aeris/inventory_v2/bag.png",
	func = CreateShopInterface,
	hasAlert = function() return Aeris.Rewards:HasPending() end,
	order = 4
}

hook.Add("PlayerButtonDown", "aeris/shop/open-menu", function(pPlayer, iButton)
	if pPlayer ~= LocalPlayer() then return end
	if string.upper(input.GetKeyName(iButton)) ~= Aeris.Bind:GetBindValue("aeris_shop_menu_key") then return end

	Aeris:OpenMainFrame("shop")
end)

