-- oink.industries
-- lua source: lua/zph/cl_app_messages.lua
-- Messages (SMS між гравцями). Telegram тепер окремий застосунок: cl_app_telegram.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local ACCENT = Color(0, 122, 255)

-- чат, який зараз відкритий (щоб не показувати спливаюче сповіщення для нього ж)
function ZPH.IsChatOpen(d)
	if d.app == "tg" then
		if d.channel then return false end
		return ZPH.TgIsOpen ~= nil and ZPH.TgIsOpen(d)
	end
	local app = ZPH.App
	if not IsValid(app) or not app.Chat or app.AppId ~= "messages" then return false end
	return app.Chat.peer ~= nil and app.Chat.peer == d.peer
end

local function ShortTime(t)
	if not t or t <= 0 then return "" end
	if os.date("%Y%m%d", t) == os.date("%Y%m%d") then return os.date("%H:%M", t) end
	return os.date("%d.%m", t)
end

local function NewChatModal(root)
	local m = UI.Modal(ZPH.Screen, "New message", S(560))
	local b = m.Body
	local hint = vgui.Create("DPanel", b)
	hint:Dock(TOP)
	hint:SetTall(S(26))
	hint.Paint = function(s, w, h)
		draw.SimpleText("Choose who to write to", "ZPH.sm", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local pl = UI.PlayerList(b, false, true)
	pl:Dock(FILL)
	pl:DockMargin(0, 0, 0, S(8))
	local go = UI.Button(b, "Open chat", function()
		local sid = pl:GetFirst()
		if not sid then ZPH.Notify("Select a player", "", "err") return end
		m:Close()
		root:OpenChat({ peer = sid })
	end, ACCENT)
	go:Dock(BOTTOM)
	go:SetTall(S(44))
end

ZPH.RegisterApp("messages", {
	name = "Messages", icon = "chat", c1 = Color(110, 230, 120), c2 = Color(30, 170, 70),
	badge = function()
		local d = ZPH.Data.msg_unread
		return d and (d.sms or 0) or 0
	end,
	build = function(root)
		root.NextPoll = CurTime() + 8
		root.Paint = function(s, w, h)
			surface.SetDrawColor(C.card)
			surface.DrawRect(0, 0, w, h)
		end
		-- на широкому екрані список і чат стоять поруч
		local wide = root:GetWide() > S(800)
		root.Wide = wide
		local listHost = vgui.Create("DPanel", root)
		listHost.Paint = UI.Nop
		local chatHost = vgui.Create("DPanel", root)
		chatHost.Paint = wide and function(s, w, h)
			surface.SetDrawColor(C.line)
			surface.DrawRect(0, 0, 1, h)
		end or UI.Nop
		if wide then
			listHost:Dock(LEFT)
			listHost:SetWide(math.floor(root:GetWide() * 0.36))
		else
			listHost:Dock(FILL)
		end
		chatHost:Dock(FILL)

		-- ===== Список чатів =====
		function root:ShowList()
			self.Chat = nil
			if not wide then
				chatHost:SetVisible(false)
				listHost:SetVisible(true)
				chatHost:Clear()
			end
			listHost:Clear()
			UI.TopBar(listHost, "Messages", { { "edit", function() NewChatModal(self) end } })
			local list = UI.Scroll(listHost)
			list:Dock(FILL)
			list:DockMargin(0, 0, 0, S(4))
			self.ListPanel = list
			self:FillList()
			ZPH.Send("msg_threads", { app = "sms" })
			self:InvalidateLayout(true)
		end

		function root:FillList()
			local list = self.ListPanel
			if not IsValid(list) then return end
			local d = ZPH.Data.msg_threads
			if not d or d.app ~= "sms" then return end
			local scroll = list:GetVBar():GetScroll()
			list:Clear()
			if #d.list == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(120))
				e.Paint = function(s, w, h)
					draw.SimpleText("No chats yet", "ZPH.md", w / 2, h / 2 - S(10), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText("Tap the pencil to write a message", "ZPH.xs", w / 2, h / 2 + S(14), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			for _, t in ipairs(d.list) do
				local row = vgui.Create("DButton", list)
				row:SetText("")
				row:Dock(TOP)
				row:SetTall(S(76))
				row.Paint = function(s, w, h)
					-- список iOS: без карток, тонка лінія між рядками, синя крапка замість лічильника
					local open = wide and root.Chat and root.Chat.peer == t.peer
					if open then
						surface.SetDrawColor(ACCENT)
						surface.DrawRect(0, 0, w, h)
					elseif s:IsDown() then
						surface.SetDrawColor(C.fill)
						surface.DrawRect(0, 0, w, h)
					end
					if t.unread > 0 then UI.Circle(S(11), h / 2, S(5), ACCENT, 14) end
					UI.Avatar(S(48), h / 2, S(25), t.name)
					if t.online then UI.Circle(S(66), h / 2 + S(18), S(6), C.green, 12) end
					local fg, sub = open and color_white or C.text, open and Color(255, 255, 255, 210) or C.sub
					draw.SimpleText(UI.Trunc(t.name, "ZPH.mdb", w - S(180)), "ZPH.mdb", S(86), S(13), fg)
					local preview = (t.lastMine and "You: " or "") .. t.last
					draw.SimpleText(UI.Trunc(preview, "ZPH.sm", w - S(120)), "ZPH.sm", S(86), S(41), sub)
					draw.SimpleText(ShortTime(t.time), "ZPH.sm", w - S(34), S(15), sub, TEXT_ALIGN_RIGHT)
					UI.Line(w - S(24), S(19), w - S(18), S(25), S(2), sub)
					UI.Line(w - S(18), S(25), w - S(24), S(31), S(2), sub)
					surface.SetDrawColor(C.line)
					surface.DrawRect(S(86), h - 1, w - S(86), 1)
				end
				row.DoClick = function()
					UI.Click()
					root:OpenChat({ peer = t.peer })
				end
			end
			list:InvalidateLayout(true)
			list:GetVBar():SetScroll(scroll)
		end

		-- ===== Чат =====
		function root:OpenChat(target)
			self.Chat = { peer = target.peer }
			self.LastMsgId = nil
			chatHost:Clear()
			if not wide then
				listHost:SetVisible(false)
				chatHost:SetVisible(true)
			end

			local hd = UI.Header(chatHost, "", function() self:ShowList() end)
			hd.Paint = function(s, w, h)
				local c = self.Chat or {}
				draw.SimpleText(UI.Trunc(c.title or "…", "ZPH.mdb", w - S(200)), "ZPH.mdb", w / 2, h / 2 - S(9), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(c.online and "online" or "offline", "ZPH.xs", w / 2, h / 2 + S(11), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(C.line)
				surface.DrawRect(S(16), h - 1, w - S(32), 1)
			end
			if wide then hd:GetChildren()[1]:SetVisible(false) end

			local bar = vgui.Create("DPanel", chatHost)
			bar:Dock(BOTTOM)
			bar:SetTall(S(50))
			bar:DockPadding(S(12), S(6), S(12), S(6))
			bar.Paint = UI.Nop
			local entry = UI.Entry(bar, "Message…")
			entry:Dock(FILL)
			local function Send()
				local text = string.Trim(entry:GetText() or "")
				if text == "" then return end
				ZPH.Send("msg_send", { app = "sms", peer = self.Chat.peer, text = text })
				entry:SetText("")
				entry:RequestFocus()
			end
			entry.OnEnter = Send
			local send = UI.IconButton(bar, "arrowup", Send, color_white, ACCENT)
			send:Dock(RIGHT)
			send:SetWide(S(38))
			send:DockMargin(S(8), 0, 0, 0)

			local list = UI.Scroll(chatHost)
			list:Dock(FILL)
			list:DockMargin(S(10), S(6), S(10), 0)
			self.ChatPanel = list
			self:InvalidateLayout(true)
			ZPH.Send("msg_open", { app = "sms", peer = target.peer })
		end

		function root:FillChat(d)
			local list = self.ChatPanel
			if not IsValid(list) then return end
			local c = self.Chat
			if not c or d.peer ~= c.peer then return end
			c.title, c.online = d.title, d.online
			local lastId = #d.msgs > 0 and d.msgs[#d.msgs].id or 0
			if self.LastMsgId == lastId then return end
			self.LastMsgId = lastId

			list:Clear()
			if #d.msgs == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(90))
				e.Paint = function(s, w, h)
					draw.SimpleText("Say hi!", "ZPH.sm", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			local total = wide and (self:GetWide() - listHost:GetWide()) or self:GetWide()
			local maxW = math.floor((total - S(20)) * (wide and 0.6 or 0.74))
			local lineH = S(23)
			local prevTime = 0
			for _, msg in ipairs(d.msgs) do
				-- час показуємо рядком над бульбашкою, коли розмова поновилась після паузи, як на iOS
				if msg.time - prevTime > 600 then
					local stamp = vgui.Create("DPanel", list)
					stamp:Dock(TOP)
					stamp:SetTall(S(30))
					stamp.Paint = function(s, w, h)
						draw.SimpleText(os.date("%d.%m  %H:%M", msg.time), "ZPH.cap", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
				prevTime = msg.time
				local lines = UI.Wrap(msg.text, "ZPH.md", maxW - S(26))
				surface.SetFont("ZPH.md")
				local textW = 0
				for _, l in ipairs(lines) do textW = math.max(textW, (surface.GetTextSize(l))) end
				local bw = math.max(textW + S(26), S(44))
				local bh = #lines * lineH + S(14)
				local row = vgui.Create("DPanel", list)
				row:Dock(TOP)
				row:SetTall(bh)
				row:DockMargin(0, 0, 0, S(4))
				row.Paint = function(s, w, h)
					local x = msg.mine and (w - bw - S(4)) or S(2)
					draw.RoundedBox(S(18), x, 0, bw, h, msg.mine and ACCENT or C.bubble)
					for i, l in ipairs(lines) do
						draw.SimpleText(l, "ZPH.md", x + S(13), S(7) + (i - 1) * lineH, msg.mine and color_white or C.text)
					end
				end
			end
			list:InvalidateLayout(true)
			-- смуга прокрутки дізнається новий розмір лише після розкладки, тому пробуємо двічі
			for _, delay in ipairs({ 0.03, 0.18 }) do
				timer.Simple(delay, function()
					if IsValid(list) then list:GetVBar():SetScroll(list:GetVBar().CanvasSize or 0) end
				end)
			end
		end

		function root:OnData(action, d)
			if action == "msg_threads" and d.app == "sms" then
				self:FillList()
			elseif action == "msg_chat" and d.app == "sms" then
				self:FillChat(d)
			elseif action == "msg_new" and d.app == "sms" then
				ZPH.Send("msg_threads", { app = "sms" })
				if ZPH.IsChatOpen(d) then
					timer.Simple(0.05, function()
						if IsValid(self) and self.Chat then ZPH.Send("msg_open", { app = "sms", peer = self.Chat.peer }) end
					end)
				end
			end
		end

		-- свайп вправо в чаті - назад до списку чатів
		function root:OnSwipe(dir)
			if dir == "right" and self.Chat and not wide then
				UI.Click()
				self:ShowList()
				return true
			end
		end

		function root:OnBack()
			if self.Chat and not wide then
				self:ShowList()
				return true
			end
		end

		root.Think = function(s)
			if CurTime() < s.NextPoll then return end
			s.NextPoll = CurTime() + 8
			if s.Chat and s.Chat.peer then
				ZPH.Send("msg_open", { app = "sms", peer = s.Chat.peer })
			else
				ZPH.Send("msg_threads", { app = "sms" })
			end
		end

		root:ShowList()
	end,
})

