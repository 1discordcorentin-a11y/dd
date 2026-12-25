-- oink.industries
-- lua source: lua/zph/cl_app_photos.lua
-- Фото iPhone: бібліотека, перегляд на чорному, гортання свайпом, стрічка мініатюр, відео з паузою й перемоткою
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local VIDEO_DIR = "videos"

local function PhotoMaterial(path)
	return Material("data/" .. path, "smooth")
end

-- Відео лежать у garrysmod/videos: читати звідти можна через шлях GAME, видаляти з Lua не можна.
-- Беремо лише записи камери телефона (zph_*).
local function CollectItems(photoDir)
	local items = {}
	for _, name in ipairs(file.Find(photoDir .. "/*.jpg", "DATA") or {}) do
		local path = photoDir .. "/" .. name
		items[#items + 1] = { kind = "photo", name = name, key = name, path = path, time = file.Time(path, "DATA") }
	end
	for _, name in ipairs(file.Find(VIDEO_DIR .. "/zph_*.webm", "GAME") or {}) do
		local base = string.StripExtension(name)
		items[#items + 1] = { kind = "video", name = base, key = string.sub(base, 5), time = file.Time(VIDEO_DIR .. "/" .. name, "GAME") }
	end
	table.sort(items, function(a, b) return (a.time or 0) > (b.time or 0) end)
	return items
end

local function VideoThumb(base)
	local path = (ZPH.VideoThumbDirectory or "zph/video_thumbs") .. "/" .. base .. ".jpg"
	if file.Exists(path, "DATA") then return Material("data/" .. path, "smooth") end
end

local function ItemMat(item)
	if item.mat == nil then
		item.mat = (item.kind == "video" and VideoThumb(item.name) or PhotoMaterial(item.path)) or false
	end
	return item.mat or nil
end

-- Сторінка плеєра щокілька кадрів повідомляє час, тривалість і стан.
-- Браузер гри не вміє читати файли asset:// шматками, тому перемотка зависала б. Файл читається в пам'ять
-- цілком (blob), і тоді перемотка працює; якщо прочитати не вдалось, відео просто грає без неї.
local function VideoPlayerHTML(url)
	return [[<!doctype html><html><body style="margin:0;background:#000;overflow:hidden">
<video id="v" preload="auto" style="width:100vw;height:100vh;object-fit:contain;background:#000"></video>
<script>
var v=document.getElementById('v'),src="]] .. url .. [[";
function call(n,a,b,c,d){if(typeof zphv!=='undefined'&&zphv[n]){zphv[n](a,b,c,d)}}
v.addEventListener('playing',function(){call('state','playing')});
v.addEventListener('error',function(){call('state','error')});
function start(u){v.src=u;var p=v.play();if(p&&p.catch){p.catch(function(){})}}
var x=new XMLHttpRequest();
x.open('GET',src,true);
x.responseType='blob';
x.onload=function(){if(x.response&&x.response.size>0){start(URL.createObjectURL(new Blob([x.response],{type:'video/webm'})))}else{start(src)}};
x.onerror=function(){start(src)};
x.send();
setInterval(function(){var d=isFinite(v.duration)?v.duration:0;call('tick',v.currentTime||0,d,v.paused?1:0,v.ended?1:0)},80);
</script></body></html>]]
end

local function DrawPlayBadge(cx, cy, r)
	UI.Circle(cx, cy, r, Color(0, 0, 0, 170), 24)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255)
	surface.DrawPoly({
		{ x = cx - r * 0.35, y = cy - r * 0.5 },
		{ x = cx + r * 0.55, y = cy },
		{ x = cx - r * 0.35, y = cy + r * 0.5 },
	})
end

local function FmtTime(t)
	t = math.max(0, math.floor(t or 0))
	return string.format("%d:%02d", math.floor(t / 60), t % 60)
end

local WHITE, WHITE2 = Color(255, 255, 255), Color(255, 255, 255, 170)

ZPH.RegisterApp("photos", {
	name = "Photos", icon = "photos", asset = "zph/apps/ios_photos.png",
	c1 = Color(255, 255, 255), c2 = Color(210, 210, 220),
	build = function(root)
		local top = UI.TopBar(root, "Library")
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		-- перегляд на весь екран і завжди на чорному, як на iPhone
		local function SetViewer(on)
			root.Viewing = on
			top:SetVisible(not on)
			root.ZPH_Theme = on and "dark" or nil
			root:DockPadding(0, on and 0 or S(52), 0, on and 0 or S(30))
			root:InvalidateLayout(true)
		end

		function root:StopVideo()
			-- екран відео ще малюється під час анімації закриття: без позначки він створив би новий
			-- плеєр, і той грав би у фоні вже без власника
			if IsValid(self.Player) then self.Player.NoPlayer = true end
			ZPH.KillHtml(self.VideoHtml)
			self.VideoHtml = nil
		end

		function root:OnClose()
			self.Closed = true
			self:StopVideo()
		end

		-- ===== Бібліотека =====
		function root:ShowGallery()
			self:StopVideo()
			SetViewer(false)
			body:Clear()
			body.ZPH_XF = nil
			body.Slide = nil
			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			self.GalleryScroll = scroll
			self.Items = CollectItems(ZPH.PhotoDirectory or "zph/photos")
			if #self.Items == 0 then
				local empty = vgui.Create("DPanel", scroll)
				empty:Dock(TOP)
				empty:SetTall(S(300))
				empty.Paint = function(s, w, h)
					UI.DrawEmpty(w, h, "image", "No Photos or Videos", "Photos and videos you take with the Camera will appear here.", C.accent)
				end
				return
			end

			local grid = vgui.Create("DIconLayout", scroll)
			grid:Dock(TOP)
			grid:DockMargin(0, 0, 0, S(10))
			-- сітка впритул, як бібліотека iOS: чотири квадрати в ряд із тонкими проміжками
			local gap = math.max(1, S(2))
			-- прокрутка забирає свою ширину, інакше четвертий квадрат не вміщається в ряд
			local cols = root:GetWide() > S(800) and 8 or (root:GetWide() > S(520) and 5 or 4)
			local tileSize = math.floor((root:GetWide() - scroll:GetVBar():GetWide() - gap * (cols - 1)) / cols)
			grid:SetSpaceX(gap)
			grid:SetSpaceY(gap)
			for i, item in ipairs(self.Items) do
				local isVideo = item.kind == "video"
				local tile = vgui.Create("DButton", grid)
				tile:SetText("")
				tile:SetSize(tileSize, tileSize)
				tile.ZPH_Label = "tile_" .. i
				tile.ZPH_Kind = item.kind
				tile.Paint = function(s, w, h)
					surface.SetDrawColor(C.card2)
					surface.DrawRect(0, 0, w, h)
					local mat = ItemMat(item)
					if mat and not mat:IsError() then
						surface.SetMaterial(mat)
						surface.SetDrawColor(255, 255, 255)
						ZPH.DrawCover(0, 0, w, h)
					end
					if isVideo then DrawPlayBadge(S(16), h - S(16), S(11)) end
				end
				tile.DoClick = function()
					UI.Click()
					root:OpenItem(i)
				end
			end
			-- повертаємось туди ж, де були в бібліотеці
			local keep = self.KeepScroll
			if keep then
				timer.Simple(0, function()
					if IsValid(scroll) then scroll:GetVBar():SetScroll(keep) end
				end)
			end
		end

		-- ===== Спільна рамка перегляду =====
		local function Chrome(item, index)
			local bar = vgui.Create("DPanel", body)
			bar:SetZPos(20)
			bar.PerformLayout = function(s) s:SetPos(0, 0) s:SetSize(body:GetWide(), S(112)) end
			bar.Paint = function(s, w, h)
				UI.GradV(0, 0, w, h, Color(0, 0, 0, 170), Color(0, 0, 0, 0), 12)
				local t = item.time or 0
				draw.SimpleText(os.date("%d %B", t), "ZPH.mdb", w / 2, S(66), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(os.date("%H:%M", t), "ZPH.xs", w / 2, S(88), WHITE2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			local back = vgui.Create("DButton", bar)
			back:SetText("")
			back:SetPos(S(6), S(54))
			back:SetSize(S(110), S(44))
			back.ZPH_Label = "ViewerBack"
			back.Paint = function(s, w, h)
				local col = Color(255, 255, 255, s:IsDown() and 120 or 255)
				UI.Icon("back", S(16), h / 2, S(30), col, S(3))
				draw.SimpleText("Library", "ZPH.md", S(30), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			back.DoClick = function()
				UI.Click()
				root:ShowGallery()
			end
			return bar
		end

		-- Стрічка мініатюр: поточна більша, натискання переходить до знімка
		local function Strip(parent, index)
			local strip = vgui.Create("DPanel", parent)
			strip:Dock(TOP)
			strip:SetTall(S(50))
			strip.Paint = UI.Nop
			local cell, big, gap = S(30), S(44), S(2)
			for off = -5, 5 do
				local item = root.Items[index + off]
				if item then
					local i = index + off
					local tile = vgui.Create("DButton", strip)
					tile:SetText("")
					tile.ZPH_Label = "strip_" .. off
					tile.PerformLayout = function(s)
						local w = strip:GetWide()
						local size = off == 0 and big or cell
						local x
						if off == 0 then
							x = (w - big) / 2
						elseif off < 0 then
							x = (w - big) / 2 + off * (cell + gap)
						else
							x = (w + big) / 2 + gap + (off - 1) * (cell + gap)
						end
						s:SetPos(x, (strip:GetTall() - size) / 2)
						s:SetSize(size, size)
					end
					tile.Paint = function(s, w, h)
						surface.SetDrawColor(44, 44, 46)
						surface.DrawRect(0, 0, w, h)
						local mat = ItemMat(item)
						if mat and not mat:IsError() then
							surface.SetMaterial(mat)
							surface.SetDrawColor(255, 255, 255)
							ZPH.DrawCover(0, 0, w, h)
						end
					end
					tile.DoClick = function()
						if off == 0 then return end
						UI.Click()
						root:OpenItem(i, off > 0 and 1 or -1)
					end
				end
			end
			return strip
		end

		-- ===== Перехід до знімка =====
		function root:OpenItem(index, dir)
			local item = self.Items[index]
			if not item then return end
			if IsValid(self.GalleryScroll) then self.KeepScroll = self.GalleryScroll:GetVBar():GetScroll() end
			self:StopVideo()
			self.Index = index
			SetViewer(true)
			body:Clear()
			if item.kind == "video" then self:OpenVideo(item, index) else self:OpenPhoto(item, index) end
			-- сусідній знімок заїжджає збоку
			if dir then
				body.Slide = { t0 = RealTime(), dir = dir }
			else
				body.Slide = nil
				body.ZPH_XF = nil
			end
		end

		body.Think = function(s)
			local sl = s.Slide
			if not sl then return end
			local t = math.Clamp((RealTime() - sl.t0) / 0.22, 0, 1)
			if t >= 1 then
				s.Slide = nil
				s.ZPH_XF = nil
				return
			end
			local e = 1 - (1 - t) ^ 3
			s.ZPH_XF = { s = 1, x = sl.dir * s:GetWide() * (1 - e), y = 0, a = 1 }
		end

		-- ===== Фото =====
		function root:OpenPhoto(item, index)
			local mat = ItemMat(item)
			local bottom = vgui.Create("DPanel", body)
			bottom:Dock(BOTTOM)
			bottom:SetTall(S(136))
			bottom:DockPadding(0, S(4), 0, S(30))
			bottom.Paint = function(s, w, h)
				surface.SetDrawColor(0, 0, 0)
				surface.DrawRect(0, 0, w, h)
			end
			Strip(bottom, index)

			local tools = vgui.Create("DPanel", bottom)
			tools:Dock(FILL)
			tools.Paint = UI.Nop
			-- показати файл у Files (там і шлях на ПК)
			local inFiles = vgui.Create("DButton", tools)
			inFiles:SetText("")
			inFiles:SetSize(S(52), S(50))
			inFiles.ZPH_Label = "PhotoInFiles"
			inFiles.PerformLayout = function(s) s:SetPos(S(8), 0) end
			inFiles.Paint = function(s, w, h)
				local a = s:IsDown() and 120 or 255
				if ZPH.FolderGlyph then ZPH.FolderGlyph(w / 2 - S(14), h / 2 - S(14), S(28), Color(255, 255, 255, a), Color(200, 200, 205, a)) end
			end
			inFiles.DoClick = function()
				UI.Click()
				if ZPH.OpenFilesAt then ZPH.OpenFilesAt("photo", item.name) end
			end

			local del = vgui.Create("DButton", tools)
			del:SetText("")
			del:SetSize(S(52), S(50))
			del.ZPH_Label = "DeletePhoto"
			del.PerformLayout = function(s) s:SetPos(tools:GetWide() - S(60), 0) end
			del.Paint = function(s, w, h) UI.Icon("trash", w / 2, h / 2, S(28), Color(255, 255, 255, s:IsDown() and 120 or 255), S(2.5)) end
			del.DoClick = function()
				UI.Click()
				file.Delete(item.path)
				if ZPH.LastPhoto == item.path then
					ZPH.LastPhoto = nil
					ZPH.LastPhotoMat = nil
				end
				ZPH.Notify("Photo deleted", "Photo removed from gallery", "ok")
				table.remove(root.Items, index)
				if root.Items[index] then
					root:OpenItem(index, 1)
				elseif root.Items[index - 1] then
					root:OpenItem(index - 1, -1)
				else
					root:ShowGallery()
				end
			end

			local photo = vgui.Create("DPanel", body)
			photo:Dock(FILL)
			photo.Paint = function(s, w, h)
				surface.SetDrawColor(0, 0, 0)
				surface.DrawRect(0, 0, w, h)
				if mat and not mat:IsError() then
					surface.SetMaterial(mat)
					surface.SetDrawColor(255, 255, 255)
					ZPH.DrawContain(0, 0, w, h)
				end
			end
			Chrome(item, index)
		end

		-- ===== Свайп гортає знімки, а за першим повертає до бібліотеки =====
		function root:OnSwipe(dir)
			if not self.Viewing then return end
			UI.Click()
			if dir == "left" then
				if self.Items[self.Index + 1] then self:OpenItem(self.Index + 1, 1) end
			elseif self.Items[self.Index - 1] then
				self:OpenItem(self.Index - 1, -1)
			else
				self:ShowGallery()
			end
			return true
		end

		function root:OnBack()
			if self.Viewing then
				self:ShowGallery()
				return true
			end
		end

		-- ===== Відео =====
		-- Відео грає вбудований браузер гри. Панель браузера окрема від телефона й невидима,
		-- а його картинку малюємо на екрані телефона через GetHTMLMaterial.
		function root:OpenVideo(item, index)
			local base = item.name
			local thumb = ItemMat(item)
			local url = "asset://garrysmod/" .. VIDEO_DIR .. "/" .. base .. ".webm"
			local shownPath = "garrysmod/" .. VIDEO_DIR .. "/" .. base .. ".webm"

			local view = vgui.Create("DButton", body)
			view:SetText("")
			view:Dock(FILL)
			view.Cur, view.Dur, view.Paused, view.Ended = 0, 0, false, false
			view.Muted = false
			view.ShowUntil = RealTime() + 3.5
			view.ZPH_Label = "VideoView"
			root.Player = view
			view.OnRemove = function(s) ZPH.KillHtml(s.Html) end

			local function JS(code)
				if IsValid(view.Html) then
					view.Html:RunJavascript("var v=document.querySelector('video');if(v){" .. code .. "}")
				end
			end

			local function KeepControls() view.ShowUntil = RealTime() + 3.5 end

			function view:TogglePlay()
				KeepControls()
				if self.Ended then
					JS("v.currentTime=0;v.play()")
					self.Ended = false
				elseif self.Paused then
					JS("v.play()")
				else
					JS("v.pause()")
				end
			end

			function view:SeekTo(t)
				KeepControls()
				if self.Dur > 0 then t = math.Clamp(t, 0, self.Dur) end
				self.Cur = t
				JS(string.format("v.currentTime=%.3f", t))
			end

			-- ===== Панель керування =====
			local panel = vgui.Create("DPanel", view)
			panel.PerformLayout = function(s)
				s:SetPos(0, view:GetTall() - S(214))
				s:SetSize(view:GetWide(), S(214))
			end
			panel.Paint = function(s, w, h)
				UI.GradV(0, 0, w, h, Color(0, 0, 0, 0), Color(0, 0, 0, 200), 12)
			end

			local chrome = Chrome(item, index)
			local function Visible()
				return view.Paused or view.Ended or RealTime() < view.ShowUntil or (IsValid(panel.Bar) and panel.Bar.Drag)
			end
			-- перевіряє сам кадр: схована панель не отримує Think і не змогла б показатись знову
			view.Think = function()
				local want = Visible() and true or false
				if panel:IsVisible() ~= want then panel:SetVisible(want) end
				if IsValid(chrome) and chrome:IsVisible() ~= want then chrome:SetVisible(want) end
			end

			-- перемотка: тягнути по смузі, відео стоїть, поки її тримають
			local bar = vgui.Create("DPanel", panel)
			panel.Bar = bar
			bar.ZPH_NoSwipe = true
			bar.ZPH_Label = "VideoSeek"
			bar.PerformLayout = function(s)
				s:SetPos(S(18), S(36))
				s:SetSize(panel:GetWide() - S(36), S(48))
			end
			bar.Paint = function(s, w, h)
				local cur = (s.Drag and s.DragK) and s.DragK * view.Dur or view.Cur
				local k = view.Dur > 0 and math.Clamp(cur / view.Dur, 0, 1) or 0
				local th = s.Drag and S(10) or S(6)
				local y = S(14)
				draw.RoundedBox(th / 2, 0, y - th / 2, w, th, Color(255, 255, 255, 70))
				if k > 0 then draw.RoundedBox(th / 2, 0, y - th / 2, math.max(th, w * k), th, WHITE) end
				draw.SimpleText(FmtTime(cur), "ZPH.cap", 0, S(36), WHITE2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(view.Dur > 0 and ("-" .. FmtTime(view.Dur - cur)) or "--:--", "ZPH.cap", w, S(36), WHITE2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			local function TrackBar(s)
				local mx = s:CursorPos()
				s.DragK = math.Clamp(mx / math.max(1, s:GetWide()), 0, 1)
				if RealTime() >= (s.NextSeek or 0) and view.Dur > 0 then
					s.NextSeek = RealTime() + 0.12
					JS(string.format("v.currentTime=%.3f", s.DragK * view.Dur))
				end
			end
			bar.OnMousePressed = function(s)
				s.Drag = true
				s.WasPlaying = not view.Paused and not view.Ended
				JS("v.pause()")
				TrackBar(s)
			end
			local function Release(s)
				if not s.Drag then return end
				s.Drag = false
				if s.DragK and view.Dur > 0 then
					view.Cur = s.DragK * view.Dur
					JS(string.format("v.currentTime=%.3f", view.Cur))
				end
				view.Ended = false
				if s.WasPlaying then JS("v.play()") end
				KeepControls()
			end
			bar.OnMouseReleased = Release
			bar.Think = function(s)
				if not s.Drag then return end
				if not input.IsMouseDown(MOUSE_LEFT) then Release(s) return end
				TrackBar(s)
			end

			local function Btn(icon, slot, size, fn, label)
				local b = vgui.Create("DButton", panel)
				b:SetText("")
				b.ZPH_Label = label
				b.PerformLayout = function(s)
					local cw = panel:GetWide() / 5
					s:SetPos((slot - 1) * cw + (panel:GetWide() - cw * 5) / 2, S(84))
					s:SetSize(cw, S(70))
				end
				b.Paint = function(s, w, h)
					local name = isfunction(icon) and icon() or icon
					UI.Icon(name, w / 2, h / 2, size, Color(255, 255, 255, s:IsDown() and 120 or 255), S(2.5))
				end
				b.DoClick = function()
					UI.Click()
					fn()
				end
			end
			-- показати відео в Files (там і шлях на ПК)
			local filesBtn = vgui.Create("DButton", panel)
			filesBtn:SetText("")
			filesBtn.ZPH_Label = "VideoInFiles"
			filesBtn.PerformLayout = function(s)
				local cw = panel:GetWide() / 5
				s:SetPos((panel:GetWide() - cw * 5) / 2, S(84))
				s:SetSize(cw, S(70))
			end
			filesBtn.Paint = function(s, w, h)
				local a = s:IsDown() and 120 or 255
				if ZPH.FolderGlyph then ZPH.FolderGlyph(w / 2 - S(15), h / 2 - S(15), S(30), Color(255, 255, 255, a), Color(200, 200, 205, a)) end
			end
			filesBtn.DoClick = function()
				UI.Click()
				KeepControls()
				if ZPH.OpenFilesAt then ZPH.OpenFilesAt("video", base .. ".webm") end
			end
			Btn("back15", 2, S(38), function() view:SeekTo(view.Cur - 15) end, "Back15")
			Btn(function() return (view.Paused or view.Ended) and "play" or "pause" end, 3, S(46), function() view:TogglePlay() end, "VideoPlay")
			Btn("fwd15", 4, S(38), function() view:SeekTo(view.Cur + 15) end, "Fwd15")
			Btn(function() return view.Muted and "mute" or "speaker" end, 5, S(28), function()
				view.Muted = not view.Muted
				KeepControls()
				JS("v.muted=" .. (view.Muted and "true" or "false"))
			end, "VideoMute")

			-- натискання на кадр показує або ховає кнопки, як на iPhone
			view.DoClick = function(s)
				if RealTime() < s.ShowUntil then s.ShowUntil = 0 else KeepControls() end
			end

			local function CreatePlayer(w, h)
				local html = vgui.Create("DHTML")
				html:SetSize(w, h)
				html:SetAlpha(0)
				html:SetMouseInputEnabled(false)
				html:SetKeyboardInputEnabled(false)
				html.ConsoleMessage = function() end
				html:AddFunction("zphv", "state", function(state)
					if IsValid(view) then view.State = state end
				end)
				html:AddFunction("zphv", "tick", function(cur, dur, paused, ended)
					if not IsValid(view) then return end
					view.Cur = tonumber(cur) or 0
					view.Dur = tonumber(dur) or 0
					view.Paused = tonumber(paused) == 1
					view.Ended = tonumber(ended) == 1
				end)
				html:SetHTML(VideoPlayerHTML(url))
				-- плеєр живе, лише поки відкритий саме цей екран відео
				ZPH.WatchHtml(html, function()
					return IsValid(view) and not view.NoPlayer and IsValid(root) and not root.Closed and not root.ZPH_Closing
						and IsValid(ZPH.Phone) and ZPH.App == root
				end)
				view.Html = html
				root.VideoHtml = html
				view.HtmlW, view.HtmlH = w, h
				view.Started = RealTime()
			end

			view.Paint = function(s, w, h)
				surface.SetDrawColor(0, 0, 0)
				surface.DrawRect(0, 0, w, h)
				if not IsValid(s.Html) or s.Html.ZPH_Killed then
					if s.NoPlayer or root.Closed or root.ZPH_Closing or (s.Html and s.Html.ZPH_Killed) then
						-- застосунок закривається: лише кадр-заставка, новий плеєр не створюємо
						if thumb and not thumb:IsError() then
							surface.SetMaterial(thumb)
							surface.SetDrawColor(255, 255, 255)
							ZPH.DrawContain(0, 0, w, h)
						end
						return
					end
					CreatePlayer(w, h)
				end

				-- сторінка не змогла запустити відео: пробуємо відкрити файл напряму
				if s.State ~= "playing" and s.State ~= "direct"
					and (s.State == "error" or RealTime() - s.Started > 15) then
					s.State = "direct"
					s.Html:OpenURL(url)
				end

				s.Html:UpdateHTMLTexture()
				local mat = s.Html:GetHTMLMaterial()
				if mat and not mat:IsError() and mat:Width() > 0 and s.State then
					surface.SetMaterial(mat)
					surface.SetDrawColor(255, 255, 255)
					surface.DrawTexturedRectUV(0, 0, w, h, 0, 0,
						math.min(s.HtmlW / mat:Width(), 1), math.min(s.HtmlH / mat:Height(), 1))
				elseif thumb and not thumb:IsError() then
					surface.SetMaterial(thumb)
					surface.SetDrawColor(255, 255, 255)
					ZPH.DrawContain(0, 0, w, h)
				end

				if s.State ~= "playing" then
					local msg = s.State == "direct" and "If nothing plays, open the file:" or "Loading video..."
					draw.SimpleText(msg, "ZPH.xs", w / 2, h / 2 - S(10), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					if s.State == "direct" then
						draw.SimpleText(UI.Trunc(shownPath, "ZPH.xs", w - S(12)), "ZPH.xs", w / 2, h / 2 + S(12), WHITE2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
		end

		root:ShowGallery()
	end,
})

-- Відкрити знімок або відео за назвою (Files): kind = "photo" / "video", name як у бібліотеці
function ZPH.PhotosOpen(kind, name)
	ZPH.OpenApp("photos")
	local root = ZPH.App
	if not IsValid(root) or root.AppId ~= "photos" then return end
	for i, it in ipairs(root.Items or {}) do
		if it.kind == kind and it.name == name then
			root:OpenItem(i)
			return
		end
	end
end

