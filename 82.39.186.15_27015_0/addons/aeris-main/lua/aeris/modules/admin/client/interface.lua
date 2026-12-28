-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/interface.lua
local CARD_X, CARD_W = 40, 350
local TRAINER_Y, POKEMON_Y = 250, 196
local PARTY_GAP = 12
local HEADER_H, HINT_H = 70, 38
local PAD, RADIUS = 14, 20
local ICON_SIZE, SETTINGS_SIZE = 44, 34
local BUTTON_H, BUTTON_GAP, BUTTON_RADIUS = 34, 6, 10
local KEY_H, PILL_H = 24, 24
local MAT_ICON = "aeris/admin/icon.png"
local MAT_SETTINGS = "aeris/admin/settings.png"

function Aeris.Admin.PaintHudCard(w, h)
	local RNDX = Argon.RNDX
	local tColors = Aeris.HUD.Colors
	local bClipping = DisableClipping(true)
	RNDX.DrawShadows(RY(RADIUS), 0, 0, w, h, tColors.Shadow, RY(10), RY(24))
	DisableClipping(bClipping)
	RNDX.Draw(RY(RADIUS), 0, 0, w, h, tColors.Panel)
end

function Aeris.Admin.AddHudButton(vParent, sLabel, bPrimary)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetTall(RY(BUTTON_H))
	vButton.Paint = function(self, w, h)
		local tColors = Aeris.HUD.Colors
		local bFilled = bPrimary ~= self:IsHovered()
		Argon.RNDX.Draw(RY(BUTTON_RADIUS), 0, 0, w, h, bFilled and tColors.Brand or tColors.Surface)
		draw.SimpleText(sLabel, Aeris:Font(14, "Bold"), w / 2, h / 2, bFilled and color_white or tColors.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return vButton
end

function Aeris.Admin.GetPillWidth(sText)
	return Argon:GetTextWidth(sText, Aeris:Font(15, "Bold")) + RY(20)
end

function Aeris.Admin.DrawPill(sText, iRight, iCY, cBack, cText)
	local iW, iH = Aeris.Admin.GetPillWidth(sText), RY(PILL_H)
	Argon.RNDX.Draw(iH / 2, iRight - iW, iCY - iH / 2, iW, iH, cBack)
	draw.SimpleText(sText, Aeris:Font(15, "Bold"), iRight - iW / 2, iCY, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return iW
end

local function getBind()
	return Aeris.Admin.Settings["bind_menu"].get_value()
end

local function getMenuY()
	if #Aeris.Party.Members > 0 and Aeris.Party.iHudBottom then return Aeris.Party.iHudBottom + RY(PARTY_GAP) end

	return RY(LocalPlayer():GetCharacterType() == "trainer" and TRAINER_Y or POKEMON_Y)
end

local function paintHint()
	local RNDX = Argon.RNDX
	local tColors = Aeris.HUD.Colors
	local iX, iCY = RY(PAD), RY(HEADER_H) + RY(KEY_H) / 2
	local sKey = (input.GetKeyName(getBind()) or "?"):upper()
	local sKeyFont = Aeris:Font(14, "Bold")
	local iKeyW = math.max(RY(KEY_H), Argon:GetTextWidth(sKey, sKeyFont) + RY(14))

	RNDX.Draw(RY(7), iX, RY(HEADER_H), iKeyW, RY(KEY_H), tColors.Brand)
	draw.SimpleText(sKey, sKeyFont, iX + iKeyW / 2, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Maintiens pour ouvrir les actions", Aeris:Font(15, "Medium"), iX + iKeyW + RY(10), iCY,
		tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function paintMenu(self, w, h)
	local tColors, tStates = Aeris.HUD.Colors, Aeris.Police.UI.Colors
	local iIcon = RY(ICON_SIZE)
	local iGlyph = iIcon * 0.45
	local iCX, iCY = RY(PAD) + iIcon / 2, RY(HEADER_H) / 2
	local iX = RY(PAD + ICON_SIZE + 12)
	local sTitleFont = Aeris:Font(20, "Bold")

	Aeris.Admin.PaintHudCard(w, h)
	Argon.RNDX.DrawCircle(iCX, iCY, iIcon, tColors.Brand)
	Argon.RNDX.DrawMaterial(0, iCX - iGlyph / 2, iCY - iGlyph / 2, iGlyph, iGlyph, color_white,
		Argon:Material(MAT_ICON))
	draw.SimpleText("Mode staff", sTitleFont, iX, iCY - RY(11), tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local iPillX = iX + Argon:GetTextWidth("Mode staff", sTitleFont) + RY(10)
	Aeris.Admin.DrawPill("En service", iPillX + Aeris.Admin.GetPillWidth("En service"), iCY - RY(12),
		tStates.greenSoft, tStates.green)

	local iOnDuty, iStaffCount = Aeris.Admin:GetStaffCount()
	draw.SimpleText("Staffs en service : " .. iOnDuty .. "/" .. iStaffCount, Aeris:Font(15, "Medium"), iX,
		iCY + RY(12), tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if not self.Content:IsVisible() then paintHint() end
end

local function thinkMenu(self)
	local bHeld = input.IsKeyDown(getBind())
	if bHeld then
		gui.EnableScreenClicker(true)
		Aeris.Admin.CanHideCursor = true
	elseif Aeris.Admin.CanHideCursor then
		gui.EnableScreenClicker(false)
		Aeris.Admin.CanHideCursor = false
	end

	self.Content:SetVisible(bHeld)
	self:SetTall(RY(HEADER_H) + (bHeld and self.Content:GetTall() + RY(PAD - BUTTON_GAP) or RY(HINT_H)))
	self:SetPos(RY(CARD_X), getMenuY())
end

function Aeris.Admin:OpenMenu()
	if IsValid(self.vMainMenu) then
		self.vMainMenu:Remove()
	end

	local vFrame = vgui.Create("EditablePanel")
	self.vMainMenu = vFrame
	vFrame:SetWide(RY(CARD_W))
	vFrame.Paint = paintMenu
	vFrame.Think = thinkMenu

	local vSettings = Aeris.Settings.UI.AddIconButton(vFrame, MAT_SETTINGS, RY(SETTINGS_SIZE), RY(18))
	vSettings:SetPos(RY(CARD_W - PAD - SETTINGS_SIZE), RY((HEADER_H - SETTINGS_SIZE) / 2))
	vSettings.DoClick = function()
		Aeris.Admin:OpenSettings()
	end

	local vContent = vFrame:Add("DPanel")
	vFrame.Content = vContent
	vContent:SetPos(RY(PAD), RY(HEADER_H))
	vContent:SetWide(RY(CARD_W - PAD * 2))
	vContent:SetPaintBackground(false)

	self:CreateActionsList(vContent)
	thinkMenu(vFrame)
end

