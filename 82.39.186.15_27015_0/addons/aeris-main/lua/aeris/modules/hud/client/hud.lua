-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/hud.lua
local FONT_OFFSET = 5

local COLOR_PANEL = Color(255, 255, 255, 255 * 0.92)
local COLOR_SHADOW = Color(11, 34, 82, 255 * 0.18)
local COLOR_BRAND = Color(28, 123, 236)
local COLOR_XP_TRACK = Color(28, 123, 236, 255 * 0.25)
local COLOR_TEXT = Color(24, 40, 59)
local COLOR_MUTED = Color(124, 146, 173)
local COLOR_SURFACE = Color(231, 242, 253)
local COLOR_BAR_BG = Color(11, 34, 82, 255 * 0.12)
local COLOR_HP_HIGH = Color(47, 191, 113)
local COLOR_HP_MID = Color(242, 176, 30)
local COLOR_HP_LOW = Color(229, 72, 77)

local HP_MID_RATIO = 0.5
local HP_LOW_RATIO = 0.25

local COLOR_HUNGER = Color(242, 165, 22)
local COLOR_BOOST = Color(139, 79, 224)
local COLOR_BOOST_BG = Color(139, 79, 224, 255 * 0.14)

local iHPPercent = 1
local iLerpedHP = 100
local flHungerPercent = 1

Aeris.HUD.Colors = {
	Panel = COLOR_PANEL,
	Shadow = COLOR_SHADOW,
	Brand = COLOR_BRAND,
	BrandLight = Color(92, 177, 253),
	Text = COLOR_TEXT,
	Muted = COLOR_MUTED,
	Surface = COLOR_SURFACE,
	Ink = Color(11, 34, 82)
}

function Aeris.HUD.Font(iSize, sType, iBlur)
	return Aeris:Font(iSize + FONT_OFFSET, sType, iBlur)
end

function Aeris.HUD.GetHealthColor(flRatio)
	if flRatio > HP_MID_RATIO then return COLOR_HP_HIGH end
	if flRatio > HP_LOW_RATIO then return COLOR_HP_MID end

	return COLOR_HP_LOW
end

function Aeris.HUD.DrawSpacedText(sText, sFont, iX, iY, cColor, flSpacing, iAlignX)
	surface.SetFont(sFont)

	local _, iFontH = surface.GetTextSize("A")
	local iSpacing = iFontH * flSpacing
	local iTotalW = 0
	for i = 1, #sText do
		iTotalW = iTotalW + surface.GetTextSize(sText:sub(i, i)) + iSpacing
	end
	iTotalW = iTotalW - iSpacing
	if not cColor then return iTotalW end

	if iAlignX == TEXT_ALIGN_CENTER then
		iX = iX - iTotalW / 2
	end

	surface.SetTextColor(cColor)
	for i = 1, #sText do
		local sChar = sText:sub(i, i)
		surface.SetTextPos(iX, iY)
		surface.DrawText(sChar)
		iX = iX + surface.GetTextSize(sChar) + iSpacing
	end

	return iTotalW
end

function Aeris.HUD:CreateAvatar()
	if IsValid(self.vAvatar) then
		self.vAvatar:Remove()
		self.vAvatar = nil
	end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	if pLocal:GetCharacterType() == "pokemon" then return end

	self.vAvatar = Aeris.CharacterCreator:SetupPlayerModelPanel(nil, {
		preset = "HUD",
		paintedManually = true,
		size = {RY(80), RY(80)}
	})
end
Aeris.HUD:CreateAvatar()

local AVATAR_SIZE = 256
local AVATAR_DELAY = 0.05
local rtAvatar = GetRenderTargetEx("aeris_hud_avatar", AVATAR_SIZE, AVATAR_SIZE, RT_SIZE_NO_CHANGE,
	MATERIAL_RT_DEPTH_SEPARATE, 12, 0, IMAGE_FORMAT_RGBA8888)
