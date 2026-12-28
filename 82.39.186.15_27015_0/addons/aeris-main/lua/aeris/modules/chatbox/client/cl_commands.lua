-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/client/cl_commands.lua
local COLOR_BACKGROUND = Color(238, 242, 251)
local COLOR_TITLE = Color(140, 140, 140)
local COLOR_ARGS = Color(160, 160, 160)
local COLOR_DESCRIPTION = Color(100, 100, 100)
local COLOR_GHOST = Color(184, 184, 184)
local COLOR_PRIMARY = Aeris.Chatbox.Config.Colors.primary
local COLOR_SELECTED = ColorAlpha(COLOR_PRIMARY, 255 * 0.1)
local COLOR_SHADOW = Color(0, 0, 0, 255 * 0.4)
local COMMANDS = Aeris.Chatbox.Config.Commands
local ENTRY_TEXT_INSET = 3
local LIST_TOP = 250
local RY, ChatFont = Aeris.Chatbox.Scale, Aeris.Chatbox.Font

local function GetLayout()
	return RY(32), RY(34), RY(10)
end

local function GetMaxRows(vFrame)
	local iRowH, iHeaderH, iPad = GetLayout()
	local iMargins = ScrH() * (LIST_TOP + Aeris.Chatbox.Config.ScreenMargin) / 1080

	return math.floor((ScrH() - iMargins - vFrame:GetTall() - iHeaderH - iPad * 2) / iRowH)
end

local function IsTypingName(sText)
	return sText:find("^[/!]%S*$") ~= nil
end

