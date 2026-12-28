-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/voicepanels.lua
local tConfig = Aeris.HUD.Config.VoicePanels

local PANEL_W, PANEL_H, PANEL_GAP = 280, 48, 8
local MARGIN = 40
local PORTRAIT_SIZE, PORTRAIT_PAD = 40, 4
local SLOT_H = 70
local SLIDE_IN = 60
local SELECTOR_SHIFT = 320
local TICKETS_SHIFT = 334
local FADE_RATE = 10
local VOLUME_RATE = 14
local BAR_COUNT, BAR_W, BAR_GAP = 5, 4, 3
local BAR_MIN_H, BAR_MAX_H = 5, 26
local BAR_SPEED = 11
local MAT_UNKNOWN = "aeris/police/citizen.png"

Aeris.HUD.VoicePanels = Aeris.HUD.VoicePanels or {}
Aeris.HUD.VoicePortraits = Aeris.HUD.VoicePortraits or {}

local tVoices = Aeris.HUD.VoicePanels
local tPortraits = Aeris.HUD.VoicePortraits

local function removeDefaultPanels()
	hook.Remove("InitPostEntity", "CreateVoiceVGUI")
	if IsValid(g_VoicePanelList) then g_VoicePanelList:Remove() end
end

removeDefaultPanels()
hook.Add("Initialize", "aeris/hud/remove-default-voice-panels", removeDefaultPanels)

local function findVoice(ply)
	for _, tVoice in ipairs(tVoices) do
		if tVoice.player == ply then return tVoice end
	end
end

