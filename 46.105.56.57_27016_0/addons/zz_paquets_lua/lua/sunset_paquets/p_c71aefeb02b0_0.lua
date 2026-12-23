-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_c71aefeb02b0.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/lib_sui/lua/","sui/vgui/sui_panel.lua",[=[
local PANEL = {}

sui.scaling_functions(PANEL)

function PANEL:Init()
	self:ScaleInit()
end

sui.register("Panel", PANEL, "Panel")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_property_sheet.lua",[=[
local draw = draw
local surface = surface
local vgui = vgui

local TYPE_MATERIAL = TYPE_MATERIAL

local RealFrameTime = RealFrameTime
local IsValid = IsValid
local Lerp = Lerp
local pairs = pairs
local TypeID = TypeID

local TDLib_Classes = sui.TDLib.LibClasses
local TextColor = TDLib_Classes.TextColor
local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local PROPERTY_SHEET_FONT = SUI.CreateFont("PropertySheet", "Roboto Regular", 18)

local PANEL = {}

AccessorFunc(PANEL, "m_FontName", "Font", FORCE_STRING)

function PANEL:Init()
	self.tabs = {}

	self:SetFont(PROPERTY_SHEET_FONT)

	local tab_scroller = self:Add("DHorizontalScroller")
	tab_scroller:Dock(TOP)

	self.tabs_tall = 26
	self.tab_scroller = tab_scroller

	self:ScaleChanged()
	SUI.OnScaleChanged(self, self.ScaleChanged)
end

function PANEL:ScaleChanged()
	self.tab_scroller:SetTall(SUI.Scale(self.tabs_tall))

	for k, v in pairs(self.tab_scroller.Panels) do
		if v:IsValid() then
			if v.Material then
				v:SetWide(self.tab_scroller:GetTall())
			else
				v:SizeToContentsX()
			end
		end
	end

	self:InvalidateLayout(true)
end

function PANEL:Paint(w, h)
	self:RoundedBox("Background", 1, 0, 0, w, self.tab_scroller:GetTall(), SUI.GetColor("property_sheet_bg"))
end

function PANEL:PaintOver(w, h)
	local active_tab = self:GetActiveTab()
	if not IsValid(active_tab) then return end

	local tab_scroller = self.tab_scroller
	local offset = tab_scroller:GetTall() - SUI.Scale(1)

	local x = active_tab:LocalToScreen(0) - self:LocalToScreen(0)

	if not self.activeTabX then
		self.activeTabX = x
		self.activeTabW = active_tab:GetWide()
	end

	local delta = RealFrameTime() * 6
	if delta then
		self.activeTabX = Lerp(delta, self.activeTabX, x)
		self.activeTabW = Lerp(delta, self.activeTabW, active_tab:GetWide())
	end

	self:RoundedBox("Background2", 1, self.activeTabX, tab_scroller.y + offset, self.activeTabW, SUI.Scale(1), SUI.GetColor("property_sheet_tab_active"))
end

local tab_Paint = function(s, w, h)
	s.circle_click_color = SUI.GetColor("property_sheet_tab_click")
	if s.property_sheet:GetActiveTab() == s then
		TextColor(s, SUI.GetColor("property_sheet_tab_active"))
	else
		TextColor(s, SUI.GetColor("property_sheet_tab"))
	end
end

local tab_DoClick = function(s)
	s.parent:SetActiveTab(s)
end

local image_paint = function(s, w, h)
	surface.SetDrawColor(color_white)
	surface.SetMaterial(s.Material)
	surface.DrawTexturedRectRotated(w * 0.5, h * 0.5, w - 10, h - 10, 0)
end

function PANEL:AddSheet(name, load_func)
	local tab = vgui.Create("DButton")
	if TypeID(name) == TYPE_MATERIAL then
		tab:SetText("")
		tab.Material = name
		tab.Paint = image_paint
		tab:SetWide(self.tab_scroller:GetTall())
	else
		tab:SetFont(self:GetFont())
		tab:SetText(name)
		tab:SetTextInset(10, 0)
		tab:SizeToContentsX()

		tab.Paint = tab_Paint
	end

	tab.parent = self
	tab.DoClick = tab_DoClick

	tab.load_func = load_func
	tab.property_sheet = self

	tab.On = TDLib_Classes.On
	TDLib_Classes.CircleClick(tab)

	self.tab_scroller:AddPanel(tab)

	if not self:GetActiveTab() then
		self:SetActiveTab(tab)
	end

	table.insert(self.tabs, tab)

	return tab
end

function PANEL:GetActiveTab()
	return self.active_tab
end

function PANEL:SetActiveTab(new_tab)
	if IsValid(new_tab) and not IsValid(new_tab.panel) then
		local panel = new_tab.load_func(self)
		panel:SetParent(self)
		panel:SetVisible(false)

		panel.tab = new_tab
		new_tab.panel = panel
	end

	if self.active_tab and IsValid(self.active_tab.panel) then
		self.active_tab.panel:SetVisible(false)
	end

	if IsValid(new_tab) then
		new_tab.panel:SetVisible(true)
	end

	self.active_tab = new_tab
end

sui.register("PropertySheet", PANEL, "EditablePanel")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_query_box.lua",[=[
local ScrW, ScrH = ScrW, ScrH
local DisableClipping = DisableClipping
local SetDrawColor = surface.SetDrawColor
local DrawRect = surface.DrawRect
local BlurPanel = sui.TDLib.BlurPanel
local lerp_color = sui.lerp_color

local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local GetColor = SUI.GetColor

local PANEL = {}

function PANEL:SetCallback(callback)
	self.callback = callback
end

function PANEL:Init()
	self:SetSize(0, 0)

	local bottom = self:Add("Panel")
	bottom:Dock(BOTTOM)
	bottom:DockMargin(4, 10, 4, 4)
	bottom:SetZPos(100)

	local save = bottom:Add(NAME .. ".Button")
	save:SetText("SAVE")
	save:Dock(RIGHT)
	save:SetEnabled(false)
	self.save = save

	function save.DoClick()
		self.callback()
		self:Remove()
	end

	local cancel = bottom:Add(NAME .. ".Button")
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, 4, 0)
	cancel:SetContained(false)
	cancel:SetColors(GetColor("query_box_cancel"), GetColor("query_box_cancel_text"))
	cancel:SetText("CANCEL")
	self.cancel = cancel

	function cancel.DoClick()
		self:Remove()
	end

	bottom:SetSize(save:GetWide() * 2 + 4, SUI.Scale(30))

	local body = self:Add("Panel")
	body:Dock(FILL)
	body:DockMargin(4, 4, 4, 4)
	body:DockPadding(3, 3, 3, 3)
	body:InvalidateLayout(true)
	body:InvalidateParent(true)

	local added = 1
	function body.OnChildAdded(s, child)
		added = added + 1
		child:Dock(TOP)
		child:SetZPos(added)
		child:InvalidateLayout(true)
		s:InvalidateLayout(true)
	end
	self.body = body

	function self:Add(name)
		return body:Add(name)
	end

	local old_Paint = self.Paint
	local trans = Color(0, 0, 0, 0)
	local new_col = Color(70, 70, 70, 100)
	function self:Paint(w, h)
		lerp_color(trans, new_col)

		local x, y = self:LocalToScreen(0, 0)
		DisableClipping(true)
			BlurPanel(self)
			SetDrawColor(trans)
			DrawRect(x * -1, y * -1, ScrW(), ScrH())
		DisableClipping(false)

		old_Paint(self, w, h)
	end
end

function PANEL:ChildrenHeight()
	local body = self.body

	self.header:InvalidateLayout(true)
	local height = self.header:GetTall()

	body:InvalidateLayout(true)
	self:InvalidateLayout(true)
	height = height + select(2, body:ChildrenSize())

	height = height + SUI.Scale(30) + 14 + 6

	return height
end

function PANEL:Paint(w, h)
	if GetColor("frame_blur") then
		BlurPanel(self)
	end

	self:RoundedBox("Background", 8, 0, 0, w, h, GetColor("query_box_bg"))
end

function PANEL:Done()
	self:InvalidateChildren(true)

	self.size_to_children = function()
		local h = self:ChildrenHeight()
		self:RealSetSize(self:GetWide(), h)
		self.real_h = h
	end

	self:Center()
	self:MakePopup()
	self:DoModal(true)

	timer.Simple(0.08, function()
		self:AddAnimations(self:GetWide(), self:ChildrenHeight(), true)
	end)
end

sui.register("QueryBox", PANEL, NAME .. ".Frame")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_scroll_panel.lua",[=[
local math = math
local table = table

local pairs = pairs

local TDLib = sui.TDLib
local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name
local RoundedBox = sui.TDLib.LibClasses.RoundedBox

local Panel = {}

AccessorFunc(Panel, "m_bFromBottom", "FromBottom", FORCE_BOOL)
AccessorFunc(Panel, "m_bVBarPadding", "VBarPadding", FORCE_NUMBER)

Panel:SetVBarPadding(0)

Panel.NoOverrideClear = true

-- VBar
local starting_scroll_speed = 3

local vbar_OnMouseWheeled = function(s, delta)
	s.scroll_speed = s.scroll_speed + 20 * 0.012 --[[ slowly increase scroll speed ]]
	s:AddScroll(delta * -s.scroll_speed)
end

-- default set scroll clamps amount
local vbar_SetScroll = function(s, amount)
	if not s.Enabled then s.Scroll = 0 return end

	s.scroll_target = amount
	s:InvalidateLayout()
end

-- ¯\_(ツ)_/¯ https://github.com/Facepunch/garrysmod/blob/cd3d894288b847e3d081570129963d4089e36261/garrysmod/lua/vgui/dvscrollbar.lua#L234
local vbar_OnCursorMoved = function(s, _, y)
	if s.Dragging then
		y = y - s.HoldPos
		y = y / (s:GetTall() - s:GetWide() * 2 - s.btnGrip:GetTall())
		s.scroll_target = y * s.CanvasSize
	end
end

local vbar_Think = function(s)
	local frame_time = RealFrameTime() * 17
	local scroll_target = s.scroll_target

	s.Scroll = Lerp(frame_time, s.Scroll, scroll_target)

	if not s.Dragging then
		s.scroll_target = Lerp(frame_time, scroll_target, math.Clamp(scroll_target, 0, s.CanvasSize))
	end

	-- now start slowing it down!!!
	s.scroll_speed = Lerp(frame_time / 10, s.scroll_speed, starting_scroll_speed)
end

local vbar_Paint = function(s, w, h)
	TDLib.RoundedBox(s.vertices, 3, 0, 0, w, h, SUI.GetColor("scroll"))
end

local vbarGrip_Paint = function(s, w, h)
	TDLib.RoundedBox(s.vertices, 3, 0, 0, w, h, SUI.GetColor("scroll_grip"))
end

local vbar_PerformLayout = function(s, w, h)
	local scroll = s:GetScroll() / s.CanvasSize
	local bar_size = math.max(s:BarScale() * h, 10)

	local track = (h - bar_size) + 1
	scroll = scroll * track

	s.btnGrip.y = scroll
	s.btnGrip:SetSize(w, bar_size)
end
--

function Panel:Init()
	local canvas = self:GetCanvas()
	canvas:SUI_TDLib()

	local children = {}
	function canvas:OnChildAdded(child)
		table.insert(children, child)
	end
	function canvas:OnChildRemoved(child)
		for i = 1, #children do
			local v = children[i]
			if v == child then
				table.remove(children, i)
				return
			end
		end
	end
	canvas.GetChildren = function()
		return children
	end
	canvas.children = children

	local vbar = self.VBar
	vbar:SetHideButtons(true)
	vbar.btnUp:SetVisible(false)
	vbar.btnDown:SetVisible(false)

	vbar.vertices = {}
	vbar.scroll_target = 0
	vbar.scroll_speed = starting_scroll_speed

	vbar.OnMouseWheeled = vbar_OnMouseWheeled
	vbar.SetScroll = vbar_SetScroll
	vbar.OnCursorMoved = vbar_OnCursorMoved
	vbar.Think = vbar_Think
	vbar.Paint = vbar_Paint
	vbar.PerformLayout = vbar_PerformLayout

	vbar.btnGrip.vertices = {}
	vbar.btnGrip.Paint = vbarGrip_Paint

	self:ScaleChanged()
	SUI.OnScaleChanged(self, self.ScaleChanged)
end

function Panel:OnChildAdded(child)
	self:AddItem(child)
	self:ChildAdded(child)
end

function Panel:ChildAdded()
end

function Panel:ScaleChanged()
	local w = SUI.Scale(4)

	self.VBar:SetWide(w)
	self.VBar.btnDown:SetSize(w, 0)
	self.VBar.btnUp:SetSize(w, 0)
end

function Panel:Paint(w, h)
	local outline = SUI.GetColor("scroll_panel_outline")
	if outline then
		TDLib.DrawOutlinedBox(3, 0, 0, w, h, SUI.GetColor("scroll_panel"), outline, 1)
	else
		RoundedBox(self, "Background", 3, 0, 0, w, h, SUI.GetColor("scroll_panel"))
	end
end

function Panel:ScrollToBottom()
	local vbar = self.VBar
	for k, anim in pairs(vbar.m_AnimList or {}) do
		anim:Think(vbar, 1)
		vbar.m_AnimList[k] = nil
	end

	self:InvalidateParent(true)
	self:InvalidateChildren(true)

	vbar:SetScroll(vbar.CanvasSize)
end