local function FilterCommands(sText)
	local tMatches = {}
	local sName = sText:lower():match("^[/!](%S*)")
	if not sName then return tMatches end

	local bTypingName = IsTypingName(sText)
	local bAnim = LocalPlayer():IsAnimCharacter()

	for _, tCommand in ipairs(COMMANDS) do
		if tCommand.anim and not bAnim then continue end

		local sCommand = tCommand.name:sub(2)
		if sCommand == sName or bTypingName and sCommand:StartWith(sName) then
			tMatches[#tMatches + 1] = tCommand
		end
	end

	return tMatches
end

function Aeris.Chatbox:FindCommand(sText)
	local sName = sText:lower():match("^[/!](%S+)")
	if not sName then return end

	for _, tCommand in ipairs(COMMANDS) do
		if tCommand.name:sub(2) == sName then return tCommand end
	end
end

function Aeris.Chatbox:CompleteCommand()
	local vCommands, vInput = self.vCommands, self.vInput
	if not IsValid(vCommands) or not IsValid(vInput) then return end

	vCommands:Refresh()

	local tCommand = vCommands.tMatches[vCommands.iSelected]
	if tCommand and IsTypingName(vInput:GetText()) then
		local sText = tCommand.args and tCommand.name .. " " or tCommand.name
		vInput:SetText(sText)
		vInput:SetCaretPos(#sText)
	end

	timer.Simple(0, function()
		if IsValid(vInput) then vInput:RequestFocus() end
	end)
end

function Aeris.Chatbox:MoveCommandSelection(iDirection)
	local vCommands = self.vCommands
	if not IsValid(vCommands) or self.iHistoryIndex ~= 0 then return false end

	vCommands:Refresh()

	local iCount = #vCommands.tMatches
	if iCount < 2 then return false end

	vCommands.iSelected = (vCommands.iSelected - 1 + iDirection) % iCount + 1

	return true
end

local function PaintCommands(vPanel, iW, iH)
	local tMatches = vPanel.tMatches
	local RNDX = Argon.RNDX
	if #tMatches == 0 or not RNDX then return end

	local iRowH, iHeaderH, iPad = GetLayout()
	local iTextX, iRight = iPad * 2, iW - iPad * 2

	DisableClipping(true)
	RNDX.DrawShadows(RY(8), 0, RY(4), iW, iH, COLOR_SHADOW, RY(10), RY(20))
	DisableClipping(false)
	RNDX.Draw(RY(8), 0, 0, iW, iH, COLOR_BACKGROUND)

	draw.SimpleText("COMMANDES", ChatFont(14, "Bold"), iTextX, iHeaderH / 2, COLOR_TITLE, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)

	if vPanel.bTypingName then
		draw.SimpleText("Tab pour compléter", ChatFont(13, "Medium"), iRight, iHeaderH / 2, COLOR_TITLE,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local sNameFont, sSmallFont = ChatFont(16, "Bold"), ChatFont(14, "Medium")

	for i = vPanel.iFirst, vPanel.iFirst + vPanel.iRows - 1 do
		local tCommand = tMatches[i]
		local iRowY = iHeaderH + (i - vPanel.iFirst) * iRowH
		local iCY = iRowY + iRowH / 2

		if i == vPanel.iSelected then
			RNDX.Draw(RY(4), iPad, iRowY, iW - iPad * 2, iRowH, COLOR_SELECTED)
		end

		local iNameW = draw.SimpleText(tCommand.name, sNameFont, iTextX, iCY, COLOR_PRIMARY, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)

		if tCommand.args then
			draw.SimpleText(tCommand.args, sSmallFont, iTextX + iNameW + RY(8), iCY, COLOR_ARGS, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
		end

		draw.SimpleText(tCommand.description, sSmallFont, iRight, iCY, COLOR_DESCRIPTION, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_CENTER)
	end

	if vPanel.iRows == #tMatches then return end

	local iTrackH = vPanel.iRows * iRowH
	RNDX.Draw(RY(2), iW - RY(7), iHeaderH + iTrackH * (vPanel.iFirst - 1) / #tMatches, RY(4),
		iTrackH * vPanel.iRows / #tMatches, COLOR_GHOST)
end

local function PaintGhost(vInput, _, iH)
	local vCommands = Aeris.Chatbox.vCommands
	if not IsValid(vCommands) or not vCommands.bTypingName then return end

	local sText = vInput:GetText()
	local tCommand = vCommands.tMatches[vCommands.iSelected]
	if #sText < 2 or not tCommand or not tCommand.name:StartWith(sText:lower()) then return end

	local sGhost = tCommand.name:sub(#sText + 1)
	if tCommand.args then
		sGhost = sGhost .. " " .. tCommand.args
	end

	local sFont = vInput:GetFont()
	surface.SetFont(sFont)
	draw.SimpleText(sGhost, sFont, ENTRY_TEXT_INSET + surface.GetTextSize(sText) + RY(2), iH / 2, COLOR_GHOST,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function Aeris.Chatbox:CreateCommandList(vFrame, vInput)
	if IsValid(self.vCommands) then self.vCommands:Remove() end

	local vPanel = vgui.Create("EditablePanel")
	self.vCommands = vPanel
	vPanel.tMatches = {}
	vPanel.iSelected = 1
	vPanel.iFirst = 1
	vPanel.iRows = 0
	vPanel:SetSize(vFrame:GetWide(), 0)
	vPanel:SetCursor("hand")
	vPanel:SetMouseInputEnabled(false)

	vPanel.Refresh = function(vSelf)
		local sText = vInput:GetText()
		if sText == vSelf.sText then return end

		local iRowH, iHeaderH, iPad = GetLayout()
		vSelf.sText = sText
		vSelf.tMatches = FilterCommands(sText)
		vSelf.bTypingName = IsTypingName(sText)
		vSelf.iSelected = 1
		vSelf.iFirst = 1

		local iCount = #vSelf.tMatches
		vSelf.iRows = math.min(iCount, GetMaxRows(vFrame))
		vSelf:SetMouseInputEnabled(iCount > 0)
		vSelf:SetTall(iCount > 0 and iHeaderH + vSelf.iRows * iRowH + iPad or 1)
	end

	vPanel.Think = function(vSelf)
		if not IsValid(vFrame) or not IsValid(vInput) or Aeris.Chatbox.vFrame ~= vFrame then
			vSelf:Remove()
			return
		end

		vSelf:Refresh()
		vSelf.iFirst = math.Clamp(vSelf.iFirst, vSelf.iSelected - vSelf.iRows + 1, vSelf.iSelected)
		vSelf:SetAlpha(vFrame:GetAlpha())
		vSelf:SetPos(vFrame:GetX(), vFrame:GetY() - vSelf:GetTall() - RY(10))
	end

	vPanel.GetRowAt = function(vSelf, iY)
		local iRowH, iHeaderH = GetLayout()
		local iRow = math.floor((iY - iHeaderH) / iRowH) + 1

		return iRow >= 1 and iRow <= vSelf.iRows and vSelf.iFirst + iRow - 1
	end

	vPanel.OnMouseWheeled = function(_, iDelta)
		return Aeris.Chatbox:MoveCommandSelection(-iDelta)
	end

	vPanel.OnCursorMoved = function(vSelf, _, iY)
		vSelf.iSelected = vSelf:GetRowAt(iY) or vSelf.iSelected
	end

	vPanel.OnMousePressed = function(vSelf, iCode)
		local _, iY = vSelf:CursorPos()
		local iRow = vSelf:GetRowAt(iY)
		if iCode == MOUSE_LEFT and iRow then
			vSelf.iSelected = iRow
		end

		Aeris.Chatbox:CompleteCommand()
	end

	vPanel.Paint = PaintCommands
	vInput.PaintOver = PaintGhost
end

