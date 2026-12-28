-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/editor.lua
local Phone = Aeris.Phone
local CFG = Phone.Config.Editor
local Screen = Phone.Screen
local Editor = Phone.Editor
local D = Phone.Draw
local C = D.Colors

local PHOTO_TOP = 92
local BLACK = Color(10, 11, 16)
local TOOL = Color(255, 255, 255, 30)
local LEAVE_TIME = 3
local COLOR_Y, TOOL_Y, FIELD_Y = PHOTO_TOP + Editor.HEIGHT + 24, PHOTO_TOP + Editor.HEIGHT + 72,
	PHOTO_TOP + Editor.HEIGHT + 104

function Phone:OpenEditor(sName, tPage, bReplace)
	Editor:Open(sName)
	tPage = tPage or {}
	tPage.tool, tPage.color, tPage.size = "pen", 1, 2
	if bReplace then return Screen:Replace("editor", tPage) end

	Screen:Open("editor", tPage)
end

local function GetPointer()
	local tInput = Screen.tInput

	return math.Clamp(tInput.x, 0, Editor.WIDTH), math.Clamp(tInput.y - PHOTO_TOP, 0, Editor.HEIGHT)
end

local function UsePen(tPage, bHovered)
	local tInput = Screen.tInput
	local x, y = GetPointer()
	if tInput.pressed and bHovered then Editor:StartStroke(x, y, CFG.Colors[tPage.color], CFG.Brushes[tPage.size]) end
	if not Editor.tStroke then return end
	if not tInput.down then
		Editor.tStroke = nil
		return
	end

	Editor:ExtendStroke(x, y)
end

local function FindText(x, y)
	for i = #Editor.tItems, 1, -1 do
		local tItem = Editor.tItems[i]
		if tItem.text then
			local iX, iY, iW, iH = Editor:GetBounds(tItem)
			if x >= iX - 8 and y >= iY - 8 and x <= iX + iW + 8 and y <= iY + iH + 8 then return tItem end
		end
	end
end

local function MoveText(tPage, bHovered)
	local tInput = Screen.tInput
	local x, y = GetPointer()
	if tInput.pressed and bHovered then
		local tText = FindText(x, y)
		Editor.tSelected = tText
		tPage.drag = tText and {x = x - tText.x, y = y - tText.y}
	end

	if not tInput.down then tPage.drag = nil end
	if not tPage.drag or not Editor.tSelected then return end

	Editor.tSelected.x = math.Clamp(x - tPage.drag.x, 0, Editor.WIDTH)
	Editor.tSelected.y = math.Clamp(y - tPage.drag.y, 0, Editor.HEIGHT)
end

local function DrawPhoto(tPage)
	D.Image(Editor.mView, 0, PHOTO_TOP, Editor.WIDTH, Editor.HEIGHT)
	local bHovered = Screen:IsHovered(0, PHOTO_TOP, Editor.WIDTH, Editor.HEIGHT)
	if not Screen.bPassive then
		local fnTool = tPage.tool == "pen" and UsePen or MoveText
		fnTool(tPage, bHovered)
	end

	D.PushClip(0, PHOTO_TOP, Editor.WIDTH, Editor.HEIGHT)
	for _, tItem in ipairs(Editor.tItems) do
		if tItem.text then
			Editor:DrawText(tItem, D.Font(tItem.size, "Bold"), D.Px(D.ox), D.Px(PHOTO_TOP + D.oy), Screen.flScale)
		end
	end

	local tSelected = Editor.tSelected
	if tPage.tool == "text" and tSelected then
		local x, y, w, h = Editor:GetBounds(tSelected)
		D.Outline(8, x - 8, PHOTO_TOP + y - 6, w + 16, h + 12, C.white, 1.5)
	end
	D.PopClip()
end

local function DrawColors(tPage)
	for i, cColor in ipairs(CFG.Colors) do
		local x = 28 + (i - 1) * 43
		if Screen:Button("edit-color" .. i, x - 20, COLOR_Y - 20, 40, 40) then
			tPage.color = i
			if tPage.tool == "text" and Editor.tSelected then Editor.tSelected.color = cColor end
		end

		D.Circle(x, COLOR_Y, 26, cColor)
		D.Ring(x, COLOR_Y, tPage.color == i and 36 or 28, C.white, tPage.color == i and 2.5 or 1)
	end
