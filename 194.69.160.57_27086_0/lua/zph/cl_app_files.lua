-- oink.industries
-- lua source: lua/zph/cl_app_files.lua
-- Files iPhone: справжні файли телефона на ПК гравця. Відео камери (garrysmod/videos/zph_*.webm), фото
-- (garrysmod/data/zph/photos) і музика (garrysmod/data/zph_music). Файл відкривається у Фото чи Музиці,
-- шлях на ПК копіюється в буфер. Провідник Windows Lua відкрити не може, тому шлях вставляється вручну.
-- Фото відкриває Files на потрібному файлі через ZPH.OpenFilesAt.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local VIDEO_DIR = "videos"
local MUSIC_DIR = "zph_music"
local MUSIC_EXT = { mp3 = true, ogg = true, wav = true, m4a = true, flac = true, aac = true }
local BLUE = Color(10, 132, 255)
local BLUE2 = Color(90, 170, 255)

local F = ZPH.FilesState or {}
ZPH.FilesState = F

-- ===== Значок теки, як в iOS Files =====
function ZPH.FolderGlyph(x, y, s, col, col2)
	col, col2 = col or BLUE, col2 or BLUE2
	draw.RoundedBox(math.max(2, s * 0.08), x, y + s * 0.12, s * 0.5, s * 0.22, col)
	draw.RoundedBox(math.max(2, s * 0.1), x, y + s * 0.2, s, s * 0.68, col)
	draw.RoundedBox(math.max(2, s * 0.1), x, y + s * 0.32, s, s * 0.56, col2)
end

-- ===== Файли =====
local function Size(n)
	n = tonumber(n) or 0
	if n >= 1073741824 then return string.format("%.1f GB", n / 1073741824) end
	if n >= 1048576 then return string.format("%.1f MB", n / 1048576) end
	if n >= 1024 then return string.format("%d KB", math.floor(n / 1024 + 0.5)) end
	return n .. " bytes"
end

-- Повний шлях на ПК. Клієнтський Lua не знає, де встановлена гра, тому тека гри - налаштування
-- (за замовчуванням стандартна тека Steam), змінюється в Files. Якщо гра сама дає шлях, беремо його.
local cv_root = CreateClientConVar("zph_files_root", "C:\\Program Files (x86)\\Steam\\steamapps\\common\\GarrysMod", true, false, "your Garry's Mod folder, for full file paths in the phone's Files app")
local function PcPath(rel)
	local ok, full = pcall(function() return util.RelativePathToFull and util.RelativePathToFull(rel) end)
	if ok and isstring(full) and string.find(full, ":", 1, true) then return (string.gsub(full, "/", "\\")) end
	local root = string.gsub(string.Trim(cv_root:GetString()), "[\\/]+$", "")
	return root .. "\\garrysmod\\" .. string.gsub(rel, "/", "\\")
end

local FOLDERS = {
	{ id = "videos", name = "Videos", where = "garrysmod/videos", list = function()
		local out = {}
		for _, name in ipairs(file.Find(VIDEO_DIR .. "/zph_*.webm", "GAME") or {}) do
			local rel = VIDEO_DIR .. "/" .. name
			out[#out + 1] = { kind = "video", file = name, name = string.StripExtension(name), rel = rel,
				size = file.Size(rel, "GAME") or 0, time = file.Time(rel, "GAME") or 0, canDelete = false }
		end
		return out
	end },
	{ id = "photos", name = "Photos", where = "garrysmod/data/zph/photos", list = function()
		local out = {}
		local dir = ZPH.PhotoDirectory or "zph/photos"
		for _, name in ipairs(file.Find(dir .. "/*.jpg", "DATA") or {}) do
			local path = dir .. "/" .. name
			out[#out + 1] = { kind = "photo", file = name, name = name, path = path, rel = "data/" .. path,
				size = file.Size(path, "DATA") or 0, time = file.Time(path, "DATA") or 0, canDelete = true }
		end
		return out
	end },
	{ id = "music", name = "Music", where = "garrysmod/data/zph_music", list = function()
		local out = {}
		for _, name in ipairs(file.Find(MUSIC_DIR .. "/*", "DATA") or {}) do
			if MUSIC_EXT[string.lower(string.GetExtensionFromFilename(name) or "")] then
				local path = MUSIC_DIR .. "/" .. name
				out[#out + 1] = { kind = "music", file = name, name = name, path = path, rel = "data/" .. path,
					size = file.Size(path, "DATA") or 0, time = file.Time(path, "DATA") or 0, canDelete = false }
			end
		end
		return out
	end },
}
local FOLDER_BY = {}
for _, f in ipairs(FOLDERS) do FOLDER_BY[f.id] = f end

