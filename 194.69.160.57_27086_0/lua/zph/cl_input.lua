-- oink.industries
-- lua source: lua/zph/cl_input.lua
-- Жекіч Phone: керування як у gphone (віртуальний курсор усередині екрана телефона)
--   Лівий Alt (zph_cursor_key) - увімкнути / вимкнути курсор (коли курсор увімкнено, камера нерухома, миша рухає курсор по екрану)
--   ЛКМ  - тап (затиснути і тягнути по списку - скрол)
--   ПКМ телефон не чіпає: лежачи в рагдолі вона тягне руку (аддон zcity_ragdoll)
--   Свайп (затиснути ЛКМ і тягнути вліво/вправо) - сторінки домашнього екрана, у застосунку вправо = назад
--   Свайп угору від нижнього краю - вийти зі застосунку
--   Колесо миші - скрол списку під курсором
--   ESC  - назад / закрити
-- Справжній курсор Windows більше не використовується, тому кліки не залежать від проекції панелі.
ZPH = ZPH or {}
local UI = ZPH.UI
local S = ZPH.S

ZPH.Cur = ZPH.Cur or { x = 0, y = 0 }
ZPH.CursorOn = true
ZPH.HoverSet = {}

local cv_sens = CreateClientConVar("zph_sens", "1", true, false, "phone cursor sensitivity (0.1 - 3)")
local cv_bigkey = CreateClientConVar("zph_bigscreen_key", tostring(KEY_B), true, false, "key that toggles the big phone screen (KEY_* number, default B)")

function ZPH.GetSens() return math.Clamp(cv_sens:GetFloat(), 0.1, 3) end
function ZPH.SetSens(v) RunConsoleCommand("zph_sens", string.format("%.2f", math.Clamp(v, 0.1, 3))) end
function ZPH.BigScreenKey()
	local k = cv_bigkey:GetInt()
	if k <= KEY_NONE or k >= BUTTON_CODE_COUNT then return KEY_B end
	return k
end

local cv_cursorkey = CreateClientConVar("zph_cursor_key", tostring(KEY_LALT), true, false, "key that toggles the phone cursor (KEY_* number, default left Alt)")
function ZPH.CursorKey()
	local k = cv_cursorkey:GetInt()
	if k <= KEY_NONE or k >= BUTTON_CODE_COUNT then return KEY_LALT end
	return k
end

-- назва клавіші для людини
local KEY_TITLES = { [KEY_NONE] = "None", [KEY_LALT] = "Left Alt", [KEY_RALT] = "Right Alt", [KEY_LSHIFT] = "Left Shift", [KEY_RSHIFT] = "Right Shift",
	[KEY_LCONTROL] = "Left Ctrl", [KEY_RCONTROL] = "Right Ctrl", [KEY_CAPSLOCK] = "Caps Lock", [KEY_SPACE] = "Space", [KEY_TAB] = "Tab" }
function ZPH.KeyTitle(k)
	return KEY_TITLES[k] or string.upper(input.GetKeyName(k) or "?")
end

-- чат відкритий - літера B не повинна перемикати екран
local chatting = false
hook.Add("StartChat", "ZPH_ChatOpen", function() chatting = true end)
hook.Add("FinishChat", "ZPH_ChatClose", function() chatting = false end)
local lastBigDown = false
local PM = FindMetaTable("Panel")
local baseMP = PM.OnMousePressed

local Down -- поточне натискання ЛКМ
local lastLeftDown = false
local Keyboard, KeyboardTarget

-- Клавіша курсора спрацьовує, коли її відпустили після короткого натискання, бо лише тоді зрозуміло,
-- що це не Alt+Tab: під час перемикання вікон гра втрачає фокус або бачить Tab.
local CURSOR_TAP_MAX = 0.5
local lastCursorDown, cursorPressedAt = false, nil

