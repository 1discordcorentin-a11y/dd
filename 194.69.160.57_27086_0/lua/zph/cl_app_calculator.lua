-- oink.industries
-- lua source: lua/zph/cl_app_calculator.lua
-- Калькулятор iPhone: той самий порядок дій, виділений оператор, повтор "=", AC і C
local UI = ZPH.UI
local S = ZPH.S

local ORANGE, DARK, LIGHT = Color(255, 159, 10), Color(51, 51, 53), Color(165, 165, 170)

-- Стан лежить окремо від панелей, щоб результат не зникав, поки застосунок закритий
local K = { shown = "0", acc = nil, op = nil, typing = false, lastOp = nil, lastArg = nil, error = false }

local function Reset()
	K.shown, K.acc, K.op, K.typing, K.lastOp, K.lastArg, K.error = "0", nil, nil, false, nil, nil, false
end

local function Compute(a, op, b)
	if op == "+" then return a + b end
	if op == "-" then return a - b end
	if op == "*" then return a * b end
	if op == "/" then
		if b == 0 then return nil end
		return a / b
	end
	return b
end

-- Дев'ять значущих цифр, як на екрані iPhone; дуже великі й малі числа в науковому записі
local function ToText(v)
	if v == nil or v ~= v or v == math.huge or v == -math.huge then return nil end
	if v == 0 then return "0" end
	local abs = math.abs(v)
	if abs >= 1e9 or abs < 1e-8 then
		return (string.gsub(string.format("%.5e", v), "%.?0+e", "e"))
	end
	local text = string.format("%.9g", v)
	if string.find(text, "e", 1, true) then text = string.format("%.8f", v) end
	if string.find(text, ".", 1, true) then text = string.gsub(text, "%.?0+$", "") end
	return text
end

local function Value() return tonumber(K.shown) or 0 end

local function SetResult(v)
	local text = ToText(v)
	if not text then
		K.error = true
		K.shown = "Error"
		K.acc, K.op, K.typing = nil, nil, false
		return false
	end
	K.shown = text
	return true
end

local function Digit(d)
	if K.error then Reset() end
	if not K.typing then
		K.shown = d == "." and "0." or d
		K.typing = true
		return
	end
	if d == "." and string.find(K.shown, ".", 1, true) then return end
	local digits = string.gsub(K.shown, "[^%d]", "")
	if d ~= "." and #digits >= 9 then return end
	if K.shown == "0" and d ~= "." then K.shown = d else K.shown = K.shown .. d end
end

local function Operator(op)
	if K.error then return end
	if K.op and K.typing then
		local r = Compute(K.acc, K.op, Value())
		if not SetResult(r) then return end
	end
	K.acc = Value()
	K.op = op
	K.typing = false
	K.lastOp = nil
end

local function Equals()
	if K.error then return end
	if K.op then
		local b = Value()
		K.lastOp, K.lastArg = K.op, b
		local r = Compute(K.acc, K.op, b)
		K.op, K.acc = nil, nil
		SetResult(r)
	elseif K.lastOp then
		SetResult(Compute(Value(), K.lastOp, K.lastArg))
	end
	K.typing = false
end

local function Negate()
	if K.error then return end
	if string.sub(K.shown, 1, 1) == "-" then
		K.shown = string.sub(K.shown, 2)
	elseif K.shown ~= "0" then
		K.shown = "-" .. K.shown
	end
end

local function Percent()
	if K.error then return end
	-- "200 + 10 %" дає 20 (відсоток від першого числа), інакше просто ділить на 100
	local v = Value() / 100
	if K.op == "+" or K.op == "-" then v = K.acc * v end
	SetResult(v)
	K.typing = false
end

local function Clear()
	if K.typing or K.shown ~= "0" and K.op then
		K.shown = "0"
		K.typing = false
	else
		Reset()
	end
end

-- для показу: роздільники тисяч
local function Pretty(text)
	if K.error then return text end
	if string.find(text, "e", 1, true) then return text end
	local sign, int, frac = string.match(text, "^(-?)(%d+)(%.?%d*)$")
	if not int then return text end
	local out = string.reverse(string.gsub(string.reverse(int), "(%d%d%d)", "%1,"))
	out = string.gsub(out, "^,", "")
	return sign .. out .. frac
end

