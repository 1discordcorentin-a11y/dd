-- oink.industries
-- lua source: lua/zph/cl_guide.lua
-- Гайд по телефону: показується при першому відкритті, можна пропустити кнопкою Skip або Esc.
-- Повторити: Settings > Controls > Show the Guide Again. Пройдений гайд запам'ятовується на ПК гравця.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local G = { active = false, step = 1, s = {} }

local function Seen()
	return ZPH.Store.Load("guide", {}).done == true
end

local function Key(fn) return ZPH.KeyTitle(fn()) end

local function State(id)
	G.s[id] = G.s[id] or {}
	return G.s[id]
end

-- ===== Малюнки =====
local BLUE = Color(10, 132, 255)
local PRESSED = Color(52, 199, 89)

local function MiniPhone(x, y, w, h)
	local r = math.min(w, h) * 0.16
	draw.RoundedBox(r, x, y, w, h, C.text)
	local b = math.max(2, S(4))
	draw.RoundedBox(r - b / 2, x + b, y + b, w - b * 2, h - b * 2, C.card2)
	draw.RoundedBox(S(2), x + w * 0.32, y + h - S(10), w * 0.36, S(3), C.sub)
end

local function Finger(x, y, down)
	UI.Circle(x, y, S(down and 15 or 19), Color(BLUE.r, BLUE.g, BLUE.b, 60), 28)
	UI.Circle(x, y, S(down and 10 or 12), BLUE, 24)
end