local function Sorted(f)
	local list = f.list()
	table.sort(list, function(a, b) return a.time > b.time end)
	return list
end

-- мініатюра: фото, кадр відео або нота на кольоровій плитці
local thumbCache = {}
local function ThumbMat(it)
	local key = it.kind .. ":" .. it.file
	if thumbCache[key] == nil then
		local mat = false
		if it.kind == "photo" then
			mat = Material("data/" .. it.path, "smooth")
		elseif it.kind == "video" then
			local p = (ZPH.VideoThumbDirectory or "zph/video_thumbs") .. "/" .. it.name .. ".jpg"
			if file.Exists(p, "DATA") then mat = Material("data/" .. p, "smooth") end
		end
		thumbCache[key] = (mat and not mat:IsError()) and mat or false
	end
	return thumbCache[key] or nil
end

local function DrawThumb(it, x, y, s)
	local mat = ThumbMat(it)
	if mat then
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		local mw, mh = mat:Width(), mat:Height()
		-- квадрат із середини картинки
		local u0, v0, u1, v1 = 0, 0, 1, 1
		if mw > mh then
			local k = mh / mw
			u0, u1 = 0.5 - k / 2, 0.5 + k / 2
		elseif mh > mw then
			local k = mw / mh
			v0, v1 = 0.5 - k / 2, 0.5 + k / 2
		end
		surface.DrawPoly(UI.RoundPoly(x, y, s, s, S(8), function(vx, vy)
			return u0 + (vx - x) / s * (u1 - u0), v0 + (vy - y) / s * (v1 - v0)
		end))
		if it.kind == "video" then
			UI.Circle(x + s / 2, y + s / 2, s * 0.2, Color(0, 0, 0, 120), 20)
			UI.Icon("play", x + s / 2 + s * 0.02, y + s / 2, s * 0.22, color_white, S(2))
		end
		return
	end
	local col = it.kind == "music" and Color(255, 45, 85) or (it.kind == "video" and Color(88, 86, 214) or Color(142, 142, 147))
	draw.RoundedBox(S(8), x, y, s, s, col)
	UI.Icon(it.kind == "music" and "note" or (it.kind == "video" and "video" or "image"), x + s / 2, y + s / 2, s * 0.5, color_white, S(2))
end

-- ===== Дії з файлом =====
local function OpenItem(it)
	if it.kind == "music" then
		local M = ZPH.Music
		if M and M.Library then
			local lib = M.Library()
			for _, t in ipairs(lib) do
				if t.file == it.file then
					M.Play(t, lib)
					break
				end
			end
		end
		ZPH.OpenApp("music")
		return
	end
	if ZPH.PhotosOpen then ZPH.PhotosOpen(it.kind, it.name) end
end

local function CopyPath(it)
	SetClipboardText(PcPath(it.rel))
	ZPH.Notify("Path copied", "Paste it into the Explorer address bar", "ok")
end

