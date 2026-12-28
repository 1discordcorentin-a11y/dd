-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/client/cl_main.lua
local CFG = Aeris.Houses.Config
local ROLE = Aeris.Houses.Role
local SECONDS_PER_DAY = 86400
local SECONDS_PER_HOUR = 3600

local PANEL_W, PANEL_H = 1000, 600
local PANEL_WORLD_W = 44
local PANEL_HEIGHT = 72
local PANEL_FORWARD = 22
local DRAW_DISTANCE = 700
local FADE_DISTANCE = 550
local MARGIN = 60
local COLUMN_GAP = 40
local ROW_STEP = 70
local MAX_INVITE_ROWS = 4
local SELL_BUTTON_W = 210
local SELL_CONFIRM_DELAY = 3

local COLOR_FRAME = Color(33, 114, 241)
local COLOR_INNER = Color(231, 234, 249)
local COLOR_TEXT = Color(15, 42, 78)
local COLOR_MUTED = Color(15, 42, 78, 150)
local COLOR_CARD = Color(252, 254, 251)
local COLOR_OUTLINE = Color(0, 0, 0, 60)
local COLOR_PRIMARY = Color(24, 87, 213)
local COLOR_PRIMARY_HOVER = Color(50, 115, 240)
local COLOR_DANGER = Color(214, 69, 80)
local COLOR_DANGER_HOVER = Color(235, 95, 105)
local COLOR_DISABLED = Color(170, 178, 195)
local COLOR_CURSOR = Color(0, 0, 0, 200)

local STATUS = {
	free = {text = "À LOUER", color = Color(60, 170, 95)},
	rented = {text = "LOUÉE", color = Color(230, 150, 40)},
	[ROLE.OWNER] = {text = "CHEZ VOUS", color = COLOR_PRIMARY},
	[ROLE.ROOMMATE] = {text = "COLOCATION", color = Color(140, 90, 210)}
}

local HOME_ICON = "aeris/minimap/blips/home.png"
local HOUSE_ICONS = {
	free = "aeris/minimap/blips/maison_libre.png",
	rented = "aeris/minimap/blips/maison_occupe.png"
}
local APARTMENT_ICONS = {
	free = "aeris/minimap/blips/appartement_libre.png",
	rented = "aeris/minimap/blips/appartement_occupe.png"
}

Aeris.Houses.State = Aeris.Houses.State or {}

local tUi = {}
local bClicked = false
local bWasPressing = false
local iLastFrame = 0

for _, tHouse in ipairs(CFG.Houses) do
	local aFacing = Angle(0, tHouse.yaw, 0)
	tHouse.panelCenter = tHouse.entry + aFacing:Forward() * PANEL_FORWARD + Vector(0, 0, PANEL_HEIGHT)
	tHouse.panelAngle = Angle(0, tHouse.yaw + 90, 90)
	tHouse.blip = {pos = tHouse.entry}
end

local function FormatRemaining(iSeconds)
	local iDays = math.floor(iSeconds / SECONDS_PER_DAY)
	local iHours = math.floor(iSeconds % SECONDS_PER_DAY / SECONDS_PER_HOUR)

	return string.format("%dj %02dh", iDays, iHours)
end

local function FormatDays(iDays)
	return iDays .. (iDays > 1 and " jours" or " jour")
end

local function Send(sMessage, sId, fnWrite)
	net.Start(sMessage)
	net.WriteString(sId)
	if fnWrite then fnWrite() end
	net.SendToServer()
end

local function GetUi(sId)
	tUi[sId] = tUi[sId] or {days = 1, inviting = false}

	return tUi[sId]
end