local LAYOUT = {
	{ { "AC", "fn" }, { "+/-", "fn" }, { "%", "fn" }, { "/", "op", "÷" } },
	{ { "7" }, { "8" }, { "9" }, { "*", "op", "×" } },
	{ { "4" }, { "5" }, { "6" }, { "-", "op", "−" } },
	{ { "1" }, { "2" }, { "3" }, { "+", "op", "+" } },
	{ { "0", wide = true }, { "." }, { "=", "eq", "=" } },
}

local function Press(key)
	if key == "AC" then Clear()
	elseif key == "+/-" then Negate()
	elseif key == "%" then Percent()
	elseif key == "=" then Equals()
	elseif key == "/" or key == "*" or key == "-" or key == "+" then Operator(key)
	else Digit(key) end
end

ZPH.CalcForTest = { State = K, Reset = Reset }

ZPH.RegisterApp("calculator", {
	name = "Calculator", icon = "calc", asset = "zph/apps/ic_calculator.png",
	c1 = Color(60, 60, 64), c2 = Color(20, 20, 22),
	build = function(root)
		root.Paint = function(s, w, h)
			surface.SetDrawColor(0, 0, 0)
			surface.DrawRect(0, 0, w, h)
		end

		local pad = vgui.Create("DPanel", root)
		pad:Dock(BOTTOM)
		pad.Paint = UI.Nop

		local keyS, gap = 0, S(12)
		local buttons = {}
		for r, row in ipairs(LAYOUT) do
			local col = 0
			for _, key in ipairs(row) do
				local id = key[1]
				local kind = key[2]
				local face = key[3] or id
				local wide = key.wide
				local c = col
				local b = vgui.Create("DButton", pad)
				b:SetText("")
				b.ZPH_Label = "calc_" .. id
				b.Paint = function(s, w, h)
					local selected = kind == "op" and K.op == id and not K.typing
					local bg = (kind == "fn" and LIGHT) or ((kind == "op" or kind == "eq") and ORANGE) or DARK
					local fg = kind == "fn" and color_black or color_white
					if selected then bg, fg = color_white, ORANGE end
					draw.RoundedBox(h / 2, 0, 0, w, h, bg)
					if s:IsDown() then draw.RoundedBox(h / 2, 0, 0, w, h, Color(255, 255, 255, 60)) end
					local text = face
					if id == "AC" then text = (K.typing or (K.shown ~= "0" and K.op)) and "C" or "AC" end
					local font = (kind == "fn" and "ZPH.lg") or ((kind == "op" or kind == "eq") and "ZPH.num") or "ZPH.lnum"
					if wide and w < h * 2.4 then
						draw.SimpleText(text, font, h / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					else
						draw.SimpleText(text, font, w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
				b.DoClick = function()
					UI.Click()
					Press(id)
				end
				buttons[#buttons + 1] = { b = b, r = r, c = c, wide = wide }
				col = col + (wide and 2 or 1)
			end
		end

		pad.PerformLayout = function(s, w, h)
			-- на широкому екрані клавіші стають пігулками: інакше вони не вмістились би за висотою
			keyS = math.floor((w - S(24) - gap * 3) / 4)
			local keyH = math.min(keyS, math.floor((root:GetTall() * 0.62 - gap * 4) / 5))
			local want = keyH * 5 + gap * 4 + S(14)
			if s:GetTall() ~= want then s:SetTall(want) end
			for _, e in ipairs(buttons) do
				e.b:SetPos(S(12) + e.c * (keyS + gap), (e.r - 1) * (keyH + gap))
				e.b:SetSize(e.wide and keyS * 2 + gap or keyS, keyH)
			end
		end
		pad:SetTall(S(520))

		local display = vgui.Create("DPanel", root)
		display:Dock(FILL)
		display.ZPH_Label = "CalcDisplay"
		display.Paint = function(s, w, h)
			local text = Pretty(K.shown)
			-- довге число зменшується, щоб вмістилось на екрані
			local font = "ZPH.clock"
			surface.SetFont(font)
			if surface.GetTextSize(text) > w - S(32) then
				font = "ZPH.lnum2"
				surface.SetFont(font)
				if surface.GetTextSize(text) > w - S(32) then font = "ZPH.lnum" end
			end
			draw.SimpleText(text, font, w - S(20), h - S(4), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		end
	end,
})

