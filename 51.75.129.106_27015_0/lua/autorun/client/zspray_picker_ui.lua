-- oink.industries
-- lua source: lua/autorun/client/zspray_picker_ui.lua
-- Spray Paint: colour picker UI
-- Opened by the weapons (picker / infinite) with ZSprayPickerUI.Open(wep, sendFn)
--   wep    : the spray can (needs :GetRGB())
--   sendFn : function(Color) that sends the chosen colour to the server
--
-- Layout (left -> right):
--   [ presets / saved colours / preview + "+" / hex ] | [ gradient square, R/G/B fields, hue bar ]
-- Saved colours are stored in garrysmod/data/zspray_saved_colors.json
if SERVER then return end

ZSprayPickerUI = ZSprayPickerUI or {}

local BLUR = true -- blurred background behind the panel

local BG    = Color(14, 14, 16, 205)
local LINE  = Color(255, 255, 255, 24)
local FOCUS = Color(255, 255, 255, 90)
local TEXT  = Color(255, 255, 255, 230)
local DIM   = Color(255, 255, 255, 110)
local FIELD = Color(0, 0, 0, 110)
local SEL   = Color(90, 140, 255, 140)
local BAD   = Color(230, 80, 80, 210)

-- 15 presets
local PRESETS = {
	Color(220, 30, 30),  Color(250, 130, 20), Color(250, 225, 60), Color(30, 170, 80),   Color(40, 200, 210),
	Color(30, 90, 220),  Color(130, 60, 200), Color(240, 100, 170), Color(120, 75, 45),  Color(230, 180, 150),
	Color(25, 25, 25),   Color(80, 80, 85),   Color(170, 170, 175), Color(245, 245, 245), Color(235, 225, 205),
}

local SAVE_FILE = "zspray_saved_colors.json"
local MAX_SAVED = 50 -- 5 rows of 10

