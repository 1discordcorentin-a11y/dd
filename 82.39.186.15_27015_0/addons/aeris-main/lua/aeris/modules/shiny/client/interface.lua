-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shiny/client/interface.lua
local UI, Draw, C

local GAP = 20
local HERO_W = 760
local PAD = 24
local TOP_Y = 112
local HEAD_H = 40
local CARD_H = 266
local EVENT_COLUMNS = 4
local EVENT_GAP = 14
local FOOTER_H = 128
local BUTTON_W = 300
local HERO_MODEL_SIZE = 620
local CARD_MODEL_SIZE = 184
local SPIN_SPEED = 20
local DRAG_SPEED = 0.5
local ANIM_SPEED = 12
local RADIUS_FIT = 1.2
local CAMERA_DIRECTION = Vector(1, 1, 0.35)
local MAIN_CATEGORIES = {"normal", "shiny", "custom"}

local COLOR_GLOW = Color(255, 255, 255, 255 * 0.09)
local COLOR_FILIGRANE = Color(11, 34, 82, 255 * 0.12)
local COLOR_LOCKED = Color(165, 172, 190)

local function formatDate(sDate)
	return (string.gsub(sDate, "^(%d+)-(%d+)-(%d+)$", "%3/%2/%1"))
end

local function getObtainText(tSkin)
	local tEvent = tSkin.event
	local sObtain = tEvent and tEvent.obtain or Aeris.Shiny.Config.Categories[tSkin.category].obtain
	if not tEvent then return sObtain end

	local sPhase = Aeris.Shiny:GetEventPhase(tEvent)
	if sPhase == "over" then return tEvent.event .. " : évènement terminé." end
	if sPhase == "soon" then return tEvent.event .. " : à partir du " .. formatDate(tEvent.starts) .. "." end

	local sUntil = tEvent.ends and " Jusqu'au " .. formatDate(tEvent.ends) .. "." or ""

	return (tSkin.claimable and "Offert pendant l'évènement " .. tEvent.event .. "." or sObtain) .. sUntil
end

local function getState(tUI, tSkin)
	if tUI.equipped == tSkin.id then return "Équipé", C.brand end
	if tSkin.owned then return "Possédé", C.green end
	if tSkin.claimable then return "À récupérer", C.gold end

	return "Verrouillé", C.muted
end

local function canEquip(sPokemonId)
	local ply = LocalPlayer()
	if ply:GetCharacterType() ~= "pokemon" then return false end

	return ply:GetCharacterID() == sPokemonId or Aeris.PC.PlayerHasUnlockedPokemon(ply, sPokemonId)
end

local function getAction(tUI, tSkin)
	if not canEquip(tUI.pokemon) then
		return "Équiper", false, "Il faut jouer un Pokémon et avoir débloqué celui-ci pour l'équiper."
	end

	if not tSkin.owned and not tSkin.claimable then return "Verrouillé", false, getObtainText(tSkin) end

	local bIncarnate = tUI.fnContinue ~= nil and LocalPlayer():GetCharacterID() ~= tUI.pokemon
	if tSkin.claimable then
		return bIncarnate and "Récupérer et incarner" or "Récupérer", true, getObtainText(tSkin)
	end

	local bEquipped = tUI.equipped == tSkin.id
	local sInfo = bEquipped and "C'est votre skin actuel pour ce Pokémon."
		or "Votre choix est gardé pour ce Pokémon, même après une déconnexion."
	if bIncarnate then return "Incarner", true, sInfo end

	return bEquipped and "Équipé" or "Équiper", not bEquipped, sInfo
end

local function frameModel(vModel)
	if not IsValid(vModel) or not IsValid(vModel.Entity) then return end

	local tSize = Aeris.Evolution.Scene.Measure(vModel.Entity)
	local vCenter = Vector(0, 0, tSize.height / 2)

	vModel:SetLookAt(vCenter)
	vModel:SetCamPos(vCenter + CAMERA_DIRECTION * math.max(tSize.height, tSize.radius * RADIUS_FIT))
end

local function setupModel(vModel, sPokemonId, tSkin, fnGetYaw)
	Draw.SetupModel(vModel, Aeris.Shiny:GetModel(sPokemonId, tSkin.token))
	if not IsValid(vModel.Entity) then return end

	Aeris.Shiny:Apply(vModel.Entity, tSkin.token)
	Aeris.ModelView:SetupEntitySequence(vModel.Entity)
	frameModel(vModel)
	timer.Simple(0, function() frameModel(vModel) end)
	vModel.LayoutEntity = function(self, eEntity)
		eEntity:SetAngles(Angle(0, fnGetYaw(), 0))
		self:RunAnimation()
	end
