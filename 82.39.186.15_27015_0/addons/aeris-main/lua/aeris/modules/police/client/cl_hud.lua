-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_hud.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors
local CFG = Aeris.Police.Config

local UNITS_PER_METER = 40
local MARKER_MARGIN = 80
local TOAST_TIME = 9
local BADGE_TIME = 6
local WANTED_DISTANCE = 1200
local WANTED_OFFSET = Vector(0, 0, 88)
local MARKER_OFFSET = Vector(0, 0, 70)
local MAX_ALERTS = 8
local FADE_SPEED = 3
local GLASS = Color(29, 42, 76, 235)
local VISIBILITY_DELAY = 0.2

local tAlerts = {}
local tWanted = {}
local tVisible = {}
local tBadge
local flNextVisibility = 0

Aeris.Police.PublicWanted = Aeris.Police.PublicWanted or {}

Aeris.Police.On("alert", function(tData)
	for i = #tAlerts, 1, -1 do
		if tAlerts[i].caller == tData.caller then table.remove(tAlerts, i) end
	end

	local flNow = CurTime()
	table.insert(tAlerts, 1, {
		caller = tData.caller,
		kind = tData.kind,
		title = tData.title,
		text = tData.text,
		pos = Vector(tData.x, tData.y, tData.z),
		start = flNow,
		finish = flNow + CFG.Alert.Duration,
	})
	tAlerts[MAX_ALERTS + 1] = nil
	Aeris:PlaySound("notification", 1)
end)

Aeris.Police.On("wantedsync", function(tData)
	Aeris.Police.PublicWanted = tData
	tWanted = {}
	for _, tRow in ipairs(tData) do
		if tRow.steamid then tWanted[tRow.steamid .. "|" .. tRow.slot] = tRow end
	end
end)

Aeris.Police.On("badge", function(tData)
	tBadge = tData
	tBadge.finish = CurTime() + BADGE_TIME
	Aeris:PlaySound("common_open", 0.6)
end)

local function getFade(flStart, flFinish)
	return math.Clamp(math.min(CurTime() - flStart, flFinish - CurTime()) * FADE_SPEED, 0, 1)
end

