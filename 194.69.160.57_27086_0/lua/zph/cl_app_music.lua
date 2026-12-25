-- oink.industries
-- lua source: lua/zph/cl_app_music.lua
-- Музика iPhone: файли з garrysmod/data/zph_music і прямі посилання. Чути лише гравцеві, грає й у кишені.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local Store = ZPH.Store

local RED = Color(255, 45, 85)
local FOLDER = "zph_music"
local EXT = { mp3 = true, ogg = true, wav = true, m4a = true, flac = true, aac = true }

ZPH.Music = ZPH.Music or { state = "stopped", volume = 0.8, shuffle = false, loop = false }
local M = ZPH.Music

local function Saved()
	if not M.saved then
		M.saved = Store.Load("music", { links = {} })
		M.volume = M.saved.volume or M.volume
	end
	return M.saved
end

local function Persist()
	Saved().volume = M.volume
	Store.Save("music", Saved())
end

-- "Виконавець - Назва.mp3" перетворюємо на дві частини
local function NiceName(fileName)
	local base = string.StripExtension(fileName)
	base = string.gsub(base, "_", " ")
	local artist, title = string.match(base, "^(.-)%s+%-%s+(.+)$")
	if artist and title then return title, artist end
	return base, "Unknown Artist"
end

function M.Library()
	file.CreateDir(FOLDER)
	local out = {}
	local files = file.Find(FOLDER .. "/*", "DATA") or {}
	table.sort(files)
	for _, f in ipairs(files) do
		if EXT[string.lower(string.GetExtensionFromFilename(f) or "")] then
			local title, artist = NiceName(f)
			out[#out + 1] = { file = f, title = title, artist = artist, key = "f:" .. f }
		end
	end
	for _, l in ipairs(Saved().links or {}) do
		out[#out + 1] = { url = l.url, title = l.title, artist = l.artist or "Link", key = "u:" .. l.url, link = l }
	end
	return out
end

local function StopChannel()
	if IsValid(M.ch) then M.ch:Stop() end
	M.ch = nil
end

function M.Play(track, queue)
	if queue then M.queue = queue end
	M.gen = (M.gen or 0) + 1
	local gen = M.gen
	StopChannel()
	M.track = track
	M.state = "loading"
	M.seekTo = nil
	local function Ready(ch, errId, errName)
		if gen ~= M.gen then
			if IsValid(ch) then ch:Stop() end
			return
		end
		if not IsValid(ch) then
			M.state = "error"
			ZPH.Notify("Could not play", tostring(errName or track.title), "err")
			return
		end
		M.ch = ch
		ch:SetVolume(M.volume)
		ch:Play()
		M.state = "playing"
		-- теги є лише в деяких файлах, тоді назва береться з них
		local ok, tags = pcall(function() return ch:GetTagsID3() end)
		if ok and istable(tags) then
			if tags.title and string.Trim(tags.title) ~= "" then track.title = string.Trim(tags.title) end
			if tags.artist and string.Trim(tags.artist) ~= "" then track.artist = string.Trim(tags.artist) end
		end
	end
	if track.url then
		sound.PlayURL(track.url, "noplay", Ready)
	else
		sound.PlayFile("data/" .. FOLDER .. "/" .. track.file, "noplay", Ready)
	end
end

function M.Toggle()
	if M.state == "playing" and IsValid(M.ch) then
		M.ch:Pause()
		M.state = "paused"
	elseif M.state == "paused" and IsValid(M.ch) then
		M.ch:Play()
		M.state = "playing"
	elseif M.track then
		M.Play(M.track)
	end
end

local function QueueIndex()
	for i, t in ipairs(M.queue or {}) do
		if M.track and t.key == M.track.key then return i end
	end
	return 0
end

function M.Next(auto)
	local q = M.queue or {}
	if #q == 0 then return end
	if auto and M.loop and M.track then M.Play(M.track) return end
	local i
	if M.shuffle and #q > 1 then
		local cur = QueueIndex()
		repeat i = math.random(#q) until i ~= cur
	else
		i = QueueIndex() + 1
		if i > #q then
			if auto then
				M.state = "stopped"
				StopChannel()
				return
			end
			i = 1
		end
	end
	M.Play(q[i])
end

function M.Prev()
	-- як на iPhone: спершу на початок пісні, другий раз - попередня
	if IsValid(M.ch) and M.ch:GetTime() > 3 then
		M.ch:SetTime(0)
		return
	end
	local q = M.queue or {}
	if #q == 0 then return end
	local i = QueueIndex() - 1
	if i < 1 then i = #q end
	M.Play(q[i])
end

function M.Time()
	if IsValid(M.ch) then return M.ch:GetTime(), M.ch:GetLength() end
	return 0, 0
end

function M.Seek(sec)
	if IsValid(M.ch) then M.ch:SetTime(math.max(0, sec)) end
end

function M.SetVolume(v)
	M.volume = math.Clamp(v, 0, 1)
	if IsValid(M.ch) then M.ch:SetVolume(M.volume) end
end

-- наступна пісня, коли ця скінчилась
timer.Create("ZPH_MusicTick", 0.3, 0, function()
	if M.state ~= "playing" or not IsValid(M.ch) then return end
	if M.ch:GetState() == GMOD_CHANNEL_STOPPED then M.Next(true) end
end)

-- ===== Обкладинка: колір стабільний для кожної пісні =====
local ART = {
	{ Color(255, 94, 120), Color(146, 26, 90) }, { Color(90, 140, 255), Color(30, 40, 130) }, { Color(255, 170, 80), Color(190, 60, 40) },
	{ Color(70, 210, 170), Color(20, 90, 110) }, { Color(190, 110, 255), Color(70, 30, 140) }, { Color(120, 130, 150), Color(40, 44, 60) },
}

local ART_GRADIENT = Material("vgui/gradient-d")

local function ArtColors(track)
	local n = tonumber(util.CRC(track and track.key or "none")) or 0
	return ART[n % #ART + 1]
end

local function DrawArt(track, x, y, s, r)
	local a = ArtColors(track)
	draw.RoundedBox(r, x, y, s, s, a[1])
	surface.SetMaterial(ART_GRADIENT)
	surface.SetDrawColor(a[2].r, a[2].g, a[2].b, 255)
	surface.DrawPoly(UI.RoundPoly(x, y, s, s, r, function(vx, vy) return (vx - x) / s, (vy - y) / s end))
	UI.Icon("note", x + s / 2, y + s / 2, s * 0.5, Color(255, 255, 255, 235), math.max(2, s * 0.05))
end

-- обкладинка й її колір потрібні й острівцю (cl_island.lua)
M.DrawArt, M.ArtColors = DrawArt, ArtColors

local function FmtTime(t)
	t = math.max(0, math.floor(t or 0))
	return string.format("%d:%02d", math.floor(t / 60), t % 60)
end

-- ===== Додати посилання =====
local function LinkModal(root)
	local modal = UI.Modal(ZPH.Screen, "Add a Link", S(340))
	local b = modal.Body
	local url = UI.Entry(b, "Direct link to .mp3 or .ogg")
	url:Dock(TOP)
	url:SetTall(S(44))
	url:DockMargin(0, 0, 0, S(10))
	local title = UI.Entry(b, "Song title")
	title:Dock(TOP)
	title:SetTall(S(44))
	title:DockMargin(0, 0, 0, S(10))
	local artist = UI.Entry(b, "Artist (optional)")
	artist:Dock(TOP)
	artist:SetTall(S(44))
	local go = UI.Button(b, "Add", function()
		local link = string.Trim(url:GetText() or "")
		if not string.match(string.lower(link), "^https?://") then
			ZPH.Notify("Enter a direct http link", "", "err")
			return
		end
		local name = string.Trim(title:GetText() or "")
		if name == "" then
			name = string.StripExtension(string.GetFileFromFilename(link) or "Song")
			if name == "" then name = "Song" end
		end
		local who = string.Trim(artist:GetText() or "")
		table.insert(Saved().links, { url = link, title = name, artist = who ~= "" and who or "Link" })
		Persist()
		modal:Close()
		root:ShowLibrary()
	end, RED)
	go:Dock(BOTTOM)
	go:SetTall(S(50))
end

ZPH.RegisterApp("music", {
	name = "Music", icon = "note", asset = "zph/apps/ic_music.png",
	c1 = Color(255, 90, 112), c2 = Color(235, 30, 70),
	build = function(root)
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		-- ===== Міні-плеєр над низом екрана =====
		local function MiniPlayer(parent)
			local p = vgui.Create("DButton", parent)
			p:SetText("")
			p:Dock(BOTTOM)
			p:SetTall(S(66))
			p:DockMargin(S(12), S(4), S(12), S(4))
			p.ZPH_Label = "MiniPlayer"
			p.Paint = function(s, w, h)
				UI.Glass(0, 0, w, h, h / 2)
				DrawArt(M.track, S(10), S(9), h - S(18), S(10))
				local tx = h + S(6)
				draw.SimpleText(UI.Trunc(M.track and M.track.title or "Not Playing", "ZPH.mdb", w - tx - S(108)), "ZPH.mdb", tx, h / 2 - S(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local sub = M.state == "loading" and "Loading…" or (M.state == "error" and "Could not play" or (M.track and M.track.artist or ""))
				draw.SimpleText(UI.Trunc(sub, "ZPH.xs", w - tx - S(108)), "ZPH.xs", tx, h / 2 + S(11), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			p.DoClick = function()
				UI.Click()
				if M.track then root:ShowNow() end
			end
			local function Mini(icon, right, fn, label)
				local b = vgui.Create("DButton", p)
				b:SetText("")
				b:SetSize(S(44), S(66))
				b.ZPH_Label = label
				b.PerformLayout = function(s) s:SetPos(p:GetWide() - right, 0) end
				b.Paint = function(s, w, h)
					local name = isfunction(icon) and icon() or icon
					UI.Icon(name, w / 2, h / 2, S(24), s:IsDown() and C.sub or C.text, S(2))
				end
				b.DoClick = function()
					UI.Click()
					fn()
				end
			end
			Mini(function() return M.state == "playing" and "pause" or "play" end, S(100), M.Toggle, "MiniToggle")
			Mini("next", S(56), function() M.Next() end, "MiniNext")
		end

		function root:ShowLibrary()
			self.Now = nil
			self.ZPH_Theme = nil
			self:DockPadding(0, S(52), 0, S(30))
			body:Clear()
			UI.TopBar(body, "Library", { { "plus", function() LinkModal(root) end } }, RED)
			if M.track then MiniPlayer(body) end

			local list = UI.Scroll(body)
			list:Dock(FILL)
			list:DockMargin(S(16), 0, S(16), S(2))

			local songs = M.Library()
			if #songs == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(260))
				e.Paint = function(s, w, h)
					UI.DrawEmpty(w, h, "note", "No Music", "Tap + to add a direct link to a song.", C.red)
				end
			end
			for _, song in ipairs(songs) do
				local t = song
				local row = vgui.Create("DButton", list)
				row:SetText("")
				row:Dock(TOP)
				row:SetTall(S(68))
				row.ZPH_Label = t.title
				row.Paint = function(s, w, h)
					if s:IsDown() then
						surface.SetDrawColor(C.fill)
						surface.DrawRect(0, 0, w, h)
					end
					DrawArt(t, 0, S(8), h - S(16), S(8))
					local tx = h + S(2)
					local current = M.track and M.track.key == t.key
					draw.SimpleText(UI.Trunc(t.title, "ZPH.md", w - tx - S(44)), "ZPH.md", tx, h / 2 - S(11), current and RED or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(UI.Trunc(t.artist, "ZPH.xs", w - tx - S(44)), "ZPH.xs", tx, h / 2 + S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					if current and M.state == "playing" then
						-- живий індикатор: три смужки
						for b = 0, 2 do
							local bh = S(6) + math.abs(math.sin(RealTime() * 5 + b * 1.4)) * S(14)
							draw.RoundedBox(1, w - S(40) + b * S(6), h / 2 - bh / 2, S(4), bh, RED)
						end
					end
					surface.SetDrawColor(C.line)
					surface.DrawRect(tx, h - 1, w - tx, 1)
				end
				row.DoClick = function()
					UI.Click()
					M.Play(t, songs)
					root:ShowNow()
				end
				-- посилання можна прибрати; файли гравець видаляє сам із папки
				if t.link then
					local del = vgui.Create("DButton", row)
					del:SetText("")
					del:SetSize(S(36), S(68))
					del.ZPH_Label = "RemoveLink"
					del.PerformLayout = function(s) s:SetPos(row:GetWide() - S(36), 0) end
					del.Paint = function(s, w, h) UI.Icon("trash", w / 2, h / 2, S(20), C.sub, S(2)) end
					del.DoClick = function()
						UI.Click()
						table.RemoveByValue(Saved().links, t.link)
						Persist()
						root:ShowLibrary()
					end
				end
			end

			local hint = vgui.Create("DPanel", list)
			hint:Dock(TOP)
			hint:SetTall(S(74))
			hint:DockMargin(0, S(10), 0, 0)
			hint.Paint = function(s, w, h)
				draw.SimpleText("Your own files: put them in", "ZPH.xs", w / 2, S(16), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("garrysmod/data/zph_music", "ZPH.xs", w / 2, S(36), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Only you can hear this music.", "ZPH.xs", w / 2, S(56), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			list:InvalidateLayout(true)
			self:InvalidateLayout(true)
		end

		-- ===== Зараз грає =====
		function root:ShowNow()
			self.Now = true
			-- екран завжди на темному кольорі обкладинки
			self.ZPH_Theme = "dark"
			self:DockPadding(0, 0, 0, 0)
			body:Clear()
			local T = S(58)

			local page = vgui.Create("DPanel", body)
			page:Dock(FILL)
			page.Paint = function(s, w, h)
				local a = ArtColors(M.track)
				local top = Color(a[1].r * 0.6, a[1].g * 0.6, a[1].b * 0.6)
				local bottom = Color(a[2].r * 0.45, a[2].g * 0.45, a[2].b * 0.45)
				UI.GradV(0, 0, w, h, top, bottom, 40)
			end

			local down = vgui.Create("DButton", page)
			down:SetText("")
			down:SetSize(S(60), S(36))
			down.ZPH_Label = "CloseNow"
			down.PerformLayout = function(s) s:SetPos((page:GetWide() - s:GetWide()) / 2, T + S(2)) end
			down.Paint = function(s, w, h) UI.Icon("chevdown", w / 2, h / 2, S(28), Color(255, 255, 255, s:IsDown() and 120 or 220), S(3)) end
			down.DoClick = function()
				UI.Click()
				root:ShowLibrary()
			end

			local art = vgui.Create("DPanel", page)
			art:SetMouseInputEnabled(false)
			art.PerformLayout = function(s)
				local size = page:GetWide() - S(64)
				s:SetPos(S(32), T + S(46))
				s:SetSize(size, size)
			end
			art.Paint = function(s, w, h)
				local k = M.state == "playing" and 1 or 0.86
				s.K = Lerp(FrameTime() * 7, s.K or k, k)
				local size = w * s.K
				local off = (w - size) / 2
				for i = 1, 3 do
					draw.RoundedBox(S(14) + i, off - i, off - i + S(4), size + i * 2, size + i * 2, Color(0, 0, 0, 30))
				end
				DrawArt(M.track, off, off, size, S(14))
			end

			local info = vgui.Create("DPanel", page)
			info:SetMouseInputEnabled(false)
			info.PerformLayout = function(s)
				s:SetPos(S(32), T + S(46) + page:GetWide() - S(64) + S(14))
				s:SetSize(page:GetWide() - S(64), S(62))
			end
			info.Paint = function(s, w, h)
				draw.SimpleText(UI.Trunc(M.track and M.track.title or "", "ZPH.lg", w), "ZPH.lg", 0, S(16), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local sub = M.state == "loading" and "Loading…" or (M.state == "error" and "Could not play this song" or (M.track and M.track.artist or ""))
				draw.SimpleText(UI.Trunc(sub, "ZPH.md", w), "ZPH.md", 0, S(44), Color(255, 255, 255, 190), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			-- ===== Перемотка =====
			local bar = vgui.Create("DPanel", page)
			bar.ZPH_NoSwipe = true
			bar.ZPH_Label = "MusicSeek"
			bar.PerformLayout = function(s)
				s:SetPos(S(32), T + S(46) + page:GetWide() - S(64) + S(82))
				s:SetSize(page:GetWide() - S(64), S(50))
			end
			bar.Paint = function(s, w, h)
				local cur, len = M.Time()
				if s.Drag and s.DragK then cur = s.DragK * len end
				local k = len > 0 and math.Clamp(cur / len, 0, 1) or 0
				local th = s.Drag and S(10) or S(6)
				local y = S(14)
				draw.RoundedBox(th / 2, 0, y - th / 2, w, th, Color(255, 255, 255, 70))
				if k > 0 then draw.RoundedBox(th / 2, 0, y - th / 2, math.max(th, w * k), th, Color(255, 255, 255, 230)) end
				draw.SimpleText(FmtTime(cur), "ZPH.cap", 0, S(34), Color(255, 255, 255, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(len > 0 and ("-" .. FmtTime(len - cur)) or "--:--", "ZPH.cap", w, S(34), Color(255, 255, 255, 180), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			local function Track(s)
				local mx = s:CursorPos()
				s.DragK = math.Clamp(mx / math.max(1, s:GetWide()), 0, 1)
			end
			bar.OnMousePressed = function(s)
				s.Drag = true
				Track(s)
			end
			local function Release(s)
				if not s.Drag then return end
				s.Drag = false
				local _, len = M.Time()
				if len > 0 then M.Seek(s.DragK * len) end
			end
			bar.OnMouseReleased = Release
			bar.Think = function(s)
				if not s.Drag then return end
				if not input.IsMouseDown(MOUSE_LEFT) then Release(s) return end
				Track(s)
			end

			-- ===== Кнопки =====
			local controls = vgui.Create("DPanel", page)
			controls.Paint = UI.Nop
			controls.PerformLayout = function(s)
				s:SetPos(S(14), T + S(46) + page:GetWide() - S(64) + S(136))
				s:SetSize(page:GetWide() - S(28), S(76))
			end
			local function Ctrl(icon, slot, size, fn, label, isOn)
				local b = vgui.Create("DButton", controls)
				b:SetText("")
				b.ZPH_Label = label
				b.PerformLayout = function(s)
					local cw = controls:GetWide() / 5
					s:SetPos((slot - 1) * cw, 0)
					s:SetSize(cw, controls:GetTall())
				end
				b.Paint = function(s, w, h)
					local name = isfunction(icon) and icon() or icon
					local a = s:IsDown() and 120 or 255
					if isOn and isOn() then
						draw.RoundedBox(S(8), w / 2 - S(20), h / 2 - S(20), S(40), S(40), Color(255, 255, 255, 60))
					end
					UI.Icon(name, w / 2, h / 2, size, Color(255, 255, 255, isOn and not isOn() and math.min(a, 150) or a), S(2.5))
				end
				b.DoClick = function()
					UI.Click()
					fn()
				end
			end
			Ctrl("shuffle", 1, S(26), function() M.shuffle = not M.shuffle end, "Shuffle", function() return M.shuffle end)
			Ctrl("prev", 2, S(44), M.Prev, "Prev")
			Ctrl(function() return M.state == "playing" and "pause" or "play" end, 3, S(54), M.Toggle, "PlayPause")
			Ctrl("next", 4, S(44), function() M.Next() end, "Next")
			Ctrl("repeat", 5, S(26), function() M.loop = not M.loop end, "Repeat", function() return M.loop end)

			-- ===== Гучність =====
			local vol = vgui.Create("DPanel", page)
			vol.ZPH_NoSwipe = true
			vol.ZPH_Label = "MusicVolume"
			vol.PerformLayout = function(s)
				s:SetPos(S(32), T + S(46) + page:GetWide() - S(64) + S(218))
				s:SetSize(page:GetWide() - S(64), S(36))
			end
			vol.Paint = function(s, w, h)
				UI.Icon("mute", S(10), h / 2, S(18), Color(255, 255, 255, 170), S(2))
				UI.Icon("speaker", w - S(10), h / 2, S(20), Color(255, 255, 255, 170), S(2))
				local x0, bw = S(28), w - S(60)
				local th = S(6)
				draw.RoundedBox(th / 2, x0, h / 2 - th / 2, bw, th, Color(255, 255, 255, 70))
				draw.RoundedBox(th / 2, x0, h / 2 - th / 2, math.max(th, bw * M.volume), th, Color(255, 255, 255, 230))
			end
			local function SetVol(s)
				local mx = s:CursorPos()
				M.SetVolume((mx - S(28)) / math.max(1, s:GetWide() - S(60)))
			end
			vol.OnMousePressed = function(s)
				s.Drag = true
				SetVol(s)
			end
			vol.OnMouseReleased = function(s)
				s.Drag = false
				Persist()
			end
			vol.Think = function(s)
				if not s.Drag then return end
				if not input.IsMouseDown(MOUSE_LEFT) then
					s.Drag = false
					Persist()
					return
				end
				SetVol(s)
			end
			self:InvalidateLayout(true)
		end

		function root:OnBack()
			if self.Now then
				self:ShowLibrary()
				return true
			end
		end

		function root:OnSwipe(dir)
			if dir == "right" and self.Now then
				UI.Click()
				self:ShowLibrary()
				return true
			end
		end

		root:ShowLibrary()
	end,
})

-- ===== Для перевірки з консолі =====
concommand.Add("zph_music_stop", function()
	M.gen = (M.gen or 0) + 1
	StopChannel()
	M.state = "stopped"
	M.track = nil
end)

