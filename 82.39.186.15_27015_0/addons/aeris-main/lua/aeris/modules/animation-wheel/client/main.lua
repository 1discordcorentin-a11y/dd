-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/animation-wheel/client/main.lua
local AnimationWheel = Aeris.AnimationWheel
local CFG = AnimationWheel.Config
local mSlot = Material("aeris/animationwheel/slot2.png", "smooth noclamp")

local RY = function(x) return ScrH() * (x / 1080) end

local SEGMENTS = 8
local SEG_ANGLE = 360 / SEGMENTS
local START_OFFSET = -90 - SEG_ANGLE / 2
local ROT_OFFSET = SEG_ANGLE
local PIVOT_X = 0
local PIVOT_Y = 0
local HOVER_SPEED = 12
local DEFAULT_ALPHA = 0.6
local HOVER_ALPHA = 1
local MISSING_ALPHA = 0.3
local OPEN_TIME = 3
local ICON_HOVER_GROW = 0.2
local INDEX_BITS = 8
local FAVORITES_THEME = 1
local EMOTIONS_THEME = 2

local LABEL_SIZES = {24, 21, 18, 16}
local STAR_POINTS = 10
local STAR_INNER_RATIO = 0.45

local SLOT_SIZE, INNER_R, OUTER_R, MID_R, LABEL_WIDTH, STAR_OFFSET, STAR_RADIUS
local TAB_W, TAB_H, TAB_GAP, TAB_OFFSET
local ICON_SIZE, ICON_OFFSET, ICON_LABEL_OFFSET, HELP_OFFSET, EMPTY_OFFSET

local function UpdateSizes()
	SLOT_SIZE = RY(660)
	INNER_R = RY(CFG.InnerRadius)
	OUTER_R = RY(CFG.OuterRadius)
	MID_R = (INNER_R + OUTER_R) * 0.5
	LABEL_WIDTH = RY(146)
	STAR_OFFSET = RY(42)
	STAR_RADIUS = RY(11)
	TAB_W = RY(148)
	TAB_H = RY(42)
	TAB_GAP = RY(6)
	TAB_OFFSET = OUTER_R + RY(26) + TAB_H
	ICON_SIZE = RY(76)
	ICON_OFFSET = RY(14)
	ICON_LABEL_OFFSET = RY(40)
	HELP_OFFSET = OUTER_R + RY(20)
	EMPTY_OFFSET = OUTER_R + RY(54)
end

UpdateSizes()
hook.Add("OnScreenSizeChanged", "aeris/animation-wheel/update-sizes", UpdateSizes)

local TAB_COLOR = Color(15, 15, 15, 255 * 0.7)
local TAB_HOVER_COLOR = Color(15, 15, 15)
local TAB_ACTIVE_COLOR = Color(28, 123, 236)
local STAR_COLOR = Color(255, 200, 40)
local MISSING_COLOR = Color(255, 255, 255, 255 * 0.35)

local HELP_TEXT = "Clic gauche : jouer   •   Clic droit : favori   •   Molette : page   •   Chiffres : thème"
local EMOTIONS_HELP_TEXT = "Clic gauche : choisir   •   Molette : page"
local EMPTY_TEXT = "Aucun favori : fais un clic droit sur une animation d'un autre thème pour l'ajouter ici"

local tThemes = {{name = "Favoris", indices = {}}}
table.Add(tThemes, AnimationWheel.Themes)

local tTabLabels = {}
for iTheme, tTheme in ipairs(tThemes) do
	tTabLabels[iTheme] = iTheme .. "  " .. tTheme.name
end

local tEmotionIndices = {}
for iEmotion, tEmotion in ipairs(CFG.Emotions) do
	tEmotionIndices[iEmotion] = iEmotion
	tEmotion.material = Material("aeris/animationwheel/emotions/" .. tEmotion.icon .. ".png", "smooth mips")
end

local tHover = {}
local tSlots = {}
local tFavorites

local iTheme = EMOTIONS_THEME
local iPage = 1
local iMaxPage = 1
local iCloseIn = 0
local iAlpha = 0
local iMouseX, iMouseY = 0, 0
local bWheelActive = false
local bEnabledClicker = false
local bEmotions = false

local function IsOpen()
	return CurTime() < iCloseIn
end

local function KeepOpen()
	iCloseIn = CurTime() + OPEN_TIME
end