function Panel:PerformLayoutInternal(w, h)
	w = w or self:GetWide()
	h = h or self:GetTall()

	local canvas = self.pnlCanvas

	self:Rebuild()

	local vbar = self.VBar
	vbar:SetUp(h, canvas:GetTall())

	if vbar.Enabled then
		w = w - vbar:GetWide() - self.m_bVBarPadding
	end

	canvas:SetWide(w)

	self:Rebuild()
end

function Panel:Think()
	local canvas = self.pnlCanvas

	local vbar = self.VBar
	if vbar.Enabled then
		canvas.y = -vbar.Scroll
	else
		if self:GetFromBottom() then
			canvas._y = Lerp(10 * RealFrameTime(), canvas._y or canvas.y, self:GetTall() - canvas:GetTall())
		else
			canvas._y = Lerp(10 * RealFrameTime(), canvas._y or canvas.y, -vbar.Scroll)
		end
		canvas.y = canvas._y
	end
end

sui.register("ScrollPanel", Panel, "DScrollPanel")
]=])
A("addons/lib_sui/lua/","sui/vgui/sui_slider.lua",[=[
local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name
local TDLib = sui.TDLib

local Panel = {}

sui.scaling_functions(Panel)

AccessorFunc(Panel, "m_bValue", "Value", FORCE_NUMBER)
AccessorFunc(Panel, "m_bMin", "Min", FORCE_NUMBER)
AccessorFunc(Panel, "m_bMax", "Max", FORCE_NUMBER)
AccessorFunc(Panel, "m_bDecimals", "Decimals", FORCE_NUMBER)


AccessorFunc(Panel, "m_fSlideX", "SlideX")
AccessorFunc(Panel, "m_fSlideY", "SlideY")

AccessorFunc(Panel, "m_iLockX", "LockX")
AccessorFunc(Panel, "m_iLockY", "LockY")

AccessorFunc(Panel, "Dragging", "Dragging")

function Panel:Init()
	self:ScaleInit()

	self:SetSlideX(0.5)
	self:SetSlideY(0.5)

	self:SetMouseInputEnabled(true)
	self:SetMin(0)
	self:SetMax(10)
	self:SetValue(1)
	self:SetDecimals(1)

	self:SetSize(100, 12)

	self.rounded_box = {}

	self.Knob = vgui.Create("DButton", self)
	self.Knob:SetText("")
	self.Knob:SetSize(15, 15)
	self.Knob:NoClipping(true)
	self.Knob.Paint = self.KnobPaint
	self.Knob.OnCursorMoved = function(panel, x, y)
		x, y = panel:LocalToScreen(x, y)
		x, y = self:ScreenToLocal(x, y)
		self:OnCursorMoved(x, y)
	end
	self.Knob.circle = {}

	self:SetLockY(0.5)
end

function Panel:IsEditing()
	return self.Dragging or self.Knob.Depressed
end

function Panel:SetEnabled(b)
	self.Knob:SetEnabled(b)
	FindMetaTable("Panel").SetEnabled(self, b) -- There has to be a better way!
end

function Panel:OnCursorMoved(x, y)
	if (not self.Dragging and not self.Knob.Depressed) then return end

	local w, h = self:GetSize()
	local iw, ih = self.Knob:GetSize()

	w = w - iw
	h = h - ih

	x = x - iw * 0.5
	y = y - ih * 0.5

	x = math.Clamp(x, 0, w) / w
	y = math.Clamp(y, 0, h) / h

	if self.m_iLockX then x = self.m_iLockX end
	if self.m_iLockY then y = self.m_iLockY end

	x, y = self:TranslateValues(x, y)

	self:SetSlideX(x)
	self:SetSlideY(y)

	self:InvalidateLayout()
end

function Panel:OnMousePressed(mcode)
	if not self:IsEnabled() then return true end

	-- When starting dragging with not pressing on the knob.
	self.Knob.Hovered = true

	self:SetDragging(true)
	self:MouseCapture(true)

	local x, y = self:CursorPos()
	self:OnCursorMoved(x, y)
end

function Panel:OnMouseReleased(mcode)
	-- This is a hack. Panel.Hovered is not updated when dragging a panel (Source's dragging, not Lua Drag'n'drop)
	self.Knob.Hovered = vgui.GetHoveredPanel() == self.Knob

	self:SetDragging(false)
	self:MouseCapture(false)
end

function Panel:SetMinMax(min, max)
	self:SetMin(min)
	self:SetMax(max)
end

function Panel:TranslateValues(x, y)
	self:SetValue(self:GetMin() + (x * self:GetRange()))
	return self:GetFraction(), y
end

function Panel:GetFraction()
	return (self:GetValue() - self:GetMin()) / self:GetRange()
end

function Panel:SetValue(val)
	val = math.Clamp(val, self:GetMin(), self:GetMax())
	val = math.Round(val, self:GetDecimals())

	self.m_bValue = val
	self:SetSlideX((val - self:GetMin()) / self:GetRange())

	self:OnValueChanged(val)
end

function Panel:OnValueChanged(val)
end

function Panel:GetRange()
	return self:GetMax() - self:GetMin()
end

function Panel:Paint(w, h)
	local _h = SUI.Scale(2)
	TDLib.RoundedBox(self.rounded_box, 3, 0, h / 2 - _h / 2, w, _h, SUI.GetColor("slider_track"))
end

function Panel:KnobPaint(w, h)
	if self.Depressed then
		TDLib.DrawCircle(self.circle, w / 2, h / 2, h / 1.1, SUI.GetColor("slider_pressed"))
	elseif self.Hovered then
		TDLib.DrawCircle(self.circle, w / 2, h / 2, h / 1.1, SUI.GetColor("slider_hover"))
	end

	TDLib.DrawCircle(self.circle, w / 2, h / 2, h / 2, SUI.GetColor("slider_knob"))
end

function Panel:PerformLayout(w, h)
	local knob_size = SUI.Scale(12)
	self.Knob:SetSize(knob_size, knob_size)

	w = w - knob_size
	h = h - knob_size
	self.Knob:SetPos((self.m_fSlideX or 0) * w, (self.m_fSlideY or 0) * h)
end

function Panel:SetSlideX(i)
	self.m_fSlideX = i
	self:InvalidateLayout()
end

function Panel:SetSlideY(i)
	self.m_fSlideY = i
	self:InvalidateLayout()
end

function Panel:GetDragging()
	return self.Dragging or self.Knob.Depressed
end

sui.register("Slider", Panel, "Panel")
]=])
A("addons/lib_sui/lua/","sui/vgui/sui_text_entry.lua",[=[
local sui = sui

local surface = surface
local utf8 = sui.utf8
local draw = draw
local math = math

local IsValid = IsValid
local tostring = tostring
local tonumber = tonumber

local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local GetColor = SUI.GetColor
local TEXT_ENTRY_FONT = SUI.CreateFont("TextEntry", "Roboto Regular", 16)

local Panel = {}

sui.scaling_functions(Panel)

AccessorFunc(Panel, "m_FontName", "Font", FORCE_STRING)
AccessorFunc(Panel, "m_Editable", "Editable", FORCE_BOOL)
AccessorFunc(Panel, "m_Placeholder", "Placeholder", FORCE_STRING)
AccessorFunc(Panel, "m_MaxChars", "MaxChars", FORCE_NUMBER)
AccessorFunc(Panel, "m_Numeric", "Numeric", FORCE_BOOL)
AccessorFunc(Panel, "m_NoBar", "NoBar", FORCE_BOOL)
AccessorFunc(Panel, "m_BarColor", "BarColor")
AccessorFunc(Panel, "m_Background", "Background")
AccessorFunc(Panel, "m_Radius", "Radius")
AccessorFunc(Panel, "m_NoEnter", "NoEnter")

Panel:SetRadius(3)

function Panel:Init()
	self:ScaleInit()

	self:SetupTransition("TextEntryReady", 0.9, function()
		return self:IsEditing() or self:GetBarColor() ~= nil
	end)

	self:SetUpdateOnType(true)
	self:SetCursor("beam")
	self:SetFont(TEXT_ENTRY_FONT)
	self:SetPlaceholder("Placeholder text")

	self:SetSize(200, 22)

	self.allowed_numeric_characters = "1234567890.-"

	self.history = {}
	self.history_pos = 1
	self.can_use_history = true

	self:OnScaleChange()
end

function Panel:SetCaretPos(pos)
	DTextEntry.SetCaretPos(self, math.Clamp(pos, 0, utf8.len(self:GetText())))
end

function Panel:SetValue(value)
	self:SetText(value)
	self:OnValueChange(value)
end

function Panel:AllowInput(ch)
	if self:CheckNumeric(ch) then return true end

	if sui.wspace_chs[ch] or sui.cntrl_chs[ch] then
		return true
	end

	local max_chars = self:GetMaxChars()
	if max_chars and #self:GetText() >= max_chars then
		surface.PlaySound("resource/warning.wav")
		return true
	end
end

function Panel:AddValue(v, i, j)
	local original_text = self:GetText()

	local start
	if i then
		start = original_text:sub(1, i)
	else
		start = utf8.sub(original_text, 1, self:GetCaretPos())
	end

	local text = start .. v
	local caret_pos = utf8.len(text)

	local _end
	if j then
		_end = original_text:sub(j)
	else
		_end = utf8.sub(original_text, utf8.len(start) + 1)
	end
	text = text .. _end

	local max_chars = self:GetMaxChars()
	if max_chars then
		text = text:sub(1, max_chars)
	end

	self:SetValue(text)
	self:SetCaretPos(caret_pos)
end

function Panel:OnKeyCodeTyped(code)
	if self.no_down then
		self.no_down = nil
		return
	end

	if code == KEY_UP or code == KEY_DOWN then
		if not self:UpdateFromHistory(code) then
			return true
		end

		local lines, caret_line = self:GetNumLines()

		if lines == 1 then
			return true
		end

		--
		-- this fixes a weird issue
		-- make the text entry has at least 2 lines, go up then go down, you won't be able to go up again
		--
		if code == KEY_DOWN and lines == caret_line + 1 then
			self.no_down = true
			gui.InternalKeyCodeTyped(KEY_DOWN)
		end
	end

	self:OnKeyCode(code)

	if code == KEY_ENTER then
		if IsValid(self.Menu) then
			self.Menu:Remove()
		end

		if not self:GetNoEnter() then
			self:FocusNext()
			self:OnEnter()
		end
	end
end

function Panel:DisallowFloats(disallow)
	if not isbool(disallow) then
		disallow = true
	end

	if disallow then
		self.allowed_numeric_characters = self.allowed_numeric_characters:gsub("%.", "", 1)
	elseif not self.allowed_numeric_characters:find(".", 1, true) then
		self.allowed_numeric_characters = self.allowed_numeric_characters .. "."
	end
end

function Panel:DisallowNegative(disallow)
	if not isbool(disallow) then
		disallow = true
	end

	if disallow then
		self.allowed_numeric_characters = self.allowed_numeric_characters:gsub("%-", "", 1)
	elseif not self.allowed_numeric_characters:find("-", 1, true) then
		self.allowed_numeric_characters = self.allowed_numeric_characters .. "-"
	end
end

function Panel:CheckNumeric(value)
	if not self:GetNumeric() then return false end

	if not self.allowed_numeric_characters:find(value, 1, true) then
		return true
	end

	local new_value = ""
	local current_value = tostring(self:GetText())

	local caret_pos = self:GetCaretPos()
	for i = 0, #current_value do
		new_value = new_value .. current_value:sub(i, i)
		if i == caret_pos then
			new_value = new_value .. value
		end
	end

	if #current_value ~= 0 and not tonumber(new_value) then
		return true
	end

	return false
end

function Panel:AddHistory(txt)
	if not txt or txt == "" then return end
	local history = self.history
	if history[#history] ~= txt then
		table.insert(history, txt)
	end
end

function Panel:UpdateFromHistory(code)
	if not self.can_use_history then return end

	local lines, caret_line = self:GetNumLines()

	if code == KEY_UP then
		if caret_line > 1 then return true end -- enable the caret to move up and down

		if self.history_pos <= 1 then return end

		self.history_pos = self.history_pos - 1
	elseif code == KEY_DOWN then
		if caret_line ~= lines then return true end

		if self.history_pos >= #self.history then
			self:SetValue("")
			self:SetCaretPos(0)
			self.history_pos = #self.history + 1
			return
		end

		self.history_pos = self.history_pos + 1
	end

	local text = self.history[self.history_pos]
	if not text then return end

	self:SetValue(text)
	self:SetCaretPos(utf8.len(text))
end

function Panel:OnTextChanged()
	self.history_pos = #self.history + 1

	local text = self:GetText()

	self.can_use_history = text == "" and true or false

	if self:GetUpdateOnType() then
		self:UpdateConvarValue()
		self:OnValueChange(text)
	end

	self:OnChange()
end

function Panel:OnScaleChange()
	self:InvalidateLayout()
	self:InvalidateLayout(true)
end

function Panel:Paint(w, h)
	self:RoundedBox("Background", self:GetRadius(), 0, 0, w, h, GetColor("text_entry_bg") or self:GetBackground())

	local text_entry_3 = GetColor("text_entry_3")

	if self:GetText() == "" then
		local old_text = self:GetText()
		self:SetText(self:GetPlaceholder())
		self:DrawTextEntryText(GetColor("text_entry_2"), text_entry_3, text_entry_3)
		self:SetText(old_text)
	else
		self:DrawTextEntryText(GetColor("text_entry"), text_entry_3, text_entry_3)
	end

	if not self:GetNoBar() then
		local bar_color = self:GetBarColor()

		self:RoundedBox("Bar1", 0, 0, h - 1, w, 1, GetColor("text_entry_bar_color"))

		local bar = math.Round(w * self.TextEntryReady)
		if bar > 0 then
			self:RoundedBox("Bar2", 0, (w / 2) - (bar / 2), h - 1, bar, 1, bar_color or text_entry_3)
		end
	end
end

-- https://github.com/ValveSoftware/source-sdk-2013/blob/0d8dceea4310fde5706b3ce1c70609d72a38efdf/mp/src/vgui2/vgui_controls/TextEntry.cpp#L969
function Panel:GetNumLines(wide)
	local num_lines = 1

	wide = wide or self:GetWide() - 2

	local char_width
	local x = 3

	local word_start_index = 1
	local word_start_len
	local word_length = 0
	local has_word = false
	local just_started_new_line = true
	local word_started_on_new_line = true

	local start_char = 1

	surface.SetFont(self:GetFont())

	local i = start_char
	local text, n = utf8.force(self:GetText())
	local caret_line = 0
	local caret_pos = self:GetCaretPos()
	local caret_i = 1
	while i <= n do
		local ch_len = utf8.char_bytes(text:byte(i))
		local ch = text:sub(i, i + ch_len - 1)

		if ch ~= " " then
			if not has_word then
				word_start_index = i
				word_start_len = ch_len
				has_word = true
				word_started_on_new_line = just_started_new_line
				word_length = 0
			end
		else
			has_word = false
		end

		char_width = surface.GetTextSize(ch)
		just_started_new_line = false

		if (x + char_width) >= wide then
			x = 3

			just_started_new_line = true
			has_word = false

			if word_started_on_new_line then
				num_lines = num_lines + 1
			else
				num_lines = num_lines + 1
				i = (word_start_index + word_start_len) - ch_len
			end

			word_length = 0
		end

		x = x + char_width
		word_length = word_length + char_width

		if caret_i == caret_pos then
			caret_line = num_lines
		end

		i = i + ch_len
		caret_i = caret_i + 1
	end

	return num_lines, caret_line
end

function Panel:SetCheck(func, col)
	function self:OnValueChange(text)
		if func(text) == false then
			self.valid = false
			self:SetBarColor(GetColor("close_hover"))
			self:SetNoEnter(true)
		else
			self.valid = true
			self:SetBarColor(col)
			self:SetNoEnter(false)
		end
	end
	self:SetValue(self:GetText())
end

sui.register("TextEntry", Panel, "DTextEntry")
]=])
A("addons/lib_sui/lua/","sui/vgui/sui_threegrid.lua",[=[
local math = math
local table = table
local ipairs = ipairs

local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local Panel = {}

AccessorFunc(Panel, "horizontalMargin", "HorizontalMargin", FORCE_NUMBER)
AccessorFunc(Panel, "verticalMargin", "VerticalMargin", FORCE_NUMBER)
AccessorFunc(Panel, "columns", "Columns", FORCE_NUMBER)
AccessorFunc(Panel, "Wide2", "Wide2", FORCE_NUMBER)

function Panel:Init()
	self:SetHorizontalMargin(0)
	self:SetVerticalMargin(0)
	self.Rows = {}
	self.Cells = {}
end

function Panel:AddCell(pnl)
	local cols = self:GetColumns()
	local idx = math.floor(#self.Cells / cols) + 1

	local rows = self.Rows[idx]
	if not rows then
		rows = self:CreateRow()
		self.Rows[idx] = rows
	end

	local margin = self:GetHorizontalMargin()

	local dockl, dockt, _, dockb = pnl:GetDockMargin()
	pnl:SetParent(rows)
	pnl:Dock(LEFT)
	pnl:DockMargin(dockl, dockt, #rows.Items + 1 < cols and self:GetHorizontalMargin() or 0, dockb)
	pnl:SetWide(((self:GetWide2() or self:GetWide()) - margin * (cols - 1)) / cols)

	table.insert(rows.Items, pnl)
	table.insert(self.Cells, pnl)

	self:CalculateRowHeight(rows)
end

function Panel:CreateRow()
	local row = self:Add("Panel")
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, self:GetVerticalMargin())
	row.Items = {}

	return row
end

function Panel:CalculateRowHeight(row)
	local height = 0

	for k, v in ipairs(row.Items) do
		local _, t, _, b = v:GetDockMargin()
		height = math.max(height, v:GetTall() + t + b)
	end

	row:SetTall(height)
end

function Panel:Skip()
	local cell = vgui.Create("Panel")
	self:AddCell(cell)
end

function Panel:CalculateRowHeights()
	for _, row in ipairs(self.Rows) do
		self:CalculateRowHeight(row)
	end
end

function Panel:Clear()
	for _, row in ipairs(self.Rows) do
		for _, cell in ipairs(row.Items) do
			cell:Remove()
		end

		row:Remove()
	end

	self.Cells, self.Rows = {}, {}
end

Panel.OnRemove = Panel.Clear
sui.register("ThreeGrid", Panel, NAME .. ".ScrollPanel")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_toggle_button.lua",[=[
local Lerp = Lerp
local FrameTime = FrameTime

local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name
local TDLib = sui.TDLib

local Panel = {}

sui.scaling_functions(Panel)

function Panel:Init()
	self:ScaleInit()

	local rounded_box = {}
	local switch_circle = {}
	function self:Paint(w, h)
		local is_checked = self:GetChecked()

		local _h = SUI.Scale(14)
		TDLib.RoundedBox(rounded_box, _h, 0, h / 2 - _h / 2, w, _h, is_checked and SUI.GetColor("toggle_button_active") or SUI.GetColor("toggle_button"))

		local size = h - 2
		do
			local pos = is_checked and (w - (size / 2)) or (h / 2 - 1)
			if self.pos then
				self.pos = Lerp(FrameTime() * 12, self.pos, pos)
			else
				self.pos = pos
			end
		end

		TDLib.DrawCircle(switch_circle, self.pos, h / 2, size / 2, is_checked and SUI.GetColor("toggle_button_switch_active") or SUI.GetColor("toggle_button_switch"))
	end

	self:SetSize(34, 20)
end

sui.register("ToggleButton", Panel, "DCheckBox")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_zbutton.lua",[=[
local draw = draw
local render = render

local TDLib = sui.TDLib
local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local lerp_color = sui.lerp_color
local contrast_color = sui.contrast_color

local BUTTON_FONT = SUI.CreateFont("Button", "Roboto Medium", 16)

local color_white = color_white
local color_transparent = Color(0, 0, 0, 0)

local PANEL = {}

AccessorFunc(PANEL, "m_Background", "Background")
AccessorFunc(PANEL, "m_bContained", "Contained", FORCE_BOOL)

sui.TDLib.Install(PANEL)
sui.scaling_functions(PANEL)

PANEL:ClearPaint()
PANEL:SetContained(true)

local Panel = FindMetaTable("Panel")
local SetMouseInputEnabled = Panel.SetMouseInputEnabled
local IsMouseInputEnabled = Panel.IsMouseInputEnabled
local SetCursor = Panel.SetCursor
local SetContentAlignment = Panel.SetContentAlignment
function PANEL:Init()
	self:ScaleInit()

	self.vertices, self.vertices_2 = {}, {}

	SetMouseInputEnabled(self, true)
	SetCursor(self, "hand")
	SetContentAlignment(self, 5)

	self:SetSize(90, 30)
	self:SetFont(BUTTON_FONT)

	self:CircleClick(nil, 7)

	self.OldPaint, self.Paint = self.Paint, self.Paint2

	self.cur_col = Color(0, 0, 0, 0)
end

function PANEL:SetEnabled(b)
	SetMouseInputEnabled(self, b)
end

function PANEL:IsEnabled()
	return IsMouseInputEnabled(self)
end

function PANEL:ContainedPaint(w, h)
	local enabled = self:IsEnabled()
	local col
	if enabled then
		col = self:GetBackground() or SUI.GetColor("button")
		self:SetTextColor(SUI.GetColor("button_text"))
	else
		col = SUI.GetColor("button_disabled")
		self:SetTextColor(SUI.GetColor("button_disabled_text"))
	end
	self:RoundedBox("Background", 4, 0, 0, w, h, col)

	if not enabled then return end

	self.circle_click_color = SUI.GetColor("button_click")

	if self.Hovered or self.Selected then
		self:RoundedBox("Hover", 4, 0, 0, w, h, SUI.GetColor("button_hover"))
	end
end

function PANEL:SetColors(hover_color, text_color)
	self.hover = hover_color
	self.text_color = text_color
end

function PANEL:Paint2(w, h)
	if self:GetContained() then
		self:ContainedPaint(w, h)
		self:OldPaint(w, h)
		return
	end

	render.ClearStencil()
	render.SetStencilEnable(true)

	render.SetStencilWriteMask(1)
	render.SetStencilTestMask(1)

	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(STENCILOPERATION_ZERO)
	render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
	render.SetStencilReferenceValue(1)

	TDLib.RoundedBox(self.vertices, 4, 0, 0, w, h, color_white)

	render.SetStencilFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
	render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilReferenceValue(1)

	local cur_col = self.cur_col
	if self.Selected then
		lerp_color(cur_col, SUI.GetColor("button2_selected"))
	elseif self.Hovered then
		lerp_color(cur_col, self.hover or SUI.GetColor("button2_hover"))
	else
		lerp_color(cur_col, color_transparent)
	end

	TDLib.RoundedBox(self.vertices_2, 4, 0, 0, w, h, cur_col)

	if self.text_color then
		self.circle_click_color = self.text_color
		self:SetTextColor(self.text_color)
	else
		local col = contrast_color(cur_col)
		self.circle_click_color = col
		self:SetTextColor(col)
	end

	self:OldPaint(w, h)

	render.SetStencilEnable(false)
	render.ClearStencil()
end

sui.register("Button", PANEL, NAME .. ".Label")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_zcollapse_category.lua",[=[
local sui = sui

local draw_material = sui.draw_material

local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local GetColor = SUI.GetColor

local RoundedBox = sui.TDLib.LibClasses.RoundedBox
local TextColor = sui.TDLib.LibClasses.TextColor

local TABS_FONT = SUI.CreateFont("CategoryListTabs", "Roboto Bold", 13)
local ITEMS_FONT = SUI.CreateFont("CategoryListItems", "Roboto Medium", 14)

local Panel = {}

local item_OnRemove = function(s)
	local parent = s.parent

	local items = parent.items
	for k, v in ipairs(items) do
		if v == s then
			table.remove(items, k)
			break
		end
	end

	if #items == 0 then
		local category = s.category
		category:Remove()
		parent.categories[category.name] = nil
	end
end

local item_DoClick = function(s)
	local parent = s.parent
	parent:select_item(s)
end

function Panel:Init()
	local categories = {}
	local items = {}

	self.categories = categories
	self.items = items

	self:SetVBarPadding(1)

	local get_category = function(name)
		local category = categories[name]
		if category then return category end

		local expanded = false

		category = self:Add("Panel")
		category:Dock(TOP)
		category:DockMargin(0, 0, 0, 3)
		category.name = name

		local header = category:Add("DButton")
		header:Dock(TOP)
		header:DockMargin(0, 0, 0, 3)
		header:SetFont(TABS_FONT)
		header:SetContentAlignment(4)
		header:SetTextInset(6, 0)
		header:SetText(name)
		header:SizeToContentsY(SUI.Scale(14))

		local cur_col
		local cur_col_text = Color(GetColor("collapse_category_header_text"):Unpack())
		function header:Paint(w, h)
			if expanded then
				cur_col = GetColor("collapse_category_header_active")
				cur_col_text = GetColor("collapse_category_header_text_active")
			elseif self.Hovered then
				cur_col = GetColor("collapse_category_header_hover")
				cur_col_text = GetColor("collapse_category_header_text_hover")
			else
				cur_col = GetColor("collapse_category_header")
				cur_col_text = GetColor("collapse_category_header_text")
			end

			RoundedBox(self, "Background", 3, 0, 0, w, h, cur_col)
			TextColor(self, cur_col_text)
		end

		local image = header:Add(NAME .. ".Image")
		image:Dock(FILL)
		image:SetImage("https://raw.githubusercontent.com/Srlion/Addons-Data/main/icons/sui/arrow.png")

		function image:Draw(w, h)
			local size = SUI.ScaleEven(10)
			draw_material(nil, w - (size / 2) - 6, h / 2, size, cur_col_text, expanded and 180)
		end

		local current_h
		function category.RefreshHeight()
			local h
			if expanded then
				local _
				_, h = category:ChildrenSize()
				if self.searching and h == header:GetTall() then
					h = 0
				end
			else
				h = header:GetTall()
			end

			if current_h == h then return end

			if h > 0 then
				category:SetVisible(true)
			end

			current_h = h

			category:Stop()
			category:SizeTo(-1, h, 0.2, 0, -1, function()
				if h == 0 then
					category:SetVisible(false)
				end
			end)
		end

		function category.SetExpanded(_, set_expanded)
			if expanded == set_expanded then return end

			if sam.isbool(set_expanded) then
				expanded = set_expanded
			else
				expanded = not expanded
			end

			category.RefreshHeight()

			if expanded then
				self:OnCategoryExpanded(category)
			end

			self:InvalidateLayout(true)
		end
		header.DoClick = category.SetExpanded

		category:SetTall(header:GetTall())
		categories[name] = category

		return category
	end

	function self:add_item(name, category_name)
		local category = get_category(category_name)

		local item = category:Add("DButton")
		item:Dock(TOP)
		item:DockMargin(0, 0, 0, 3)
		item:SetFont(ITEMS_FONT)
		item:SetText(name)
		item:SizeToContentsY(SUI.Scale(3 * 2))
		item.name = name
		item.parent = self
		item.category = category

		local cur_col
		local cur_col_text = Color(GetColor("collapse_category_item_text"):Unpack())
		function item:Paint(w, h)
			if self.selected then
				cur_col = GetColor("collapse_category_item_active")
				cur_col_text = GetColor("collapse_category_item_text_active")
			elseif self.Hovered then
				cur_col = GetColor("collapse_category_item_hover")
				cur_col_text = GetColor("collapse_category_item_text_hover")
			else
				cur_col = GetColor("collapse_category_item")
				cur_col_text = GetColor("collapse_category_item_text")
			end

			RoundedBox(self, "Background", 4, 0, 0, w, h, cur_col)
			TextColor(self, cur_col_text)
		end

		item.DoClick = item_DoClick
		item.OnRemove = item_OnRemove

		table.insert(items, item)

		return item
	end
end

function Panel:OnCategoryExpanded(category)
end

function Panel:select_item(item)
	if self.selected_item ~= item then
		if IsValid(self.selected_item) then
			self.selected_item.selected = false
		end
		item.selected = true
		self.selected_item = item
		self:item_selected(item)
	end
end

function Panel:item_selected()
end

function Panel:Search(text, names)
	local items = self.items
	self.searching = true
	for i = 1, #items do
		local item = items[i]
		local category = item.category
		category:SetExpanded(true)

		if not names then
			if item.name:find(text, nil, true) then
				item:SetVisible(true)
			else
				item:SetVisible(false)
			end
		else
			local found = false
			for _, name in ipairs(item.names) do
				if name:find(text, nil, true) then
					found = true
					item:SetVisible(true)
				end
			end
			if not found then
				item:SetVisible(false)
			end
		end

		if text == "" then
			category:SetExpanded(false)
		end

		category:RefreshHeight()
		category:InvalidateLayout(true)
	end
	self.searching = false
end

sui.register("CollapseCategory", Panel, NAME .. ".ScrollPanel")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_zcolumn_sheet.lua",[=[
local IsValid = IsValid

local TDLib_Classes = sui.TDLib.LibClasses
local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local GetColor = SUI.GetColor

local Panel = {}

function Panel:Init()
	self.tabs = {}

	local tab_scroller = self:Add(NAME .. ".ScrollPanel")
	tab_scroller:Dock(LEFT)

	function tab_scroller:Paint(w, h)
		self:RoundedBox("Background", 1, 0, 0, w, h, GetColor("column_sheet_bar"))
	end

	self.tabs_wide = 48
	self.tab_scroller = tab_scroller

	self:ScaleChanged()
	SUI.OnScaleChanged(self, self.ScaleChanged)
end

function Panel:ScaleChanged()
	local tabs_wide = SUI.Scale(self.tabs_wide)
	self.tab_scroller:SetWide(tabs_wide)

	self:InvalidateLayout(true)

	local tabs = self.tabs
	for i = 1, #self.tabs do
		tabs[i].img:SetMinus(SUI.Scale(20))
	end
end

function Panel:Paint(w, h)
	self:RoundedBox("Background", 1, 0, 0, w, h, GetColor("column_sheet"))
end

local tab_DoClick = function(s)
	s.parent:SetActiveTab(s)
end

local tab_Paint = function(s, w, h)
	local cur_col
	if s.active then
		cur_col = GetColor("column_sheet_tab_active")
	elseif s.Hovered then
		cur_col = GetColor("column_sheet_tab_hover")
	else
		cur_col = GetColor("column_sheet_tab")
	end

	s:RoundedBox("Backgrounds", 0, 0, 0, w, h, cur_col)
end

local tab_OnRemove = function(s)
	table.RemoveByValue(s.parent.tabs, s)
end

function Panel:AddSheet(mat, load_func)
	local tab = self.tab_scroller:Add(NAME .. ".Button")
	tab:Dock(TOP)
	tab:SetText("")
	tab:SetTall(self.tabs_wide)

	tab.On = TDLib_Classes.On

	tab.DoClick = tab_DoClick
	tab.Paint = tab_Paint
	tab:On("OnRemove", tab_OnRemove)

	tab.parent = self
	tab.load_func = load_func

	local img = tab:Add(NAME .. ".Image")
	img:Dock(FILL)
	img:SetImage(mat)
	img:SetMinus(SUI.Scale(20))

	tab.img = img

	self.tab_scroller:AddItem(tab)

	if not self:GetActiveTab() then
		self:SetActiveTab(tab)
	end

	table.insert(self.tabs, tab)

	return tab
end

function Panel:GetActiveTab()
	return self.active_tab
end

function Panel:SetActiveTab(new_tab)
	if new_tab == self.active_tab then return end

	if not IsValid(new_tab.panel) then
		local panel = new_tab.load_func(self)
		panel:SetParent(self)
		panel:SetVisible(false)
		panel:SetAlpha(0)

		panel.tab = new_tab
		new_tab.panel = panel
	end

	local old_active_tab = self.active_tab
	local delay = 0
	if old_active_tab and IsValid(old_active_tab.panel) then
		old_active_tab.active = false
		delay = 0.2
		old_active_tab.panel:AlphaTo(0, delay, 0, function(_, p)
			if p:IsValid() then
				p:SetVisible(false)
			end
		end)
	end

	new_tab.active = true
	new_tab.panel:SetVisible(true)
	new_tab.panel:AlphaTo(255, 0.2, delay)
	self.active_tab = new_tab
end

sui.register("ColumnSheet", Panel, "EditablePanel")]=])
A("addons/lib_sui/lua/","sui/vgui/sui_zmenu.lua",[=[
local BSHADOWS = sui.BSHADOWS
local SUI, NAME = CURRENT_SUI, CURRENT_SUI.name

local GetColor = SUI.GetColor

local RoundedBox = sui.TDLib.LibClasses.RoundedBox
local TextColor = sui.TDLib.LibClasses.TextColor

local OPTION_FONT = SUI.CreateFont("MenuOption", "Roboto Medium", 15, 500)

local PANEL = {}

AccessorFunc(PANEL, "m_bIsMenuComponent", "IsMenu")
AccessorFunc(PANEL, "m_bDeleteSelf", "DeleteSelf")
AccessorFunc(PANEL, "m_iMinimumWidth", "MinimumWidth")
AccessorFunc(PANEL, "m_SetInternal", "Internal")

PANEL:SetIsMenu(true)
PANEL:SetDeleteSelf(true)

local pad = 4
local max_height = 300

local PerformLayout = function(s)
	local w, h = s:ChildrenSize()
	if h > SUI.Scale(max_height) then
		h = SUI.Scale(max_height)
	end
	s:SetSize(math.max(s:GetMinimumWidth(), w), h)
end

function PANEL:Init()
	self:GetCanvas():DockPadding(0, pad, 0, pad)
	self:SetMinimumWidth(SUI.Scale(100))
	self:SetKeyboardInputEnabled(false)
	self:SetTall(pad * 2)
	self:SetAlpha(0)
	self.tall = pad * 2
	RegisterDermaMenuForClose(self)
	self:On("PerformLayoutInternal", PerformLayout)
end

function PANEL:Paint(w, h)
	local x, y = self:LocalToScreen()

	BSHADOWS.BeginShadow()
		self:RoundedBox("Background", pad, x, y, w, h, GetColor("menu"))
	BSHADOWS.EndShadow(1, 3, 3)

	self:MoveToFront()
end

function PANEL:Open(x, y)
	self:SizeToChildren(true, false)

	local w, h = self:GetSize()
	if h > SUI.Scale(max_height) then
		h = SUI.Scale(max_height)
	end

	local internal = self:GetInternal()
	internal:On("OnRemove", function()
		self:Remove()
	end)
	if not x then
		x, y = internal:LocalToScreen(0, 0)
		y = y + (internal:GetTall() + 2)
	end

	if y + h > ScrH() then
		y = y - h
	end

	if x + w > ScrW() then
		x = x - w
	end

	if y < 1 then
		y = 1
	end

	if x < 1 then
		x = 1
	end

	self:SetPos(x, y)
	self:MakePopup()
	self:AlphaTo(255, 0.23)
	self:SetDrawOnTop(true)
	self:MoveToFront()
end

local option_OnMouseReleased = function(s, mousecode)
	if s.Depressed and mousecode == MOUSE_LEFT then
		CloseDermaMenus()
	end
	DButton.OnMouseReleased(s, mousecode)
end

function PANEL:AddOption(str, callback)
	local option = self:Add("DButton")
	option:Dock(TOP)
	option:SetFont(OPTION_FONT)
	option:SetText(str)
	option:SizeToContentsX(20)
	option:SizeToContentsY(10)
	option:InvalidateLayout(true)
	option.OnMouseReleased = option_OnMouseReleased

	function option:Paint(w, h)
		RoundedBox(self, "Background", 0, 0, 0, w, h, self.Hovered and GetColor("menu_option_hover") or GetColor("menu_option"))
		TextColor(self, self.Hovered and GetColor("menu_option_hover_text") or GetColor("menu_option_text"))
	end

	option.DoClick = callback

	self.tall = self.tall + option:GetTall()
	self:SetTall(self.tall)

	return option
end

function PANEL:AddSpacer()
	local spacer = self:Add("Panel")
	spacer:Dock(TOP)
	spacer:DockMargin(0, 1, 0, 1)
	spacer:SetTall(2)

	function spacer:Paint(w, h)
		RoundedBox(self, "Background", 0, 0, 0, w, h, GetColor("menu_spacer"))
	end

	spacer:InvalidateLayout(true)
end

sui.register("Menu", PANEL, NAME .. ".ScrollPanel")]=])
A("addons/opti_gms_chess/lua/","chess/cl_dermaboard.lua",[=[

local PanelCol = {
	Main = Color(0,0,0,200), Hover = Color(0,255,0,50), Selected = Color(150,50,50,170),
	Move = Color(10,25,150,150), HasMoved = Color(50,50,50,100), Text = Color(0,0,0,255),
	
	GridWhite = Color(255, 248, 220), GridBlack = Color(210, 180, 140),
	
	White = Color(180,180,180), Black = Color(0,0,0),
}
-- local ColText = Color(50,50,50,200)
-- local ColBlack,ColWhite = Color(0,0,0,120),Color(255,255,255,10)

local NumToLetter = {"a", "b", "c", "d", "e", "f", "g", "h", ["a"]=1, ["b"]=2, ["c"]=3, ["d"]=4, ["e"]=5, ["f"]=6, ["g"]=7, ["h"]=8} --Used extensively for conversions
surface.CreateFont( "ChessPieces", { font = "Arial", size = 64, weight = 300})

function Chess_Open2DBoard( board )
	if not IsValid(board) then return end
	if IsValid( Chess_2DDermaPanel ) then Chess_2DDermaPanel:Remove() end
	
	Chess_2DDermaPanel = vgui.Create( "DFrame" )
	local frame = Chess_2DDermaPanel
	frame:SetTitle( "Plateau 2D" )
	frame:SetSize( 740, 760 )
	frame:SetPos( (ScrW()/2)-370, (ScrH()/2)-380 )
	frame.Paint = function( s,w,h )
		if not IsValid(board) then
			s:Remove()
		end
		
		draw.RoundedBox( 8, 0, 0, w, h, PanelCol.Main )
	end
	-- This 2D board stays open for the whole game and is mouse-only (click squares / swap / checkbox).
	-- MakePopup would hold the keyboard the entire time, silencing this player's push-to-talk voice while
	-- the other (3D view) talks fine. Keep the cursor/focus, but release the keyboard.
	frame:MakePopup()
	frame:SetKeyboardInputEnabled( false )

	local pnlBoard = vgui.Create( "DPanel", frame )
	pnlBoard:SetSize( 720, 720 )
	pnlBoard:SetPos(10,30)
	
	pnlBoard.Squares = {}
	pnlBoard.Paint = function() end
	
	local function DoTiles(swapped)
		if pnlBoard.Squares then
			for _,v in pairs(pnlBoard.Squares) do
				for _,pnl in pairs(v) do
					pnl:Remove()
				end
			end
		end
		
		for i=0,7 do
			pnlBoard.Squares[i] = {}
			for n=0,7 do
				local pnl = vgui.Create( "DModelPanel", pnlBoard )
				pnlBoard.Squares[i][n] = pnl
				
				pnl:SetPos( (swapped and 7-i or i)*90, (swapped and 7-n or n)*90 )
				pnl:SetSize(90,90)
				pnl.GridCol = (((i+n)%2)==1) and PanelCol.GridBlack or PanelCol.GridWhite
				pnl.GridPos = {i,n}
				pnl.oPaint = pnl.Paint
				pnl.Paint = function(s,w,h)
					surface.SetDrawColor( s.GridCol )
					surface.DrawRect( 0,0, w,h )
					
					if not IsValid(board) then return end
					
					if s:IsHovered() then
						surface.SetDrawColor( PanelCol.Hover )
						surface.DrawRect( 0,0, w,h )
					end
					if board.Selected and board.Selected[1]==s.GridPos[1] and board.Selected[2]==s.GridPos[2] then
						surface.SetDrawColor( PanelCol.Selected )
						surface.DrawRect( 0,0, w,h )
					end
					if board:GetTableGrid( board.Moves, s.GridPos[1], s.GridPos[2]) then
						surface.SetDrawColor( PanelCol.Move )
						surface.DrawRect( 0,0, w,h )
					end
					
					local col,square = board.Pieces[ NumToLetter[s.GridPos[1]+1] ]
					if col then
						square = col[8-s.GridPos[2]]
						if square then
							if not (square.Team and square.Class) then return end
							
							if square.Moving then
								surface.SetDrawColor( PanelCol.HasMoved )
								surface.DrawRect( 0,0, w,h )
							end
							
							if board.Characters then
								draw.SimpleText( board.Characters[square.Team .. square.Class], "ChessPieces", w/2, h/2, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
							else
								s:SetModel( board.Models[square.Team .. square.Class] )
								
								return s.oPaint( s,w,h )
							end
						end
					end
					
					
					if cvars.Bool("chess_gridletters") then
						local str = (NumToLetter[i+1]..tostring(8-n)):upper()
						draw.SimpleText( str, "ChessTextSmall", 5, h-20, PanelCol.Black )
					end
				end
				
				pnl.DoClick = function(s)
					if not IsValid(board) then return end
					
					if board.Selected and board:GetTableGrid( board.Moves, pnl.GridPos[1], pnl.GridPos[2] ) then
						board:RequestMove( board.Selected[1], board.Selected[2], pnl.GridPos[1], pnl.GridPos[2] )
						board:ResetHighlights()
					elseif board.Selected and board.Selected[1]==s.GridPos[1] and board.Selected[2]==s.GridPos[2] then
						board:ResetHighlights()
					else
						board:ResetHighlights()
						board.Selected = {s.GridPos[1],s.GridPos[2]}
						board.Moves = board:GetMove( NumToLetter[s.GridPos[1]+1], 8-s.GridPos[2] )
					end
				end
				pnl.LayoutEntity = function( s, ent )
					ent:SetPos( Vector(20,20,20) )
					ent:SetAngles( Angle(0,-50,0) )
				end
				
				pnl:SetModel( board.Models["WhitePawn"] )
			end
		end
	end
	
	local swap = vgui.Create( "DButton", frame )
	swap:SetImage( "icon16/arrow_rotate_clockwise.png" )
	swap:SetSize( 18,18 )
	swap:SetPos( 620,6 )
	swap:SetText( "" )
	swap.DoClick = function(s)
		s.Swapped = not s.Swapped
		DoTiles( s.Swapped )
	end
	swap.Paint = function() end
	
	local toggleGridLetters = vgui.Create( "DCheckBox", frame )
	toggleGridLetters:SetImage( "icon16/font.png" )
	toggleGridLetters:SetSize( 18,18 )
	toggleGridLetters:SetPos( 600,6 )
	toggleGridLetters:SetText( "" )
	toggleGridLetters:SetConVar( "chess_gridletters" )
	toggleGridLetters.OnChange = function(s,newvalue)
		s:SetAlpha( s:GetChecked() and 255 or 100 )
	end
	toggleGridLetters.Paint = function() end
	toggleGridLetters.PerformLayout = function(s) -- DCheckBox overwrites DButton's PerformLayout, re-apply it
		if IsValid(s.m_Image) then
			s.m_Image:SetPos( 4, ( s:GetTall() - s.m_Image:GetTall() ) * 0.5 )
			s:SetTextInset( s.m_Image:GetWide() + 16, 0 )
		end
		
		DLabel.PerformLayout( s )
	end
	
	swap.Swapped = false
	DoTiles( swap.Swapped )
end
]=])
A("addons/opti_gms_chess/lua/","chess/cl_top.lua",[=[

local Top10
local function ChessTop10( typ )
	if IsValid(Top10) then Top10:Remove() end
	
	typ = typ or "Chess"
	
	Top10 = vgui.Create( "DFrame" )
	Top10:SetSize( 450, 245 )
	Top10:SetPos( (ScrW()/2)-150, (ScrH()/2)-100 )
	Top10:SetTitle( "Top 10 Elo aux échecs" )
	-- Mouse-only list. Release the keyboard so opening this mid-game can't block push-to-talk voice.
	Top10:MakePopup()
	Top10:SetKeyboardInputEnabled( false )
	Top10.Column = "Elo"
	
	local pnl = vgui.Create("DPanel", Top10)
	pnl.Paint = function() end
	pnl:SetTall(20)
	pnl:Dock(BOTTOM)
	
	Top10.Rank = vgui.Create( "DLabel", pnl )
	Top10.Rank:Dock( LEFT )
	Top10.Rank:SetTall( 20 )
	Top10.Rank:SetWide( 150 )
	Top10.Rank:SetText("")
	
	Top10.Updated = vgui.Create( "DLabel", pnl )
	Top10.Updated:Dock( RIGHT )
	Top10.Updated:SetTall( 150 )
	Top10.Updated:SetText("")
	
	Top10.List = vgui.Create( "DListView", Top10 )
	local List = Top10.List
	List:Dock( FILL )
	List:AddColumn( "Rang" )
	List:AddColumn( "Nom" )
	List:AddColumn( "SteamID" )
	List:AddColumn( "Elo" )

	List:AddLine( "", "Chargement..." )
	-- PrintTable( List.Columns )
	List:OnRequestResize( List.Columns[1], 10 )
	List:OnRequestResize( List.Columns[2], 150 )
	List:OnRequestResize( List.Columns[3], 100 )
	List:OnRequestResize( List.Columns[4], 10 )
	
	net.Start( "Chess Top10" ) net.WriteString( typ ) net.SendToServer()
end
local function DraughtsTop10()
	ChessTop10( "Draughts" )
end
concommand.Add( "chess_top", function( p,c,a ) ChessTop10() end)
concommand.Add( "checkers_top", function( p,c,a ) DraughtsTop10() end)

local ChatCommands = {
	["!chess"]=ChessTop10,	["!chesstop"]=ChessTop10,	["!topchess"]=ChessTop10,
	["/chess"]=ChessTop10,	["/chesstop"]=ChessTop10,	["/topchess"]=ChessTop10,
	
	["!draughts"]=DraughtsTop10,	["!draughtstop"]=DraughtsTop10,	["!topdraughts"]=DraughtsTop10,
	["/draughts"]=DraughtsTop10,	["/draughtstop"]=DraughtsTop10,	["/topdraughts"]=DraughtsTop10,
	
	["!checkers"]=DraughtsTop10,	["!checkerstop"]=DraughtsTop10,	["!topcheckers"]=DraughtsTop10,
	["/checkers"]=DraughtsTop10,	["/checkerstop"]=DraughtsTop10,	["/topcheckers"]=DraughtsTop10,
}
hook.Add( "OnPlayerChat", "Chess Top10 PlayerChat", function( ply, str, tm, dead )
	if ChatCommands[str:lower()] then
		if ply==LocalPlayer() then
			ChatCommands[str:lower()]()
		end
		return true
	end
end)

local function SecondsToTime(num)
	if updateTime>=86400 then
		return ("%i jour%s"):format( math.floor(updateTime/86400), updateTime>=172800 and "s" or "")
	elseif updateTime>=3600 then
		return ("%i heure%s"):format( math.floor(updateTime/3600), updateTime>=7200 and "s" or "")
	elseif updateTime>=60 then
		return ("%i minute%s"):format( math.floor(updateTime/60), updateTime>=120 and "s" or "")
	else
		return ("%i seconde%s"):format(updateTime, updateTime>=2 and "s" or "")
	end
end

local lastTable = {}
local lastRank = {}
local lastUpdate = {}
net.Receive( "Chess Top10", function()
	if not (IsValid(Top10) and IsValid(Top10.List)) then return end
	
	Top10.List:Clear()
	
	local typ = net.ReadString() or "[Error]"

	local typFr = ({ ["Chess"] = "aux échecs", ["Draughts"] = "aux dames" })[typ] or typ
	Top10:SetTitle( "Top 10 Elo "..typFr )
	
	local tbl = net.ReadTable()
	if (not tbl) or (#tbl==0) then -- Rate limit exceeded
		if lastTable[typ] then
			for i=1,#lastTable[typ] do
				Top10.List:AddLine( tonumber(lastTable[typ][i].Rank), lastTable[typ][i].Username, lastTable[typ][i].SteamID, tonumber(lastTable[typ][i]["Elo" ]) )
			end
			Top10.Rank:SetText( "Vous êtes classé "..lastRank[typ] )
			
			if lastUpdate[typ] then
				updateTime = math.floor(CurTime() - lastUpdate[typ])
				if updateTime>0 then
					Top10.Updated:SetText( ("Mis à jour il y a %s."):format(SecondsToTime(updateTime)) )
				end
				Top10.Updated:SizeToContents()
			end
		else
			Top10.List:AddLine( "", "ERREUR : Limite de requêtes dépassée." )
			Top10.List:AddLine( "", "Veuillez réessayer dans quelques minutes." )
		end
		
		return
	end
	
	for i=1,#tbl do
		Top10.List:AddLine( tonumber(tbl[i].Rank), tbl[i].Username, tbl[i].SteamID, tonumber(tbl[i]["Elo" ]) )
	end
	
	local rank = (net.ReadString() or "N/A")
	Top10.Rank:SetText( "Vous êtes classé "..rank )
	
	lastUpdate[typ] = tonumber(net.ReadString())
	if lastUpdate[typ] then
		updateTime = math.floor(CurTime() - lastUpdate[typ])
		
		if updateTime>0 then
			Top10.Updated:SetText( ("Mis à jour il y a %s."):format(SecondsToTime(updateTime)) )
		end
		Top10.Updated:SizeToContents()
	end
	
	lastTable[typ] = tbl
	lastRank[typ] = rank
end)
]=])
A("addons/opti_gms_chess/lua/","chess/sh_player_ext.lua",[=[

local PLAYER = FindMetaTable( "Player" )
if not PLAYER then return end

function PLAYER:GetChessElo()
	return self:GetNWInt( "ChessElo", 1400 ) or 1400
end
function PLAYER:GetDraughtsElo()
	return self:GetNWInt( "DraughtsElo", 1400 ) or 1400
end
if CLIENT then return end
-- Sets the networked elo (read instantly for gameplay) and persists it to MySQL.
function PLAYER:SetChessElo( num )
	Chess_SetElo( self:SteamID(), math.floor( tonumber(num) or 1400 ), false )
end
function PLAYER:SetDraughtsElo( num )
	Chess_SetElo( self:SteamID(), math.floor( tonumber(num) or 1400 ), true )
end

-- ============================================================================
--  Anti-farm : pas de changement d'Elo si on a déjà disputé une partie classée
--  contre LE MÊME adversaire il y a moins de 10 minutes.
--  Stocké en mémoire (les entrées ne sont PAS effacées à la déconnexion, sinon
--  on pourrait reset le cooldown en se reconnectant). Purge des entrées périmées.
-- ============================================================================
local CHESS_ELO_COOLDOWN = 600 -- 10 minutes
local EloPairTime = {}
local function eloPairKey( a, b )
	local x, y = a:SteamID(), b:SteamID()
	return (x < y) and (x.."|"..y) or (y.."|"..x)
end
function Chess_EloPairOnCooldown( a, b )
	if not (IsValid(a) and IsValid(b)) then return false end
	return (CurTime() - (EloPairTime[eloPairKey(a,b)] or -CHESS_ELO_COOLDOWN)) < CHESS_ELO_COOLDOWN
end
function Chess_StampEloPair( a, b )
	if IsValid(a) and IsValid(b) then EloPairTime[eloPairKey(a,b)] = CurTime() end
end
local function notifyEloCooldown( a, b )
	local msg = "Aucun changement d'Elo : partie classée trop récente contre ce joueur (anti-farm, 10 min)."
	if IsValid(a) then a:ChatPrint( msg ) end
	if IsValid(b) then b:ChatPrint( msg ) end
end
timer.Create( "Chess EloPair Purge", 300, 0, function() -- enlève les cooldowns expirés (mémoire)
	local cut = CurTime() - CHESS_ELO_COOLDOWN
	for k, t in pairs( EloPairTime ) do
		if t < cut then EloPairTime[k] = nil end
	end
end)

function PLAYER:RefreshChessElo()
	-- Convert old PData stuff (legacy local storage -> MySQL)
	if self:GetPData("ChessElo") then
		Chess_SetElo( self:SteamID(), self:GetPData("ChessElo"), false )
		self:RemovePData("ChessElo")
	end
	if self:GetPData("DraughtsElo") then
		Chess_SetElo( self:SteamID(), self:GetPData("DraughtsElo"), true )
		self:RemovePData("DraughtsElo")
	end

	-- Async: pulls stored elo into the networked vars (defaults to 1400 if no row yet)
	Chess_LoadElo( self )
end
hook.Add( "PlayerInitialSpawn", "Chess InitialSpawn InitElo", function(ply)
	ply:RefreshChessElo()
end)

function PLAYER:ExpectedChessWin( against )
	return (1/ (1+( 10^( (against:GetChessElo() - self:GetChessElo())/400 ) )) )
end
function PLAYER:ExpectedDraughtsWin( against )
	return (1/ (1+( 10^( (against:GetDraughtsElo() - self:GetDraughtsElo())/400 ) )) )
end

function PLAYER:GetChessKFactor() --Imitating FIDE's K-factor ranges
	local games = tonumber(self:GetPData( "ChessGamesPlayed", 0 )) or 0
	if games<30 then
		self:SetPData( "ChessEloKFactor", 15 )
		return 30
	end
	local k = self:GetChessElo()>=2400 and 10 or self:GetPData( "ChessEloKFactor", 15 ) or 15
	self:SetPData( "ChessEloKFactor", k )
	return k
end
function PLAYER:GetDraughtsKFactor() --Imitating FIDE's K-factor ranges
	local games = self:GetPData( "DraughtsGamesPlayed", 0 )
	if games<30 then
		self:SetPData( "DraughtsEloKFactor", 15 )
		return 30
	end
	local k = self:GetDraughtsElo()>=2400 and 10 or self:GetPData( "DraughtsEloKFactor", 15 ) or 15
	self:SetPData( "DraughtsEloKFactor", k )
	return k
end

function PLAYER:DoChessElo( score, against )
	if IsValid(against) and Chess_EloPairOnCooldown( self, against ) then
		notifyEloCooldown( self, against )
		return
	end
	if IsValid(against) then Chess_StampEloPair( self, against ) end

	local mod = math.ceil(self:GetChessKFactor() * (score - self:ExpectedChessWin(against)))
	local NewElo = math.floor( self:GetChessElo() + mod )
	
	self:SetChessElo( NewElo )

	if IsValid(against) then
		local amod = mod*(-1)
		local aNewElo = math.floor( against:GetChessElo() + amod )

		against:SetChessElo( aNewElo )
		Chess_GetRank( against, false, function( rank )
			if not IsValid(against) then return end
			against:ChatPrint( "Votre classement Elo aux échecs a changé de "..tostring(amod).." à "..tostring(aNewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "")  )
		end)
	end
	Chess_GetRank( self, false, function( rank )
		if not IsValid(self) then return end
		self:ChatPrint( "Votre classement Elo aux échecs a changé de "..tostring(mod).." à "..tostring(NewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "") )
	end)
end
function PLAYER:ChessWin( against )
	if not IsValid(against) then return end
	
	self:DoChessElo(1, against)
end
function PLAYER:ChessDraw( against ) self:DoChessElo(0.5, against) end

function PLAYER:DoDraughtsElo( score, against )
	if IsValid(against) and Chess_EloPairOnCooldown( self, against ) then
		notifyEloCooldown( self, against )
		return
	end
	if IsValid(against) then Chess_StampEloPair( self, against ) end

	local mod = math.ceil(self:GetDraughtsKFactor() * (score - self:ExpectedDraughtsWin(against)))
	local NewElo = math.floor( self:GetDraughtsElo() + mod )
	
	self:SetDraughtsElo( NewElo )

	if IsValid(against) then
		local amod = mod*(-1)
		local aNewElo = math.floor( against:GetDraughtsElo() + amod )

		against:SetDraughtsElo( aNewElo )
		Chess_GetRank( against, true, function( rank )
			if not IsValid(against) then return end
			against:ChatPrint( "Votre classement Elo aux dames a changé de "..tostring(amod).." à "..tostring(aNewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "") )
		end)
	end
	Chess_GetRank( self, true, function( rank )
		if not IsValid(self) then return end
		self:ChatPrint( "Votre classement Elo aux dames a changé de "..tostring(mod).." à "..tostring(NewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "") )
	end)
end
function PLAYER:DraughtsWin( against ) self:DoDraughtsElo(1, against) end
function PLAYER:DraughtsDraw( against ) self:DoDraughtsElo(0.5, against) end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/admin.lua",[=[
if SERVER then
	util.AddNetworkString( "ItemStoreAdminInventory" )
	net.Receive( "ItemStoreAdminInventory", function( len, admin )
		if not admin:IsSuperAdmin() then return end

		local pl = net.ReadEntity()

		if not IsValid( pl ) then return end
		if not pl.Inventory then return end

		pl.Inventory:SetPermissions( admin, true, true )
		pl.Inventory:Sync( admin )
		admin:OpenContainer( pl.Inventory:GetID(), itemstore.Translate( "players_inventory", pl:Name() ) )
	end )

	util.AddNetworkString( "ItemStoreAdminBank" )
	net.Receive( "ItemStoreAdminBank", function( len, admin )
		if not admin:IsSuperAdmin() then return end

		local pl = net.ReadEntity()

		if not IsValid( pl ) then return end
		if not pl.Bank then return end

		pl.Bank:SetPermissions( admin, true, true )
		pl.Bank:Sync( admin )
		admin:OpenContainer( pl.Bank:GetID(), itemstore.Translate( "players_bank", pl:Name() ) )
	end )
else
	concommand.Add( "itemstore_admin", function( pl )
		if not pl:IsSuperAdmin() then return end

		local panel = vgui.Create( "ItemStoreAdmin" )
		panel:SetSize( 200, 300 )
		panel:Center()
		panel:MakePopup()
	end )
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/cl_gui.lua",[=[
include( "skins/" .. itemstore.config.Skin .. ".lua" )

for _, filename in ipairs( file.Find( "itemstore/vgui/*.lua", "LUA" ) ) do
	include( "vgui/" .. filename )
end

itemstore.ContextInventory = nil

function itemstore.CreateContextInventory()
	if not itemstore.config.ContextInventory then return end
	if not IsValid( g_ContextMenu ) then return end

	local inv = vgui.Create( "ItemStoreContainerWindow", g_ContextMenu )
	inv:SetTitle( itemstore.Translate( "inventory" ) )
	inv:SetContainerID( LocalPlayer().InventoryID )
	inv:ShowCloseButton( false )
	inv:SetDraggable( false )
	inv:InvalidateLayout( true )

	local side = itemstore.config.ContextInventoryPosition

	if side == "bottom" then
		inv:SetPos( ScrW() / 2 - inv:GetWide() / 2, ScrH() - inv:GetTall() )
	elseif side == "bottomleft" then
		inv:SetPos( 0, ScrH() - inv:GetTall() )
	elseif side == "bottomright" then
		inv:SetPos( ScrW() - inv:GetWide(), ScrH() - inv:GetTall() )
	elseif side == "top" then
		inv:SetPos( ScrW() / 2 - inv:GetWide() / 2, 0 )
	elseif side == "topleft" then
		inv:SetPos( 0, 0 )
	elseif side == "topright" then
		inv:SetPos( ScrW() - inv:GetWide(), 0 )
	elseif side == "left" then
		inv:SetPos( 0, ScrH() / 2 - inv:GetTall() / 2 )
	elseif side == "right" then
		inv:SetPos( ScrW() - inv:GetWide(), ScrH() / 2 - inv:GetTall() / 2 )
	end

	itemstore.ContextInventory = inv
end

hook.Add( "Tick", "ItemStoreHideContextInventory", function()
	if not IsValid( LocalPlayer() ) then return end

	if IsValid( itemstore.ContextInventory ) then 
		itemstore.ContextInventory:SetVisible( LocalPlayer():CanUseInventory() )
	else
		if LocalPlayer().InventoryID then
			itemstore.CreateContextInventory()
		end
	end
end )

hook.Add( "ContextMenuCreated", "ItemStoreInventory", function( context )
	if not IsValid( context ) then return end
	
	context:Receiver( "ItemStore", function( receiver, droppable, dropped )
		local container_id = droppable[ 1 ]:GetContainerID()
		local slot = droppable[ 1 ]:GetSlot()

		if dropped then
			LocalPlayer():DropItem( container_id, slot )
		end
	end )
end )

net.Receive( "ItemStoreRecreateContextMenu", function()
	if IsValid( itemstore.ContextInventory ) then
		itemstore.ContextInventory:Remove()
		itemstore.ContextInventory = nil
	end
end )]=])
A("addons/opti_gms_itemstore/lua/","itemstore/cl_init.lua",[=[
include( "shared.lua" )

include( "cl_gui.lua" )
include( "cl_player.lua" )]=])
A("addons/opti_gms_itemstore/lua/","itemstore/cl_player.lua",[=[
local meta = FindMetaTable( "Player" )

function meta:MoveItem( from_con_id, from_slot, to_con_id, to_slot )
	net.Start( "ItemStoreMove" )
		net.WriteUInt( from_con_id, 32 )
		net.WriteUInt( from_slot, 32 )
		net.WriteUInt( to_con_id, 32 )
		net.WriteUInt( to_slot, 32 )
	net.SendToServer()
end

function meta:UseItem( con_id, slot, ... )
	net.Start( "ItemStoreUse" )
		net.WriteUInt( con_id, 32 )
		net.WriteUInt( slot, 32 )
		net.WriteTable( { ... } )
	net.SendToServer()
end

function meta:UseItemWith( from_con_id, from_slot, to_con_id, to_slot )
	net.Start( "ItemStoreUseWith" )
		net.WriteUInt( from_con_id, 32 )
		net.WriteUInt( from_slot, 32 )
		net.WriteUInt( to_con_id, 32 )
		net.WriteUInt( to_slot, 32 )
	net.SendToServer()
end

function meta:DropItem( con_id, slot )
	net.Start( "ItemStoreDrop" )
		net.WriteUInt( con_id, 32 )
		net.WriteUInt( slot, 32 )
	net.SendToServer()
end

function meta:DestroyItem( con_id, slot )
	net.Start( "ItemStoreDestroy" )
		net.WriteUInt( con_id, 32 )
		net.WriteUInt( slot, 32 )
	net.SendToServer()
end

function meta:MergeItem( from_con_id, from_slot, to_con_id, to_slot )
	net.Start( "ItemStoreMerge" )
		net.WriteUInt( from_con_id, 32 )
		net.WriteUInt( from_slot, 32 )
		net.WriteUInt( to_con_id, 32 )
		net.WriteUInt( to_slot, 32 )
	net.SendToServer()
end

function meta:SplitItem( con_id, slot, amount )
	net.Start( "ItemStoreSplit" )
		net.WriteUInt( con_id, 32 )
		net.WriteUInt( slot, 32 )
		net.WriteUInt( amount, 16 )
	net.SendToServer()
end

hook.Add( "InitPostEntity", "ItemStoreRequestInventory", function()
	net.Start( "ItemStoreSyncInventory" )
	net.SendToServer()
end )

net.Receive( "ItemStoreSyncInventory", function()
	LocalPlayer().InventoryID = net.ReadUInt( 32 )
	itemstore.CreateContextInventory()
end )

net.Receive( "ItemStoreOpen", function()
	local id = net.ReadUInt( 32 )
	local name = net.ReadString()
	local hideinv = net.ReadBit() == 1

	local con = itemstore.containers.Get( id )
	if not con then return end

	local panel = vgui.Create( "ItemStoreContainerWindow" )

	panel:SetContainerID( id )
	panel:SetTitle( name )
	panel:Center()

	panel:MakePopup()

	if not hideinv then
		local inv = vgui.Create( "ItemStoreContainerWindow" )
		inv:SetContainerID( LocalPlayer().InventoryID )
		inv:SetTitle( itemstore.Translate( "inventory" ) )
		inv:ShowCloseButton( false )
		inv:MakePopup()
		inv:InvalidateLayout( true )

		local think = inv.Think
		function inv:Think()
			think( self )

			local x, y = panel:GetPos()
			inv:SetPos( panel:GetPos() + ( panel:GetWide() / 2 - inv:GetWide() / 2 ),
				 y + panel:GetTall() + 10 )
		end

		function panel:OnClose()
			inv:Close()
		end
	end
end )]=])
A("addons/opti_gms_itemstore/lua/","itemstore/config.lua",[=[
-- The maximum allowable size for stacked items. Set to math.huge for infinite stacks.
-- SOME ITEMS DO NOT OBEY THIS CONFIG OPTION!! Ammo and money are exempt for obvious reasons.
itemstore.config.MaxStack = 1

-- Where to save player data. Values are none, text, mysqloo (recommended) and tmysql4 (deprecated)
itemstore.config.DataProvider = "mysqloo"

-- If true, saves the player's inventory every time it's changed.
itemstore.config.SaveOnWrite = true

-- The gamemode to enable support for. Valid values are darkrp and darkrp24.
itemstore.config.GamemodeProvider = "darkrp"

-- Prefix for chat commands
itemstore.config.ChatCommandPrefix = "/"

-- The jobs that have access to an inventory. If this is empty, all teams have access.
-- Admins will still have access to their inventory though.
-- Names must be exact.
-- example: itemstore.config.LimitToTeams = { TEAM_CITIZEN, TEAM_COP }
itemstore.config.LimitToJobs = {}

-- The interval at which the inventory saves all players automatically, in seconds.
itemstore.config.SaveInterval = 180

-- The language of the inventory.
-- There are two languages by default, en (English), fr (French), de (German) and ru (Russian)
itemstore.config.Language = "fr"

-- Enable quick inventory viewing by holding the context menu key, default C.
itemstore.config.ContextInventory = true

-- If context inventory is enabled, this defines where it appears on the player's screen.
-- Valid values are "top", "bottom", "left", "right", "topleft", "topright", "bottomleft" and "bottomright"
itemstore.config.ContextInventoryPosition = "bottom"

-- Allow the use of the /invholster command
itemstore.config.EnableInvholster = false

-- Force player to holster all of their ammo as well as their gun when they use /invholster, ala DarkRP.
itemstore.config.InvholsterTakesAmmo = false

-- Split ammo on spawned_weapons instead of giving all ammo at once when used
itemstore.config.SplitWeaponAmmo = true

-- Force player to retrieve their items from the bank before being able to use them.
itemstore.config.PickupsGotoBank = false

-- The distance that the player is able to "reach" when picking up items.
itemstore.config.PickupDistance = 100

-- The distance that items will drop at relative to the player
itemstore.config.DropDistance = 100

-- The key to use in combination with +use (E) to pick up items.
-- A list of keys for this option is here: http://wiki.garrysmod.com/page/Enums/IN
-- Set this to -1 to disable the key combo.
itemstore.config.PickupKey = IN_DUCK

-- Whether or not trading should be enabled. Set this to false to disable.
itemstore.config.TradingEnabled = false

-- How long in seconds the player needs to wait after a trade to trade again
itemstore.config.TradeCooldown = 60

-- How close in hammer units two players need to be to trade. 0 means infinite.
itemstore.config.TradeDistance = 0

-- Whether or not the player should drop their inventory on death.
itemstore.config.DeathLoot = false

-- How long in seconds the player's dropped inventory should exist for.
itemstore.config.DeathLootTimeout = 60 * 2

-- Makes boxes breakable if enough damage is inflicted
itemstore.config.BoxBreakable = false

-- Amount of health for boxes to have
itemstore.config.BoxHealth = 100

-- Should users be able to pick up other users' entities
itemstore.config.IgnoreOwner = true

-- Fixes an old duplication exploit. This shouldn't be required anymore but is here in case it is still somehow possible.
itemstore.config.AntiDupe = true

-- Migrates text data from 2.0 to the current format.
-- This is experimental and may not function correctly. Please be careful if you decide to use this.
-- !!IMPORTANT!!
-- PLEASE make backups of your data -- this process is DESTRUCTIVE and will delete old data files 
-- and overwrite any inventory data that players currently have.
itemstore.config.MigrateOldData = false

-- Set to true to use the new container UI including search bar
itemstore.config.UseNewUI = false

-- Delay loading the player's inventory by this amount of seconds.
-- Use this if your ranks load from MySQL or other asynchronous sources (ie they won't be available right as the player initializes)
itemstore.config.LoadDelay = 1

-- Inventory sizes according to rank.
-- The format for this table is:
-- [ "<rank>" ] = { <width>, <height>, <pages> }
-- If a player's rank is not contained within this table, it defaults to default.
-- DO NOT REMOVE DEFAULT! If you remove it, there will be errors!
itemstore.config.InventorySizes = {
	[ "default" ] = { 4, 1, 1 },
	[ "superadmin" ] = { 4, 3, 1 },
	[ "vipor" ] = { 4, 2, 1 },
	[ "vipdiamond" ] = { 4, 3, 1 },
    [ "viplegendary" ] = { 4, 4, 1 },
}

-- Same as above, for banks. Same format. DON'T REMOVE DEFAULT!
itemstore.config.BankSizes = {
	[ "default" ] = { 5, 2, 2 },
	[ "superadmin" ] = { 5, 6, 1 },
	[ "vipor" ] = { 5, 4, 1 },
	[ "vipdiamond" ] = { 5, 6, 1 },
    [ "viplegendary" ] = { 5, 8, 1 },
	--[ "admin" ] = { 12, 4, 1 },
}

-- Whether or not to print ItemStore's log to the server console. Set this to true to enable.
itemstore.config.PrintLog = false

-- Log when players move their items around. Will create a lot of log noise that would not be very useful. Set this to true to enable.
itemstore.config.VerboseLogging = false

-- Whether or not to enable bLogs support. Having this enabled if you don't have bLogs shouldn't create any problems, but just in case it does, set this to false.
itemstore.config.bLogs = false

-- The skin to use. Preinstalled skins are "flat" and "classic".
itemstore.config.Skin = "flat"

-- The various colours of the VGUI in R, G, B, A 0-255 format.
-- Not available when using the flat skin
itemstore.config.Colours = {
	[ "Slot" ] = Color( 0, 0, 0, 150 ),
	[ "HoveredSlot" ] = Color( 255, 255, 255, 150 ),
	[ "Title" ] = Color( 255, 255, 255 ),
	[ "TitleBackground" ] = Color( 0, 0, 0, 200 ),
	[ "Upper" ] = Color( 100, 100, 100, 100 ),
	[ "Lower" ] = Color( 30, 30, 30, 150 ),
	[ "InnerBorder" ] = Color( 0, 0, 0, 0 ),
	[ "OuterBorder" ] = Color( 0, 0, 0, 200 )
}

-- The style of the item highlight. Options are "old", "border", "corner", subtle" and "full"
-- This is deprecated and will probably be removed in a later version
itemstore.config.HighlightStyle = "subtle"

-- Highlight colours for the various types of items. 
itemstore.config.HighlightColours = {
	[ "Weapons" ] = Color( 231, 76, 60 ),
	[ "Ammo" ] = Color( 241, 196, 15 ),
	[ "Shipments" ] = Color( 230, 126, 34 ),
	[ "Factories" ] = Color( 52, 152, 219 ), -- printers, gunlabs, microwaves, etc
	[ "Consumables" ] = Color( 26, 188, 156 ), -- drugs, food
	[ "Money" ] = Color( 46, 204, 113 ),
	[ "Other" ] = Color( 236, 240, 241 ), -- never delete this!
}

-- A table of disabled items. Set any value in this table to true to disallow picking up the item.
-- You can also add items to this array with the following format:
-- [ "my_item" ] = true,
-- This array also works for weapons, if you want to disable picking up a certain weapon in ItemStore entirely
itemstore.config.DisabledItems = {
	[ "drug" ] = true,
	[ "drug_lab" ] = true,
	[ "food" ] = true,
	[ "gunlab" ] = true,
	[ "microwave" ] = true,
	[ "money_printer" ] = true,
	[ "spawned_food" ] = false,
	[ "spawned_shipment" ] = false,
	[ "spawned_weapon" ] = false,
	[ "spawned_money" ] = true,
	[ "prop_physics" ] = true,
	["tfa_acr"] = true,
    ["tfa_ak47"] = true,
    ["tfa_auga3"] = true,
    ["tfa_famas"] = true,
    ["tfa_m416"] = true,
    ["tfa_l85"] = true,
    ["tfa_m16a4_acog"] = true,
    ["tfa_m4a1"] = true,
    ["tfa_scar"] = true,
    ["tfa_minigun"] = true,
    ["tfa_m249lmg"] = true,
    ["tfa_pkm"] = true,
    ["tfa_deagle"] = true,
    ["tfa_glock"] = true,
    ["tfa_hk45"] = true,
    ["tfa_m29satan"] = true,
    ["tfa_luger"] = true,
    ["tfa_ithacam37"] = true,
    ["tfa_spas12"] = true,
    ["tfa_1887winchester"] = true,
    ["tfa_honeybadger"] = true,
    ["tfa_vector"] = true,
    ["tfa_mp40"] = true,
    ["tfa_mp5sd"] = true,
    ["tfa_mp9"] = true,
    ["tfa_thompson"] = true,
    ["weapon_r_handcuffs"] = true,
    ["vc_spikestrip_wep"] = true,
    ["vc_jerrycan"] = true,
    ["vc_wrench"] = true,
    ["weapon_catswep"] = true,
    ["weapon_dogswep"] = true,
    ["bandage"] = true,
    ["smedicmod_defrib"] = true,
    ["smedicmod_admindefrib"] = true,
    ["smedicmod_medkit"] = true,
    ["smedicmod_syrheal"] = true,
    ["smedicmod_syrpoison"] = true,
    ["mkfishs_rod"] = true,
    ["mkmecanic_wrench"] = true,
    ["weapon_357"] = true,
    ["weapon_ar2"] = true,
    ["weapon_bugbait"] = true,
    ["weapon_crossbow"] = true,
    ["weapon_crowbar"] = true,
    ["weapon_frag"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_pistol"] = true,
    ["weapon_rpg"] = true,
    ["weapon_shotgun"] = true,
    ["weapon_slam"] = true,
    ["weapon_smg1"] = true,
    ["weapon_stunstick"] = true,
    ["dps_weapon"] = true,
    ["weapon_rpt_finebook"] = true,
    ["weapon_rpt_stungun"] = true,
    ["weapon_rpt_handcuff"] = true,
    ["weapon_rpt_wrench"] = true,
    ["weapon_stungun"] = true,
    ["bkeypads_cracker"] = true,
    ["tfa_eft_glock17_christmas"] = true,
    ["tfa_ins2_cz805_chrismas"] = true,
    ["tfa_ins2_asval_noel"] = true,
    ["tfa_ins2_akm_noel"] = true,
    ["tfa_usp_noel"] = true,
    ["rust_bow"] = true,
    ["tfa_ins2_deagle"] = true,
    ["tfa_ins2_wpn_steyrmp40"] = true,
    ["tfa_ins2_wpn_hkmp5kpdw"] = true,
    ["tfa_ins2_scar_h_ssr"] = true,
    ["tfa_ins2_wpn_ak74izh"] = true,
    ["tfa_ins2_l85a2"] = true,
    ["tfa_ins2_mk18"] = true,
    ["tfa_ins2_famas"] = true,
    ["tfa_ins2_eftm4a1"] = true,
    ["tfa_ins2_spas12"] = true,
    ["tfa_custom_ranger"] = true,
    ["tfa_ins2_remington_m870"] = true,
    ["tfa_ins2_remington_m24_sws"] = true,
    ["tfa_cod_accuracy_international_l115a3"] = true,
    ["tfa_ins2_warface_cheytac_m200"] = true,
    ["tfa_ins2_warface_amp_dsr1_nikke_d"] = true,
    ["tfa_ins2_arx160"] = true,
    ["weapon_squid_knife"] = true,
    ["weapon_neon_rifle"] = true,
    ["tfa_ins2_akvalentin"] = true,
    ["tfa_bat"] = true,
    ["tfa_cane"] = true,
    ["tfa_paddle"] = true,
    ["tfa_paddle2"] = true,
    ["tfa_pump"] = true,
    ["tfa_rose"] = true,
    ["tfa_roses"] = true,
    ["tfa_whip"] = true,
    ["tfa_whip2"] = true,
    ["tfa_wine"] = true,
    ["tfa_mw_aac_deepspace"] = true,
    ["tfa_knif_pool_m"] = true,
    ["tfa_watergun"] = true,
    ["bkeycard"] = true,
    ["ins2_ddm4v5"] = true,
    -- cocktails Molotov (sunseteasy_pompier)
    ["weapon_sunseteasy_molotov"] = true,
    ["weapon_sunseteasy_pyromane"] = true
}

-- A table of weapons that cannot be invholstered. Works identically to the above table but exclusively for weapons and /invholster
itemstore.config.InvholsterDisabled = {
	[ "m9k_harpoon" ] = true,
	-- metier journaliste (sunseteasy_journaliste) : appareil, pile de journaux et journal achete
	[ "sunseteasy_appareil_photo" ] = true,
	[ "sunseteasy_journal_vente" ] = true,
	[ "sunseteasy_journal" ] = true,
	-- kit de reparation (sunseteasy_kitreparation)
	[ "weapon_sunseteasy_kitreparation" ] = true,
}

-- Custom items. Defining these will allow server owners to make certain
-- entities pickupable... but may not work 100%. If this is the case, you will probably
-- need to code the item definition yourself.
-- Format for each entry is:
-- <entity class> = { "<name>", "<description>", <stackable (optional)> }
itemstore.config.CustomItems = {
	-- mkcocaine_resellbox = { "Boîte de Cocaine", "Boîte de productio de Cocaine", true },
}
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/containers.lua",[=[
itemstore.containers = {}
itemstore.containers.Active = {}

local Container = {}

AccessorFunc( Container, "Owner", "Owner" )
AccessorFunc( Container, "Suppressed", "Suppressed", FORCE_BOOL )
AccessorFunc( Container, "Width", "Width", FORCE_NUMBER )
AccessorFunc( Container, "Height", "Height", FORCE_NUMBER )
AccessorFunc( Container, "Pages", "Pages", FORCE_NUMBER )

function Container:GetID()
	return self.ID
end

function Container:IsValid()
	return self:GetID() and itemstore.containers.Active[ self:GetID() ] == self
end

function Container:Remove()
	itemstore.containers.Remove( self:GetID() )
end

function Container:GetPageSize()
	return self:GetWidth() * self:GetHeight()
end

function Container:GetPageFromSlot( slot )
	return math.ceil( slot / self:GetPageSize() )
end

function Container:SetSize( w, h, pages )
	self:SetWidth( w )
	self:SetHeight( h )
	self:SetPages( pages )

	self:QueueSync()
end

function Container:GetSize()
	return self:GetPageSize() * self:GetPages()
end

function Container:CoordsToSlot( x, y, p )
	return ( ( p - 1 ) * self:GetPageSize() ) + ( ( y - 1 ) * self:GetWidth() + x )
end

function Container:GetItems()
	return self.Items
end

function Container:GetItem( slot )
	return self.Items[ slot ]
end

function Container:SetItem( slot, item )
	if item and not item:IsValid() then return end

	slot = math.floor( slot )

	if slot >= 1 and slot <= self:GetSize() then
		if self:RunCallbacks( "set", slot, item ) == false then return end

		self.Items[ slot ] = item

		if item then
			item.Container = self
			item.Slot = slot
		end

		if SERVER then self:QueueSync() end
	end
end

function Container:FirstEmptySlot()
	for i = 1, self:GetSize() do
		if not self:GetItem( i ) then
			return i
		end
	end

	return false
end

function Container:CanFit( item )
	for i = 1, self:GetSize() do
		local merge_item = self:GetItem( i )

		if merge_item and merge_item:CanMerge( item ) then
			return true
		end
	end

	return self:FirstEmptySlot() ~= false
end

function Container:AddItem( item, dontmerge )
	if not dontmerge then
		for i = 1, self:GetSize() do
			local merge_item = self:GetItem( i )

			if merge_item and merge_item:CanMerge( item ) then
				merge_item:Merge( item )
				self:QueueSync()

				return i, merge_item
			end
		end
	end

	local slot = self:FirstEmptySlot()

	if slot then
		self:SetItem( slot, item )
		return slot
	end

	return false
end

function Container:HasItem( item_class )
	for k, v in pairs( self:GetItems() ) do
		if v:GetClass() == item_class then
			return k
		end
	end

	return false
end

function Container:CountItems( item_class )
	local amount = 0

	for _, item in pairs( self:GetItems() ) do
		if item:GetClass() == item_class then
			amount = amount + item:GetAmount()
		end
	end

	return amount
end

-- 76561197987428962

function Container:TakeItems( item_class, amount )
	local amount_taken = 0

	self:Suppress( function()
		for k, v in pairs( self:GetItems() ) do
			if v:GetClass() == item_class then
				local amount_to_take = v:GetAmount()
				amount_to_take = math.Clamp( amount_to_take, 0, amount )

				v:SetAmount( v:GetAmount() - amount_to_take )

				if v:GetAmount() <= 0 then
					self:SetItem( k, nil )
				end

				amount_taken = amount_taken + amount_to_take
				amount = amount - amount_to_take
			end
		end

		return true
	end )

	return amount_taken
end

function Container:GetDefaultPermissions()
	return self.DefaultPermissions
end

function Container:GetPermissions( pl )
	return self.Permissions[ pl ] or self:GetDefaultPermissions()
end

function Container:SetDefaultPermissions( read, write )
	self.DefaultPermissions = { Read = read, Write = write }
end

function Container:SetPermissions( pl, read, write )
	self.Permissions[ pl ] = { Read = read, Write = write }
end

function Container:CanRead( pl, ... )
	local res = hook.Call( "ItemStoreCanRead", nil, self, pl, ... )
	if res ~= nil then
		return res
	end

	if self.Permissions[ pl ] then
		return self.Permissions[ pl ].Read
	end

	local res = self:RunCallbacks( "read", pl, ... )
	if res ~= nil then
		return res
	end

	return self.DefaultPermissions.Read
end

function Container:CanWrite( pl, action, ... )
	local res = hook.Call( "ItemStoreCanWrite", nil, self, pl, action, ... )
	if res ~= nil then
		return res
	end

	if self.Permissions[ pl ] then
		return self.Permissions[ pl ].Write
	end

	local res = self:RunCallbacks( "write", pl, action, ... )
	if res ~= nil then
		return res
	end

	return self.DefaultPermissions.Write
end

function Container:AddCallback( name, func )
	if not self.Callbacks[ name ] then
		self.Callbacks[ name ] = {}
	end

	return table.insert( self.Callbacks[ name ], func )
end

function Container:RemoveCallback( name, id )
	if self.Callbacks[ name ] then
		self.Callbacks[ name ][ id ] = nil
	end
end

function Container:RunCallbacks( name, ... )
	if self.Callbacks[ name ] then
		for _, func in pairs( self.Callbacks[ name ] ) do
			local res = func( self, ... )

			if res ~= nil then
				return res
			end
		end
	end
end

function Container:GetSyncTargets()
	local players = {}

	for _, pl in ipairs( player.GetAll() ) do
		if self:CanRead( pl ) then
			table.insert( players, pl )
		end
	end

	return players
end

function Container:Suppress( func )
	self:SetSuppressed( true )
		local sync = func()
	self:SetSuppressed( false )

	if sync then self:QueueSync() end
end

function Container:QueueSync()
	self.ShouldSync = true

	-- Track only the containers that actually need a sync so the Tick hook can
	-- walk them directly instead of scanning every active container each frame.
	if SERVER and itemstore.containers.Dirty then
		itemstore.containers.Dirty[ self ] = true
	end
end

function Container:Sync( pl )
	if SERVER then itemstore.containers.Sync( self:GetID(), pl ) end
end

function itemstore.Container( w, h, pages, dontnetwork )
	local con = {
		ShouldSync = false,

		Width = w or 4,
		Height = h or 4,
		Pages = pages or 1,

		Owner = nil,
		Callbacks = {},
		Permissions = {},
		DefaultPermissions = { Read = false, Write = false },

		Items = {}
	}

	setmetatable( con, { __index = Container } )

	if not dontnetwork then
		con.ID = table.insert( itemstore.containers.Active, con )
		con:Sync()
	end

	return con
end

function itemstore.containers.Get( id )
	return itemstore.containers.Active[ id ]
end

function itemstore.containers.Remove( id )
	itemstore.containers.Active[ id ] = nil
end

if SERVER then
	AddCSLuaFile()

	-- Set of containers flagged dirty by QueueSync(), processed once per Tick.
	itemstore.containers.Dirty = itemstore.containers.Dirty or {}

	util.AddNetworkString( "ItemStoreSync" )
	function itemstore.containers.Sync( id, pl )
		local con = itemstore.containers.Active[ id ]

		if not con then return end
		if con:GetSuppressed() then return end

		-- No longer using WriteTable! Net usage has been cut to less than half
		-- This is still pretty damn unoptimized though
		-- Ideally we send only the item that's changing...
		-- But unfortunately it's a bit more complicated than that due to
		-- an item's ability to modify other slots in a container
		net.Start( "ItemStoreSync" )
			net.WriteUInt( con:GetID(), 32 )

			net.WriteUInt( con:GetWidth(), 8 )
			net.WriteUInt( con:GetHeight(), 8 )
			net.WriteUInt( con:GetPages(), 8 )

			net.WriteUInt( table.Count( con.Items ), 16 )

			for k, v in pairs( con.Items ) do
				net.WriteUInt( k, 16 )

				local id = util.NetworkStringToID( v.Class )

				if id == 0 then
					if v.Class then
						error( string.format( "[ItemStore] Tried to send data for unnetworked item %s", v.Class ) )
					else
						error( "[ItemStore] Tried to send data for a classless item" )
					end
				end

				net.WriteUInt( id, 16 )
				v:WriteNetworkData()
			end
		net.Send( pl or con:GetSyncTargets() )
	end

	hook.Add( "Tick", "ItemStoreSyncContainers", function()
		local dirty = itemstore.containers.Dirty

		for con in pairs( dirty ) do
			dirty[ con ] = nil

			if con.ShouldSync then
				con.ShouldSync = false
				con:Sync()
			end
		end
	end )
else
	itemstore.containers.Panels = {}

	function itemstore.containers.UpdatePanels( id )
		for k, v in pairs( itemstore.containers.Panels ) do
			if IsValid( v ) then
				if v:GetContainerID() == id then
					v:Refresh()
				end
			else
				itemstore.containers.Panels[ k ] = nil
			end
		end
	end

	net.Receive( "ItemStoreSync", function()
		local id = net.ReadUInt( 32 )
		local w, h = net.ReadUInt( 8 ), net.ReadUInt( 8 )
		local pages = net.ReadUInt( 8 )

		local con = itemstore.Container( w, h, pages, true )

		for i = 1, net.ReadUInt( 16 ) do
			local slot = net.ReadUInt( 16 )

			local class = util.NetworkIDToString( net.ReadUInt( 16 ) )
			local item = itemstore.Item( class )
			
			item:ReadNetworkData()

			con:SetItem( slot, item )
		end

		con.ID = id
		itemstore.containers.Active[ id ] = con

		itemstore.containers.UpdatePanels( id )
	end )
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/gamemodeproviders/darkrp.lua",[=[
function PROVIDER:GetMoney( pl )
	return pl:getDarkRPVar( "money" )
end

if SERVER then
	function PROVIDER:SetMoney( pl, money )
		pl:setDarkRPVar( "money", money )
		if DarkRP.storeMoney then DarkRP.storeMoney( pl, money ) end
	end

	if itemstore.config.EnableInvholster then
		itemstore.AddCommand( "invholster", function( pl, args )
			if not pl:CanUseInventory() then return end

			local wep = pl:GetActiveWeapon()
			if not IsValid( wep ) then return end

			-- This code is not mine, I'm simply copypasting DarkRP stuff right here.
			if not IsValid(wep) or not wep:GetModel() or wep:GetModel() == "" then
				DarkRP.notify(pl, 1, 4, DarkRP.getPhrase("cannot_drop_weapon"))
				return
			end

			if itemstore.config.DisabledItems[ wep:GetClass() ] then
				DarkRP.notify(pl, 1, 4, DarkRP.getPhrase("cannot_drop_weapon"))
				return
			end

			if itemstore.config.InvholsterDisabled[ wep:GetClass() ] then
				DarkRP.notify(pl, 1, 4, DarkRP.getPhrase("cannot_drop_weapon"))
				return
			end

			if GAMEMODE.Config.restrictdrop then
				local found = false
				for k,v in pairs(CustomShipments) do
					if v.entity == wep:GetClass() then
						found = true
						break
					end
				end

				if not found then return end
			end

			local canDrop = hook.Call("canDropWeapon", GAMEMODE, pl, wep)
			if not canDrop then
				DarkRP.notify(pl, 1, 4, DarkRP.getPhrase("cannot_drop_weapon"))
				return
			end
			-- and back to our regularly scheduled coding

			local item = itemstore.Item( "spawned_weapon" )

			item:SetData( "Class", wep:GetClass() )
			item:SetData( "Amount", 1 )
			item:SetData( "Model", wep:GetModel() )
			item:SetData( "Clip1", wep:Clip1() )
			item:SetData( "Clip2", wep:Clip2() )

			if not pl.Inventory:CanFit( item ) then
				DarkRP.notify( pl, 1, 4, "Your inventory is full!" )
				return 
			end

			if itemstore.config.InvholsterTakesAmmo then
				local ammotype = wep:GetPrimaryAmmoType()

				if ammotype and ammotype ~= "none" then -- to be entirely honest I'm not sure if it returns nil or "none"
					local ammo = pl:GetAmmoCount( ammotype )

					item:SetData( "Ammo", ammo )
					pl:RemoveAmmo( ammo, ammotype )
				end
			end

			pl:StripWeapon( wep:GetClass() )
			pl.Inventory:AddItem( item )
		end )
	end
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/gamemodes.lua",[=[
itemstore.gamemodes = {}

PROVIDER = {}
include( "gamemodeproviders/" .. itemstore.config.GamemodeProvider .. ".lua" )
if SERVER then AddCSLuaFile( "gamemodeproviders/" .. itemstore.config.GamemodeProvider .. ".lua" ) end
itemstore.gamemodes.Provider = PROVIDER
PROVIDER = nil

assert( itemstore.gamemodes.Provider, "[ItemStore] Gamemode provider not found" )

function itemstore.gamemodes.Run( func_name, ... )
	local func = itemstore.gamemodes.Provider[ func_name ]
	if not func then return end

	return func( itemstore.gamemodes.Provider, ... )
end

function itemstore.gamemodes.GetMoney( pl )
	return itemstore.gamemodes.Run( "GetMoney", pl )
end

if SERVER then
	function itemstore.gamemodes.SetMoney( pl, money )
		return itemstore.gamemodes.Run( "SetMoney", pl, money )
	end

	function itemstore.gamemodes.GiveMoney( pl, money )
		return itemstore.gamemodes.SetMoney( pl, itemstore.gamemodes.GetMoney( pl ) + money )
	end

	function itemstore.gamemodes.AddCommand( command, info, func )
		return itemstore.gamemodes.Run( "AddCommand", command, info, func )
	end

	itemstore.AddCommand( "trade", function( pl, args )
		args = table.concat( args, " " )

		if not pl:CanUseInventory() then
			pl:ChatPrint( itemstore.Translate( "cant_access_inventory" ) )
			return
		end

		if not itemstore.config.TradingEnabled then
			return
		end

		if pl.TradingCooldown and pl.TradingCooldown > CurTime() then
			pl:ChatPrint( itemstore.Translate( "trading_cooldown" ) )
			return
		end

		local target = pl:GetEyeTrace().Entity

		if args ~= "" then
			for _, pl in ipairs( player.GetAll() ) do
				if string.find( string.lower( pl:Name() ), string.lower( args ), 1, true ) then
					target = pl
				end
			end
		end

		if not IsValid( target ) or not target:IsPlayer() then
			pl:ChatPrint( itemstore.Translate( "player_not_found" ) )
			return
		end

		-- Trading with yourself produces a broken, shared trade state.
		if target == pl then
			pl:ChatPrint( itemstore.Translate( "player_not_found" ) )
			return
		end

		if not target:CanUseInventory() then
			pl:ChatPrint( itemstore.Translate( "partner_cant_access_inventory" ) )
			return
		end

		if pl.Trade then
			pl:ChatPrint( itemstore.Translate( "already_in_trade" ) )
			return
		end

		if target.Trade then
			pl:ChatPrint( itemstore.Translate( "partner_is_in_trade" ) )
			return
		end

		if itemstore.config.TradeDistance ~= 0 and pl:GetPos():Distance( target:GetPos() ) > itemstore.config.TradeDistance then
			pl:ChatPrint( itemstore.Translate( "too_far_away" ) )
			return
		end

		itemstore.Trade( pl, target )

		pl.TradingCooldown = CurTime() + itemstore.config.TradeCooldown
	end )

	itemstore.AddCommand( "inv", function( pl )
		pl:OpenContainer( pl.Inventory:GetID(), itemstore.Translate( "inventory" ), true )
	end )

	itemstore.AddCommand( "pickup", function( pl )
		pl:PickupItem()
	end )
end

hook.Add( "PostGamemodeLoaded", "ItemStoreGamemodeLoad", function()
	itemstore.gamemodes.Run( "Load" )
end )
]=])