local function ActionsSheet(root, it, onChange)
	local m = UI.Modal(ZPH.Screen, "File", S(470))
	local b = m.Body
	local info = vgui.Create("DPanel", b)
	info:Dock(TOP)
	info:SetTall(S(176))
	info:DockMargin(0, 0, 0, S(12))
	info.Paint = function(s, w, h)
		DrawThumb(it, 0, 0, S(64))
		draw.SimpleText(UI.Trunc(it.file, "ZPH.mdb", w - S(80)), "ZPH.mdb", S(78), S(18), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local kind = it.kind == "video" and "WebM video" or (it.kind == "photo" and "JPEG image" or "Audio")
		draw.SimpleText(kind .. " · " .. Size(it.size), "ZPH.xs", S(78), S(42), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(os.date("%d %B %Y at %H:%M", it.time), "ZPH.xs", S(78), S(60), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("On your PC", "ZPH.xs", 0, S(96), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local lines = UI.Wrap(string.gsub(PcPath(it.rel), "\\", "\\ "), "ZPH.xs", w)
		for i = 1, math.min(3, #lines) do
			draw.SimpleText(string.gsub(lines[i], "\\ ", "\\"), "ZPH.xs", 0, S(116) + (i - 1) * S(18), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	local g = UI.Group(b)
	UI.Row(g, { label = it.kind == "music" and "Play" or "Open", icon = it.kind == "music" and "play" or "image", iconCol = BLUE, onClick = function()
		m:Close()
		OpenItem(it)
	end })
	UI.Row(g, { label = "Copy Path on PC", icon = "copy", iconCol = Color(142, 142, 147), onClick = function()
		CopyPath(it)
	end })
	if it.canDelete then
		UI.Row(g, { label = "Delete", labelCol = C.red, icon = "trash", iconCol = C.red, onClick = function()
			file.Delete(it.path)
			thumbCache[it.kind .. ":" .. it.file] = nil
			m:Close()
			ZPH.Notify("Deleted", it.file, "ok")
			if onChange then onChange() end
		end })
	end
end

-- ===== Застосунок =====
ZPH.RegisterApp("files", {
	name = "Files", icon = "box", asset = "zph/apps/ic_files.png",
	build = function(root)
		function root:Show()
			self:Clear()
			if F.loc and FOLDER_BY[F.loc] then self:ShowFolder(FOLDER_BY[F.loc]) else self:ShowBrowse() end
		end

		function root:ShowBrowse()
			F.loc = nil
			UI.TopBar(self, "Browse")
			local scroll = UI.Scroll(self)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), 0, S(16), S(6))

			-- останні файли плиткою
			local recent = {}
			for _, f in ipairs(FOLDERS) do
				for _, it in ipairs(f.list()) do recent[#recent + 1] = it end
			end
			table.sort(recent, function(a, b) return a.time > b.time end)
			if #recent > 0 then
				UI.Caption(scroll, "RECENTS"):DockMargin(S(16), 0, S(16), S(6))
				local row = vgui.Create("DPanel", scroll)
				row:Dock(TOP)
				row:SetTall(S(112))
				row:DockMargin(0, 0, 0, S(18))
				row.Paint = UI.Nop
				local tiles = {}
				for i = 1, math.min(4, #recent) do
					local it = recent[i]
					local t = vgui.Create("DButton", row)
					t:SetText("")
					t.ZPH_Label = "recent_" .. i
					t.Paint = function(s, w, h)
						local sz = math.min(w - S(8), h - S(28))
						DrawThumb(it, (w - sz) / 2, 0, sz)
						if s:IsDown() then draw.RoundedBox(S(8), (w - sz) / 2, 0, sz, sz, Color(0, 0, 0, 60)) end
						draw.SimpleText(UI.Trunc(it.name, "ZPH.cap", w - S(4)), "ZPH.cap", w / 2, h - S(12), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					t.DoClick = function() UI.Click() OpenItem(it) end
					tiles[i] = t
				end
				row.PerformLayout = function(s, w, h)
					local cw = w / 4
					for i, t in ipairs(tiles) do
						t:SetPos((i - 1) * cw, 0)
						t:SetSize(cw, h)
					end
				end
			end

			UI.Caption(scroll, "LOCATIONS"):DockMargin(S(16), 0, S(16), S(6))
			local g = UI.Group(scroll)
			for _, f in ipairs(FOLDERS) do
				local items = f.list()
				local total = 0
				for _, it in ipairs(items) do total = total + it.size end
				local r = UI.Row(g, { label = f.name, sub = #items .. (#items == 1 and " item" or " items") .. " · " .. Size(total), chevron = true,
					drawIcon = function(x, y, sz) ZPH.FolderGlyph(x, y, sz) end,
					onClick = function()
						F.loc = f.id
						F.focus = nil
						self:Show()
					end })
				r.ZPH_Label = "folder_" .. f.id
			end
			UI.Caption(scroll, "ON THIS PC"):DockMargin(S(16), 0, S(16), S(6))
			local pc = UI.Group(scroll)
			UI.Row(pc, { label = "Game folder", sub = function() return cv_root:GetString() end, chevron = true,
				drawIcon = function(x, y, sz) ZPH.FolderGlyph(x, y, sz, Color(142, 142, 147), Color(180, 180, 186)) end,
				onClick = function()
					local m = UI.Modal(ZPH.Screen, "Game folder", S(260))
					local e = UI.Entry(m.Body, "C:\\...\\GarrysMod")
					e:Dock(TOP)
					e:SetTall(S(44))
					e:SetText(cv_root:GetString())
					local hint = UI.Label(m.Body, "The folder that has garrysmod inside", "ZPH.xs", C.sub)
					hint:Dock(TOP)
					hint:SetTall(S(30))
					local ok = UI.Button(m.Body, "Save", function()
						local v = string.Trim(e:GetText() or "")
						if v ~= "" then RunConsoleCommand("zph_files_root", v) end
						m:Close()
					end)
					ok:Dock(TOP)
					ok:SetTall(S(44))
				end }).ZPH_Label = "FilesRoot"
		end

		function root:ShowFolder(f)
			UI.Header(self, f.name, function()
				F.loc = nil
				self:Show()
			end).BackText = "Browse"
			local items = Sorted(f)
			local total = 0
			for _, it in ipairs(items) do total = total + it.size end
			local head = vgui.Create("DPanel", self)
			head:Dock(TOP)
			head:SetTall(S(26))
			head.Paint = function(s, w, h)
				draw.SimpleText(#items .. (#items == 1 and " item" or " items") .. " · " .. Size(total) .. " · " .. f.where, "ZPH.cap", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			local scroll = UI.Scroll(self)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), S(4), S(16), S(6))
			if #items == 0 then
				local e = vgui.Create("DPanel", scroll)
				e:Dock(TOP)
				e:SetTall(S(220))
				e.Paint = function(s, w, h)
					ZPH.FolderGlyph(w / 2 - S(36), S(50), S(72), C.fill, C.fill)
					draw.SimpleText("No files", "ZPH.title", w / 2, S(150), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					local hint = f.id == "music" and "Put music files into " .. f.where or "Use the Camera to add some"
					draw.SimpleText(hint, "ZPH.xs", w / 2, S(176), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return
			end
			local list = vgui.Create("DPanel", scroll)
			list:Dock(TOP)
			list:SetTall(#items * S(74))
			list.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card) end
			local focusRow
			for i, it in ipairs(items) do
				local r = vgui.Create("DButton", list)
				r:SetText("")
				r:Dock(TOP)
				r:SetTall(S(74))
				r.ZPH_Label = "file_" .. i
				if F.focus and F.focus == it.file then
					r.FlashT = RealTime()
					focusRow = i
				end
				r.Paint = function(s, w, h)
					local first, last = i == 1, i == #items
					if s:IsDown() then draw.RoundedBoxEx(S(14), 0, 0, w, h, C.fill, first, first, last, last) end
					-- файл, на який перейшли з Фото, коротко підсвічується
					if s.FlashT then
						local k = 1 - math.Clamp((RealTime() - s.FlashT - 0.6) / 1.6, 0, 1)
						if k > 0 then draw.RoundedBoxEx(S(14), 0, 0, w, h, Color(BLUE.r, BLUE.g, BLUE.b, 70 * k), first, first, last, last) end
					end
					DrawThumb(it, S(12), (h - S(54)) / 2, S(54))
					draw.SimpleText(UI.Trunc(it.file, "ZPH.md", w - S(130)), "ZPH.md", S(78), h / 2 - S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(os.date("%d %b %Y, %H:%M", it.time) .. "  ·  " .. Size(it.size), "ZPH.xs", S(78), h / 2 + S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					if i < #items then
						surface.SetDrawColor(C.line)
						surface.DrawRect(S(78), h - 1, w - S(78), 1)
					end
				end
				r.DoClick = function() UI.Click() OpenItem(it) end
				local more = vgui.Create("DButton", r)
				more:SetText("")
				more.ZPH_Label = "file_more_" .. i
				more.PerformLayout = function(s) s:SetSize(S(46), S(46)) s:SetPos(r:GetWide() - S(52), (r:GetTall() - S(46)) / 2) end
				more.Paint = function(s, w, h)
					UI.Circle(w / 2, h / 2, S(15), s:IsDown() and C.fill or Color(C.fill.r, C.fill.g, C.fill.b, C.fill.a / 2), 20)
					for k = -1, 1 do UI.Circle(w / 2 + k * S(6), h / 2, S(2), C.accent, 8) end
				end
				more.DoClick = function()
					UI.Click()
					ActionsSheet(self, it, function() self:Show() end)
				end
			end
			-- до потрібного файла прокручуємо одразу
			if focusRow then
				timer.Simple(0, function()
					if IsValid(scroll) then scroll:GetVBar():SetScroll(math.max(0, (focusRow - 3) * S(74))) end
				end)
			end
			F.focus = nil
		end

		root:Show()
	end,
})

-- Відкрити Files одразу на файлі (кнопка "Show in Files" у Фото)
function ZPH.OpenFilesAt(kind, file)
	F.loc = kind == "video" and "videos" or (kind == "music" and "music" or "photos")
	F.focus = file
	ZPH.OpenApp("files")
end