local function CanUseAnimationWheel()
	return IsValid(LocalPlayer())
end

local function IsPokemon()
	return Aeris.Fight.IsPokemonPlayer(LocalPlayer())
end

local function SetWheelClicker(bEnable)
	if bEnable then
		if not vgui.CursorVisible() then
			gui.EnableScreenClicker(true)
			bEnabledClicker = true
		end
		return
	end

	if not bEnabledClicker then return end
	bEnabledClicker = false

	for _, pnl in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(pnl) and pnl:IsVisible() and pnl:IsMouseInputEnabled() and pnl:IsPopup() then
			return
		end
	end

	gui.EnableScreenClicker(false)
end

local function GetSlotRot(i)
	return START_OFFSET + i * SEG_ANGLE + SEG_ANGLE / 2 + ROT_OFFSET
end

local function GetLabelRot(i)
	return START_OFFSET + i * -SEG_ANGLE + SEG_ANGLE + ROT_OFFSET
end

local function GetHoveredSlot(cx, cy)
	local mx, my = gui.MousePos()
	local dx, dy = mx - cx, my - cy
	local dist = math.sqrt(dx * dx + dy * dy)

	if dist < INNER_R or dist > OUTER_R then return nil end

	local ang = math.deg(math.atan2(dy, dx)) - ROT_OFFSET/2
	local iBest, flBestDiff = nil, math.huge

	for i = 0, SEGMENTS - 1 do
		local flDiff = math.abs(math.AngleDifference(ang, GetSlotRot(i)))
		if flDiff <= SEG_ANGLE / 2 and flDiff < flBestDiff then
			flBestDiff = flDiff
			iBest = i
		end
	end

	if iBest == nil then return nil end

	return (SEGMENTS - iBest) % SEGMENTS
end

local function DrawSlot(cx, cy, rot, flAlpha)
	local rad = math.rad(rot)
	local c, s = math.cos(rad), math.sin(rad)
	local x = cx + PIVOT_X * c - PIVOT_Y * s
	local y = cy + PIVOT_X * s + PIVOT_Y * c

	surface.SetMaterial(mSlot)
	surface.SetDrawColor(255, 255, 255, 255 * flAlpha)
	surface.DrawTexturedRectRotated(x, y, SLOT_SIZE, SLOT_SIZE, rot)
end

local function GetSlotCenter(cx, cy, rot)
	local rad = math.rad(rot)
	return cx + math.cos(rad) * MID_R, cy + math.sin(rad) * MID_R
end

local function GetTabPos(iTab)
	local iTotal = #tThemes * (TAB_W + TAB_GAP) - TAB_GAP
	return ScrW() / 2 - iTotal / 2 + (iTab - 1) * (TAB_W + TAB_GAP), ScrH() / 2 - TAB_OFFSET
end

local function GetHoveredTab()
	if bEmotions then return end

	local mx, my = gui.MousePos()
	for iTab = 1, #tThemes do
		local x, y = GetTabPos(iTab)
		if mx >= x and mx <= x + TAB_W and my >= y and my <= y + TAB_H then return iTab end
	end
end

local function GetFavoritesCookie()
	return "aeris_animation_favorites_" .. LocalPlayer():SteamID64()
end

local function LoadFavorites()
	tFavorites = tFavorites or util.JSONToTable(cookie.GetString(GetFavoritesCookie(), "[]")) or {}
end

local function RefreshFavorites()
	local tIndices = {}
	for _, sSequence in ipairs(tFavorites) do
		table.insert(tIndices, AnimationWheel.IndexBySequence[sSequence])
	end
	tThemes[FAVORITES_THEME].indices = tIndices
end

local function SplitLabel(sName)
	local iBestWidth = surface.GetTextSize(sName)
	local tLines = {sName}
	if iBestWidth <= LABEL_WIDTH then return tLines, iBestWidth end

	local tWords = string.Explode(" ", sName)
	for i = 1, #tWords - 1 do
		local sFirst = table.concat(tWords, " ", 1, i)
		local sSecond = table.concat(tWords, " ", i + 1)
		local iWidth = math.max(surface.GetTextSize(sFirst), (surface.GetTextSize(sSecond)))
		if iWidth < iBestWidth then
			iBestWidth = iWidth
			tLines = {sFirst, sSecond}
		end
	end

	return tLines, iBestWidth
end

