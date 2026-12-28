-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/client/cl_furniture_panel.lua
local FURN = Aeris.Houses.Furniture
local CFG = FURN.Config

local PANEL_W, PANEL_H = 1000, 680
local PANEL_WORLD_W = 40
local UNIT = PANEL_WORLD_W / PANEL_W
local PANEL_HEIGHT = 62
local PANEL_SLIDE = 64
local PANEL_SEARCH = 800
local PANEL_FALLBACK = 60
local PANEL_GAP = 0.6
local FLAT_PROBE = 6
local FLAT_TOLERANCE = 3
local WALL_MAX_NZ = 0.2
local SIDE_OFFSETS = {-90, 90, 0, 180}
local HALF_TURN = 180
local DRAW_DISTANCE = 520
local FADE_DISTANCE = 420
local USE_DISTANCE = CFG.PanelUseDistance

local MARGIN = 50
local TAB_Y, TAB_H, TAB_W = 135, 56, 240
local CONTENT_Y = 210
local ROWS_PER_PAGE = 6
local ROW_H, ROW_STEP = 52, 58
local CATEGORY_W, CATEGORY_H, CATEGORY_STEP = 200, 46, 53
local LIST_X, LIST_W = 270, 400
local PREVIEW_X, PREVIEW_W, PREVIEW_H = 690, 260, 220
local ACTION_Y, ACTION_H = 516, 66
local PAGER_Y, PAGER_H, PAGER_BUTTON_W = 562, 40, 60
local FOOTER_Y = 620
local CONFIRM_DELAY = 3

local HOLO_X, HOLO_Y = PREVIEW_X + PREVIEW_W / 2, CONTENT_Y + PREVIEW_H / 2
local HOLO_RADIUS = 4.2
local HOLO_DEPTH = 5
local HOLO_SPIN = 40
local HOLO_AMBIENT = 0.5

local TAB_CATALOGUE, TAB_STORAGE = 1, 2

local COLOR_FRAME = Color(33, 114, 241)
local COLOR_INNER = Color(231, 234, 249)
local COLOR_TEXT = Color(15, 42, 78)
local COLOR_MUTED = Color(15, 42, 78, 150)
local COLOR_CARD = Color(252, 254, 251)
local COLOR_CARD_HOVER = Color(238, 243, 255)
local COLOR_OUTLINE = Color(0, 0, 0, 60)
local COLOR_PRIMARY = Color(24, 87, 213)
local COLOR_VIP = Color(214, 150, 30)
local COLOR_DISABLED = Color(170, 178, 195)
local COLOR_CURSOR = Color(0, 0, 0, 200)

local STYLE_PRIMARY = {fill = COLOR_PRIMARY, hover = Color(50, 115, 240), text = color_white}
local STYLE_SUCCESS = {fill = Color(52, 160, 90), hover = Color(70, 185, 110), text = color_white}
local STYLE_DANGER = {fill = Color(214, 69, 80), hover = Color(235, 95, 105), text = color_white}
local STYLE_GHOST = {fill = COLOR_CARD, hover = COLOR_CARD_HOVER, text = COLOR_TEXT}

local tUi = {tab = TAB_CATALOGUE, category = 1, page = 1, storagePage = 1}
local bClicked = false
local bWasPressing = false
local iLastFrame = 0
local eHolo
local tHoloBounds