local mAvatar = CreateMaterial("aeris_hud_avatar", "UnlitGeneric", {["$basetexture"] = rtAvatar:GetName()})
local fNextAvatar = 0

local function UpdateAvatar(vAvatar)
	if RealTime() < fNextAvatar then return end

	fNextAvatar = RealTime() + AVATAR_DELAY
	Aeris.CharacterCreator.BodyParts:SyncPlayerModelPanel(vAvatar)
	vAvatar:SetPos(0, 0)
	vAvatar:SetSize(AVATAR_SIZE, AVATAR_SIZE)
	render.PushRenderTarget(rtAvatar)
	render.Clear(COLOR_SURFACE.r, COLOR_SURFACE.g, COLOR_SURFACE.b, 255, true, true)
	cam.Start2D()
	vAvatar:PaintManual()
	cam.End2D()
	render.PopRenderTarget()
end

local function DrawAvatar(RNDX, pLocal, iX, iY, iSize)
	local iCX, iCY = iX + iSize / 2, iY + iSize / 2
	local iRing = RY(4)

	RNDX.DrawCircle(iCX, iCY, iSize, COLOR_SURFACE)

	if pLocal:GetCharacterType() ~= "pokemon" and IsValid(Aeris.HUD.vAvatar) then UpdateAvatar(Aeris.HUD.vAvatar) end

	Argon:StencilMask(function()
		RNDX.DrawCircle(iCX, iCY, iSize - iRing * 2, color_white)
	end, function()
		if pLocal:GetCharacterType() == "pokemon" then
			if IsValid(Aeris.HUD.vAvatar) then
				Aeris.HUD.vAvatar:Remove()
				Aeris.HUD.vAvatar = nil
			end

			local sPokemonID = pLocal:GetCharacterID()
			if sPokemonID and Aeris.PokemonIcon then
				local iPad = RY(8)
				Aeris.PokemonIcon:Draw(RNDX, sPokemonID, iX + iPad, iY + iPad, iSize - iPad * 2, iSize - iPad * 2)
			end

			return
		end

		local vAvatar = Aeris.HUD.vAvatar
		if not IsValid(vAvatar) then
			Aeris.HUD:CreateAvatar()
			return
		end

		surface.SetDrawColor(color_white)
		surface.SetMaterial(mAvatar)
		surface.DrawTexturedRect(iX, iY, iSize, iSize)
	end)

	RNDX.DrawCircleOutlined(iCX, iCY, iSize, COLOR_XP_TRACK, iRing)

	local bPokemon = pLocal:GetCharacterType() == "pokemon"
	local fXP = math.Clamp(bPokemon and pLocal:GetAerisPokemonXPProgress() or pLocal:GetAerisXPProgress(), 0, 1)
	if fXP <= 0 then return end

	local iMaskR = iSize / 2 + RY(4)
	local fStart, fSweep = -math.pi * 0.5, 2 * math.pi * fXP
	local iSegs = math.max(3, math.ceil(64 * fXP))
	Argon:StencilMask(function()
		surface.SetDrawColor(color_white)
		draw.NoTexture()
		local tWedge = {{x = iCX, y = iCY}}
		for i = 0, iSegs do
			local fA = fStart + fSweep * i / iSegs
			tWedge[#tWedge + 1] = {x = iCX + math.cos(fA) * iMaskR, y = iCY + math.sin(fA) * iMaskR}
		end
		surface.DrawPoly(tWedge)
	end, function()
		RNDX.DrawCircleOutlined(iCX, iCY, iSize, COLOR_BRAND, iRing)
	end)
end

hook.Add("HUDPaint", "Aeris.HUD.Paint", function()
	if not Aeris.HUD.ShouldDraw() then return end
	if IsValid(Aeris.NPC.vDialog) then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local pLocal = LocalPlayer()
	local iX, iY = RY(40), RY(40)
	local iH = RY(104)
	local iPadX, iPadY = RY(20), RY(12)
	local iAvatarSize = RY(80)
	local iGap = RY(8)
	local iColX = iX + iPadX + iAvatarSize + RY(16)
	local bPokemon = pLocal:GetCharacterType() == "pokemon"

	local iLevel = bPokemon and pLocal:GetAerisPokemonLevel() or pLocal:GetAerisLevel()
	local sLevel = "Niv. " .. iLevel
	local sPillFont = Aeris.HUD.Font(13, "Bold")
	local iLevelTextW, iPillTextH = Argon:GetTextWidth(sLevel, sPillFont), draw.GetFontHeight(sPillFont)
	local iLevelPillW, iPillH = iLevelTextW + RY(20), iPillTextH + RY(6)

	local tAutoXP = Aeris.Leveling.Config.AutoXP
	local flBoost = Aeris:IsVIPPlus(pLocal) and tAutoXP.vipPlusMultiplier
		or Aeris:IsVIP(pLocal) and tAutoXP.vipMultiplier
	if bPokemon and pLocal:IsXPRegulated() then
		flBoost = (flBoost or 1) * Aeris.Leveling.Config.Regulator.multiplier
	end

	local sBoost = flBoost and "XP ×" .. flBoost
	local iBoostPillW = sBoost and Argon:GetTextWidth(sBoost, sPillFont) + RY(20) or 0

	local sName = pLocal:Nick()
	local sNameFont = Aeris.HUD.Font(22, "Bold")
	local iNameW = Argon:GetTextWidth(sName, sNameFont)
	local iRow1W = iNameW + iGap + iLevelPillW + (sBoost and iGap + iBoostPillW or 0)

	local iHP = pLocal:Health()
	local iHPMax = math.max(pLocal:GetMaxHealth(), 1)
	iLerpedHP = Lerp(FrameTime() * 8, iLerpedHP, iHP)
	local sHP, sHPMax = tostring(math.Round(iLerpedHP)), " / " .. iHPMax .. " PV"
	local sHPFont, sSmallFont = Aeris.HUD.Font(18, "Bold"), Aeris.HUD.Font(14, "Medium")
	local iHPTextW = Argon:GetTextWidth(sHP, sHPFont)
	local iHPMaxW = Argon:GetTextWidth(sHPMax, sSmallFont)
	local iHungerLabelW = Argon:GetTextWidth("Faim", sSmallFont)
	local iRow3W = iHPTextW + iHPMaxW + RY(16) + iHungerLabelW + iGap + RY(120)

	local iColW = math.max(RY(260), iRow1W, iRow3W)
	local iW = iColX + iColW + iPadX - iX
	Aeris.HUD.iCardRight = iX + iW

	RNDX.DrawShadows(RY(22), iX, iY, iW, iH, COLOR_SHADOW, RY(10), RY(24))
	RNDX.Draw(RY(22), iX, iY, iW, iH, COLOR_PANEL)

	DrawAvatar(RNDX, pLocal, iX + iPadX, iY + iPadY, iAvatarSize)

	local iNameCY = iY + iPadY + RY(14)
	draw.SimpleText(sName, sNameFont, iColX, iNameCY, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local iPillX, iPillY = iColX + iNameW + iGap, iNameCY - iPillH / 2
	RNDX.Draw(iPillH / 2, iPillX, iPillY, iLevelPillW, iPillH, COLOR_BRAND)
	draw.SimpleText(sLevel, sPillFont, iPillX + iLevelPillW / 2, iNameCY, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	if sBoost then
		iPillX = iPillX + iLevelPillW + iGap
		RNDX.Draw(iPillH / 2, iPillX, iPillY, iBoostPillW, iPillH, COLOR_BOOST_BG)
		draw.SimpleText(sBoost, sPillFont, iPillX + iBoostPillW / 2, iNameCY, COLOR_BOOST, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end

	iHPPercent = Lerp(FrameTime() * 8, iHPPercent, math.Clamp(iHP / iHPMax, 0, 1))

	local iBarY, iBarH = iY + iPadY + RY(36), RY(10)
	RNDX.Draw(iBarH / 2, iColX, iBarY, iColW, iBarH, COLOR_BAR_BG)
	RNDX.Draw(iBarH / 2, iColX, iBarY, iColW * iHPPercent, iBarH, Aeris.HUD.GetHealthColor(iHPPercent))

	local iTextY = iY + iH - iPadY - RY(4)
	draw.SimpleText(sHP, sHPFont, iColX, iTextY, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sHPMax, sSmallFont, iColX + iHPTextW, iTextY, COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	local iHungerX = iColX + iHPTextW + iHPMaxW + RY(16)
	draw.SimpleText("Faim", sSmallFont, iHungerX, iTextY, COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	flHungerPercent = Lerp(FrameTime() * 8, flHungerPercent, Aeris.Hunger:Get(pLocal) / Aeris.Hunger.Config.Max)

	local iHungerBarX, iHungerBarH = iHungerX + iHungerLabelW + iGap, RY(6)
	local iHungerBarW = iColX + iColW - iHungerBarX
	local iHungerBarY = iTextY - draw.GetFontHeight(sSmallFont) / 2 - iHungerBarH / 2
	RNDX.Draw(iHungerBarH / 2, iHungerBarX, iHungerBarY, iHungerBarW, iHungerBarH, COLOR_BAR_BG)
	RNDX.Draw(iHungerBarH / 2, iHungerBarX, iHungerBarY, iHungerBarW * flHungerPercent, iHungerBarH, COLOR_HUNGER)
end)

local mCrosshair = Material("aeris/hud/crosshair.png", "smooth noclamp")
local cCrosshair = Color(255, 255, 255, 255 * 0.4)

hook.Add("HUDPaint", "Aeris.HUD.PaintCrosshair", function()
	if not Aeris.HUD.ShouldDraw() then return end
	if IsValid(Aeris.NPC.vDialog) then return end

	local RNDX = Argon.RNDX
	local pLocal = LocalPlayer()
	local eEnt = pLocal:GetEyeTrace().Entity
	if IsValid(eEnt) and eEnt:IsPlayer() and not Aeris.Fight.IsStaffOnDuty(eEnt) then
		cCrosshair = cCrosshair:Lerp(Aeris:Color(197, 1, 1), FrameTime() * 20)
	else
		cCrosshair = cCrosshair:Lerp(Aeris:Color(255, 255, 255, 255 * 0.4), FrameTime() * 20)
	end

	local iCrosshairSize = RY(16)
	local iCrosshairX = ScrW() / 2 - iCrosshairSize / 2
	local iCrosshairY = ScrH() / 2 - iCrosshairSize / 2
	RNDX.DrawMaterial(0, iCrosshairX, iCrosshairY, iCrosshairSize, iCrosshairSize, cCrosshair, mCrosshair)
end)

local HideElement = {
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true,
    ["CHudCrosshair"] = true,

    ["DarkRP_HUD"] = true,
    ["DarkRP_EntityDisplay"] = true,
    ["DarkRP_LocalPlayerHUD"] = true,
    ["DarkRP_Hungermod"] = true,
    ["DarkRP_Agenda"] = true,
    ["DarkRP_LockdownHUD"] = true,    
    ["DarkRP_ArrestedHUD"] = true,   
    ["DarkRP_ChatReceivers"] = true,
}

hook.Add("HUDShouldDraw", "Aeris.HUD.ShouldDraw", function(name)
    if HideElement[name] then return false end
end)

hook.Add("HUDDrawPickupHistory", "Aeris.HUD.DrawPickupHistory", function()
	return true 
end)

hook.Add( "HUDItemPickedUp", "Aeris.HUD.ItemPickedUp", function()
    return true
end )

hook.Add( "HUDDrawTargetID", "Aeris.HUD.TargetID", function()
	return false
end)