end

local function createHero(vRoot, tUI, h)
	local RNDX = Argon.RNDX
	local tPokemon = Aeris.Config.Pokemons[tUI.pokemon]
	local tTypes = istable(tPokemon.type) and tPokemon.type or {tPokemon.type or "neutral"}
	local tTypeById = Aeris.PC.TypeById
	local cType = (tTypeById[tTypes[1]] or tTypeById.neutral).color

	local vHero = vRoot:Add("DPanel")
	vHero:SetSize(RY(HERO_W), h)
	vHero:SetCursor("sizewe")
	vHero.Model = Draw.CreateModelPanel(vHero, RY(HERO_MODEL_SIZE))
	vHero.Yaw = 25

	vHero.OnMousePressed = function(self, iCode)
		if iCode ~= MOUSE_LEFT then return end

		self.DragX = gui.MouseX()
		self:MouseCapture(true)
	end

	vHero.OnMouseReleased = function(self)
		self.DragX = nil
		self:MouseCapture(false)
	end

	vHero.Think = function(self)
		if not self.DragX then
			self.Yaw = self.Yaw + FrameTime() * SPIN_SPEED
			return
		end

		local iMouseX = gui.MouseX()
		self.Yaw = self.Yaw + (iMouseX - self.DragX) * DRAG_SPEED
		self.DragX = iMouseX
	end

	vHero.SetSkinEntry = function(self, tSkin)
		setupModel(self.Model, tUI.pokemon, tSkin, function() return self.Yaw end)
	end

	vHero.Paint = function(self, w, h)
		local tSkin = tUI.GetSelected()
		local cx, cy = w / 2, h / 2 - RY(20)
		local flPop = Draw.EaseOutBack(Draw.Progress(tUI.selectTime, 0.45))
		local iSize = RY(HERO_MODEL_SIZE) * (0.85 + flPop * 0.15)

		Draw.Shadow(RNDX, RY(24), 0, 0, w, h, C.shadowCard, RY(4), RY(8))
		RNDX.Draw(RY(24), 0, 0, w, h, cType)
		for i = 1, 6 do
			RNDX.DrawCircle(cx, cy, w * (1 - i * 0.13), COLOR_GLOW)
		end
		UI.DrawPokeball(RNDX, cx, cy, RY(560), COLOR_FILIGRANE)

		self.Model:SetPos(cx - iSize / 2, cy - iSize / 2)
		self.Model:SetSize(iSize, iSize)
		self.Model:PaintManual()

		draw.SimpleText(tPokemon.name, Draw.Font(40, "Bold"), RY(PAD + 8), RY(PAD), color_white)

		local x = RY(PAD + 8)
		for _, sType in ipairs(tTypes) do
			local iPillW = Draw.Pill(RNDX, (tTypeById[sType] or tTypeById.neutral).name, Draw.Font(14, "Bold"), x, RY(84),
				RY(14), RY(5), color_white, C.ink)
			x = x + iPillW + RY(8)
		end

		Draw.Pill(RNDX, tSkin.name, Draw.Font(20, "Bold"), cx, h - RY(74), RY(24), RY(8), color_white,
			Aeris.Shiny.Config.Categories[tSkin.category].color, TEXT_ALIGN_CENTER)
	end

	return vHero
end

