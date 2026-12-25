-- oink.industries
-- lua source: lua/zph/cl_tt_create.lua
-- TikTok: створення відео. Камера (шматки, швидкість, таймер, фільтри, дует, чужий звук, імпорт з Photos),
-- редактор (обрізка, швидкість, текст, наліпки, фільтр), публікація і чернетки.
-- Камера - спільний рушій ZPH.CamEngine (cl_app_camera): селфі, лежання в рагдолі, свій голос працюють так само.
local UI = ZPH.UI
local S = ZPH.S
local TT = ZPH.TT
local M = ZPH.Media

local function K() return ZPH.TTColors end

local function Btn(parent, paint, click)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = paint
	b.DoClick = function(s) UI.Click() click(s) end
	return b
end

-- ===== Фільтр, запечений у кадр камери =====
local tmpRTs, colMat = {}, nil
local function ApplyCM(cm, w, h)
	local key = w .. "x" .. h
	tmpRTs[key] = tmpRTs[key] or GetRenderTarget("zph_tt_tmp_" .. key, w, h)
	local tmp = tmpRTs[key]
	render.CopyRenderTargetToTexture(tmp)
	colMat = colMat or Material("pp/colour")
	colMat:SetTexture("$fbtexture", tmp)
	colMat:SetFloat("$pp_colour_addr", cm.addr or 0)
	colMat:SetFloat("$pp_colour_addg", cm.addg or 0)
	colMat:SetFloat("$pp_colour_addb", cm.addb or 0)
	colMat:SetFloat("$pp_colour_brightness", cm.brightness or 0)
	colMat:SetFloat("$pp_colour_contrast", cm.contrast or 1)
	colMat:SetFloat("$pp_colour_colour", cm.colour or 1)
	colMat:SetFloat("$pp_colour_mulr", cm.mulr or 0)
	colMat:SetFloat("$pp_colour_mulg", cm.mulg or 0)
	colMat:SetFloat("$pp_colour_mulb", cm.mulb or 0)
	render.SetMaterial(colMat)
	render.DrawScreenQuad()
end

local madeFonts = {}
local function TextFont(size)
	local name = "ZPH.ttx_" .. size
	if not madeFonts[name] then
		madeFonts[name] = true
		surface.CreateFont(name, { font = "Arial", size = size, weight = 800, extended = true })
	end
	return name
end

ZPH.TTApplyCM = ApplyCM

local function Total(st) return TT.RecipeSeconds({ segs = st.segs }) end

local function Recipe(st)
	return { segs = st.segs, filter = st.filter, texts = st.texts, stickers = st.stickers, muted = st.soundPost ~= nil }
end

-- ===== Чернетки =====
local function SaveDraft(st)
	local list = ZPH.Store.Load("tt_drafts", {})
	local d = { segs = st.segs, filter = st.filter, texts = st.texts, stickers = st.stickers, caption = st.caption,
		allowDuet = st.allowDuet, duetPost = st.duetPost, soundPost = st.soundPost, thumbName = st.thumbName, created = os.time() }
	if st.draftIndex and list[st.draftIndex] then list[st.draftIndex] = d else
		table.insert(list, 1, d)
		st.draftIndex = 1
	end
	ZPH.Store.Save("tt_drafts", list)
end

local function DropDraft(st)
	if not st.draftIndex then return end
	local list = ZPH.Store.Load("tt_drafts", {})
	table.remove(list, st.draftIndex)
	ZPH.Store.Save("tt_drafts", list)
	st.draftIndex = nil
end

