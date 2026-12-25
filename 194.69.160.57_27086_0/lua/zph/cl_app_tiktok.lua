-- oink.industries
-- lua source: lua/zph/cl_app_tiktok.lua
-- TikTok: стрічка For You / Following / Friends, коментарі, поширення, профіль, Inbox, пошук.
-- Створення відео (камера, редактор, публікація) - у cl_tt_create.lua.
local UI = ZPH.UI
local S = ZPH.S
local TT = ZPH.TT
local M = ZPH.Media

local K = {
	bg = Color(0, 0, 0), text = Color(255, 255, 255), sub = Color(161, 161, 170), dim = Color(255, 255, 255, 150),
	red = Color(254, 44, 85), cyan = Color(37, 244, 238), sheet = Color(28, 28, 30), line = Color(48, 48, 52),
	fill = Color(46, 46, 50), shade = Color(0, 0, 0, 110), yellow = Color(255, 214, 10),
}
ZPH.TTColors = K

local cv_notify = CreateClientConVar("zph_tt_notify", "1", true, false, "TikTok banners for likes, comments, follows")

-- ===== Малювання =====
local function Heart(cx, cy, s, col)
	draw.NoTexture()
	local r = s * 0.27
	UI.Circle(cx - r * 0.95, cy - r * 0.35, r, col, 20)
	UI.Circle(cx + r * 0.95, cy - r * 0.35, r, col, 20)
	surface.SetDrawColor(col)
	UI.PolyAny({ { x = cx - s * 0.5, y = cy - r * 0.15 }, { x = cx + s * 0.5, y = cy - r * 0.15 }, { x = cx, y = cy + s * 0.48 } })
end
ZPH.TTHeart = Heart

local function Avatar(cx, cy, r, mediaId, name)
	local mat = M.Mat(mediaId)
	if mat and not mat:IsError() then
		UI.TexCircle(cx, cy, r, mat, 32)
	else
		UI.Avatar(cx, cy, r, name or "?")
	end
end
ZPH.TTAvatar = Avatar

local function Shadowed(text, font, x, y, col, ax, ay)
	draw.SimpleText(text, font, x + 1, y + 1, Color(0, 0, 0, 160), ax, ay)
	draw.SimpleText(text, font, x, y, col, ax, ay)
end

local function Btn(parent, paint, click)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = paint
	b.DoClick = function(s) UI.Click() click(s) end
	return b
end

local function Thumb(x, y, w, h, id)
	local mat = M.Mat(id)
	if mat and not mat:IsError() then
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255)
		ZPH.DrawCover(x, y, w, h)
	else
		surface.SetDrawColor(30, 30, 34)
		surface.DrawRect(x, y, w, h)
	end
end

ZPH.Handlers = ZPH.Handlers or {}
ZPH.Handlers.tt_notify = function(d)
	if not cv_notify:GetBool() then return end
	ZPH.Notify(d.text or "TikTok", d.sub or "", "info")
end