local function CursorKeyThink(active, typing)
	local down = active and not typing and input.IsKeyDown(ZPH.CursorKey()) or false
	if ZPH.CapturingKey or not system.HasFocus() or input.IsKeyDown(KEY_TAB) then cursorPressedAt = nil end
	if down and not lastCursorDown and not ZPH.CapturingKey then
		cursorPressedAt = RealTime()
	end
	local toggled = false
	if not down and lastCursorDown and cursorPressedAt and RealTime() - cursorPressedAt <= CURSOR_TAP_MAX then
		toggled = true
	end
	if not down then cursorPressedAt = nil end
	lastCursorDown = down
	return toggled
end

local function ApplyKeyText(value)
	local target = KeyboardTarget
	if not IsValid(target) then return end
	target:SetText(value)
	if target.SetCaretPos then target:SetCaretPos(#value) end
	if isfunction(target.OnChange) then target:OnChange() end
end

local function RemoveLastCharacter(value)
	local index = #value
	while index > 0 do
		local byte = string.byte(value, index)
		if byte < 128 or byte >= 192 then break end
		index = index - 1
	end
	return string.sub(value, 1, math.max(0, index - 1))
end

function ZPH.CloseKeyboard()
	local panel = Keyboard
	Keyboard, KeyboardTarget = nil, nil
	ZPH.KeyboardTarget = nil
	local focus = vgui.GetKeyboardFocus()
	if IsValid(ZPH.Phone) and IsValid(focus) and focus ~= ZPH.Phone and focus:HasParent(ZPH.Phone) then
		focus:KillFocus()
	end
	if IsValid(ZPH.Phone) then ZPH.Phone:SetKeyboardInputEnabled(false) end
	if IsValid(panel) then panel:Remove() end
end

local function OpenKeyboard(target)
	if not IsValid(target) or not target.ZPH_Numeric or not IsValid(ZPH.Screen) or not IsValid(ZPH.Phone) then return end
	if IsValid(Keyboard) and KeyboardTarget == target then return end
	if IsValid(Keyboard) then ZPH.CloseKeyboard() end
	KeyboardTarget = target
	ZPH.KeyboardTarget = target
	ZPH.Phone:SetKeyboardInputEnabled(true)
	target:RequestFocus()
	if target.SetCaretPos then target:SetCaretPos(#(target:GetText() or "")) end

	local overlay = vgui.Create("DPanel", ZPH.Screen)
	Keyboard = overlay
	overlay:SetPos(0, 0)
	overlay:SetSize(ZPH.Screen:GetSize())
	overlay:SetZPos(10000)
	overlay:SetMouseInputEnabled(true)
	local w, h = overlay:GetSize()
	local pad, gap = S(8), S(4)
	local keyH = math.max(S(28), math.min(S(38), math.floor(h * 0.043)))
	local titleH, valueH, footerH = S(24), S(32), S(32)
	local boardH = pad * 2 + titleH + gap + valueH + gap + keyH * 4 + gap * 4 + footerH
	local boardY = h - boardH
	local innerW = w - pad * 2
	local title = string.Trim(tostring(target.Placeholder or ""))
	if title == "" then title = target.ZPH_Numeric and "Amount" or "Enter text" end

	overlay.Paint = function(s, ww, hh)
		draw.RoundedBox(0, 0, 0, ww, hh, Color(0, 0, 0, 45))
		draw.RoundedBox(S(14), 0, boardY, ww, boardH + S(18), Color(25, 28, 37))
		draw.SimpleText(UI.Trunc(title, "ZPH.sm", innerW * 0.48), "ZPH.sm", pad, boardY + pad + titleH / 2, Color(190, 197, 209), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local activeTarget = IsValid(KeyboardTarget) and KeyboardTarget or nil
		local numeric = IsValid(activeTarget) and activeTarget.ZPH_Numeric == true
		draw.SimpleText(numeric and "Enter an amount" or "Enter text", "ZPH.sm", ww - pad, boardY + pad + titleH / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		local value = IsValid(activeTarget) and activeTarget:GetText() or ""
		draw.RoundedBox(S(8), pad, boardY + pad + titleH + gap, innerW, valueH, Color(15, 18, 26))
		draw.SimpleText(UI.Trunc(value, "ZPH.md", innerW - S(16)), "ZPH.md", pad + S(8), boardY + pad + titleH + gap + valueH / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	overlay.OnMousePressed = function() ZPH.CloseKeyboard() end
	overlay.Think = function()
		if not IsValid(KeyboardTarget) then ZPH.CloseKeyboard() end
	end

	local function AddKey(label, x, y, width, action, color)
		local button = vgui.Create("DButton", overlay)
		button:SetText("")
		button:SetPos(x, y)
		button:SetSize(width, keyH)
		button:SetZPos(2)
		button.Paint = function(s, bw, bh)
			local base = color or Color(0, 151, 255)
			local hot = s:IsHovered()
			draw.RoundedBox(S(18), 0, 0, bw, bh, hot and Color(math.min(255, base.r + 25), math.min(255, base.g + 22), math.min(255, base.b + 10)) or base)
			draw.SimpleText(label, "ZPH.md", bw / 2, bh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		button.DoClick = function()
			if not IsValid(KeyboardTarget) then ZPH.CloseKeyboard() return end
			UI.KeyClick()
			if action then action() end
		end
		return button
	end

	local firstKeyY = boardY + pad + titleH + gap + valueH + gap
	if target.ZPH_Numeric then
		local unitW = (innerW - gap * 2) / 3
		local rows = { { "1", "2", "3" }, { "4", "5", "6" }, { "7", "8", "9" } }
		for rowIndex, row in ipairs(rows) do
			for column, character in ipairs(row) do
				local digit = character
				local x = pad + (column - 1) * (unitW + gap)
				local y = firstKeyY + (rowIndex - 1) * (keyH + gap)
				AddKey(digit, x, y, unitW, function()
					ApplyKeyText((KeyboardTarget:GetText() or "") .. digit)
				end)
			end
		end
		local bottomY = firstKeyY + 3 * (keyH + gap)
		AddKey("C", pad, bottomY, unitW, function() ApplyKeyText("") end, Color(57, 62, 74))
		AddKey("0", pad + unitW + gap, bottomY, unitW, function()
			ApplyKeyText((KeyboardTarget:GetText() or "") .. "0")
		end)
		AddKey("←", pad + 2 * (unitW + gap), bottomY, unitW, function()
			ApplyKeyText(RemoveLastCharacter(KeyboardTarget:GetText() or ""))
		end, Color(57, 62, 74))
	end

	local doneY = firstKeyY + 4 * (keyH + gap)
	AddKey("Done", pad, doneY, innerW, function() ZPH.CloseKeyboard() end, Color(0, 151, 255))
	ZPH.CursorOn = true
	ZPH.Cur.x = w / 2
	ZPH.Cur.y = firstKeyY + keyH * 1.5 + gap
end

-- ===== Коли керування активне =====
-- Під час складання Duo натискання не працюють, але курсор лишається ввімкненим: погляд не сіпається
local function InPhone()
	if not IsValid(ZPH.Phone) or not IsValid(ZPH.Screen) then return false end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return false end
	if not ZPH.Forced then
		local w = lp:GetActiveWeapon()
		if not IsValid(w) or w:GetClass() ~= "zph_phone" then return false end
	end
	if IsValid(g_SpawnMenu) and g_SpawnMenu:IsVisible() then return false end
	if gui.IsConsoleVisible() or gui.IsGameUIVisible() then return false end
	if vgui.CursorVisible() then
		local focus = vgui.GetKeyboardFocus()
		if not IsValid(focus) or (focus ~= ZPH.Phone and not focus:HasParent(ZPH.Phone)) then return false end
	end
	return ZPH.RaiseK() >= 1
end

ZPH.InPhone = InPhone

local function Active()
	return InPhone() and not ZPH.FoldAnim
end

function ZPH.InputReset(W, H)
	ZPH.CloseKeyboard()
	ZPH.Cur.x, ZPH.Cur.y = W / 2, H * 0.62
	ZPH.CursorOn = true
	ZPH.HoverSet = {}
	Down = nil
	ZPH.SwipeDX = 0
	lastLeftDown = false
end

-- ===== Координати панелі відносно екрана телефона =====
local function Offset(pnl)
	local ax, ay, n = 0, 0, 0
	local p = pnl
	while IsValid(p) and n < 40 do
		if p == ZPH.Phone then return ax, ay end
		local x, y = p:GetPos()
		ax, ay = ax + x, ay + y
		p = p:GetParent()
		n = n + 1
	end
end

-- Look for text fields at the virtual pointer even when a parent VGUI panel
-- does not expose mouse input. This avoids losing the click in nested modals.
local function TextEntryAt(pnl, x, y)
	if pnl.ClassName == "DTextEntry" then
		if pnl.GetDisabled and pnl:GetDisabled() then return end
		return pnl
	end
	local kids = pnl:GetChildren()
	local arr = {}
	for i, child in ipairs(kids) do arr[i] = { panel = child, z = child:GetZPos(), i = i } end
	table.sort(arr, function(a, b) if a.z ~= b.z then return a.z > b.z end return a.i > b.i end)
	for _, item in ipairs(arr) do
		local child = item.panel
		if IsValid(child) and child:IsVisible() and child:GetAlpha() > 0 then
			local cx, cy = child:GetPos()
			local cw, ch = child:GetSize()
			if x >= cx and x < cx + cw and y >= cy and y < cy + ch then
				local found = TextEntryAt(child, x - cx, y - cy)
				if found then return found end
				if child.ClassName == "DTextEntry" then return child end
			end
		end
	end
end

-- Усі панелі телефона бачать віртуальний курсор замість справжнього
local oldCP = PM.CursorPos
function PM:CursorPos()
	if IsValid(ZPH.Phone) then
		local ax, ay = Offset(self)
		if ax then return ZPH.Cur.x - ax, ZPH.Cur.y - ay end
	end
	return oldCP(self)
end

local oldIH = PM.IsHovered
function PM:IsHovered()
	if IsValid(ZPH.Phone) then
		if ZPH.HoverSet[self] then return true end
		if Offset(self) then return false end
	end
	return oldIH(self)
end

-- Висота зони біля нижнього краю, звідки починається свайп додому, і яку частку екрана треба пройти
local TOP_ZONE = 58 -- звідси тягнеться шторка
local HOME_ZONE = 44
local HOME_COMMIT = 0.16

-- ===== Search панелі під курсором =====
local function Hit(pnl, x, y)
	local kids = pnl:GetChildren()
	local arr = {}
	for i, k in ipairs(kids) do arr[i] = { k = k, z = k:GetZPos(), i = i } end
	table.sort(arr, function(a, b) if a.z ~= b.z then return a.z > b.z end return a.i > b.i end)
	for _, e in ipairs(arr) do
		local k = e.k
		if IsValid(k) and k:IsVisible() and k:GetAlpha() > 0 and not k.ZPH_Closing then
			local kx, ky = k:GetPos()
			local kw, kh = k:GetSize()
			if x >= kx and x < kx + kw and y >= ky and y < ky + kh then
				local deeper = Hit(k, x - kx, y - ky)
				if deeper then return deeper end
				if k:IsMouseInputEnabled() then return k end
				-- Новий DPanel успадковує вимкнену мишу від телефона, тому тут дивимось, чи він узагалі чекає на натискання
				if k.ClassName == "DPanel" and (isfunction(k.DoClick) or k.OnMousePressed or isfunction(k.OnZPHWheel)) then return k end
			end
		end
	end
end

-- Натискання могло щойно закрити телефон (кнопка Unfold, купівля): екрана тоді вже немає
local function HitAtCursor()
	if not IsValid(ZPH.Screen) then return nil end
	return Hit(ZPH.Screen, ZPH.Cur.x, ZPH.Cur.y) or ZPH.Screen
end

local function Pressable(p)
	local n = 0
	while IsValid(p) and p ~= ZPH.Phone and n < 40 do
		if isfunction(p.DoClick) then
			if p.GetDisabled and p:GetDisabled() then return nil end
			return p, "click"
		end
		if p.OnMousePressed ~= baseMP then return p, "mp" end
		p = p:GetParent()
		n = n + 1
	end
end

-- панель, що сама обробляє вертикальне перетягування (стрічка TikTok): OnZPHVDrag(dy, done, dt)
local function VDragOf(p)
	local n = 0
	while IsValid(p) and p ~= ZPH.Phone and n < 40 do
		if isfunction(p.OnZPHVDrag) then return p end
		p = p:GetParent()
		n = n + 1
	end
end

local function ScrollOf(p)
	local n = 0
	while IsValid(p) and p ~= ZPH.Phone and n < 40 do
		if p.VBar and p.VBar.SetScroll then return p end
		p = p:GetParent()
		n = n + 1
	end
end

-- чи можна з цієї панелі почати свайп (слайдери, карта тощо самі обробляють перетягування)
local function Swipeable(p)
	local n = 0
	while IsValid(p) and p ~= ZPH.Phone and n < 40 do
		if p.ZPH_NoSwipe then return false end
		p = p:GetParent()
		n = n + 1
	end
	return true
end

-- Модальне вікно закривається само: свайп додому під ним не працює.
-- Карта й слайдери забороняють лише бічний свайп, тож із них вийти можна.
local function InModal(p)
	local n = 0
	while IsValid(p) and p ~= ZPH.Phone and n < 40 do
		if p.ZPH_Modal then return true end
		p = p:GetParent()
		n = n + 1
	end
	return false
end

-- ===== Натискання =====
function ZPH.PressDown()
	local hit = HitAtCursor()
	if not hit then return end
	-- Search the whole phone tree first. Nested Marketplace modals and scroll
	-- canvases can make the deepest mouse-hit panel different from the entry.
	local textEntry = TextEntryAt(ZPH.Screen, ZPH.Cur.x, ZPH.Cur.y)
	if not textEntry then
		local hitX, hitY = Offset(hit)
		textEntry = hitX and TextEntryAt(hit, ZPH.Cur.x - hitX, ZPH.Cur.y - hitY) or nil
	end
	local parent, depth = hit, 0
	while not textEntry and IsValid(parent) and parent ~= ZPH.Phone and depth < 40 do
		if parent.ClassName == "DTextEntry" then textEntry = parent break end
		parent = parent:GetParent()
		depth = depth + 1
	end
	local focus = vgui.GetKeyboardFocus()
	if textEntry and textEntry.ZPH_Numeric then
		OpenKeyboard(textEntry)
		Down = nil
		return
	elseif textEntry then
		if IsValid(Keyboard) then ZPH.CloseKeyboard() end
		if IsValid(focus) and focus ~= textEntry and focus:HasParent(ZPH.Phone) then focus:KillFocus() end
		ZPH.Phone:SetKeyboardInputEnabled(true)
		textEntry:RequestFocus()
		if textEntry.ZPH_OnTap then textEntry:ZPH_OnTap() end
		hit = textEntry
	elseif not IsValid(Keyboard) and IsValid(focus) and focus ~= ZPH.Phone and focus:HasParent(ZPH.Phone) then
		focus:KillFocus()
	end
	local pr, mode = Pressable(hit)
	Down = { p = pr, mode = mode, x = ZPH.Cur.x, y = ZPH.Cur.y, drag = false, canSwipe = Swipeable(hit), t0 = RealTime() }
	local coverOn = (ZPH.LockBlocksInput and ZPH.LockBlocksInput()) or IsValid(ZPH.GuidePanel)
	if ZPH.CCIsOpen and ZPH.CCIsOpen() then
		-- відкриту шторку можна закрити свайпом угору звідки завгодно, крім повзунків
		Down.ccOpen = Down.canSwipe
		Down.isCC = true
	elseif not textEntry and not IsValid(Keyboard) and not coverOn and ZPH.Cur.y <= S(TOP_ZONE) and not InModal(hit) then
		Down.ccPull = true
	end
	if not Down.isCC and ZPH.LockIsOn and ZPH.LockIsOn() and not coverOn and mode ~= "click" and not Down.ccPull then
		Down.lockSwipe = true
	end
	-- Вихід зі застосунку починається від нижнього краю. Тап там і далі натискає кнопки, жест вмикає лише рух угору.
	if not Down.isCC and not (ZPH.LockBlocksInput and ZPH.LockBlocksInput()) and not (ZPH.LockIsOn and ZPH.LockIsOn()) and not textEntry and not IsValid(Keyboard) and ZPH.Cur.y >= ZPH.Screen:GetTall() - S(HOME_ZONE) then
		-- поки відкритий гайд, під ним ніщо не закривається: свайп працює лише на його навчальній картці
		if IsValid(ZPH.GuidePanel) then
			Down.homeZone = IsValid(ZPH.GuideCard)
		else
			Down.homeZone = IsValid(ZPH.App) and not InModal(hit)
		end
	end
	Down.vd = not textEntry and VDragOf(hit) or nil
	if not textEntry and not Down.vd then
		Down.sp = ScrollOf(hit)
		if Down.sp then Down.s0 = Down.sp.VBar:GetScroll() end
	end
	if pr then
		if mode == "click" then
			pr.Depressed = true
		else
			pr:OnMousePressed(MOUSE_LEFT)
		end
	end
end

function ZPH.PressUp()
	local d = Down
	Down = nil
	ZPH.SwipeDX = 0
	if d and d.axis == "cc" then
		ZPH.CCDragEnd(ZPH.Cur.y - d.y, RealTime() - d.t0)
		return
	end
	if d and d.axis == "lock" then
		ZPH.LockDragEnd(d.y - ZPH.Cur.y, RealTime() - d.t0)
		return
	end
	if d and d.axis == "home" then
		local up = d.y - ZPH.Cur.y
		local flick = RealTime() - d.t0 < 0.3 and up > S(50)
		ZPH.HomeDragEnd(flick or up > ZPH.Screen:GetTall() * HOME_COMMIT)
		return
	end
	if d and d.axis == "y" and IsValid(d.vd) then
		d.vd:OnZPHVDrag(ZPH.Cur.y - d.y, true, RealTime() - d.t0)
		return
	end
	if d and d.axis == "x" then
		local dx = ZPH.Cur.x - d.x
		if math.abs(dx) > S(46) and ZPH.Swipe then ZPH.Swipe(dx < 0 and "left" or "right") end
		return
	end
	if not d or d.drag then return end
	if d.isCC and math.abs(ZPH.Cur.y - d.y) > S(12) then
		if IsValid(d.p) and d.mode == "click" then d.p.Depressed = nil end
		return
	end
	local p = d.p
	if not IsValid(p) then return end
	if d.mode == "click" then
		p.Depressed = nil
		local ax, ay = Offset(p)
		if not ax then return end
		local w, h = p:GetSize()
		local cx, cy = ZPH.Cur.x, ZPH.Cur.y
		if cx >= ax and cx <= ax + w and cy >= ay and cy <= ay + h then
			p:DoClick()
		end
	elseif isfunction(p.OnMouseReleased) then
		p:OnMouseReleased(MOUSE_LEFT)
	end
end

-- ===== Миша -> курсор =====
hook.Add("InputMouseApply", "ZPH_MouseCursor", function(cmd, x, y, ang)
	if not ZPH.CursorOn or not InPhone() then return end
	-- якщо Z-City вже передав цей рух курсору (cl_zcity.lua), удруге не додаємо
	if ZPH.CurFrame == FrameNumber() then cmd:SetViewAngles(ang) return true end
	ZPH.CurFrame = FrameNumber()
	local W, H = ZPH.Phone:GetSize()
	local k = ZPH.GetSens()
	ZPH.Cur.x = math.Clamp(ZPH.Cur.x + x * k, 0, W - 1)
	ZPH.Cur.y = math.Clamp(ZPH.Cur.y + y * k, 0, H - 1)
	cmd:SetViewAngles(ang) -- камера нерухома
	return true
end)

-- колесо миші = скрол списку під курсором
hook.Add("PlayerBindPress", "ZPH_Wheel", function(ply, bind, pressed)
	if not pressed or not ZPH.CursorOn or not Active() then return end
	local dir = string.find(bind, "invnext", 1, true) and 1 or (string.find(bind, "invprev", 1, true) and -1)
	if not dir then return end
	local target = HitAtCursor()
	local panel, n = target, 0
	while IsValid(panel) and panel ~= ZPH.Phone and n < 40 do
		if isfunction(panel.OnZPHWheel) and panel:OnZPHWheel(dir) then return true end
		panel = panel:GetParent()
		n = n + 1
	end
	local sp = ScrollOf(target)
	if sp then sp.VBar:AddScroll(dir) end
	return true
end)

-- наведення + скрол тягненням
hook.Add("Think", "ZPH_InputThink", function()
	local active = Active()
	local leftDown = active and input.IsMouseDown(MOUSE_LEFT) or false

	-- B (або інша клавіша з zph_bigscreen_key): великий екран телефона по центру монітора
	local focus = vgui.GetKeyboardFocus()
	local typing = chatting or (IsValid(focus) and focus.ClassName == "DTextEntry")
	local bigDown = active and not typing and not ZPH.CapturingKey and input.IsKeyDown(ZPH.BigScreenKey()) or false
	if bigDown and not lastBigDown and ZPH.SetBigScreen then
		ZPH.SetBigScreen(not ZPH.BigScreenOn())
		UI.Click()
	end
	lastBigDown = bigDown

	if CursorKeyThink(active, typing) then
		ZPH.CursorOn = not ZPH.CursorOn
		ZPH.CursorHintUntil = RealTime() + 2.5
		if Down and IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
		Down = nil
		ZPH.HoverSet = {}
	end
	-- GPhone також зчитує натискання через input.IsMouseDown: PlayerButtonDown
	-- не надсилає надійних переходів для кнопок миші у всіх режимах гри.
	if ZPH.CursorOn then
		if leftDown and not lastLeftDown then
			ZPH.PressDown()
		elseif not leftDown and lastLeftDown and Down then
			ZPH.PressUp()
		end
	elseif Down then
		if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
		Down = nil
	end
	lastLeftDown = leftDown

	-- палець могли прибрати без відпускання (вимкнули курсор, сховали телефон): застосунок повертається на місце
	if ZPH.HomeDrag and not (Down and Down.axis == "home") then ZPH.HomeDragEnd(false) end

	if not active or not ZPH.CursorOn then
		if next(ZPH.HoverSet) then ZPH.HoverSet = {} end
		if Down then
			if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
			Down = nil
		end
		return
	end
	local set, p, n = {}, HitAtCursor(), 0
	while IsValid(p) and p ~= ZPH.Phone and n < 40 do
		set[p] = true
		p = p:GetParent()
		n = n + 1
	end
	ZPH.HoverSet = set
	ZPH.PressHeld = Down ~= nil

	-- Шторка: вниз від верхнього краю або вгору, коли вона відкрита
	if Down and not Down.axis and (Down.ccPull or Down.ccOpen) then
		local dy = ZPH.Cur.y - Down.y
		local wanted = Down.ccPull and dy > S(10) or (Down.ccOpen and dy < -S(10))
		if wanted and math.abs(dy) > math.abs(ZPH.Cur.x - Down.x) then
			Down.axis = "cc"
			Down.drag = true
			Down.sp = nil
			if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
			ZPH.CCDragStart(Down.ccOpen == true)
		end
	end
	if Down and Down.axis == "cc" then
		ZPH.CCDragMove(ZPH.Cur.y, ZPH.Cur.y - Down.y)
	end
	-- Екран блокування їде вгору за пальцем
	if Down and Down.lockSwipe and not Down.axis then
		local up = Down.y - ZPH.Cur.y
		if up > S(10) and up > math.abs(ZPH.Cur.x - Down.x) then
			Down.axis = "lock"
			Down.drag = true
			ZPH.LockDragStart()
		end
	end
	if Down and Down.axis == "lock" then
		ZPH.LockDragMove(Down.y - ZPH.Cur.y)
	end

	if Down and Down.homeZone and not Down.axis then
		local up = Down.y - ZPH.Cur.y
		if up > S(10) and up > math.abs(ZPH.Cur.x - Down.x) then
			Down.axis = "home"
			Down.drag = true
			Down.sp = nil
			if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
			ZPH.HomeDragStart()
		end
	end
	if Down and Down.axis == "home" then
		ZPH.HomeDragMove(ZPH.Cur.x - Down.x, Down.y - ZPH.Cur.y)
	end

	-- напрямок жесту визначаємо один раз: горизонтально - свайп, вертикально - скрол
	if Down and not Down.axis then
		local dx, dy = ZPH.Cur.x - Down.x, ZPH.Cur.y - Down.y
		if Down.canSwipe and math.abs(dx) > S(12) and math.abs(dx) > math.abs(dy) * 1.3 then
			Down.axis = "x"
			Down.drag = true
			if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
		elseif math.abs(dy) > S(10) then
			Down.axis = "y"
		end
	end
	if Down and Down.axis == "y" and IsValid(Down.vd) then
		if not Down.drag then
			Down.drag = true
			if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
		end
		Down.vd:OnZPHVDrag(ZPH.Cur.y - Down.y, false)
	elseif Down and Down.axis == "x" then
		ZPH.SwipeDX = ZPH.Cur.x - Down.x
	elseif Down and Down.sp and IsValid(Down.sp) then
		local dy = ZPH.Cur.y - Down.y
		if not Down.drag and Down.axis == "y" then
			Down.drag = true
			if IsValid(Down.p) and Down.mode == "click" then Down.p.Depressed = nil end
		end
		if Down.drag then Down.sp.VBar:SetScroll(Down.s0 - dy) end
	end
end)

-- ===== Малювання курсора (викликається з PaintOver екрана) =====
function ZPH.DrawCursor(w, h)
	if not ZPH.CursorOn then
		local left = (ZPH.CursorHintUntil or 0) - RealTime()
		if left > 0 then
			local a = math.min(1, left * 2)
			draw.RoundedBox(S(13), w / 2 - S(84), h - S(62), S(168), S(26), Color(0, 0, 0, 150 * a))
			draw.SimpleText(ZPH.KeyTitle(ZPH.CursorKey()) .. " - cursor", "ZPH.xs", w / 2, h - S(49), Color(255, 255, 255, 220 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		return
	end
	local x, y = ZPH.Cur.x, ZPH.Cur.y
	local pressed = Down ~= nil
	-- палець уже показує, куди натискаємо: лишається маленька точка для точності
	if ZPH.FingerEnabled and ZPH.FingerEnabled() and not (ZPH.BigScreenOn and ZPH.BigScreenOn()) then
		UI.Circle(x, y, S(5), Color(0, 0, 0, 90), 14)
		UI.Circle(x, y, S(3.5), Color(255, 255, 255, pressed and 255 or 210), 12)
		return
	end
	local r = pressed and S(11) or S(15)
	UI.Circle(x, y, r + S(2), Color(0, 0, 0, 70), 24)
	UI.Circle(x, y, r, Color(255, 255, 255, pressed and 235 or 150), 24)
	UI.Circle(x, y, S(3), Color(60, 60, 70, 220), 12)
end