hook.Add("PlayerStartVoice", "aeris/hud/show-voice-panel", function(ply)
	if not IsValid(ply) or ply == LocalPlayer() then return end

	local tVoice = findVoice(ply)
	if not tVoice then
		tVoice = {player = ply, alpha = 0, volume = 0}
		tVoices[#tVoices + 1] = tVoice
	end

	tVoice.endTime = nil
end)

hook.Add("PlayerEndVoice", "aeris/hud/hide-voice-panel", function(ply)
	local tVoice = findVoice(ply)
	if tVoice then tVoice.endTime = CurTime() + tConfig.HoldTime end
end)

timer.Create("aeris/hud/clean-voice-portraits", 5, 0, function()
	for ply, tPortrait in pairs(tPortraits) do
		if IsValid(ply) and CurTime() - tPortrait.lastUse < tConfig.PortraitLifetime then continue end

		if IsValid(tPortrait.panel) then tPortrait.panel:Remove() end
		tPortraits[ply] = nil
	end
end)

local function getTrainerPortrait(ply)
	local tPortrait = tPortraits[ply]
	if not tPortrait or not IsValid(tPortrait.panel) then
		tPortrait = {
			panel = Aeris.CharacterCreator:SetupPlayerModelPanel(nil, {
				preset = "HUD",
				paintedManually = true,
				size = {RY(PORTRAIT_SIZE), RY(PORTRAIT_SIZE)},
				getPlayer = function() return ply end
			})
		}
		tPortraits[ply] = tPortrait
	end

	tPortrait.lastUse = CurTime()

	return tPortrait.panel
end

local function drawPortrait(RNDX, tVoice, iX, iY)
	local ply = tVoice.player
	local tColors = Aeris.HUD.Colors
	local iSize = RY(PORTRAIT_SIZE)
	local iCX, iCY = iX + iSize / 2, iY + iSize / 2
	local sType = ply:GetCharacterType()

	RNDX.DrawCircle(iCX, iCY, iSize, tColors.Surface)

	if sType == "trainer" and not ply:IsDormant() then
		local vPortrait = getTrainerPortrait(ply)
		Argon:StencilMask(function()
			RNDX.DrawCircle(iCX, iCY, iSize - RY(2), color_white)
		end, function()
			vPortrait:SetPos(iX, iY)
			vPortrait:SetSize(iSize, iSize)
			vPortrait:SetAlpha(255 * tVoice.alpha)
			vPortrait:PaintManual()
		end)
	else
		local iPad = RY(5)
		local iIcon = iSize - iPad * 2
		local bDrawn = sType == "pokemon"
			and Aeris.PokemonIcon:Draw(RNDX, ply:GetCharacterID(), iX + iPad, iY + iPad, iIcon, iIcon)
		if not bDrawn then
			RNDX.DrawMaterial(0, iX + iPad, iY + iPad, iIcon, iIcon, tColors.Brand, Argon:Material(MAT_UNKNOWN))
		end
	end

	RNDX.DrawCircleOutlined(iCX, iCY, iSize, tColors.Brand, RY(1.5 + 2 * tVoice.volume))
end

local function drawLevel(RNDX, flVolume, iRight, iCY)
	local iBarW, iStep = RY(BAR_W), RY(BAR_W + BAR_GAP)
	local iX = iRight - iStep * BAR_COUNT + RY(BAR_GAP)
	local iMiddle = (BAR_COUNT + 1) / 2

	for iBar = 1, BAR_COUNT do
		local flShape = 1 - math.abs(iBar - iMiddle) / BAR_COUNT
		local flWave = 0.6 + 0.4 * math.sin(CurTime() * BAR_SPEED + iBar * 1.7)
		local iBarH = RY(BAR_MIN_H + (BAR_MAX_H - BAR_MIN_H) * flVolume * flShape * flWave)
		RNDX.Draw(iBarW / 2, iX + (iBar - 1) * iStep, iCY - iBarH / 2, iBarW, iBarH, Aeris.HUD.Colors.Brand)
	end
end

local function drawVoice(RNDX, tVoice, iX, iY)
	local tColors = Aeris.HUD.Colors
	local iW, iH, iPad = RY(PANEL_W), RY(PANEL_H), RY(PORTRAIT_PAD)
	local iCY = iY + iH / 2
	local iRight = iX + iW - RY(18)
	local iNameX = iX + iPad + RY(PORTRAIT_SIZE) + RY(12)
	local iNameW = iRight - RY((BAR_W + BAR_GAP) * BAR_COUNT + 10) - iNameX
	local sFont = Aeris.HUD.Font(14, "Bold")

	surface.SetAlphaMultiplier(tVoice.alpha)
	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(6), RY(14))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)
	drawPortrait(RNDX, tVoice, iX + iPad, iY + iPad)
	draw.SimpleText(Argon:TruncateText(tVoice.player:Nick(), sFont, iNameW), sFont, iNameX, iCY, tColors.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	drawLevel(RNDX, tVoice.volume, iRight, iCY)
	surface.SetAlphaMultiplier(1)
end

local function drawOverflow(RNDX, iCount, iRight, iBottom)
	local tColors = Aeris.HUD.Colors
	local sFont = Aeris.HUD.Font(10, "Bold")
	local sText = "+" .. iCount .. (iCount > 1 and " autres voix" or " autre voix")
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(20), RY(24)
	local iX, iY = iRight - iW, iBottom - iH

	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)
	draw.SimpleText(sText, sFont, iX + iW / 2, iY + iH / 2, tColors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function updateVoice(tVoice, bShown, iRow)
	local flFrame = FrameTime()
	local flVolume = tVoice.endTime and 0 or math.Clamp(tVoice.player:VoiceVolume() * tConfig.VolumeGain, 0, 1)
	tVoice.alpha = math.Approach(tVoice.alpha, bShown and 1 or 0, flFrame / tConfig.FadeTime)
	tVoice.volume = Lerp(math.min(flFrame * VOLUME_RATE, 1), tVoice.volume, flVolume)
	if bShown then tVoice.row = Lerp(math.min(flFrame * FADE_RATE, 1), tVoice.row or iRow, iRow) end
end

hook.Add("HUDPaint", "aeris/hud/draw-voice-panels", function()
	if #tVoices == 0 or not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local bPokemon = LocalPlayer():GetCharacterType() == "pokemon"
	local iSlots = Aeris.Fight.Config.MaxSlots + (bPokemon and 1 or 0)
	local iRight = ScrW() - RY(MARGIN) - RY(SELECTOR_SHIFT) * (Aeris.HUD.flSelectorAlpha or 0)
	local iBottom = ScrH() - RY(MARGIN + SLOT_H * iSlots)
	local vTickets = Aeris.Admin.vTickets
	if IsValid(vTickets) and vTickets:IsVisible() then iRight = iRight - RY(TICKETS_SHIFT) end
	local iStep = RY(PANEL_H + PANEL_GAP)
	local iMaxShown = math.min(tConfig.MaxShown, math.floor((iBottom - RY(tConfig.Top - PANEL_GAP)) / iStep))
	local iActive = 0

	for iIndex = #tVoices, 1, -1 do
		local tVoice = tVoices[iIndex]
		local bEnded = tVoice.endTime and tVoice.endTime < CurTime()
		if not IsValid(tVoice.player) or bEnded and tVoice.alpha <= 0 then table.remove(tVoices, iIndex) end
	end

	for _, tVoice in ipairs(tVoices) do
		local bActive = not tVoice.endTime or tVoice.endTime >= CurTime()
		if bActive then iActive = iActive + 1 end

		updateVoice(tVoice, bActive and iActive <= iMaxShown, iActive)
		if tVoice.alpha <= 0 then continue end

		local iX = iRight - RY(PANEL_W) + RY(SLIDE_IN) * (1 - tVoice.alpha)
		drawVoice(RNDX, tVoice, iX, iBottom - iStep * tVoice.row + RY(PANEL_GAP))
	end

	if iActive > iMaxShown then
		drawOverflow(RNDX, iActive - iMaxShown, iRight, iBottom - iStep * iMaxShown)
	end
end)