local function KeyCap(cx, cy, text, on)
	surface.SetFont("ZPH.mdb")
	local tw = surface.GetTextSize(text)
	local w, h = math.max(tw + S(36), S(68)), S(62)
	draw.RoundedBox(S(12), cx - w / 2, cy - h / 2 + S(5), w, h, on and Color(30, 140, 60) or C.sub)
	draw.RoundedBox(S(12), cx - w / 2, cy - h / 2 + (on and S(3) or 0), w, h, on and PRESSED or C.card2)
	draw.SimpleText(text, "ZPH.mdb", cx, cy + (on and S(3) or 0), on and color_white or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Check(cx, cy)
	UI.Circle(cx, cy, S(24), PRESSED, 32)
	UI.Icon("check", cx, cy, S(26), color_white, S(4))
end

-- ===== Кроки =====
-- title, text (рядок або функція), art(w, h, st) - малюнок, make(panel, st) - живі елементи, think(st) - умова завдання,
-- task = true - є завдання: кнопка каже Continue, лише коли воно виконане
local function Steps()
	local list = {}
	local function Add(step) list[#list + 1] = step end

	Add({
		id = "hello", hello = true, button = "Get Started",
		text = "A short tour of your phone. It takes about a minute, and you can skip it at any time.",
	})

	Add({
		id = "cursor", title = "Cursor", task = true,
		text = function(st)
			local key = Key(ZPH.CursorKey)
			if st.done then return "With the cursor on, the mouse moves it and your view stays still. With it off, you look around again." end
			if st.off then return "Press " .. key .. " again to bring it back." end
			return "Press " .. key .. " to hide the cursor."
		end,
		think = function(st)
			if not ZPH.CursorOn then st.off = true end
			if st.off and ZPH.CursorOn then st.done = true end
		end,
		art = function(w, h, st)
			local pw, ph = S(120), S(240)
			local px, py = w / 2 - pw / 2, S(10)
			MiniPhone(px, py, pw, ph)
			if ZPH.CursorOn then Finger(px + pw / 2 + math.sin(RealTime() * 1.6) * pw * 0.22, py + ph * 0.45 + math.cos(RealTime() * 1.1) * ph * 0.2) end
			KeyCap(w / 2, py + ph + S(58), Key(ZPH.CursorKey), input.IsKeyDown(ZPH.CursorKey()))
		end,
	})

	Add({
		id = "tap", title = "Tap", task = true,
		text = function(st)
			if st.done then return "That's a tap. Left click works on everything on the screen." end
			return "Left click taps. Tap the blue dot three times."
		end,
		make = function(area, st)
			st.n = st.n or 0
			local spots = { { 0.5, 0.42 }, { 0.26, 0.2 }, { 0.72, 0.68 } }
			local b = vgui.Create("DButton", area)
			b:SetText("")
			b:SetSize(S(96), S(96))
			local function Place()
				local p = spots[st.n % #spots + 1]
				b:SetPos(area:GetWide() * p[1] - S(48), area:GetTall() * p[2] - S(48))
			end
			Place()
			b.Paint = function(s, w, h)
				if st.done then return end
				local pulse = 1 + math.sin(RealTime() * 5) * 0.08
				UI.Circle(w / 2, h / 2, S(40) * pulse, Color(BLUE.r, BLUE.g, BLUE.b, 60), 32)
				UI.Circle(w / 2, h / 2, S(28), s:IsDown() and PRESSED or BLUE, 32)
			end
			b.DoClick = function()
				if st.done then return end
				UI.Click()
				st.n = st.n + 1
				if st.n >= 3 then st.done = true else Place() end
			end
		end,
		art = function(w, h, st)
			if st.done then Check(w / 2, h * 0.42) return end
			draw.SimpleText((st.n or 0) .. " of 3", "ZPH.sm", w / 2, h - S(14), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end,
	})

	Add({
		id = "scroll", title = "Scroll", task = true,
		text = function(st)
			if st.done then return "The same works in every list." end
			return "Hold left click and drag the list, or turn the mouse wheel."
		end,
		make = function(area, st)
			local list = UI.Scroll(area)
			list:SetPos(S(6), 0)
			list:SetSize(area:GetWide() - S(12), area:GetTall() - S(10))
			for i, name in ipairs({ "General", "Display & Brightness", "Wallpaper", "Sounds", "Controls", "Camera", "Addon Apps", "Notes", "Reminders", "Calendar", "Clock", "Weather", "Music", "Photos", "Messages", "Telegram" }) do
				local row = vgui.Create("DPanel", list)
				row:Dock(TOP)
				row:SetTall(S(56))
				row:DockMargin(0, 0, 0, S(6))
				row.Paint = function(_, w, h)
					draw.RoundedBox(S(12), 0, 0, w, h, C.card)
					UI.Circle(S(30), h / 2, S(14), HSVToColor(i * 40 % 360, 0.55, 0.95), 24)
					draw.SimpleText(name, "ZPH.md", S(56), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end
			area.Think = function()
				if IsValid(list) and list.VBar and list.VBar:GetScroll() > S(120) then st.done = true end
			end
		end,
	})

	Add({
		id = "pages", title = "Swipe", task = true,
		text = function(st)
			if st.done then return "Home Screen pages turn the same way. Inside an app, a swipe to the right goes back." end
			return "Hold left click and drag sideways. Swipe once each way."
		end,
		think = function(st)
			if st.left and st.right then st.done = true end
		end,
		art = function(w, h, st)
			local pw, ph = S(150), S(300)
			local px, py = w / 2 - pw / 2, S(20)
			MiniPhone(px, py, pw, ph)
			st.pos = Lerp(FrameTime() * 12, st.pos or 0, (st.page or 0) + (ZPH.SwipeDX or 0) / S(260))
			local cx = px + pw / 2 + st.pos * pw * 0.55
			for i = -1, 1 do
				local col = HSVToColor((i + 1) * 90 + 190, 0.5, 0.95)
				local x = cx + i * pw * 0.55 - pw * 0.19
				if x > px and x + pw * 0.38 < px + pw then
					draw.RoundedBox(S(10), x, py + ph * 0.38, pw * 0.38, pw * 0.38, col)
				end
			end
			draw.SimpleText(st.left and "✓" or "←", "ZPH.lg", w / 2 - S(120), py + ph / 2, st.left and PRESSED or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(st.right and "✓" or "→", "ZPH.lg", w / 2 + S(120), py + ph / 2, st.right and PRESSED or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end,
		swipe = function(st, dir)
			st[dir] = true
			st.page = math.Clamp((st.page or 0) + (dir == "left" and -1 or 1), -1, 1)
			UI.Click()
		end,
	})

	Add({
		id = "home", title = "Leave an App", task = true,
		text = function(st)
			if st.done then return "You leave every app like this. Esc also goes back." end
			return "Swipe up from the bottom edge of the screen."
		end,
		make = function(area, st, overlay)
			if st.done then return end
			-- навчальний застосунок на весь екран: його можна закрити лише свайпом, як справжній
			local W, H = ZPH.Screen:GetSize()
			local card = vgui.Create("DPanel", overlay)
			card:SetPos(0, 0)
			card:SetSize(W, H)
			card:SetZPos(50)
			card.OnMousePressed = UI.Nop
			card.Paint = function(s, w, h)
				surface.SetDrawColor(C.card)
				surface.DrawRect(0, 0, w, h)
				draw.SimpleText("Notes", "ZPH.large", S(20), S(94), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				for i = 0, 5 do
					draw.RoundedBox(S(10), S(20), S(136) + i * S(70), w - S(40), S(60), C.card2)
				end
				draw.SimpleText("Swipe up from here", "ZPH.title", w / 2, h - S(140), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				-- стрілка повторює рух пальця
				local t = (RealTime() * 0.8) % 1
				local a = math.sin(t * math.pi)
				local y = h - S(36) - t * S(70)
				UI.Circle(w / 2, y, S(13), Color(BLUE.r, BLUE.g, BLUE.b, 255 * a), 24)
			end
			local skip = vgui.Create("DButton", card)
			skip:SetText("")
			skip:SetSize(S(90), S(40))
			skip:SetPos(W - S(106), S(52))
			skip.Paint = function(_, w, h)
				draw.SimpleText("Skip", "ZPH.md", w - S(4), h / 2, BLUE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			skip.DoClick = function()
				UI.Click()
				ZPH.GuideFinish()
			end
			ZPH.GuideCard = card
			ZPH.GuideCardDone = function()
				st.done = true
				UI.Click()
			end
		end,
		art = function(w, h, st)
			if st.done then Check(w / 2, h * 0.42) end
		end,
	})

	Add({
		id = "big", title = "Bigger Screen", task = true,
		text = function(st)
			local key = Key(ZPH.BigScreenKey)
			if st.done then return "Press " .. key .. " any time your hand is in the way. Press it again to put the phone back." end
			return "Press " .. key .. " to see the screen big, in the middle of the monitor."
		end,
		think = function(st)
			local on = ZPH.BigScreenOn and ZPH.BigScreenOn()
			if st.start == nil then st.start = on end
			if on ~= st.start then st.done = true end
		end,
		art = function(w, h)
			local bw, bh = S(340), S(210)
			local x, y = w / 2 - bw / 2, S(10)
			draw.RoundedBox(S(10), x, y, bw, bh, C.card2)
			draw.RoundedBox(S(3), w / 2 - S(40), y + bh, S(80), S(10), C.sub)
			local big = ZPH.BigScreenOn and ZPH.BigScreenOn()
			local pw = big and S(86) or S(34)
			MiniPhone(w / 2 - pw / 2, y + bh / 2 - pw, pw, pw * 2)
			KeyCap(w / 2, y + bh + S(62), Key(ZPH.BigScreenKey), input.IsKeyDown(ZPH.BigScreenKey()))
		end,
	})

	if ZPH.MyPhone().fold then
		Add({
			id = "fold", title = "Unfold", task = true,
			text = function(st)
				local key = Key(ZPH.FoldKey)
				if st.done then return "Your apps use the wide screen. Press " .. key .. " again to fold it." end
				return "Press " .. key .. ". The iPhone Duo opens like a book."
			end,
			think = function(st)
				if st.start == nil then st.start = ZPH.FoldOpen end
				if ZPH.FoldOpen ~= st.start then st.done = true end
			end,
			art = function(w, h)
				local k = (math.sin(RealTime() * 1.6) + 1) / 2
				local ph, pw = S(200), S(110)
				local y = S(10)
				draw.RoundedBox(S(14), w / 2, y, pw, ph, C.card2)
				draw.RoundedBox(S(14), w / 2 - pw * k, y, pw * k + S(2), ph, C.text)
				KeyCap(w / 2, y + ph + S(62), Key(ZPH.FoldKey), input.IsKeyDown(ZPH.FoldKey()))
			end,
		})
	end

	local function Rows(rows)
		return function(w, h)
			local rowH = S(66)
			local y = (h - #rows * rowH) / 2
			for i, row in ipairs(rows) do
				local ry = y + (i - 1) * rowH
				row.mat = row.mat or Material(row[1], "smooth")
				surface.SetMaterial(row.mat)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRect(S(8), ry + S(6), S(50), S(50))
				draw.SimpleText(row[2], "ZPH.mdb", S(72), ry + S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(UI.Trunc(row[3], "ZPH.xs", w - S(80)), "ZPH.xs", S(72), ry + S(43), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end

	Add({
		id = "apps", title = "Where Things Are",
		text = "Your phone also keeps money, messages and games. Look around.",
		art = Rows({
			{ "zph/apps/ios_settings.png", "Settings", "Theme, wallpaper, keys, sounds" },
			{ "zph/apps/ios_camera.png", "Camera", "Photos and videos. The wheel zooms." },
			{ "zph/apps/ic_trust.png", "Trust Wallet", "Crypto, in dollars or in coins" },
			{ "zph/apps/ic_applestore.png", "Apple Store", "iPhone 18 Pro Max and iPhone Duo" },
		}),
	})

	Add({
		id = "done", title = "You're All Set", button = "Done",
		text = "You can see this guide again in Settings > Controls.",
		art = function(w, h) Check(w / 2, h / 2) end,
	})
	return list
end

-- ===== Екран =====
local function Build()
	local scr = ZPH.Screen
	if not IsValid(scr) then return end
	if IsValid(ZPH.GuidePanel) then ZPH.GuidePanel:Remove() end
	ZPH.GuideCard, ZPH.GuideCardDone = nil, nil

	local steps = Steps()
	G.step = math.Clamp(G.step, 1, #steps)
	local step = steps[G.step]
	local st = State(step.id)
	G.current = step

	local W, H = scr:GetSize()
	local ov = vgui.Create("DPanel", scr)
	ZPH.GuidePanel = ov
	ov:SetPos(0, 0)
	ov:SetSize(W, H)
	ov:SetZPos(800)
	ov.OnMousePressed = UI.Nop
	ov.Paint = function(s, w, h)
		surface.SetDrawColor(C.bg)
		surface.DrawRect(0, 0, w, h)
	end

	-- колонка однієї ширини на всіх телефонах: на відкритому Duo текст не розтягується на весь екран
	local cw = math.min(W - S(56), S(520))
	local cx = (W - cw) / 2

	local area = vgui.Create("DPanel", ov)
	area:SetPos(cx, S(104))
	area:SetSize(cw, S(372))
	area.Paint = function(s, w, h)
		if step.hello then
			local col = HSVToColor((RealTime() * 40) % 360, 0.55, 1)
			draw.SimpleText("hello", "ZPH.thin", w / 2, h * 0.58, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		elseif step.art then
			step.art(w, h, st)
		end
	end

	local text = vgui.Create("DPanel", ov)
	text:SetPos(cx, S(486))
	text:SetSize(cw, S(220))
	text.Paint = function(s, w, h)
		local y = 0
		if step.title then
			draw.SimpleText(step.title, "ZPH.large", w / 2, S(22), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			y = S(56)
		end
		local body = isfunction(step.text) and step.text(st) or step.text
		for i, line in ipairs(UI.Wrap(body, "ZPH.md", w)) do
			draw.SimpleText(line, "ZPH.md", w / 2, y + (i - 1) * S(26), C.sub, TEXT_ALIGN_CENTER)
		end
	end

	local dots = vgui.Create("DPanel", ov)
	dots:SetPos(cx, H - S(150))
	dots:SetSize(cw, S(16))
	dots.Paint = function(s, w, h)
		local gap = S(16)
		local x0 = w / 2 - (#steps - 1) * gap / 2
		for i = 1, #steps do
			UI.Circle(x0 + (i - 1) * gap, h / 2, S(4), i == G.step and C.text or C.fill, 12)
		end
	end

	local go = UI.Button(ov, step.button or "Continue", function()
		G.step = G.step + 1
		if G.step > #steps then
			ZPH.GuideFinish()
		else
			Build()
		end
	end, BLUE)
	go:SetPos(cx, H - S(122))
	go:SetSize(cw, S(58))
	go.Think = function(s)
		if not step.task then return end
		local done = st.done
		s.Label = done and "Continue" or "Skip This Step"
		s.Col = done and BLUE or C.fill
	end

	if step.id ~= "done" then
		local skip = vgui.Create("DButton", ov)
		skip:SetText("")
		skip:SetSize(S(90), S(40))
		skip:SetPos(W - S(106), S(52))
		skip.Paint = function(s, w, h)
			draw.SimpleText("Skip", "ZPH.md", w - S(4), h / 2, BLUE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		skip.DoClick = function()
			UI.Click()
			ZPH.GuideFinish()
		end
	end

	ov.Think = function()
		if step.think then step.think(st) end
	end
	if step.make then step.make(area, st, ov) end
end

function ZPH.GuideStart(force)
	if not force and Seen() then return end
	G.active = true
	if force then
		G.step = 1
		G.s = {}
	end
	Build()
end

function ZPH.GuideFinish()
	G.active = false
	G.step = 1
	-- гайд сам не лишає великий екран увімкненим
	local big = G.s.big
	if big and big.start ~= nil and ZPH.BigScreenOn and ZPH.SetBigScreen and ZPH.BigScreenOn() ~= big.start then
		ZPH.SetBigScreen(big.start)
	end
	G.s = {}
	ZPH.GuideCard, ZPH.GuideCardDone = nil, nil
	if IsValid(ZPH.GuidePanel) then ZPH.GuidePanel:Remove() end
	ZPH.GuidePanel = nil
	ZPH.Store.Save("guide", { done = true })
end

function ZPH.GuideSwipe(dir)
	local step = G.current
	if step and step.swipe then step.swipe(State(step.id), dir) end
end

-- Телефон відкрили: гайд починається або продовжується з того ж кроку (складання Duo будує екран заново)
function ZPH.GuideOnOpen()
	if G.active or not Seen() then
		G.active = true
		Build()
	end
end

