-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_gift.lua
local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local POPUP_W, POPUP_H = 780, 848
local PLAYER_COLUMNS = 3
local MAX_QUANTITY = 99
local NOTIF_DURATION = 12

local COLOR_GIFT_BG = Color(255, 243, 222)
local COLOR_FOOTER_BG = Color(255, 248, 235)
local COLOR_SELECTED_BG = Color(234, 243, 255)

local GIFT_ERRORS = {
	not_enough_diamonds = "Vous n'avez pas assez de diamants.",
	target_offline = "Ce joueur n'est plus connecté.",
	target_not_pokemon = "Seuls les joueurs Pokémon peuvent recevoir des oeufs.",
	invalid_steamid = "Destinataire invalide.",
	self_gift = "Vous ne pouvez pas vous offrir un cadeau.",
	cannot_use = "Vous ne pouvez pas offrir cet oeuf.",
	diamonds_loading = "Vos diamants sont encore en chargement."
}

local function IsSteamID(sText)
	return string.match(sText, "^STEAM_[0-5]:[01]:%d+$") or string.match(sText, "^7656119%d+$")
end

local function GetRecipients(sFilter)
	local tList = {}
	local sLower = string.lower(string.Trim(sFilter or ""))

	for _, ply in player.Iterator() do
		if ply == LocalPlayer() or ply:GetCharacterType() ~= "pokemon" then continue end

		local bMatch = sLower == "" or string.find(string.lower(ply:Nick()), sLower, 1, true)
			or ply:SteamID() == sFilter or ply:SteamID64() == sFilter
		if bMatch then tList[#tList + 1] = ply end
	end

	table.sort(tList, function(a, b) return a:Nick() < b:Nick() end)

	return tList
end

local function PluralName(sName, iQty)
	if iQty <= 1 then return "1 " .. sName end

	return iQty .. " " .. string.gsub(sName, "^Oeuf", "Oeufs", 1)
end

local function PaintSectionLabel(sText, x, y)
	draw.SimpleText(sText, UI.Font(13, "Bold"), x, y, C.muted)
end

local function CreateSearchField(vParent, tState, x, y, w, fnChanged)
	local RNDX = Argon.RNDX
	local iH = RY(56)

	local vField = vParent:Add("DPanel")
	vField:SetPos(x, y)
	vField:SetSize(w, iH)
	vField.Paint = function(_, fw, fh)
		if not RNDX then return end

		Draw.Shadow(RNDX, RY(16), 0, 0, fw, fh - RY(4), C.shadowCard, RY(3), RY(4))
		RNDX.Draw(RY(16), 0, 0, fw, fh - RY(4), color_white)
		RNDX.DrawMaterial(0, RY(20), (fh - RY(4)) / 2 - RY(11), RY(22), RY(22), C.brand, Draw.Material("search"))
	end

	local vEntry = vField:Add("DTextEntry")
	vEntry:SetPos(RY(56), 0)
	vEntry:SetSize(w - RY(72), iH - RY(4))
	vEntry:SetFont(UI.Font(18, "SemiBold"))
	vEntry:SetTextColor(C.ink)
	vEntry:SetCursorColor(C.ink)
	vEntry:SetPlaceholderText("Pseudo ou SteamID d'un joueur Pokémon")
	vEntry:SetPaintBackground(false)
	vEntry:SetUpdateOnType(true)
	vEntry.OnValueChange = function(_, sValue)
		tState.search = sValue
		fnChanged()
	end

	return vField
end

local function CreatePlayerCard(vParent, tState, ply, w, h)
	local RNDX = Argon.RNDX

	local vCard = vParent:Add("Aeris:Button")
	vCard:SetSize(w, h)
	vCard:SetText("")
	vCard.Selected = 0
	vCard.Hover = 0

	vCard.Paint = function(self, cw, ch)
		if not RNDX or not IsValid(ply) then return end

		local bSelected = tState.target == ply
		self.Selected = UI.Approach(self.Selected, bSelected and 1 or 0, 12)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)

		local cBorder = C.border:Lerp(C.brand, math.max(self.Selected, self.Hover * 0.5))
		RNDX.Draw(RY(14), 0, 0, cw, ch, cBorder)
		RNDX.Draw(RY(12), RY(2), RY(2), cw - RY(4), ch - RY(4), color_white:Lerp(COLOR_SELECTED_BG, self.Selected))

		local tPokemon = ply:GetCharacterPokemon()
		local iIcon = ch - RY(16)
		if tPokemon then Aeris.PokemonIcon:Draw(RNDX, tPokemon.id, RY(10), RY(8), iIcon, iIcon) end

		local sSpecies = tPokemon and tPokemon.name or "Pokémon"
		draw.SimpleText(ply:Nick(), UI.Font(14, "Bold"), RY(18) + iIcon, ch / 2 - RY(1), C.ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(sSpecies .. " · en ligne", UI.Font(12, "Medium"), RY(18) + iIcon, ch / 2 + RY(1), C.textSoft)

		if self.Selected < 0.01 then return end

		local iCheck = RY(24) * UI.EaseOutBack(self.Selected)
		RNDX.DrawCircle(cw - RY(24), ch / 2, iCheck, C.brand)
		RNDX.DrawMaterial(0, cw - RY(24) - iCheck * 0.3, ch / 2 - iCheck * 0.22, iCheck * 0.6,
			iCheck * 0.45, color_white, UI.Mat("icons/check"))
	end

	vCard.DoClick = function()
		tState.target = ply
	end

	return vCard
end

local function CreateStepper(vParent, tState, iPack)
	local RNDX = Argon.RNDX
	local iBtn = RY(36)

	local vStepper = vParent:Add("DPanel")
	vStepper:SetSize(iBtn * 2 + RY(56), iBtn + RY(12))
	vStepper.Paint = function(_, w, h)
		if not RNDX then return end

		RNDX.Draw(RY(14), 0, 0, w, h, color_white)
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, C.border, RY(1))
		draw.SimpleText(tState.quantities[iPack] or 0, UI.Font(18, "Bold"), w / 2, h / 2, C.ink,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local function CreateStep(sSign, iDelta, bPrimary)
		local vStep = vStepper:Add("Aeris:Button")
		vStep:SetSize(iBtn, iBtn)
		vStep:SetText("")
		vStep.Paint = function(self, w, h)
			if not RNDX then return end

			local cBg = bPrimary and C.brandStrong or C.surface
			if self:IsHovered() then cBg = bPrimary and C.brand or C.border end
			RNDX.Draw(RY(10), 0, 0, w, h, cBg)
			draw.SimpleText(sSign, UI.Font(18, "Bold"), w / 2, h / 2 - RY(1),
				bPrimary and color_white or C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vStep.DoClick = function()
			tState.quantities[iPack] = math.Clamp((tState.quantities[iPack] or 0) + iDelta, 0, MAX_QUANTITY)
		end

		return vStep
	end

	CreateStep("−", -1, false):SetPos(RY(6), RY(6))
	CreateStep("+", 1, true):SetPos(vStepper:GetWide() - RY(6) - iBtn, RY(6))

	return vStepper
end

local function CreatePackRow(vParent, tState, iPack, tPack, w, h)
	local RNDX = Argon.RNDX

	local vRow = vParent:Add("DPanel")
	vRow:SetSize(w, h)
	vRow.Active = 0
	vRow.Paint = function(self, rw, rh)
		if not RNDX then return end

		local iQty = tState.quantities[iPack] or 0
		self.Active = UI.Approach(self.Active, iQty > 0 and 1 or 0, 10)

		RNDX.Draw(RY(16), 0, 0, rw, rh, C.border:Lerp(C.surface, self.Active))
		RNDX.Draw(RY(15), RY(1), RY(1), rw - RY(2), rh - RY(2), color_white:Lerp(C.surface, self.Active))

		local flBounce = self.Active * math.abs(math.sin(RealTime() * 3)) * RY(3)
		UI.DrawEgg(RNDX, tPack, RY(44), rh - RY(12) - flBounce, RY(52), RY(60), color_white)
		draw.SimpleText(tPack.name, UI.Font(20, "Bold"), RY(88), rh / 2 - RY(2), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI.DrawPrice(RNDX, tonumber(tPack.price) or 0, RY(88), rh / 2 + RY(2),
			self.Active > 0.5 and "blanc" or "clair", nil, 16)
	end

	local vStepper = CreateStepper(vRow, tState, iPack)
	vStepper:SetPos(w - RY(16) - vStepper:GetWide(), h / 2 - vStepper:GetTall() / 2)

	return vRow
end

local function GetCart(tState)
	local tCart, iTotal, iEggs = {}, 0, 0
	for iPack, iQty in pairs(tState.quantities) do
		local tPack = Aeris.Shop.Config.Packs[iPack]
		if not tPack or iQty <= 0 then continue end

		tCart[#tCart + 1] = {id = iPack, quantity = iQty}
		iTotal = iTotal + (tonumber(tPack.price) or 0) * iQty
		iEggs = iEggs + iQty
	end

	return tCart, iTotal, iEggs
end

local function PaintFooter(RNDX, tState, x, y, w, h)
	local _, iTotal, iEggs = GetCart(tState)
	local sTarget = IsValid(tState.target) and string.upper(tState.target:Nick()) or "…"
	local sEggs = iEggs > 1 and iEggs .. " OEUFS" or iEggs .. " OEUF"

	RNDX.Draw(RY(16), x, y, w, h, COLOR_FOOTER_BG)
	draw.SimpleText("TOTAL · " .. sEggs .. " POUR " .. sTarget, UI.Font(13, "Bold"), x + RY(18), y + RY(16), C.textSoft)

	local iShown = UI.CountTo(tState, "shownTotal", iTotal)
	local iPriceW = UI.DrawPrice(RNDX, iShown, x + RY(16), y + RY(42), "blanc")

	local iBalance = Aeris.Shop:GetDiamonds() - iTotal
	local sInfo = "Solde après envoi : " .. UI.FormatNumber(math.max(iBalance, 0))
	local sCode = Aeris.Shop:GetCreatorCode()
	if sCode and iTotal > 0 then
		local iShare = math.floor(iTotal * Aeris.Shop.Config.CreatorCodePercent / 100)
		sInfo = sInfo .. " · " .. iShare .. " reversés à " .. sCode
	end

	local cInfo = iBalance < 0 and C.red or C.textSoft
	draw.SimpleText(sInfo, UI.Font(12, "SemiBold"), x + RY(28) + iPriceW, y + RY(59), cInfo,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function Aeris.Shop:OpenGiftPopup(tArgs)
	tArgs = tArgs or {}

	local vOverlay = UI.CreateOverlay({light = true, keyboard = true})
	if not vOverlay then return end

	local RNDX = Argon.RNDX
	local tState = {
		search = "",
		quantities = {},
		message = ""
	}
	if tArgs.pack then tState.quantities[tArgs.pack] = tArgs.amount or 1 end

	local iW, iH = RY(POPUP_W), RY(POPUP_H)
	local iPad = RY(32)
	local iInnerW = iW - iPad * 2

	local vPopup = vOverlay:Add("DPanel")
	vPopup:SetSize(iW, iH)
	vPopup:Center()
	local iFinalY = vPopup:GetY()
	vPopup:SetY(iFinalY + RY(40))
	vPopup:MoveTo(vPopup:GetX(), iFinalY, 0.35, 0, 0.3)

	local iPlayersY = RY(128) + RY(56) + RY(14)
	local iCardH = RY(62)
	local iPlayersH = iCardH * 2 + RY(10)
	local iPacksY = iPlayersY + iPlayersH + RY(64)

	vPopup.Paint = function(_, w, h)
		if not RNDX then return end

		Draw.Shadow(RNDX, RY(32), 0, 0, w, h, C.shadowCard, RY(8), RY(24))
		RNDX.Draw(RY(32), 0, 0, w, h, color_white)

		RNDX.Draw(RY(14), iPad, iPad, RY(58), RY(58), COLOR_GIFT_BG)
		RNDX.DrawMaterial(0, iPad + RY(16), iPad + RY(16), RY(26), RY(26), C.gold, UI.Mat("icons/gift"))
		draw.SimpleText("Offrir des oeufs", UI.Font(30, "Bold"), iPad + RY(76), iPad - RY(4), C.ink)
		draw.SimpleText("Le destinataire débloquera les Pokémon en ouvrant ses oeufs",
			UI.Font(16, "Medium"), iPad + RY(76), iPad + RY(36), C.textSoft)

		PaintSectionLabel("1 · DESTINATAIRE", iPad, RY(108))
		if #GetRecipients(tState.search) == 0 then
			draw.SimpleText("Aucun joueur Pokémon connecté ne correspond.", UI.Font(14, "SemiBold"),
				w / 2, iPlayersY + iPlayersH / 2, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText("Seuls les joueurs Pokémon connectés peuvent recevoir des oeufs · SteamID accepté",
			UI.Font(12, "SemiBold"),
			iPad, iPlayersY + iPlayersH + RY(10), C.textSoft)
		PaintSectionLabel("2 · OEUFS À OFFRIR", iPad, iPacksY - RY(26))

		PaintFooter(RNDX, tState, iPad, h - iPad - RY(84), iInnerW, RY(84))
	end

	local vClose = vPopup:Add("Aeris:Button")
	vClose:SetSize(RY(62), RY(62))
	vClose:SetPos(iW - iPad - RY(62) + RY(10), iPad - RY(10))
	vClose:SetText("")
	vClose.Hover = 0
	vClose.Paint = function(self, w, h)
		if not RNDX then return end

		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, 12)
		Draw.Shadow(RNDX, RY(13), 0, 0, w, h, C.shadowCard, RY(4), RY(10))
		RNDX.Draw(RY(13), 0, 0, w, h, color_white)
		surface.SetDrawColor(C.ink:Lerp(C.red, self.Hover))
		surface.SetMaterial(UI.Mat("icons/close"))
		surface.DrawTexturedRectRotated(w / 2, h / 2, RY(20), RY(20), self.Hover * 90)
	end
	vClose.DoClick = function() vOverlay:Close() end

	local vPlayers = vPopup:Add("DScrollPanel")
	vPlayers:SetPos(iPad, iPlayersY)
	vPlayers:SetSize(iInnerW, iPlayersH)
	vPlayers:GetVBar():SetWide(0)

	local vGrid = vPlayers:Add("DIconLayout")
	vGrid:Dock(TOP)
	vGrid:SetSpaceX(RY(10))
	vGrid:SetSpaceY(RY(10))

	local function RefreshPlayers()
		vGrid:Clear()

		local tPlayers = GetRecipients(tState.search)
		local iCardW = math.floor((iInnerW - RY(10) * (PLAYER_COLUMNS - 1)) / PLAYER_COLUMNS)
		for _, ply in ipairs(tPlayers) do
			CreatePlayerCard(vGrid, tState, ply, iCardW, iCardH)
		end

		if IsSteamID(string.Trim(tState.search)) and #tPlayers == 1 then
			tState.target = tPlayers[1]
		end
		vGrid:Layout()
	end

	CreateSearchField(vPopup, tState, iPad, RY(128), iInnerW, RefreshPlayers)
	RefreshPlayers()

	local iRowH, iRowGap = RY(76), RY(10)
	for i, tPack in ipairs(Aeris.Shop.Config.Packs) do
		local vRow = CreatePackRow(vPopup, tState, i, tPack, iInnerW, iRowH)
		vRow:SetPos(iPad, iPacksY + (i - 1) * (iRowH + iRowGap))
		UI.AnimateIn(vRow, 0.1 + i * 0.05)
	end

	local iMessageY = iPacksY + #Aeris.Shop.Config.Packs * (iRowH + iRowGap) + RY(6)
	local iMaxMessage = Aeris.Shop.Config.GiftMessageLength

	local vMessage = vPopup:Add("DPanel")
	vMessage:SetPos(iPad, iMessageY)
	vMessage:SetSize(iInnerW, RY(52))
	vMessage.Paint = function(_, w, h)
		if not RNDX then return end

		RNDX.Draw(RY(16), 0, 0, w, h, C.surface)
		draw.SimpleText(utf8.len(tState.message) .. " / " .. iMaxMessage, UI.Font(12, "SemiBold"),
			w - RY(16), h / 2, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local vMessageEntry = vMessage:Add("DTextEntry")
	vMessageEntry:SetPos(RY(16), 0)
	vMessageEntry:SetSize(iInnerW - RY(100), RY(52))
	vMessageEntry:SetFont(UI.Font(15, "Medium"))
	vMessageEntry:SetTextColor(C.ink)
	vMessageEntry:SetCursorColor(C.ink)
	vMessageEntry:SetPlaceholderText("Ajouter un message (facultatif)")
	vMessageEntry:SetPaintBackground(false)
	vMessageEntry:SetUpdateOnType(true)
	vMessageEntry.AllowInput = function(self)
		return (utf8.len(self:GetValue()) or 0) >= iMaxMessage
	end
	vMessageEntry.OnValueChange = function(_, sValue)
		tState.message = utf8.len(sValue) and sValue or ""
	end

	local iFooterY = iH - iPad - RY(84)
	local vSend = UI.CreateButton(vPopup, {
		text = "Envoyer",
		icon = UI.Mat("icons/gift"),
		onClick = function()
			local tCart = GetCart(tState)
			if not IsValid(tState.target) or #tCart == 0 then return end

			Aeris.Shop:SendGift(tState.target:SteamID(), tCart, tState.message)
			tState.sent = true
		end
	})
	vSend:SetPos(iW - iPad - RY(16) - vSend:GetWide(), iFooterY + RY(16))

	local vCancel = UI.CreateButton(vPopup, {
		text = "Annuler",
		style = "secondary",
		onClick = function() vOverlay:Close() end
	})
	vCancel:SetPos(vSend:GetX() - RY(10) - vCancel:GetWide(), iFooterY + RY(16))

	vPopup.Think = function()
		local tCart, iTotal = GetCart(tState)
		local bReady = IsValid(tState.target) and #tCart > 0 and iTotal <= Aeris.Shop:GetDiamonds()
		vSend:SetEnabled(bReady and not tState.sent)
	end

	self.vGiftOverlay = vOverlay
end


net.Receive("Aeris.Shop:SendGiftResult", function()
	local vOverlay = Aeris.Shop.vGiftOverlay

	if not net.ReadBool() then
		local sReason = net.ReadString()
		UI.Toast(GIFT_ERRORS[sReason] or "L'envoi du cadeau a échoué.", "icons/close", C.red)
		Aeris:PlaySound("error", 0.4)
		if IsValid(vOverlay) then vOverlay:Close() end
		return
	end

	local sTarget = net.ReadString()
	local iEggs = net.ReadUInt(16)
	if IsValid(vOverlay) then vOverlay:Close() end

	UI.Toast("Cadeau envoyé à " .. sTarget .. " · " .. iEggs .. (iEggs > 1 and " oeufs" or " oeuf"))
	Aeris:PlaySound("npc/success", 0.5)
	hook.Run("Aeris:Shop:GiftSent")
end)

local function ShowGiftNotification(sSender, sMessage, tEntries)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	if IsValid(Aeris.Shop.vGiftNotif) then Aeris.Shop.vGiftNotif:Remove() end

	local tParts = {}
	for _, tEntry in ipairs(tEntries) do
		local tPack = Aeris.Shop.Config.Packs[tEntry.id]
		if tPack then tParts[#tParts + 1] = PluralName(tPack.name, tEntry.qty) end
	end

	local sTitle = sSender .. " vous offre " .. table.concat(tParts, " et ") .. " !"
	local sTitleFont = UI.Font(22, "Bold")
	local tFirstPack = Aeris.Shop.Config.Packs[tEntries[1].id]
	local iW = math.max(RY(714), RY(130) + Argon:GetTextWidth(sTitle, sTitleFont) + RY(220))
	local iH = RY(112)

	local vNotif = vgui.Create("DPanel")
	vNotif:SetSize(iW, iH)
	vNotif:SetPos(ScrW() / 2 - iW / 2, -iH)
	vNotif:MoveTo(ScrW() / 2 - iW / 2, RY(60), 0.5, 0, 0.3)
	vNotif:SetDrawOnTop(true)
	vNotif.Born = RealTime()
	Aeris.Shop.vGiftNotif = vNotif

	vNotif.Paint = function(_, w, h)
		Draw.Shadow(RNDX, RY(24), 0, 0, w, h, C.shadowCard, RY(6), RY(16))
		RNDX.Draw(RY(24), 0, 0, w, h, color_white)

		RNDX.Draw(RY(18), RY(18), RY(18), RY(76), RY(76), COLOR_GIFT_BG)
		local flBob = math.sin(RealTime() * 3) * RY(3)
		UI.DrawEgg(RNDX, tFirstPack, RY(56), RY(88) + flBob, RY(56), RY(64), color_white, math.sin(RealTime() * 5) * 6)

		RNDX.DrawMaterial(0, RY(112), RY(22), RY(14), RY(14), C.gold, UI.Mat("icons/gift"))
		draw.SimpleText("CADEAU REÇU", UI.Font(13, "Bold"), RY(132), RY(29), C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(sTitle, sTitleFont, RY(112), RY(56), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if sMessage ~= "" then
			draw.SimpleText("« " .. sMessage .. " »", UI.Font(13, "SemiBold"), RY(112), RY(84),
				C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local vOpen = UI.CreateButton(vNotif, {
		text = "Ouvrir maintenant",
		font = 17,
		onClick = function()
			vNotif:Remove()
			Aeris.Shop:OpenShop("eggs", {pack = tEntries[1].id})
		end
	})
	vOpen:SetPos(iW - RY(18) - vOpen:GetWide(), iH / 2 - vOpen:GetTall() / 2)

	vNotif.Think = function(self)
		if RealTime() - self.Born < NOTIF_DURATION or self.Leaving then return end

		self.Leaving = true
		self:MoveTo(self:GetX(), -iH - RY(20), 0.4, 0, 0.3, function()
			if IsValid(self) then self:Remove() end
		end)
	end

	Aeris:PlaySound("notification", 0.6)
end

net.Receive("Aeris.Shop:GiftReceived", function()
	local sSender = net.ReadString()
	local sMessage = net.ReadString()
	local iCount = net.ReadUInt(8)
	local tEntries = {}

	for _ = 1, iCount do
		tEntries[#tEntries + 1] = {id = net.ReadUInt(8), qty = net.ReadUInt(16)}
	end

	if #tEntries == 0 then return end

	ShowGiftNotification(sSender, sMessage, tEntries)
end)