local function Text(sText, iSize, sWeight, x, y, cColor, iAlignX)
	draw.SimpleText(sText, Aeris:Font(iSize, sWeight), RY(x), RY(y), cColor, iAlignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function Button(ctx, sText, x, y, w, h, tStyle, bEnabled)
	local iX, iY, iW, iH = RY(x), RY(y), RY(w), RY(h)
	local bHover = bEnabled ~= false and ctx.near and ctx.imgui.IsHovering(iX, iY, iW, iH)
	local cFill = bEnabled == false and COLOR_DISABLED or (bHover and tStyle.hover or tStyle.fill)
	local cText = bEnabled == false and color_white or tStyle.text

	ctx.RNDX.Draw(RY(16), iX, iY, iW, iH, cFill)
	draw.SimpleText(sText, Aeris:Font(math.floor(math.min(h * 0.45, 28)), "Bold"), iX + iW / 2, iY + iH / 2, cText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if not bHover or not bClicked then return false end

	Aeris:PlaySound("pc/click", 2)

	return true
end

local function Send(sMessage, sItemId)
	net.Start(sMessage)
	if sItemId then
		net.WriteString(sItemId)
	end
	net.SendToServer()
end

local function IsConfirming(sKey)
	return tUi.confirmKey == sKey and (tUi.confirmUntil or 0) > CurTime()
end

local function AskConfirm(sKey)
	if IsConfirming(sKey) then
		tUi.confirmKey = nil
		return true
	end

	tUi.confirmKey = sKey
	tUi.confirmUntil = CurTime() + CONFIRM_DELAY

	return false
end

local function GetMoney()
	return LocalPlayer():getDarkRPVar("money") or 0
end

local function CanPlaceMore()
	return FURN.PlacedCount < CFG.MaxPlaced
end

local function IsFlat(vCenter, vNormal, vAlong)
	local vHalfW = vAlong * (PANEL_WORLD_W / 2)
	local vHalfH = Vector(0, 0, PANEL_H * UNIT / 2)
	local tProbes = {vCenter, vCenter + vHalfW + vHalfH, vCenter + vHalfW - vHalfH, vCenter - vHalfW + vHalfH,
		vCenter - vHalfW - vHalfH}

	for _, vPoint in ipairs(tProbes) do
		local tr = util.TraceLine({
			start = vPoint + vNormal * FLAT_PROBE,
			endpos = vPoint - vNormal * FLAT_PROBE,
			mask = MASK_SOLID_BRUSHONLY
		})
		if not tr.Hit or tr.StartSolid or math.abs(tr.Fraction - 0.5) * FLAT_PROBE * 2 > FLAT_TOLERANCE then
			return false
		end
	end

	return true
end

local function FindWallSpot(tRoom, vBase, flOffset)
	local vDir = Angle(0, tRoom.yaw + flOffset, 0):Forward()
	local tr = util.TraceLine({start = vBase, endpos = vBase + vDir * PANEL_SEARCH, mask = MASK_SOLID_BRUSHONLY})
	if not tr.Hit or math.abs(tr.HitNormal.z) > WALL_MAX_NZ then return end

	local vNormal = Vector(tr.HitNormal.x, tr.HitNormal.y, 0):GetNormalized()
	local flYaw = vNormal:Angle().y
	if not IsFlat(tr.HitPos, vNormal, Angle(0, flYaw + 90, 0):Forward()) then return end

	return tr.HitPos + vNormal * PANEL_GAP, flYaw
end

local function FindPanelSpot(sHouse, tRoom)
	local tHouse = Aeris.Houses.ById[sHouse]
	local tOverride = tHouse and tHouse.furniturePanel
	if tOverride then return tOverride.pos, tOverride.yaw end

	local vBase = tRoom.origin + tRoom.angle:Forward() * PANEL_SLIDE + Vector(0, 0, PANEL_HEIGHT)
	for _, flOffset in ipairs(SIDE_OFFSETS) do
		local vCenter, flYaw = FindWallSpot(tRoom, vBase, flOffset)
		if vCenter then return vCenter, flYaw end
	end

	local vFallback = tRoom.origin + tRoom.angle:Forward() * PANEL_FALLBACK + Vector(0, 0, PANEL_HEIGHT)

	return vFallback, tRoom.yaw + HALF_TURN
end

local function GetPanel(sHouse, tRoom)
	if tRoom.panel then return tRoom.panel end

	local vCenter, flYaw = FindPanelSpot(sHouse, tRoom)
	local aPanel = Angle(0, flYaw + 90, 90)
	local vOrigin = vCenter - aPanel:Forward() * (PANEL_WORLD_W / 2) - aPanel:Right() * (PANEL_H * UNIT / 2)

	tRoom.panel = {
		center = vCenter,
		yaw = flYaw,
		angle = aPanel,
		origin = vOrigin,
		normal = aPanel:Up()
	}

	return tRoom.panel
end

local function PanelToWorld(tPanel, x, y)
	return tPanel.origin + tPanel.angle:Forward() * (x * UNIT) + tPanel.angle:Right() * (y * UNIT)
end

local function DrawFrame(ctx)
	local RNDX = ctx.RNDX
	local iW, iH = RY(PANEL_W), RY(PANEL_H)
	local iPad = RY(16)

	RNDX.Draw(RY(40), 0, 0, iW, iH, COLOR_FRAME)
	RNDX.Draw(RY(30), iPad, iPad, iW - iPad * 2, iH - iPad * 2, COLOR_INNER)

	Text("Aménagement", 48, "Bold", MARGIN, 42, COLOR_TEXT)

	local sCount = string.format("%d / %d meubles", FURN.PlacedCount, CFG.MaxPlaced)
	local sFont = Aeris:Font(26, "Bold")
	surface.SetFont(sFont)

	local iPillW, iPillH = surface.GetTextSize(sCount) + RY(40), RY(48)
	local iPillX = iW - RY(MARGIN) - iPillW
	local cPill = CanPlaceMore() and COLOR_PRIMARY or STYLE_DANGER.fill
	RNDX.Draw(iPillH, iPillX, RY(44), iPillW, iPillH, cPill)
	draw.SimpleText(sCount, sFont, iPillX + iPillW / 2, RY(44) + iPillH / 2, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	RNDX.Draw(0, RY(MARGIN), RY(115), iW - RY(MARGIN) * 2, RY(3), COLOR_OUTLINE)
end

local function DrawTabs(ctx)
	local bCatalogue = tUi.tab == TAB_CATALOGUE
	if Button(ctx, "CATALOGUE", MARGIN, TAB_Y, TAB_W, TAB_H, bCatalogue and STYLE_PRIMARY or STYLE_GHOST) then
		tUi.tab = TAB_CATALOGUE
	end

	local sStorage = "ENTREPÔT · " .. FURN.StoredTotal
	if Button(ctx, sStorage, MARGIN + TAB_W + 15, TAB_Y, TAB_W, TAB_H, bCatalogue and STYLE_GHOST or STYLE_PRIMARY) then
		tUi.tab = TAB_STORAGE
	end

	Text("Solde : " .. DarkRP.formatMoney(GetMoney()), 28, "SemiBold", PANEL_W - MARGIN, TAB_Y + 12, COLOR_TEXT,
		TEXT_ALIGN_RIGHT)
end

local function DrawPager(ctx, iPage, iCount, x, w)
	local iPages = math.max(1, math.ceil(iCount / ROWS_PER_PAGE))
	iPage = math.Clamp(iPage, 1, iPages)
	if iPages <= 1 then return iPage end

	local bPrev = Button(ctx, "<", x, PAGER_Y, PAGER_BUTTON_W, PAGER_H, STYLE_GHOST, iPage > 1)
	local bNext = Button(ctx, ">", x + w - PAGER_BUTTON_W, PAGER_Y, PAGER_BUTTON_W, PAGER_H, STYLE_GHOST, iPage < iPages)
	Text(string.format("%d / %d", iPage, iPages), 24, "SemiBold", x + w / 2, PAGER_Y + 7, COLOR_MUTED, TEXT_ALIGN_CENTER)

	return math.Clamp(iPage + (bNext and 1 or 0) - (bPrev and 1 or 0), 1, iPages)
end

local function DrawCategories(ctx)
	for i, tCategory in ipairs(CFG.Categories) do
		local y = CONTENT_Y + (i - 1) * CATEGORY_STEP
		local tStyle = tUi.category == i and STYLE_PRIMARY or STYLE_GHOST
		if Button(ctx, tCategory.name, MARGIN, y, CATEGORY_W, CATEGORY_H, tStyle) then
			tUi.category = i
			tUi.page = 1
			tUi.selected = nil
		end
	end
end

local function DrawItemRow(ctx, tItem, y)
	local RNDX = ctx.RNDX
	local iX, iY, iW, iH = RY(LIST_X), RY(y), RY(LIST_W), RY(ROW_H)
	local bHover = ctx.near and ctx.imgui.IsHovering(iX, iY, iW, iH)

	RNDX.Draw(RY(14), iX, iY, iW, iH, bHover and COLOR_CARD_HOVER or COLOR_CARD)
	if tUi.selected == tItem then
		RNDX.DrawOutlined(RY(14), iX, iY, iW, iH, COLOR_PRIMARY, RY(3))
	end

	Text(tItem.name, 24, "SemiBold", LIST_X + 18, y + 13, COLOR_TEXT)

	local iStock = FURN.Storage[tItem.id]
	local sPrice = DarkRP.formatMoney(tItem.price) .. (iStock and "  ·  x" .. iStock or "")
	local sLabel = FURN.CanBuy(LocalPlayer(), tItem) and sPrice or "VIP  ·  " .. sPrice
	local cPrice = tItem.free and COLOR_PRIMARY or COLOR_VIP
	Text(sLabel, 22, "Bold", LIST_X + LIST_W - 18, y + 15, cPrice, TEXT_ALIGN_RIGHT)

	if not bHover or not bClicked then return end

	tUi.selected = tItem
	Aeris:PlaySound("pc/click", 2)
end

local function DrawPreview(ctx, tItem)
	ctx.RNDX.Draw(RY(18), RY(PREVIEW_X), RY(CONTENT_Y), RY(PREVIEW_W), RY(PREVIEW_H), COLOR_CARD)
	if not tItem then return end

	local iCenter = PREVIEW_X + PREVIEW_W / 2
	local iStock = FURN.Storage[tItem.id] or 0
	Text(tItem.name, 26, "Bold", iCenter, CONTENT_Y + PREVIEW_H + 12, COLOR_TEXT, TEXT_ALIGN_CENTER)
	Text(string.format("%s · En stock : %d", DarkRP.formatMoney(tItem.price), iStock), 22, "Medium", iCenter,
		CONTENT_Y + PREVIEW_H + 50, COLOR_MUTED, TEXT_ALIGN_CENTER)

	local iHalf = (PREVIEW_W - 10) / 2
	local bAllowed = FURN.CanBuy(LocalPlayer(), tItem)
	local bCanBuy = bAllowed and GetMoney() >= tItem.price
	local sBuy = bAllowed and "ACHETER" or "VIP"
	if Button(ctx, sBuy, PREVIEW_X, ACTION_Y, iHalf, ACTION_H, STYLE_PRIMARY, bCanBuy) then
		Send("Aeris:Houses:Furniture:Buy", tItem.id)
	end

	local bCanPlace = iStock > 0 and CanPlaceMore()
	if Button(ctx, "PLACER", PREVIEW_X + iHalf + 10, ACTION_Y, iHalf, ACTION_H, STYLE_SUCCESS, bCanPlace) then
		FURN.StartPlacing(tItem.id)
	end
end

local function DrawCatalogue(ctx)
	local tCategory = CFG.Categories[tUi.category]
	local tItems = FURN.ByCategory[tCategory.id] or {}
	if not tUi.selected or tUi.selected.category ~= tCategory.id then
		tUi.selected = tItems[1]
	end

	DrawCategories(ctx)
	tUi.page = DrawPager(ctx, tUi.page, #tItems, LIST_X, LIST_W)

	local iFirst = (tUi.page - 1) * ROWS_PER_PAGE
	for iRow = 1, ROWS_PER_PAGE do
		local tItem = tItems[iFirst + iRow]
		if not tItem then break end

		DrawItemRow(ctx, tItem, CONTENT_Y + (iRow - 1) * ROW_STEP)
	end

	DrawPreview(ctx, tUi.selected)
end

local function DrawStorageRow(ctx, tEntry, y)
	local tItem = tEntry.item
	local w = PANEL_W - MARGIN * 2
	ctx.RNDX.Draw(RY(14), RY(MARGIN), RY(y), RY(w), RY(ROW_H), COLOR_CARD)

	Text(tItem.name, 26, "SemiBold", MARGIN + 20, y + 11, COLOR_TEXT)
	Text("x" .. tEntry.count, 26, "Bold", MARGIN + 380, y + 11, COLOR_PRIMARY)

	if Button(ctx, "PLACER", MARGIN + w - 450, y, 200, ROW_H, STYLE_SUCCESS, CanPlaceMore()) then
		FURN.StartPlacing(tItem.id)
	end

	local sConfirmKey = "sell:" .. tItem.id
	local iRefund = math.floor(tItem.price * CFG.SellRate)
	local sSell = IsConfirming(sConfirmKey) and "CONFIRMER ?" or "VENDRE · +" .. DarkRP.formatMoney(iRefund)
	if Button(ctx, sSell, MARGIN + w - 240, y, 240, ROW_H, STYLE_DANGER) and AskConfirm(sConfirmKey) then
		Send("Aeris:Houses:Furniture:Sell", tItem.id)
	end
end

local function DrawStorage(ctx)
	local tList = FURN.StorageList
	if #tList == 0 then
		Text("Votre entrepôt est vide.", 30, "Bold", PANEL_W / 2, 330, COLOR_MUTED, TEXT_ALIGN_CENTER)
		Text("Achetez des meubles dans le catalogue.", 24, "Medium", PANEL_W / 2, 372, COLOR_MUTED, TEXT_ALIGN_CENTER)
	end

	tUi.storagePage = DrawPager(ctx, tUi.storagePage, #tList, MARGIN, LIST_W)

	local iFirst = (tUi.storagePage - 1) * ROWS_PER_PAGE
	for iRow = 1, ROWS_PER_PAGE do
		local tEntry = tList[iFirst + iRow]
		if not tEntry then break end

		DrawStorageRow(ctx, tEntry, CONTENT_Y + (iRow - 1) * ROW_STEP)
	end

	local sLabel = IsConfirming("stashAll") and "CONFIRMER ?" or "TOUT RANGER"
	local iW = 300
	local bEnabled = FURN.PlacedCount > 0
	if Button(ctx, sLabel, PANEL_W - MARGIN - iW, PAGER_Y, iW, PAGER_H, STYLE_DANGER, bEnabled)
		and AskConfirm("stashAll") then
		Send("Aeris:Houses:Furniture:StashAll")
	end
end

local function DrawCursor(ctx)
	if not ctx.near or not ctx.imgui.IsHovering(0, 0, RY(PANEL_W), RY(PANEL_H)) then return end

	local mx, my = ctx.imgui.CursorPos()
	ctx.RNDX.DrawCircle(mx, my, RY(ctx.imgui.IsPressing() and 22 or 18), COLOR_CURSOR)
end

local function SetHoloModel(sModel)
	if not IsValid(eHolo) then
		eHolo = ClientsideModel(sModel, RENDERGROUP_OPAQUE)
		if not IsValid(eHolo) then return false end

		eHolo:SetNoDraw(true)
	elseif eHolo:GetModel() ~= sModel then
		eHolo:SetModelScale(1, 0)
		eHolo:SetModel(sModel)
	else
		return true
	end

	local vMins, vMaxs = eHolo:GetModelBounds()
	tHoloBounds = {center = (vMins + vMaxs) / 2, radius = (vMaxs - vMins):Length() / 2}

	return true
end

local function DrawHologram(tPanel, tItem)
	if not tItem or not SetHoloModel(tItem.model) or tHoloBounds.radius <= 0 then return end

	local flScale = HOLO_RADIUS / tHoloBounds.radius
	local aAng = Angle(0, tPanel.yaw + RealTime() * HOLO_SPIN, 0)
	local vCenter = tHoloBounds.center * flScale
	vCenter:Rotate(aAng)

	local vTarget = PanelToWorld(tPanel, HOLO_X, HOLO_Y) + tPanel.normal * HOLO_DEPTH
	eHolo:SetSkin(tItem.skin or 0)
	eHolo:SetModelScale(flScale, 0)
	eHolo:SetPos(vTarget - vCenter)
	eHolo:SetAngles(aAng)
	eHolo:SetupBones()

	render.SuppressEngineLighting(true)
	render.ResetModelLighting(HOLO_AMBIENT, HOLO_AMBIENT, HOLO_AMBIENT)
	render.SetModelLighting(BOX_TOP, 1, 1, 1)
	render.SetModelLighting(BOX_FRONT, 0.9, 0.9, 0.9)
	eHolo:DrawModel()
	render.SuppressEngineLighting(false)
end

local function DrawPanel(ctx, tPanel)
	local flScale = PANEL_WORLD_W / RY(PANEL_W)
	if not ctx.imgui.Start3D2D(tPanel.origin, tPanel.angle, flScale, DRAW_DISTANCE, FADE_DISTANCE) then return end

	ctx.near = EyePos():DistToSqr(tPanel.center) <= USE_DISTANCE * USE_DISTANCE and not FURN.IsPlacing()

	DrawFrame(ctx)
	DrawTabs(ctx)

	if tUi.tab == TAB_CATALOGUE then
		DrawCatalogue(ctx)
	else
		DrawStorage(ctx)
	end

	Text("Pour déplacer un meuble posé, visez-le et appuyez sur " .. FURN.GetMoveKey(), 22, "Medium", PANEL_W / 2,
		FOOTER_Y, COLOR_MUTED, TEXT_ALIGN_CENTER)
	DrawCursor(ctx)

	ctx.imgui.End3D2D()

	if tUi.tab == TAB_CATALOGUE then
		DrawHologram(tPanel, tUi.selected)
	end
end

local function UpdateClick(imgui)
	local iFrame = FrameNumber()
	if iFrame == iLastFrame then return end

	iLastFrame = iFrame
	local bPressing = imgui.IsPressing() == true
	bClicked = bPressing and not bWasPressing
	bWasPressing = bPressing
end

hook.Add("PostDrawTranslucentRenderables", "Aeris:Houses:FurniturePanel", function(bDepth, bSkybox)
	if bDepth or bSkybox or render.GetRenderTarget() ~= nil then return end

	local imgui = Aeris.PC and Aeris.PC.IMGUI
	local RNDX = Argon and Argon.RNDX
	if not imgui or not RNDX then return end

	local sHouse = FURN.GetOwnedHouse()
	local tRoom = sHouse and FURN.Rooms[sHouse]
	if not tRoom then return end

	local tPanel = GetPanel(sHouse, tRoom)
	if EyePos():DistToSqr(tPanel.center) > DRAW_DISTANCE * DRAW_DISTANCE then return end

	UpdateClick(imgui)
	DrawPanel({imgui = imgui, RNDX = RNDX}, tPanel)
end)

