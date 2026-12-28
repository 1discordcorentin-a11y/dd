-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/toolbar.lua
local Academy = Aeris.Academy
local UI = Academy.UI
local Pen = Academy.Pen
local CFG = Academy.Config
local cColors = UI.Colors

local BUTTON, GAP, PAD = 50, 6, 10
local BAR_H = BUTTON + PAD * 2
local CHALK_W = 26
local BAR_MARGIN = 26
local HINT_COLOR = Color(255, 255, 255, 235)
local HINT_SHADOW = Color(0, 0, 0, 190)

local TOOLS = {
	{id = "chalk", icon = "craie", name = "Craie"},
	{id = "line", icon = "regle", name = "Règle (Maj : angle droit)"},
	{id = "text", icon = "texte", name = "Texte au clavier"},
	{id = "brush", icon = "brosse", name = "Brosse"},
}

local HINTS = {
	chalk = "Dessinez à main levée",
	line = "Cliquez, tirez, relâchez : trait droit",
	text = "Cliquez où écrire, tapez, puis Entrée. Maj + Entrée : nouvelle ligne",
	brush = "Passez la brosse sur ce que vous voulez effacer",
	inspect = "Cliquez sur un trait pour savoir qui l'a tracé",
}

local vToolbar, vEntry

local function iconButton(vBar, sIcon, sName, fnSelected, fnClick, cIcon)
	local vButton = vBar:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(RY(BUTTON), RY(BUTTON))
	vButton.hover, vButton.selected = 0, 0
	vButton.Paint = function(self, w, h)
		local fStep = math.min(FrameTime() * 14, 1)
		self.hover = Lerp(fStep, self.hover, self:IsHovered() and 1 or 0)
		self.selected = Lerp(fStep, self.selected, fnSelected and fnSelected() and 1 or 0)
		if self.hover > 0.01 then
			Argon.RNDX.Draw(RY(12), 0, 0, w, h, ColorAlpha(cColors.soft, 255 * self.hover))
		end
		if self.selected > 0.01 then
			Argon.RNDX.Draw(RY(12), 0, 0, w, h, ColorAlpha(cColors.accent, 255 * self.selected))
		end
		UI.DrawIcon(sIcon, w / 2, h / 2, RY(30), (cIcon or cColors.navy):Lerp(color_white, self.selected))
	end
	vButton.DoClick = fnClick
	UI.Tooltip(vButton, sName)

	return vButton
end

local function chalkButton(vBar, iColor)
	local tColor = CFG.Colors[iColor]
	local cDark = tColor.color:Lerp(cColors.navy, 0.28)
	local vButton = vBar:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(RY(CHALK_W), RY(BUTTON))
	vButton.hover, vButton.lift = 0, 0
	vButton.Paint = function(self, w, h)
		local bSelected = Pen.color == iColor
		local fStep = math.min(FrameTime() * 14, 1)
		self.hover = Lerp(fStep, self.hover, self:IsHovered() and 1 or 0)
		self.lift = Lerp(fStep, self.lift, bSelected and 1 or self.hover * 0.4)

		local bClipping = DisableClipping(true)
		local fY = RY(9) - RY(14) * self.lift
		Argon.RNDX.Draw(RY(6), RY(4), fY, w - RY(8), h - RY(12), cDark)
		Argon.RNDX.Draw(RY(5), RY(5.5), fY + RY(1.5), w - RY(13), h - RY(15), tColor.color)
		if bSelected then
			Argon.RNDX.DrawCircle(w / 2, h + RY(2), RY(7), cColors.accent)
		end
		DisableClipping(bClipping)
	end
	vButton.DoClick = function()
		Pen.color = iColor
		if Pen.tool == "brush" or Pen.tool == "inspect" then Pen:SetTool("chalk") end
		Pen:RefreshText()
		Academy:FocusTextEntry()
	end
	UI.Tooltip(vButton, tColor.name)

	return vButton
end

local function sizeButton(vBar, iSize)
	local vButton = iconButton(vBar, "craie", "Taille " .. iSize, function() return Pen:GetSize() == iSize end, function()
		if not Pen.TOOLS[Pen.tool].sizes then return end

		Pen.sizes[Pen.tool] = iSize
		Pen:RefreshText()
		Academy:FocusTextEntry()
	end)
	vButton:SetWide(RY(36))
	vButton.Paint = function(self, w, h)
		local fStep = math.min(FrameTime() * 14, 1)
		self.hover = Lerp(fStep, self.hover, self:IsHovered() and 1 or 0)
		self.selected = Lerp(fStep, self.selected, Pen:GetSize() == iSize and 1 or 0)
		Argon.RNDX.Draw(RY(10), 0, RY(5), w, h - RY(10), ColorAlpha(cColors.soft, 255 * self.hover))
		Argon.RNDX.DrawCircle(w / 2, h / 2, RY(5 + iSize * 5), cColors.muted:Lerp(cColors.accent, self.selected))
	end

	return vButton