local function Text(sText, iSize, sWeight, x, y, cColor, iAlignX)
	draw.SimpleText(sText, Aeris:Font(iSize, sWeight), RY(x), RY(y), cColor, iAlignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function Button(ctx, sText, x, y, w, h, cColor, cHover, bEnabled)
	local RNDX = ctx.RNDX
	local iX, iY, iW, iH = RY(x), RY(y), RY(w), RY(h)
	local bHover = bEnabled ~= false and ctx.near and ctx.imgui.IsHovering(iX, iY, iW, iH)
	local cFill = bEnabled == false and COLOR_DISABLED or (bHover and cHover or cColor)

	RNDX.Draw(RY(18), iX, iY, iW, iH, cFill)
	draw.SimpleText(sText, Aeris:Font(math.floor(math.min(h * 0.45, 34)), "Bold"), iX + iW / 2, iY + iH / 2, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if not bHover or not bClicked then return false end

	Aeris:PlaySound("pc/click", 2)

	return true
end

local function Stepper(ctx, iValue, iMax, x, y, w, h)
	local RNDX = ctx.RNDX
	RNDX.Draw(RY(18), RY(x), RY(y), RY(w), RY(h), COLOR_CARD)
	RNDX.DrawOutlined(RY(18), RY(x), RY(y), RY(w), RY(h), COLOR_OUTLINE, RY(3))
	draw.SimpleText(FormatDays(iValue), Aeris:Font(32, "Bold"), RY(x + w / 2), RY(y + h / 2), COLOR_TEXT,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bMinus = Button(ctx, "-", x, y, h, h, COLOR_PRIMARY, COLOR_PRIMARY_HOVER, iValue > 1)
	local bPlus = Button(ctx, "+", x + w - h, y, h, h, COLOR_PRIMARY, COLOR_PRIMARY_HOVER, iValue < iMax)
	local iStep = (bPlus and 1 or 0) - (bMinus and 1 or 0)

	return math.Clamp(iValue + iStep, 1, math.max(iMax, 1))
end

local function DrawFrame(ctx, tHouse, tStatus)
	local RNDX = ctx.RNDX
	local iW, iH = RY(PANEL_W), RY(PANEL_H)
	local iPad = RY(16)

	RNDX.Draw(RY(40), 0, 0, iW, iH, COLOR_FRAME)
	RNDX.Draw(RY(30), iPad, iPad, iW - iPad * 2, iH - iPad * 2, COLOR_INNER)

	Text(tHouse.name, 50, "Bold", MARGIN, 45, COLOR_TEXT)

	local sFont = Aeris:Font(26, "Bold")
	surface.SetFont(sFont)
	local iTextW = surface.GetTextSize(tStatus.text)
	local iPillW, iPillH = iTextW + RY(40), RY(48)
	local iPillX = iW - RY(MARGIN) - iPillW
	RNDX.Draw(iPillH, iPillX, RY(48), iPillW, iPillH, tStatus.color)
	draw.SimpleText(tStatus.text, sFont, iPillX + iPillW / 2, RY(48) + iPillH / 2, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	RNDX.Draw(0, RY(MARGIN), RY(125), iW - RY(MARGIN) * 2, RY(3), COLOR_OUTLINE)
end

local function DrawFree(ctx, tHouse)
	local tState = GetUi(tHouse.id)
	local iCenter = PANEL_W / 2

	Text("Loyer", 26, "Medium", iCenter, 160, COLOR_MUTED, TEXT_ALIGN_CENTER)
	Text(DarkRP.formatMoney(tHouse.pricePerDay) .. " / jour", 44, "Bold", iCenter, 192, COLOR_TEXT, TEXT_ALIGN_CENTER)

	tState.days = Stepper(ctx, tState.days, CFG.MaxDaysPerPurchase, iCenter - 200, 270, 400, 70)

	local sTotal = "Total : " .. DarkRP.formatMoney(tHouse.pricePerDay * tState.days)
	Text(sTotal, 30, "SemiBold", iCenter, 365, COLOR_TEXT, TEXT_ALIGN_CENTER)

	if Button(ctx, "LOUER", MARGIN, 440, PANEL_W - MARGIN * 2, 100, COLOR_PRIMARY, COLOR_PRIMARY_HOVER) then
		Send("Aeris:Houses:Rent", tHouse.id, function() net.WriteUInt(tState.days, 8) end)
		tState.days = 1
	end
end

local function DrawOccupied(ctx, tHouse, tRent)
	local iCenter = PANEL_W / 2
	local iRemaining = math.max(0, tRent.expiresAt - CurTime())

	Text("Louée par", 28, "Medium", iCenter, 190, COLOR_MUTED, TEXT_ALIGN_CENTER)
	Text(tRent.ownerName, 54, "Bold", iCenter, 230, COLOR_TEXT, TEXT_ALIGN_CENTER)
	Text("Libre dans " .. FormatRemaining(iRemaining), 30, "SemiBold", iCenter, 330, COLOR_MUTED, TEXT_ALIGN_CENTER)

	if tRent.role ~= ROLE.ROOMMATE then return end

	if Button(ctx, "ENTRER", MARGIN, 440, PANEL_W - MARGIN * 2, 100, COLOR_PRIMARY, COLOR_PRIMARY_HOVER) then
		Send("Aeris:Houses:Enter", tHouse.id)
	end
end

local function GetSellRefund(tHouse, tRent)
	local iFullDays = math.floor(math.max(0, tRent.expiresAt - CurTime()) / SECONDS_PER_DAY)

	return math.floor(iFullDays * tHouse.pricePerDay * CFG.SellRefundRate)
end

local function DrawSellButton(ctx, tHouse, tRent, x, w)
	local tState = GetUi(tHouse.id)
	local bConfirming = (tState.sellConfirmUntil or 0) > CurTime()
	local sLabel = bConfirming and "OK · +" .. DarkRP.formatMoney(GetSellRefund(tHouse, tRent)) or "VENDRE"

	if not Button(ctx, sLabel, x, 160, w, 64, COLOR_DANGER, COLOR_DANGER_HOVER) then return end

	if bConfirming then
		Send("Aeris:Houses:Sell", tHouse.id)
		tState.sellConfirmUntil = nil
		return
	end

	tState.sellConfirmUntil = CurTime() + SELL_CONFIRM_DELAY
end

local function GetMaxExtend(tRent)
	local iRemaining = math.max(0, tRent.expiresAt - CurTime())
	local iRoom = math.floor((CFG.MaxRemainingDays * SECONDS_PER_DAY - iRemaining) / SECONDS_PER_DAY)

	return math.Clamp(iRoom, 0, CFG.MaxDaysPerPurchase)
end

local function DrawOwnerLeft(ctx, tHouse, tRent, iColW)
	local tState = GetUi(tHouse.id)
	local iRemaining = math.max(0, tRent.expiresAt - CurTime())

	Text("Temps restant", 26, "Medium", MARGIN, 150, COLOR_MUTED)
	Text(FormatRemaining(iRemaining), 50, "Bold", MARGIN, 180, COLOR_TEXT)
	DrawSellButton(ctx, tHouse, tRent, MARGIN + iColW - SELL_BUTTON_W, SELL_BUTTON_W)

	if Button(ctx, "ENTRER", MARGIN, 260, iColW, 90, COLOR_PRIMARY, COLOR_PRIMARY_HOVER) then
		Send("Aeris:Houses:Enter", tHouse.id)
	end

	local iMax = GetMaxExtend(tRent)
	if iMax < 1 then
		Text("Durée maximale atteinte", 26, "SemiBold", MARGIN + iColW / 2, 420, COLOR_MUTED, TEXT_ALIGN_CENTER)
		return
	end

	tState.days = Stepper(ctx, tState.days, iMax, MARGIN, 380, iColW, 64)

	local sLabel = "PROLONGER · " .. DarkRP.formatMoney(tHouse.pricePerDay * tState.days)
	if Button(ctx, sLabel, MARGIN, 460, iColW, 80, COLOR_PRIMARY, COLOR_PRIMARY_HOVER) then
		Send("Aeris:Houses:Extend", tHouse.id, function() net.WriteUInt(tState.days, 8) end)
		tState.days = 1
	end
end

local function GetInvitable(tHouse, tRent)
	local tTaken = {}
	for _, sName in ipairs(tRent.roommates) do
		tTaken[sName] = true
	end

	local tPlayers = {}
	local pLocal = LocalPlayer()
	local flMaxSqr = CFG.RoommateInviteDistance * CFG.RoommateInviteDistance
	for _, ply in player.Iterator() do
		if ply == pLocal or tTaken[ply:Nick()] then continue end
		if ply:GetPos():DistToSqr(tHouse.entry) > flMaxSqr then continue end

		tPlayers[#tPlayers + 1] = ply
		if #tPlayers >= MAX_INVITE_ROWS then break end
	end

	return tPlayers
end

local function DrawInvite(ctx, tHouse, tRent, x, iColW)
	local tState = GetUi(tHouse.id)
	local tPlayers = GetInvitable(tHouse, tRent)

	Text("Inviter un joueur proche", 26, "Medium", x, 150, COLOR_MUTED)

	if #tPlayers == 0 then
		Text("Personne devant la maison", 26, "SemiBold", x + iColW / 2, 280, COLOR_MUTED, TEXT_ALIGN_CENTER)
	end

	for iIndex, ply in ipairs(tPlayers) do
		local iY = 190 + (iIndex - 1) * ROW_STEP
		if Button(ctx, ply:Nick(), x, iY, iColW, 60, COLOR_PRIMARY, COLOR_PRIMARY_HOVER) then
			Send("Aeris:Houses:AddRoommate", tHouse.id, function() net.WriteEntity(ply) end)
			tState.inviting = false
		end
	end

	if Button(ctx, "ANNULER", x, 460, iColW, 80, COLOR_DANGER, COLOR_DANGER_HOVER) then
		tState.inviting = false
	end
end

local function DrawRoommates(ctx, tHouse, tRent, x, iColW)
	local RNDX = ctx.RNDX
	local tState = GetUi(tHouse.id)
	local iCount = #tRent.roommates
	local iRemoveW = 150

	Text(string.format("Colocataires %d/%d", iCount, CFG.MaxRoommates), 26, "Medium", x, 150, COLOR_MUTED)

	if iCount == 0 then
		Text("Aucun colocataire", 26, "SemiBold", x + iColW / 2, 280, COLOR_MUTED, TEXT_ALIGN_CENTER)
	end

	for iIndex, sName in ipairs(tRent.roommates) do
		local iY = 190 + (iIndex - 1) * ROW_STEP
		RNDX.Draw(RY(18), RY(x), RY(iY), RY(iColW), RY(60), COLOR_CARD)
		Text(sName, 28, "SemiBold", x + 20, iY + 14, COLOR_TEXT)

		if Button(ctx, "RETIRER", x + iColW - iRemoveW, iY, iRemoveW, 60, COLOR_DANGER, COLOR_DANGER_HOVER) then
			Send("Aeris:Houses:RemoveRoommate", tHouse.id, function() net.WriteUInt(iIndex, 4) end)
		end
	end

	local bCanAdd = iCount < CFG.MaxRoommates
	if Button(ctx, "+ AJOUTER", x, 460, iColW, 80, COLOR_PRIMARY, COLOR_PRIMARY_HOVER, bCanAdd) then
		tState.inviting = true
	end
end

local function DrawOwner(ctx, tHouse, tRent)
	local iColW = (PANEL_W - MARGIN * 2 - COLUMN_GAP) / 2
	local iRightX = MARGIN + iColW + COLUMN_GAP

	DrawOwnerLeft(ctx, tHouse, tRent, iColW)

	if GetUi(tHouse.id).inviting then
		DrawInvite(ctx, tHouse, tRent, iRightX, iColW)
	else
		DrawRoommates(ctx, tHouse, tRent, iRightX, iColW)
	end
end

local function DrawCursor(ctx)
	local iW, iH = RY(PANEL_W), RY(PANEL_H)
	if not ctx.near or not ctx.imgui.IsHovering(0, 0, iW, iH) then return end

	local mx, my = ctx.imgui.CursorPos()
	ctx.RNDX.DrawCircle(mx, my, RY(ctx.imgui.IsPressing() and 22 or 18), COLOR_CURSOR)
end

local function DrawPanel(ctx, tHouse)
	local flScale = PANEL_WORLD_W / RY(PANEL_W)
	local aPanel = tHouse.panelAngle
	local vOrigin = tHouse.panelCenter
		- aPanel:Forward() * (RY(PANEL_W) / 2 * flScale)
		- aPanel:Right() * (RY(PANEL_H) / 2 * flScale)

	if not ctx.imgui.Start3D2D(vOrigin, aPanel, flScale, DRAW_DISTANCE, FADE_DISTANCE) then return end

	local tRent = Aeris.Houses.State[tHouse.id]
	ctx.near = ctx.pos:DistToSqr(tHouse.entry) <= CFG.UseDistance * CFG.UseDistance

	if not tRent then
		DrawFrame(ctx, tHouse, STATUS.free)
		DrawFree(ctx, tHouse)
	elseif tRent.role == ROLE.OWNER then
		DrawFrame(ctx, tHouse, STATUS[ROLE.OWNER])
		DrawOwner(ctx, tHouse, tRent)
	else
		DrawFrame(ctx, tHouse, STATUS[tRent.role] or STATUS.rented)
		DrawOccupied(ctx, tHouse, tRent)
	end

	if not ctx.near then
		tUi[tHouse.id] = nil
	end

	DrawCursor(ctx)

	ctx.imgui.End3D2D()
end

local function UpdateClick(imgui)
	local iFrame = FrameNumber()
	if iFrame == iLastFrame then return end

	iLastFrame = iFrame
	local bPressing = imgui.IsPressing() == true
	bClicked = bPressing and not bWasPressing
	bWasPressing = bPressing
end

hook.Add("PostDrawTranslucentRenderables", "Aeris:Houses:Panels", function(bDepth, bSkybox)
	if bDepth or bSkybox or render.GetRenderTarget() ~= nil then return end

	local imgui = Aeris.PC and Aeris.PC.IMGUI
	local RNDX = Argon and Argon.RNDX
	if not imgui or not RNDX then return end

	UpdateClick(imgui)

	local vEye = EyePos()
	local ctx = {imgui = imgui, RNDX = RNDX, pos = LocalPlayer():GetPos()}
	local flDrawSqr = DRAW_DISTANCE * DRAW_DISTANCE
	for _, tHouse in ipairs(CFG.Houses) do
		if vEye:DistToSqr(tHouse.panelCenter) > flDrawSqr then continue end

		DrawPanel(ctx, tHouse)
	end
end)

local function ReadRent()
	local tRent = {
		ownerName = net.ReadString(),
		expiresAt = CurTime() + net.ReadUInt(32),
		role = net.ReadUInt(2),
		roommates = {}
	}
	if tRent.role ~= ROLE.OWNER then return tRent end

	for i = 1, net.ReadUInt(4) do
		tRent.roommates[i] = net.ReadString()
	end

	return tRent
end

local function GetBlipIcon(tHouse, tRent, bMine)
	if bMine then return HOME_ICON end

	local tIcons = tHouse.isApartment and APARTMENT_ICONS or HOUSE_ICONS

	return tRent and tIcons.rented or tIcons.free
end

local function UpdateHouseBlips()
	local tBlips = Aeris.HUD.Config.MinimapBlips

	for _, tHouse in ipairs(CFG.Houses) do
		local tRent = Aeris.Houses.State[tHouse.id]
		local iRole = tRent and tRent.role or ROLE.NONE
		local bMine = iRole ~= ROLE.NONE
		local tBlip = tHouse.blip

		tBlip.icon = GetBlipIcon(tHouse, tRent, bMine)
		tBlip.far = iRole == ROLE.OWNER
		tBlip.range = not bMine and CFG.Blip.Range or nil
		tBlip.size = not bMine and CFG.Blip.Size or nil
		tBlip.mapSize = not bMine and CFG.Blip.MapSize or nil

		table.RemoveByValue(tBlips, tBlip)
		table.insert(tBlips, tBlip)
	end
end

net.Receive("Aeris:Houses:Sync", function()
	local tState = {}
	for i = 1, net.ReadUInt(8) do
		local tHouse = CFG.Houses[i]
		if net.ReadBool() then
			tState[tHouse.id] = ReadRent()
		end
	end

	Aeris.Houses.State = tState
	UpdateHouseBlips()
end)

hook.Add("InitPostEntity", "Aeris:Houses:RequestSync", function()
	net.Start("Aeris:Houses:RequestSync")
	net.SendToServer()
end)