end

local function DrawTools(tPage)
	for i, tTool in ipairs({{id = "pen", icon = "edit"}, {id = "text", icon = "text"}}) do
		local bActive = tPage.tool == tTool.id
		local cTool = bActive and C.accent or TOOL
		if D.IconButton("edit-" .. tTool.id, tTool.icon, 34 + (i - 1) * 52, TOOL_Y, 44, cTool) then
			tPage.tool = tTool.id
			Editor.tSelected = nil
		end
	end

	for i = 1, #CFG.Brushes do
		local x = 164 + (i - 1) * 46
		if Screen:Button("edit-size" .. i, x - 22, TOOL_Y - 22, 44, 44) then
			tPage.size = i
			if tPage.tool == "text" and Editor.tSelected then Editor.tSelected.size = CFG.TextSizes[i] end
		end

		local bActive = tPage.size == i
		if tPage.tool == "pen" then
			D.Circle(x, TOOL_Y, 4 + i * 6, bActive and C.accent or C.hint)
		else
			D.Text("A", 12 + i * 5, "Bold", x, TOOL_Y, bActive and C.accent or C.hint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	if tPage.tool == "text" and Editor.tSelected and D.IconButton("edit-remove", "trash", 366, TOOL_Y, 44, C.red) then
		Editor:Remove(Editor.tSelected)
	end
end

local function DrawTextField(tPage)
	if tPage.tool == "pen" then
		D.Text("Glissez sur la photo pour dessiner", 15, "Medium", 200, FIELD_Y + 23, C.hint, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		return
	end

	local sText, bSubmitted = D.Field("edit-text", 14, FIELD_Y, 318, 46, {
		placeholder = Editor.tSelected and "Glissez le texte pour le placer" or "Votre texte",
		max = CFG.MaxTextLength,
		color = C.card,
	})
	local bEmpty = string.Trim(sText) == ""
	local bClicked = D.IconButton("edit-add", "plus", 366, FIELD_Y + 23, 44, bEmpty and TOOL or C.accent)
	if bEmpty or not bClicked and not bSubmitted then return end

	Editor:AddText(string.Trim(sText), CFG.Colors[tPage.color], CFG.TextSizes[tPage.size])
	D.ClearField("edit-text")
	Screen:Blur()
end

local function DrawTop(tPage)
	if D.IconButton("back", "back", 28, 64, 40) then return Screen:Back() end

	D.Text("Modifier", 19, "SemiBold", 56, 64, C.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local bEmpty = Editor:IsEmpty()
	if D.IconButton("edit-undo", "undo", 240, 64, 40, nil, bEmpty and C.muted or C.white) and not bEmpty then
		Editor:Remove(Editor.tItems[#Editor.tItems])
	end

	if not D.TextButton("edit-save", "Enregistrer", 270, 44, 118, 40, bEmpty and TOOL or C.accent, C.white) then return end
	if bEmpty then return end

	Editor:Save(function(sName)
		Editor:Close()
		Screen:Replace("photo", {name = sName, sendTo = tPage.sendTo, onPick = tPage.onPick})
	end)
end

Phone:RegisterApp("editor", {
	Brightness = 1,
	Dark = true,
	OnBack = function(tPage)
		if Editor:IsEmpty() or (tPage.leave or 0) > CurTime() then return Editor:Close() end

		tPage.leave = CurTime() + LEAVE_TIME

		return true
	end,
	Draw = function(tPage)
		D.Background(BLACK)
		if not Editor.sName then
			if not Screen.bPassive then Screen:Close() end
			return
		end

		DrawPhoto(tPage)
		DrawTop(tPage)
		DrawColors(tPage)
		DrawTools(tPage)
		DrawTextField(tPage)
		if (tPage.leave or 0) < CurTime() then return end

		D.Box(15, 50, PHOTO_TOP + 10, 300, 32, C.veil)
		D.Text("Retour encore une fois pour tout annuler", 14, "SemiBold", 200, PHOTO_TOP + 26, C.white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
})