end

local function clearBoard()
	Aeris.Modals:CreateModal({
		title = "Tout effacer",
		content = "Le contenu sera gardé dans l'historique du tableau.",
		confirm = "Effacer",
		type = "two-choices",
		callback = function()
			if not Pen:IsActive() then return end

			net.Start("Aeris.Academy:Manage")
			net.WriteEntity(Pen.canvas.ent)
			net.WriteString("clear")
			net.SendToServer()
		end,
	})
end

local function addSeparator(vBar)
	local vLine = vBar:Add("DPanel")
	vLine:SetSize(RY(2), RY(BUTTON))
	vLine:SetMouseInputEnabled(false)
	vLine.Paint = function(_, w, h)
		surface.SetDrawColor(cColors.line)
		surface.DrawRect(0, RY(8), w, h - RY(16))
	end
end

local function buildBar(vScreen)
	local vBar = vScreen:Add("DPanel")
	local bManager = Academy:CanManage(LocalPlayer())

	for _, tTool in ipairs(TOOLS) do
		iconButton(vBar, tTool.icon, tTool.name, function() return Pen.tool == tTool.id end, function()
			Pen:SetTool(tTool.id)
		end)
	end
	if bManager then
		iconButton(vBar, "enquete", "Qui a écrit ?", function() return Pen.tool == "inspect" end, function()
			Pen:SetTool("inspect")
		end)
	end
	addSeparator(vBar)
	for iColor = 1, Academy.PLAYER_COLORS do
		chalkButton(vBar, iColor)
	end
	addSeparator(vBar)
	for iSize = 1, 3 do
		sizeButton(vBar, iSize)
	end
	addSeparator(vBar)
	iconButton(vBar, "annuler", "Annuler mon dernier trait (Ctrl + Z)", nil, function() Pen:Undo() end)
	if bManager then
		iconButton(vBar, "vider", "Tout effacer", nil, clearBoard, cColors.danger)
		iconButton(vBar, "classe", "Bureau du professeur", nil, function()
			Pen:CommitText()
			Academy:OpenDesk(Pen.canvas.ent)
		end, cColors.accent)
	end
	addSeparator(vBar)
	iconButton(vBar, "regard", "Écrire en marchant, au regard", nil, function() Pen:SetGaze(true) end)
	iconButton(vBar, "quitter", "Poser la craie (Échap)", nil, function() Pen:Close() end)

	local fX = RY(PAD)
	for _, vChild in ipairs(vBar:GetChildren()) do
		vChild:SetPos(fX, RY(PAD))
		fX = fX + vChild:GetWide() + RY(GAP)
	end
	vBar:SetSize(fX - RY(GAP) + RY(PAD), RY(BAR_H))
	vBar:SetPos((ScrW() - vBar:GetWide()) / 2, ScrH())
	vBar:MoveTo(vBar:GetX(), ScrH() - RY(BAR_H + BAR_MARGIN), 0.3, 0, 0.3)
	vBar.Paint = function(_, w, h)
		local bClipping = DisableClipping(true)
		Argon.RNDX.DrawShadows(RY(20), 0, RY(6), w, h, cColors.shadow, RY(14), RY(28))
		DisableClipping(bClipping)
		Argon.RNDX.Draw(RY(20), 0, 0, w, h, cColors.bar)
	end
end

local function onKey(iKey)
	if iKey == KEY_ESCAPE then
		gui.HideGameUI()
		if Pen.text then Pen:CancelText() else Pen:Close() end
	elseif iKey == KEY_Z and input.IsControlDown() then
		Pen:Undo()
	end
end

local function buildEntry(vScreen)
	vEntry = vScreen:Add("DTextEntry")
	vEntry:SetSize(1, 1)
	vEntry:SetPos(-10, -10)
	vEntry:SetMultiline(true)
	vEntry:SetAllowNonAsciiCharacters(true)
	vEntry.Paint = function() end
	vEntry.OnKeyCodeTyped = function(_, iKey)
		if iKey == KEY_ENTER and not input.IsShiftDown() then
			timer.Simple(0, function() Pen:CommitText() end)

			return true
		end
		onKey(iKey)
	end
	vEntry.OnTextChanged = function(self)
		Pen:SetText(self:GetText())
	end
end

