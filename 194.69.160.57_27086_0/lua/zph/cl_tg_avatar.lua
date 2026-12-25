-- oink.industries
-- lua source: lua/zph/cl_tg_avatar.lua
-- Фото профілю Telegram: показ чужих аватарів, вибір свого з фото телефона і обрізання в коло.
-- Аватари кешуються в data/zph_tg/av: файл має версію в назві, бо гра не перечитує той самий шлях заново.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local Av = {}
ZPH.TgAvatar = Av

local ROOT = "zph_tg/av"
local RECHECK = 600 -- чужі аватари перевіряємо рідко: про зміну сервер повідомляє сам
local REQUEST_TIMEOUT = 4
local SIZE = 256
local QUALITIES = { 82, 65, 45 }
local MAX_BYTES = 60000
local MAX_ZOOM = 4
local MAX_PHOTOS = 60

file.CreateDir("zph_tg")
file.CreateDir(ROOT)

local entries = {}
local queue = {}
local inflight, inflightAt

local function Clean(sid)
	return (string.gsub(tostring(sid), "[^%d]", ""))
end

local function Entry(sid)
	local e = entries[sid]
	if e then return e end
	e = { ver = 0, asked = 0 }
	entries[sid] = e
	-- останній файл із диска: він покаже фото одразу, а сервер скаже, чи є новіше
	for _, name in ipairs(file.Find(ROOT .. "/" .. sid .. "_*.jpg", "DATA") or {}) do
		local ver = tonumber(string.match(name, "_(%d+)%.jpg$"))
		if ver and ver > e.ver then
			e.ver = ver
			e.mat = Material("data/" .. ROOT .. "/" .. name, "smooth")
		end
	end
	return e
end

local function Ask(sid, e)
	if e.queued then return end
	e.queued = true
	queue[#queue + 1] = sid
end

function Av.Mat(sid)
	sid = Clean(sid)
	if sid == "" then return nil end
	local e = Entry(sid)
	local now = RealTime()
	if now - e.asked > RECHECK or e.asked == 0 then
		e.asked = now
		Ask(sid, e)
	end
	if e.mat and not e.mat:IsError() then return e.mat end
end

function Av.Has(sid)
	return Av.Mat(sid) ~= nil
end

-- Кругле фото. Немає фото: false, тоді малюють ініціали.
function Av.Draw(cx, cy, r, sid)
	local m = Av.Mat(sid)
	if not m then return false end
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, 255)
	local poly = {}
	for i = 0, 39 do
		local t = i / 40 * math.pi * 2
		local c, s = math.cos(t), math.sin(t)
		poly[i + 1] = { x = cx + c * r, y = cy + s * r, u = 0.5 + c * 0.5, v = 0.5 + s * 0.5 }
	end
	surface.DrawPoly(poly)
	return true
end

hook.Add("Think", "ZPH_TgAvatars", function()
	local now = RealTime()
	if inflight and now - inflightAt > REQUEST_TIMEOUT then inflight = nil end
	if inflight or #queue == 0 then return end
	local sid = table.remove(queue, 1)
	local e = Entry(sid)
	e.queued = false
	inflight, inflightAt = sid, now
	net.Start("ZPH_TgAvGet")
	net.WriteString(sid)
	net.WriteUInt(e.ver, 32)
	net.SendToServer()
end)

net.Receive("ZPH_TgAvData", function()
	local sid = net.ReadString()
	local ver = net.ReadUInt(32)
	local n = net.ReadUInt(17)
	local data = n > 0 and net.ReadData(n) or nil
	if inflight == sid then inflight = nil end
	local e = Entry(sid)
	if ver == e.ver and not data then return end
	for _, name in ipairs(file.Find(ROOT .. "/" .. sid .. "_*.jpg", "DATA") or {}) do
		file.Delete(ROOT .. "/" .. name)
	end
	e.ver = ver
	e.mat = nil
	if data and ver > 0 then
		local path = ROOT .. "/" .. sid .. "_" .. ver .. ".jpg"
		file.Write(path, data)
		e.mat = Material("data/" .. path, "smooth")
	end
end)

-- Хтось змінив фото
net.Receive("ZPH_TgAvChanged", function()
	local sid = net.ReadString()
	local e = entries[sid]
	if not e then return end
	e.asked = RealTime()
	Ask(sid, e)
end)