local function FitLabel(sName)
	local tLines, iWidth
	for _, iSize in ipairs(LABEL_SIZES) do
		surface.SetFont(Aeris:Font(iSize, "Bold"))
		tLines, iWidth = SplitLabel(sName)
		if iWidth <= LABEL_WIDTH then return tLines, iSize end
	end

	return tLines, LABEL_SIZES[#LABEL_SIZES]
end

local function BuildStar(x, y)
	local tPoly = {{x = x, y = y}}
	for i = 0, STAR_POINTS do
		local flRad = math.rad(-90 + i * 360 / STAR_POINTS)
		local flRadius = i % 2 == 0 and STAR_RADIUS or STAR_RADIUS * STAR_INNER_RATIO
		table.insert(tPoly, {x = x + math.cos(flRad) * flRadius, y = y + math.sin(flRad) * flRadius})
	end

	return tPoly
end

local function BuildAnimationSlot(iIndex, x, y)
	local tAnim = AnimationWheel.GetAnimation(iIndex)
	local tLines, iSize = FitLabel(tAnim.name)

	return {
		index = iIndex,
		sequence = tAnim.sequence,
		lines = tLines,
		size = iSize,
		x = x,
		y = y,
		star = table.HasValue(tFavorites, tAnim.sequence) and BuildStar(x, y - STAR_OFFSET)
	}
end

local function BuildEmotionSlot(iIndex, x, y)
	local tEmotion = CFG.Emotions[iIndex]
	local tLines, iSize = FitLabel(tEmotion.name)

	return {
		index = iIndex,
		icon = tEmotion.material,
		lines = tLines,
		size = iSize,
		x = x,
		y = y + ICON_LABEL_OFFSET
	}
end

local function RefreshSlots()
	local tIndices = bEmotions and tEmotionIndices or tThemes[iTheme].indices
	local fnBuildSlot = bEmotions and BuildEmotionSlot or BuildAnimationSlot
	iMaxPage = math.max(1, math.ceil(#tIndices / SEGMENTS))
	iPage = math.Clamp(iPage, 1, iMaxPage)
	tSlots = {}

	for i = 0, SEGMENTS - 1 do
		local iIndex = tIndices[(iPage - 1) * SEGMENTS + i + 1]
		if not iIndex then break end

		tSlots[i] = fnBuildSlot(iIndex, GetSlotCenter(ScrW() / 2, ScrH() / 2, GetLabelRot(i)))
	end
end

local function SetTheme(iNewTheme)
	iTheme = iNewTheme
	iPage = 1
	RefreshSlots()
	KeepOpen()
end

local function SetPage(iNewPage)
	iPage = iNewPage
	RefreshSlots()
	KeepOpen()
end

local function ToggleFavorite(sSequence)
	if not table.RemoveByValue(tFavorites, sSequence) then table.insert(tFavorites, sSequence) end
	cookie.Set(GetFavoritesCookie(), util.TableToJSON(tFavorites))
	RefreshFavorites()
	RefreshSlots()
	KeepOpen()
end

local function IsMissing(tSlot)
	return tSlot.sequence and LocalPlayer():LookupSequence(tSlot.sequence) < 0
end

local function KeepOpenOnMouseMove(cx, cy)
	local mx, my = gui.MousePos()
	if mx == iMouseX and my == iMouseY then return end
	iMouseX, iMouseY = mx, my

	if not IsOpen() then return end
	if math.Distance(mx, my, cx, cy) <= OUTER_R or GetHoveredTab() then KeepOpen() end
end

local function DrawShadowText(sText, iSize, sWeight, x, y, cColor, iAlignY)
	draw.SimpleText(sText, Aeris:Font(iSize, sWeight, RY(3)), x, y, color_black, TEXT_ALIGN_CENTER, iAlignY)
	draw.SimpleText(sText, Aeris:Font(iSize, sWeight), x, y, cColor, TEXT_ALIGN_CENTER, iAlignY)
end

local function DrawTabs(RNDX)
	local iHoveredTab = GetHoveredTab()
	for iTab, sLabel in ipairs(tTabLabels) do
		local x, y = GetTabPos(iTab)
		local cTab = iTab == iTheme and TAB_ACTIVE_COLOR or iTab == iHoveredTab and TAB_HOVER_COLOR or TAB_COLOR
		RNDX.Draw(RY(10), x, y, TAB_W, TAB_H, cTab)
		draw.SimpleText(sLabel, Aeris:Font(20, "SemiBold"), x + TAB_W / 2, y + TAB_H / 2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function DrawIcon(tSlot, flHover)
	local iSize = ICON_SIZE * (1 + ICON_HOVER_GROW * flHover)
	surface.SetMaterial(tSlot.icon)
	surface.SetDrawColor(color_white)
	surface.DrawTexturedRectRotated(tSlot.x, tSlot.y - ICON_LABEL_OFFSET - ICON_OFFSET, iSize, iSize, 0)
end

local function DrawLabel(tSlot)
	local cText = tSlot.missing and MISSING_COLOR or color_white
	local iLineH = RY(tSlot.size)
	local y = tSlot.y - (#tSlot.lines - 1) * iLineH / 2
	for iLine, sLine in ipairs(tSlot.lines) do
		DrawShadowText(sLine, tSlot.size, "Bold", tSlot.x, y + (iLine - 1) * iLineH, cText, TEXT_ALIGN_CENTER)
	end

	if not tSlot.star then return end
	draw.NoTexture()
	surface.SetDrawColor(STAR_COLOR)
	surface.DrawPoly(tSlot.star)
end

hook.Add("HUDPaint", "AnimationWheel.HUDPaint", function()
	if not Aeris.HUD.ShouldDraw() then return end
	if not CanUseAnimationWheel() then
		if bWheelActive or iCloseIn > 0 then
			iCloseIn = 0
			iAlpha = 0
			bWheelActive = false
			SetWheelClicker(false)
		end
		return
	end

	if bEmotions ~= IsPokemon() then iCloseIn = 0 end

	if IsOpen() then
		iAlpha = Lerp(FrameTime() * 10, iAlpha, 1)
		if not bWheelActive then
			bWheelActive = true
			SetWheelClicker(true)
		end
	else
		iAlpha = Lerp(FrameTime() * 20, iAlpha, 0)
		if iAlpha < 0.01 and bWheelActive then
			bWheelActive = false
			SetWheelClicker(false)
		end
	end

	if iAlpha < 0.01 then return end

	surface.SetAlphaMultiplier(iAlpha)

	local RNDX = Argon.RNDX

	local cx, cy = ScrW() / 2, ScrH() / 2
	KeepOpenOnMouseMove(cx, cy)
	local iHovered = GetHoveredSlot(cx, cy)

	RNDX.DrawMaterial(0, cx-RY(396)/2+RY(10), cy-RY(325)/2-RY(20), RY(396), RY(325), color_white, Argon:Material("aeris/animationwheel/bg.png"))

	for i = 0, SEGMENTS - 1 do
		local tSlot = tSlots[i]
		if tSlot then tSlot.missing = IsMissing(tSlot) end

		local bUsable = tSlot and not tSlot.missing
		tHover[i] = Lerp(FrameTime() * HOVER_SPEED, tHover[i] or 0, bUsable and iHovered == i and 1 or 0)

		local flAlpha = bUsable and Lerp(tHover[i], DEFAULT_ALPHA, HOVER_ALPHA) or MISSING_ALPHA
		DrawSlot(cx, cy, GetSlotRot(i), flAlpha)
	end

	for i, tSlot in pairs(tSlots) do
		if tSlot.icon then DrawIcon(tSlot, tHover[i]) end
		DrawLabel(tSlot)
	end

	if not bEmotions then DrawTabs(RNDX) end
	draw.SimpleText("<   Page "..iPage.." / "..iMaxPage.."   >", Aeris:Font(33, "Medium"), cx, cy-RY(110), color_white, TEXT_ALIGN_CENTER)

	DrawShadowText("Roue", 33, "Medium", cx, cy + RY(4), color_white, TEXT_ALIGN_BOTTOM)
	DrawShadowText(bEmotions and "émotions" or "animation", 52, "Medium", cx, cy - RY(4), color_white, TEXT_ALIGN_TOP)
	DrawShadowText(bEmotions and EMOTIONS_HELP_TEXT or HELP_TEXT, 22, "SemiBold", cx, cy + HELP_OFFSET, color_white, TEXT_ALIGN_TOP)
	if not bEmotions and iTheme == FAVORITES_THEME and not tSlots[0] then
		DrawShadowText(EMPTY_TEXT, 24, "SemiBold", cx, cy + EMPTY_OFFSET, color_white, TEXT_ALIGN_TOP)
	end

	surface.SetAlphaMultiplier(1)

end)

local function GetClickedSlot()
	return tSlots[GetHoveredSlot(ScrW() / 2, ScrH() / 2)]
end

local tActions = {
	[MOUSE_LEFT] = function()
		if not IsOpen() then return end

		local iTab = GetHoveredTab()
		if iTab then
			SetTheme(iTab)
			return
		end

		local tSlot = GetClickedSlot()
		if not tSlot or IsMissing(tSlot) then return end

		iCloseIn = 0

		net.Start("Aeris:AnimationWheel:Animation")
		net.WriteUInt(tSlot.index, INDEX_BITS)
		net.SendToServer()
	end,
	[MOUSE_RIGHT] = function()
		if not IsOpen() then return end

		local tSlot = GetClickedSlot()
		if tSlot and tSlot.sequence then ToggleFavorite(tSlot.sequence) end
	end,
	[MOUSE_WHEEL_UP] = function()
		if IsOpen() then SetPage(iPage - 1) end
	end,
	[MOUSE_WHEEL_DOWN] = function()
		if IsOpen() then SetPage(iPage + 1) end
	end,
	["openbind"] = function()
		if not CanUseAnimationWheel() then return end
		if IsOpen() then
			iCloseIn = 0
			return
		end

		bEmotions = IsPokemon()
		if bEmotions then
			SetPage(1)
			return
		end

		LoadFavorites()
		RefreshFavorites()
		SetTheme(#tThemes[FAVORITES_THEME].indices > 0 and FAVORITES_THEME or EMOTIONS_THEME)
	end,
	["stopbind"] = function()
		if IsPokemon() then return end
		if not LocalPlayer():GetNWBool("Aeris:AnimationWheel:PlayerAnimating") then return end

		net.Start("Aeris:AnimationWheel:Animation")
		net.WriteUInt(0, 8)
		net.SendToServer()
	end,
}

local iCooldown = 0
hook.Add("PlayerButtonDown", "AnimationWheel.Click", function(pPlayer, iButton)

	if not IsFirstTimePredicted() then return end
	if pPlayer ~= LocalPlayer() then return end
	if not CanUseAnimationWheel() then return end

	if iButton == Aeris.Bind:GetBindCode("aeris_animation_wheel") then
		if iCooldown > CurTime() then return end
		iCooldown = CurTime() + 0.1
		tActions["openbind"]()
		return true
	end

	if iButton == Aeris.Bind:GetBindCode("aeris_animation_stop") then
		if iCooldown > CurTime() then return end
		iCooldown = CurTime() + 0.1
		tActions["stopbind"]()
		return true
	end

	if iButton >= KEY_1 and iButton <= KEY_8 then
		if not IsOpen() or bEmotions then return end
		local iNewTheme = iButton - KEY_1 + 1
		if tThemes[iNewTheme] then SetTheme(iNewTheme) end
		return true
	end

	if not tActions[iButton] then return end
	
	if iCooldown > CurTime() then return end
	iCooldown = CurTime() + 0.1

	tActions[iButton]()

	return true
end)

hook.Add("Aeris:Loaded", "AnimationWheel.ProtectQuickSlots", function()
	for iSlot = 1, #tThemes do
		local sAction = "aeris_quick_slot_" .. iSlot
		local fnAction = Aeris.Bind.Actions[sAction]
		if fnAction then
			Aeris.Bind:RegisterAction(sAction, function()
				if not IsOpen() then fnAction() end
			end)
		end
	end
end)

hook.Add("HUDPaint", "AnimationWheel.HUDPaint.Stop", function()
	if not Aeris.HUD.ShouldDraw() then return end
	if not CanUseAnimationWheel() or IsPokemon() then return end
	if not LocalPlayer():GetNWBool("Aeris:AnimationWheel:PlayerAnimating") then return end

	local iBind = Aeris.Bind:GetBindCode("aeris_animation_stop")
	local sBind = input.GetKeyName(iBind):upper()

	draw.SimpleText("Arrêter l'animation (" .. sBind .. ")", Aeris:Font(33, "SemiBold", 4), ScrW() / 2, ScrH() - RY(20), color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	draw.SimpleText("Arrêter l'animation (" .. sBind .. ")", Aeris:Font(33, "SemiBold"), ScrW() / 2, ScrH() - RY(20), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)