local function drawToast(tAlert)
	local flFinish = tAlert.start + TOAST_TIME
	if CurTime() > flFinish then return end

	local iW, iH = RY(560), RY(tAlert.text ~= "" and 104 or 78)
	local iX, iY = ScrW() / 2 - iW / 2, RY(130)
	surface.SetAlphaMultiplier(getFade(tAlert.start, flFinish))
	UI.Box(RY(18), iX, iY, iW, iH, GLASS, tAlert.kind == "backup" and COLORS.gold or COLORS.red, RY(3))
	UI.Icon("alert", iX + RY(22), iY + RY(19), RY(40), tAlert.kind == "backup" and COLORS.gold or COLORS.red)
	draw.SimpleText(UI.Fit(tAlert.title, UI.Font(22, "Bold"), iW - RY(110)), UI.Font(22, "Bold"), iX + RY(84),
		iY + RY(39), COLORS.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(UI.Fit(tAlert.text, UI.Font(18, "Medium"), iW - RY(110)), UI.Font(18, "Medium"), iX + RY(84),
		iY + RY(74), COLORS.navyText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function drawMarker(tAlert)
	local tScreen = (tAlert.pos + MARKER_OFFSET):ToScreen()
	local iMargin = RY(MARKER_MARGIN)
	local iX = math.Clamp(tScreen.x, iMargin, ScrW() - iMargin)
	local iY = math.Clamp(tScreen.y, iMargin, ScrH() - iMargin)
	if not tScreen.visible and tScreen.y < ScrH() - iMargin then iY = ScrH() - iMargin end

	local cAlert = tAlert.kind == "backup" and COLORS.gold or COLORS.red
	local iMeters = math.Round(LocalPlayer():GetPos():Distance(tAlert.pos) / UNITS_PER_METER)
	local RNDX = Argon.RNDX
	RNDX.DrawCircle(iX, iY, RY(58), GLASS)
	RNDX.DrawCircleOutlined(iX, iY, RY(58), cAlert, RY(3))
	UI.Icon("alert", iX - RY(15), iY - RY(16), RY(30), cAlert)
	draw.SimpleText(iMeters .. " m", UI.Font(19, "Bold"), iX + RY(1), iY + RY(35), color_black, TEXT_ALIGN_CENTER)
	draw.SimpleText(iMeters .. " m", UI.Font(19, "Bold"), iX, iY + RY(34), COLORS.white, TEXT_ALIGN_CENTER)
end

local function drawAlerts()
	local vPos = LocalPlayer():GetPos()
	for i = #tAlerts, 1, -1 do
		local tAlert = tAlerts[i]
		if CurTime() > tAlert.finish or vPos:DistToSqr(tAlert.pos) < CFG.Alert.ReachDistance ^ 2 then
			table.remove(tAlerts, i)
		else
			drawMarker(tAlert)
		end
	end

	if tAlerts[1] then drawToast(tAlerts[1]) end
end

local function updateVisibleWanted()
	if flNextVisibility > CurTime() then return end

	flNextVisibility = CurTime() + VISIBILITY_DELAY
	tVisible = {}
	local pLocal = LocalPlayer()
	local vEye = pLocal:EyePos()
	for _, ply in player.Iterator() do
		if ply == pLocal or ply:IsDormant() or not ply:Alive() then continue end

		local tRow = tWanted[ply:SteamID() .. "|" .. (ply:GetCharacterSlot() or 0)]
		if not tRow or vEye:DistToSqr(ply:GetPos()) > WANTED_DISTANCE ^ 2 then continue end

		local tTrace = util.TraceLine({start = vEye, endpos = ply:EyePos(), filter = {pLocal, ply}, mask = MASK_VISIBLE})
		if not tTrace.Hit then tVisible[ply] = tRow end
	end
end

local function drawWanted()
	if next(tWanted) == nil then return end

	updateVisibleWanted()
	for ply, tRow in pairs(tVisible) do
		if not IsValid(ply) then continue end

		local tScreen = (ply:GetPos() + WANTED_OFFSET):ToScreen()
		if not tScreen.visible then continue end

		local sText = UI.Fit(tRow.reason, UI.Font(17, "SemiBold"), RY(260))
		local iW = math.max(UI.TextWidth(sText, UI.Font(17, "SemiBold")), RY(110)) + RY(70)
		local iX, iY = tScreen.x - iW / 2, math.max(RY(20), tScreen.y - RY(62))
		UI.Box(RY(14), iX, iY, iW, RY(58), GLASS, UI.DangerColors[tRow.danger].text, RY(2))
		UI.Icon("wanted", iX + RY(14), iY + RY(15), RY(28), COLORS.red)
		draw.SimpleText("RECHERCHÉ", UI.Font(19, "ExtraBold"), iX + RY(54), iY + RY(8), COLORS.white)
		draw.SimpleText(sText, UI.Font(17, "SemiBold"), iX + RY(54), iY + RY(31), COLORS.navyText)
	end
end

local function drawJail(iLeft)
	local iW, iH = RY(300), RY(66)
	local iX, iY = ScrW() / 2 - iW / 2, RY(50)
	UI.Box(iH / 2, iX, iY, iW, iH, GLASS, COLORS.gold, RY(3))
	UI.Icon("jail", iX + RY(26), iY + RY(17), RY(32), COLORS.gold)
	draw.SimpleText("En cellule", UI.Font(20, "Bold"), iX + RY(74), iY + iH / 2, COLORS.white, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	draw.SimpleText(UI.Clock(iLeft), UI.Font(25, "ExtraBold"), iX + iW - RY(28), iY + iH / 2, COLORS.gold,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawBadge()
	if CurTime() > tBadge.finish then
		tBadge = nil
		return
	end

	local flFade = getFade(tBadge.finish - BADGE_TIME, tBadge.finish)
	local iW, iH = RY(520), RY(190)
	local iX, iY = ScrW() / 2 - iW / 2, ScrH() - RY(420) + RY(40) * (1 - flFade)
	surface.SetAlphaMultiplier(flFade)
	UI.Box(RY(26), iX, iY, iW, iH, COLORS.navyDark, COLORS.gold, RY(4))
	UI.Icon("emblem", iX + RY(22), iY + RY(25), RY(140), COLORS.white)
	draw.SimpleText("POKÉPOLICE", UI.Font(19, "ExtraBold"), iX + RY(180), iY + RY(30), COLORS.gold)
	draw.SimpleText(UI.Fit(tBadge.name, UI.Font(29, "Bold"), iW - RY(210)), UI.Font(29, "Bold"), iX + RY(180),
		iY + RY(60), COLORS.white)
	draw.SimpleText(Aeris.Police.GetGradeName(tBadge.grade), UI.Font(22, "SemiBold"), iX + RY(180), iY + RY(100),
		COLORS.navyText)
	draw.SimpleText("Matricule " .. tBadge.badge, UI.Font(18, "Medium"), iX + RY(180), iY + RY(134), COLORS.navyText)
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/police/draw-hud", function()
	local ply = LocalPlayer()
	if not Argon.RNDX or not ply:Alive() then return end
	if tBadge then drawBadge() end

	local iLeft = Aeris.Police.GetJailTime(ply)
	if iLeft > 0 and ply:GetCharacterType() == "trainer" then drawJail(iLeft) end
	if not Aeris.HUD.ShouldDraw() or UI.IsOpen() or not Aeris.Police.IsOnDuty(ply) then return end

	drawWanted()
	drawAlerts()
end)