local function createCard(vParent, tUI, sSkinId, x, y, w, h)
	local RNDX = Argon.RNDX
	local mLock = Argon:Material("aeris/rewards/lock.png")
	local vCard = vParent:Add("Aeris:Button")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)
	vCard:SetText("")
	vCard.ClickSound = "common_tab"
	vCard.Hover, vCard.Selected = 0, 0
	vCard.Model = Draw.CreateModelPanel(vCard, RY(CARD_MODEL_SIZE))
	setupModel(vCard.Model, tUI.pokemon, tUI.byId[sSkinId], function() return 25 end)

	vCard.Paint = function(self, w, h)
		local tSkin = tUI.byId[sSkinId]
		if not tSkin then return end

		local bLocked = not tSkin.owned and not tSkin.claimable
		local cCategory = Aeris.Shiny.Config.Categories[tSkin.category].color
		self.Hover = Draw.Approach(self.Hover, self:IsHovered() and 1 or 0, ANIM_SPEED)
		self.Selected = Draw.Approach(self.Selected, tUI.selected == sSkinId and 1 or 0, ANIM_SPEED)

		RNDX.Draw(RY(18), 0, 0, w, h, C.surface:Lerp(C.border, self.Hover))
		if self.Selected > 0.01 then
			RNDX.DrawOutlined(RY(18), 0, 0, w, h, ColorAlpha(cCategory, 255 * self.Selected), RY(4))
		end

		local iModel = RY(CARD_MODEL_SIZE)
		self.Model:SetColor(bLocked and COLOR_LOCKED or color_white)
		self.Model:SetPos((w - iModel) / 2, RY(12) - self.Hover * RY(3))
		self.Model:PaintManual()

		if bLocked then
			RNDX.DrawCircle(w - RY(28), RY(28), RY(32), C.muted)
			RNDX.DrawMaterial(0, w - RY(36), RY(20), RY(16), RY(16), color_white, mLock)
		end

		local sState, cState = getState(tUI, tSkin)
		draw.SimpleText(tSkin.name, Draw.Font(17, "Bold"), w / 2, h - RY(58), C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(sState, Draw.Font(14, "Bold"), w / 2, h - RY(30), cState, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	vCard.DoClick = function()
		tUI.Select(sSkinId)
	end
end

local function createSection(vPanel, tUI, sCategory, x, y, w)
	local RNDX = Argon.RNDX
	local tCategory = Aeris.Shiny.Config.Categories[sCategory]
	local tIds = {}
	for _, tSkin in ipairs(tUI.skins) do
		if tSkin.category == sCategory then tIds[#tIds + 1] = tSkin.id end
	end

	local vSection = vPanel:Add("DPanel")
	vSection:SetPos(x, y)
	vSection:SetSize(w, RY(HEAD_H + CARD_H))

	vSection.Paint = function(_, w, h)
		RNDX.DrawCircle(RY(8), RY(14), RY(14), tCategory.color)
		draw.SimpleText(tCategory.name, Draw.Font(19, "Bold"), RY(24), RY(14), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if #tIds > 0 then return end

		Draw.Dashed(0, RY(HEAD_H), w, h - RY(HEAD_H), RY(18), RY(2), C.border)

		local sFont = Draw.Font(15, "SemiBold")
		local iTextW = math.min(w - RY(40), RY(420))
		local iTextH = #UI.WrapText(tCategory.empty, sFont, iTextW) * draw.GetFontHeight(sFont) * 1.35
		UI.DrawWrapped(tCategory.empty, sFont, w / 2, RY(HEAD_H) + (h - RY(HEAD_H) - iTextH) / 2, iTextW, C.muted, nil,
			TEXT_ALIGN_CENTER)
	end

	return vSection, tIds
end

local function createEventCards(vSection, tUI, tIds)
	if #tIds == 0 then return end

	local vScroll = vSection:Add("DScrollPanel")
	vScroll:SetPos(0, RY(HEAD_H))
	vScroll:SetSize(vSection:GetWide(), RY(CARD_H))
	Aeris.SetupSmoothScroll(vScroll, vScroll:GetVBar())
	vScroll:GetVBar():SetWide(0)

	local iCardW = (vSection:GetWide() - RY(EVENT_GAP) * (EVENT_COLUMNS - 1)) / EVENT_COLUMNS
	for i, sSkinId in ipairs(tIds) do
		local iColumn, iRow = (i - 1) % EVENT_COLUMNS, math.floor((i - 1) / EVENT_COLUMNS)
		createCard(vScroll, tUI, sSkinId, iColumn * (iCardW + RY(EVENT_GAP)), iRow * RY(CARD_H + EVENT_GAP), iCardW,
			RY(CARD_H))
	end
end

local function createFooter(vPanel, tUI, y)
	local RNDX = Argon.RNDX
	local w = vPanel:GetWide()
	local vFooter = vPanel:Add("DPanel")
	vFooter:SetPos(0, y)
	vFooter:SetSize(w, RY(FOOTER_H))

	local vButton = UI.CreateButton(vFooter, {
		w = RY(BUTTON_W),
		h = RY(60),
		x = w - RY(PAD + BUTTON_W),
		y = RY(FOOTER_H - 60) / 2,
		onClick = tUI.Equip
	})

	vFooter.Think = function(self)
		local sLabel, bEnabled, sInfo = getAction(tUI, tUI.GetSelected())
		vButton.Label = sLabel
		vButton:SetEnabled(bEnabled)
		self.Info = sInfo
	end
	vFooter:Think()

	vFooter.Paint = function(self, w, h)
		local tSkin = tUI.GetSelected()
		local sFont = Draw.Font(15, "SemiBold")
		local iTextW = w - RY(PAD * 3 + BUTTON_W)
		local sState, cState = getState(tUI, tSkin)
		local sNameFont = Draw.Font(24, "Bold")

		RNDX.Draw(0, RY(PAD), 0, w - RY(PAD * 2), RY(2), C.surface)
		draw.SimpleText(tSkin.name, sNameFont, RY(PAD), RY(38), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.DrawTag(RNDX, sState, RY(PAD + 14) + Argon:GetTextWidth(tSkin.name, sNameFont), RY(23), cState)
		UI.DrawWrapped(self.Info, sFont, RY(PAD), RY(62), iTextW, C.textSoft)
	end
end

local function createPanel(vRoot, tUI, x, w, h)
	local RNDX = Argon.RNDX
	local sSubtitle = "Choisissez l'apparence de votre Pokémon"
	local vPanel = vRoot:Add("DPanel")
	vPanel:SetPos(x, 0)
	vPanel:SetSize(w, h)
	vPanel.Paint = function(_, w, h)
		Draw.Shadow(RNDX, RY(24), 0, 0, w, h, C.shadowCard, RY(4), RY(8))
		RNDX.Draw(RY(24), 0, 0, w, h, color_white)
		draw.SimpleText("Skins", Draw.Font(28, "Bold"), RY(PAD), RY(PAD), C.ink)
		draw.SimpleText(sSubtitle, Draw.Font(15, "SemiBold"), RY(PAD), RY(62), C.muted)
	end

	local iInnerW = w - RY(PAD * 2)
	local iColumnW = (iInnerW - RY(GAP) * (#MAIN_CATEGORIES - 1)) / #MAIN_CATEGORIES
	for i, sCategory in ipairs(MAIN_CATEGORIES) do
		local vSection, tIds = createSection(vPanel, tUI, sCategory, RY(PAD) + (i - 1) * (iColumnW + RY(GAP)), RY(TOP_Y),
			iColumnW)
		if tIds[1] then createCard(vSection, tUI, tIds[1], 0, RY(HEAD_H), iColumnW, RY(CARD_H)) end
	end

	local iEventY = RY(TOP_Y + HEAD_H + CARD_H + PAD)
	local vEvents, tEventIds = createSection(vPanel, tUI, "event", RY(PAD), iEventY, iInnerW)
	createEventCards(vEvents, tUI, tEventIds)
	createFooter(vPanel, tUI, h - RY(FOOTER_H))
end

function Aeris.Shiny:OpenInterface(sPokemonId, fnContinue)
	if not Argon.RNDX or not Aeris.Config.Pokemons[sPokemonId] then return end
	if IsValid(self.vFrame) then self.vFrame:Remove() end

	UI, Draw = Aeris.Shop.UI, Aeris.Inventory.Draw
	C = UI.Colors

	local tUI = {pokemon = sPokemonId, fnContinue = fnContinue, selectTime = RealTime()}
	local vFrame, vContent = Aeris:CreateFullFrame()
	self.vFrame = vFrame

	function vFrame.Refresh()
		tUI.skins = self:GetVisibleSkins(sPokemonId)
		tUI.byId = {}
		for _, tSkin in ipairs(tUI.skins) do
			tUI.byId[tSkin.id] = tSkin
		end

		local sEquipped = self:GetEquipped(self.Data, sPokemonId).id
		tUI.equipped = tUI.byId[sEquipped] and sEquipped or "normal"
	end
	vFrame.Refresh()
	tUI.selected = tUI.equipped

	function tUI.GetSelected()
		return tUI.byId[tUI.selected] or tUI.byId.normal
	end

	function tUI.Equip()
		net.Start("Aeris.Shiny:SetChoice")
		net.WriteString(sPokemonId)
		net.WriteString(tUI.selected)
		net.SendToServer()
		Aeris:PlaySound("common_decide_poke", 0.5)

		if not fnContinue then return end

		fnContinue()
		vFrame:Remove()
	end

	local x, y, w, h = UI.ContentRect()
	local vRoot = vContent:Add("DPanel")
	vRoot:SetPos(x, y)
	vRoot:SetSize(w, h)
	vRoot:SetPaintBackground(false)

	local vHero = createHero(vRoot, tUI, h)
	vHero:SetSkinEntry(tUI.GetSelected())

	function tUI.Select(sSkinId)
		if tUI.selected == sSkinId then return end

		tUI.selected = sSkinId
		tUI.selectTime = RealTime()
		vHero:SetSkinEntry(tUI.GetSelected())
	end

	createPanel(vRoot, tUI, RY(HERO_W + GAP), w - RY(HERO_W + GAP), h)
	UI.CreateBackButton(vContent, x, RY(52), function() vFrame:Remove() end, "Retour")
end

