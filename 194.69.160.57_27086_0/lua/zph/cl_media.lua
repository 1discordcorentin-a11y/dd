-- oink.industries
-- lua source: lua/zph/cl_media.lua
-- Клієнт сховища медіа (sv_media): завантаження на сервер і скачування з кешем.
-- Поки йде завантаження, гравець стоїть (сервер заморожує), по центру екрана картка з прогресом.
-- Esc або F1 скасовує завантаження.
ZPH.Media = ZPH.Media or {}
local M = ZPH.Media
local UI = ZPH.UI
local CH = ZPH.MediaChunk
local CACHE = "zph_mcache"
local WINDOW = 4

file.CreateDir(CACHE)

-- ===== Кеш =====
local index = util.JSONToTable(file.Read(CACHE .. "/index.json", "DATA") or "") or {}
local function SaveIndex() file.Write(CACHE .. "/index.json", util.TableToJSON(index)) end

local function CachePath(id, kind)
	return CACHE .. "/" .. id .. ((kind == "thumb" or kind == "image") and ".jpg" or ".dat")
end

local function Prune()
	local total, list = 0, {}
	for id, e in pairs(index) do
		total = total + (e.size or 0)
		list[#list + 1] = { id = id, e = e }
	end
	local limit = ZPH.MediaCacheMB * 1024 * 1024
	if total <= limit then return end
	table.sort(list, function(a, b) return (a.e.used or 0) < (b.e.used or 0) end)
	for _, it in ipairs(list) do
		if total <= limit * 0.9 then break end
		file.Delete(CachePath(it.id, it.e.kind))
		total = total - (it.e.size or 0)
		index[it.id] = nil
	end
end

-- Path to the file in data/, if it has already been downloaded
function M.Cached(id)
	local e = index[tostring(id)]
	if not e then return end
	local p = CachePath(id, e.kind)
	if not file.Exists(p, "DATA") then index[tostring(id)] = nil return end
	e.used = os.time()
	return p
end

-- ===== Downloads =====
local jobs = {}      -- [id] = { size, parts, got, n, kind, cbs }
M.Progress = function(id)
	local j = jobs[id]
	if not j then return M.Cached(id) and 1 or nil end
	return j.n and j.n > 0 and j.got / j.n or 0
end

function M.Get(id, cb)
	id = math.floor(tonumber(id) or 0)
	if id <= 0 then if cb then cb(nil) end return end
	local p = M.Cached(id)
	if p then if cb then cb(p) end return end
	local j = jobs[id]
	if j then
		if cb then j.cbs[#j.cbs + 1] = cb end
		return
	end
	jobs[id] = { got = 0, parts = {}, cbs = { cb }, t0 = RealTime() }
	net.Start("ZPH_MGet") net.WriteString("get") net.WriteUInt(id, 32) net.SendToServer()
end

local function Finish(id, path)
	local j = jobs[id]
	jobs[id] = nil
	if not j then return end
	for _, cb in ipairs(j.cbs) do if cb then cb(path) end end
end

net.Receive("ZPH_MDown", function()
	local op = net.ReadString()
	local id = net.ReadUInt(32)
	local j = jobs[id]
	if op == "missing" then Finish(id, nil) return end
	if not j then return end
	if op == "begin" then
		j.size = net.ReadUInt(32)
		j.kind = net.ReadString()
		j.n = math.ceil(j.size / CH)
	elseif op == "chunk" then
		local i = net.ReadUInt(16)
		local len = net.ReadUInt(32)
		local data = net.ReadData(len)
		if not j.parts[i] then
			j.parts[i] = data
			j.got = j.got + 1
		end
		net.Start("ZPH_MGet") net.WriteString("ack") net.WriteUInt(id, 32) net.SendToServer()
		if j.n and j.got >= j.n then
			local all = table.concat(j.parts)
			local path = CachePath(id, j.kind)
			file.Write(path, all)
			index[tostring(id)] = { size = #all, kind = j.kind, used = os.time() }
			Prune()
			SaveIndex()
			Finish(id, path)
		end
	end
end)

-- Image (cover/thumbnail) from cache or download it; nil until it's ready
local mats = {}
function M.Mat(id)
	id = math.floor(tonumber(id) or 0)
	if id <= 0 then return end
	if mats[id] then return mats[id] ~= false and mats[id] or nil end
	local p = M.Cached(id)
	if p then
		mats[id] = Material("data/" .. p, "smooth")
		return mats[id]
	end
	if not jobs[id] then M.Get(id) end
end

-- "Super" mode: you stand still, but your download is first in the server's queue
M.super = false
function M.SetSuper(on)
	ZPH.Send("media_super", { on = on and true or false })
end
ZPH.Handlers = ZPH.Handlers or {}
ZPH.Handlers.media_super = function(d) M.super = d.on == true end

-- ===== Downloading =====
-- files = { { path, from = "GAME"|"DATA", app, kind, label } }; done(ids|nil, err)
local up -- current download

local function UpFail(err)
	local u = up
	up = nil
	if not u then return end
	ZPH.Send("media_session", { stop = true })
	if u.done then u.done(nil, err) end
end

function M.Uploading() return up ~= nil end

function M.Cancel()
	if not up then return end
	UI.Click()
	UpFail("cancelled")
end

local function SendChunk(f)
	if f.next > f.n then return end
	local i = f.next
	f.next = i + 1
	local part = string.sub(f.data, (i - 1) * CH + 1, i * CH)
	net.Start("ZPH_MUp")
	net.WriteString("chunk")
	net.WriteUInt(f.token, 16)
	net.WriteUInt(i, 16)
	net.WriteUInt(#part, 32)
	net.WriteData(part, #part)
	net.SendToServer()
end

local function NextFile()
	local u = up
	if not u then return end
	u.cur = u.cur + 1
	local f = u.files[u.cur]
	if not f then
		local u2 = up
		up = nil
		-- сесію закриває той, хто викликав (після створення поста), тут лише на всяк випадок
		ZPH.Send("media_session", { stop = true })
		-- ядро відкидає запити частіше ніж раз на 0.03 с: дія після завантаження йде трохи пізніше
		if u2.done then timer.Simple(0.15, function() u2.done(u2.ids) end) end
		return
	end
	f.token = (u.tokenBase + u.cur) % 65000
	f.next, f.acked, f.n = 1, 0, math.ceil(#f.data / CH)
	net.Start("ZPH_MUp")
	net.WriteString("begin")
	net.WriteUInt(f.token, 16)
	net.WriteString(f.app or "")
	net.WriteString(f.kind or "")
	net.WriteUInt(#f.data, 32)
	net.SendToServer()
end

net.Receive("ZPH_MAck", function()
	local op = net.ReadString()
	local token = net.ReadUInt(16)
	local a = net.ReadUInt(32)
	local b = net.ReadString()
	local u = up
	if not u then return end
	local f = u.files[u.cur]
	if not f or f.token ~= token then return end
	if op == "err" then UpFail(b ~= "" and b or "Upload failed") return end
	if op == "begin" then
		for _ = 1, WINDOW do SendChunk(f) end
	elseif op == "ack" then
		f.acked = f.acked + 1
		u.sent = u.sent + math.min(CH, #f.data - (a - 1) * CH)
		SendChunk(f)
	elseif op == "done" then
		u.ids[#u.ids + 1] = a
		NextFile()
	end
end)

ZPH.Handlers.media_session = function(d)
	local u = up
	if not u then return end
	if d.state == "queue" then
		u.queue = d.pos
	elseif d.state == "go" then
		u.queue = nil
		u.started = RealTime()
		NextFile()
	elseif d.state == "ended" then
		UpFail(d.reason or "Upload stopped")
	end
end

function M.Upload(files, title, done)
	if up then if done then done(nil, "Already uploading") end return end
	local total = 0
	for _, f in ipairs(files) do
		f.data = f.data or file.Read(f.path, f.from or "DATA")
		if not f.data or #f.data == 0 then
			if done then done(nil, "File not found: " .. tostring(f.path)) end
			return
		end
		total = total + #f.data
	end
	up = { files = files, cur = 0, ids = {}, total = total, sent = 0, title = title or "Uploading",
		done = done, tokenBase = math.random(1, 60000), t0 = RealTime() }
	ZPH.Send("media_session", {})
end

-- Esc and F1 cancel; the game menu does not open in the process
hook.Add("OnPauseMenuShow", "ZPH_MediaUpload", function()
	if up then M.Cancel() return false end
end)
local f1was = false
hook.Add("Think", "ZPH_MediaUpload", function()
	local d = input.IsKeyDown(KEY_F1)
	if d and not f1was and up then M.Cancel() end
	f1was = d
end)

-- ===== Centered Card =====
local fontsAt
local function Fonts()
	if fontsAt == ScrH() then return end
	fontsAt = ScrH()
	local k = ScrH() / 1080
	surface.CreateFont("ZPH.up_t", { font = "ZPH SF Text Semibold", size = math.floor(26 * k), extended = true })
	surface.CreateFont("ZPH.up_s", { font = "ZPH SF Text", size = math.floor(19 * k), extended = true })
end

local function MB(b) return string.format("%.1f", b / 1048576) end

hook.Add("HUDPaint", "ZPH_MediaUpload", function()
	if not up then return end
	Fonts()
	local k = ScrH() / 1080
	local w, h = math.floor(460 * k), math.floor(170 * k)
	local x, y = (ScrW() - w) / 2, (ScrH() - h) / 2
	draw.RoundedBox(math.floor(24 * k), x, y, w, h, Color(22, 22, 26, 240))
	local pad = math.floor(24 * k)
	draw.SimpleText(up.title, "ZPH.up_t", x + pad, y + pad, color_white)
	local frac = up.total > 0 and up.sent / up.total or 0
	local line
	if up.queue then
		line = "Waiting... " .. up.queue .. " in queue"
	elseif not up.started then
		line = "Connecting..."
	else
		local el = RealTime() - up.started
		local rate = el > 0.5 and up.sent / el or 0
		local left = rate > 0 and (up.total - up.sent) / rate or nil
		line = MB(up.sent) .. " / " .. MB(up.total) .. " MB" .. (left and ("  ·  ~" .. math.max(1, math.ceil(left)) .. " s left") or "")
	end
	draw.SimpleText(line, "ZPH.up_s", x + pad, y + pad + math.floor(40 * k), Color(210, 210, 220))
	local by = y + pad + math.floor(78 * k)
	local bw = w - pad * 2
	draw.RoundedBox(math.floor(4 * k), x + pad, by, bw, math.floor(8 * k), Color(255, 255, 255, 40))
	draw.RoundedBox(math.floor(4 * k), x + pad, by, math.max(math.floor(8 * k), bw * frac), math.floor(8 * k), Color(254, 44, 85))
	draw.SimpleText(math.floor(frac * 100) .. "%", "ZPH.up_s", x + w - pad, y + pad, Color(210, 210, 220), TEXT_ALIGN_RIGHT)
	draw.SimpleText("You can't move until it's done  ·  Esc or F1 cancels", "ZPH.up_s", x + pad, y + h - pad - math.floor(18 * k), Color(150, 150, 160))
end)

-- ===== Hidden Video Browsers (Photos, TikTok, Snapchat) =====
-- The video plays in an invisible DHTML panel without a parent, so the panel itself never disappears.
-- If it gets lost, the audio continues playing in the background until the game closes.
-- Therefore: KillHtml mutes and removes it, WatchHtml automatically removes the panel as soon
-- as its owner disappears, and MediaShown indicates whether the player is actually on screen.
function ZPH.KillHtml(html)
	if not IsValid(html) or html.ZPH_Killed then return end
	html.ZPH_Killed = true
	html:RunJavascript("try{var a=document.querySelectorAll('video,audio');for(var i=0;i<a.length;i++){a[i].pause();a[i].muted=true;a[i].removeAttribute('src');a[i].load()}}catch(e){}")
	-- порожня сторінка зупиняє звук одразу; саму панель прибираємо трохи згодом
	html:SetHTML("<html><body style='background:#000'></body></html>")
	timer.Simple(0.3, function() if IsValid(html) then html:Remove() end end)
end

-- alive() is called every frame; if it returns false or errors out, the browser is removed
function ZPH.WatchHtml(html, alive)
	local think = html.Think
	html.Think = function(s)
		if think then think(s) end
		if s.ZPH_Killed then return end
		local ok, res = pcall(alive, s)
		if not ok or not res then ZPH.KillHtml(s) end
	end
end

-- true if the panel is visible on the phone screen: the phone is open and unlocked, the app is
-- not closing, none of its ancestors are hidden, and no TikTok recording screen
-- (ZPH.TTCreateOpen) is open on top of it.
-- p.PlayHidden: the player itself can be hidden and still play (someone else's audio during recording).
function ZPH.MediaShown(p)
	if not IsValid(p) or not IsValid(ZPH.Phone) or IsValid(ZPH.LockPanel) then return false end
	local cr = ZPH.TTCreateOpen
	local inCreate = false
	local q = p
	while IsValid(q) do
		if q.ZPH_Closing then return false end
		if not q:IsVisible() and not (q == p and p.PlayHidden) then return false end
		if q == cr then inCreate = true end
		if q == ZPH.Phone then return (not IsValid(cr)) or inCreate end
		q = q:GetParent()
	end
	return false
end

