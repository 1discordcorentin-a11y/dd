-- oink.industries
-- lua source: lua/zph/cl_app_snap.lua
-- Snapchat: камера (фото тапом, відео утриманням до 10 с), підпис, Send To + My Story, чат зі статусами снепів,
-- серії 🔥 і ⌛, перегляд снепів (один повтор, сповіщення про скріншот), історії, друзі, Quick Add, профіль.
-- Snap Map, маски й Snapchat+ - у cl_snap_extra.lua.
local UI = ZPH.UI
local S = ZPH.S
local SN = ZPH.SN
local M = ZPH.Media

local K = {
	yellow = SN.Yellow, blue = SN.Blue, red = SN.Red, purple = SN.Purple,
	bg = Color(255, 255, 255), text = Color(0, 0, 0), sub = Color(140, 140, 150), line = Color(232, 232, 236),
	fill = Color(240, 240, 244), dark = Color(0, 0, 0), white = Color(255, 255, 255), shade = Color(0, 0, 0, 120),
}
ZPH.SNColors = K

local cv_notify = CreateClientConVar("zph_snap_notify", "1", true, false, "Snapchat banners")

local function Btn(parent, paint, click)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = paint
	b.DoClick = function(s) UI.Click() click(s) end
	return b
end

local function Avatar(cx, cy, r, mediaId, name)
	local mat = M.Mat(mediaId)
	if mat and not mat:IsError() then UI.TexCircle(cx, cy, r, mat, 32) else UI.Avatar(cx, cy, r, name or "?") end
end

-- статус снепа: квадрат (фото червоний, відео фіолетовий), повний - нове, контур - відкрите; стрілка - надіслане
local function SnapIcon(x, y, s, kind, filled, sent)
	local col = kind == "video" and K.purple or K.red
	if sent then
		draw.NoTexture()
		surface.SetDrawColor(col)
		if filled then
			UI.PolyAny({ { x = x, y = y }, { x = x + s, y = y + s / 2 }, { x = x, y = y + s } })
		else
			UI.Line(x, y, x + s, y + s / 2, S(2), col) UI.Line(x + s, y + s / 2, x, y + s, S(2), col) UI.Line(x, y, x, y + s, S(2), col)
		end
		return
	end
	if filled then draw.RoundedBox(S(2), x, y, s, s, col) else
		surface.SetDrawColor(col) surface.DrawOutlinedRect(x, y, s, s, math.max(1, S(2)))
	end
end

local function StatusText(f)
	if #f.newSnaps > 0 then return (f.newSnaps[1].kind == "video" and "New Snap" or "New Snap"), "new", f.newSnaps[1].kind end
	if f.unread > 0 then return "New Chat", "chat" end
	if f.last then
		local ago = UI.TimeAgo(os.time() - f.last.created)
		if f.last.shot then return "Screenshot · " .. ago, f.last.mine and "sentshot" or "shot", f.last.kind end
		if f.last.mine then return (f.last.opened and "Opened · " or "Delivered · ") .. ago, f.last.opened and "sentopen" or "sent", f.last.kind end
		return (f.replay and "Tap to replay · " or "Received · ") .. ago, "recv", f.last.kind
	end
	return "Tap to chat", "none"
end

ZPH.Handlers = ZPH.Handlers or {}
ZPH.Handlers.snap_notify = function(d)
	if cv_notify:GetBool() then ZPH.Notify(d.text or "Snapchat", d.sub or "", "info") end
end