-- ===== Аркуш знизу (коментарі, поширення) =====
local function Sheet(root, title, hFrac)
	local ov = vgui.Create("DPanel", root)
	ov:SetSize(root:GetWide(), root:GetTall())
	ov:SetZPos(800)
	ov.ZPH_NoSwipe = true
	ov.ZPH_Modal = true
	ov.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0, 90) surface.DrawRect(0, 0, w, h) end
	local close = Btn(ov, UI.Nop, function() ov:Remove() end)
	local h = math.floor(root:GetTall() * (hFrac or 0.7))
	close:SetSize(ov:GetWide(), ov:GetTall() - h)
	local card = vgui.Create("DPanel", ov)
	card:SetSize(ov:GetWide(), h)
	card:SetPos(0, ov:GetTall())
	card:MoveTo(0, ov:GetTall() - h, 0.25, 0, 0.3)
	card.Title = title
	card.Paint = function(s, w, hh)
		draw.RoundedBoxEx(S(14), 0, 0, w, hh, K.sheet, true, true, false, false)
		draw.SimpleText(s.Title or "", "ZPH.head", w / 2, S(24), K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local x = Btn(card, function(s, w, hh) UI.Icon("close", w / 2, hh / 2, S(18), K.text, S(2)) end, function() ov:Remove() end)
	x:SetSize(S(40), S(40))
	x:SetPos(card:GetWide() - S(48), S(4))
	card:DockPadding(0, S(48), 0, 0)
	ov.Card = card
	return ov, card
end

-- ===== Коментарі =====
local function OpenComments(root, post)
	local ov, card = Sheet(root, ZPH.TTNum(post.comments) .. " comments", 0.72)
	root.CommentsSheet = ov
	local replyTo
	local bottom = vgui.Create("DPanel", card)
	bottom:Dock(BOTTOM)
	bottom:SetTall(S(64))
	bottom.Paint = function(s, w, h)
		surface.SetDrawColor(K.line) surface.DrawRect(0, 0, w, 1)
		if replyTo then draw.SimpleText("Replying to @" .. replyTo.handle .. "  ·  tap ✕ to cancel", "ZPH.cap", S(16), S(2), K.sub) end
	end
	local entry = UI.Entry(bottom, "Add comment...")
	entry:SetPos(S(12), S(14))
	local send = Btn(bottom, function(s, w, h) UI.Circle(w / 2, h / 2, w / 2, K.red, 24) UI.Icon("send", w / 2, h / 2, S(18), color_white, S(2)) end, function()
		local t = string.Trim(entry:GetText() or "")
		if t == "" then return end
		ZPH.Send("tt_comment", { id = post.id, text = t, parent = replyTo and replyTo.id or 0 })
		entry:SetText("")
		replyTo = nil
		entry.Placeholder = "Add comment..."
	end)
	bottom.PerformLayout = function(s, w, h)
		entry:SetSize(w - S(80), S(40))
		send:SetSize(S(40), S(40))
		send:SetPos(w - S(56), S(14))
	end

	local scroll = UI.Scroll(card)
	scroll:Dock(FILL)

	local function Fill(d)
		if not IsValid(scroll) then return end
		card.Title = ZPH.TTNum(#d.list) .. " comments"
		scroll:Clear()
		-- корені, під ними відповіді
		local kids = {}
		for _, c in ipairs(d.list) do
			if c.parent > 0 then kids[c.parent] = kids[c.parent] or {} table.insert(kids[c.parent], c) end
		end
		local function Row(c, indent)
			local lines = UI.Wrap(c.text, "ZPH.sm", scroll:GetWide() - S(120) - indent)
			local h = S(52) + #lines * S(20)
			local r = vgui.Create("DPanel", scroll)
			r:Dock(TOP)
			r:SetTall(h)
			r.Paint = function(s, w, hh)
				Avatar(S(16) + indent + S(18), S(26), indent > 0 and S(13) or S(18), c.avatar, c.handle)
				local x = S(16) + indent + S(46)
				local who = (c.name ~= "" and c.name or c.handle)
				draw.SimpleText(who .. (c.byAuthor and "  · Creator" or "") .. (c.pinned and "  · Pinned" or ""), "ZPH.xs", x, S(8), K.sub)
				for i, ln in ipairs(lines) do draw.SimpleText(ln, "ZPH.sm", x, S(26) + (i - 1) * S(20), K.text) end
				draw.SimpleText(UI.TimeAgo(os.time() - c.created) .. "      Reply", "ZPH.xs", x, h - S(22), K.sub)
				Heart(w - S(30), S(30), S(18), c.liked and K.red or K.sub)
				draw.SimpleText(c.likes > 0 and ZPH.TTNum(c.likes) or "", "ZPH.cap", w - S(30), S(48), K.sub, TEXT_ALIGN_CENTER)
			end
			local like = Btn(r, UI.Nop, function() ZPH.Send("tt_clike", { cid = c.id, on = not c.liked }) end)
			like:SetSize(S(50), S(60))
			local reply = Btn(r, UI.Nop, function()
				replyTo = c
				entry.Placeholder = "Reply to @" .. c.handle
			end)
			local more = Btn(r, UI.Nop, function()
				local acts = {}
				if d.author then acts[#acts + 1] = { c.pinned and "Unpin" or "Pin comment", function() ZPH.Send("tt_pin", { cid = c.id }) end } end
				if c.mine or d.author or d.admin then acts[#acts + 1] = { "Delete", function() ZPH.Send("tt_cdel", { cid = c.id }) end, true } end
				if #acts == 0 then return end
				local m = UI.Modal(card, "Comment", S(80) + #acts * S(56))
				for _, a in ipairs(acts) do
					local b = UI.Button(m.Body, a[1], function() a[2]() if IsValid(m) then m:Close() end end, a[3] and K.red or K.fill, "ZPH.md")
					b:Dock(TOP) b:SetTall(S(48)) b:DockMargin(0, 0, 0, S(8))
				end
			end)
			r.PerformLayout = function(s, w, hh)
				like:SetPos(w - S(56), 0)
				reply:SetPos(S(16) + indent + S(46), hh - S(30)) reply:SetSize(S(120), S(28))
				more:SetPos(S(16) + indent + S(46), 0) more:SetSize(w - S(130) - indent, hh - S(32))
			end
		end
		for _, c in ipairs(d.list) do
			if c.parent == 0 then
				Row(c, 0)
				for _, k in ipairs(kids[c.id] or {}) do Row(k, S(36)) end
			end
		end
		if #d.list == 0 then
			local l = UI.Label(scroll, "No comments yet. Be the first!", "ZPH.sm", K.sub, TEXT_ALIGN_CENTER)
			l:Dock(TOP) l:SetTall(S(80))
		end
	end
	ov.Fill = Fill
	timer.Simple(0.05, function() ZPH.Send("tt_comments", { id = post.id }) end)
	return ov
end

-- ===== Поширення =====
local function OpenShare(root, post, feed)
	local me = root.Me and root.Me.user
	local ov, card = Sheet(root, "Send to", 0.62)
	local via = "sms"
	local seg = UI.Segment(card, { "Messages", "Telegram" }, 1, function(i) via = i == 1 and "sms" or "tg" end)
	seg:Dock(TOP) seg:SetTall(S(36)) seg:DockMargin(S(16), 0, S(16), S(10))
	local people = vgui.Create("DHorizontalScroller", card)
	people:Dock(TOP)
	people:SetTall(S(96))
	people:DockMargin(S(12), 0, S(12), S(8))
	people:SetOverlap(-S(8))
	local link = "tiktok.com/@" .. post.handle .. "/video/" .. post.id
	for _, p in ipairs(player.GetAll()) do
		if p ~= LocalPlayer() then
			local b = Btn(people, function(s, w, h)
				UI.Avatar(w / 2, S(30), S(28), p:Nick())
				draw.SimpleText(UI.Trunc(p:Nick(), "ZPH.cap", w), "ZPH.cap", w / 2, S(70), K.text, TEXT_ALIGN_CENTER)
				if s.Sent then draw.SimpleText("Sent", "ZPH.cap", w / 2, S(86), K.cyan, TEXT_ALIGN_CENTER) end
			end, function(s)
				if s.Sent then return end
				s.Sent = true
				local text = "TikTok @" .. post.handle .. (post.caption ~= "" and (": " .. post.caption) or "") .. "  " .. link
				if via == "sms" then ZPH.Send("msg_send", { peer = ZPH.SID(p), text = text })
				else ZPH.Send("tg_send", { peer = ZPH.SID(p), text = text }) end
				ZPH.Send("tt_share", { id = post.id })
				post.shares = post.shares + 1
			end)
			b:SetSize(S(72), S(96))
			people:AddPanel(b)
		end
	end
	if #player.GetAll() <= 1 then
		local l = UI.Label(card, "Nobody else is online", "ZPH.sm", K.sub, TEXT_ALIGN_CENTER)
		l:Dock(TOP) l:SetTall(S(30))
	end

	local acts = vgui.Create("DPanel", card)
	acts:Dock(TOP)
	acts:SetTall(S(100))
	acts:DockMargin(S(12), S(6), S(12), 0)
	acts.Paint = function(s, w, h) surface.SetDrawColor(K.line) surface.DrawRect(0, 0, w, 1) end
	local list = {}
	if post.allowDuet and not post.duet then
		list[#list + 1] = { "Duet", "people", function() ov:Remove() if ZPH.TTCreate then ZPH.TTCreate(root, { duet = post }) end end }
	end
	list[#list + 1] = { "Use sound", "note", function() ov:Remove() if ZPH.TTCreate then ZPH.TTCreate(root, { sound = post }) end end }
	if post.mine then
		list[#list + 1] = { post.allowDuet and "Duets off" or "Duets on", "people", function()
			post.allowDuet = not post.allowDuet
			ZPH.Send("tt_duet_toggle", { id = post.id, on = post.allowDuet })
			ov:Remove()
		end }
	end
	if post.mine or (root.Me and root.Me.admin) then
		list[#list + 1] = { "Delete", "trash", function()
			ov:Remove()
			local m = UI.Modal(root, "Delete this video?", S(140))
			local b = UI.Button(m.Body, "Delete", function() ZPH.Send("tt_delete", { id = post.id }) if IsValid(m) then m:Close() end end, K.red, "ZPH.md")
			b:Dock(TOP) b:SetTall(S(48))
		end, true }
	end
	for i, a in ipairs(list) do
		local b = Btn(acts, function(s, w, h)
			UI.Circle(w / 2, S(34), S(26), a[4] and Color(80, 30, 36) or K.fill, 28)
			UI.Icon(a[2], w / 2, S(34), S(22), a[4] and K.red or K.text, S(2))
			draw.SimpleText(a[1], "ZPH.cap", w / 2, S(74), K.text, TEXT_ALIGN_CENTER)
		end, a[3])
		b:SetSize(S(76), S(96))
		b:SetPos((i - 1) * S(80), S(4))
	end
end

-- ===== Стрічка =====
-- opts: tab ("foryou"/"following"/"friends") або ids (відео профілю/звуку), start, top (верхня панель)
local function FeedView(root, parent, opts)
	local fv = vgui.Create("DPanel", parent)
	fv:Dock(FILL)
	fv.Posts = {}
	fv.Index = opts.start or 1
	fv.DragY, fv.Anim = 0, 0
	fv.ZPH_NoSwipe = opts.ids == nil
	fv.Tab = opts.tab

	local function Cur() return fv.Posts[fv.Index] end

	fv.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0)
		surface.DrawRect(0, 0, w, h)
		local off = s.DragY + s.Anim
		local prev, nxt = s.Posts[s.Index - 1], s.Posts[s.Index + 1]
		if off > 0 and prev then Thumb(0, off - h, w, h, prev.thumb) end
		if off < 0 and nxt then Thumb(0, off + h, w, h, nxt.thumb) end
		if #s.Posts == 0 then
			local msg = s.Loading and "Loading..." or (s.Tab == "following" and "Follow creators to see their videos here"
				or s.Tab == "friends" and "Follow each other to become friends" or "No videos yet. Tap + to post the first one!")
			draw.SimpleText(msg, "ZPH.sm", w / 2, h / 2, K.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	-- сторінка поста: плеєр + кнопки
	function fv:BuildPage()
		if IsValid(self.Page) then self.Page:Remove() end
		local post = Cur()
		if not post then return end
		local page = vgui.Create("DPanel", self)
		page:SetSize(self:GetWide(), self:GetTall())
		page.Paint = UI.Nop
		self.Page = page
		local pl = ZPH.TTPlayer(page)
		pl:SetSize(page:GetWide(), page:GetTall())
		pl.Thumb = M.Mat(post.thumb)
		page.Player = pl
		self.WatchStart, self.ViewSent = nil, false
		-- скачати й запустити
		local token = {}
		page.Token = token
		ZPH.TTFetch(post, function(ok)
			if not IsValid(pl) or page.Token ~= token then return end
			if not ok then pl.Failed = true return end
			pl:Load({ rc = post.recipe, duet = post.duet and { rc = post.duet.recipe } or nil,
				sound = post.recipe.muted and post.sound and post.sound.recipe and { rc = post.sound.recipe } or nil })
			fv.WatchStart = RealTime()
		end)
		-- наступне відео качаємо заздалегідь
		local nxt = self.Posts[self.Index + 1]
		if nxt then ZPH.TTFetch(nxt) M.Mat(nxt.thumb) end

		pl.PaintOver2 = function(s, w, h)
			if s.State ~= "playing" then
				local p = ZPH.TTProgress(post)
				local txt = s.Failed and "Video unavailable" or (p < 1 and ("Downloading " .. math.floor(p * 100) .. "%") or "Loading...")
				draw.RoundedBox(S(10), w / 2 - S(90), h / 2 - S(20), S(180), S(40), K.shade)
				draw.SimpleText(txt, "ZPH.sm", w / 2, h / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if M.super then draw.SimpleText("Super mode: you're first in line", "ZPH.cap", w / 2, h / 2 + S(32), K.yellow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
			elseif not s.Playing then
				UI.Circle(w / 2, h / 2, S(34), Color(0, 0, 0, 90), 30)
				UI.Icon("play", w / 2 + S(3), h / 2, S(34), Color(255, 255, 255, 220), S(3))
			end
			-- тінь знизу під текстом
			UI.GradV(0, h - S(260), w, S(260), Color(0, 0, 0, 0), Color(0, 0, 0, 150), 16)
			-- автор, підпис, звук
			local bx, by = S(14), h - S(150)
			Shadowed("@" .. post.handle, "ZPH.mdb", bx, by, K.text)
			local lines = UI.Wrap(post.caption or "", "ZPH.sm", w - S(100))
			for i = 1, math.min(3, #lines) do Shadowed(lines[i], "ZPH.sm", bx, by + S(26) + (i - 1) * S(20), K.text) end
			local stext = (post.duet and ("Duet with @" .. post.duet.handle .. "  ·  ") or "") .. "♫ " .. (post.sound and post.sound.title or "")
			surface.SetFont("ZPH.xs")
			local sw = surface.GetTextSize(stext)
			local maxw = w - S(110)
			local mx = sw > maxw and -((RealTime() * S(30)) % (sw + S(40))) or 0
			draw.SimpleText(stext, "ZPH.xs", bx + mx, by + S(96), K.text)
			if sw > maxw then draw.SimpleText(stext, "ZPH.xs", bx + mx + sw + S(40), by + S(96), K.text) end
			-- подарунок летить угору
			local fx = ZPH.TTGiftFx
			if fx and fx.id == post.id then
				local t = RealTime() - fx.t0
				if t < 2.2 then
					local mat = Material("zph/tg/e/" .. fx.e .. ".png", "smooth")
					local sz = S(110) * math.min(1, t * 4)
					surface.SetMaterial(mat) surface.SetDrawColor(255, 255, 255, 255 * math.Clamp(2.2 - t, 0, 1))
					surface.DrawTexturedRect(w / 2 - sz / 2, h * 0.55 - t * S(120) - sz / 2, sz, sz)
				end
			end
			-- смужка прогресу
			if s.Total > 0 then
				surface.SetDrawColor(255, 255, 255, 40) surface.DrawRect(0, h - S(2), w, S(2))
				surface.SetDrawColor(255, 255, 255, 200) surface.DrawRect(0, h - S(2), w * math.Clamp(s.Cur / s.Total, 0, 1), S(2))
			end
		end
		pl.OnTick = function(s, cur)
			if not fv.ViewSent and fv.WatchStart and RealTime() - fv.WatchStart >= TT.ViewSeconds then
				fv.ViewSent = true
				ZPH.Send("tt_view", { id = post.id, secs = RealTime() - fv.WatchStart })
			end
		end

		-- тап по відео: пауза
		local tap = Btn(page, UI.Nop, function()
			if pl.State ~= "playing" then return end
			pl:SetPlaying(not pl.Playing)
		end)
		tap:SetSize(page:GetWide() - S(80), page:GetTall() - S(170))
		tap:SetPos(0, S(110))

		-- права колонка
		local rail = vgui.Create("DPanel", page)
		rail:SetSize(S(64), S(456))
		rail:SetPos(page:GetWide() - S(68), page:GetTall() - S(476))
		rail.Paint = UI.Nop
		local function RailBtn(y, h, paint, click)
			local b = Btn(rail, paint, click)
			b:SetPos(0, y) b:SetSize(S(64), h)
			return b
		end
		RailBtn(0, S(74), function(s, w, h)
			UI.Circle(w / 2, S(28), S(25), color_white, 30)
			Avatar(w / 2, S(28), S(23), post.avatar, post.handle)
			if not post.mine and not post.following then
				UI.Circle(w / 2, S(54), S(10), K.red, 20)
				UI.Icon("plus", w / 2, S(54), S(12), color_white, S(2))
			end
		end, function()
			if post.mine or post.following then
				root:OpenProfile(post.sid)
			else
				post.following = true
				ZPH.Send("tt_follow", { sid = post.sid, on = true })
			end
		end)
		RailBtn(S(80), S(70), function(s, w, h)
			Heart(w / 2, S(24), S(34), post.liked and K.red or color_white)
			Shadowed(ZPH.TTNum(post.likes), "ZPH.cap", w / 2, S(52), K.text, TEXT_ALIGN_CENTER)
		end, function()
			post.liked = not post.liked
			post.likes = math.max(0, post.likes + (post.liked and 1 or -1))
			ZPH.Send("tt_like", { id = post.id, on = post.liked })
		end)
		RailBtn(S(152), S(70), function(s, w, h)
			UI.Icon("chat", w / 2, S(24), S(32), color_white, S(2.5))
			Shadowed(ZPH.TTNum(post.comments), "ZPH.cap", w / 2, S(52), K.text, TEXT_ALIGN_CENTER)
		end, function() OpenComments(root, post) end)
		RailBtn(S(224), S(70), function(s, w, h)
			UI.Icon("forward", w / 2, S(24), S(30), color_white, S(2.5))
			Shadowed(ZPH.TTNum(post.shares), "ZPH.cap", w / 2, S(52), K.text, TEXT_ALIGN_CENTER)
		end, function() OpenShare(root, post, fv) end)
		-- подарунки (cl_tt_money)
		RailBtn(S(296), S(70), function(s, w, h)
			UI.Icon("gift", w / 2, S(24), S(30), color_white, S(2.5))
			Shadowed("Gift", "ZPH.cap", w / 2, S(52), K.text, TEXT_ALIGN_CENTER)
		end, function() if ZPH.TTOpenGifts then ZPH.TTOpenGifts(root, post) end end)
		-- диск звуку: сторінка звуку
		RailBtn(S(376), S(64), function(s, w, h)
			local a = (RealTime() * 60) % 360
			UI.Circle(w / 2, h / 2, S(22), Color(30, 30, 30), 28)
			UI.Ring(w / 2, h / 2, S(14), S(5), Color(60, 60, 60), a, a + 300, 24)
			Avatar(w / 2, h / 2, S(9), post.avatar, post.handle)
		end, function() root:OpenSound(post) end)

		-- автор - профіль
		local who = Btn(page, UI.Nop, function() root:OpenProfile(post.sid) end)
		who:SetPos(S(10), page:GetTall() - S(154))
		who:SetSize(S(200), S(28))
		page:SetPos(0, 0)
	end

	function fv:Go(dir)
		local ni = self.Index + dir
		if ni < 1 or ni > #self.Posts then
			self.Anim = 0
			if dir > 0 then self:More() end
			return
		end
		self.Index = ni
		self.Anim = (dir > 0 and self:GetTall() or -self:GetTall()) + self.DragY
		self.DragY = 0
		self:BuildPage()
		if ni >= #self.Posts - 2 then self:More() end
	end

	fv.OnZPHVDrag = function(s, dy, done, dt)
		if not done then
			s.DragY = dy
			if (dy > 0 and s.Index == 1) or (dy < 0 and s.Index == #s.Posts) then s.DragY = dy * 0.3 end
			return
		end
		local flick = dt and dt < 0.25 and math.abs(dy) > S(30)
		if dy < -s:GetTall() * 0.18 or (flick and dy < 0) then
			s:Go(1)
		elseif dy > s:GetTall() * 0.18 or (flick and dy > 0) then
			s:Go(-1)
		else
			s.Anim = s.DragY
			s.DragY = 0
		end
	end
	fv.OnZPHWheel = function(s, dir)
		s:Go(dir < 0 and 1 or -1)
		return true
	end
	fv.Think = function(s)
		if s.Anim ~= 0 then
			s.Anim = Lerp(math.min(1, FrameTime() * 14), s.Anim, 0)
			if math.abs(s.Anim) < 1 then s.Anim = 0 end
		end
		if IsValid(s.Page) then s.Page:SetPos(0, s.DragY + s.Anim) end
	end
	fv.PerformLayout = function(s, w, h)
		if IsValid(s.Page) and (s.Page:GetWide() ~= w or s.Page:GetTall() ~= h) then s:BuildPage() end
	end

	function fv:More()
		if self.Ids or self.Loading or self.NoMore then return end
		self.Loading = true
		local skip = {}
		for _, p in ipairs(self.Posts) do skip[#skip + 1] = p.id end
		ZPH.Send("tt_feed", { tab = self.Tab, skip = skip, append = #self.Posts > 0 })
	end

	function fv:SetPosts(list, append)
		self.Loading = false
		if append then
			if #list == 0 then self.NoMore = true end
			for _, p in ipairs(list) do self.Posts[#self.Posts + 1] = p end
			if not IsValid(self.Page) then self:BuildPage() end
		else
			self.Posts = list
			self.Index = math.Clamp(self.Index, 1, math.max(1, #list))
			self:BuildPage()
		end
	end

	-- оновлення лічильників, видалення
	function fv:OnData(action, d)
		if action == "tt_feed" and d.tab == self.Tab and not self.Ids then self:SetPosts(d.list, d.append) end
		if action == "tt_single" and self.Ids and d.post then
			for i, id in ipairs(self.Ids) do
				if id == d.post.id then
					self.Posts[i] = d.post
					if i == self.Index then self:BuildPage() end
				end
			end
		end
		if action == "tt_counts" then
			for _, p in ipairs(self.Posts) do
				if p.id == d.id then
					if d.likes then p.likes = d.likes end
					if d.comments then p.comments = d.comments end
				end
			end
		end
		if action == "tt_deleted" then
			for i, p in ipairs(self.Posts) do
				if p.id == d.id then
					table.remove(self.Posts, i)
					if self.Ids then table.remove(self.Ids, i) end
					self.Index = math.Clamp(self.Index, 1, math.max(1, #self.Posts))
					self:BuildPage()
					break
				end
			end
		end
	end

	function fv:SetActive(on)
		self.Active = on
		if IsValid(self.Page) and IsValid(self.Page.Player) then self.Page.Player:SetPlaying(on) end
	end

	if opts.ids then
		-- відео профілю або звуку: підвантажуємо по одному
		fv.Ids = opts.ids
		for i, id in ipairs(opts.ids) do fv.Posts[i] = { id = id, thumb = opts.thumbs and opts.thumbs[i] or 0, recipe = { segs = {} }, handle = "", caption = "",
			likes = 0, comments = 0, shares = 0, placeholder = true } end
		local loaded = {}
		local function Want(i)
			local p = fv.Posts[i]
			if p and p.placeholder and not loaded[i] then loaded[i] = true ZPH.Send("tt_open", { id = p.id }) end
		end
		local oldGo = fv.Go
		fv.Go = function(s, dir) oldGo(s, dir) Want(s.Index) timer.Simple(0.05, function() Want(s.Index + 1) end) end
		local oldBuild = fv.BuildPage
		fv.BuildPage = function(s)
			if Cur() and Cur().placeholder then
				if IsValid(s.Page) then s.Page:Remove() end
				Want(s.Index)
				return
			end
			oldBuild(s)
		end
		timer.Simple(0.05, function() Want(fv.Index) end)
	else
		timer.Simple(0.05, function() if IsValid(fv) then fv:More() end end)
	end
	return fv
end

-- ===== Профіль =====
local function ProfileView(root, parent, sid)
	local pv = vgui.Create("DPanel", parent)
	pv:Dock(FILL)
	pv.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
	pv.Sid = sid
	local scroll = UI.Scroll(pv)
	scroll:Dock(FILL)
	pv.Tab = "videos"

	function pv:Fill(d)
		self.Data = d
		scroll:Clear()
		local u = d.user
		local head = vgui.Create("DPanel", scroll)
		head:Dock(TOP)
		head:SetTall(S(340) + (u.bio ~= "" and S(24) or 0) + (d.mine and S(46) or 0))
		head.Paint = function(s, w, h)
			draw.SimpleText(u.name ~= "" and u.name or u.handle, "ZPH.head", w / 2, S(18), K.text, TEXT_ALIGN_CENTER)
			Avatar(w / 2, S(96), S(46), u.avatar, u.handle)
			draw.SimpleText("@" .. u.handle, "ZPH.mdb", w / 2, S(160), K.text, TEXT_ALIGN_CENTER)
			local cols = { { d.following, "Following" }, { d.followers, "Followers" }, { d.likes, "Likes" } }
			for i, c in ipairs(cols) do
				local x = w / 2 + (i - 2) * S(100)
				draw.SimpleText(ZPH.TTNum(c[1]), "ZPH.lg", x, S(196), K.text, TEXT_ALIGN_CENTER)
				draw.SimpleText(c[2], "ZPH.xs", x, S(226), K.sub, TEXT_ALIGN_CENTER)
			end
			if u.bio ~= "" then draw.SimpleText(UI.Trunc(u.bio, "ZPH.sm", w - S(40)), "ZPH.sm", w / 2, S(306), K.text, TEXT_ALIGN_CENTER) end
			if d.mine then
				local y = h - S(36)
				local used, quota = d.used or 0, d.quota or 1
				draw.SimpleText(string.format("Storage  %.0f MB of %.0f MB", used / 1048576, quota / 1048576), "ZPH.cap", S(20), y - S(16), K.sub)
				draw.RoundedBox(S(3), S(20), y, w - S(40), S(6), K.fill)
				draw.RoundedBox(S(3), S(20), y, math.max(S(6), (w - S(40)) * math.Clamp(used / quota, 0, 1)), S(6), used / quota > 0.9 and K.red or K.cyan)
			end
		end
		local function HeadBtn(x, w, label, col, fn)
			local b = Btn(head, function(s, ww, hh)
				draw.RoundedBox(S(6), 0, 0, ww, hh, col)
				draw.SimpleText(label, "ZPH.mdb", ww / 2, hh / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end, fn)
			b:SetSize(w, S(44))
			b.X0 = x
			return b
		end
		local btns = {}
		if d.mine then
			btns[1] = HeadBtn(0, S(150), "Edit profile", K.fill, function() root:EditProfile() end)
			btns[2] = HeadBtn(0, S(150), "Inbox", K.fill, function() root:SetTab("inbox") end)
		else
			btns[1] = HeadBtn(0, S(150), d.isFollowing and "Following" or (d.followsMe and "Follow back" or "Follow"),
				d.isFollowing and K.fill or K.red, function()
					d.isFollowing = not d.isFollowing
					ZPH.Send("tt_follow", { sid = u.sid, on = d.isFollowing })
					timer.Simple(0.2, function() if IsValid(pv) then ZPH.Send("tt_user", { sid = u.sid }) end end)
				end)
		end
		head.PerformLayout = function(s, w)
			local total = #btns * S(150) + (#btns - 1) * S(8)
			for i, b in ipairs(btns) do b:SetPos((w - total) / 2 + (i - 1) * S(158), S(250)) end
		end

		-- вкладки
		local tabs = vgui.Create("DPanel", scroll)
		tabs:Dock(TOP)
		tabs:SetTall(S(44))
		local tabList = d.mine and { "videos", "drafts" } or { "videos" }
		tabs.Paint = function(s, w, h)
			surface.SetDrawColor(K.line) surface.DrawRect(0, h - 1, w, 1)
			local cw = w / #tabList
			for i, t in ipairs(tabList) do
				local on = pv.Tab == t
				draw.SimpleText(t == "videos" and "Videos" or "Drafts", "ZPH.mdb", (i - 0.5) * cw, h / 2, on and K.text or K.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if on then surface.SetDrawColor(K.text) surface.DrawRect((i - 0.5) * cw - S(30), h - S(2), S(60), S(2)) end
			end
		end
		for i, t in ipairs(tabList) do
			local b = Btn(tabs, UI.Nop, function() pv.Tab = t pv:Fill(d) end)
			b.PerformLayout = function(s) local cw = tabs:GetWide() / #tabList s:SetPos((i - 1) * cw, 0) s:SetSize(cw, tabs:GetTall()) end
		end

		-- сітка
		local items = {}
		if pv.Tab == "drafts" then
			for i, dr in ipairs(ZPH.Store.Load("tt_drafts", {})) do items[#items + 1] = { draft = dr, index = i } end
		else
			for _, p in ipairs(d.posts) do items[#items + 1] = p end
		end
		local grid = vgui.Create("DPanel", scroll)
		grid:Dock(TOP)
		local cols = 3
		grid.PerformLayout = function(s, w)
			local cw = (w - S(4)) / cols
			local ch = cw * 16 / 9
			s:SetTall(math.max(S(120), math.ceil(#items / cols) * (ch + S(2))))
			for i, c in ipairs(s:GetChildren()) do
				local k = i - 1
				c:SetPos((k % cols) * (cw + S(2)), math.floor(k / cols) * (ch + S(2)))
				c:SetSize(cw, ch)
			end
		end
		grid.Paint = function(s, w, h)
			if #items == 0 then
				draw.SimpleText(pv.Tab == "drafts" and "No drafts" or (d.mine and "Post your first video" or "No videos yet"), "ZPH.sm", w / 2, S(50), K.sub, TEXT_ALIGN_CENTER)
			end
		end
		local ids, thumbs = {}, {}
		for _, it in ipairs(items) do if it.id then ids[#ids + 1] = it.id thumbs[#thumbs + 1] = it.thumb end end
		for i, it in ipairs(items) do
			local b = Btn(grid, function(s, w, h)
				if it.draft then
					local th = it.draft.thumbName and Material("data/" .. ZPH.CamEngine.ThumbDir .. "/" .. it.draft.thumbName .. ".jpg", "smooth")
					if th and not th:IsError() then surface.SetMaterial(th) surface.SetDrawColor(255, 255, 255) ZPH.DrawCover(0, 0, w, h)
					else surface.SetDrawColor(30, 30, 34) surface.DrawRect(0, 0, w, h) end
					draw.SimpleText("Draft", "ZPH.cap", S(6), h - S(20), K.text)
				else
					Thumb(0, 0, w, h, it.thumb)
					UI.Icon("play", S(14), h - S(14), S(12), K.text, S(2))
					Shadowed(ZPH.TTNum(it.views), "ZPH.cap", S(24), h - S(22), K.text)
				end
			end, function()
				if it.draft then
					if ZPH.TTCreate then ZPH.TTCreate(root, { draft = it.draft, draftIndex = it.index }) end
				else
					local idx = 1
					for k, id in ipairs(ids) do if id == it.id then idx = k end end
					root:OpenFeed({ ids = table.Copy(ids), thumbs = thumbs, start = idx })
				end
			end)
		end
		grid:InvalidateLayout(true)
	end

	pv.OnData = function(s, action, d)
		if action == "tt_user" and (d.user.sid == s.Sid or (s.Sid == nil and d.mine)) then
			s.Sid = d.user.sid
			s:Fill(d)
		end
	end
	timer.Simple(0.05, function() if IsValid(pv) then ZPH.Send("tt_user", { sid = sid or ZPH.SID(LocalPlayer()) }) end end)
	return pv
end

-- ===== Inbox =====
local INBOX_TEXT = {
	like = "liked your video.", comment = "commented: ", reply = "replied: ", follow = "started following you.", duet = "made a duet with your video.",
	gift = "sent a gift: ", fund = "Creator Fund paid you ",
}
local function InboxView(root, parent)
	local iv = vgui.Create("DPanel", parent)
	iv:Dock(FILL)
	iv.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
	local head = vgui.Create("DPanel", iv)
	head:Dock(TOP) head:SetTall(S(50))
	head.Paint = function(s, w, h) draw.SimpleText("Activity", "ZPH.head", w / 2, h / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	local scroll = UI.Scroll(iv)
	scroll:Dock(FILL)
	iv.OnData = function(s, action, d)
		if action ~= "tt_inbox" then return end
		scroll:Clear()
		for _, n in ipairs(d.list) do
			local r = Btn(scroll, function(sp, w, h)
				Avatar(S(36), h / 2, S(22), n.avatar, n.handle)
				draw.SimpleText(n.kind == "fund" and "TikTok" or n.handle, "ZPH.mdb", S(68), S(12), K.text)
				local line = (INBOX_TEXT[n.kind] or "") .. (n.text or "")
				draw.SimpleText(UI.Trunc(line, "ZPH.xs", w - S(150)) .. "  " .. UI.TimeAgo(os.time() - n.created), "ZPH.xs", S(68), S(36), K.sub)
				if n.post > 0 then Thumb(w - S(58), S(8), S(42), h - S(16), n.thumb) end
				if n.kind == "follow" and not n.following then
					draw.RoundedBox(S(4), w - S(104), h / 2 - S(16), S(90), S(32), K.red)
					draw.SimpleText("Follow back", "ZPH.cap", w - S(59), h / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end, function(sp)
				if n.kind == "follow" and not n.following then
					local x = sp:CursorPos()
					if x > sp:GetWide() - S(110) then
						n.following = true
						ZPH.Send("tt_follow", { sid = n.sid, on = true })
						return
					end
				end
				if n.post > 0 then root:OpenFeed({ ids = { n.post }, thumbs = { n.thumb }, start = 1 })
				else root:OpenProfile(n.sid) end
			end)
			r:Dock(TOP)
			r:SetTall(S(66))
		end
		if #d.list == 0 then
			local l = UI.Label(scroll, "Likes, comments and new followers show up here", "ZPH.sm", K.sub, TEXT_ALIGN_CENTER)
			l:Dock(TOP) l:SetTall(S(80))
		end
	end
	timer.Simple(0.05, function() if IsValid(iv) then ZPH.Send("tt_inbox") end end)
	return iv
end

-- ===== Пошук =====
local function SearchView(root, parent)
	local sv = vgui.Create("DPanel", parent)
	sv:Dock(FILL)
	sv.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
	local top = vgui.Create("DPanel", sv)
	top:Dock(TOP) top:SetTall(S(56)) top.Paint = UI.Nop
	local back = Btn(top, function(s, w, h) UI.Icon("back", w / 2, h / 2, S(22), K.text, S(2.5)) end, function() root:Pop() end)
	back:SetSize(S(44), S(56))
	local entry = UI.Entry(top, "Search users")
	entry:SetPos(S(48), S(8))
	top.PerformLayout = function(s, w) entry:SetSize(w - S(64), S(40)) end
	local scroll = UI.Scroll(sv)
	scroll:Dock(FILL)
	local last = ""
	sv.Think = function()
		local q = entry:GetText() or ""
		if q ~= last and (sv.NextQ or 0) < RealTime() then
			last = q
			sv.NextQ = RealTime() + 0.4
			ZPH.Send("tt_search", { q = q })
		end
	end
	sv.OnData = function(s, action, d)
		if action ~= "tt_search" then return end
		scroll:Clear()
		for _, u in ipairs(d.list) do
			local r = Btn(scroll, function(sp, w, h)
				Avatar(S(36), h / 2, S(24), u.avatar, u.handle)
				draw.SimpleText(u.handle, "ZPH.mdb", S(72), S(12), K.text)
				draw.SimpleText((u.name ~= "" and (u.name .. "  ·  ") or "") .. ZPH.TTNum(u.followers) .. " followers", "ZPH.xs", S(72), S(36), K.sub)
			end, function() root:OpenProfile(u.sid) end)
			r:Dock(TOP) r:SetTall(S(64))
		end
	end
	return sv
end

-- ===== Сторінка звуку =====
local function SoundView(root, parent, post)
	local sv = vgui.Create("DPanel", parent)
	sv:Dock(FILL)
	sv.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h)
		local d = s.Data
		draw.RoundedBox(S(8), S(16), S(64), S(96), S(96), K.fill)
		UI.Icon("note", S(64), S(112), S(40), K.text, S(3))
		draw.SimpleText(UI.Trunc(post.sound and post.sound.title or "", "ZPH.mdb", w - S(140)), "ZPH.mdb", S(126), S(74), K.text)
		draw.SimpleText(d and (ZPH.TTNum(#d.list) .. " videos") or "", "ZPH.xs", S(126), S(102), K.sub)
	end
	local back = Btn(sv, function(s, w, h) UI.Icon("back", w / 2, h / 2, S(22), K.text, S(2.5)) end, function() root:Pop() end)
	back:SetPos(0, S(8)) back:SetSize(S(44), S(44))
	local use = Btn(sv, function(s, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, K.red)
		draw.SimpleText("Use this sound", "ZPH.mdb", w / 2, h / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end, function() if ZPH.TTCreate then ZPH.TTCreate(root, { sound = post }) end end)
	use:SetSize(S(180), S(40))
	use:SetPos(S(126), S(124))
	local grid = vgui.Create("DPanel", sv)
	grid:SetPos(0, S(184))
	grid.Paint = UI.Nop
	sv.PerformLayout = function(s, w, h) grid:SetSize(w, h - S(184)) end
	sv.OnData = function(s, action, d)
		if action ~= "tt_sound" then return end
		s.Data = d
		grid:Clear()
		local ids, thumbs = {}, {}
		for _, p in ipairs(d.list) do ids[#ids + 1] = p.id thumbs[#thumbs + 1] = p.thumb end
		for i, p in ipairs(d.list) do
			local b = Btn(grid, function(sp, w, h)
				Thumb(0, 0, w, h, p.thumb)
				Shadowed(ZPH.TTNum(p.views), "ZPH.cap", S(8), h - S(20), K.text)
			end, function() root:OpenFeed({ ids = table.Copy(ids), thumbs = thumbs, start = i }) end)
			local cw = (grid:GetWide() - S(4)) / 3
			b:SetSize(cw, cw * 16 / 9)
			b:SetPos(((i - 1) % 3) * (cw + S(2)), math.floor((i - 1) / 3) * (cw * 16 / 9 + S(2)))
		end
	end
	timer.Simple(0.05, function() if IsValid(sv) then ZPH.Send("tt_sound", { id = post.sound and post.sound.id or post.id }) end end)
	return sv
end

-- ===== Реєстрація =====
local function SetupView(root, parent)
	local v = vgui.Create("DPanel", parent)
	v:Dock(FILL)
	v.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h)
		local logo = Material("zph/apps/ic_tiktok.png", "smooth")
		if not logo:IsError() then surface.SetMaterial(logo) surface.SetDrawColor(255, 255, 255) surface.DrawTexturedRect(w / 2 - S(44), S(90), S(88), S(88)) end
		draw.SimpleText("Sign up for TikTok", "ZPH.lg", w / 2, S(204), K.text, TEXT_ALIGN_CENTER)
		draw.SimpleText("Create a profile, follow other accounts,", "ZPH.xs", w / 2, S(244), K.sub, TEXT_ALIGN_CENTER)
		draw.SimpleText("make your own videos, and more.", "ZPH.xs", w / 2, S(264), K.sub, TEXT_ALIGN_CENTER)
		draw.SimpleText("Username", "ZPH.xs", S(28), S(300), K.sub)
		draw.SimpleText("Name", "ZPH.xs", S(28), S(380), K.sub)
	end
	local handle = UI.Entry(v, "username")
	local name = UI.Entry(v, LocalPlayer():Nick())
	local suggested = string.lower((string.gsub(LocalPlayer():Nick(), "[^%w_%.]", "")))
	if #suggested >= 2 then handle:SetText(string.sub(suggested, 1, 24)) end
	local go = Btn(v, function(s, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, K.red)
		draw.SimpleText("Sign up", "ZPH.mdb", w / 2, h / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end, function()
		ZPH.Send("tt_setup", { handle = handle:GetText(), name = name:GetText() ~= "" and name:GetText() or LocalPlayer():Nick() })
	end)
	v.PerformLayout = function(s, w)
		handle:SetPos(S(24), S(322)) handle:SetSize(w - S(48), S(44))
		name:SetPos(S(24), S(402)) name:SetSize(w - S(48), S(44))
		go:SetPos(S(24), S(480)) go:SetSize(w - S(48), S(48))
	end
	return v
end

-- ===== Застосунок =====
ZPH.RegisterApp("tiktok", {
	name = "TikTok", icon = "video", asset = "zph/apps/ic_tiktok.png", theme = "dark",
	c1 = Color(20, 20, 20), c2 = Color(0, 0, 0),
	build = function(root)
		root.ZPH_Theme = "dark"
		root:DockPadding(0, S(46), 0, S(22))
		root.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
		root.Stack = {}
		root.Tab = "home"
		root.HomeTab = "foryou"

		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop
		root.Body = body

		local nav = vgui.Create("DPanel", root)
		nav:Dock(BOTTOM)
		nav:SetTall(S(58))
		nav:SetZPos(100)
		root.Nav = nav
		local TABS = { { "home", "Home", "home" }, { "friends", "Friends", "people" }, { "create", "", "plus" }, { "inbox", "Inbox", "tray" }, { "profile", "Profile", "user" } }
		nav.Paint = function(s, w, h)
			surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(K.line) surface.DrawRect(0, 0, w, 1)
			local cw = w / #TABS
			for i, t in ipairs(TABS) do
				local cx = (i - 0.5) * cw
				if t[1] == "create" then
					draw.RoundedBox(S(8), cx - S(24) - S(3), h / 2 - S(15), S(48), S(30), K.cyan)
					draw.RoundedBox(S(8), cx - S(24) + S(3), h / 2 - S(15), S(48), S(30), K.red)
					draw.RoundedBox(S(8), cx - S(24), h / 2 - S(15), S(48), S(30), color_white)
					UI.Icon("plus", cx, h / 2, S(18), color_black, S(3))
				else
					local on = root.Tab == t[1] and #root.Stack == 0
					local col = on and K.text or K.sub
					UI.Icon(t[3], cx, h / 2 - S(8), S(24), col, S(2))
					draw.SimpleText(t[2], "ZPH.tab", cx, h / 2 + S(16), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					if t[1] == "inbox" and root.Me and (root.Me.unread or 0) > 0 then
						UI.Circle(cx + S(12), h / 2 - S(16), S(8), K.red, 16)
						draw.SimpleText(root.Me.unread > 99 and "99" or tostring(root.Me.unread), "ZPH.cap", cx + S(12), h / 2 - S(16), K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
		end
		for i, t in ipairs(TABS) do
			local b = Btn(nav, UI.Nop, function()
				if t[1] == "create" then
					if ZPH.TTCreate then ZPH.TTCreate(root, {}) end
				else
					root:SetTab(t[1])
				end
			end)
			b.PerformLayout = function(s) local cw = nav:GetWide() / #TABS s:SetPos((i - 1) * cw, 0) s:SetSize(cw, nav:GetTall()) end
		end

		-- верхня панель головної стрічки
		local function HomeTop(fv)
			local top = vgui.Create("DPanel", fv)
			top:Dock(TOP)
			top:SetTall(S(48))
			top:SetZPos(50)
			top.Paint = function(s, w, h)
				local items = { { "following", "Following" }, { "foryou", "For You" } }
				for i, it in ipairs(items) do
					local x = w / 2 + (i - 1.5) * S(110)
					local on = root.HomeTab == it[1]
					Shadowed(it[2], "ZPH.mdb", x, h / 2, on and K.text or K.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					if on then draw.RoundedBox(S(1), x - S(16), h - S(6), S(32), S(3), K.text) end
				end
				UI.Icon("search", w - S(28), h / 2, S(22), K.text, S(2.5))
				-- "супер"-режим: стоїш, але відео качається першим
				draw.RoundedBox(S(12), S(10), h / 2 - S(13), S(78), S(26), M.super and K.yellow or Color(0, 0, 0, 100))
				draw.SimpleText("⚡ Super", "ZPH.cap", S(49), h / 2, M.super and color_black or K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			-- позиції від ширини: рахуються після розкладки
			local function TopBtn(xf, w, fn) local b = Btn(top, UI.Nop, fn) b.XF = xf b:SetSize(w, S(48)) return b end
			local bs = {
				TopBtn(function() return S(4) end, S(90), function() M.SetSuper(not M.super) end),
				TopBtn(function(w) return w / 2 - S(165) end, S(110), function() root.HomeTab = "following" root:SetTab("home", true) end),
				TopBtn(function(w) return w / 2 - S(55) end, S(110), function() root.HomeTab = "foryou" root:SetTab("home", true) end),
				TopBtn(function(w) return w - S(56) end, S(56), function() root:Push(function(p) return SearchView(root, p) end) end),
			}
			top.PerformLayout = function(s, w) for _, b in ipairs(bs) do b:SetPos(b.XF(w), 0) end end
		end

		-- вкладки й стек екранів
		function root:Clear()
			for _, v in ipairs(self.Stack) do if IsValid(v) then v:Remove() end end
			self.Stack = {}
			if IsValid(self.View) then self.View:Remove() end
		end

		function root:SetTab(tab, force)
			if not self.Me or not self.Me.user then return end
			if self.Tab == tab and #self.Stack == 0 and not force and IsValid(self.View) then return end
			self:Clear()
			self.Tab = tab
			if tab == "home" or tab == "friends" then
				local fv = FeedView(self, body, { tab = tab == "friends" and "friends" or self.HomeTab })
				self.View = fv
				timer.Simple(0, function() if IsValid(fv) then if tab == "home" then HomeTop(fv) end fv:SetActive(true) end end)
			elseif tab == "inbox" then
				self.View = InboxView(self, body)
				self.Me.unread = 0
			elseif tab == "profile" then
				self.View = ProfileView(self, body, nil)
			end
		end

		-- екран поверх поточного (профіль іншого гравця, пошук, відео з профілю)
		function root:Push(make)
			if IsValid(self.View) and self.View.SetActive then self.View:SetActive(false) end
			for _, v in ipairs(self.Stack) do if IsValid(v) then v:SetVisible(false) if v.SetActive then v:SetActive(false) end end end
			local holder = vgui.Create("DPanel", body)
			holder:Dock(FILL)
			holder.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
			holder.Inner = make(holder)
			self.Stack[#self.Stack + 1] = holder
			if IsValid(self.View) then self.View:SetVisible(false) end
			return holder
		end

		function root:Pop()
			local top = table.remove(self.Stack)
			if IsValid(top) then top:Remove() end
			local now = self.Stack[#self.Stack]
			if IsValid(now) then
				now:SetVisible(true)
				if IsValid(now.Inner) and now.Inner.SetActive then now.Inner:SetActive(true) end
			elseif IsValid(self.View) then
				self.View:SetVisible(true)
				if self.View.SetActive then self.View:SetActive(true) end
			end
		end

		local function BackBar(holder)
			local b = Btn(holder, function(s, w, h)
				UI.Circle(w / 2, h / 2, S(16), Color(0, 0, 0, 90), 20)
				UI.Icon("back", w / 2, h / 2, S(20), K.text, S(2.5))
			end, function() root:Pop() end)
			b:SetPos(S(6), S(6)) b:SetSize(S(40), S(40)) b:SetZPos(200)
		end

		function root:OpenProfile(sid)
			if sid == ZPH.SID(LocalPlayer()) and #self.Stack == 0 then self:SetTab("profile") return end
			self:Push(function(h)
				local pv = ProfileView(self, h, sid)
				BackBar(h)
				return pv
			end)
		end

		function root:OpenFeed(opts)
			self:Push(function(h)
				local fv = FeedView(self, h, opts)
				fv:SetActive(true)
				BackBar(h)
				return fv
			end)
		end

		function root:OpenSound(post)
			self:Push(function(h) return SoundView(self, h, post) end)
		end

		function root:EditProfile()
			local u = self.Me.user
			local m = UI.Modal(self, "Edit profile", S(440))
			local card = m.Body
			local function Field(label, val)
				local l = UI.Label(card, label, "ZPH.xs", K.sub)
				l:Dock(TOP) l:SetTall(S(20)) l:DockMargin(S(4), S(6), 0, 0)
				local e = UI.Entry(card, label)
				e:SetText(val or "")
				e:Dock(TOP) e:SetTall(S(42)) e:DockMargin(0, S(2), 0, 0)
				return e
			end
			local name = Field("Name", u.name)
			local handle = Field("Username", u.handle)
			local bio = Field("Bio", u.bio)
			local photo = UI.Button(card, "Change photo (from Photos)", function()
				m:Close()
				self:PickAvatar()
			end, K.fill, "ZPH.md")
			photo:Dock(TOP) photo:SetTall(S(44)) photo:DockMargin(0, S(12), 0, 0)
			local save = UI.Button(card, "Save", function()
				ZPH.Send("tt_edit", { name = name:GetText(), handle = string.lower(handle:GetText()), bio = bio:GetText() })
				m:Close()
				timer.Simple(0.3, function() if IsValid(self) then self:SetTab("profile", true) end end)
			end, K.red, "ZPH.md")
			save:Dock(TOP) save:SetTall(S(44)) save:DockMargin(0, S(8), 0, 0)
		end

		-- аватар: фото з Photos вантажиться на сервер, як відео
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
					M.Upload({ { path = path, from = "DATA", app = "tt", kind = "image" } }, "Uploading profile photo", function(ids, err)
						if not ids then if err ~= "cancelled" then ZPH.Notify("Upload failed", err or "", "err") end return end
						ZPH.Send("tt_edit", { avatar = ids[1] })
					end)
				end)
				b.PerformLayout = function(s)
					local cw = (grid:GetWide() - S(12)) / 3
					s:SetSize(cw, cw)
					s:SetPos(((i - 1) % 3) * (cw + S(6)), math.floor((i - 1) / 3) * (cw + S(6)))
				end
			end
		end

		function root:ShowSetup()
			self:Clear()
			nav:SetVisible(false)
			self.View = SetupView(self, body)
		end

		function root:OnData(action, d)
			if action == "tt_me" then
				local had = self.Me and self.Me.user
				self.Me = d
				if not d.user then self:ShowSetup() return end
				if not had then
					nav:SetVisible(true)
					self:SetTab(self.WantTab or "home", true)
					if self.WantPost then self:OpenFeed({ ids = { self.WantPost }, start = 1 }) self.WantPost = nil end
				end
				return
			end
			if action == "tt_posted" then
				self:SetTab("profile", true)
				return
			end
			if IsValid(self.CommentsSheet) and action == "tt_comments" then self.CommentsSheet.Fill(d) end
			for _, v in ipairs(self.Stack) do
				if IsValid(v) and IsValid(v.Inner) and v.Inner.OnData then v.Inner:OnData(action, d) end
			end
			if IsValid(self.View) and self.View.OnData then self.View:OnData(action, d) end
			if IsValid(self.Create) and self.Create.OnData then self.Create:OnData(action, d) end
		end

		function root:OnSwipe(dir)
			if IsValid(self.Create) then return true end
			if #self.Stack > 0 and dir == "right" then self:Pop() return true end
			if #self.Stack == 0 and dir == "left" and self.Tab == "home" then self:SetTab("profile") return true end
		end

		function root:OnClose()
			if M.super then M.SetSuper(false) end
			if IsValid(self.Create) and self.Create.Close then self.Create:Close() end
		end

		-- відкрити конкретне відео (посилання з Messages/Telegram)
		if ZPH.TTWantPost then root.WantPost = ZPH.TTWantPost ZPH.TTWantPost = nil end
		timer.Simple(0.05, function() if IsValid(root) then ZPH.Send("tt_me") end end)
	end,
})

-- посилання tiktok.com/@x/video/N з Messages і Telegram відкриває відео
function ZPH.TTOpenLink(text)
	local id = tonumber(string.match(tostring(text or ""), "tiktok%.com/@[%w_%.]+/video/(%d+)"))
	if not id then return false end
	ZPH.TTWantPost = id
	ZPH.OpenApp("tiktok")
	return true
end