-- ===== Обрізання і надсилання =====
local function Upload(data)
	net.Start("ZPH_TgAvUp")
	net.WriteUInt(#data, 17)
	net.WriteData(data, #data)
	net.SendToServer()
end

local rt
local function Capture(mat, u0, v0, u1, v1)
	-- Знімати можна лише поза малюванням екрана телефона
	hook.Add("PostRender", "ZPH_TgAvCapture", function()
		hook.Remove("PostRender", "ZPH_TgAvCapture")
		rt = rt or GetRenderTarget("zph_tg_avatar_rt", SIZE, SIZE)
		local data
		render.PushRenderTarget(rt)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRectUV(0, 0, SIZE, SIZE, u0, v0, u1, v1)
		cam.End2D()
		for _, q in ipairs(QUALITIES) do
			data = render.Capture({ format = "jpeg", quality = q, x = 0, y = 0, w = SIZE, h = SIZE })
			if data and #data <= MAX_BYTES then break end
		end
		render.PopRenderTarget()
		if data and #data <= MAX_BYTES then
			Upload(data)
		else
			ZPH.Notify("Could not set the photo", "Please try another one", "err")
		end
	end)
end

-- Частина фото, що потрапляє в квадрат: найкоротша сторона вміщується повністю, а масштаб її зменшує
local function CropRect(mw, mh, zoom, cu, cv)
	local side = math.min(mw, mh) / zoom
	local su, sv = side / mw, side / mh
	cu = math.Clamp(cu, su / 2, 1 - su / 2)
	cv = math.Clamp(cv, sv / 2, 1 - sv / 2)
	return cu, cv, su, sv
end

-- Затемнення навколо кола: смугами, бо панель і так обрізає все зайве
local function DimOutside(w, h, cx, cy, r, col)
	surface.SetDrawColor(col)
	local top, bottom = math.floor(cy - r), math.ceil(cy + r)
	surface.DrawRect(0, 0, w, top)
	surface.DrawRect(0, bottom, w, h - bottom)
	local step = math.max(1, math.floor(S(2)))
	for y = top, bottom - 1, step do
		local dy = y + step / 2 - cy
		local dx = math.sqrt(math.max(0, r * r - dy * dy))
		surface.DrawRect(0, y, cx - dx, step)
		surface.DrawRect(cx + dx, y, w - cx - dx, step)
	end
end

-- Сторінки живуть у застосунку Telegram
function ZPH.TgAvatarPages(root, H)
	local Page = H.Page

	function root:AvatarCrop(host, path)
		local mat = Material("data/" .. path, "smooth")
		local mw, mh = mat:Width(), mat:Height()
		if mw <= 0 or mh <= 0 then mw, mh = 1, 1 end
		local zoom, cu, cv = 1, 0.5, 0.5
		local page = vgui.Create("DPanel", host)
		page:Dock(FILL)
		page.ZPH_NoSwipe = true
		page.Paint = function(s, w, h)
			surface.SetDrawColor(0, 0, 0, 255)
			surface.DrawRect(0, 0, w, h)
		end

		local area = vgui.Create("DPanel", page)
		area.ZPH_NoSwipe = true
		area.ZPH_Label = "CropArea"
		local dragX, dragY
		area.Paint = function(s, w, h)
			local cu2, cv2, su, sv = CropRect(mw, mh, zoom, cu, cv)
			cu, cv = cu2, cv2
			local d = math.min(w, h) - S(24)
			local cx, cy = w / 2, h / 2
			-- усе фото так, щоб обрана частина лягла в коло
			local iw, ih = d / su, d / sv
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(cx - cu * iw, cy - cv * ih, iw, ih)
			-- затемнення навколо кола
			DimOutside(w, h, cx, cy, d / 2, Color(0, 0, 0, 170))
			UI.Ring(cx, cy, d / 2, S(1.5), color_white, 0, 360, 64)
		end
		area.OnMousePressed = function()
			dragX, dragY = ZPH.Cur.x, ZPH.Cur.y
		end
		area.OnMouseReleased = function() dragX = nil end
		area.Think = function(s)
			if not dragX then return end
			if not input.IsMouseDown(MOUSE_LEFT) then
				dragX = nil
				return
			end
			local _, _, su, sv = CropRect(mw, mh, zoom, cu, cv)
			local d = math.min(s:GetWide(), s:GetTall()) - S(24)
			cu = cu - (ZPH.Cur.x - dragX) / (d / su)
			cv = cv - (ZPH.Cur.y - dragY) / (d / sv)
			dragX, dragY = ZPH.Cur.x, ZPH.Cur.y
		end
		area.OnZPHWheel = function(s, dir)
			zoom = math.Clamp(zoom * (dir < 0 and 1.12 or 1 / 1.12), 1, MAX_ZOOM)
			return true
		end

		local hint = vgui.Create("DPanel", page)
		hint.Paint = function(s, w, h)
			draw.SimpleText("Move and scale with the mouse wheel", "ZPH.xs", w / 2, h / 2, Color(255, 255, 255, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		local cancel = UI.Button(page, "Cancel", function() root:Pop() end, Color(70, 70, 76))
		cancel.ZPH_Label = "CropCancel"
		local choose = UI.Button(page, "Choose", function()
			local cu2, cv2, su, sv = CropRect(mw, mh, zoom, cu, cv)
			Capture(mat, cu2 - su / 2, cv2 - sv / 2, cu2 + su / 2, cv2 + sv / 2)
			root:Pop()
			root:Pop()
		end, Color(0, 122, 255))
		choose.ZPH_Label = "CropChoose"

		page.PerformLayout = function(s, w, h)
			local bottom = S(84)
			area:SetPos(0, 0)
			area:SetSize(w, h - bottom - S(30))
			hint:SetPos(0, h - bottom - S(30))
			hint:SetSize(w, S(30))
			local gap = S(10)
			local bw = (w - S(32) - gap) / 2
			cancel:SetPos(S(16), h - bottom + S(10))
			cancel:SetSize(bw, S(52))
			choose:SetPos(S(16) + bw + gap, h - bottom + S(10))
			choose:SetSize(bw, S(52))
		end
	end

	function root:AvatarPicker(host)
		local _, scroll = Page(self, host, "Choose Photo")
		local dir = ZPH.PhotoDirectory or "zph/photos"
		local list = {}
		for _, name in ipairs(file.Find(dir .. "/*.jpg", "DATA") or {}) do
			local path = dir .. "/" .. name
			list[#list + 1] = { path = path, time = file.Time(path, "DATA") or 0 }
		end
		table.sort(list, function(a, b) return a.time > b.time end)
		while #list > MAX_PHOTOS do table.remove(list) end

		local g = UI.Group(scroll)
		g:DockMargin(0, 0, 0, S(12))
		UI.Row(g, { label = "Take a Photo", icon = "camera", iconCol = Color(142, 142, 147), chevron = true, onClick = function() ZPH.OpenApp("camera") end }).ZPH_Label = "AvatarCamera"

		if #list == 0 then
			local e = vgui.Create("DPanel", scroll)
			e:Dock(TOP)
			e:SetTall(S(120))
			e.Paint = function(s, w, h)
				draw.SimpleText("No Photos Yet", "ZPH.lg", w / 2, S(40), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Take one with the Camera, then come back.", "ZPH.sm", w / 2, S(74), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return
		end
		local cols = self.Wide and 5 or 3
		local grid = vgui.Create("DPanel", scroll)
		grid:Dock(TOP)
		grid.Paint = UI.Nop
		local cell = S(self.Wide and 150 or 130)
		grid:SetTall(math.ceil(#list / cols) * cell)
		for i, item in ipairs(list) do
			local b = vgui.Create("DButton", grid)
			b:SetText("")
			b.ZPH_Label = "photo_" .. i
			b.PerformLayout = function(s)
				local cw = grid:GetWide() / cols
				s:SetPos(((i - 1) % cols) * cw, math.floor((i - 1) / cols) * cell)
				s:SetSize(cw, cell)
			end
			b.Paint = function(s, w, h)
				-- материал вантажимо, лише коли плитку видно
				item.mat = item.mat or Material("data/" .. item.path, "smooth")
				local mw, mh = item.mat:Width(), item.mat:Height()
				if mw <= 0 or mh <= 0 then return end
				local _, _, su, sv = CropRect(mw, mh, 1, 0.5, 0.5)
				surface.SetMaterial(item.mat)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRectUV(S(3), S(3), w - S(6), h - S(6), 0.5 - su / 2, 0.5 - sv / 2, 0.5 + su / 2, 0.5 + sv / 2)
			end
			b.DoClick = function()
				UI.Click()
				root:Push(function(h) root:AvatarCrop(h, item.path) end)
			end
		end
		scroll:InvalidateLayout(true)
	end
end