local function loadSaved()
	local out = {}
	if file.Exists(SAVE_FILE, "DATA") then
		local j = util.JSONToTable(file.Read(SAVE_FILE, "DATA") or "")
		if istable(j) then
			for _, c in ipairs(j) do
				if #out >= MAX_SAVED then break end
				if istable(c) and isnumber(c.r) and isnumber(c.g) and isnumber(c.b) then
					out[#out + 1] = Color(math.Clamp(c.r, 0, 255), math.Clamp(c.g, 0, 255), math.Clamp(c.b, 0, 255))
				end
			end
		end
	end
	return out
end

local function writeSaved(list)
	local out = {}
	for _, c in ipairs(list) do out[#out + 1] = {r = c.r, g = c.g, b = c.b} end
	file.Write(SAVE_FILE, util.TableToJSON(out))
end

local blurMat = Material("pp/blurscreen")

local function drawBlur(panel, amount)
	local x, y = panel:LocalToScreen(0, 0)
	surface.SetMaterial(blurMat)
	surface.SetDrawColor(255, 255, 255, 255)
	for i = 1, 3 do
		blurMat:SetFloat("$blur", (i / 3) * amount)
		blurMat:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
	end
end

local function toHex(c)
	return string.format("#%02x%02x%02x", c.r, c.g, c.b)
end

-- accepts "#rrggbb", "rrggbb", "#rgb", "rgb"
local function parseHex(s)
	s = string.lower(string.Trim(s or ""))
	s = string.gsub(s, "^#", "")
	if #s == 3 then s = string.gsub(s, ".", "%0%0") end
	if not string.match(s, "^%x%x%x%x%x%x$") then return end
	return Color(tonumber(string.sub(s, 1, 2), 16), tonumber(string.sub(s, 3, 4), 16), tonumber(string.sub(s, 5, 6), 16))
end

local function closePanel()
	local p = ZSprayPickerUI.panel
	if not IsValid(p) or p.closing then return end
	p.closing = true
	p:Flush()
	p:SetMouseInputEnabled(false)
	p:SetKeyboardInputEnabled(false)
	p:AlphaTo(0, 0.08, 0, function(_, pnl) if IsValid(pnl) then pnl:Remove() end end)
end

function ZSprayPickerUI.Close() closePanel() end

function ZSprayPickerUI.Open(wep, sendFn)
	-- pressing the key again while it is open closes it
	if IsValid(ZSprayPickerUI.panel) then
		if not ZSprayPickerUI.panel.closing then closePanel() return end
		ZSprayPickerUI.panel:Remove()
	end

	-- everything below is designed for 1080p and scaled with the screen height
	local S = math.Clamp(ScrH() / 1080, 0.75, 2)
	local function px(n) return math.floor(n * S + 0.5) end

	surface.CreateFont("ZSprayUI.Title", {font = "Roboto", size = px(20), weight = 600, extended = true})
	surface.CreateFont("ZSprayUI.Text",  {font = "Roboto", size = px(18), weight = 400, extended = true})
	surface.CreateFont("ZSprayUI.Small", {font = "Roboto", size = px(14), weight = 500, extended = true})

	local W, H = px(1120), px(600)
	local HEADER_H = px(48)
	local BODY_Y = px(72)
	local BODY_B = H - px(28)          -- bottom edge of the content
	local LEFT_X = px(28)

	local CIRCLE, CGAP, CCOLS = px(34), px(6), 10
	local GRID_W = CCOLS * CIRCLE + (CCOLS - 1) * CGAP
	local DIV_X = LEFT_X + GRID_W + px(28)
	local RIGHT_X = DIV_X + px(28)
	local RIGHT_W = W - RIGHT_X - px(28)

	local PRESET_Y = BODY_Y + px(22)
	local PRESET_H = 2 * CIRCLE + CGAP
	local SAVED_LABEL_Y = PRESET_Y + PRESET_H + px(20)
	local SAVED_Y = SAVED_LABEL_Y + px(22)
	local SAVED_ROWS = math.ceil(MAX_SAVED / CCOLS)
	local SAVED_H = SAVED_ROWS * CIRCLE + (SAVED_ROWS - 1) * CGAP

	local ROW_H, ROW_GAP = px(40), px(12)
	local HEX_Y = BODY_B - ROW_H
	local PREVIEW_H = px(50)
	local PREVIEW_Y = HEX_Y - px(12) - PREVIEW_H
	local PLUS_SIZE = PREVIEW_H

	local FIELDS_H = ROW_H * 3 + ROW_GAP * 2
	local FIELDS_Y = BODY_B - FIELDS_H
	local SV_H = FIELDS_Y - px(18) - BODY_Y
	local BAR_W = px(40)

	local saved = loadSaved()

	local start = wep:GetRGB()
	local cur = Color(start.r, start.g, start.b)
	local hue, sat, val = ColorToHSV(cur)
	if sat == 0 or val == 0 then hue = 0 end

	local pending
	local hexE, rE, gE, bE
	local rebuildSaved

	local frame = vgui.Create("DFrame")
	ZSprayPickerUI.panel = frame
	frame:SetTitle("")
	frame:ShowCloseButton(false)
	frame:SetSize(W, H)
	frame:Center()
	frame:SetScreenLock(true)
	frame:SetAlpha(0)
	frame:AlphaTo(255, 0.1, 0)
	frame:MakePopup()

	function frame:Paint(w, h)
		if BLUR then drawBlur(self, 4) end
		surface.SetDrawColor(BG)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(LINE)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		-- accent line under the header follows the selected colour
		surface.SetDrawColor(cur)
		surface.DrawRect(0, HEADER_H, w, 2)
		surface.SetDrawColor(LINE)
		surface.DrawRect(DIV_X, BODY_Y, 1, BODY_B - BODY_Y)
		-- small colour dot before the title
		local dr = px(7)
		draw.RoundedBox(dr, LEFT_X, HEADER_H / 2 - dr, dr * 2, dr * 2, cur)
		draw.SimpleText("Spray colour", "ZSprayUI.Title", LEFT_X + dr * 2 + px(10), HEADER_H / 2, TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		-- section labels with a fading rule
		local function section(txt, y, rightPad)
			draw.SimpleText(string.upper(txt), "ZSprayUI.Small", LEFT_X, y + px(6), DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local tw = surface.GetTextSize(string.upper(txt))
			surface.SetDrawColor(255, 255, 255, 14)
			surface.DrawRect(LEFT_X + tw + px(12), y + px(6), GRID_W - tw - px(12) - (rightPad or 0), 1)
		end
		surface.SetFont("ZSprayUI.Small")
		section("Presets", BODY_Y)
		section("Saved", SAVED_LABEL_Y, px(88))
		for i, l in ipairs({"R", "G", "B"}) do
			draw.SimpleText(l, "ZSprayUI.Text", RIGHT_X, FIELDS_Y + (i - 1) * (ROW_H + ROW_GAP) + ROW_H / 2, DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	-- throttled, so dragging doesn't spam the server
	function frame:Think()
		if pending and (self.nextSend or 0) < CurTime() then
			self.nextSend = CurTime() + 0.1
			sendFn(pending)
			pending = nil
		end
	end

	function frame:Flush()
		if pending then sendFn(pending) pending = nil end
	end

	function frame:OnKeyCodePressed(key)
		local bind = input.LookupBinding("+menu_context")
		if key == KEY_ESCAPE or (bind and key == input.GetKeyCode(bind)) then closePanel() end
	end

	function frame:OnRemove()
		if pending then sendFn(pending) pending = nil end
	end

	local function killFocus()
		for _, e in ipairs({hexE, rE, gE, bE}) do
			if IsValid(e) and e:HasFocus() then e:KillFocus() end
		end
	end

	-- ---------------------------------------------------------- colour state
	-- writes the current colour into the text fields (except the one being typed in)
	local function syncFields(skip)
		if not (IsValid(hexE) and IsValid(rE) and IsValid(gE) and IsValid(bE)) then return end
		local texts = {{hexE, toHex(cur)}, {rE, tostring(cur.r)}, {gE, tostring(cur.g)}, {bE, tostring(cur.b)}}
		for _, p in ipairs(texts) do
			if p[1] ~= skip then
				p[1]:SetText(p[2])
				p[1].bad = false
			end
		end
	end

	-- colour changed through hue / saturation / value (sliders)
	local function applyHSV()
		local c = HSVToColor(hue, sat, val)
		cur = Color(c.r, c.g, c.b)
		pending = cur
		syncFields()
	end

	-- colour changed through an RGB value (circle, hex, R/G/B)
	local function applyRGB(col, skip)
		local nh, ns, nv = ColorToHSV(col)
		if ns > 0 and nv > 0 then hue = nh end -- keep the hue for greys / black
		sat, val = ns, nv
		cur = Color(col.r, col.g, col.b)
		pending = cur
		syncFields(skip)
	end

	-- ------------------------------------------------------------- close X
	local close = vgui.Create("DButton", frame)
	close:SetText("")
	close:SetSize(HEADER_H, HEADER_H)
	close:SetPos(W - HEADER_H, 0)
	function close:Paint(w, h)
		if self:IsHovered() then
			surface.SetDrawColor(255, 255, 255, 18)
			surface.DrawRect(0, 0, w, h)
		end
		surface.SetDrawColor(self:IsHovered() and TEXT or DIM)
		local cx, cy, s = w / 2, h / 2, px(6)
		surface.DrawLine(cx - s, cy - s, cx + s + 1, cy + s + 1)
		surface.DrawLine(cx - s, cy + s, cx + s + 1, cy - s - 1)
	end
	function close:DoClick() closePanel() end

	-- ---------------------------------------------------------------- circles
	local function slotPos(idx) -- idx is 0-based
		return (idx % CCOLS) * (CIRCLE + CGAP), math.floor(idx / CCOLS) * (CIRCLE + CGAP)
	end

	local function makeCircle(parent, idx, col)
		local x, y = slotPos(idx)
		local b = vgui.Create("DButton", parent)
		b:SetText("")
		b:SetSize(CIRCLE, CIRCLE)
		b:SetPos(x, y)
		function b:Paint(w, h)
			local r = w / 2
			if cur.r == col.r and cur.g == col.g and cur.b == col.b then
				draw.RoundedBox(r, 0, 0, w, h, Color(255, 255, 255, 255))
				local i = px(2)
				draw.RoundedBox(r - i, i, i, w - i * 2, h - i * 2, Color(14, 14, 16, 255))
				i = px(4)
				draw.RoundedBox(r - i, i, i, w - i * 2, h - i * 2, col)
			else
				draw.RoundedBox(r, 0, 0, w, h, LINE)
				draw.RoundedBox(r - 1, 1, 1, w - 2, h - 2, col)
				if self:IsHovered() then draw.RoundedBox(r, 0, 0, w, h, Color(255, 255, 255, 40)) end
			end
		end
		function b:DoClick()
			killFocus()
			applyRGB(col)
		end
		return b
	end

	-- presets
	local presetBox = vgui.Create("DPanel", frame)
	presetBox:SetPos(LEFT_X, PRESET_Y)
	presetBox:SetSize(GRID_W, 2 * CIRCLE + CGAP)
	presetBox:SetPaintBackground(false)
	for i, col in ipairs(PRESETS) do makeCircle(presetBox, i - 1, col) end

	-- saved colours (+ button)
	local savedBox = vgui.Create("DPanel", frame)
	savedBox:SetPos(LEFT_X, SAVED_Y)
	savedBox:SetSize(GRID_W, SAVED_H)
	savedBox:SetPaintBackground(false)

	function savedBox:Paint(w, h)
		-- faint empty slots
		for i = #saved, MAX_SAVED - 1 do
			local x, y = slotPos(i)
			local r = CIRCLE / 2
			draw.RoundedBox(r, x + px(9), y + px(9), CIRCLE - px(18), CIRCLE - px(18), Color(255, 255, 255, 10))
		end
	end

	function rebuildSaved()
		savedBox:Clear()
		for i, col in ipairs(saved) do
			local b = makeCircle(savedBox, i - 1, col)
			b:SetTooltip("Right-click to remove")
			function b:DoRightClick()
				table.remove(saved, i)
				writeSaved(saved)
				rebuildSaved()
			end
		end
	end
	rebuildSaved()

	-- "Clear" button: removes every saved colour (asks for a second click)
	local clear = vgui.Create("DButton", frame)
	clear:SetText("")
	clear:SetSize(px(78), px(20))
	clear:SetPos(LEFT_X + GRID_W - px(78), SAVED_LABEL_Y - px(4))
	function clear:Paint(w, h)
		local armed = (self.armed or 0) > CurTime()
		local has = #saved > 0
		local col = armed and BAD or (self:IsHovered() and has) and Color(255, 255, 255, 70) or LINE
		draw.RoundedBox(h / 2, 0, 0, w, h, col)
		draw.RoundedBox(h / 2 - 1, 1, 1, w - 2, h - 2, Color(20, 20, 24, 255))
		draw.SimpleText(armed and "Sure?" or "Clear all", "ZSprayUI.Small", w / 2, h / 2,
			armed and TEXT or (has and DIM or Color(255, 255, 255, 50)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	function clear:DoClick()
		if #saved == 0 then return end
		killFocus()
		if (self.armed or 0) > CurTime() then
			self.armed = 0
			saved = {}
			writeSaved(saved)
			rebuildSaved()
		else
			self.armed = CurTime() + 3
		end
	end
	clear:SetTooltip("Delete all saved colours (click twice)")

	-- big preview of the current colour
	local PREVIEW_W = GRID_W - PLUS_SIZE - px(12)
	local preview = vgui.Create("DPanel", frame)
	preview:SetPos(LEFT_X, PREVIEW_Y)
	preview:SetSize(PREVIEW_W, PREVIEW_H)
	function preview:Paint(w, h)
		draw.RoundedBox(10, 0, 0, w, h, LINE)
		draw.RoundedBox(9, 1, 1, w - 2, h - 2, cur)
	end

	-- round "+" button: saves the current colour
	local plus = vgui.Create("DButton", frame)
	plus:SetText("")
	plus:SetPos(LEFT_X + GRID_W - PLUS_SIZE, PREVIEW_Y)
	plus:SetSize(PLUS_SIZE, PLUS_SIZE)
	plus:SetTooltip("Save the current colour")
	function plus:Paint(w, h)
		local r = w / 2
		local hov = self:IsHovered()
		local flash = math.Clamp(1 - (CurTime() - (self.flash or -10)) / 0.4, 0, 1)
		local a = hov and 230 or 140
		draw.RoundedBox(r, 0, 0, w, h, Color(255, 255, 255, a))
		draw.RoundedBox(r - 2, 2, 2, w - 4, h - 4, Color(20, 20, 24, 255))
		if hov or flash > 0 then
			draw.RoundedBox(r - 2, 2, 2, w - 4, h - 4, Color(cur.r, cur.g, cur.b, 60 + flash * 150))
		end
		surface.SetDrawColor(255, 255, 255, hov and 255 or 190)
		local cx, cy, s = w / 2, h / 2, px(9)
		surface.DrawRect(cx - s, cy - 1, s * 2 + 1, 2)
		surface.DrawRect(cx - 1, cy - s, 2, s * 2 + 1)
	end
	function plus:DoClick()
		killFocus()
		for _, c in ipairs(saved) do
			if c.r == cur.r and c.g == cur.g and c.b == cur.b then return end -- already saved
		end
		if #saved >= MAX_SAVED then return end
		saved[#saved + 1] = Color(cur.r, cur.g, cur.b)
		writeSaved(saved)
		rebuildSaved()
		self.flash = CurTime()
	end

	-- ---------------------------------------------------------- text fields
	local function makeField(x, y, w, h, inset, label)
		local box = vgui.Create("DPanel", frame)
		box:SetPos(x, y)
		box:SetSize(w, h)
		local e = vgui.Create("DTextEntry", box)
		e:SetPos(inset, 0)
		e:SetSize(w - inset - px(6), h)
		e:SetFont("ZSprayUI.Text")
		e:SetPaintBackground(false)
		function box:Paint(pw, ph)
			draw.RoundedBox(6, 0, 0, pw, ph, e.bad and BAD or (e:HasFocus() and FOCUS or LINE))
			draw.RoundedBox(5, 1, 1, pw - 2, ph - 2, FIELD)
			if label then draw.SimpleText(label, "ZSprayUI.Text", px(14), ph / 2, DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end
		function e:Paint() self:DrawTextEntryText(TEXT, SEL, TEXT) end
		-- ESC closes the whole thing even while typing
		local default = e.OnKeyCodeTyped
		function e:OnKeyCodeTyped(code)
			if code == KEY_ESCAPE then closePanel() return end
			default(self, code)
		end
		function e:OnLoseFocus() syncFields() end
		return e
	end

	-- hex
	hexE = makeField(LEFT_X, HEX_Y, GRID_W, ROW_H, px(56), "HEX")
	hexE:SetText(toHex(cur))
	function hexE:AllowInput(ch)
		return not string.match(ch, "[%x#]") -- true = blocked
	end
	function hexE:OnChange()
		local v = self:GetValue()
		if #v > 7 then
			v = string.sub(v, 1, 7)
			self:SetText(v)
			self:SetCaretPos(#v)
		end
		local col = parseHex(v)
		self.bad = (col == nil) and #v > 0
		if col then applyRGB(col, self) end
	end
	function hexE:OnEnter()
		local col = parseHex(self:GetValue())
		if col then applyRGB(col) end
		syncFields()
		self:KillFocus()
	end

	-- R / G / B
	local fieldX = RIGHT_X + px(22)
	local fieldW = RIGHT_W - BAR_W - px(16) - px(22)
	local function rgbEdited(src)
		local function chan(e, fallback)
			local n = tonumber(e:GetValue())
			return n and math.Clamp(math.floor(n), 0, 255) or fallback
		end
		applyRGB(Color(chan(rE, cur.r), chan(gE, cur.g), chan(bE, cur.b)), src)
	end
	local function makeRGB(i)
		local e = makeField(fieldX, FIELDS_Y + (i - 1) * (ROW_H + ROW_GAP), fieldW, ROW_H, px(12))
		function e:AllowInput(ch)
			return not string.match(ch, "%d")
		end
		function e:OnChange()
			local v = self:GetValue()
			if #v > 3 then
				v = string.sub(v, 1, 3)
				self:SetText(v)
				self:SetCaretPos(#v)
			end
			rgbEdited(self)
		end
		function e:OnEnter() syncFields() self:KillFocus() end
		return e
	end
	rE, gE, bE = makeRGB(1), makeRGB(2), makeRGB(3)
	syncFields()

	-- --------------------------------------------- gradient square (sat/val)
	local function makeDrag(pnl, onMove)
		function pnl:OnMousePressed(code)
			if code ~= MOUSE_LEFT then return end
			killFocus()
			self.drag = true
			self:MouseCapture(true)
			local x, y = self:CursorPos()
			onMove(x, y, self:GetWide(), self:GetTall())
		end
		function pnl:OnMouseReleased()
			self.drag = false
			self:MouseCapture(false)
		end
		function pnl:OnCursorMoved(x, y)
			if self.drag then onMove(x, y, self:GetWide(), self:GetTall()) end
		end
	end

	local sv = vgui.Create("DPanel", frame)
	sv:SetPos(RIGHT_X, BODY_Y)
	sv:SetSize(RIGHT_W, SV_H)
	sv:SetCursor("crosshair")
	makeDrag(sv, function(x, y, w, h)
		sat = math.Clamp(x / (w - 1), 0, 1)
		val = 1 - math.Clamp(y / (h - 1), 0, 1)
		applyHSV()
	end)
	function sv:Paint(w, h)
		-- base hue, then a white fade left->right and a black fade top->bottom
		surface.SetDrawColor(HSVToColor(hue, 1, 1))
		surface.DrawRect(0, 0, w, h)
		for x = 0, w - 1 do
			surface.SetDrawColor(255, 255, 255, 255 * (1 - x / (w - 1)))
			surface.DrawRect(x, 0, 1, h)
		end
		for y = 0, h - 1 do
			surface.SetDrawColor(0, 0, 0, 255 * (y / (h - 1)))
			surface.DrawRect(0, y, w, 1)
		end
		surface.SetDrawColor(LINE)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		-- marker
		local mx, my = sat * (w - 1), (1 - val) * (h - 1)
		local r = px(7)
		draw.RoundedBox(r, mx - r, my - r, r * 2, r * 2, Color(0, 0, 0, 170))
		draw.RoundedBox(r - 1, mx - r + 1, my - r + 1, r * 2 - 2, r * 2 - 2, Color(255, 255, 255, 255))
		draw.RoundedBox(r - 3, mx - r + 3, my - r + 3, r * 2 - 6, r * 2 - 6, cur)
	end

	-- ------------------------------------------------------------- hue bar
	local bar = vgui.Create("DPanel", frame)
	bar:SetPos(RIGHT_X + RIGHT_W - BAR_W, FIELDS_Y)
	bar:SetSize(BAR_W, FIELDS_H)
	bar:SetCursor("hand")
	makeDrag(bar, function(_, y, _, h)
		hue = math.Clamp(y / (h - 1), 0, 1) * 360
		applyHSV()
	end)
	function bar:Paint(w, h)
		for y = 0, h - 1 do
			surface.SetDrawColor(HSVToColor(y / (h - 1) * 360, 1, 1))
			surface.DrawRect(0, y, w, 1)
		end
		surface.SetDrawColor(LINE)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		local my = math.Clamp(hue / 360, 0, 1) * (h - 1)
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawOutlinedRect(-1, my - 3, w + 2, 7, 1)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawOutlinedRect(0, my - 2, w, 5, 1)
	end
end