function Academy:FocusTextEntry()
	if not IsValid(vEntry) then return end

	if Pen.text then
		if vEntry.owner ~= Pen.text then
			vEntry.owner = Pen.text
			vEntry:SetText(Pen.text.value)
		end
		vEntry:RequestFocus()
	else
		vEntry.owner = nil
		vEntry:SetText("")
		vToolbar:RequestFocus()
	end
end

function Academy:OpenToolbar()
	self:CloseToolbar()
	if Pen.gaze then return end

	vToolbar = vgui.Create("EditablePanel")
	vToolbar:SetSize(ScrW(), ScrH())
	vToolbar:MakePopup()
	vToolbar.Paint = function(_, w, h)
		draw.SimpleTextOutlined(
			HINTS[Pen.tool], Aeris:Font(21, "SemiBold"), w / 2, h - RY(BAR_H + BAR_MARGIN + 70), HINT_COLOR,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, HINT_SHADOW
		)
	end
	vToolbar.OnMousePressed = function(self, iButton)
		if iButton == MOUSE_LEFT then
			self:MouseCapture(true)
			Pen:Press()
		elseif iButton == MOUSE_MIDDLE or iButton == MOUSE_RIGHT then
			self:MouseCapture(true)
			self.pan = {gui.MousePos()}
		end
	end
	vToolbar.OnMouseReleased = function(self, iButton)
		self:MouseCapture(false)
		if iButton == MOUSE_LEFT then Pen:Release() else self.pan = nil end
	end
	vToolbar.OnMouseWheeled = function(_, iDelta)
		if input.IsControlDown() then Pen:ChangeSize(iDelta > 0 and 1 or -1) else Pen:Zoom(iDelta) end
	end
	vToolbar.OnKeyCodePressed = function(_, iKey) onKey(iKey) end
	vToolbar.Think = function(self)
		if input.IsKeyDown(KEY_ESCAPE) and gui.IsGameUIVisible() then onKey(KEY_ESCAPE) end
		self:SetCursor(Pen.pointer and Pen.tool ~= "text" and Pen.tool ~= "inspect" and "blank"
			or Pen.tool == "text" and Pen.pointer and "beam" or "arrow")
		if not self.pan then return end

		local iX, iY = gui.MousePos()
		local fScale = CFG.Canvas.width / ScrW() * math.max(Pen.zoom, 0.25)
		Pen:Pan((self.pan[1] - iX) * fScale, (self.pan[2] - iY) * fScale)
		self.pan = {iX, iY}
	end

	buildEntry(vToolbar)
	buildBar(vToolbar)
	self.vToolbar = vToolbar
end

function Academy:HasToolbar()
	return IsValid(vToolbar)
end

function Academy:CloseToolbar()
	if IsValid(vToolbar) then vToolbar:Remove() end
end

function Academy:RefreshToolbar()
	self:CloseToolbar()
	if Pen:IsActive() then self:OpenToolbar() end
end

local TOOL_NAMES = {chalk = "Craie", line = "Règle", brush = "Brosse", inspect = "Enquête", text = "Texte"}

hook.Add("HUDPaint", "aeris/academy/gaze-hud", function()
	if not Pen:IsActive() or not Pen.gaze then return end

	local iX, iY = ScrW() / 2, ScrH()
	local sTool = TOOL_NAMES[Pen.tool]
	local sHint = "Clic gauche : tracer     Molette : taille     Clic droit : outils     E : poser la craie"
	surface.SetFont(Aeris:Font(19, "SemiBold"))
	local fWidth = surface.GetTextSize(sHint) + RY(170)
	Argon.RNDX.Draw(RY(16), iX - fWidth / 2, iY - RY(78), fWidth, RY(48), cColors.bar)
	Argon.RNDX.DrawCircle(iX - fWidth / 2 + RY(28), iY - RY(54), RY(22),
		Pen.tool == "brush" and cColors.muted or CFG.Colors[Pen.color].color)
	Argon.RNDX.DrawCircleOutlined(iX - fWidth / 2 + RY(28), iY - RY(54), RY(22), cColors.navy, RY(1))
	UI.DrawText(sTool, 19, "Bold", iX - fWidth / 2 + RY(48), iY - RY(54), cColors.accent)
	UI.DrawText(sHint, 19, "SemiBold", iX + fWidth / 2 - RY(20), iY - RY(54), cColors.text, TEXT_ALIGN_RIGHT)

	if not Pen.pointer then
		UI.DrawText("Regardez le tableau", 19, "SemiBold", iX, iY - RY(100), HINT_COLOR, TEXT_ALIGN_CENTER)
	end
end)

hook.Add("HUDShouldDraw", "aeris/academy/clear-writing-hud", function(sName)
	if sName == "CHudGMod" and Pen:IsActive() and not Pen.gaze then return false end
end)