-- ===== Перегляд снепа / історії =====
-- items = { { media, kind, secs, caption, capY, title, sub, onSeen, id, story } }; done() після останнього
local function Viewer(root, items, done)
	local v = vgui.Create("DPanel", root)
	v:SetPos(0, 0)
	v:SetSize(root:GetWide(), root:GetTall())
	v:SetZPos(950)
	v.ZPH_NoSwipe = true
	v.Index = 0
	root.Viewer = v
	local pl
	local function Close()
		if IsValid(v) then v:Remove() end
		if done then done() end
	end
	local Next
	local function Show(i)
		if IsValid(pl) then pl:Remove() end
		local it = items[i]
		if not it then Close() return end
		v.Index = i
		v.T0 = nil
		v.Item = it
		v.Ready = false
		M.Get(it.media, function(path)
			if not IsValid(v) or v.Item ~= it then return end
			if not path then Next() return end
			v.Ready = true
			v.T0 = RealTime()
			if it.onSeen then it.onSeen() end
			if it.kind == "video" then
				pl = ZPH.TTPlayer(v)
				pl:SetSize(v:GetWide(), v:GetTall())
				pl:SetZPos(-1)
				pl:Load({ rc = { segs = { { m = it.media, a = 0, b = 0, r = 1 } } }, overlays = false })
				pl.OnLoop = function() Next() end
			else
				it.mat = Material("data/" .. path, "smooth")
			end
		end)
	end
	Next = function() Show(v.Index + 1) end
	v.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h)
		local it = s.Item
		if not it then return end
		if it.mat and not it.mat:IsError() then
			surface.SetMaterial(it.mat) surface.SetDrawColor(255, 255, 255) ZPH.DrawCover(0, 0, w, h)
		end
	end
	v.PaintOver = function(s, w, h)
		local it = s.Item
		if not it then return end
		if not s.Ready then
			local p = M.Progress(it.media) or 0
			draw.SimpleText("Loading " .. math.floor(p * 100) .. "%", "ZPH.sm", w / 2, h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		if it.caption and it.caption ~= "" then
			local y = (it.capY or 0.5) * h
			surface.SetDrawColor(0, 0, 0, 140) surface.DrawRect(0, y - S(18), w, S(36))
			draw.SimpleText(it.caption, "ZPH.md", w / 2, y, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		-- хто, і скільки лишилось
		Avatar(S(30), S(30), S(16), it.avatar, it.title)
		draw.SimpleText(it.title or "", "ZPH.mdb", S(54), S(18), K.white)
		draw.SimpleText(it.sub or "", "ZPH.cap", S(54), S(40), Color(230, 230, 230))
		if it.kind ~= "video" and s.T0 then
			local left = math.Clamp(1 - (RealTime() - s.T0) / (it.secs or 5), 0, 1)
			UI.Ring(w - S(28), S(30), S(12), S(3), Color(255, 255, 255, 60), 0, 360, 24)
			UI.Ring(w - S(28), S(30), S(12), S(3), K.white, -90, -90 + 360 * left, 24)
			if left <= 0 then Next() end
		end
		-- смужки історії
		if #items > 1 then
			local n = #items
			local bw = (w - S(16) - (n - 1) * S(3)) / n
			for i = 1, n do
				surface.SetDrawColor(255, 255, 255, i <= s.Index and 230 or 80)
				surface.DrawRect(S(8) + (i - 1) * (bw + S(3)), S(6), bw, S(3))
			end
		end
	end
	local tap = Btn(v, UI.Nop, function() Next() end)
	tap:Dock(FILL)
	v.Think = function(s)
		local cv = M.Uploading()
		if cv then Close() end
	end
	-- скріншот (клавіша скріншота гри), поки відкрито
	hook.Add("PlayerBindPress", "ZPH_SnapShot", function(_, bind, pressed)
		if not pressed or not IsValid(v) or not v.Item then return end
		if string.find(bind, "jpeg", 1, true) or string.find(bind, "screenshot", 1, true) then
			local it = v.Item
			if it.story then ZPH.Send("snap_screenshot", { story = it.id }) elseif it.id then ZPH.Send("snap_screenshot", { id = it.id }) end
		end
	end)
	v.OnRemove = function() hook.Remove("PlayerBindPress", "ZPH_SnapShot") end
	Show(1)
	return v
end

ZPH.SnapViewer = Viewer

-- ===== Камера і відправка =====
local function SnapCamera(root, parent, opts)
	opts = opts or {}
	local E = ZPH.CamEngine
	local v = vgui.Create("DPanel", parent)
	v:Dock(FILL)
	v.Paint = UI.Nop
	E.InitRT()
	local Cam = E.Cam
	Cam.root = v
	Cam.front = opts.front or false
	Cam.fov = 80
	Cam.mode = "video"
	Cam.smooth = nil
	Cam.nextRender = 0
	E.SendState()
	v.Filter = "normal"
	local function ApplyFilterAndMask()
		local f = ZPH.TT.FilterById[v.Filter]
		local mask = ZPH.SnapMaskPost and ZPH.SnapMaskPost(v.Mask)
		Cam.post = function(w, h)
			if mask then mask(w, h) end
			if f and f.cm and ZPH.TTApplyCM then ZPH.TTApplyCM(f.cm, w, h) end
		end
	end
	ApplyFilterAndMask()
	v.SetFilter = function(s, id) s.Filter = id ApplyFilterAndMask() end
	v.SetMask = function(s, id) s.Mask = id ApplyFilterAndMask() end

	local rec
	local feed = vgui.Create("DPanel", v)
	feed:Dock(FILL)
	feed.OnZPHWheel = function(_, dir) Cam.fov = math.Clamp(Cam.fov + dir * 5, 15, 100) return true end
	E.DoubleTapFlip(feed)
	feed.Paint = function(s, w, h)
		surface.SetDrawColor(10, 10, 12) surface.DrawRect(0, 0, w, h)
		E.DrawFeed(ZPH.DrawCover, 0, 0, w, h)
		if rec then
			local left = math.Clamp((RealTime() - rec.t0) / SN.MaxVideo, 0, 1)
			UI.Ring(w / 2, h - S(78), S(42), S(6), K.red, -90, -90 + 360 * left, 48)
		end
	end
	function v:Stop()
		E.StopRec()
		Cam.post = nil
		Cam.onPhoto = nil
		Cam.root = nil
		E.SendState()
	end

	local function Captured(kind, path, name)
		v:Stop()
		root:ShowPreview({ kind = kind, path = path, name = name, to = opts.to, filter = v.Filter, mask = v.Mask })
	end

	-- великий круглий спуск: тап - фото, утримання - відео
	local shutter = vgui.Create("DPanel", v)
	shutter:SetSize(S(86), S(86))
	shutter:SetZPos(2)
	shutter.Paint = function(s, w, h)
		-- з відкритими лінзами вибрана лінза видна крізь кільце
		UI.Ring(w / 2, h / 2, S(38), S(6), K.white, 0, 360, 48)
		if rec then UI.Circle(w / 2, h / 2, S(30), K.red, 40) end
	end
	shutter.OnMousePressed = function(s)
		s.Down = RealTime()
		timer.Create("ZPH_SnapHold", 0.35, 1, function()
			if not IsValid(s) or not s.Down then return end
			local ok = E.StartRec({ prefix = "zsn_", bitrate = SN.Bitrate, onDone = function(name, secs)
				if not name then ZPH.Notify("Recording failed", "", "err") return end
				Captured("video", "videos/" .. name .. ".webm", name)
			end })
			if ok then rec = { t0 = RealTime() } end
		end)
	end
	shutter.OnMouseReleased = function(s)
		s.Down = nil
		timer.Remove("ZPH_SnapHold")
		if rec then
			rec = nil
			E.StopRec()
			return
		end
		Cam.onPhoto = function(filename) Captured("photo", filename) end
		Cam.shot = true
	end
	v.Think = function()
		if rec and RealTime() - rec.t0 >= SN.MaxVideo then
			rec = nil
			E.StopRec()
		end
	end

	-- верх: профіль, пошук друзів; праворуч: розвернути, фільтри, маски
	local prof = Btn(v, function(s, w, h)
		Avatar(w / 2, h / 2, S(18), root.Me and root.Me.avatar or 0, root.Me and root.Me.name or "?")
	end, function() root:OpenProfile() end)
	prof:SetPos(S(12), S(10)) prof:SetSize(S(44), S(44))
	local search = Btn(v, function(s, w, h)
		UI.Circle(w / 2, h / 2, S(18), Color(0, 0, 0, 80), 24)
		UI.Icon("search", w / 2, h / 2, S(18), K.white, S(2.5))
	end, function() root:OpenAddFriends() end)
	search:SetPos(S(60), S(10)) search:SetSize(S(44), S(44))
	local tools = {
		{ "refresh", function() Cam.front = not Cam.front Cam.smooth = nil E.SendState() end },
		{ "image", function()
			local list = ZPH.TT.Filters
			local idx = 1
			for i, f in ipairs(list) do if f.id == v.Filter then idx = i end end
			local nf = list[idx % #list + 1]
			v:SetFilter(nf.id)
			ZPH.Notify(nf.name, "Filter", "info")
		end },
		{ "speaker", function() E.ToggleVoice() end, true },
	}
	for i, t in ipairs(tools) do
		local b = Btn(v, function(s, w, h)
			local voice = t[3]
			local on = voice and E.VoiceOn()
			UI.Circle(w / 2, h / 2, S(18), on and K.yellow or Color(0, 0, 0, 80), 24)
			UI.Icon(voice and (on and "speaker" or "mute") or t[1], w / 2, h / 2, S(18), on and K.dark or K.white, S(2.5))
		end, t[2])
		b:SetSize(S(44), S(44))
		b.PerformLayout = function(s) s:SetPos(v:GetWide() - S(56), S(10) + (i - 1) * S(52)) end
	end
	v.PerformLayout = function(s, w, h)
		shutter:SetPos((w - S(86)) / 2, h - S(122))
		if IsValid(s.LensBar) then s.LensBar:InvalidateLayout() end
	end
	v.Shutter = shutter
	-- лінзи завжди внизу, як у Snapchat (спершу "None")
	timer.Simple(0, function() if IsValid(v) and ZPH.SnapLensBar and not IsValid(v.LensBar) then ZPH.SnapLensBar(v) end end)
	return v
end

-- ===== Застосунок =====
ZPH.RegisterApp("snapchat", {
	name = "Snapchat", icon = "camera", asset = "zph/apps/ic_snapchat.png", theme = "light",
	c1 = Color(255, 252, 0), c2 = Color(255, 230, 0),
	build = function(root)
		root:DockPadding(0, S(46), 0, S(22))
		root.Paint = function(s, w, h) surface.SetDrawColor(K.bg) surface.DrawRect(0, 0, w, h) end
		root.Tab = "camera"
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop
		root.Body = body

		local nav = vgui.Create("DPanel", root)
		nav:Dock(BOTTOM)
		nav:SetTall(S(56))
		nav:SetZPos(100)
		local TABS = { { "map", "Map", "globe" }, { "chat", "Chat", "chat" }, { "camera", "", "camera" }, { "stories", "Stories", "people" } }
		nav.Paint = function(s, w, h)
			local dark = root.Tab == "camera"
			surface.SetDrawColor(dark and Color(0, 0, 0) or K.bg) surface.DrawRect(0, 0, w, h)
			local cw = w / #TABS
			for i, t in ipairs(TABS) do
				local cx = (i - 0.5) * cw
				local on = root.Tab == t[1]
				local col = on and (t[1] == "chat" and K.blue or (t[1] == "stories" and K.purple or (t[1] == "map" and Color(52, 199, 89) or K.yellow))) or (dark and K.white or K.sub)
				UI.Icon(t[3], cx, h / 2 - S(6), S(24), col, S(2.2))
				if t[2] ~= "" then draw.SimpleText(t[2], "ZPH.tab", cx, h / 2 + S(16), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
				if t[1] == "chat" and (root.Unread or 0) > 0 then
					UI.Circle(cx + S(14), h / 2 - S(16), S(8), K.red, 16)
					draw.SimpleText(tostring(math.min(99, root.Unread)), "ZPH.cap", cx + S(14), h / 2 - S(16), K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end
		for i, t in ipairs(TABS) do
			local b = Btn(nav, UI.Nop, function() root:SetTab(t[1]) end)
			b.PerformLayout = function(s) local cw = nav:GetWide() / #TABS s:SetPos((i - 1) * cw, 0) s:SetSize(cw, nav:GetTall()) end
		end

		function root:Clear()
			if IsValid(self.View) then
				if self.View.Stop then self.View:Stop() end
				self.View:Remove()
			end
			if IsValid(self.Over) then
				if self.Over.Stop then self.Over:Stop() end
				self.Over:Remove()
			end
		end

		function root:SetTab(tab)
			if not self.Me then return end
			self:Clear()
			self.Tab = tab
			nav:SetVisible(true)
			if tab == "camera" then self.View = SnapCamera(self, body)
			elseif tab == "chat" then self.View = self:ChatList(body)
			elseif tab == "stories" then self.View = self:StoriesList(body)
			elseif tab == "map" then self.View = ZPH.SnapMap and ZPH.SnapMap(self, body) or nil end
		end

		-- повноекранний шар поверх вкладок (прев'ю, відправка, чат, профіль)
		function root:Overlay(make, keepNav)
			if IsValid(self.Over) then
				if self.Over.Stop then self.Over:Stop() end
				self.Over:Remove()
			end
			local o = vgui.Create("DPanel", root)
			o:SetPos(0, 0)
			o:SetSize(root:GetWide(), root:GetTall())
			o:SetZPos(500)
			o:DockPadding(0, S(46), 0, S(22))
			o.Paint = function(s, w, h) surface.SetDrawColor(K.bg) surface.DrawRect(0, 0, w, h) end
			self.Over = o
			make(o)
			return o
		end
		function root:CloseOverlay()
			if IsValid(self.Over) then
				if self.Over.Stop then self.Over:Stop() end
				self.Over:Remove()
			end
		end

		local function Header(o, title, back, right)
			local h = vgui.Create("DPanel", o)
			h:Dock(TOP) h:SetTall(S(52))
			h.Paint = function(s, w, hh)
				draw.SimpleText(title, "ZPH.title", w / 2, hh / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(K.line) surface.DrawRect(0, hh - 1, w, 1)
			end
			if back then
				local b = Btn(h, function(s, w, hh) UI.Icon("back", w / 2, hh / 2, S(20), K.text, S(2.5)) end, back)
				b:SetPos(S(4), S(4)) b:SetSize(S(44), S(44))
			end
			if right then
				local b = Btn(h, function(s, w, hh) UI.Icon(right[1], w / 2, hh / 2, S(20), K.text, S(2.5)) end, right[2])
				b.PerformLayout = function(s) s:SetPos(h:GetWide() - S(48), S(4)) s:SetSize(S(44), S(44)) end
			end
			return h
		end
		root.Header = Header

		-- ===== Прев'ю знятого =====
		function root:ShowPreview(shot)
			nav:SetVisible(false)
			self.CurShot = shot
			self:Overlay(function(o)
				o:DockPadding(0, 0, 0, 0)
				o.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
				shot.secs = 5
				shot.capY = 0.6
				local mat = shot.kind == "photo" and Material("data/" .. shot.path, "smooth") or nil
				local pl
				if shot.kind == "video" then
					pl = ZPH.TTPlayer(o)
					pl:Dock(FILL)
					timer.Simple(0, function() if IsValid(pl) then pl:Load({ rc = { segs = { { m = shot.name, a = 0, b = 0, r = 1 } } }, overlays = false }) end end)
				end
				local cap = vgui.Create("DPanel", o)
				cap:SetZPos(10)
				cap.Paint = function(s, w, h)
					local t = s.Entry and s.Entry:GetText() or ""
					if t == "" and not s.Editing then return end
					surface.SetDrawColor(0, 0, 0, 140) surface.DrawRect(0, 0, w, h)
				end
				local entry = UI.Entry(cap, "")
				entry:SetVisible(false)
				entry:SetFont("ZPH.md")
				entry.Paint = function(s, w, h)
					local t = s:GetText() or ""
					draw.SimpleText(t ~= "" and t or (s:HasFocus() and "|" or ""), "ZPH.md", w / 2, h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				cap.Entry = entry
				-- підпис тягнеться вгору-вниз
				cap.OnMousePressed = function(s) s.Drag = true s.Y0 = select(2, o:CursorPos()) s.C0 = shot.capY end
				cap.Think = function(s)
					if s.Drag then
						if not input.IsMouseDown(MOUSE_LEFT) then s.Drag = false return end
						local _, my = o:CursorPos()
						shot.capY = math.Clamp(s.C0 + (my - s.Y0) / o:GetTall(), 0.08, 0.9)
						o:InvalidateLayout()
					end
				end
				o.Paint = function(s, w, h)
					surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h)
					if mat and not mat:IsError() then surface.SetMaterial(mat) surface.SetDrawColor(255, 255, 255) ZPH.DrawCover(0, 0, w, h) end
				end
				local function Discard()
					if shot.kind == "photo" then file.Delete(shot.path) end
					self:CloseOverlay()
					self:SetTab("camera")
				end
				local x = Btn(o, function(s, w, h) UI.Circle(w / 2, h / 2, S(18), Color(0, 0, 0, 90), 24) UI.Icon("close", w / 2, h / 2, S(18), K.white, S(2.5)) end, Discard)
				x:SetPos(S(10), S(52)) x:SetSize(S(44), S(44)) x:SetZPos(20)
				local tbtn = Btn(o, function(s, w, h) UI.Circle(w / 2, h / 2, S(18), Color(0, 0, 0, 90), 24) draw.SimpleText("T", "ZPH.lg", w / 2, h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end, function()
					entry:SetVisible(true)
					cap.Editing = true
					ZPH.Phone:SetKeyboardInputEnabled(true)
					entry:RequestFocus()
				end)
				tbtn:SetSize(S(44), S(44)) tbtn:SetZPos(20)
				local timerBtn
				if shot.kind == "photo" then
					timerBtn = Btn(o, function(s, w, h)
						UI.Circle(w / 2, h / 2, S(18), Color(0, 0, 0, 90), 24)
						draw.SimpleText(shot.secs .. "s", "ZPH.mdb", w / 2, h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end, function()
						local list = SN.PhotoSeconds
						local idx = 1
						for i, v2 in ipairs(list) do if v2 == shot.secs then idx = i end end
						shot.secs = list[idx % #list + 1]
					end)
					timerBtn:SetSize(S(44), S(44)) timerBtn:SetZPos(20)
				end
				local send = Btn(o, function(s, w, h)
					draw.RoundedBox(h / 2, 0, 0, w, h, K.blue)
					draw.SimpleText(shot.to and ("Send to " .. shot.to.name) or "Send To", "ZPH.mdb", w / 2 - S(10), h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					UI.Icon("send", w - S(22), h / 2, S(16), K.white, S(2))
				end, function()
					shot.caption = entry:GetText() or ""
					if shot.to then self:SendSnap(shot, { shot.to.sid }, false) else self:SendTo(shot) end
				end)
				send:SetSize(S(180), S(46)) send:SetZPos(20)
				o.PerformLayout = function(s, w, h)
					cap:SetPos(0, shot.capY * h - S(18)) cap:SetSize(w, S(36))
					entry:SetPos(0, 0) entry:SetSize(w, S(36))
					tbtn:SetPos(w - S(56), S(52))
					if timerBtn then timerBtn:SetPos(w - S(56), S(104)) end
					send:SetPos(w - S(196), h - S(70))
				end
				o.Stop = function() if IsValid(pl) then pl:Stop() end end
			end)
		end

		-- ===== Send To =====
		function root:SendTo(shot)
			local prev = self.Over
			local o = vgui.Create("DPanel", root)
			o:SetPos(0, 0) o:SetSize(root:GetWide(), root:GetTall()) o:SetZPos(600)
			o:DockPadding(0, S(46), 0, S(22))
			o.Paint = function(s, w, h) surface.SetDrawColor(K.bg) surface.DrawRect(0, 0, w, h) end
			Header(o, "Send To", function() o:Remove() end)
			local sel, story = {}, false
			local scroll = UI.Scroll(o)
			scroll:Dock(FILL)
			local function Row(label, sub, isOn, toggle, avatar)
				local r = Btn(scroll, function(s, w, h)
					if avatar then Avatar(S(32), h / 2, S(20), avatar.avatar, avatar.name) else UI.Circle(S(32), h / 2, S(20), K.purple, 24) UI.Icon("people", S(32), h / 2, S(18), K.white, S(2)) end
					draw.SimpleText(label, "ZPH.mdb", S(62), sub and S(12) or h / 2, K.text, TEXT_ALIGN_LEFT, sub and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
					if sub then draw.SimpleText(sub, "ZPH.xs", S(62), S(36), K.sub) end
					local on = isOn()
					UI.Circle(w - S(30), h / 2, S(12), on and K.blue or K.line, 20)
					if on then UI.Icon("check", w - S(30), h / 2, S(12), K.white, S(2)) else UI.Circle(w - S(30), h / 2, S(10), K.bg, 20) end
				end, toggle)
				r:Dock(TOP) r:SetTall(S(60))
			end
			Row("My Story", "Friends can see it for 24 hours", function() return story end, function() story = not story end)
			local sec = UI.Label(scroll, "FRIENDS", "ZPH.xs", K.sub)
			sec:Dock(TOP) sec:SetTall(S(30)) sec:DockMargin(S(16), S(6), 0, 0)
			for _, f in ipairs(self.Home and self.Home.friends or {}) do
				Row(f.name, f.streak and f.streak.streak > 0 and ("🔥 " .. f.streak.streak) or nil, function() return sel[f.sid] end, function() sel[f.sid] = not sel[f.sid] or nil end, f)
			end
			local go = Btn(o, function(s, w, h)
				local n = table.Count(sel) + (story and 1 or 0)
				draw.RoundedBox(h / 2, 0, 0, w, h, n > 0 and K.blue or K.sub)
				draw.SimpleText(n > 0 and ("Send (" .. n .. ")") or "Choose friends", "ZPH.mdb", w / 2, h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end, function()
				local to = table.GetKeys(sel)
				if #to == 0 and not story then return end
				o:Remove()
				self:SendSnap(shot, to, story)
			end)
			go:Dock(BOTTOM) go:SetTall(S(48)) go:DockMargin(S(16), S(8), S(16), S(8))
		end

		-- завантаження (стоїш на місці) і відправка
		function root:SendSnap(shot, to, story)
			local data = shot
			local files = { { path = shot.path, from = shot.kind == "photo" and "DATA" or "GAME", app = "snap", kind = shot.kind == "photo" and "image" or "video" } }
			self:CloseOverlay()
			self:SetTab("camera")
			M.Upload(files, "Sending Snap", function(ids, err)
				if shot.kind == "photo" then file.Delete(shot.path) end
				if not ids then ZPH.Notify(err == "cancelled" and "Snap not sent" or "Snap failed", err ~= "cancelled" and (err or "") or "", "err") return end
				ZPH.Send("snap_send", { media = ids[1], kind = data.kind, secs = data.secs, caption = data.caption, capY = data.capY, to = to, story = story,
					extra = { filter = data.filter, mask = data.mask } })
			end)
		end

		-- ===== Чат =====
		function root:ChatList(parent)
			local v = vgui.Create("DPanel", parent)
			v:Dock(FILL)
			v.Paint = UI.Nop
			Header(v, "Chat", nil, { "plus", function() self:OpenAddFriends() end })
			local scroll = UI.Scroll(v)
			scroll:Dock(FILL)
			function v:Fill(h)
				scroll:Clear()
				for _, r in ipairs(h.requests or {}) do
					local row = vgui.Create("DPanel", scroll)
					row:Dock(TOP) row:SetTall(S(64))
					row.Paint = function(s, w, hh)
						surface.SetDrawColor(255, 252, 200) surface.DrawRect(0, 0, w, hh)
						Avatar(S(34), hh / 2, S(22), r.avatar, r.name)
						draw.SimpleText(r.name, "ZPH.mdb", S(66), S(12), K.text)
						draw.SimpleText("Added you · @" .. r.handle, "ZPH.xs", S(66), S(36), K.sub)
					end
					local acc = Btn(row, function(s, w, hh) draw.RoundedBox(hh / 2, 0, 0, w, hh, K.blue) draw.SimpleText("Accept", "ZPH.cap", w / 2, hh / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end,
						function() ZPH.Send("snap_answer", { sid = r.sid, accept = true }) end)
					local ign = Btn(row, function(s, w, hh) UI.Icon("close", w / 2, hh / 2, S(14), K.sub, S(2)) end,
						function() ZPH.Send("snap_answer", { sid = r.sid, accept = false }) end)
					row.PerformLayout = function(s, w, hh)
						acc:SetPos(w - S(130), S(16)) acc:SetSize(S(80), S(32))
						ign:SetPos(w - S(44), S(16)) ign:SetSize(S(32), S(32))
					end
				end
				for _, f in ipairs(h.friends or {}) do
					local row = Btn(scroll, function(s, w, hh)
						Avatar(S(34), hh / 2, S(22), f.avatar, f.name)
						draw.SimpleText(f.name, "ZPH.mdb", S(66), S(10), K.text)
						local txt, st, kind = StatusText(f)
						local isz = S(12)
						if st ~= "none" and st ~= "chat" then
							SnapIcon(S(66), S(39), isz, kind, st == "new" or st == "sent", st == "sent" or st == "sentopen" or st == "sentshot")
						elseif st == "chat" then
							draw.RoundedBox(S(2), S(66), S(39), isz, isz, K.blue)
						end
						local col = st == "new" and (kind == "video" and K.purple or K.red) or (st == "chat" and K.blue or K.sub)
						draw.SimpleText(txt, "ZPH.xs", S(84), S(36), col)
						local sk = f.streak
						if sk and sk.streak > 0 then
							draw.SimpleText(sk.streak .. "🔥" .. (sk.hourglass and "⌛" or ""), "ZPH.sm", w - S(14), hh / 2, K.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						elseif sk and sk.canRestore then
							draw.SimpleText("Restore 🔥", "ZPH.cap", w - S(14), hh / 2, K.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						end
						if f.online then UI.Circle(S(50), hh / 2 + S(16), S(5), Color(52, 199, 89), 12) end
					end, function(s)
						local x = s:CursorPos()
						-- тут self = панель списку (v), а методи належать root
						if #f.newSnaps > 0 and x > S(56) then root:ViewSnaps(f) return end
						if f.replay and x > S(56) and #f.newSnaps == 0 then root:ViewSnaps(f, true) return end
						root:OpenThread(f.sid)
					end)
					row:Dock(TOP) row:SetTall(S(66))
				end
				if #(h.friends or {}) == 0 and #(h.requests or {}) == 0 then
					local l = UI.Label(scroll, "Add friends to start snapping!", "ZPH.sm", K.sub, TEXT_ALIGN_CENTER)
					l:Dock(TOP) l:SetTall(S(80))
				end
			end
			if self.Home then v:Fill(self.Home) end
			return v
		end

		function root:ViewSnaps(f, replay)
			local ids = {}
			if replay then ids = { f.replay } else for _, n in ipairs(f.newSnaps) do ids[#ids + 1] = n.id end end
			local items = {}
			local pending = #ids
			-- сервер віддає дані кожного снепа; збираємо всі, потім показуємо підряд
			self.SnapWait = function(d)
				items[#items + 1] = { media = d.media, kind = d.kind, secs = d.secs, caption = d.caption, capY = d.capY, title = d.from.name,
					sub = d.replay and "Replay" or UI.TimeAgo(0), avatar = d.from.avatar, id = d.id }
				pending = pending - 1
				if pending <= 0 then
					self.SnapWait = nil
					Viewer(self, items, function() ZPH.Send("snap_viewed") end)
				end
			end
			for i, id in ipairs(ids) do timer.Simple(0.06 * i, function() ZPH.Send("snap_open", { id = id }) end) end
		end

		function root:OpenThread(sid)
			nav:SetVisible(false)
			self:Overlay(function(o)
				o.Sid = sid
				local head = Header(o, "", function() self:CloseOverlay() nav:SetVisible(true) ZPH.Send("snap_home") end)
				head.Paint = function(s, w, hh)
					local d = o.Data
					if d then
						Avatar(S(70), hh / 2, S(16), d.other.avatar, d.other.name)
						draw.SimpleText(d.other.name .. (d.streak and d.streak.streak > 0 and ("  " .. d.streak.streak .. "🔥") or ""), "ZPH.mdb", S(94), hh / 2, K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
					surface.SetDrawColor(K.line) surface.DrawRect(0, hh - 1, w, 1)
				end
				local cam = Btn(head, function(s, w, hh) UI.Icon("camera", w / 2, hh / 2, S(20), K.text, S(2.2)) end, function()
					local d = o.Data
					if not d then return end
					self:CloseOverlay()
					self.Tab = "camera"
					self:Clear()
					self.View = SnapCamera(self, body, { to = d.other })
				end)
				cam.PerformLayout = function(s) s:SetPos(head:GetWide() - S(48), S(4)) s:SetSize(S(44), S(44)) end
				local restore = Btn(o, function(s, w, h)
					local d = o.Data
					if not (d and d.streak and d.streak.canRestore) then return end
					draw.RoundedBox(S(10), 0, 0, w, h, Color(255, 240, 240))
					draw.SimpleText("Your " .. d.streak.lost .. "🔥 streak ended. Restore for " .. ZPH.Fmt(SN.RestorePrice), "ZPH.xs", w / 2, h / 2, K.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end, function()
					local d = o.Data
					if d and d.streak and d.streak.canRestore then ZPH.Send("snap_restore", { sid = sid }) timer.Simple(0.3, function() ZPH.Send("snap_thread", { sid = sid }) end) end
				end)
				restore:Dock(TOP) restore:SetTall(S(0)) restore:DockMargin(S(12), S(6), S(12), 0)
				local bottom = vgui.Create("DPanel", o)
				bottom:Dock(BOTTOM) bottom:SetTall(S(60))
				bottom.Paint = UI.Nop
				local entry = UI.Entry(bottom, "Send a chat")
				local send = Btn(bottom, function(s, w, h) UI.Circle(w / 2, h / 2, S(18), K.blue, 24) UI.Icon("send", w / 2, h / 2, S(16), K.white, S(2)) end, function()
					local t = string.Trim(entry:GetText() or "")
					if t == "" then return end
					ZPH.Send("snap_chat", { sid = sid, text = t })
					entry:SetText("")
				end)
				bottom.PerformLayout = function(s, w, h)
					entry:SetPos(S(12), S(10)) entry:SetSize(w - S(70), S(40))
					send:SetPos(w - S(52), S(10)) send:SetSize(S(40), S(40))
				end
				local scroll = UI.Scroll(o)
				scroll:Dock(FILL)
				function o:Fill(d)
					self.Data = d
					restore:SetTall(d.streak and d.streak.canRestore and S(40) or 0)
					scroll:Clear()
					-- повідомлення і снепи разом за часом
					local all = {}
					for _, m in ipairs(d.msgs) do all[#all + 1] = { t = m.created, m = m } end
					for _, sn in ipairs(d.snaps) do all[#all + 1] = { t = sn.created, s = sn } end
					table.sort(all, function(x, y) return x.t < y.t end)
					local lastWho
					for _, it in ipairs(all) do
						local mine = (it.m and it.m.mine) or (it.s and it.s.mine)
						local who = mine and "ME" or string.upper(d.other.name)
						local lines
						if it.m and it.m.kind == "text" then lines = UI.Wrap(it.m.text, "ZPH.sm", scroll:GetWide() - S(40)) end
						local h = (who ~= lastWho and S(22) or 0) + (lines and #lines * S(20) or S(22)) + S(6)
						local showWho = who ~= lastWho
						lastWho = who
						local row = vgui.Create("DPanel", scroll)
						row:Dock(TOP) row:SetTall(h)
						local col = mine and K.red or K.blue
						row.Paint = function(s, w, hh)
							local y = 0
							if showWho then draw.SimpleText(who, "ZPH.cap", S(16), S(4), col) y = S(22) end
							surface.SetDrawColor(col) surface.DrawRect(S(10), y, S(2), hh - y - S(4))
							if lines then
								for i, ln in ipairs(lines) do draw.SimpleText(ln, "ZPH.sm", S(18), y + (i - 1) * S(20), K.text) end
							elseif it.m and it.m.kind == "shot" then
								draw.SimpleText((mine and "You" or d.other.name) .. " took a screenshot!", "ZPH.sm", S(18), y, K.sub)
							elseif it.m and it.m.kind == "restore" then
								draw.SimpleText("🔥 Streak restored: " .. (it.m.text or ""), "ZPH.sm", S(18), y, K.red)
							elseif it.s then
								local kind = it.s.kind
								SnapIcon(S(18), y + S(4), S(12), kind, not it.s.opened, it.s.mine)
								local t = it.s.mine and (it.s.opened and "Opened" or "Delivered") or (it.s.opened and "Opened" or "New Snap")
								if it.s.shot then t = t .. " · Screenshot" end
								draw.SimpleText(t, "ZPH.sm", S(36), y, kind == "video" and K.purple or K.red)
							end
						end
					end
					timer.Simple(0, function() if IsValid(scroll) then scroll:GetVBar():SetScroll(1e6) end end)
				end
				timer.Simple(0.05, function() ZPH.Send("snap_thread", { sid = sid }) end)
			end)
		end

		-- ===== Історії =====
		function root:StoriesList(parent)
			local v = vgui.Create("DPanel", parent)
			v:Dock(FILL)
			v.Paint = UI.Nop
			Header(v, "Stories", nil, { "plus", function() self:OpenAddFriends() end })
			local scroll = UI.Scroll(v)
			scroll:Dock(FILL)
			function v:Fill(d)
				scroll:Clear()
				if #d.list == 0 then
					local l = UI.Label(scroll, "No Stories yet. Post one from the camera!", "ZPH.sm", K.sub, TEXT_ALIGN_CENTER)
					l:Dock(TOP) l:SetTall(S(80))
				end
				for _, g in ipairs(d.list) do
					local row = Btn(scroll, function(s, w, h)
						UI.Ring(S(36), h / 2, S(26), S(3), g.unseen and K.purple or K.line, 0, 360, 36)
						Avatar(S(36), h / 2, S(21), g.avatar, g.name)
						draw.SimpleText(g.mine and "My Story" or g.name, "ZPH.mdb", S(74), S(14), K.text)
						local last = g.items[#g.items]
						local sub = UI.TimeAgo(os.time() - last.created)
						if g.mine then
							local views = 0
							for _, it in ipairs(g.items) do views = views + #(it.viewers or {}) end
							sub = sub .. "  ·  👁 " .. views
						end
						draw.SimpleText(sub, "ZPH.xs", S(74), S(40), K.sub)
					end, function(s)
						local x = s:CursorPos()
						if g.mine and x > s:GetWide() - S(90) then root:StoryViewers(g) return end
						local items = {}
						for _, it in ipairs(g.items) do
							items[#items + 1] = { media = it.media, kind = it.kind, secs = it.secs, caption = it.caption, capY = it.capY, title = g.mine and "My Story" or g.name,
								sub = UI.TimeAgo(os.time() - it.created), avatar = g.avatar, id = it.id, story = true,
								onSeen = function() if not g.mine then ZPH.Send("snap_story_seen", { id = it.id }) end end }
						end
						Viewer(root, items, function() ZPH.Send("snap_stories") end)
					end)
					row:Dock(TOP) row:SetTall(S(72))
				end
			end
			timer.Simple(0.05, function() ZPH.Send("snap_stories") end)
			return v
		end

		function root:StoryViewers(g)
			local total = 0
			local m = UI.Modal(self, "Viewers", S(420))
			local sc = UI.Scroll(m.Body)
			sc:Dock(FILL)
			for _, it in ipairs(g.items) do
				for _, vw in ipairs(it.viewers or {}) do
					total = total + 1
					local r = vgui.Create("DPanel", sc)
					r:Dock(TOP) r:SetTall(S(40))
					r.Paint = function(s, w, h)
						draw.SimpleText(vw.name, "ZPH.md", S(6), h / 2, K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						local tag = (vw.shot and "Screenshot  " or "") .. (vw.times > 1 and self.Me and self.Me.plus and ("Rewatched x" .. vw.times) or "")
						draw.SimpleText(tag, "ZPH.xs", w - S(6), h / 2, vw.shot and K.red or K.purple, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					end
				end
			end
			local del = UI.Button(m.Body, "Delete my Story", function()
				for i, it in ipairs(g.items) do timer.Simple(0.06 * i, function() ZPH.Send("snap_story_delete", { id = it.id }) end) end
				m:Close()
				timer.Simple(0.6, function() ZPH.Send("snap_stories") end)
			end, K.red, "ZPH.md")
			del:Dock(BOTTOM) del:SetTall(S(42))
		end

		-- ===== Додати друзів =====
		function root:OpenAddFriends()
			nav:SetVisible(false)
			self:Overlay(function(o)
				Header(o, "Add Friends", function() self:CloseOverlay() nav:SetVisible(true) end)
				local entry = UI.Entry(o, "Find friends by username")
				entry:Dock(TOP) entry:SetTall(S(42)) entry:DockMargin(S(12), S(8), S(12), S(6))
				local scroll = UI.Scroll(o)
				scroll:Dock(FILL)
				local last
				o.Think = function()
					local q = entry:GetText() or ""
					if q ~= last and (o.NextQ or 0) < RealTime() then
						last = q
						o.NextQ = RealTime() + 0.4
						ZPH.Send("snap_find", { q = q })
					end
				end
				function o:Fill(d)
					scroll:Clear()
					local function Section(t)
						local l = UI.Label(scroll, t, "ZPH.xs", K.sub)
						l:Dock(TOP) l:SetTall(S(28)) l:DockMargin(S(16), S(6), 0, 0)
					end
					local function Row(p, sub)
						local r = vgui.Create("DPanel", scroll)
						r:Dock(TOP) r:SetTall(S(60))
						r.Paint = function(s, w, h)
							Avatar(S(34), h / 2, S(20), p.avatar, p.name)
							draw.SimpleText(p.name, "ZPH.mdb", S(64), S(10), K.text)
							draw.SimpleText(sub or ("@" .. p.handle), "ZPH.xs", S(64), S(34), K.sub)
						end
						local b = Btn(r, function(s, w, h)
							local done = p.friend or p.requested
							draw.RoundedBox(h / 2, 0, 0, w, h, done and K.fill or K.yellow)
							draw.SimpleText(p.friend and "Friends" or (p.requested and "Added" or "+ Add"), "ZPH.cap", w / 2, h / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end, function()
							if p.friend or p.requested then return end
							p.requested = true
							ZPH.Send("snap_add", { sid = p.sid })
						end)
						r.PerformLayout = function(s, w) b:SetPos(w - S(96), S(14)) b:SetSize(S(82), S(32)) end
					end
					if #d.list > 0 then Section("RESULTS") for _, p in ipairs(d.list) do Row(p) end end
					if #d.quick > 0 then
						Section("QUICK ADD")
						for _, p in ipairs(d.quick) do Row(p, "@" .. p.handle .. "  ·  " .. math.floor(p.dist / 52.5) .. " m away") end
					end
					if #d.list == 0 and #d.quick == 0 then
						local l = UI.Label(scroll, "Nobody to add right now", "ZPH.sm", K.sub, TEXT_ALIGN_CENTER)
						l:Dock(TOP) l:SetTall(S(60))
					end
				end
			end)
		end

		-- ===== Профіль =====
		function root:OpenProfile()
			nav:SetVisible(false)
			self:Overlay(function(o)
				Header(o, "", function() self:CloseOverlay() nav:SetVisible(true) end)
				local me = self.Me
				local top = vgui.Create("DPanel", o)
				top:Dock(TOP) top:SetTall(S(220))
				top.Paint = function(s, w, h)
					surface.SetDrawColor(K.yellow) surface.DrawRect(0, 0, w, S(90))
					UI.Circle(w / 2, S(90), S(52), K.bg, 40)
					Avatar(w / 2, S(90), S(48), me.avatar, me.name)
					draw.SimpleText(me.name .. (me.plus and "  ✦" or ""), "ZPH.lg", w / 2, S(150), K.text, TEXT_ALIGN_CENTER)
					local h2 = self.Home
					draw.SimpleText("@" .. me.handle .. "  ·  " .. ZPH.TTNum(me.score) .. " Snap Score  ·  " .. #(h2 and h2.friends or {}) .. " friends", "ZPH.xs", w / 2, S(186), K.sub, TEXT_ALIGN_CENTER)
				end
				local g = UI.Group(o)
				g:DockMargin(S(12), S(8), S(12), 0)
				UI.Row(g, { label = "Change photo", icon = "image", iconCol = K.blue, chevron = true, onClick = function() self:PickAvatar() end })
				UI.Row(g, { label = "Add Friends", icon = "people", iconCol = K.yellow, chevron = true, onClick = function() self:OpenAddFriends() end })
				local ghost = UI.Row(g, { label = "Ghost Mode", sub = "Hide your location on Snap Map", reserve = S(80) })
				local tg = UI.Toggle(ghost, me.ghost, function(on) ZPH.Send("snap_edit", { ghost = on }) end)
				ghost.PerformLayout = function(s, w, h) tg:SetPos(w - tg:GetWide() - S(14), (h - tg:GetTall()) / 2) end
				if ZPH.SnapPlusRow then ZPH.SnapPlusRow(self, g) end
				local h2 = self.Home
				if h2 then
					local used = UI.Label(o, string.format("Storage %.0f MB of %.0f MB", (h2.used or 0) / 1048576, (h2.quota or 1) / 1048576), "ZPH.xs", K.sub)
					used:Dock(TOP) used:SetTall(S(30)) used:DockMargin(S(20), S(8), 0, 0)
				end
			end)
		end

		function root:PickAvatar()
			local files = file.Find((ZPH.PhotoDirectory or "zph/photos") .. "/*.jpg", "DATA") or {}
			table.sort(files, function(a, b) return a > b end)
			local m = UI.Modal(self, "Choose a photo", S(520))
			-- усі фото, гортаються (раніше було видно лише 12)
			local scroll = UI.Scroll(m.Body)
			scroll:Dock(FILL)
			local grid = vgui.Create("DPanel", scroll)
			grid:Dock(TOP)
			grid.PerformLayout = function(s, w)
				local cw = (w - S(12)) / 3
				s:SetTall(math.max(S(80), math.ceil(#files / 3) * (cw + S(6))))
			end
			for i, f in ipairs(files) do
				local path = (ZPH.PhotoDirectory or "zph/photos") .. "/" .. f
				local mat = Material("data/" .. path, "smooth")
				local b = Btn(grid, function(s, w, h) surface.SetMaterial(mat) surface.SetDrawColor(255, 255, 255) ZPH.DrawCover(0, 0, w, h) end, function()
					m:Close()
					M.Upload({ { path = path, from = "DATA", app = "snapav", kind = "image" } }, "Uploading profile photo", function(ids)
						if ids then ZPH.Send("snap_edit", { avatar = ids[1] }) end
					end)
				end)
				b.PerformLayout = function(s)
					local cw = (grid:GetWide() - S(12)) / 3
					s:SetSize(cw, cw)
					s:SetPos(((i - 1) % 3) * (cw + S(6)), math.floor((i - 1) / 3) * (cw + S(6)))
				end
			end
		end

		-- ===== Реєстрація =====
		function root:ShowSetup()
			self:Clear()
			nav:SetVisible(false)
			local v = vgui.Create("DPanel", body)
			v:Dock(FILL)
			self.View = v
			v.Paint = function(s, w, h)
				surface.SetDrawColor(K.yellow) surface.DrawRect(0, 0, w, h)
				local logo = Material("zph/apps/ic_snapchat.png", "smooth")
				if not logo:IsError() then surface.SetMaterial(logo) surface.SetDrawColor(255, 255, 255) surface.DrawTexturedRect(w / 2 - S(50), S(70), S(100), S(100)) end
				draw.SimpleText("Sign Up", "ZPH.lg", w / 2, S(200), K.text, TEXT_ALIGN_CENTER)
				draw.SimpleText("Username", "ZPH.xs", S(28), S(250), K.text)
				draw.SimpleText("Name", "ZPH.xs", S(28), S(330), K.text)
			end
			local handle = UI.Entry(v, "username")
			local name = UI.Entry(v, LocalPlayer():Nick())
			local sug = string.lower((string.gsub(LocalPlayer():Nick(), "[^%w_%.%-]", "")))
			if #sug >= 3 and sug:match("^%a") then handle:SetText(string.sub(sug, 1, 15)) end
			local go = Btn(v, function(s, w, h)
				draw.RoundedBox(h / 2, 0, 0, w, h, K.blue)
				draw.SimpleText("Sign Up & Accept", "ZPH.mdb", w / 2, h / 2, K.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end, function() ZPH.Send("snap_setup", { handle = handle:GetText(), name = name:GetText() ~= "" and name:GetText() or LocalPlayer():Nick() }) end)
			v.PerformLayout = function(s, w)
				handle:SetPos(S(24), S(272)) handle:SetSize(w - S(48), S(44))
				name:SetPos(S(24), S(352)) name:SetSize(w - S(48), S(44))
				go:SetPos(S(40), S(430)) go:SetSize(w - S(80), S(48))
			end
		end

		function root:OnData(action, d)
			if action == "snap_home" then
				if not d.me then self:ShowSetup() return end
				local first = not self.Me
				self.Me, self.Home = d.me, d
				local unread = 0
				for _, f in ipairs(d.friends or {}) do unread = unread + #f.newSnaps + (f.unread > 0 and 1 or 0) end
				self.Unread = unread
				if first then self:SetTab("camera") end
				if IsValid(self.View) and self.View.Fill and self.Tab == "chat" then self.View:Fill(d) end
				return
			end
			if action == "snap_ping" then ZPH.Send("snap_home") if IsValid(self.Over) and self.Over.Sid then ZPH.Send("snap_thread", { sid = self.Over.Sid }) end return end
			if action == "snap_view" and self.SnapWait then self.SnapWait(d) return end
			if action == "snap_thread" and IsValid(self.Over) and self.Over.Fill then self.Over:Fill(d) return end
			if action == "snap_chat_in" and IsValid(self.Over) and self.Over.Sid == d.sid then ZPH.Send("snap_thread", { sid = d.sid }) return end
			if action == "snap_find" and IsValid(self.Over) and self.Over.Fill then self.Over:Fill(d) return end
			if action == "snap_stories" and IsValid(self.View) and self.View.Fill and self.Tab == "stories" then self.View:Fill(d) return end
			if action == "snap_map" and self.Tab == "map" and IsValid(self.View) and self.View.OnMapData then self.View:OnMapData(d) return end
		end

		function root:OnSwipe(dir)
			if IsValid(self.Over) or IsValid(self.Viewer) then return true end
			-- відкриті лінзи: свайп гортає маски, а не вкладки
			if self.Tab == "camera" and IsValid(self.View) and IsValid(self.View.LensBar) then
				self.View.LensBar:Step(dir == "left" and 1 or -1)
				return true
			end
			local order = { "map", "chat", "camera", "stories" }
			local idx
			for i, t in ipairs(order) do if t == self.Tab then idx = i end end
			if not idx then return end
			local ni = idx + (dir == "left" and 1 or -1)
			if order[ni] then self:SetTab(order[ni]) return true end
		end

		function root:OnClose()
			self:Clear()
			if M.super then M.SetSuper(false) end
		end

		timer.Simple(0.05, function() if IsValid(root) then ZPH.Send("snap_home") end end)
	end,
})