-- ===== Головна функція =====
function ZPH.TTCreate(root, opts)
	if IsValid(root.Create) then return end
	if M.Uploading() then ZPH.Notify("Upload in progress", "Wait until it finishes", "err") return end
	local E = ZPH.CamEngine
	if not E then return end
	local C = K()
	local st = { segs = {}, texts = {}, stickers = {}, filter = "normal", camFilter = "normal", speed = 1, timer = 0,
		caption = "", allowDuet = true, duetPost = opts.duet, soundPost = opts.sound }
	if opts.draft then
		local d = opts.draft
		st.segs, st.filter, st.texts, st.stickers = table.Copy(d.segs or {}), d.filter or "normal", table.Copy(d.texts or {}), table.Copy(d.stickers or {})
		st.caption, st.allowDuet, st.duetPost, st.soundPost, st.thumbName = d.caption or "", d.allowDuet ~= false, d.duetPost, d.soundPost, d.thumbName
		st.draftIndex = opts.draftIndex
	end

	local cr = vgui.Create("DPanel", root)
	cr:SetPos(0, 0)
	cr:SetSize(root:GetWide(), root:GetTall())
	cr:SetZPos(900)
	cr.ZPH_NoSwipe = true
	cr.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0) surface.DrawRect(0, 0, w, h) end
	root.Create = cr
	-- поки відкрито запис, жодне відео стрічки під ним не грає (ZPH.MediaShown у плеєрі)
	ZPH.TTCreateOpen = cr
	cr.OnRemove = function(s) if ZPH.TTCreateOpen == s then ZPH.TTCreateOpen = nil end end
	if IsValid(root.Nav) then root.Nav:SetVisible(false) end
	local stage

	local function StopCamera()
		E.StopRec()
		E.Cam.post = nil
		E.Cam.root = nil
		E.SendState()
	end

	function cr:Close()
		StopCamera()
		if IsValid(stage) then stage:Remove() end
		self:Remove()
		if ZPH.TTCreateOpen == self then ZPH.TTCreateOpen = nil end
		if IsValid(root) then
			root.Create = nil
			if IsValid(root.Nav) then root.Nav:SetVisible(true) end
		end
	end

	-- файли дуету чи чужого звуку мають бути скачані до запису
	local function NeedPost() return st.duetPost or st.soundPost end

	local ShowCamera, ShowEditor, ShowPost

	-- ===== Камера =====
	ShowCamera = function()
		if IsValid(stage) then stage:Remove() end
		local v = vgui.Create("DPanel", cr)
		v:Dock(FILL)
		v.Paint = UI.Nop
		stage = v
		E.InitRT()
		local Cam = E.Cam
		Cam.root = v
		Cam.front = false
		Cam.fov = 80
		Cam.mode = "video"
		Cam.smooth = nil
		Cam.nextRender = 0
		local function SetFilter(id)
			st.camFilter = id
			local f = TT.FilterById[id]
			Cam.post = f and f.cm and function(w, h) ApplyCM(f.cm, w, h) end or nil
		end
		SetFilter(st.camFilter)
		E.SendState()

		local rec = nil       -- { t0, pressT }
		local countdown = nil -- час старту після таймера
		local panelMode = nil -- "speed" | "filter"

		-- дует або чужий звук
		local other
		local post = NeedPost()
		if post then
			other = ZPH.TTPlayer(v)
			other:SetZPos(-5)   -- над картинкою камери, але під кнопками (інакше закриває запис і хрестик)
			other:SetMouseInputEnabled(false)
			other.Playing = false
			other.PlayHidden = true -- "Use sound": панель схована, але звук під запис має йти
			other:SetVisible(st.duetPost ~= nil)
			ZPH.TTFetch(post, function(ok)
				if not IsValid(other) or not ok then return end
				other:Load({ rc = post.recipe, duet = nil, sound = post.recipe.muted and post.sound and post.sound.recipe and { rc = post.sound.recipe } or nil })
			end)
		end

		local feed = vgui.Create("DPanel", v)
		feed:Dock(FILL)
		feed:SetZPos(-10)
		feed.OnZPHWheel = function(_, dir) Cam.fov = math.Clamp(Cam.fov + dir * 5, 15, 100) return true end
		E.DoubleTapFlip(feed)
		feed.Paint = function(s, w, h)
			surface.SetDrawColor(10, 10, 12) surface.DrawRect(0, 0, w, h)
			if st.duetPost then
				if IsValid(other) then other:SetPos(0, 0) other:SetSize(w / 2, h) end
				E.DrawFeed(ZPH.DrawCover, w / 2, 0, w / 2, h)
				if IsValid(other) and other.State ~= "playing" then
					draw.SimpleText("Loading " .. math.floor(ZPH.TTProgress(st.duetPost) * 100) .. "%", "ZPH.sm", w / 4, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			else
				E.DrawFeed(ZPH.DrawCover, 0, 0, w, h)
			end
			-- шматки зверху
			local total = TT.MaxSeconds
			local x = S(10)
			local bw = w - S(20)
			draw.RoundedBox(S(2), x, S(8), bw, S(5), Color(255, 255, 255, 60))
			local t = 0
			for _, sg in ipairs(st.segs) do
				local d = math.max(0, (sg.b or 0) - (sg.a or 0)) / (sg.r or 1)
				surface.SetDrawColor(C.red) surface.DrawRect(x + bw * t / total, S(8), math.max(1, bw * d / total - S(2)), S(5))
				t = t + d
			end
			if rec then
				local d = (RealTime() - rec.t0) / st.speed
				surface.SetDrawColor(C.red) surface.DrawRect(x + bw * t / total, S(8), bw * d / total, S(5))
			end
			if countdown then
				local left = math.ceil(countdown - RealTime())
				draw.SimpleText(tostring(math.max(1, left)), "ZPH.thin", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			if st.soundPost then
				draw.RoundedBox(S(14), w / 2 - S(110), S(24), S(220), S(30), Color(0, 0, 0, 120))
				draw.SimpleText("♫ " .. UI.Trunc(st.soundPost.sound and st.soundPost.sound.title or "sound", "ZPH.xs", S(190)), "ZPH.xs", w / 2, S(39), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		local function StopRec()
			if not rec then return end
			rec = nil
			E.StopRec()
			if IsValid(other) then other:SetPlaying(false) end
		end

		local function StartRec()
			if Total(st) >= TT.MaxSeconds - 0.5 then ZPH.Notify("60 seconds max", "Tap ✓ to continue", "err") return end
			local speed = st.speed
			local ok = E.StartRec({ prefix = "ztt_", bitrate = TT.Bitrate, onDone = function(name, secs)
				if not name then ZPH.Notify("Recording failed", "", "err") return end
				st.segs[#st.segs + 1] = { m = name, a = 0, b = math.Round(secs, 2), r = speed }
				st.thumbName = st.thumbName or name
			end })
			if not ok then return end
			rec = { t0 = RealTime() }
			if IsValid(other) and other.State == "playing" then
				if #st.segs == 0 then other:Restart() end
				other:SetPlaying(true)
			end
		end

		v.Think = function()
			if countdown and RealTime() >= countdown then
				countdown = nil
				StartRec()
			end
			if rec and Total(st) + (RealTime() - rec.t0) / st.speed >= TT.MaxSeconds then StopRec() end
		end

		-- верх: закрити
		local close = Btn(v, function(s, w, h) UI.Icon("close", w / 2, h / 2, S(24), C.text, S(3)) end, function()
			StopRec()
			if #st.segs > 0 then
				local m = UI.Modal(cr, "Discard this video?", S(200))
				local a = UI.Button(m.Body, "Save draft", function() SaveDraft(st) m:Close() cr:Close() ZPH.Notify("Saved to drafts", "", "ok") end, C.fill, "ZPH.md")
				a:Dock(TOP) a:SetTall(S(46)) a:DockMargin(0, 0, 0, S(8))
				local b = UI.Button(m.Body, "Discard", function() m:Close() cr:Close() end, C.red, "ZPH.md")
				b:Dock(TOP) b:SetTall(S(46))
			else
				cr:Close()
			end
		end)
		close:SetPos(S(8), S(20)) close:SetSize(S(44), S(44))

		-- права колонка інструментів
		local tools = {
			{ "refresh", "Flip", function() Cam.front = not Cam.front Cam.smooth = nil E.SendState() end },
			{ "forward", "Speed", function() panelMode = panelMode ~= "speed" and "speed" or nil end },
			{ "image", "Filters", function() panelMode = panelMode ~= "filter" and "filter" or nil end },
			{ "timer", "Timer", function() st.timer = st.timer == 0 and 3 or (st.timer == 3 and 10 or 0) end },
			{ "speaker", "Voice", function() E.ToggleVoice() end },
		}
		for i, t in ipairs(tools) do
			local b = Btn(v, function(s, w, h)
				local voiceOn = t[2] == "Voice" and E.VoiceOn()
				local on = (t[2] == "Speed" and panelMode == "speed") or (t[2] == "Filters" and panelMode == "filter") or (t[2] == "Timer" and st.timer > 0) or voiceOn
				UI.Icon(t[2] == "Voice" and (voiceOn and "speaker" or "mute") or t[1], w / 2, S(16), S(24), on and C.yellow or C.text, S(2.5))
				local lab = t[2] == "Timer" and (st.timer > 0 and (st.timer .. "s") or "Timer") or (t[2] == "Speed" and (st.speed .. "x") or (t[2] == "Voice" and (voiceOn and "Voice on" or "Voice off") or t[2]))
				draw.SimpleText(lab, "ZPH.cap", w / 2 + 1, S(40) + 1, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER)
				draw.SimpleText(lab, "ZPH.cap", w / 2, S(40), C.text, TEXT_ALIGN_CENTER)
			end, t[3])
			b:SetSize(S(56), S(60))
			b.PerformLayout = function(s) s:SetPos(v:GetWide() - S(62), S(70) + (i - 1) * S(66)) end
		end

		-- рядок швидкості / фільтрів над кнопкою
		local strip = vgui.Create("DPanel", v)
		strip.Paint = function(s, w, h)
			if not panelMode then return end
			draw.RoundedBox(S(10), 0, 0, w, h, Color(0, 0, 0, 120))
		end
		local function StripItems()
			strip:Clear()
			if panelMode == "speed" then
				for i, sp in ipairs(TT.Speeds) do
					local b = Btn(strip, function(s, w, h)
						if st.speed == sp then draw.RoundedBox(S(8), S(2), S(2), w - S(4), h - S(4), C.text) end
						draw.SimpleText(sp .. "x", "ZPH.mdb", w / 2, h / 2, st.speed == sp and color_black or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end, function() st.speed = sp end)
					b.PerformLayout = function(s) local cw = strip:GetWide() / #TT.Speeds s:SetPos((i - 1) * cw, 0) s:SetSize(cw, strip:GetTall()) end
				end
			elseif panelMode == "filter" then
				for i, f in ipairs(TT.Filters) do
					local b = Btn(strip, function(s, w, h)
						draw.SimpleText(f.name, "ZPH.cap", w / 2, h / 2, st.camFilter == f.id and C.yellow or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end, function() SetFilter(f.id) end)
					b.PerformLayout = function(s) local cw = strip:GetWide() / #TT.Filters s:SetPos((i - 1) * cw, 0) s:SetSize(cw, strip:GetTall()) end
				end
			end
		end
		local lastMode
		strip.Think = function(s)
			s:SetVisible(panelMode ~= nil)
			if panelMode ~= lastMode then lastMode = panelMode StripItems() end
		end

		-- кнопка запису: утримання - пишемо, поки тримаєш; короткий тап - старт/стоп
		local recBtn = vgui.Create("DPanel", v)
		recBtn:SetSize(S(84), S(84))
		recBtn.Paint = function(s, w, h)
			local cx, cy = w / 2, h / 2
			if rec then
				UI.Circle(cx, cy, S(41), Color(254, 44, 85, 90), 40)
				draw.RoundedBox(S(8), cx - S(16), cy - S(16), S(32), S(32), C.red)
			else
				UI.Ring(cx, cy, S(40), S(6), Color(255, 255, 255, 200), 0, 360, 40)
				UI.Circle(cx, cy, S(31), C.red, 40)
			end
		end
		recBtn.OnMousePressed = function()
			if countdown then countdown = nil return end
			if rec then StopRec() recBtn.Toggled = false return end
			recBtn.PressT = RealTime()
			if st.timer > 0 then countdown = RealTime() + st.timer else StartRec() end
		end
		recBtn.OnMouseReleased = function()
			-- тримали довше пів секунди: це запис утриманням, відпустили - стоп
			if rec and recBtn.PressT and RealTime() - recBtn.PressT > 0.5 and st.timer == 0 then StopRec() end
			recBtn.PressT = nil
		end

		-- ліворуч: завантажити з Photos; праворуч: прибрати останній шматок і далі
		local upload = Btn(v, function(s, w, h)
			if #st.segs > 0 or rec then return end
			draw.RoundedBox(S(8), S(6), 0, w - S(12), w - S(12), C.fill)
			UI.Icon("image", w / 2, (w - S(12)) / 2, S(22), C.text, S(2))
			draw.SimpleText("Upload", "ZPH.cap", w / 2, w - S(4), C.text, TEXT_ALIGN_CENTER)
		end, function()
			if #st.segs > 0 or rec then return end
			local vids = {}
			for _, f in ipairs(file.Find("videos/zph_*.webm", "GAME") or {}) do vids[#vids + 1] = string.StripExtension(f) end
			table.sort(vids, function(a, b) return a > b end)
			local m = UI.Modal(cr, "Videos from Photos", S(560))
			local scroll = UI.Scroll(m.Body)
			scroll:Dock(FILL)
			local grid = vgui.Create("DPanel", scroll)
			grid:Dock(TOP)
			grid.PerformLayout = function(s, w)
				local cw = (w - S(12)) / 3
				s:SetTall(math.max(S(80), math.ceil(#vids / 3) * (cw * 16 / 9 + S(6))))
			end
			grid.Paint = function(s, w, h) if #vids == 0 then draw.SimpleText("Record a video with the Camera first", "ZPH.sm", w / 2, S(40), C.sub, TEXT_ALIGN_CENTER) end end
			for i, name in ipairs(vids) do
				local th = Material("data/" .. E.ThumbDir .. "/" .. name .. ".jpg", "smooth")
				local b = Btn(grid, function(s, w, h)
					if not th:IsError() then surface.SetMaterial(th) surface.SetDrawColor(255, 255, 255) ZPH.DrawCover(0, 0, w, h)
					else surface.SetDrawColor(40, 40, 44) surface.DrawRect(0, 0, w, h) end
					UI.Icon("play", w / 2, h / 2, S(20), C.text, S(2))
				end, function()
					m:Close()
					-- тривалість невідома: плеєр редактора дізнається її сам (b = 0)
					st.segs = { { m = name, a = 0, b = 0, r = 1 } }
					st.thumbName = name
					StopCamera()
					ShowEditor()
				end)
				b.PerformLayout = function(s)
					local cw = (grid:GetWide() - S(12)) / 3
					s:SetSize(cw, cw * 16 / 9)
					s:SetPos(((i - 1) % 3) * (cw + S(6)), math.floor((i - 1) / 3) * (cw * 16 / 9 + S(6)))
				end
			end
		end)
		upload:SetSize(S(64), S(76))

		local undo = Btn(v, function(s, w, h)
			if #st.segs == 0 or rec then return end
			UI.Circle(w / 2, h / 2, S(20), Color(0, 0, 0, 120), 24)
			UI.Icon("back", w / 2, h / 2, S(18), C.text, S(2.5))
		end, function()
			if #st.segs == 0 or rec then return end
			table.remove(st.segs)
			if #st.segs == 0 then st.thumbName = nil end
		end)
		undo:SetSize(S(44), S(44))
		local nextBtn = Btn(v, function(s, w, h)
			if #st.segs == 0 or rec then return end
			UI.Circle(w / 2, h / 2, S(22), C.red, 28)
			UI.Icon("check", w / 2, h / 2, S(20), C.text, S(3))
		end, function()
			if #st.segs == 0 or rec then return end
			StopCamera()
			ShowEditor()
		end)
		nextBtn:SetSize(S(48), S(48))

		v.PerformLayout = function(s, w, h)
			recBtn:SetPos((w - recBtn:GetWide()) / 2, h - S(118))
			strip:SetPos(S(16), h - S(178)) strip:SetSize(w - S(32), S(44))
			upload:SetPos(S(40), h - S(108))
			undo:SetPos(w / 2 + S(62), h - S(98))
			nextBtn:SetPos(w - S(84), h - S(100))
		end
	end

	-- ===== Редактор =====
	ShowEditor = function()
		if IsValid(stage) then stage:Remove() end
		local v = vgui.Create("DPanel", cr)
		v:Dock(FILL)
		v.Paint = UI.Nop
		stage = v

		local preview = ZPH.TTPlayer(v)
		local function Reload()
			preview:Load({ rc = Recipe(st), overlays = false,
				duet = st.duetPost and { rc = st.duetPost.recipe } or nil,
				sound = st.soundPost and st.soundPost.recipe and { rc = st.soundPost.recipe } or nil })
		end
		preview.OnDuration = function() end

		-- текст і наліпки - панелі поверх плеєра, їх можна тягати
		local layer = vgui.Create("DPanel", v)
		layer.Paint = UI.Nop
		local function ItemPanel(item, isText)
			local p = vgui.Create("DPanel", layer)
			p.Item = item
			p.Paint = function(s, w, h)
				if isText then
					local col = TT.TextColors[item.c or 1] or color_white
					if item.bg then draw.RoundedBox(S(6), 0, 0, w, h, col) end
					local tc = item.bg and ((item.c or 1) == 1 and color_black or color_white) or col
					draw.SimpleText(item.t, s.Font, w / 2, h / 2, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				else
					local mat = Material("zph/tg/e/" .. item.e .. ".png", "smooth")
					surface.SetMaterial(mat) surface.SetDrawColor(255, 255, 255) surface.DrawTexturedRect(0, 0, w, h)
				end
			end
			function p:Relayout()
				local lw, lh = layer:GetSize()
				local scale = lh / 768
				local isDuet = st.duetPost ~= nil
				local areaX, areaW = isDuet and lw / 2 or 0, isDuet and lw / 2 or lw
				local k = isDuet and 0.5 or 1
				if isText then
					local size = math.max(10, math.floor(22 * (item.s or 1) * scale * k * 1.2))
					self.Font = TextFont(size)
					surface.SetFont(self.Font)
					local tw, th = surface.GetTextSize(item.t)
					self:SetSize(tw + S(16), th + S(6))
				else
					local z = 56 * (item.s or 1) * scale * k
					self:SetSize(z, z)
				end
				self:SetPos(areaX + item.x * areaW - self:GetWide() / 2, item.y * lh - self:GetTall() / 2)
			end
			p.OnMousePressed = function(s)
				s.Drag = true
				s.Moved = false
				s.StartX, s.StartY = layer:CursorPos()
				s.IX, s.IY = item.x, item.y
			end
			p.OnMouseReleased = function(s)
				if s.Drag and not s.Moved then s:Menu() end
				s.Drag = false
			end
			p.Think = function(s)
				if not s.Drag then return end
				if not input.IsMouseDown(MOUSE_LEFT) then
					if not s.Moved then s:Menu() end
					s.Drag = false
					return
				end
				local mx, my = layer:CursorPos()
				local lw, lh = layer:GetSize()
				local areaW = st.duetPost and lw / 2 or lw
				if math.abs(mx - s.StartX) + math.abs(my - s.StartY) > S(4) then s.Moved = true end
				item.x = math.Clamp(s.IX + (mx - s.StartX) / areaW, 0.02, 0.98)
				item.y = math.Clamp(s.IY + (my - s.StartY) / lh, 0.03, 0.97)
				s:Relayout()
			end
			function p:Menu()
				local acts = {
					{ "Bigger", function() item.s = math.min(3, (item.s or 1) + 0.25) end },
					{ "Smaller", function() item.s = math.max(0.5, (item.s or 1) - 0.25) end },
				}
				if isText then
					acts[#acts + 1] = { "Next color", function() item.c = (item.c or 1) % #TT.TextColors + 1 end }
					acts[#acts + 1] = { item.bg and "No background" or "Background", function() item.bg = not item.bg end }
				end
				acts[#acts + 1] = { "Delete", function()
					local list = isText and st.texts or st.stickers
					for i, it in ipairs(list) do if it == item then table.remove(list, i) break end end
					p:Remove()
				end, true }
				local m = UI.Modal(cr, isText and "Text" or "Sticker", S(80) + #acts * S(54))
				for _, a in ipairs(acts) do
					local b = UI.Button(m.Body, a[1], function() a[2]() m:Close() if IsValid(p) then p:Relayout() end end, a[3] and C.red or C.fill, "ZPH.md")
					b:Dock(TOP) b:SetTall(S(46)) b:DockMargin(0, 0, 0, S(8))
				end
			end
			p:Relayout()
			return p
		end
		local function BuildItems()
			layer:Clear()
			for _, t in ipairs(st.texts) do ItemPanel(t, true) end
			for _, e in ipairs(st.stickers) do ItemPanel(e, false) end
		end

		local back = Btn(v, function(s, w, h)
			UI.Circle(w / 2, h / 2, S(18), Color(0, 0, 0, 100), 24)
			UI.Icon("back", w / 2, h / 2, S(22), C.text, S(3))
		end, function()
			-- з імпортованого відео камера не потрібна; інакше назад до камери дописувати шматки
			if #st.segs == 1 and st.segs[1].m and string.StartWith(st.segs[1].m, "zph_") then st.segs = {} end
			ShowCamera()
		end)
		back:SetSize(S(44), S(44))

		-- нижня панель інструментів
		local bar = vgui.Create("DPanel", v)
		bar.Paint = UI.Nop
		local strip -- поточний рядок (фільтри)
		local tools = {
			{ "edit", "Text", function()
				local m = UI.Modal(cr, "Add text", S(250))
				local e = UI.Entry(m.Body, "Type something")
				e:Dock(TOP) e:SetTall(S(44))
				local col = 1
				local chips = vgui.Create("DPanel", m.Body)
				chips:Dock(TOP) chips:SetTall(S(44)) chips:DockMargin(0, S(8), 0, 0)
				chips.Paint = UI.Nop
				for i, c in ipairs(TT.TextColors) do
					local b = Btn(chips, function(s, w, h)
						UI.Circle(w / 2, h / 2, S(14), c, 24)
						if col == i then UI.Ring(w / 2, h / 2, S(17), S(2), C.text, 0, 360, 24) end
					end, function() col = i end)
					b:SetPos((i - 1) * S(44), 0) b:SetSize(S(44), S(44))
				end
				local ok = UI.Button(m.Body, "Done", function()
					local t = string.Trim(e:GetText() or "")
					if t ~= "" then
						local item = { t = string.sub(t, 1, 60), x = 0.5, y = 0.4, c = col, s = 1 }
						st.texts[#st.texts + 1] = item
						ItemPanel(item, true)
					end
					m:Close()
				end, C.red, "ZPH.md")
				ok:Dock(TOP) ok:SetTall(S(44)) ok:DockMargin(0, S(10), 0, 0)
			end },
			{ "smile", "Stickers", function()
				local m = UI.Modal(cr, "Stickers", S(330))
				for i, code in ipairs(TT.Stickers) do
					local mat = Material("zph/tg/e/" .. code .. ".png", "smooth")
					local b = Btn(m.Body, function(s, w, h) surface.SetMaterial(mat) surface.SetDrawColor(255, 255, 255) surface.DrawTexturedRect(S(6), S(6), w - S(12), h - S(12)) end, function()
						if #st.stickers >= 12 then return end
						local item = { e = code, x = 0.5, y = 0.5, s = 1 }
						st.stickers[#st.stickers + 1] = item
						ItemPanel(item, false)
						m:Close()
					end)
					b.PerformLayout = function(s)
						local cw = m.Body:GetWide() / 6
						s:SetSize(cw, cw)
						s:SetPos(((i - 1) % 6) * cw, math.floor((i - 1) / 6) * cw)
					end
				end
			end },
			{ "image", "Filters", function()
				if IsValid(strip) then strip:Remove() return end
				strip = vgui.Create("DPanel", v)
				strip.Paint = function(s, w, h) draw.RoundedBox(S(10), 0, 0, w, h, Color(0, 0, 0, 140)) end
				strip:SetSize(v:GetWide() - S(32), S(44))
				strip:SetPos(S(16), v:GetTall() - S(150))
				for i, f in ipairs(TT.Filters) do
					local b = Btn(strip, function(s, w, h)
						draw.SimpleText(f.name, "ZPH.cap", w / 2, h / 2, st.filter == f.id and C.yellow or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end, function() st.filter = f.id Reload() end)
					local cw = strip:GetWide() / #TT.Filters
					b:SetPos((i - 1) * cw, 0) b:SetSize(cw, S(44))
				end
			end },
			{ "clip", "Trim", function()
				local m = UI.Modal(cr, "Clips  ·  " .. string.format("%.1f", Total(st)) .. " s", S(120) + #st.segs * S(132))
				local sc = UI.Scroll(m.Body)
				sc:Dock(FILL)
				for i, sg in ipairs(st.segs) do
					local full = sg.full or sg.b
					sg.full = full
					local row = vgui.Create("DPanel", sc)
					row:Dock(TOP) row:SetTall(S(124)) row:DockMargin(0, 0, 0, S(8))
					row.Paint = function(s, w, h)
						draw.RoundedBox(S(10), 0, 0, w, h, C.fill)
						draw.SimpleText(string.format("Clip %d  ·  %.1f - %.1f s  ·  %sx", i, sg.a, sg.b, sg.r), "ZPH.sm", S(12), S(8), C.text)
						draw.SimpleText("Start", "ZPH.cap", S(12), S(36), C.sub)
						draw.SimpleText("End", "ZPH.cap", S(12), S(76), C.sub)
					end
					if (full or 0) <= 0 then
						local l = UI.Label(row, "Still loading the clip...", "ZPH.xs", C.sub)
						l:SetPos(S(60), S(40)) l:SetSize(S(200), S(20))
					else
						local a = UI.Slider(row, sg.a / full * 100, function(val) sg.a = math.min(full * val / 100, sg.b - 0.3) end)
						a:SetPos(S(60), S(34)) a:SetSize(S(220), S(26))
						local b = UI.Slider(row, sg.b / full * 100, function(val) sg.b = math.max(full * val / 100, sg.a + 0.3) end)
						b:SetPos(S(60), S(74)) b:SetSize(S(220), S(26))
					end
					local sp = Btn(row, function(s, w, h)
						draw.RoundedBox(S(8), 0, 0, w, h, Color(70, 70, 76))
						draw.SimpleText(sg.r .. "x", "ZPH.mdb", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end, function()
						local idx = 1
						for k, v2 in ipairs(TT.Speeds) do if v2 == sg.r then idx = k end end
						sg.r = TT.Speeds[idx % #TT.Speeds + 1]
					end)
					sp:SetSize(S(56), S(40))
					row.PerformLayout = function(s, w) sp:SetPos(w - S(68), S(40)) end
				end
				m.OnRemove = function() if IsValid(preview) then Reload() end end
				local done = UI.Button(m.Body, "Apply", function() m:Close() Reload() end, C.red, "ZPH.md")
				done:Dock(BOTTOM) done:SetTall(S(44))
			end },
		}
		for i, t in ipairs(tools) do
			local b = Btn(bar, function(s, w, h)
				UI.Icon(t[1], w / 2, S(18), S(24), C.text, S(2.5))
				draw.SimpleText(t[2], "ZPH.cap", w / 2, S(42), C.text, TEXT_ALIGN_CENTER)
			end, t[3])
			b:SetSize(S(64), S(60))
			b:SetPos((i - 1) * S(66), 0)
		end

		local nextBtn = Btn(v, function(s, w, h)
			draw.RoundedBox(S(6), 0, 0, w, h, C.red)
			draw.SimpleText("Next", "ZPH.mdb", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end, function()
			for _, sg in ipairs(st.segs) do
				if not ((tonumber(sg.b) or 0) > 0) then ZPH.Notify("Still loading the video", "Try again in a second", "err") return end
			end
			if Total(st) > TT.MaxSeconds + 0.5 then ZPH.Notify("Video is longer than 60 s", "Trim it first", "err") return end
			ShowPost()
		end)
		nextBtn:SetSize(S(100), S(42))

		v.PerformLayout = function(s, w, h)
			preview:SetPos(0, 0) preview:SetSize(w, h - S(86))
			layer:SetPos(0, 0) layer:SetSize(w, h - S(86))
			back:SetPos(S(10), S(10))
			bar:SetPos(S(10), h - S(76)) bar:SetSize(S(270), S(64))
			nextBtn:SetPos(w - S(114), h - S(66))
			if not s.Loaded then
				s.Loaded = true
				Reload()
				BuildItems()
			else
				for _, p in ipairs(layer:GetChildren()) do p:Relayout() end
			end
		end
		preview.PaintOver2 = function(s, w, h)
			if s.State ~= "playing" then draw.SimpleText("Loading preview...", "ZPH.sm", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		end
		-- обрізка за 60 с, якщо імпортоване відео довше
		preview.OnDuration = function(_, k, d)
			local sg = st.segs[k]
			if not sg then return end
			sg.full = d
			if Total(st) > TT.MaxSeconds then sg.b = math.max(0.5, sg.b - (Total(st) - TT.MaxSeconds) * (sg.r or 1)) end
		end
	end

	-- ===== Публікація =====
	ShowPost = function()
		if IsValid(stage) then stage:Remove() end
		local v = vgui.Create("DPanel", cr)
		v:Dock(FILL)
		v:DockPadding(S(16), S(10), S(16), S(16))
		v.Paint = function(s, w, h)
			draw.SimpleText("Post", "ZPH.head", w / 2, S(30), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(C.line) surface.DrawRect(0, S(56), w, 1)
		end
		stage = v
		local back = Btn(v, function(s, w, h) UI.Icon("back", w / 2, h / 2, S(22), C.text, S(3)) end, function() ShowEditor() end)
		back:SetPos(S(6), S(8)) back:SetSize(S(44), S(44))

		local top = vgui.Create("DPanel", v)
		top:Dock(TOP) top:SetTall(S(200)) top:DockMargin(0, S(60), 0, 0)
		local cover = st.thumbName and Material("data/" .. E.ThumbDir .. "/" .. st.thumbName .. ".jpg", "smooth")
		top.Paint = function(s, w, h)
			local cw, ch = S(110), S(196)
			if cover and not cover:IsError() then
				surface.SetMaterial(cover) surface.SetDrawColor(255, 255, 255) ZPH.DrawCover(w - cw, 0, cw, ch)
			else
				draw.RoundedBox(S(8), w - cw, 0, cw, ch, C.fill)
			end
			draw.SimpleText(string.format("%.1f s", Total(st)), "ZPH.cap", w - cw + S(6), ch - S(20), C.text)
		end
		local cap = UI.TextArea and UI.TextArea(top, "Describe your video", "ZPH.sm") or UI.Entry(top, "Describe your video")
		cap:SetText(st.caption or "")
		top.PerformLayout = function(s, w, h) cap:SetPos(0, 0) cap:SetSize(w - S(124), h - S(4)) end

		local g = UI.Group(v)
		g:DockMargin(0, S(14), 0, 0)
		local row = UI.Row(g, { label = "Allow Duet", sub = "Others can record next to your video", reserve = S(80) })
		local tog = UI.Toggle(row, st.allowDuet, function(on) st.allowDuet = on end)
		row.PerformLayout = function(s, w, h) tog:SetPos(w - tog:GetWide() - S(14), (h - tog:GetTall()) / 2) end
		if st.duetPost then UI.Row(g, { label = "Duet with @" .. st.duetPost.handle }) end
		if st.soundPost then UI.Row(g, { label = "♫ " .. (st.soundPost.sound and st.soundPost.sound.title or "sound") }) end

		local info = UI.Label(v, "", "ZPH.xs", C.sub)
		info:Dock(TOP) info:SetTall(S(40)) info:DockMargin(S(4), S(10), 0, 0)
		local bytes = 0
		for _, sg in ipairs(st.segs) do bytes = bytes + (file.Size("videos/" .. sg.m .. ".webm", "GAME") or 0) end
		info:SetText(string.format("Upload size %.1f MB  ·  you can't move while it uploads", bytes / 1048576))

		local btns = vgui.Create("DPanel", v)
		btns:Dock(BOTTOM) btns:SetTall(S(50))
		btns.Paint = UI.Nop
		local drafts = Btn(btns, function(s, w, h)
			draw.RoundedBox(S(6), 0, 0, w, h, C.fill)
			draw.SimpleText("Drafts", "ZPH.mdb", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end, function()
			st.caption = cap:GetText() or ""
			SaveDraft(st)
			ZPH.Notify("Saved to drafts", "", "ok")
			cr:Close()
		end)
		local post = Btn(btns, function(s, w, h)
			draw.RoundedBox(S(6), 0, 0, w, h, C.red)
			draw.SimpleText("Post", "ZPH.mdb", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end, function()
			st.caption = cap:GetText() or ""
			-- чернетка зберігається одразу: якщо завантаження скасують, відео не пропаде
			SaveDraft(st)
			local files, order = {}, {}
			for _, sg in ipairs(st.segs) do
				if not order[sg.m] then
					files[#files + 1] = { path = "videos/" .. sg.m .. ".webm", from = "GAME", app = "tt", kind = "video", key = sg.m }
					order[sg.m] = #files
				end
			end
			local thumbPath = st.thumbName and (E.ThumbDir .. "/" .. st.thumbName .. ".jpg")
			if thumbPath and file.Exists(thumbPath, "DATA") then
				files[#files + 1] = { path = thumbPath, from = "DATA", app = "tt", kind = "thumb", key = "@thumb" }
			end
			local snapshot = table.Copy(st)
			cr:Close()
			M.Upload(files, "Uploading to TikTok", function(ids, err)
				if not ids then
					ZPH.Notify(err == "cancelled" and "Upload cancelled" or "Upload failed", "Your video is in Drafts", "err")
					return
				end
				local map = {}
				for i, f in ipairs(files) do map[f.key] = ids[i] end
				local rc = Recipe(snapshot)
				local segs = {}
				for _, sg in ipairs(rc.segs) do segs[#segs + 1] = { m = map[sg.m], a = sg.a, b = sg.b, r = sg.r } end
				rc.segs = segs
				ZPH.Send("tt_post", {
					media = ids, thumb = map["@thumb"] or 0, recipe = rc, caption = snapshot.caption, allowDuet = snapshot.allowDuet,
					duetOf = snapshot.duetPost and snapshot.duetPost.id or 0, soundOf = snapshot.soundPost and snapshot.soundPost.sound and snapshot.soundPost.sound.id or 0,
				})
				ZPH.TTPendingDraft = snapshot.draftIndex
			end)
		end)
		btns.PerformLayout = function(s, w, h)
			drafts:SetPos(0, 0) drafts:SetSize(w / 2 - S(6), h)
			post:SetPos(w / 2 + S(6), 0) post:SetSize(w / 2 - S(6), h)
		end
	end

	if opts.draft then ShowEditor() else ShowCamera() end
end

-- пост опубліковано: чернетку прибираємо
ZPH.Handlers = ZPH.Handlers or {}
local oldPosted = ZPH.Handlers.tt_posted
ZPH.Handlers.tt_posted = function(d)
	if oldPosted then oldPosted(d) end
	if ZPH.TTPendingDraft then
		local list = ZPH.Store.Load("tt_drafts", {})
		table.remove(list, ZPH.TTPendingDraft)
		ZPH.Store.Save("tt_drafts", list)
		ZPH.TTPendingDraft = nil
	end
	ZPH.Notify("Video posted", "It's now in For You", "ok")
end

